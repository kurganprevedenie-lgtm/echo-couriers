-- Место сцены карты «Ночная кухня»: тарелка вместо сцены, окно с луной, полка с банками, чайник и печенье.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local cream, pink, mint, blue = rgb(255, 244, 222), rgb(240, 130, 160), rgb(130, 200, 180), rgb(110, 165, 215)
	local wood, dark, gold, glow = rgb(196, 138, 92), rgb(140, 92, 66), rgb(240, 190, 100), rgb(255, 222, 150)

	-- Стол из досок, плитка на стене
	for i = -14, 14 do
		add("Block", move(i * 8, -0.5, 6), V(7.9, 1, 60), if i % 2 == 0 then wood else rgb(184, 126, 84), M.Wood)
	end
	add("Block", move(0, 20, 26), V(240, 60, 1), rgb(96, 88, 128))
	for x = -9, 9 do
		for y = 0, 1 do
			add("Block", move(x * 6 + y % 2 * 3, 1.8 + y * 3.7, 25.4), V(5.7, 3.4, 0.4), if (x + y) % 3 == 0 then rgb(150, 130, 170) else rgb(122, 112, 156))
		end
	end

	-- Окно с луной и занавески
	add("Block", move(0, 14.5, 25.3), V(15, 12, 0.6), cream)
	add("Block", move(0, 14.5, 25), V(13.6, 10.6, 0.6), rgb(30, 40, 88))
	add("Cylinder", move(3.4, 16.6, 24.6) * FACE, V(0.3, 3.6, 3.6), rgb(226, 234, 255), M.Neon)
	for _, p in { { -4.6, 17.6 }, { -2.4, 12.6 }, { -5, 13.6 }, { 0.2, 18.4 }, { 5, 11.6 } } do
		add("Ball", move(p[1], p[2], 24.6), Vector3.one * 0.3, cream, M.Neon)
	end
	add("Block", move(0, 14.5, 24.5), V(0.5, 10.6, 0.3), cream)
	add("Block", move(0, 14.5, 24.5), V(13.6, 0.5, 0.3), cream)
	for _, s in { -1, 1 } do
		for i = 0, 2 do
			add("Egg", move(s * (8.2 - i * 0.9), 14.8 - i * 0.5, 24.2 - i * 0.2) * turn(0, 0, s * (0.05 + i * 0.09)), V(1.6, 13 - i, 1), if i % 2 == 0 then pink else rgb(250, 164, 186))
		end
	end
	add("Cylinder", move(0, 21.2, 24), V(20, 0.5, 0.5), gold, M.Metal)

	-- Полки с банками по бокам
	for _, s in { -1, 1 } do
		add("Block", move(s * 19, 11.4, 23.6), V(15, 0.6, 3.4), dark, M.Wood)
		for i = -2, 2 do
			local c = ({ rgb(230, 100, 90), gold, mint, blue, pink })[(i * s + 2) % 5 + 1]
			add("Cylinder", move(s * 19 + i * 2.8, 13, 23.4) * UP, V(2.6, 2, 2), c)
			add("Cylinder", move(s * 19 + i * 2.8, 14.5, 23.4) * UP, V(0.5, 2.2, 2.2), cream)
		end
	end

	-- Сцена: тарелка с каёмкой
	add("Cylinder", move(0, 0.06, 0) * UP, V(0.12, 13, 13), cream)
	add("Cylinder", move(0, 0.1, 0) * UP, V(0.12, 11.9, 11.9), blue)
	add("Cylinder", move(0, 0.13, 0) * UP, V(0.12, 11.1, 11.1), cream)
	for i = 0, 11 do
		local a = i * math.pi / 6
		add("Ball", move(math.cos(a) * 6.3, 0.2, math.sin(a) * 6.3), Vector3.one * 0.42, glow, M.Neon)
	end

	-- Чайник слева
	add("Egg", move(-13, 3.2, 11), V(7, 6.2, 7), mint)
	add("Egg", move(-13, 6.2, 11), V(4, 1.2, 4), rgb(96, 166, 148))
	add("Ball", move(-13, 7.2, 11), Vector3.one * 1.1, gold)
	add("Egg", move(-9, 4.2, 10.4) * turn(0, 0, 0.8), V(3.6, 1.2, 1.2), mint)
	for i = 0, 4 do
		local a = math.pi / 2 + i * math.pi / 4
		add("Ball", move(-16 + math.cos(a) * 1.9, 3.6 + math.sin(a) * 1.9, 11), Vector3.one * 1, rgb(96, 166, 148))
	end
	for i = -1, 1 do -- цветочек на боку
		add("Egg", move(-12.4, 3.2, 7.5) * turn(0, 0.15, i * math.pi / 3), V(1.7, 0.6, 0.3), pink)
	end
	add("Ball", move(-12.4, 3.2, 7.4), Vector3.one * 0.6, gold)

	-- Стопка печенья и молоко справа
	for i = 0, 4 do
		local x = 11 + (i % 2) * 0.5
		add("Cylinder", move(x, 0.5 + i * 0.95, 10) * UP, V(0.9, 5, 5), if i % 2 == 0 then rgb(220, 160, 96) else rgb(204, 142, 82))
		for j = 0, 3 do
			local a = j * 1.4 + i
			add("Ball", move(x + math.cos(a) * 2.35, 0.55 + i * 0.95, 10 - math.abs(math.sin(a)) * 2.35), Vector3.one * 0.6, rgb(98, 58, 42))
		end
	end
	add("Block", move(17.6, 3.2, 11.5) * turn(0, -0.3, 0), V(3.6, 6.4, 3.6), cream)
	add("Block", move(17.6, 3, 11.5) * turn(0, -0.3, 0), V(3.7, 1.8, 3.7), blue)
	add("Block", move(17.6, 7, 11.5) * turn(0, -0.3, 0), V(3.6, 1.4, 0.6), blue)
	-- Сахар и ложка на столе
	for _, c in { { -7.6, 3.4, 0.3 }, { -8.7, 4.4, 0.9 }, { 8.4, 3.2, 0.5 } } do
		add("Block", move(c[1], 0.5, c[2]) * turn(0, c[3], 0), V(1, 1, 1), rgb(255, 252, 246))
	end
	add("Egg", move(9.4, 0.25, 0.6) * turn(0, 0.5, 0), V(1.5, 0.35, 2.1), rgb(206, 214, 230), M.Metal)
	add("Cylinder", move(10.6, 0.25, 3) * turn(0, 0.5 + math.pi / 2, 0), V(3.6, 0.3, 0.3), rgb(206, 214, 230), M.Metal)
	-- Лампа над столом
	add("Cylinder", move(0, 13.6, 10) * UP, V(9, 0.12, 0.12), dark)
	add("Egg", move(0, 9.6, 10), V(4.6, 1.8, 4.6), rgb(230, 100, 90))
	add("Ball", move(0, 9, 10), Vector3.one * 1.5, glow, M.Neon)
end

Stage.effect = Fireworks.new

return Stage
