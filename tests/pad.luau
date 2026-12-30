-- Геймпад: luau tests/pad.luau
local Pad = require("../src/shared/PadRules")
assert(Pad.turn(0) == 0 and Pad.turn(0.1) == 0 and Pad.turn(-0.17) == 0, "дрожание стика рулит")
assert(Pad.turn(1) == -1 and Pad.turn(-1) == 1 and Pad.turn(0 / 0) == 0)
local last = 0
for x = 0, 1, 0.01 do
	local now = -Pad.turn(x)
	assert(now >= last and now <= 1 and now - last < 0.05, "рывок руля")
	assert(math.abs(Pad.turn(-x) - now) < 1e-9)
	last = now
end
assert(Pad.first({}) == nil)
assert(Pad.first({ { text = "99 Robux", x = 0, y = 0 }, { text = "Тест (99 R$)", x = 0, y = 1 } }) == nil, "покупка выбрана сама")
assert(Pad.first({ { text = "Гонка", x = 5, y = 90 }, { text = "Начать смену", x = 5, y = 40 }, { text = "Продолжить\n25 Robux", x = 0, y = 0 } }) == 2)
assert(not table.find(Pad.WINDOWS, "ContinueUi"), "окно покупки не выбираем за игрока")
print("OK: геймпад")
