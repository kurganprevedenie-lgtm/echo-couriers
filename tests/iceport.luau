-- «Ледяной порт»: ледокол и скользкий лёд. luau tests/iceport.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Port = require("../src/shared/IcePort")
local dt = 1 / 60
Level.select("iceport")

-- Расписание: сначала открыто, движется плавно, каждый круг одинаково, предупреждает за секунду.
local open, closed, warned = 0, 0, nil
for i = 0, Port.SHIP.period * 60 - 1 do
	local t = i / 60
	local x = Port.shipX(t)
	assert(math.abs(x - Port.shipX(t + Port.SHIP.period * 3)) < 1e-6, "ледокол ходит по-разному")
	assert(math.abs(Port.shipX(t + dt) - x) < 1.2, "ледокол прыгает")
	assert(x >= -56 and x <= 0)
	Level.tick(t)
	if Level.blocked(0, 0, Config.Radius) then
		closed += dt
		assert(warned and t - warned >= 1, "закрылся без предупреждения")
	else
		open += dt
	end
	warned = if Port.warning(t) then warned or t else nil
end
assert(open > 8 and closed > 4, `открыто {open}, закрыто {closed}`)

-- Ледокол застал машину в проходе: она оказывается на берегу, а не внутри, и это не авария.
for x = -11, 11, 2 do
	for z = -9, 9, 3 do
		local car = { x = x, z = z, yaw = 0, speed = 0 }
		for i = 0, 60 * 5 do
			Level.tick(5 + i * dt)
			assert(not Driving.step(car, 0, true, dt), "толчок посчитан аварией")
		end
		assert(not Level.blocked(car.x, car.z, Config.Radius - 0.05), `застрял в ледоколе: {x}, {z}`)
	end
end

-- На льду заносит, на дороге почти нет, и нос со временем догоняет путь.
local function slip(x: number, z: number): (number, number)
	Level.tick(0)
	local car: Driving.Body = { x = x, z = z, yaw = math.pi / 2, speed = 25 }
	local most = 0
	for _ = 1, 24 do
		Driving.step(car, 1, false, dt)
		most = math.max(most, math.abs(car.yaw - (car.way or car.yaw)))
	end
	for _ = 1, 40 do Driving.step(car, 0, false, dt) end
	return most, math.abs(car.yaw - (car.way or car.yaw))
end
local ice, after = slip(36, 82)
local road = slip(30, 122)
assert(ice > 0.45 and road < 0.2 and after < 0.35, `лёд {ice}, дорога {road}, потом {after}`)

-- Как попало, даже при низком FPS: в стене машина не остаётся.
math.randomseed(5)
for _ = 1, 12 do
	local car, clock, stuck = { x = 0, z = 30, yaw = 0, speed = 0 }, 0, 0
	for _ = 1, 4000 do
		clock += 0.05
		Level.tick(clock)
		Driving.step(car, math.random(-1, 1), math.random() < 0.1, 0.05)
		stuck = if Level.blocked(car.x, car.z, Config.Radius - 0.02) then stuck + 1 else 0
		assert(stuck < 12, "машина осталась в стене")
		assert(math.abs(car.x) < 133 and math.abs(car.z) < 133)
	end
end

-- Остальных карт это не касается.
Level.select("dock")
assert(not Level.icy and #Level.moving == 0 and Level.terrainAt(0, 82) == "normal")
local car: Driving.Body = { x = 0, z = 90, yaw = 0, speed = 20 }
Driving.step(car, 1, false, dt)
assert(car.way == nil)
assert(not table.find(Level.ids, "iceport"), "порт готов? Тогда убери эту строку и пометку draft")
print("OK: Ледяной порт")
