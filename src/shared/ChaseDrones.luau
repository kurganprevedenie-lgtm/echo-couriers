-- Ум дронов «Облавы»: кто куда едет, кого видит и что помнит. Без Roblox API, тест tests/chase.luau. Вид в ChaseView.
local Chase = require("./Chase")

export type Kind = { id: string, name: string, speed: number, size: number, flies: boolean? }
export type Drone = {
	kind: Kind, x: number, z: number, yaw: number,
	i: number, j: number, ti: number, tj: number, -- клетка, откуда едет, и клетка, куда едет
	home: { number }, roam: { [number]: number }?,
	wait: number, stun: number, -- секунды в люке и секунды оглушения
	mood: string, seenAt: number, close: boolean, dropAt: number,
}
-- Что дроны знают о роботе в этот шаг. hidden: робота не видно совсем (склад, кусты, дым).
export type View = {
	x: number, z: number, yaw: number, alert: number, power: number, hidden: boolean,
	freeze: boolean?, alarm: boolean?, jammer: boolean?, marked: boolean?, decoy: { number }?, slow: number?,
}
export type Puddle = { x: number, z: number, till: number }
export type Pack = {
	clock: number, drones: { Drone }, puddles: { Puddle }, closed: { [number]: boolean },
	path: { { number } }, last: { number }?, fields: { [string]: { [number]: number } }, nextFields: number, roll: () -> number,
}

local Drones = {}
local N, CELL = Chase.N, Chase.CELL
local WIDE = N * CELL -- ширина карты вместе с туннелем

Drones.KINDS = {
	hound = { id = "hound", name = "Гончая", speed = 1, size = 1 }, -- едет прямо за тобой
	ambush = { id = "ambush", name = "Засадник", speed = 1.05, size = 1 }, -- перехватывает впереди
	guard = { id = "guard", name = "Сторож", speed = 0.95, size = 1 }, -- сторожит свой квартал
	heavy = { id = "heavy", name = "Бульдозер", speed = 0.7, size = 1.6 }, -- медленный, но широкий
	sniffer = { id = "sniffer", name = "Нюхач", speed = 0.9, size = 0.9 }, -- идёт по следу
	sticky = { id = "sticky", name = "Липучка", speed = 0.8, size = 1.1 }, -- оставляет лужи
	flyer = { id = "flyer", name = "Летун", speed = 0.5, size = 1, flies = true }, -- летит над крышами
	boss = { id = "boss", name = "Командир", speed = 0.85, size = 1.5 }, -- рядом с ним дроны быстрее
} :: { [string]: Kind }
Drones.ORDER = { "hound", "ambush", "guard", "heavy", "hound", "sniffer", "sticky", "flyer" }
Drones.HOMES = { { 5, 5 }, { N - 6, N - 6 }, { N - 6, 5 }, { 5, N - 6 } }

Drones.SIGHT = 8 -- на столько клеток дрон видит вдоль улицы
Drones.MEMORY = 5 -- столько секунд помнит, где видел робота
Drones.LIMIT = 26.2 -- быстрее не едет никто: у пустого робота 27.2
Drones.STUN = 4
Drones.BOSS_REACH = 55
Drones.PUDDLE_EVERY, Drones.PUDDLE_TIME, Drones.PUDDLES = 3.5, 12, 8
local PATH = 80 -- столько клеток следа помнит Нюхач

local function key(i: number, j: number): number
	return j * N + i % N
end

-- roll: случайное число от 0 до 1.
function Drones.new(roll: () -> number): Pack
	return { clock = 0, drones = {}, puddles = {}, closed = {}, path = {}, last = nil, fields = {}, nextFields = 0, roll = roll }
end

function Drones.sendHome(d: Drone, wait: number)
	d.i, d.j = d.home[1], d.home[2]
	d.ti, d.tj = d.i, d.j
	d.x, d.z = Chase.world(d.i, d.j)
	d.wait, d.stun, d.close, d.mood, d.seenAt, d.roam = wait, 0, false, "hatch", -math.huge, nil
end

