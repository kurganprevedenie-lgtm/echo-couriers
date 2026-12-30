-- Знакомые персонажи: luau tests/friends.luau
local Friends = require("../src/shared/Friends")
local Rules = require("../src/shared/PetRules")
local Level = require("../src/shared/Level")
local people = 0 for _, id in Level.ids do people += #Level.peopleOf(id) end
assert(Friends.total == people, "персонажи карт не должны повторяться")
local p = Rules.new()
assert(Friends.count(p.friends) == 0)
assert(Friends.meet(p.friends, "dock", 2) and not Friends.meet(p.friends, "dock", 2) and p.friends.gaika == 2)
assert(Friends.count(p.friends) == 1)
-- Старое сохранение: прошёл карту, значит, знаком со всеми на ней.
local old = Rules.repair({ coins = 5, maps = { moscow = { stars = 2, time = 60 } } })
assert(Friends.count(old.friends) == 8 and old.friends.lusya == 1 and old.coins == 5)
local bad = Rules.repair({ friends = { gaika = 3.7, ["нет"] = 5, bip3 = "много", nol = -1, foton = 0 / 0 } })
assert(bad.friends.gaika == 3 and Friends.count(bad.friends) == 1)
assert(Friends.count(Rules.repair({ friends = 7 }).friends) == 0)
-- Дружба растёт на 3, 6 и 10 посылках и не уменьшается.
local ups, was = {}, 0
for n = 1, 40 do
	local level = Friends.level(n)
	assert(level >= was and level <= 4)
	if Friends.grew(n) then table.insert(ups, n) assert(level == was + 1) end
	was = level
end
assert(table.concat(ups, " ") == "3 6 10" and Friends.level(nil) == 0 and not Friends.grew(nil) and not Friends.grew(1))
print("OK: знакомых " .. Friends.total)
