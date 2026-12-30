-- Быстрый поиск стен по клеткам отвечает так же, как перебор всех стен. luau tests/walls.luau
local Level = require("../src/shared/Level")
local function slow(x, z, radius)
	for _, w in Level.walls do
		local dx, dz = math.max(math.abs(x - w.x) - w.w / 2, 0), math.max(math.abs(z - w.z) - w.d / 2, 0)
		if dx * dx + dz * dz < radius * radius then return true end
	end
	return (Level.rim ~= nil or Level.curves[1] ~= nil) and (Level.nearCurve(x, z)) < radius
end
math.randomseed(3)
for _, id in Level.ids do
	Level.select(id)
	Level.moving = {} -- лаву и ледокол проверяют их карты
	local hits = 0
	for i = 1, 6000 do
		local x, z = math.random() * 260 - 130, math.random() * 260 - 130
		if i % 3 == 0 then x, z = math.round(x / 16) * 16, math.round(z / 16) * 16 end -- ровно на границах клеток
		local radius = ({ 0.05, 1.5, 2, 3, 4, 7 })[i % 6 + 1]
		local answer = slow(x, z, radius)
		hits += if answer then 1 else 0
		assert(Level.blocked(x, z, radius) == answer, `{id}: {x}, {z}, {radius}`)
	end
	assert(hits > 100 and hits < 5900, id)
end
print("OK: стены по клеткам")
