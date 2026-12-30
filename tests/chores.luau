-- Занятия жителей: разные, позы в пределах разумного. luau tests/chores.luau
local Level = require("../src/shared/Level")
local Chores = require("../src/shared/Chores")
local met = {}
for order, id in Level.ids do
	local here, kinds = {}, 0
	for home = 1, 4 do
		local act = Chores.of(id, order, home)
		assert(table.find(Chores.ACTS, act), act)
		met[act] = true
		kinds += if here[act] then 0 else 1
		here[act] = true
	end
	assert(kinds >= 3, id .. ": все заняты одним и тем же")
	assert(not (here.water and (id == "abyss" or id == "mine" or id == "attic")), id .. ": поливать нечего")
end
for _, act in Chores.ACTS do
	assert(met[act], act .. " никто не делает")
	for t = 0, 30, 0.05 do
		for name, v in Chores.pose(act, t) :: any do
			assert(v == v and math.abs(v) <= 1.9, `{act}: {name} {v}`)
		end
	end
end
for t = 0, 20, 0.03 do
	local x, y = Chores.ball(2, 3, t)
	assert(math.abs(x) <= 0.91 and y >= 0 and y < 2.7)
	assert(Chores.yawn(t, 1, 0.2) == 0 and Chores.yawn(t, 1, 1) >= 0)
end
print("OK: занятия жителей")
