-- «Остров Вулкан»: лава в бродах, гейзеры и мосты. luau tests/volcano.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Map = require("../src/shared/Volcano")
local dt = 1 / 60
Level.select("volcano")

-- Лава: плавно, каждый круг одинаково, предупреждает больше чем за секунду до того, как закроет брод.
for i, ford in Map.fords do
	local open, closed, warned = 0, 0, nil
	for step = 0, Map.LAVA.period * 120 - 1 do
		local t = step / 60
		local k = Map.lava(i, t)
		assert(k >= 0 and k <= 1 and math.abs(Map.lava(i, t + Map.LAVA.period) - k) < 1e-6)
		assert(math.abs(Map.lava(i, t + dt) - k) < 0.05, "лава прыгает")
		Level.tick(t)
		if Level.blocked(ford.x, ford.z, Config.Radius) then
			closed += dt
			assert(t < Map.LAVA.period or (warned and t - warned > 1.2), "закрылось без предупреждения")
		else
			open += dt
		end
		warned = if Map.warning(i, t) then warned or t else nil
	end
	assert(open > closed * 1.2 and closed > 8, `брод {i}: открыт {open}, закрыт {closed}`)
end
-- Мосты открыты всегда.
for t = 0, 18, 0.5 do
	Level.tick(t)
	for _, p in { { 0, 120 }, { -120, -10 }, { 120, -10 } } do
		for step = -14, 14, 2 do
			local x, z = if p[1] == 0 then step else p[1], if p[1] == 0 then p[2] else p[2] + step
			assert(not Level.blocked(x, z, Config.Radius), "мост закрыт")
		end
	end
end

-- Лава застала машину в броде: выносит на берег, это не авария.
for i, ford in Map.fords do
	for a = -8, 8, 4 do
		for b = -6, 6, 3 do
			local car = { x = ford.x + (if ford.push == "x" then b else a), z = ford.z + (if ford.push == "x" then a else b), yaw = 0.4, speed = 0 }
			local start = Map.LAVA.period * 2 - ford.shift + Map.LAVA.low - 1
			for step = 0, 200 do
				Level.tick(start + step * dt)
				assert(not Driving.step(car, 0, true, dt), "толчок посчитан аварией")
			end
			assert(not Level.blocked(car.x, car.z, Config.Radius - 0.05), `брод {i}: машина осталась в лаве`)
		end
	end
end

-- Гейзер: тихий не трогает, струя поднимает плавно и разгоняет, рядом с кругом ничего.
for i, g in Map.geysers do
	assert(not Level.blocked(g.x, g.z, 7), "гейзер у стены")
	Level.tick(0)
	local top, last = 0, Level.lift(g.x, g.z)
	for step = 0, 60 * 16 do
		Level.tick(step * dt)
		local up = Level.lift(g.x, g.z)
		assert(math.abs(up - last) < 0.15, "гейзер дёргает")
		assert(Level.lift(g.x + 6, g.z) == 0)
		top, last = math.max(top, up), up
	end
	assert(top > 4 and top < 6)
	local hot, cold = 0, 0
	for step = 0, 60 * 8 do
		if Map.spout(i, step * dt) > 0.6 then hot = step * dt elseif Map.spout(i, step * dt) == 0 then cold = step * dt end
	end
	local speeds = {}
	for k, t in { hot, cold } do
		Level.tick(t)
		local car: Driving.Body = { x = g.x, z = g.z, yaw = 0, speed = Config.Speed }
		Driving.step(car, 0, false, dt)
		speeds[k] = car.speed
	end
	assert(speeds[1] > speeds[2] * 1.2, "гейзер не разгоняет")
end
for _, r in Map.routes do
	for _, g in Map.geysers do
		assert((r.cx - g.x) ^ 2 + (r.cz - g.z) ^ 2 > 49 and (r.gx - g.x) ^ 2 + (r.gz - g.z) ^ 2 > 100 and (r.sx - g.x) ^ 2 + (r.sz - g.z) ^ 2 > 100, r.name .. ": гейзер на важном месте")
	end
end

-- Как попало, даже при низком FPS: в стене машина не остаётся.
math.randomseed(9)
for _ = 1, 8 do
	local car, clock, stuck = { x = 24, z = 100, yaw = 0, speed = 0 }, 0, 0
	for _ = 1, 4000 do
		clock += 0.05
		Level.tick(clock)
		Driving.step(car, math.random(-1, 1), math.random() < 0.1, 0.05)
		stuck = if Level.blocked(car.x, car.z, Config.Radius - 0.02) then stuck + 1 else 0
		assert(stuck < 14 and math.abs(car.x) < 152 and math.abs(car.z) < 152, "машина осталась в стене")
	end
end
Level.select("dock")
assert(Level.lift(0, -72) == 0 and #Level.moving == 0)
print("OK: Остров Вулкан")
