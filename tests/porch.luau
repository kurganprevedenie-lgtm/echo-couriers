-- Крыльцо: двор не там, где получатель, дверь не застревает, радость разная. luau tests/porch.luau
local Level = require("../src/shared/Level")
local Doorstep = require("../src/shared/Doorstep")
local Porch = require("../src/shared/Porch")
local used, seen = {}, {}
for _, id in Level.ids do
	Level.select(id)
	for i, r in Level.routes do
		local s = Doorstep.find(Level, i)
		local side = Porch.side(s)
		local x, z = s.doorX + math.cos(s.doorYaw) * side * 3.6, s.doorZ - math.sin(s.doorYaw) * side * 3.6
		assert((x - s.x) ^ 2 + (z - s.z) ^ 2 > 12, `{id} {i}: ящик в получателе`)
		used[Porch.style(r.id)] = true
		assert(Porch.style(r.id) == Porch.style(r.id))
	end
end
for i in Porch.joys do
	assert(used[i], "никто не радуется способом " .. i)
	for t = 0, 4, 0.05 do
		local j = Porch.joys[i](t)
		assert(j.up >= 0 and j.up < 2.5 and math.abs(j.lean) < 0.7 and math.abs(j.side) < 0.5)
	end
end
assert(Porch.open(0) == 0 and math.abs(Porch.open(2) - 1) < 0.01)
for t = 0, 3, 0.02 do assert(Porch.open(t) >= 0 and Porch.open(t) < 1.3) end
assert(Porch.flag(0) == 0 and Porch.flag(1) == 1)
assert(select(3, Porch.pace(1)) == 0, "ходит сразу")
for t = 0, 40, 0.1 do local x = Porch.pace(t) assert(math.abs(x) <= 1.1) end
assert(Porch.greet(60) == 0 and Porch.greet(10) == 1)
print("OK: крыльцо")
