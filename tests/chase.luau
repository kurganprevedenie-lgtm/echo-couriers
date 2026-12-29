-- Правила «Облавы»: очки, серия, сложности, звёзды и сама карта. Запуск: luau tests/chase.luau
local Chase = require("../src/shared/Chase")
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

print("chase OK")
