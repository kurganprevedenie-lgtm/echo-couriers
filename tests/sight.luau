-- Что видит камера: luau tests/sight.luau
local Sight = require("../src/shared/Sight")
-- Игровая камера: на 52 выше и на 30 южнее машины, смотрит на неё.
local n = math.sqrt(52 * 52 + 30 * 30)
local look = { 0, -52 / n, -30 / n }
local up = { 0, 30 / n, -52 / n }
local s = Sight.new({ 0, 52, 30 }, look, { 1, 0, 0 }, up, 70, 16 / 9)
assert(Sight.sees(s, 0, 0, 0, 0), "машину видно")
-- Сверяем с настоящей проекцией по сетке: всё, что на экране, обязано считаться видимым.
local seen, hidden = 0, 0
for x = -200, 200, 4 do for z = -200, 200, 4 do
	local dx, dy, dz = x, -52, z - 30
	local deep = dy * look[2] + dz * look[3]
	local sx, sy = dx / (deep * s.wide), (dy * up[2] + dz * up[3]) / (deep * s.tall)
	local real = deep > 0 and math.abs(sx) <= 1 and math.abs(sy) <= 1
	local got = Sight.sees(s, x, 0, z, 0)
	assert(got == real, `точка {x}, {z}`)
	if real then
		seen += 1
		assert(Sight.sees(s, x, 0, z, 5))
	else
		hidden += 1
	end
end end
assert(hidden > seen * 4, "экран меньше карты")
assert(not Sight.sees(s, 0, 0, 60, 2) and not Sight.sees(s, 0, 0, -120, 5) and not Sight.sees(s, 0, 90, 60, 1))
-- Большое за краем экрана ещё видно, маленькое нет.
assert(Sight.sees(s, 90, 0, 0, 40) and not Sight.sees(s, 90, 0, 0, 2))
print("sight OK, видно точек", seen, "не видно", hidden)
