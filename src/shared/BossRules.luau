-- Битва с боссом в конце смены (klarik9107): где она идёт, атаки, заряды, сердца. Без Roblox API, тест tests/boss.luau.
-- Три фазы. Как побить босса, у каждого своё: это в BossWays.luau. Здесь общее: атаки, сердца, броня, залп эхо между фазами.
-- Рывок спасает от любой атаки. Кончились сердца: босс отдыхает, можно попробовать ещё раз или ехать дальше.
local Level = require("./Level")
local Config = require("./Config")
local Driving = require("./Driving")

local BossRules = {}

BossRules.PHASES = 3
BossRules.HEARTS = 4
BossRules.MAX_HEARTS = 6 -- после каждой неудачи даём ещё одно
BossRules.ARENA = 46 -- радиус арены
BossRules.BODY = 7.5 -- радиус босса: сквозь него не проехать
BossRules.SAFE = 1.6 -- секунды без ударов после удара
BossRules.BREAK = 4.2 -- залп эхо между фазами
BossRules.FLY = 0.55 -- сколько удар летит до босса
BossRules.CAR = 1.7 -- машина для ударов чуть меньше, чем на вид: спорные случаи в пользу игрока
local CELL = 3

export type Spot = { x: number, z: number }
export type Arena = { x: number, z: number, r: number, cells: { Spot }, start: Spot, yaw: number }

local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end
BossRules.far = far

-- Можно ли ехать по прямой: по дороге нет стен.
local function clear(ax: number, az: number, bx: number, bz: number): boolean
	local n = math.max(math.ceil(far(ax, az, bx, bz) / 1.5), 1)
	for i = 0, n do
		if Level.blocked(ax + (bx - ax) * i / n, az + (bz - az) * i / n, Config.Radius + 0.4) then
			return false
		end
	end
	return true
end

local function open(x: number, z: number): boolean
	return not Level.blocked(x, z, Config.Radius + 0.9) and Level.inMoving(x, z, 3) == nil
end

-- Место битвы: куда выйти боссу, чтобы вокруг было просторно и всё достижимо. Для каждой карты считается само.
function BossRules.arena(): Arena
	local half = Level.size / 2 - 6
	local free: { [number]: { [number]: boolean } } = {}
	local n = math.floor(half / CELL)
	for i = -n, n do
		free[i] = {}
		for j = -n, n do
			free[i][j] = open(i * CELL, j * CELL)
		end
	end
	local reach = math.floor(BossRules.ARENA / CELL)
	local best, bi, bj = -1, 0, 0
	-- Середина босса может стоять и на крыше: он большой. Считаем, сколько дороги вокруг, рядом дорога ценнее.
	for i = -n + 8, n - 8, 2 do
		for j = -n + 8, n - 8, 2 do
			local score = 0
			for a = -reach, reach, 2 do
				for b = -reach, reach, 2 do
					local d = math.sqrt(a * a + b * b)
					if d <= reach and d > 3 and free[i + a] and free[i + a][j + b] then
						score += if d < 9 then 1.6 else 1
					end
				end
			end
			score -= math.sqrt(i * i + j * j) * 0.12 -- при равенстве ближе к середине карты
			if score > best then
				best, bi, bj = score, i, j
			end
		end
	end
	local cx, cz = bi * CELL, bj * CELL
	-- Клетки арены, связанные друг с другом. Берём самый большой кусок.
	local seen: { [number]: boolean } = {}
	local function key(i: number, j: number): number
		return i * 4096 + j
	end
	local function good(i: number, j: number): boolean
		local d = far(i * CELL, j * CELL, cx, cz)
		return free[i] ~= nil and free[i][j] == true and d < BossRules.ARENA - 3 and d > BossRules.BODY + 3
	end
	local cells: { Spot } = {}
	for i = bi - reach, bi + reach do
		for j = bj - reach, bj + reach do
			if good(i, j) and not seen[key(i, j)] then
				local group: { Spot }, queue, head = {}, { { i, j } }, 1
				seen[key(i, j)] = true
				while head <= #queue do
					local a, b = queue[head][1], queue[head][2]
					head += 1
					table.insert(group, { x = a * CELL, z = b * CELL })
					for _, s in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
						local c, d = a + s[1], b + s[2]
						if good(c, d) and not seen[key(c, d)] then
							seen[key(c, d)] = true
							table.insert(queue, { c, d })
						end
					end
				end
				if #group > #cells then
					cells = group
				end
			end
		end
	end
	-- Старт к югу от босса, подальше: так его видно целиком.
	local start, value = cells[1], -math.huge
	for _, c in cells do
		local v = (c.z - cz) - math.abs(c.x - cx) * 0.7 - math.abs(far(c.x, c.z, cx, cz) - 30)
		if v > value then
			start, value = c, v
		end
	end
	return { x = cx, z = cz, r = BossRules.ARENA, cells = cells, start = start, yaw = math.atan2(start.x - cx, start.z - cz) }
