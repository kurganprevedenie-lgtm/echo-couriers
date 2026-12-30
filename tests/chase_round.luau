-- «Облаву» можно пройти на каждой сложности. Запуск: luau -O2 --codegen tests/chase_round.luau
-- Простой водитель объезжает дронов и включает хорошие предметы, если они лежат на пути. Кустами, лавками и люками
-- он не пользуется, то есть играет хуже человека. Если он не победил за несколько попыток, раунд слишком трудный.
-- Здесь же проверяем, что посылки и предметы лежат там, куда можно доехать.
local Chase = require("../src/shared/Chase")
local Drones = require("../src/shared/ChaseDrones")
local Places = require("../src/shared/ChasePlaces")
local Rules = require("../src/shared/ChaseRules")

local N, CELL, HALF = Chase.N, Chase.CELL, Chase.N // 2
local DT, ECHO_DELAY = 0.05, 8
local PACE = 0.85 * 32 * 0.97 -- пустой робот: на поворотах теряет, рывками навёрстывает
-- Чем выше тревога, тем меньше груза за раз: пустой робот быстрее дронов, гружёный нет.
local LOAD = { 5, 4, 3, 2, 1 }
local function key(i: number, j: number): number
	return j * N + i % N
end

-- Предметы: те же правила, что в ChaseMode.freeCell.
local cells = Chase.cells()
local home = Chase.field(HALF, HALF - 2)
local taken = {}
for _, p in Places.all do
	taken[key(p.i, p.j)] = true
	assert(Chase.distance(home, p.i, p.j) < 9999, `{p.kind}: не доехать`)
end
local spots = {}
for _, c in cells do
	if not taken[key(c[1], c[2])] and math.abs(c[1] - HALF) + math.abs(c[2] - HALF) > 4 then
		table.insert(spots, c)
		local x, z = Chase.world(c[1], c[2])
		assert(Chase.distance(home, c[1], c[2]) < 9999, `клетка {c[1]} {c[2]} отрезана от склада`)
		assert(not Chase.blocked(x, z, 2.2), "посылка в стене: робот её не заденет")
	end
