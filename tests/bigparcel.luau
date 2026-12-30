-- «Общая посылка»: luau tests/bigparcel.luau
local Big = require("../src/shared/BigParcel")
for players = 0, 20 do
	local s, news, steps = Big.new(players), 0, 0
	repeat
		local tell, party = Big.add(s, players)
		steps += 1
		news += if tell then 1 else 0
		assert(party == (s.count >= s.goal) and steps <= 200)
	until party
	assert(steps == Big.goal(players) and news == 4, `игроков {players}: шагов {steps}, вестей {news}`)
	Big.next(s, players)
	assert(s.count == 0 and s.round == 2)
end
assert(Big.goal(1) == 20 and Big.goal(4) == 50 and Big.goal(100) == Big.goal(12))
-- Почти все вышли: оставшемуся не везти за шестерых, и счёт не ломается.
local s = Big.new(6)
for _ = 1, 30 do Big.add(s, 6) end
local _, party = Big.add(s, 1)
assert(party and s.count == 31)
print("OK: общая посылка")