end

-- Атаки. warn: сколько секунд видна метка до удара. Числа растут с фазой, см. attack().
-- slam: круги под игроком. rain: круги по всей арене. beam: лучи от босса. sweep: луч ведёт по кругу.
-- wave: кольцо с просветами. roll: шары катятся от босса. hunt: помощник гонится. pool: лужи остаются на полу.
export type Kind = "slam" | "rain" | "beam" | "sweep" | "wave" | "roll" | "hunt" | "pool"
export type Attack = {
	id: number, kind: Kind, born: number, hit: number, till: number, -- метка с born, бьёт с hit до till
	x: number, z: number, r: number, -- круг
	angle: number, spin: number, wide: number, -- луч и просветы
	vx: number, vz: number, -- шары и помощники
	gaps: { number }, struck: boolean,
}
-- Предмет механики: ящик, вентиль, шляпа. u: доля 0..1 (сколько закручено, сколько осталось), on: горит или занят.
export type Thing = { id: number, kind: string, x: number, z: number, y: number, r: number, u: number, on: boolean, yaw: number, vx: number, vz: number, born: number, data: any }
-- need: ударов на фазу, step: правила, goal: куда ехать (для бота и стрелки).
-- pace: во сколько раз реже атаки (где надо думать). f.w.quiet: сейчас не нападать.
export type Way = { need: number, pace: number?, setup: ((Fight) -> ())?, step: (Fight, Driving.Body, number) -> (), goal: (Fight, Driving.Body) -> (number?, number?, boolean?), strike: ((Fight, Attack) -> ())? }
export type Event = { kind: string, attack: Attack?, note: string?, x: number?, z: number?, phase: number? }
export type Fight = {
	arena: Arena, plan: { { Kind } }, random: () -> number,
	clock: number, phase: number, hp: number, hearts: number, safe: number,
	state: string, -- fight | break | won | lost
	since: number, nextAttack: number, turn: number, serial: number,
	way: Way, need: number, w: any, things: { Thing }, attacks: { Attack }, bolts: { number }, events: { Event }, hits: number, facing: number,
}

function BossRules.new(arena: Arena, plan: { { Kind } }, way: Way, hearts: number?, random: (() -> number)?): Fight
	return {
		arena = arena, plan = plan, random = random or math.random,
		clock = 0, phase = 1, way = way, need = way.need, hp = way.need, w = {}, things = {}, hearts = hearts or BossRules.HEARTS, safe = 0,
		state = "fight", since = 0, nextAttack = 2.2, turn = 0, serial = 0,
		attacks = {}, bolts = {}, events = {}, hits = 0, facing = arena.yaw,
	}
end

local function emit(f: Fight, event: Event)
	table.insert(f.events, event)
end

local function spawn(f: Fight, kind: Kind, delay: number, warn: number, lasts: number, set: { [string]: any }): Attack
	f.serial += 1
	local a: any = {
		id = f.serial, kind = kind, born = f.clock + delay, hit = f.clock + delay + warn, till = f.clock + delay + warn + lasts,
		x = f.arena.x, z = f.arena.z, r = 5, angle = 0, spin = 0, wide = 3, vx = 0, vz = 0, gaps = {}, struck = false,
	}
	for k, v in set do
		a[k] = v
	end
	table.insert(f.attacks, a)
	emit(f, { kind = "attack", attack = a })
	return a