end
local need = Chase.PARCELS + 36 + 32
assert(#spots > need * 1.5, `свободных клеток {#spots}, а вещей {need}`)

local function round(level: any, seed: number): (boolean, number, number)
	local function roll(): number
		seed = seed * 48271 % 2147483647
		return seed / 2147483647
	end
	local function pick(n: number): number
		return math.min(math.floor(roll() * n) + 1, n)
	end
	local used, parcels = {}, {}
	local function freeCell(): { number }
		while true do
			local c = spots[pick(#spots)]
			if not used[key(c[1], c[2])] then
				used[key(c[1], c[2])] = true
				return c
			end
		end
	end
	for _, kind in Rules.deal(Chase.PARCELS) do
		table.insert(parcels, { cell = freeCell(), kind = kind })
	end
	local goods: { [number]: string } = {}
	for n = 0, 35 do
		local c = freeCell()
		goods[key(c[1], c[2])] = Chase.GOOD[n % #Chase.GOOD + 1]
	end
	local effects: { [string]: number } = {}
	local pocket: string? = nil
	local decoy: { number }? = nil
	local shop = true -- мастерская чинит один раз
	local pack = Drones.new(roll)
	local clock, lives, delivered, safe, boss = 0, level.lives, 0, 3, false
	local carried: { any } = {}
	local x, z, yaw = 0, 0, 0
	local function has(kind: string): boolean
		return (effects[kind] or 0) > clock
	end
	local at, to = { HALF, HALF }, { HALF, HALF }
	local trail = {}

	-- Куда ехать из этой клетки: кратчайший путь, но клетки возле дронов дорогие.
	local function think(): { number }
		local goals = {}
		local back = #carried >= LOAD[Chase.alert(delivered)] or (#carried > 0 and #parcels == 0)
		if back then
			for i = -1, 1 do
				for j = -1, 1 do
					goals[key(HALF + i, HALF + j)] = true
				end
			end
		else
			if lives == 1 and shop then
				for _, p in Places.all do
					if p.kind == "shop" then
						goals[key(p.i, p.j)] = true
					end
				end
			end
			for _, p in parcels do
				goals[key(p.cell[1], p.cell[2])] = true
			end
		end
		local speed = PACE * Rules.load(carried)
		local threat: { { number } } = {}
		for _, d in pack.drones do
			if d.wait <= 1 and not has("freeze") and not has("smoke") and not has("jammer") and not has("phantom") then
				table.insert(threat, { d.x, d.z, if d.kind.flies then 0.7 else 1, Chase.SPEED[Chase.alert(delivered)] * d.kind.speed * level.speed })
			end
		end
		local ghost = trail[#trail - math.floor(ECHO_DELAY / DT)]
		if ghost then
			table.insert(threat, { ghost[1], ghost[2], 0.6, 10 })
		end
		local cost, from, done = { [key(at[1], at[2])] = 0 }, {}, {}
		local open = { { at[1] % N, at[2] } }
		local depth = { [key(at[1], at[2])] = 0 }
		while #open > 0 do
			local best, bi = math.huge, 1
			for n, c in open do
				local v = cost[key(c[1], c[2])]
				if v < best then
					best, bi = v, n
				end
			end
			local c = open[bi]
			open[bi] = open[#open]
			open[#open] = nil
			local k = key(c[1], c[2])
			if done[k] then
				continue
			end
			done[k] = true
			if goals[k] and depth[k] > 0 then
				while from[k] and depth[from[k][3]] > 0 do
					k = from[k][3]
				end
				return { k % N, k // N }
			end
			for _, to in Chase.neighbors(c[1], c[2]) do
				local kk = key(to[1], to[2])
				if done[kk] then
					continue
				end
				local steps = depth[k] + 1
				local price = if goods[kk] then 0.4 else 1 -- хороший предмет стоит небольшого крюка
				if steps < 12 and not Chase.depot(to[1], to[2]) then
					local px, pz = Chase.world(to[1], to[2])
					local when = steps * CELL / speed
					for _, t in threat do
						local far = math.sqrt((t[1] - px) ^ 2 + (t[2] - pz) ^ 2) - t[4] * when * 0.8 -- докуда дрон успеет доехать
						if far < 26 then
							price += (26 - math.max(far, -10)) * 0.9 * t[3] / math.sqrt(steps)
						end
					end
				end
				local total = cost[k] + price
				if not cost[kk] or total < cost[kk] then
					cost[kk], from[kk], depth[kk] = total, { c[1], c[2], k }, steps
					table.insert(open, { to[1] % N, to[2] })
				end
			end
		end
		return at
	end

	while clock < 1200 do
		clock += DT
		-- Едем к середине следующей клетки.
		local tx, tz = Chase.world(to[1], to[2])
		if tx - x > Chase.SIZE / 2 then
			x += Chase.SIZE
		elseif tx - x < -Chase.SIZE / 2 then
			x -= Chase.SIZE
		end
		local dx, dz = tx - x, tz - z
		local far, left = math.sqrt(dx * dx + dz * dz), PACE * Rules.load(carried) * (if has("turbo") then 1.45 else 1) * DT
		if far > left then
			x, z, yaw = x + dx / far * left, z + dz / far * left, math.atan2(-dx, -dz)
		else
			x, z = tx, tz
			at = to
			for n = #parcels, 1, -1 do
				local p = parcels[n]
				if p.cell[1] == at[1] and p.cell[2] == at[2] and #carried < Chase.CARRY then
					table.insert(carried, p)
					table.remove(parcels, n)
				end
			end
			local good = goods[key(at[1], at[2])]
			if good then
				goods[key(at[1], at[2])] = nil
				if good == "life" then
					lives = math.min(lives + 1, 5)
				elseif Chase.ITEMS[good].keep and not pocket then
					pocket = good
				elseif Chase.ITEMS[good].time > 0 then
					effects[good] = clock + Chase.ITEMS[good].time
				end
			end
			local place = Places.at(at[1], at[2])
			if place and place.kind == "shop" and shop then
				shop, lives = false, math.min(lives + 1, 5)
			end
			if Chase.depot(at[1], at[2]) and #carried > 0 then
				delivered += #carried
				table.clear(carried)
				if delivered >= Chase.PARCELS then
					return true, delivered, clock
				end
			end
			to = think()
		end
		table.insert(trail, { x, z })
		local alert = Chase.alert(delivered)
		while #pack.drones < math.max(math.floor(Chase.DRONES[alert] * level.drones + 0.5), 1) + (if boss then 1 else 0) do
			Drones.add(pack)
		end
		if alert == 5 and not boss then
			boss = true
			Drones.add(pack, "boss")
		end
		local ci, cj = Chase.cell(x, z)
		if pocket and clock >= safe then -- карман бережём, пока дрон не рядом
			for _, d in pack.drones do
				if d.wait <= 0 and (d.x - x) ^ 2 + (d.z - z) ^ 2 < 18 ^ 2 then
					if pocket == "decoy" then
						decoy = { ci % N, cj }
					elseif pocket == "spring" then
						safe = clock + 0.7 -- прыжок через стену: пока летит, не поймать
					end
					effects[pocket :: string] = clock + Chase.ITEMS[pocket :: string].time
					pocket = nil
					break
				end
			end
		end
		Drones.step(pack, DT, { x = x, z = z, yaw = yaw, alert = alert, power = level.speed, hidden = Chase.depot(ci % N, cj) or has("smoke"), freeze = has("freeze"), jammer = has("jammer"), slow = if has("watch") then 0.45 else 1,
			decoy = if has("decoy") then decoy else nil } :: any)
		if clock >= safe and not has("freeze") and not has("phantom") then
			for _, d in pack.drones do
				local reach = 2.4 + 1.6 * d.kind.size
				if d.wait <= 0 and d.stun <= 0 and (d.x - x) ^ 2 + (d.z - z) ^ 2 < reach ^ 2 then
					if has("jammer") or has("shield") then
						if not has("jammer") then
							effects.shield = 0
						end
						Drones.sendHome(d, 4)
						continue
					end
					lives -= 1
					if lives == 0 then
						return false, delivered, clock
					end
					for _, p in carried do -- груз рассыпается неподалёку
						p.cell = freeCell()
						table.insert(parcels, p)
					end
					table.clear(carried)
					table.clear(trail)
					x, z, at, to, safe = 0, 0, { HALF, HALF }, { HALF, HALF }, clock + 3
					for n, other in pack.drones do
						Drones.sendHome(other, 1 + n * 0.2)
					end
					break
				end
			end
		end
	end
	return false, delivered, clock
end

local TRIES = 12
local only = ... -- easy, normal или hard: проверить одну сложность
for _, level in Rules.LEVELS do
	if only and only ~= level.id then
		continue
	end
	local won, best, tries, quick = false, 0, 0, 0
	while tries < TRIES and not won do
		tries += 1
		local ok, delivered, clock = round(level, 1000 + tries * 7919)
		best = math.max(best, delivered)
		won, quick = ok, clock
	end
	assert(won, `{level.name}: водитель не прошёл за {tries} попыток, лучшая {best} из {Chase.PARCELS}`)
	print(`{level.name}: пройдена с попытки {tries}, {math.floor(quick)} с`)
end
print("chase round OK")
