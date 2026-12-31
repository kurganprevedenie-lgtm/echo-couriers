-- Эхо кланяется один раз при встрече, обводка видна только рядом. luau tests/echoshow.luau
local Echo = require("../src/shared/EchoShow")
local m, dt = Echo.new(), 1 / 60
local bows, on = 0, false
for i = 0, 600 do -- машина проезжает мимо и уезжает
	local gap = math.abs(60 - i * 0.2)
	Echo.step(m, i * 0.2, 0, gap, dt)
	if m.bow > 0 and not on then bows += 1 end
	on = m.bow > 0
	assert(math.abs(Echo.pitch(m)) <= 0.35)
end
assert(bows == 1, "поклонов " .. bows)
assert(Echo.step(m, -90, 40, 50, dt), "не заметил новый старт")
assert(not Echo.step(m, -90, 40, 50, dt) and m.bow == 0)
assert(Echo.edge(4) == 0.35 and Echo.edge(15) == 1 and Echo.edge(100) == 1)
for i = 1, 12 do
	local a, b = Echo.color(i), Echo.color(i + 1)
	assert(math.abs(a[1] - b[1]) + math.abs(a[2] - b[2]) + math.abs(a[3] - b[3]) > 100, "соседние цвета похожи")
end
print("OK: эхо")
