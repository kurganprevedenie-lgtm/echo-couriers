-- «Луна-парк на Луне»: упругие кратеры, поезд, каток, дорожки. luau tests/lunapark.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Map = require("../src/shared/Lunapark")
local dt = 1 / 60
Level.select("lunapark")

-- Кратер: с любой стороны, на любой скорости и даже на тормозе машина плавно перелетает и садится на землю.
for i, c in Map.craters do
	for degrees = 0, 330, 30 do
		for _, speed in { 6, Config.Speed } do
			local a = math.rad(degrees)
			local car: Driving.Body = { x = c.x + math.sin(a) * (c.r + 3), z = c.z + math.cos(a) * (c.r + 3), yaw = a, speed = speed }
			if Level.blocked(car.x, car.z, Config.Radius) then
				continue
			end
			local flown, top, last, time = false, 0, 0, 0
			for step = 1, 60 * 4 do
				Level.tick(9)
				Driving.step(car, 0, Level.floating(car.x, car.z), dt)
				local up = Level.lift(car.x, car.z)
				assert(math.abs(up - last) < 2, "машина прыгает рывком")
				assert(up >= 0 and (up > 0) == Level.floating(car.x, car.z))
				last, top = up, math.max(top, up)
				if up > 0 then
					flown = true
					time += dt
				elseif flown then
					break
				end
			end
			assert(flown and last == 0, `кратер {i}: не долетел`)
			assert(time > 0.8 and time < 2, `кратер {i}: летел {time}`)
			assert(math.abs(top - (3 + c.r * 0.45)) < 0.7, "не та высота")
			assert(not Level.blocked(car.x, car.z, Config.Radius), "сел в стену")
		end
	end
	-- Вокруг кратера есть обычная дорога, а сам он не мешает стартам и точкам.
	for degrees = 0, 345, 15 do
		local a = math.rad(degrees)
		assert(not Level.blocked(c.x + math.sin(a) * (c.r + 3), c.z + math.cos(a) * (c.r + 3), Config.Radius) , `кратер {i}: край у стены`)
	end
	for _, r in Map.routes do
		for _, p in { { r.sx, r.sz }, { r.gx, r.gz }, { r.cx, r.cz } } do
			assert(math.sqrt((p[1] - c.x) ^ 2 + (p[2] - c.z) ^ 2) > c.r + 4, r.name .. ": важное место в кратере")
		end
	end
end
-- Над кратером эхо не мешает, сразу за краем снова твёрдое.
local c = Map.craters[1]
assert(not Driving.hitEcho({ x = c.x, z = c.z, yaw = 0, speed = 10 }, c.x + 1, c.z, 0), "задел эхо в полёте")
assert(Driving.hitEcho({ x = c.x, z = c.z + c.r + 6, yaw = 0, speed = 10 }, c.x + 1, c.z + c.r + 6, 0), "за краем эхо должно быть твёрдым")

-- Поезд: едет без скачков, не заходит в дома, предупреждает раньше чем за секунду, проезд открыт почти всегда.
for _, at in { { 0, -58 }, { 0, 58 }, { 70, 0 }, { -70, 0 }, { -30, 58 } } do
	local open, warned = 0, nil
	for step = 0, 60 * 50 do
		local t = step * dt
		Level.tick(t)
		for i = 1, Map.TRAIN.cars do
			local x, z = Map.car(i, t)
			local nx, nz = Map.car(i, t + dt)
			assert(math.abs(nx - x) + math.abs(nz - z) < 0.6, "поезд прыгает")
		end
		if Map.warning(at[1], at[2], t) then warned = warned or t else warned = nil end
		if Level.inMoving(at[1], at[2], Config.Radius) then
			assert(warned and (t - warned > 1 or warned == 0), "поезд без предупреждения")
		else
			open += dt
		end
	end
	assert(open > 50 * 0.85, "переезд закрыт слишком долго")
end
-- Застал машину на рельсах: мягко сдвигает, это не авария, и в стену она не попадает.
for far = 0, Map.LOOP * Map.TRAIN.speed, 7 do
	for _, off in { -3, 0, 3 } do
		local x, z, way = Map.rail(far)
		local car = { x = if way % 2 == 0 then x + off else x, z = if way % 2 == 1 then z + off else z, yaw = far, speed = 0 }
		for step = 0, 60 * 24, 1 do
			Level.tick(step * dt)
			assert(not Driving.step(car, 0, true, dt), "толчок посчитан аварией")
		end
		for step = 0, 30 do Level.tick(0) end
		Level.moving = {}
		assert(not Level.blocked(car.x, car.z, Config.Radius - 0.05), "поезд затолкал в стену")
	end
end
for _, r in Map.routes do
	assert(not Map.crossing(r.gx, r.gz) and not Map.crossing(r.sx, r.sz) and not Map.crossing(r.cx, r.cz), r.name .. ": важное место на рельсах")
	local vx, vz, spin = Level.carry(r.sx, r.sz)
	assert(vx == 0 and vz == 0 and spin == 0, r.name .. ": старт на дорожке")
end
assert(Level.terrainAt(-140, 50) == "ice" and Level.terrainAt(0, 40) == "normal")

-- Как попало, даже при низком FPS: в стене машина не остаётся.
math.randomseed(5)
for _ = 1, 8 do
	local car, clock, stuck = { x = 0, z = 124, yaw = 0, speed = 0 }, 0, 0
	for _ = 1, 4000 do
		clock += 0.05
		Level.tick(clock)
		Driving.step(car, math.random(-1, 1), math.random() < 0.1, 0.05)
		stuck = if Level.blocked(car.x, car.z, Config.Radius - 0.02) then stuck + 1 else 0
		assert(stuck < 14 and math.abs(car.x) < 203 and math.abs(car.z) < 203, "машина осталась в стене")
	end
end
Level.select("dock")
assert(not Level.floating(0, 94) and Level.lift(0, 94) == 0 and #Level.moving == 0)
print("OK: Луна-парк на Луне")
