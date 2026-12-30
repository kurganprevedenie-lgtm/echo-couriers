-- Место сцены карты «Луна-парк на Луне»: манеж под звёздами, колесо обозрения, полосатый шатёр, Земля в небе.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local moon, dark, white, bulb = rgb(160, 150, 190), rgb(120, 112, 158), rgb(252, 248, 255), rgb(255, 232, 160)
	local red, yellow, mint, blue, pink, violet = rgb(240, 92, 110), rgb(255, 212, 92), rgb(110, 224, 196), rgb(96, 150, 240), rgb(255, 146, 196), rgb(120, 88, 200)
	local rainbow = { red, yellow, mint, blue, pink, violet }

	add("Block", move(0, -0.5, 10), V(460, 1, 140), moon)
	for i, c in { rgb(92, 66, 150), rgb(66, 48, 128), rgb(46, 36, 104), rgb(32, 26, 80) } do -- вечернее небо полосами
		add("Block", move(0, 6 + (i - 1) * 12, 66 + i * 0.2), V(480, 13, 1), c)
	end
	for i = 0, 27 do
		add("Ball", move((i * 0.618 % 1 - 0.5) * 112, 8 + (i * 0.377 + i * i * 0.13) % 1 * 36, 64), Vector3.one * (0.4 + i % 3 * 0.25), if i % 4 == 0 then bulb else white, M.Neon)
	end
	-- Земля
	add("Ball", move(-23, 26, 60), Vector3.one * 13, rgb(84, 160, 232))
	for i, p in { { -25.4, 28.6, 5, 3.6 }, { -20.6, 24.6, 4.4, 5 }, { -25.6, 22.6, 3.4, 2.4 } } do
		add("Egg", move(p[1], p[2], 54.2 + i % 2 * 0.2), V(p[3], p[4], 1.6), rgb(120, 204, 130))
	end
	for i = -6, 6 do add("Egg", move(i * 13, -1, 48 + i % 3 * 3), V(18, 5 + i % 3 * 2, 8), if i % 2 == 0 then dark else rgb(138, 128, 174)) end

	-- Колесо обозрения с лицом
	local hub = V(17, 14, 40)
	for _, s in { -1, 1 } do add("Block", move(hub.X + s * 4, 6.6, 42) * turn(0, 0, s * 0.55), V(1.2, 16, 1.2), white) end
	for i = 0, 7 do
		local spin = move(hub) * turn(0, 0, i * math.pi / 4 + 0.2)
		add("Block", spin * move(0, 5.4, 0), V(0.5, 8, 0.5), white)
		add("Block", spin * turn(0, 0, math.pi / 8) * move(0, 8.7, 0), V(7.4, 0.5, 0.7), rainbow[i % 6 + 1], M.Neon)
		local at = (spin * move(0, 9.6, 0)).Position
		add("Egg", move(at.X, at.Y - 1, at.Z - 0.6), V(3, 2.6, 2.6), rainbow[(i + 2) % 6 + 1])
	end
	add("Egg", move(hub), V(6.6, 6.6, 3), rgb(255, 240, 190))
	for _, s in { -1, 1 } do
		add("Egg", move(hub.X + s * 1.3, hub.Y + 0.6, 38.3), V(1.3, 1.7, 0.6), rgb(44, 40, 70))
		add("Egg", move(hub.X + s * 2.2, hub.Y - 0.8, 38.5), V(0.9, 0.5, 0.4), pink)
	end
	add("Egg", move(hub.X, hub.Y - 1.4, 38.2), V(1.8, 0.5, 0.4), red)

	-- Шатёр слева
	for i = 0, 5 do
		local k = 1 - i / 6
		add("Cylinder", move(-17, 7 + i * 2, 36) * UP, V(2.1, 18 * k * k * 0.7 + 18 * k * 0.3 + 0.6, 18 * k * k * 0.7 + 18 * k * 0.3 + 0.6), if i % 2 == 0 then red else white)
	end
	for i = -4, 4 do add("Block", move(-17 + i * 1.9, 3, 27.6 + math.abs(i) * 0.7), V(1.92, 6, 0.5), if i % 2 == 0 then red else white) end
	add("Block", move(-15.6, 20.4, 36), V(2.6, 1.4, 0.2), yellow)

	-- Манеж: круг со звездой и мягкий бортик
	add("Cylinder", move(0, 0.05, 0) * UP, V(0.12, 15.4, 15.4), violet)
	add("Cylinder", move(0, 0.08, 0) * UP, V(0.14, 13.4, 13.4), rgb(255, 224, 170))
	for i = 0, 4 do add("Egg", move(0, 0.15, 0) * turn(0, i * math.pi * 2 / 5, 0) * move(0, 0, 2.7), V(2, 0.08, 5.6), if i % 2 == 0 then rgb(255, 196, 110) else rgb(255, 206, 128)) end
	for i = 0, 15 do
		local a = i * math.pi / 8
		add("Egg", move(math.cos(a) * 7.6, 0.4, math.sin(a) * 7.6) * turn(0, -a, 0), V(1.2, 1, 2.9), if i % 2 == 0 then red else yellow)
	end
	-- Гирлянды, шарики и тумбы
	for i = -7, 7 do add("Ball", move(i * 2.2, 12.6 + (i / 7) ^ 2 * 3, 13), Vector3.one * 0.7, if i % 2 == 0 then bulb else pink, M.Neon) end
	for _, s in { -1, 1 } do
		add("Cylinder", move(s * 16, 7.6, 13) * UP, V(15.4, 0.7, 0.7), white)
		for i = 0, 4 do
			local x, y = s * (12.4 + i % 3 * 1.5), 5.4 + i // 3 * 2 + i % 2 * 0.8
			add("Egg", move(x, y, 10.4 + i % 2), V(1.9, 2.3, 1.9), rainbow[(i + (if s > 0 then 2 else 0)) % 6 + 1])
			add("Block", move(x, y - 2.4, 10.4 + i % 2), V(0.08, 2.8, 0.08), white)
		end
		add("Cylinder", move(s * 13.8, 0.8, 10.6) * UP, V(1.6, 4, 4), if s < 0 then blue else red)
		add("Cylinder", move(s * 13.8, 1.7, 10.6) * UP, V(0.3, 4.4, 4.4), yellow)
	end
end

Stage.effect = Fireworks.new

return Stage
