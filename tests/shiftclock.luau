-- Запуск: luau tests/shiftclock.luau
local Clock = require("../src/shared/ShiftClock")
local function near(a: number, b: number)
	assert(math.abs(a - b) < 1e-6, `{a} вместо {b}`)
end
near(Clock.progress(0, 8), 0) -- меню: машин ещё нет
near(Clock.progress(1, 8), 0)
near(Clock.progress(8, 8), 1)
near(Clock.progress(20, 8), 1)
near(Clock.progress(3, 1), 0)
local h, m = Clock.hands(0)
near(h, 10 / 12 * math.pi * 2)
near(m, 0)
h, m = Clock.hands(1)
near(h, math.pi) -- шесть утра
near(m, 0)
h = Clock.hands(0.25)
near(h, 0) -- полночь
local before = -1
for cars = 1, 12 do
	local k = Clock.progress(cars, 12)
	assert(k > before)
	before = k
	assert(Clock.last(cars, 12) == (cars == 12))
end
print("Часы смены: ок")
