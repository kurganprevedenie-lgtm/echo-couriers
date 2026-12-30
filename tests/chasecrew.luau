-- Водители «Облавы»: luau tests/chasecrew.luau
local Chase = require("../src/shared/Chase")
local Crew = require("../src/shared/ChaseCrew")
local Riders = require("../src/shared/Riders")
local Rules = require("../src/shared/ChaseRules")
local PERKS = { "dash", "strong", "gentle", "urgent", "bush", "pocket", "shield", "near", "streak", "boost" }
local seen, used = {}, {}
for n, d in Crew.list do
	assert(not seen[d.id], "водитель записан дважды: " .. d.id)
	seen[d.id] = true
	assert((d.id == "") == (n == 1), "первым стоит робот")
	assert(d.id == "" or Riders.has(d.id), d.id .. ": такого персонажа нет в Riders")
	assert(utf8.len(d.name) :: number <= 16 and utf8.len(d.about) :: number <= 36, d.id .. ": не влезет на плашку")
	local count = 0
	for _, perk in PERKS do
		if (d :: any)[perk] ~= nil then
			count += 1
			assert(not used[perk], perk .. " уже у другого")
			used[perk] = true
		end
	end
	assert(count == 1, `{d.id}: польза должна быть одна, а их {count}`)
	if d.pocket then
		assert(Chase.ITEMS[d.pocket].keep, "этот предмет в карман не кладут")
	end
	assert(Crew.turn(Crew.turn(n, 1), -1) == n)
end
assert(Crew.turn(1, -1) == #Crew.list and Crew.turn(#Crew.list, 1) == 1)
-- Пользы работают и не ломают остальных.
local heavy: any = { { kind = "heavy" }, { kind = "heavy" } }
assert(Rules.load(heavy, true) == 0.9 and Rules.load(heavy) == 0.7)
local s = Rules.new()
s.wait = 10
Rules.sell(s, { { kind = "usual" } }, 0, Rules.LEVELS[2])
assert(Rules.streakLeft(s, 35) == 5 and Rules.near(s, Rules.LEVELS[2], 3) == 75)
print("OK: водители")
