-- Дома с глазами: места и настроение. Запуск: luau tests/houses.luau
local M = require("../src/shared/Houses")
local Level = require("../src/shared/Level") :: any
for _, id in Level.ids do
	local list = M.spots[id]
	assert(list and #list >= 5, id .. ": мало домов с глазами")
	Level.select(id)
	for i, s in list do
		assert(math.max(math.abs(s[1]), math.abs(s[2])) < Level.size / 2, id .. ": за краем карты")
		assert(s[3] >= 3.5 and s[3] < 33 and s[4] >= 2 and s[4] <= 3, `{id} {i}: высота или размер`)
		for _, side in { -1, 1 } do
			assert(Level.blocked(s[1] + side * s[4], s[2], 0.6), `{id} {i}: глаза над дорогой`)
		end
		for j = 1, i - 1 do
			assert((s[1] - list[j][1]) ^ 2 + (s[2] - list[j][2]) ^ 2 > 20 ^ 2, id .. ": два лица рядом")
		end
	end
end
for k = -0.2, 1.2, 0.01 do
	local v = M.pop(k, false)
	assert(v >= 0 and v < 1.3 and M.pop(k, true) <= 1)
end
for t = 0, 30, 0.05 do
	for _, calm in { false, true } do
		for _, m in { M.mood(t, 3, 99, 99, calm), M.mood(t, 3, t, 99, calm), M.mood(t, 3, 99, t, calm) } do
			assert(m.size >= 1 and m.size < 1.4 and m.pupil >= 0.5 and m.pupil <= 1.2 and math.abs(m.hop) < 1.4)
			assert(not calm or m.hop == 0, "в спокойном режиме не прыгает")
		end
	end
end
for a = 0, 6.3, 0.1 do
	local x, y, z = M.look(math.cos(a) * 30, -9, math.sin(a) * 30)
	assert(math.abs(x * x + y * y + z * z - 1) < 1e-6 and y * 0.85 + z * 0.52 > 0, "зрачок отвернулся от камеры")
end
print("OK: дома с глазами")