end

local function cell(f: Fight): Spot
	return f.arena.cells[math.clamp(math.floor(f.random() * #f.arena.cells) + 1, 1, #f.arena.cells)]
end

-- Одна атака. px, pz: игрок. Возвращает, через сколько секунд можно следующую.
local function attack(f: Fight, kind: Kind, px: number, pz: number, vx: number, vz: number): number
	local cx, cz, p = f.arena.x, f.arena.z, f.phase
	local toPlayer = math.atan2(px - cx, pz - cz)
	local pi = math.pi
	if kind == "slam" then
		for i = 0, p do -- туда, где игрок скоро будет
			local lead = 0.35 * i
			spawn(f, kind, i * 0.55, 1.15, 0.25, { x = px + vx * lead, z = pz + vz * lead, r = 6.5 })
		end
		return 2.6 + p * 0.45
	elseif kind == "rain" then
		for i = 1, 5 + p * 2 do
			local c = cell(f)
			spawn(f, kind, i * 0.16, 1.3, 0.25, { x = c.x, z = c.z, r = 5 })
		end
		return 3.4
	elseif kind == "beam" then
		for i = 1, 1 + p do
			local side = (i - (2 + p) / 2) * 0.62
			spawn(f, kind, 0, 1.25, 0.45, { angle = toPlayer + side, wide = 2.6, r = f.arena.r })
		end
		return 2.7
	elseif kind == "sweep" then
		local way = if f.random() < 0.5 then -1 else 1
		for i = 1, if p == 3 then 2 else 1 do
			spawn(f, kind, 0, 1.2, 2.8, { angle = toPlayer - way * 1.15 + (i - 1) * pi, spin = way * (0.5 + p * 0.07), wide = 2.2, r = f.arena.r })
		end
		return 4.4
	elseif kind == "wave" then
		for i = 1, if p == 1 then 1 else 2 do
			-- Один просвет почти напротив игрока, второй с другой стороны.
			local a = toPlayer + (f.random() - 0.5) * 1.3
			spawn(f, kind, (i - 1) * 1.5, 0.95, f.arena.r / 19, { gaps = { a, a + pi }, wide = 0.42 - p * 0.03, spin = 19 })
		end
		return 3.6
	elseif kind == "roll" then
		local count = 5 + p
		local shift = f.random() * pi
		for i = 1, count do
			local a = shift + i * 2 * pi / count
			spawn(f, kind, 0, 0.9, 3.4, { angle = a, vx = math.sin(a) * 14, vz = math.cos(a) * 14, r = 2.3, x = cx + math.sin(a) * 7, z = cz + math.cos(a) * 7 })
		end
		return 3.6
	elseif kind == "hunt" then
		for i = 1, if p == 1 then 1 else 2 do
			local a = toPlayer + (i * 2 - 3) * 1.4
			spawn(f, kind, 0, 1.1, 5.2, { x = cx + math.sin(a) * 10, z = cz + math.cos(a) * 10, r = 2.2, spin = 10 + p * 1.2 })
		end
		return 4.2
	else -- pool
		for i = 1, 2 + p do
			local c = if i == 1 then { x = px, z = pz } else cell(f)
			spawn(f, kind, i * 0.12, 1.3, 5, { x = c.x, z = c.z, r = 5.5 })
		end
		return 3.2
	end
end

-- Где сейчас то, что движется.
function BossRules.at(a: Attack, clock: number): (number, number)
	if a.kind == "roll" then
		local t = math.max(clock - a.hit, 0)
		return a.x + a.vx * t, a.z + a.vz * t
	end
	return a.x, a.z
end
function BossRules.beam(a: Attack, clock: number): number
	return a.angle + a.spin * math.max(clock - a.hit, 0)
end
function BossRules.ring(a: Attack, clock: number): number
	return 5 + a.spin * math.max(clock - a.hit, 0)
end
local function turnTo(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

-- Попадает ли атака в точку прямо сейчас.
function BossRules.touches(f: Fight, a: Attack, x: number, z: number, body: number): boolean
	local clock = f.clock
	if clock < a.hit or clock > a.till then
		return false
	end
	local cx, cz = f.arena.x, f.arena.z
	if a.kind == "beam" or a.kind == "sweep" then
		local angle = BossRules.beam(a, clock)
		local dx, dz = x - cx, z - cz
		local along, side = dx * math.sin(angle) + dz * math.cos(angle), dx * math.cos(angle) - dz * math.sin(angle)
		return along > 0 and along < a.r and math.abs(side) < a.wide + body
	elseif a.kind == "wave" then
		local d = far(x, z, cx, cz)
		if math.abs(d - BossRules.ring(a, clock)) > 0.7 + body * 0.6 then
			return false
		end
		local here = math.atan2(x - cx, z - cz)
		for _, gap in a.gaps do
			if math.abs(turnTo(gap, here)) < a.wide - body * 0.4 / math.max(d, 8) then
				return false
			end
		end
		return true
	end
	local ax, az = BossRules.at(a, clock)
	return far(x, z, ax, az) < a.r + (if a.kind == "slam" or a.kind == "rain" or a.kind == "pool" then body * 0.3 else body)
end

-- Помощь для механик.
BossRules.cell = cell
function BossRules.note(f: Fight, name: string, x: number?, z: number?)
	emit(f, { kind = "note", note = name, x = x, z = z })
end
function BossRules.put(f: Fight, kind: string, x: number, z: number, r: number, data: any?): Thing
	f.serial += 1
	local t: Thing = { id = f.serial, kind = kind, x = x, z = z, y = 0, r = r, u = 0, on = false, yaw = 0, vx = 0, vz = 0, born = f.clock, data = data or {} }
	table.insert(f.things, t)
	return t
end
function BossRules.drop(f: Fight, t: Thing)
	local i = table.find(f.things, t)
	if i then
		table.remove(f.things, i)
	end
end
-- Свободное место: не ближе near к игроку, не ближе gap к другим предметам, от босса от low до high.
function BossRules.spot(f: Fight, px: number, pz: number, near: number, gap: number, low: number?, high: number?): Spot
	local best, value = f.arena.cells[1], -math.huge
	for _ = 1, 40 do
		local c = cell(f)
		local v = math.min(far(c.x, c.z, px, pz) - near, 0)
		for _, o in f.things do
			v += math.min(far(c.x, c.z, o.x, o.z) - gap, 0)
		end
		local d = far(c.x, c.z, f.arena.x, f.arena.z)
		v += math.min(d - (low or 0), 0) * 2 + math.min((high or 999) - d, 0) * 2
		if v > value then
			best, value = c, v
		end
		if v >= 0 then
			break
		end
	end
	return best
end
-- Механика сработала: удар летит в босса из этой точки.
function BossRules.hit(f: Fight, x: number, z: number)
	if f.hp - #f.bolts > 0 then
		table.insert(f.bolts, f.clock + BossRules.FLY)
		emit(f, { kind = "take", x = x, z = z })
	end
end
-- Дополнительная атака от механики: ошибся, получай дождь.
function BossRules.extra(f: Fight, kind: Kind, x: number, z: number, r: number, warn: number, delay: number?): Attack
	return spawn(f, kind, delay or 0, warn, if kind == "pool" then 5 else 0.25, { x = x, z = z, r = r })
end

local function sweep(f: Fight) -- убрать всё опасное
	for _, a in f.attacks do
		emit(f, { kind = "gone", attack = a })
	end
	table.clear(f.attacks)
end

-- Один шаг. body: машина игрока, её уже подвинул Driving. События для картинки и звука складываются в f.events.
function BossRules.step(f: Fight, body: Driving.Body, dt: number)
	f.clock += dt
	f.since += dt
	if f.state ~= "fight" then
		if f.state == "break" and f.since >= BossRules.BREAK then
			f.phase += 1
			f.hp = f.need
			f.state, f.since, f.nextAttack = "fight", 0, f.clock + 1.4
			f.safe = f.clock + 1
			emit(f, { kind = "phase", phase = f.phase })
		end
		return
	end
	local x, z = body.x, body.z
	local cx, cz = f.arena.x, f.arena.z
	f.facing += turnTo(f.facing, math.atan2(x - cx, z - cz)) * (1 - math.exp(-3 * dt))
	local vx, vz = -math.sin(body.yaw) * body.speed, -math.cos(body.yaw) * body.speed

	-- Своя механика босса.
	if not f.w.ready then
		f.w.ready = true
		if f.way.setup then
			f.way.setup(f)
		end
	end
	f.way.step(f, body, dt)
	for i = #f.bolts, 1, -1 do
		if f.clock >= f.bolts[i] then
			table.remove(f.bolts, i)
			f.hp -= 1
			emit(f, { kind = "bolt" })
		end
	end
	if f.hp <= 0 then
		sweep(f)
		table.clear(f.things)
		f.w = {}
		table.clear(f.bolts)
		f.since = 0
		f.state = if f.phase >= BossRules.PHASES then "won" else "break"
		emit(f, { kind = f.state, phase = f.phase })
		return
	end

	if f.clock >= f.nextAttack and not f.w.quiet then
		local list = f.plan[f.phase]
		f.turn += 1
		f.nextAttack = f.clock + attack(f, list[(f.turn - 1) % #list + 1], x, z, vx, vz) * (f.way.pace or 1)
	end
	for i = #f.attacks, 1, -1 do
		local a = f.attacks[i]
		if a.kind == "hunt" and f.clock > a.hit then
			local d = math.max(far(a.x, a.z, x, z), 0.1)
			a.x += (x - a.x) / d * a.spin * dt
			a.z += (z - a.z) / d * a.spin * dt
		end
		if not a.struck and f.clock >= a.hit then
			a.struck = true
			emit(f, { kind = "strike", attack = a })
			if f.way.strike then
				f.way.strike(f, a)
			end
		end
		if f.clock > a.till then
			table.remove(f.attacks, i)
			emit(f, { kind = "gone", attack = a })
		elseif f.clock >= f.safe and (body.dashRemaining or 0) <= 0 and BossRules.touches(f, a, x, z, BossRules.CAR) then
			f.hearts -= 1
			f.hits += 1
			f.safe = f.clock + BossRules.SAFE
			emit(f, { kind = "hurt", attack = a, x = x, z = z })
			if a.kind == "hunt" then
				table.remove(f.attacks, i)
				emit(f, { kind = "gone", attack = a })
			end
			if f.hearts <= 0 then
				sweep(f)
				f.state, f.since = "lost", 0
				emit(f, { kind = "lost" })
				return
			end
		end
	end
end

-- Машина не уезжает с арены и не заезжает в босса. true: упёрлась.
-- fromX, fromZ: где машина была до шага, туда возвращаем, если край арены в стене.
function BossRules.hold(arena: Arena, body: Driving.Body, fromX: number, fromZ: number): boolean
	local d = far(body.x, body.z, arena.x, arena.z)
	local want = math.clamp(d, BossRules.BODY + Config.Radius, arena.r)
	if want == d then
		return false
	end
	if d < 0.01 then
		body.x, body.z = arena.start.x, arena.start.z
		return true
	end
	local x, z = arena.x + (body.x - arena.x) * want / d, arena.z + (body.z - arena.z) * want / d
	if Level.blocked(x, z, Config.Radius) then
		x, z = fromX, fromZ
	end
	body.x, body.z = x, z
	body.speed = math.min(body.speed, 14)
	return true
end

-- Где встанут эхо: по кругу на краю арены, на свободной дороге, лицом к боссу.
function BossRules.seats(arena: Arena, count: number): { Spot }
	local seats: { Spot } = {}
	for i = 1, count do
		local a = arena.yaw + (i - 0.5) * 2 * math.pi / count
		local best, value = arena.cells[1], -math.huge
		for _, c in arena.cells do
			local v = far(c.x, c.z, arena.x, arena.z) - math.abs(turnTo(a, math.atan2(c.x - arena.x, c.z - arena.z))) * 30
			for _, s in seats do
				v -= if far(c.x, c.z, s.x, s.z) < 6 then 100 else 0
			end
			if v > value then
				best, value = c, v
			end
		end
		table.insert(seats, best)
	end
	return seats
end

BossRules.clear = clear
return BossRules
