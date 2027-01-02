-- Рассеивание: днём небо синее, на закате у солнца рыжее. luau tests/scatter.luau
local S = require("../src/shared/Scatter")
local Daylight = require("../src/shared/Daylight")
local noon, dusk = S.air(12), S.air(18)
assert(noon.top[3] > noon.top[1] * 1.8, "днём небо не синее")
assert(dusk.near[1] > dusk.near[3] * 1.3, "закат не рыжий")
assert(dusk.light[3] < noon.light[3] * 0.7 and dusk.low > 0.9 and noon.low == 0, "свет на закате")
for h = 0, 24, 0.25 do
	local x, y, z = S.sun(h)
	assert(math.abs(x * x + y * y + z * z - 1) < 1e-6)
	local a = S.air(h)
	for _, c in { a.far, a.near, a.top, a.light } do
		for i = 1, 3 do
			assert(c[i] == c[i] and c[i] >= 0 and c[i] <= 1, "цвет в час " .. h)
		end
	end
end
for id in S.open do
	assert(Daylight.DAYS[id], id .. ": такой карты нет")
end
print("OK: рассеивание")
