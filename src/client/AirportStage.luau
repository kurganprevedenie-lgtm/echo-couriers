-- Место сцены карты «Птичий аэропорт»: смотровая площадка, за перилами полоса с самолётом, башня-скворечник, ветер в «колдуне».
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local grass, tarmac, white, ink = rgb(132, 194, 122), rgb(88, 98, 124), rgb(252, 250, 246), rgb(46, 50, 72)
	local red, yellow, blue, mint, orange = rgb(232, 88, 80), rgb(255, 208, 84), rgb(84, 156, 232), rgb(110, 206, 178), rgb(255, 154, 72)

	add("Block", move(0, -0.5, -17), V(420, 1, 78), rgb(186, 196, 214))
	add("Block", move(0, -0.7, 44), V(420, 1, 46), grass, M.Grass)
	add("Block", move(0, -0.15, 34), V(420, 0.2, 10), tarmac)
	for i = -7, 7 do add("Block", move(i * 9, 0, 34), V(4.4, 0.1, 0.6), white) end
	for i, c in { rgb(196, 232, 252), rgb(160, 212, 250), rgb(124, 188, 244), rgb(98, 164, 232) } do -- утреннее небо
		add("Block", move(0, 6 + (i - 1) * 12, 64 + i * 0.2), V(460, 13, 1), c)
	end
	add("Cylinder", move(-20, 23, 62) * FACE, V(0.5, 9, 9), rgb(255, 236, 150), M.Neon)
	for i, p in { { -6, 27, 5 }, { 20, 24, 6 }, { 34, 14, 5 }, { -36, 12, 6 } } do -- облака
		for j = -1, 1 do add("Egg", move(p[1] + j * p[3] * 0.7, p[2] - math.abs(j) * 0.8, 60), V(p[3] * 1.5, p[3] * (if j == 0 then 1 else 0.7), 2), white) end
	end

	-- Башня-скворечник слева вдали
	add("Cylinder", move(-19, 7, 50) * UP, V(15, 5, 5), white)
	for i = 0, 2 do add("Cylinder", move(-19, 3 + i * 4.4, 50) * UP, V(1.3, 5.2, 5.2), if i % 2 == 0 then red else yellow) end
	add("Cylinder", move(-19, 16.5, 50) * UP, V(5, 8.6, 8.6), rgb(170, 228, 252))
	add("Egg", move(-19, 20, 50), V(10.4, 5, 10.4), red)
	for _, s in { -1, 1 } do
		add("Egg", move(-19 + s * 1.8, 17, 46), V(2.4, 2.8, 1), white)
		add("Egg", move(-19 + s * 1.7, 16.9, 45.5), V(1.3, 1.7, 0.6), ink)
	end
	add("Egg", move(-19, 15.6, 45), V(1.9, 1.2, 2.6), orange)

	-- Самолёт-гусь на полосе справа
	local plane = move(15, 5, 40) * turn(0, 0.25, 0)
	add("Egg", plane, V(24, 7.6, 8), rgb(120, 190, 240))
	add("Egg", plane * move(1, -1, -0.4), V(20, 5.6, 7.4), white)
	add("Egg", plane * move(-9.4, 1.6, 0), V(7.4, 7, 7), rgb(120, 190, 240))
	add("Egg", plane * move(-14, 0.8, 0), V(5, 2, 3), orange)
	add("Egg", plane * move(-10.6, 2.8, -2.8), V(2, 2.6, 1.4), white)
	add("Egg", plane * move(-11.1, 2.8, -3.3), V(1.1, 1.6, 0.8), ink)
	add("Cylinder", plane * move(-6.2, 0.4, 0), V(1.5, 8, 8), red)
	add("Egg", plane * move(1, 0.4, -7), V(6, 1, 11), blue)
	add("Egg", plane * move(11, 3.6, 0) * turn(0, 0, -0.5), V(2.6, 6.4, 1), blue)
	for i = -1, 3 do add("Ball", plane * move(i * 2.6, 1, -3.5), Vector3.one * 1.3, rgb(255, 240, 180), M.Neon) end

	-- Сцена: поворотный круг с полосками
	add("Cylinder", move(0, 0.05, 0) * UP, V(0.12, 15, 15), yellow)
	add("Cylinder", move(0, 0.08, 0) * UP, V(0.14, 14, 14), rgb(108, 126, 176))
	for i = 0, 5 do
		add("Block", move(0, 0.16, 0) * turn(0, i * math.pi / 3, 0) * move(0, 0, 4.4), V(1.6, 0.06, 4.4), if i % 2 == 0 then white else rgb(255, 224, 140))
	end
	-- Перила и огни полосы
	for i = -8, 8 do
		add("Cylinder", move(i * 3.4, 1.5, 14) * UP, V(3, 0.4, 0.4), white)
		if i % 2 == 0 then add("Ball", move(i * 3.4, 3.2, 14), Vector3.one * 0.8, if i % 4 == 0 then mint else red, M.Neon) end
	end
	for _, y in { 1.6, 2.8 } do add("Block", move(0, y, 14), V(60, 0.3, 0.3), blue) end
	-- Чемоданы слева, лавочка и «колдун» справа
	for i, c in { { -11.4, 1.3, 8, 4.6, 2.6, red }, { -11, 3.6, 8.2, 3.8, 2, yellow }, { -10.8, 5.3, 8, 2.8, 1.4, mint }, { -15.4, 1.6, 9, 2.6, 3.2, blue } } do
		add("Block", move(c[1], c[2], c[3]) * turn(0, i * 0.12 - 0.2, 0), V(c[4], c[5], 1.9), c[6])
		add("Block", move(c[1], c[2], c[3]) * turn(0, i * 0.12 - 0.2, 0), V(c[4] + 0.1, 0.35, 2), white)
		add("Block", move(c[1], c[2] + c[5] / 2 + 0.2, c[3]), V(1.1, 0.35, 0.4), ink)
	end
	add("Block", move(12, 1.5, 8.6), V(6, 0.4, 2), blue)
	add("Block", move(12, 2.9, 9.6) * turn(0.12, 0, 0), V(6, 1.8, 0.35), blue)
	for _, s in { -1, 1 } do add("Block", move(12 + s * 2.4, 0.7, 8.6), V(0.4, 1.5, 1.8), ink) end
	add("Cylinder", move(18.6, 6, 11) * UP, V(12, 0.5, 0.5), white)
	for j = 0, 4 do add("Cylinder", move(17.6 - j * 1.3, 11.4 - j * 0.35, 11) * turn(0, 0, 0.25), V(1.4, 2.4 - j * 0.3, 2.4 - j * 0.3), if j % 2 == 0 then orange else white) end
end

Stage.effect = Fireworks.new

return Stage
