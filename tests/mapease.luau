-- Тени деталей карты. Запуск: luau tests/mapease.luau
local shadow = require("../src/shared/MapEase").shadow
assert(shadow(10, 3, 10, 6, 12, false, 0), "дом даёт тень")
assert(shadow(0, 6, 0, 0.2, 8, false, 0), "навес над дорогой даёт тень")
assert(shadow(0, -1.5, 0, 12, 12, false, 0), "скала, которая торчит над дорогой, даёт тень")
assert(not shadow(200, 20, 0, 80, 90, false, 0), "далёкая гора без тени")
assert(not shadow(0, -32, 0, 40, 60, false, 0), "скала внизу без тени")
assert(not shadow(0, 0.1, 0, 0.3, 30, false, 0), "дорога без тени")
assert(not shadow(0, 3, 0, 1, 2, false, 0), "мелочь без тени")
assert(not shadow(0, 3, 0, 5, 5, true, 0) and not shadow(0, 3, 0, 5, 5, false, 0.6), "свет и стекло без тени")
local function up(x, y, z) -- деталь без поворота
	return { Position = { X = x, Y = y, Z = z }, RightVector = { Y = 0 }, UpVector = { Y = 1 }, LookVector = { Y = 0 } }
end
local cast = require("../src/shared/MapEase").cast
local lying = up(0, 0.15, 0) -- дорога-цилиндр лежит на боку: тонкая сторона X смотрит вверх
lying.RightVector.Y, lying.UpVector.Y = 1, 0
assert(cast({ X = 5, Y = 6, Z = 5 }, up(0, 3, 0), false, 0), "дом даёт тень")
assert(not cast({ X = 0.05, Y = 8.8, Z = 8.8 }, lying, false, 0), "повёрнутая плита дороги без тени")
assert(not cast({ X = 0.4, Y = 9, Z = 0.4 }, up(0, 4, 0), false, 0), "тонкий прут без тени")
assert(cast({ X = 1.2, Y = 9, Z = 1.2 }, up(0, 4, 0), false, 0), "столб даёт тень")
local speck = require("../src/shared/MapEase").speck
assert(speck(0.1) and speck(0.2), "пуговицу издалека не видно")
assert(not speck(0.25) and not speck(1), "нос, руки и шапка остаются")
print("OK: тени")
