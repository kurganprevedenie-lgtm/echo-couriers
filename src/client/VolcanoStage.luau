-- Место сцены карты «Остров Вулкан»: пляж на закате, спящий вулкан, пальмы с гирляндой, костёр и доски для прибоя.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local sand, sea, lava, rock = rgb(232, 200, 146), rgb(58, 150, 178), rgb(255, 116, 44), rgb(96, 78, 92)
	local wood, leaf, glow, white = rgb(154, 104, 70), rgb(66, 146, 92), rgb(255, 214, 130), rgb(255, 250, 238)
	local red, teal, yellow = rgb(226, 82, 72), rgb(60, 176, 170), rgb(255, 206, 86)

	add("Block", move(0, -0.5, -17), V(420, 1, 86), sand, M.Sand)
	add("Block", move(0, -0.7, 42), V(420, 1, 40), sea)
	for i, c in { rgb(255, 150, 110), rgb(250, 120, 120), rgb(196, 96, 140), rgb(116, 78, 146) } do -- закатное небо полосами
		add("Block", move(0, 6 + (i - 1) * 12, 58 + i * 0.2), V(460, 13, 1), c)
	end
	add("Cylinder", move(16, 9, 56) * FACE, V(0.5, 13, 13), rgb(255, 224, 140), M.Neon)
	for i = 0, 4 do -- дорожка от солнца на воде
		add("Block", move(16 + i % 2, -0.1, 54 - i * 5), V(9 - i, 0.06, 0.8), glow, M.Neon)
	end
	for i = -6, 6 do
		add("Egg", move(i * 9, -0.1, 25 + i % 2), V(11, 0.7, 2.4), white) -- пена прибоя
	end

	-- Вулкан слева вдали, спит и улыбается
	for i = 0, 5 do
		add("Cylinder", move(-15, 1.5 + i * 3, 46) * UP, V(3.1, 27 - i * 3.9, 27 - i * 3.9), if i % 2 == 0 then rock else rgb(112, 90, 98))
	end
	add("Cylinder", move(-15, 18.3, 46) * UP, V(0.6, 6, 6), lava, M.Neon)
	for i, x in { -3, 1.5, 4 } do
		for j = 0, 2 + i % 2 do
			add("Egg", move(-15 + x + j * x * 0.16, 16.5 - j * 2.6, 42.2 - j * 1.7), V(1.7, 3.4, 1.2), if j % 2 == 0 then lava else rgb(255, 150, 60), M.Neon)
		end
	end
	for i = 1, 4 do
		add("Egg", move(-15 + i * 2.2, 19 + i * 2.8, 47), V(4 + i * 1.6, 3 + i, 3), rgb(255, 206, 196)).Transparency = 0.15 + i * 0.1
	end

	-- Сцена: плот из бревен с ракушками
	add("Cylinder", move(0, 0.05, 0) * UP, V(0.12, 14, 14), rgb(206, 160, 104))
	for i = -5, 5 do
		local long = math.sqrt(6.6 ^ 2 - (i * 1.15) ^ 2) * 2
		add("Block", move(i * 1.15, 0.12, 0), V(1.08, 0.14, long), if i % 2 == 0 then wood else rgb(172, 120, 82), M.WoodPlanks)
	end
	for i = 0, 9 do
		local a = i * math.pi / 5
		add("Egg", move(math.cos(a) * 7.1, 0.25, math.sin(a) * 7.1), V(0.8, 0.5, 0.8), if i % 2 == 0 then rgb(255, 176, 160) else white)
	end

	-- Пальмы по бокам и гирлянда огоньков
	for _, s in { -1, 1 } do
		for i = 0, 5 do
			add("Cylinder", move(s * (15 - i * i * 0.13), 1.4 + i * 2.4, 12) * turn(0, 0, s * i * 0.05) * UP, V(2.6, 1.5 - i * 0.12, 1.5 - i * 0.12), if i % 2 == 0 then wood else rgb(174, 124, 84))
		end
		for i = 0, 6 do
			add("Egg", move(s * 11.6, 15, 12) * turn(0, i * 0.9, 0) * turn(-0.4, 0, 0) * move(0, 0.2, -3), V(1.8, 0.4, 6.6), if i % 2 == 0 then leaf else rgb(96, 178, 96))
		end
		for i = 0, 2 do add("Ball", move(s * 11.6 + i - 1, 14.2, 11.2), Vector3.one * 1.1, rgb(118, 78, 54)) end
	end
	for i = -6, 6 do
		add("Ball", move(i * 1.8, 11.4 + (i / 6) ^ 2 * 2.6, 11.6), Vector3.one * 0.6, ({ glow, rgb(255, 140, 120), rgb(130, 224, 214) })[i % 3 + 1], M.Neon)
	end
	-- Доски для прибоя и костёр
	for i, c in { red, teal, yellow } do
		add("Egg", move(9.4 + i * 1.7, 3, 13.4) * turn(0.1, 0, i * 0.06 - 0.1), V(1.7, 6.4, 0.4), c)
		add("Block", move(9.4 + i * 1.7, 3, 13.1) * turn(0.1, 0, i * 0.06 - 0.1), V(0.25, 5.4, 0.2), white)
	end
	for i = 0, 2 do add("Cylinder", move(-11, 0.5, 8.4) * turn(0, i * 1.05, 0.25), V(3.4, 0.6, 0.6), wood, M.Wood) end
	add("Egg", move(-11, 1.7, 8.4), V(1.8, 2.6, 1.8), lava, M.Neon)
	add("Egg", move(-11, 1.5, 8.1), V(1.1, 1.8, 1.4), glow, M.Neon)
	-- Кокосовый коктейль, краски цветов, камни
	add("Egg", move(-8.6, 0.8, 5), V(1.8, 1.6, 1.8), rgb(122, 82, 56))
	add("Cylinder", move(-8.6, 1.56, 5) * UP, V(0.1, 1.3, 1.3), white)
	add("Cylinder", move(-8.3, 2.1, 5) * turn(0, 0, -0.3) * UP, V(1.6, 0.18, 0.18), red)
	for _, s in { -1, 1 } do
		add("Egg", move(s * 21, 1, 9), V(9, 6, 6), leaf)
		add("Egg", move(s * 25, 1, 7), V(8, 4.6, 6), rgb(96, 178, 96))
		for i = 0, 2 do add("Egg", move(s * (18.6 + i * 2.4), 3.2 + i % 2, 6.6), V(1.5, 1.5, 0.8), ({ rgb(255, 140, 180), yellow, red })[i + 1]) end
	end
end

Stage.effect = Fireworks.new

return Stage
