-- Материалы деталей и настройки окружения. luau tests/surface.luau
local S = require("../src/shared/Surface")
local P = require("../src/shared/PbrMaps")
local C = require("../src/shared/EnvironmentConfig")
local Level = require("../src/shared/Level")
for _, id in Level.ids do
	local map = assert(S.maps[id], id .. ": новой карте нужна строка в Surface.luau")
	assert(P.kinds[map.light] and P.kinds[map.ground], id)
	for _, m in { "SmoothPlastic", "Wood", "Slate", "Metal", "LeafyGrass", "Neon", "Glass", "Sand" } do
		for n = 1, 60 do
			local kind = S.pick(id, m, n * 0.37 % 1, n * 0.61 % 1, n * 0.83 % 1, n % 9, n % 5, n % 7, n % 2 == 0, n % 3 == 0)
			assert(kind == nil or P.kinds[kind], `{id}: нет материала {kind}`)
			assert(m ~= "Neon" and m ~= "Glass" or kind == nil, "неон и стекло не трогаем")
		end
	end
end
assert(S.pick("garden", "SmoothPlastic", 0.2, 0.5, 0.2, 5, 5, 5, true, false) == "foliage")
assert(S.pick("garden", "SmoothPlastic", 0.2, 0.5, 0.2, 5, 5, 5, true, true) == "paint", "лягушка не куст")
assert(S.pick("village", "SmoothPlastic", 0.55, 0.36, 0.2, 1, 6, 1, false, false) == "wood")
assert(S.pick("garden", "SmoothPlastic", 1, 0, 0, 0.3, 0.3, 0.3, true, false) == nil)
for n = 1, 300 do
	local r, g, b = S.tint(0.5, 0.5, 0.5, n * 3.1, n * 1.7, n)
	assert(math.abs(r - 0.5) < 0.08 and math.abs(g - 0.5) < 0.06 and math.abs(b - 0.5) < 0.08)
	assert(r == S.tint(0.5, 0.5, 0.5, n * 3.1, n * 1.7, n))
end
for _, name in C.Order do
	assert(C.Tiers[name])
end
assert(C.tier(true, false).map < C.tier(false, false).map and C.tier(false, true).map == 0)
print("OK: материалы деталей")
