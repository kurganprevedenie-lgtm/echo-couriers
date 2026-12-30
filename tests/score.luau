-- Рейтинг и статистика: luau tests/score.luau
local Score = require("../src/shared/Score")
local Level = require("../src/shared/Level")
local PetRules = require("../src/shared/PetRules")

local p = PetRules.new()
for _, board in Score.boards do
	assert(Score.value(p, board, "dock") == nil, "новичок уже в таблице: " .. board)
end
-- Больше звёзд всегда выше, поровну: выше тот, кто быстрее.
local function stars(n, time)
	local q = PetRules.new()
	q.maps.dock = { stars = n, time = time }
	return Score.value(q, "stars") :: number
end
assert(stars(2, 0) > stars(1, 50) and stars(2, 80) > stars(2, 90) and stars(2, 90) > stars(2, 0))
assert(Score.shown("stars", stars(3, 61.2)) == 3)
local best = PetRules.new()
for _, id in Level.ids do
	best.maps[id] = { stars = 3, time = 1 }
end
assert(Score.shown("stars", Score.value(best, "stars") :: number) == #Level.ids * 3, "звёзды сбились")
p.maps.dock = { stars = 3, time = 72.3 }
assert(Score.value(p, "time", "dock") == 723 and Score.shown("time", 723) == 72.3 and Score.value(p, "time", "moscow") == nil)
p.trips, p.stats.wins = 7, 2
assert(Score.value(p, "trips") == 7 and Score.value(p, "wins") == 2)

assert(Score.known("time", "dock") and Score.known("trips") and not Score.known("time", "нет") and not Score.known("time") and not Score.known(nil) and not Score.known({}))
for _, id in Level.ids do
	assert(#Score.store("time", id) <= 50, "длинное имя хранилища")
end

local function row(id, value)
	return { id = id, name = "", value = value }
end
local up = Score.merge("trips", { row(1, 10), row(2, 30) }, { row(1, 40), row(3, 5) })
assert(#up == 3 and up[1].id == 1 and up[1].value == 40 and up[3].id == 3, "свежая строка не заменила старую")
local fast = Score.merge("time", { row(1, 700), row(2, 650) }, {})
assert(fast[1].id == 2, "в рекордах первый тот, кто быстрее")

local s = Score.repair({ time = 5.7, shifts = -1, crashes = 0 / 0, tricks = "много", wins = 3, extra = 1 })
assert(s.time == 5 and s.shifts == 0 and s.crashes == 0 and s.tricks == 0 and s.wins == 3 and s.races == 0 and (s :: any).extra == nil)
assert(PetRules.repair({ trips = 4 }).stats.time == 0, "старое сохранение")
print("рейтинг: всё сходится")
