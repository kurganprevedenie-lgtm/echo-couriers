-- Праздник последней поездки. Запуск: luau tests/lasttrip.luau
local M = require("../src/shared/LastTrip")
local Level = require("../src/shared/Level") :: any
assert(not M.on(0, 1) and not M.on(3, 5) and M.on(4, 5) and M.on(5, 5))
assert(#Level.ids > 0)
for _, calm in { false, true } do
	for t = 0, 40, 0.05 do
		for i = 1, M.SPOTS do
			local x, z, size = M.spot(i, t, 1, calm)
			local far = math.sqrt(x * x + z * z)
			assert(far > 9 and far < 18 and size > 2 and size < 8, "пятно под машиной или далеко")
			assert(select(3, M.spot(i, t, 0, calm)) == 0)
		end
		for i = 1, M.BEAMS do
			local x, z, roll, pitch = M.beam(i, t, calm)
			assert(z < -20 and math.abs(x) < 30 and math.abs(roll) < 0.75 and math.abs(pitch) < 0.3, "прожектор закрыл дорогу")
		end
		for i = 1, M.PAPERS do
			local _, y, z = M.paper(i, t, calm)
			assert(y > 0 and y < 23 and z < 14, "бумажка у самой камеры")
		end
	end
end
for t = 0, 60, 0.05 do
	for i = 1, M.BALLOONS do
		local n, age = M.balloon(i, t)
		local x, z = M.place(i, n)
		local y, size = M.rise(age)
		assert(math.abs(x) >= 17 and z <= 4, "шар над машиной")
		assert(y >= 0 and y <= M.SKY and size >= 0 and size <= 1)
	end
	for i = 1, M.GIFTS do
		local _, y, open, size = M.gift(i, t)
		assert(y >= 0 and y <= 20 and open >= 0 and open <= 1 and size >= 0 and size <= 1)
		assert(open == 0 or y == 0, "открылся в воздухе")
	end
end
print("OK: последняя поездка")