function Drones.add(pack: Pack, id: string?): Drone
	local n = #pack.drones
	local d: Drone = {
		kind = Drones.KINDS[id or Drones.ORDER[n % #Drones.ORDER + 1]],
		x = 0, z = 0, yaw = 0, i = 0, j = 0, ti = 0, tj = 0,
		home = Drones.HOMES[n % #Drones.HOMES + 1], roam = nil,
		wait = 0, stun = 0, mood = "hatch", seenAt = -math.huge, close = false, dropAt = 0,
	}
	Drones.sendHome(d, 2)
	table.insert(pack.drones, d)
	return d
end

-- Видно ли вдоль улицы от одной клетки до другой.
function Drones.sight(i: number, j: number, a: number, b: number, far: number, closed: { [number]: boolean }?): boolean
	if (i ~= a and j ~= b) or math.abs(i - a) + math.abs(j - b) > far then
		return false
	end
	local di, dj = math.sign(a - i), math.sign(b - j)
	while i ~= a or j ~= b do
		i += di
		j += dj
		if not Chase.open(i, j) or (closed and closed[key(i, j)]) then
			return false
		end
	end
	return true
end

-- Робот въехал в дрона сзади: смотрят в одну сторону, и робот позади.
function Drones.behind(d: Drone, x: number, z: number, yaw: number): boolean
	local fx, fz = -math.sin(d.yaw), -math.cos(d.yaw)
	return -math.sin(yaw) * fx - math.cos(yaw) * fz > 0.4 and (d.x - x) * fx + (d.z - z) * fz > 0
end

function Drones.stun(d: Drone)
	d.stun, d.close, d.mood = Drones.STUN, false, "stun"
end

local function inDepot(x: number, z: number): boolean
	return math.abs(x) < CELL * 1.5 + 2 and math.abs(z) < CELL * 1.5 + 2
end

-- Куда бродить, когда робота не видно: сторож по своему кварталу, остальные недалеко от места, где робот.
local function patrol(pack: Pack, d: Drone): { [number]: number }
	local roam = d.roam
	if roam and Chase.distance(roam, d.i, d.j) > 0 then
		return roam
	end
	local around = if d.kind.id == "guard" or not pack.last then d.home else pack.last
	local cells = Chase.cells()
	for _ = 1, 60 do
		local c = cells[math.min(math.floor(pack.roll() * #cells) + 1, #cells)]
		if math.abs(c[1] - around[1]) + math.abs(c[2] - around[2]) < 11 and not Chase.depot(c[1], c[2]) then
			roam = Chase.field(c[1], c[2])
			break
		end
	end
	d.roam = roam or Chase.field(d.home[1], d.home[2])
	return d.roam :: any
end

-- Нюхач: если стоит на следе, идёт по следу дальше.
local function sniff(pack: Pack, d: Drone): { number }?
	for n = #pack.path - 1, 1, -1 do
		local at, to = pack.path[n], pack.path[n + 1]
		if at[1] == d.i and at[2] == d.j and math.abs(at[1] - to[1]) + math.abs(at[2] - to[2]) == 1 and not Chase.depot(to[1], to[2]) then
			return to
		end
	end
	return nil
end

local function think(pack: Pack, d: Drone, view: View, pi: number, pj: number)
	local fields = pack.fields
	local far = Chase.distance(fields.player, d.i, d.j)
	local all = view.alert >= 5 or view.alarm == true -- на пятой тревоге и под сиреной все знают, где робот
	local sees = not view.hidden and (all or far <= 2 or Drones.sight(d.i, d.j, pi, pj, if view.marked then Drones.SIGHT * 2 else Drones.SIGHT, pack.closed))
	if sees then
		d.seenAt = pack.clock
	end
	local field, flee, straight = nil :: { [number]: number }?, false, nil :: { number }?
	if view.jammer and not view.hidden then
		d.mood, field, flee = "flee", fields.player, true
	elseif view.decoy then
		d.mood, field = "search", fields.decoy
	elseif sees and (d.kind.id ~= "guard" or all or far <= 9) then
		d.mood = "chase"
		field = if d.kind.id == "ambush" and far > 4 then fields.ahead else fields.player
		if d.kind.id == "sniffer" and far > 3 then
			straight = sniff(pack, d)
		end
	elseif (d.kind.id :: string) == "sniffer" and not view.hidden then
		d.mood = "calm"
		straight = sniff(pack, d)
		field = if straight then nil else fields.trail
	elseif pack.clock - d.seenAt < Drones.MEMORY and fields.last and Chase.distance(fields.last, d.i, d.j) > 0 then
		d.mood, field = "search", fields.last
	else
		d.mood = "calm"
	end
	if straight and not pack.closed[key(straight[1], straight[2])] then
		d.ti, d.tj = straight[1], straight[2]
		return
	end
	local way = field or patrol(pack, d)
	local best, score = nil :: { number }?, math.huge
	for _, to in Chase.neighbors(d.i, d.j) do
		if Chase.depot(to[1], to[2]) or pack.closed[key(to[1], to[2])] then
			continue
		end
		local s = Chase.distance(way, to[1], to[2])
		s = (if flee then -s else s) + pack.roll() * 0.5
		-- Не толпимся: в клетку, куда уже едет другой, лучше не ехать, если есть обход.
		for _, other in pack.drones do
			if other ~= d and other.wait <= 0 and not other.kind.flies and other.ti == to[1] and other.tj == to[2] then
				s += 2.5
			end
		end
		if s < score then
			best, score = to, s
		end
	end
	if best then
		d.ti, d.tj = best[1], best[2]
	end
end

function Drones.step(pack: Pack, dt: number, view: View)
	local clock = pack.clock + dt
	pack.clock = clock
	local pi, pj = Chase.cell(view.x, view.z)
	pi %= N
	local path = pack.path
	local tail = path[#path]
	if not tail or tail[1] ~= pi or tail[2] ~= pj then
		table.insert(path, { pi, pj })
		if #path > PATH then
			table.remove(path, 1)
		end
	end
	if clock >= pack.nextFields then
		pack.nextFields = clock + 0.25
		local fields = pack.fields
		fields.player = Chase.field(pi, pj)
		-- Засадник целит на три клетки вперёд по ходу робота.
		local ai, aj = pi, pj
		for n = 3, 1, -1 do
			local i, j = Chase.cell(view.x - math.sin(view.yaw) * CELL * n, view.z - math.cos(view.yaw) * CELL * n)
			if Chase.open(i, j) and not Chase.depot(i, j) then
				ai, aj = i % N, j
				break
			end
		end
		fields.ahead = Chase.field(ai, aj)
		if not view.hidden then
			pack.last = { pi, pj }
			fields.last = fields.player
		end
		-- Середина следа: сюда едет Нюхач, пока не встал на след.
		local old = path[math.max(#path - 14, 1)]
		fields.trail = if Chase.depot(old[1], old[2]) then fields.player else Chase.field(old[1], old[2])
		fields.decoy = if view.decoy then Chase.field(view.decoy[1], view.decoy[2]) else nil :: any
	end
	for n = #pack.puddles, 1, -1 do
		if clock > pack.puddles[n].till then
			table.remove(pack.puddles, n)
		end
	end

	local base = Chase.SPEED[view.alert] * view.power * (view.slow or 1)
	local limit = Drones.LIMIT * (view.slow or 1)
	local boss: Drone? = nil
	for _, d in pack.drones do
		if d.kind.id == "boss" and d.wait <= 0 and d.stun <= 0 then
			boss = d
		end
	end
	for _, d in pack.drones do
		if d.wait > 0 then
			d.wait -= dt
			d.mood = if d.wait > 0 then "hatch" else "calm"
			continue
		elseif view.freeze then
			d.mood = "ice"
			continue
		elseif d.stun > 0 then
			d.stun -= dt
			d.mood = if d.stun > 0 then "stun" else "calm"
			continue
		end
		local speed = base * d.kind.speed
		if boss and boss ~= d and (d.x - boss.x) ^ 2 + (d.z - boss.z) ^ 2 < Drones.BOSS_REACH ^ 2 then
			speed *= 1.12
		end
		speed = math.min(speed, limit)
		if view.alarm then
			speed *= 1.3
		elseif view.jammer then
			speed *= 0.65
		end
		local left = speed * dt
		if d.kind.flies then
			-- Летит по прямой. На склад не залетает, без цели кружит над домом.
			local gx, gz = view.x, view.z
			d.mood = "chase"
			if view.hidden or view.jammer then
				local hx, hz = Chase.world(d.home[1], d.home[2])
				gx, gz = hx + math.cos(clock * 0.4) * 40, hz + math.sin(clock * 0.4) * 40
				d.mood = if view.jammer then "flee" else "calm"
			elseif view.decoy then
				gx, gz = Chase.world(view.decoy[1], view.decoy[2])
				d.mood = "search"
			end
			local dx, dz = gx - d.x, gz - d.z
			local far = math.sqrt(dx * dx + dz * dz)
			if far > 0.5 then
				local x, z = d.x + dx / far * math.min(left, far), d.z + dz / far * math.min(left, far)
				if not inDepot(x, z) then
					d.x, d.z = x, z
				end
				d.yaw = math.atan2(-dx, -dz)
			end
			continue
		end
		local tx, tz = Chase.world(d.ti, d.tj)
		local dx, dz = tx - d.x, tz - d.z
		if math.abs(dx) > WIDE / 2 then -- боковой туннель: едем за край, а не через всю карту
			dx -= math.sign(dx) * WIDE
		end
		local far = math.sqrt(dx * dx + dz * dz)
		if far > left then
			d.x += dx / far * left
			if math.abs(d.x) > WIDE / 2 then -- выехал за край: появляется с другой стороны
				d.x -= math.sign(d.x) * WIDE
			end
			d.z += dz / far * left
			d.yaw = math.atan2(-dx, -dz)
		else
			d.x, d.z, d.i, d.j = tx, tz, d.ti, d.tj
			think(pack, d, view, pi, pj)
		end
		if d.kind.id == "sticky" and clock >= d.dropAt and d.mood ~= "calm" then
			d.dropAt = clock + Drones.PUDDLE_EVERY
			table.insert(pack.puddles, { x = d.x, z = d.z, till = clock + Drones.PUDDLE_TIME })
			if #pack.puddles > Drones.PUDDLES then
				table.remove(pack.puddles, 1)
			end
		end
	end
end

return Drones
