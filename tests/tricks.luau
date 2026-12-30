-- Трюк «Впритирку»: luau tests/tricks.luau
local Tricks = require("../src/shared/Tricks")
local Rules = require("../src/shared/PetRules")

-- Проезд мимо эха, которое едет навстречу. side: на сколько в стороне.
local function pass(t, key, side, clock, speed, hit)
	local got = nil
	for i = -30, 30 do
		clock += 1 / 60
		local r = Tricks.step(t, key, { x = side, z = -i, yaw = 0 }, speed or 30, { x = 0, z = i, yaw = math.pi }, hit == true and i == 0, clock)
		assert(not (r and got), "один проезд, а трюка два")
		got = got or r
	end
	return got, clock
end

assert(math.abs(Tricks.gap(5, 0, 0, 0, 0, 0) - 0.8) < 1e-6 and Tricks.gap(1, 0, 0, 0, 0, 0) < 0)
local t = Tricks.new()
local r, clock = pass(t, "a", 5, 0)
assert(r and r.combo == 1 and r.coins == 2, "впритирку не засчитано")
assert(not pass(t, "b", 9, clock), "далеко: не трюк")
assert(not pass(t, "c", 5, clock, 5), "еле ползёт: не трюк")
assert(not pass(t, "d", 5, clock, 30, true), "задел: не трюк")
assert(not pass(t, "e", 2, clock), "насквозь: не трюк")
-- Серия растёт до предела, после аварии и после паузы начинается заново.
for i = 2, 8 do
	r, clock = pass(t, "s" .. i, 5, clock)
	assert(r.combo == math.min(i, Tricks.COMBO_MAX))
end
Tricks.crash(t)
r, clock = pass(t, "x", 5, clock)
assert(r.combo == 1)
r, clock = pass(t, "y", 5, clock + 10)
assert(r.combo == 1)
-- Одно эхо подряд не доят.
assert(not pass(t, "y", 5, clock) and pass(t, "y", 5, clock + 3))
-- Проскочил перед носом: эхо едет вперёд (-z), игрок пересекает его путь.
t = Tricks.new()
local front = nil
for i = -40, 40 do
	front = Tricks.step(t, "f", { x = i / 2, z = -5.4, yaw = -math.pi / 2 }, 30, { x = 0, z = 0, yaw = 0 }, false, i / 60 + 1) or front
end
assert(front and front.front, "перед носом не замечено")

-- Сервер верит не всему: у первой поездки эхо нет, дальше есть потолок.
assert(Rules.trickCoins(1, 50) == 0 and Rules.trickCoins(2, 5) == 5 and Rules.trickCoins(2, 999) == 8)
assert(Rules.trickCoins(8, 1e9) == Rules.TRICKS_TRIP and Rules.trickCoins(5, -3) == 0)
for _, bad in { "много", 0 / 0, math.huge, {}, false } do assert(Rules.trickCoins(5, bad) == 0, "сервер поверил ерунде") end
assert(Rules.trickCoins(5, nil) == 0)
print("OK: впритирку, серия, потолок монет")
