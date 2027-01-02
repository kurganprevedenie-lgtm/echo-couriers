-- Прокачка машины за смену. Запуск: luau tests/carpower.luau
local P = require("../src/shared/CarPower")
local Level = require("../src/shared/Level") :: any
for _, id in Level.ids do
	assert(P.wing[id], id .. ": какие крылья?")
	local n = #Level.routesOf(id)
	assert(P.stage(0, n, false) == 0 and P.stage(1, n, false) >= 1, id .. ": первая доставка должна дать деталь")
	assert(P.stage(n - 1, n, false) == #P.list, id .. ": к последней поездке стоит всё")
	local last = 0
	for done = 0, n do
		local s = P.stage(done, n, false)
		assert(s >= last and s - last <= 2, id .. ": не больше двух деталей за раз")
		last = s
		assert(P.stage(done, n, true) <= 4, "на слабом телефоне меньше")
	end
end
local y, _, size = P.arrive(0, false)
assert(y > 8 and size < 0.5, "прилетает сверху")
local was = y
for t = 0, 2, 0.02 do
	local h, yaw, s = P.arrive(t, false)
	assert(h <= was and h >= 0 and s > 0 and s < 1.3)
	was = h
	assert(select(2, P.arrive(t, true)) == 0, "в спокойном режиме не крутится")
	assert(yaw >= 0 and P.fire(t, t, false) > 0.2 and math.abs(P.flap(t, t * 9, false)) < 1)
end
assert(P.arrive(P.LONG, false) == 0)
assert(P.fire(1.4, 0, true) > P.fire(1, 0, true) + 1, "на рывке огонь длиннее")
assert(P.shift("side", 1.9, 3.2) == 0 and P.shift("side", 9, 3.2) == 1.6 and select(2, P.shift("front", 2, 4.2)) == -1)
print("OK: прокачка машины")
