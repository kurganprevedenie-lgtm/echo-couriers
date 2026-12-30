-- Правила «Облавы»: очки, серия, сложности, звёзды и сама карта. Запуск: luau tests/chase.luau
local Chase = require("../src/shared/Chase")
local Drones = require("../src/shared/ChaseDrones")
local Places = require("../src/shared/ChasePlaces")
local Rules = require("../src/shared/ChaseRules")

local normal = Rules.LEVELS[2]
local function cargo(...): any
	local list = {}
	for _, kind in { ... } do
		table.insert(list, { kind = kind })
	end
	return list
end

-- 1. Полный кузов дороже, чем те же посылки по одной.
do
	local one, all = Rules.new(), Rules.new()
	local apart = 0
	for n = 1, 5 do
		apart += Rules.sell(one, cargo("usual"), n * 1000, normal) -- серия каждый раз сгорает
	end
	local together = Rules.sell(all, cargo("usual", "usual", "usual", "usual", "usual"), 10, normal)
	assert(apart == 500 and together == 700, `{apart} {together}`)
	assert(Rules.sell(all, {}, 11, normal) == 0 and all.streak == 1, "пустая сдача ничего не меняет")
end

-- 2. Серия растёт, пока успеваешь, и не больше x2.
do
	local s = Rules.new()
	assert(Rules.sell(s, cargo("usual"), 0, normal) == 100)
	assert(Rules.sell(s, cargo("usual"), 29, normal) == 125)
	assert(Rules.sell(s, cargo("usual"), 80, normal) == 100, "серия сгорела")
	for n = 1, 9 do
		Rules.sell(s, cargo("usual"), 80 + n, normal)
	end
	assert(Rules.multiplier(s.streak) == 2 and s.best == 10)
	assert(Rules.streakLeft(Rules.new(), 0) == 0)
end

-- 3-6. Особые посылки.
do
	assert(Rules.value({ kind = "gold" }, 0) == 300)
	local fragile = { kind = "fragile" } :: Rules.Cargo
	assert(Rules.value(fragile, 0) == 200)
	assert(Rules.crack({ fragile, { kind = "gold" } }) == 1 and Rules.value(fragile, 0) == 50)
	assert(Rules.crack({ fragile }) == 0, "второй раз не трескается")
	assert(Rules.value({ kind = "urgent", due = 40 }, 40) == 300 and Rules.value({ kind = "urgent", due = 40 }, 41) == 100)
	assert(Rules.load(cargo("heavy")) < Rules.load(cargo("usual")) and Rules.load({}) == 1)
	assert(Rules.load(cargo("heavy", "heavy", "heavy", "heavy", "heavy")) == 0.7)
	local count = {}
	for _, kind in Rules.deal(Chase.PARCELS) do
		assert(Rules.KINDS[kind], kind)
		count[kind] = (count[kind] or 0) + 1
	end
	assert(count.gold == 3 and count.urgent == 3 and count.heavy == 3 and count.fragile == 6 and count.usual == 15)
end

-- 7-9. «На волоске», сложности, звёзды.
do
	local s = Rules.new()
	assert(Rules.near(s, normal) == 25 and s.points == 25 and s.near == 1)
	for n = 2, #Rules.LEVELS do
		local easy, hard = Rules.LEVELS[n - 1], Rules.LEVELS[n]
		assert(hard.drones > easy.drones and hard.speed > easy.speed and hard.lives < easy.lives and hard.points > easy.points)
	end
	for _, level in Rules.LEVELS do
		-- Самый быстрый дрон не быстрее пустого робота (0.85 от 32), иначе не убежать.
		assert(Chase.SPEED[5] * level.speed * 1.05 < 0.85 * 32, level.id)
		local base = Rules.base(Chase.PARCELS) * level.points
		local function stars(share: number, won: boolean): number
			local score = Rules.new()
			score.points = math.ceil(base * share)
			return Rules.stars(score, won, Chase.PARCELS, level)
		end
		assert(stars(0.5, true) == 1 and stars(1.15, true) == 2 and stars(1.6, true) == 3 and stars(9, false) == 0)
	end
	-- Три звезды достижимы: полный кузов и серия.
	local best, list = Rules.new(), Rules.deal(Chase.PARCELS)
	for trip = 0, 5 do
		local load = {}
		for n = 1, 5 do
			table.insert(load, { kind = list[trip * 5 + n], due = 1e9 })
		end
		Rules.sell(best, load, trip * 25, normal)
	end
	assert(Rules.stars(best, true, Chase.PARCELS, normal) == 3, best.points)
