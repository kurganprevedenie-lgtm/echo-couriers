-- Ступени статистики: luau tests/funnel.luau
local Funnel = require("../src/shared/Funnel")
local Rules = require("../src/shared/PetRules")

local p = Rules.new()
local function names()
	local out = {}
	for _, i in Funnel.fresh(p) do table.insert(out, Funnel.STEPS[i]) end
	return table.concat(out, " ")
end
assert(names() == "Join" and names() == "")
p.trips = 1 p.season.xp = 10
assert(names() == "Trip1")
p.trips = 2 p.season.xp = 20
assert(names() == "Trip2")
p.opened = 1
assert(names() == "Chest1")
p.trips = 8 p.season.xp = 100 p.maps.dock = { stars = 1, time = 60 }
assert(names() == "Trip4 Shift1")
p.season.xp += 30
assert(names() == "Quest1")
p.maps.moscow = { stars = 2, time = 60 }
assert(names() == "Map2")
p.streak = 2
assert(names() == "Day2" and names() == "" and p.funnel == #Funnel.STEPS)
-- Пропустил сундук: ступень засчитывается вместе со следующей, порядок не ломается.
p = Rules.new()
p.trips = 4 p.season.xp = 40
assert(names() == "Join Trip1 Trip2 Chest1 Trip4")
assert(Rules.repair({ coins = 1 }).funnel == 0)
print("OK: ступени статистики")
