-- Стартовые ворота: какая поездка, рост, лампочки, уход. luau tests/startgate.luau
local Level = require("../src/shared/Level") :: any
local StartGate = require("../src/shared/StartGate")
for _, id in Level.ids do
	Level.select(id)
	assert(StartGate.colors[id], id .. ": нет цвета")
	for i, r in Level.routes do
		assert(StartGate.route(Level.routes, r.sx, r.sz, i - 1) == i, id .. ": не тот номер поездки")
		assert(StartGate.route(Level.routes, r.sx, r.sz, 99) ~= nil, id .. ": в гонке старт не найден")
		-- столбы не в стене
		local fx, fz = -math.sin(r.yaw), -math.cos(r.yaw)
		for _, s in { -StartGate.WIDE, StartGate.WIDE } do
			local x, z = r.sx - fx * StartGate.BACK - fz * s, r.sz - fz * StartGate.BACK + fx * s
			assert(not Level.blocked(x, z, 0.4), id .. ": столб в стене, поездка " .. i)
		end
	end
	assert(StartGate.route(Level.routes, 999, 999, 0) == nil)
end
local most, was = 0, 0
for age = 0, 2, 0.01 do
	local grow = StartGate.rise(age, false)
	assert(math.abs(grow - was) < 0.15, "рывок")
	was, most = grow, math.max(most, grow)
	assert(StartGate.rise(age, true) <= 1)
end
assert(was == 1 and most > 1.02 and most < 1.2)
assert(StartGate.bulbs(5, 0) == 0 and StartGate.bulbs(5, 9) == 5 and StartGate.bulbs(12, StartGate.RISE + 0.3) < 12)
local shut, size = StartGate.leave(0)
assert(shut == 0 and size == 1)
for age = 0.01, StartGate.SHUT, 0.01 do
	local now, grow = StartGate.leave(age)
	assert(now >= shut and grow == 1, "складываются раньше, чем закрылись")
	shut = now
end
assert(shut > 0.99 and select(2, StartGate.leave(3)) == nil)
for row = 1, StartGate.ROWS do
	for t = 0, 3, 0.05 do
		local v = StartGate.run(row, t, false)
		assert(v >= 0.25 and v <= 1 and StartGate.run(row, t, true) == StartGate.run(row, 0, true), "в спокойном режиме не мигает")
	end
end
print("startgate OK")
