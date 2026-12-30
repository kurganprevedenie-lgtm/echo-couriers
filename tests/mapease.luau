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
print("OK: тени")
