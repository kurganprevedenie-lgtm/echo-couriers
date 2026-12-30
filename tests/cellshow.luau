-- Кружки: у каждой карты свой вид, всё долетает и не мигает в спокойном режиме. luau tests/cellshow.luau
local Level = require("../src/shared/Level")
local Cell = require("../src/shared/CellShow")
local seen = {}
for _, id in Level.ids do
	local s = assert(Cell.styles[id], "нет кружка для карты " .. id)
	local key = s.shape .. table.concat(s.size, ",") .. table.concat(s.colors[1], ",")
	assert(not seen[key], id .. ": кружок как у другой карты")
	seen[key] = true
	assert(#s.colors == 2)
end
for i = 1, 20 do
	assert(Cell.build(i, 20, 0) < 0.01 and Cell.build(i, 20, Cell.BUILD) > 0.99, "не собрался")
end
for i = 1, 10 do
	assert(Cell.fly(i, 0) == 0 and Cell.fly(i, 1.3) == 1)
end
for t = 0, 5, 0.1 do
	assert(Cell.beat(true, true, t) == 1.1, "мигает в спокойном режиме")
	assert(Cell.beat(false, false, t) == 1)
	local b = Cell.beat(true, false, t)
	assert(b >= 1 and b <= 1.17)
end
assert(Cell.beam(5) > Cell.beam(100) and Cell.beam(100) > 0.6)
assert(Cell.warn(50) == 0 and Cell.warn(20) == 1)
print("OK: кружки")
