-- «Птичий аэропорт»: ленты, поворотные круги и самолёты. luau tests/airport.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Map = require("../src/shared/Airport")
local dt = 1 / 60
Level.select("airport")

-- Самолёт: разгоняется плавно, каждый круг одинаково, отрывается там, где обещано, огни горят раньше него.
for i, run in Map.runways do
	local last, red, open = nil, {}, 0
	for step = 0, Map.PLANE.period * 60 * 2 do
		local t = step * dt
		local x, y = Map.plane(i, t)
		Level.tick(t)
		if x then
			local again = Map.plane(i, t + Map.PLANE.period)
			assert(again and math.abs(again - x) < 0.01)
			assert(last == nil or math.abs(x - last) < 3, "самолёт прыгает")
			assert(y == 0 or x * run.way > Map.PLANE.up - 0.1, "взлетел раньше времени")
		end
		last = x
		for _, at in { -150, -111, -38, 0, 38, 111, 150 } do
			local shut = Level.inMoving(at, run.z, Config.Radius) ~= nil
			if Map.warning(i, at, t) then red[at] = red[at] or t else if not shut then red[at] = nil end end
			if shut then
				assert(red[at] and (t - red[at] > 1.2 or red[at] == 0), `нет предупреждения: полоса {i}, x {at}, секунда {t}`)
				assert(at * run.way < Map.PLANE.up + 20, "после отрыва полоса должна быть открыта")
			elseif at == 0 then
				open += dt
			end
		end
	end
	assert(open > Map.PLANE.period * 2 * 0.85, "полоса закрыта слишком долго")
end

-- Самолёт застал машину: мягко сдвигает к краю полосы, это не авария.
for i, run in Map.runways do
	for a = -5, 5, 2 do
		for _, yaw in { 0, 1.57, 3.14 } do
			local car = { x = -30 * run.way, z = run.z + a, yaw = yaw, speed = 0 }
			for step = 0, Map.PLANE.period * 60 do
				Level.tick(step * dt)
				assert(not Driving.step(car, 0, true, dt), "толчок посчитан аварией")
				assert(not Level.blocked(car.x, car.z, 0.5) or Level.inMoving(car.x, car.z, 0.5), "машина в стене")
			end
			assert(math.abs(car.z - run.z) >= Map.PLANE.width / 2 + Config.Radius - 0.1, "машина осталась на пути")
		end
	end
end

-- Лента везёт стоящую машину и не заталкивает её в стену.
Level.tick(0)
for _, b in Map.belts do
	assert(not Level.blocked(b.x, b.z, Config.Radius))
	local car = { x = b.x, z = b.z, yaw = 0, speed = 0 }
	for _ = 1, 60 do Driving.step(car, 0, true, dt) end
	assert(math.abs(car.x - b.x - b.vx) < 0.5 and math.abs(car.z - b.z - b.vz) < 0.5, "лента не везёт")
end
-- Кольцо вокруг башни: стоящая машина объезжает его целиком.
do
	local r = Map.ring
	local car, sides = { x = r.x, z = r.z - 19, yaw = 0, speed = 0 }, {}
	for _ = 1, 60 * 20 do
		Driving.step(car, 0, true, dt)
		assert(not Level.blocked(car.x, car.z, Config.Radius - 0.05))
		local dx, dz = car.x - r.x, car.z - r.z
		assert(math.max(math.abs(dx), math.abs(dz)) < r.outer + 1, "слетел с кольца")
		sides[if math.abs(dx) > math.abs(dz) then (if dx > 0 then "в" else "з") else (if dz > 0 then "ю" else "с")] = true
	end
	assert(sides["в"] and sides["з"] and sides["ю"] and sides["с"], "кольцо не замкнуто")
end
-- Поворотный круг крутит машину и не выбрасывает её.
for _, d in Map.turntables do
	local car = { x = d.x + 6, z = d.z, yaw = 0, speed = 0 }
	for _ = 1, 120 do Driving.step(car, 0, true, dt) end
	assert(math.abs(car.yaw - d.spin * 2) < 0.01, "круг не крутит")
	assert(math.abs(math.sqrt((car.x - d.x) ^ 2 + (car.z - d.z) ^ 2) - 6) < 0.2, "круг выбросил машину")
	-- и повернулась она вместе с местом, где стоит
	assert(math.abs(car.x - d.x - 6 * math.cos(car.yaw)) < 0.3 and math.abs(car.z - d.z + 6 * math.sin(car.yaw)) < 0.3, "круг крутит не туда")
end
-- Старт стоит на твёрдом полу: пока ребёнок думает, машину никуда не везёт.
for _, r in Map.routes do
	local sx, sz, spin = Level.carry(r.sx, r.sz)
	assert((sx == 0 and sz == 0 and spin == 0) or r.id == "kolibri", r.name .. ": старт на ленте")
	assert(not Map.crossing(r.gx, r.gz), r.name .. ": точка на полосе")
end

-- Как попало, даже при низком FPS: в стене машина не остаётся.
math.randomseed(11)
for _ = 1, 8 do
	local car, clock, stuck = { x = 0, z = 62, yaw = 0, speed = 0 }, 0, 0
	for _ = 1, 4000 do
		clock += 0.05
		Level.tick(clock)
		Driving.step(car, math.random(-1, 1), math.random() < 0.1, 0.05)
		stuck = if Level.blocked(car.x, car.z, Config.Radius - 0.02) then stuck + 1 else 0
		assert(stuck < 14 and math.abs(car.x) < 193 and math.abs(car.z) < 193, "машина осталась в стене")
	end
end
Level.select("dock")
assert(Level.carry(0, 108) == 0 and #Level.moving == 0)
print("OK: Птичий аэропорт")
