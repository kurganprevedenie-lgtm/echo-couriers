-- Волна света после доставки. Запуск: luau tests/glowwave.luau
local W = require("../src/shared/GlowWave")
assert(W.level(0, 0, false) > 0.6, "у машины вспыхивает сразу")
assert(W.level(70, 0.5, false) == 0 and W.level(70, 1.05, false) > 0.3, "вдали позже")
assert(W.level(W.REACH + 1, 2, false) == 0, "дальше края не бежит")
for gap = 0, 130, 5 do
	local last, changes = 0, 0
	for n = 0, 400 do
		local a, soft = W.level(gap, n / 100, false), W.level(gap, n / 100, true)
		assert(a >= 0 and a <= 0.81 and soft <= a, "спокойному режиму мягче")
		if a ~= last then
			changes += 1
			last = a
		end
	end
	assert(last == 0 and changes <= W.STEPS + 1, "гаснет и меняет цвет редко: " .. changes)
	assert(W.level(gap, W.LONG, false) == 0, "к концу волны все свои")
end
assert(W.gem(0.59, 0.31, 0.82, 6) and W.gem(0.22, 0.72, 0.57, 3), "аметист и изумруд")
assert(not W.gem(0.31, 0.32, 0.4, 6) and not W.gem(0.28, 0.15, 0.47, 30), "скала и пол мастерской")
print("OK: волна света")
