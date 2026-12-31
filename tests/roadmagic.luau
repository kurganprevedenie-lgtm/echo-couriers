-- Живая дорога за машиной. Запуск: luau tests/roadmagic.luau
local M = require("../src/shared/RoadMagic")
local Level = require("../src/shared/Level") :: any
local Config = require("../src/shared/Config") :: any
for _, id in Level.ids do
	assert(M.tile[id], id .. ": какая плитка?")
end
for t = -0.1, 3, 0.01 do
	for _, dash in { false, true } do
		local size, y = M.pad(t, dash, false)
		assert(size >= 0 and size <= 1.31 and y >= 0 and y <= 2.01)
		assert(select(2, M.pad(t, dash, true)) == 0, "в спокойном режиме не прыгает")
	end
	local grow, spin = M.sprout(t, false)
	assert(grow >= 0 and grow < 1.25 and spin >= 0)
end
assert(M.pad(0.4, false, false) == 1 and M.pad(M.LIFE, false, false) == 0)
assert(M.sprout(1, false) > 0.9 and M.sprout(M.STAY, false) == 0)
-- На полной скорости хватает плиток и предметов: живые не перескакивают на новое место.
assert(M.ROWS * M.STEP >= Config.Speed * M.LIFE * 0.85, "плиток мало")
assert(M.SPROUTS * M.EVERY >= Config.Speed * M.STAY, "предметов мало")
-- Машина шириной около 4: предмет вырастает позади неё и не под ней.
assert(M.AWAY > 3.5 and M.BACK > 3)
print("OK: живая дорога")