end

-- 10. Числа пишутся с пробелами.
assert(Rules.write(0) == "0" and Rules.write(999) == "999" and Rules.write(12345) == "12 345" and Rules.write(1000000) == "1 000 000")

-- Карта: из любой свободной клетки можно доехать до любой другой в обход склада.
do
	local field = Chase.field(1, 1)
	for _, c in Chase.cells() do
		assert(Chase.depot(c[1], c[2]) or Chase.distance(field, c[1], c[2]) < 9999, `клетка {c[1]} {c[2]} отрезана`)
	end
end

-- 11-20. Дроны.
do
	local seed = 77
	local function roll(): number
		seed = seed * 48271 % 2147483647
		return seed / 2147483647
	end
	local center = Chase.N // 2
	assert(Drones.sight(5, 5, 6, 5, 8) and not Drones.sight(5, 5, 6, 6, 8), "видно только вдоль улицы")
	assert(not Drones.sight(5, 5, 6, 5, 8, { [5 * Chase.N + 6] = true }), "закрытые ворота не просвечивают")

	-- Робот катается по кругу по случайным улицам, а стая его ловит.
	local function run(alert: number, more: any, seconds: number, check: ((any, any) -> ())?): (any, { [string]: boolean })
		local pack = Drones.new(roll)
		for _ = 1, 8 do
			Drones.add(pack)
		end
		if alert == 5 then
			Drones.add(pack, "boss")
		end
		local at, to = { 11, 11 }, { 11, 11 }
		local x, z = Chase.world(11, 11)
		local yaw, moods = 0, {}
		for _ = 1, seconds * 20 do
			local tx, tz = Chase.world(to[1], to[2])
			local dx, dz = tx - x, tz - z
			local far = math.sqrt(dx * dx + dz * dz)
			if far < 1 then
				local ways = {}
				for _, c in Chase.neighbors(to[1], to[2]) do
					if (c[1] ~= at[1] or c[2] ~= at[2]) and math.abs(c[1] - to[1]) <= 1 and not Chase.depot(c[1], c[2]) then
						table.insert(ways, c)
					end
				end
				at, to = to, if #ways > 0 then ways[math.min(math.floor(roll() * #ways) + 1, #ways)] else at
			else
				x += dx / far
				z += dz / far
				yaw = math.atan2(-dx, -dz)
			end
			local view = { x = x, z = z, yaw = yaw, alert = alert, power = 1, hidden = false }
			for name, value in more do
				(view :: any)[name] = value
			end
			local was = {}
			for d in pack.drones do
				was[d] = { pack.drones[d].x, pack.drones[d].z }
			end
			Drones.step(pack, 0.05, view)
			for n, d in pack.drones do
				moods[d.mood] = true
				local moved = math.sqrt((d.x - was[n][1]) ^ 2 + (d.z - was[n][2]) ^ 2)
				assert(moved < Drones.LIMIT * 1.31 * 0.05 + 0.01 or moved > Chase.SIZE - 40, `{d.kind.id} прыгнул на {moved}`)
				local i, j = Chase.cell(d.x, d.z)
				if not d.kind.flies then
					assert(Chase.open(i, j), `{d.kind.id} въехал в стену`)
				end
				assert(not Chase.depot(i, j), `{d.kind.id} заехал на склад`)
				if check then
					check(d, { x = x, z = z })
				end
			end
		end
		return pack, moods
	end

	local pack, moods = run(1, {}, 60)
	assert(moods.hatch and moods.chase and moods.search and moods.calm, "дроны видят, теряют и бродят")
	assert(#pack.path <= 81 and #pack.puddles <= Drones.PUDDLES)
	-- На пятой тревоге робота находят все, лужи появляются.
	local met, dropped = {}, false
	run(5, {}, 150, function(d, at)
		if (d.x - at.x) ^ 2 + (d.z - at.z) ^ 2 < 12 ^ 2 then
			met[d.kind.id] = true
		end
		dropped = dropped or d.dropAt > 0
	end)
	for _, id in { "hound", "ambush", "guard", "sniffer", "flyer" } do
		assert(met[id], id .. " так и не догнал")
	end
	assert(dropped, "Липучка не оставила луж")
	-- Мороз держит на месте, спрятавшегося робота никто не преследует.
	local _, frozen = run(3, { freeze = true }, 5)
	assert(frozen.ice and not frozen.chase)
	local _, hidden = run(3, { hidden = true }, 20)
	assert(not hidden.chase and hidden.calm)
	local _, scared = run(3, { jammer = true }, 10)
	assert(scared.flee and not scared.chase)
	-- Закрытые клетки дроны объезжают.
	local shut = Drones.new(roll)
	local d = Drones.add(shut)
	local home = Chase.neighbors(d.i, d.j)[1]
	shut.closed[home[2] * Chase.N + home[1]] = true
	for _ = 1, 600 do
		local x, z = Chase.world(home[1], home[2])
		Drones.step(shut, 0.05, { x = x, z = z, yaw = 0, alert = 5, power = 1, hidden = false })
		assert(not (d.ti == home[1] and d.tj == home[2]), "дрон проехал закрытые ворота")
	end
	-- Рывок сзади.
	local one = Drones.add(Drones.new(roll))
	one.x, one.z, one.yaw = 0, 0, 0 -- смотрит в -Z
	assert(Drones.behind(one, 0, 4, 0) and not Drones.behind(one, 0, -4, math.pi) and not Drones.behind(one, 0, -4, 0))
	assert(Chase.open(center, center))
end

-- 21-30. Особые места и события.
do
	local count, seen = {}, {}
	for _, p in Places.all do
		count[p.kind] = (count[p.kind] or 0) + 1
		assert(Chase.open(p.i, p.j) and not Chase.depot(p.i, p.j), `{p.kind} стоит в стене или на складе`)
		assert(not seen[p.j * Chase.N + p.i], "два места в одной клетке")
		seen[p.j * Chase.N + p.i] = true
		if p.kind == "hatch" then
			local other = Places.all[p.pair :: number]
			assert(other.kind == "hatch" and Places.all[other.pair :: number] == p, "люки не парные")
		end
	end
	assert(count.bush == 9 and count.belt == 15 and count.gate == 5 and count.stall == 4 and count.hatch == 4)
	assert(count.shop == 1 and count.switch == 1 and count.pad == 9 and count.bar == 5)

	local state = Places.new()
	local events: { string } = {}
	local function on(what: string)
		table.insert(events, what)
	end
	local function find(kind: string): Places.Place
		for _, p in Places.all do
			if p.kind == kind then
				return p
			end
		end
		error(kind)
	end
	local function stand(kind: string, seconds: number, speed: number): (Places.Place, number, number)
		local p = find(kind)
		table.clear(events)
		local px, pz = 0, 0
		for _ = 1, math.ceil(seconds * 20) do
			px, pz = Places.step(state, 0.05, { x = p.x, z = p.z, speed = speed }, function()
				return 0.5
			end, on)
		end
		return p, px, pz
	end
	local gate, shut, open = find("gate"), 0, 0
	for _ = 1, 400 do -- ворота открываются и закрываются, а робота в проёме не давят
		Places.step(state, 0.05, { x = 0, z = 0, speed = 0 }, function()
			return 0
		end, on)
		if gate.shut then
			shut += 1
			assert(Places.blocked(gate.x, gate.z, 2) and state.closed[gate.j * Chase.N + gate.i])
		else
			open += 1
			assert(not Places.blocked(gate.x, gate.z, 2))
		end
	end
	assert(shut > 100 and open > 200, `{shut} {open}`)
	for _ = 1, 100 do
		stand("gate", 0.1, 5)
		if not find("gate").shut then
			break
		end
	end
	stand("gate", 20, 5)
	assert(not gate.shut, "ворота закрылись на роботе")
	local _, px, pz = stand("belt", 0.1, 20)
	assert(math.abs(px) + math.abs(pz) > 0.4, "лента не везёт")
	stand("shop", 3, 20)
	assert(#events == 1 and events[1] == "shop", "мастерская чинит один раз")
	stand("switch", 3, 20)
	assert(#events == 1 and events[1] == "switch")
	stand("stall", 2, 20)
	assert(#events == 0, "лавка ждёт, пока робот остановится")
	local stall = stand("stall", 1.2, 0)
	assert(table.find(events, "stall"))
	Places.rest(stall, state)
	stand("stall", 2, 0)
	assert(not table.find(events, "stall"), "лавка отдыхает")
	stand("hatch", 0.1, 20)
	assert(events[1] == "hatch")
	local bar = stand("bar", 0.2, 20)
	assert(bar.shut and state.closed[bar.j * Chase.N + bar.i] and not Places.blocked(bar.x, bar.z, 2), "шлагбаум держит только дронов")
	local bush = find("bush")
	assert(Places.bush(bush.x, bush.z) and not Places.bush(0, 0))
	-- Событие приходит и уходит.
	local fresh, came = Places.new(), false
	for _ = 1, 20 * 60 do
		Places.step(fresh, 0.05, { x = 0, z = 0, speed = 0 }, function()
			return 0.99
		end, on)
		came = came or fresh.event ~= nil
	end
	assert(came and fresh.event == nil and Rules.value({ kind = "gold", double = true }, 0) == 600)
end

-- 31-40. Предметы.
do
	local listed = {}
	for _, list in { Chase.GOOD, Chase.BAD } do
		for _, kind in list do
			local info = Chase.ITEMS[kind]
			assert(info, kind)
			assert(info.good == (list == Chase.GOOD), kind)
			assert(not info.keep or info.good, "помеху в карман не кладём")
			listed[kind] = true
		end
	end
	for kind in Chase.ITEMS do
		assert(listed[kind], kind .. " нигде не лежит")
	end
	-- Приманка уводит стаю, часы её замедляют.
	local n = 5
	local function roll(): number
		n = n * 48271 % 2147483647
		return n / 2147483647
	end
	local function near(decoy: any): number
		local pack = Drones.new(roll)
		for _ = 1, 5 do
			Drones.add(pack)
		end
		local x, z = Chase.world(27, 27)
		local close = 0
		for _ = 1, 20 * 60 do
			Drones.step(pack, 0.05, { x = x, z = z, yaw = 0, alert = 5, power = 1, hidden = false, decoy = decoy })
		end
		for _, d in pack.drones do
			close += if (d.x - x) ^ 2 + (d.z - z) ^ 2 < 40 ^ 2 then 1 else 0
		end
		return close
	end
	assert(near(nil) >= 4 and near({ 5, 5 }) == 0, "приманка не работает")
	local function far(slow: number): number
		local pack = Drones.new(roll)
		local d = Drones.add(pack)
		local way = 0
		for _ = 1, 200 do
			local x, z = d.x, d.z
			Drones.step(pack, 0.05, { x = 0, z = 200, yaw = 0, alert = 3, power = 1, hidden = false, slow = slow })
			way += math.sqrt((d.x - x) ^ 2 + (d.z - z) ^ 2)
		end
		return way
	end
	assert(far(0.45) < far(1) * 0.6, "часы не замедляют")
end

print("chase OK")
