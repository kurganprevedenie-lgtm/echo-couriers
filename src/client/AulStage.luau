-- Место сцены «Аула над облаками» (klarik9107): каменная терраса над облаками, башня, накрытый стол, ковры и рассвет в горах.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local MapKit = require(script.Parent:WaitForChild("MapKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local PI = math.pi

function Stage.build(set: Instance, center: Vector3)
	local function add(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, alpha: number?)
		return MapKit.part(shape, size, CFrame.new(center) * place, color, material, alpha, set)
	end
	local UP = turn(0, 0, PI / 2)
	local STONE = { rgb(206, 182, 146), rgb(190, 164, 130), rgb(218, 196, 162) }
	local CAP, WOOD, RED, GOLD = rgb(230, 212, 180), rgb(134, 90, 60), rgb(190, 54, 62), rgb(246, 200, 110)
	local GRASS = rgb(126, 168, 92)

	-- Терраса и небо рассвета полосами
	add("Block", move(0, -0.5, -10), V(260, 1, 68), GRASS, M.Grass)
	for n = 0, 9 do
		add("Block", move(0, -14 + n * 9, 96 - n * 0.2), V(420, 9.2, 2), rgb(255, 206, 160):Lerp(rgb(112, 158, 220), n / 9))
	end
	add("Ball", move(30, 15, 90), Vector3.one * 15, rgb(255, 236, 178), M.Neon)

	-- Горы: каждая из четырёх повёрнутых клиньев, снег сверху
	local function peak(x: number, z: number, wide: number, tall: number, color: Color3)
		for _, s in { 0, PI } do
			local side = move(x, -6, z) * turn(0, PI / 2 + s, 0)
			local shade = color:Lerp(rgb(255, 224, 196), if s == 0 then 0.22 else 0)
			add("Wedge", side * move(0, tall / 2, -wide / 4), V(wide * 0.5, tall, wide / 2), shade, M.Slate)
			add("Wedge", side * move(-wide * 0.03, tall * 0.835, -wide * 0.085), V(wide * 0.5, tall * 0.34, wide * 0.17), rgb(246, 249, 255), M.Snow)
		end
	end
	for n, p in { { -62, 74, 46, 40 }, { -34, 80, 40, 52 }, { -6, 82, 44, 44 }, { 22, 84, 36, 34 }, { 52, 78, 50, 54 }, { 80, 74, 44, 42 }, { -88, 70, 44, 50 } } do
		peak(p[1], p[2], p[3], p[4], if n % 2 == 0 then rgb(128, 132, 174) else rgb(150, 148, 186))
	end
	-- Море облаков за оградой
	for n = 0, 20 do
		local x, z = -80 + n * 8, 34 + n * 7 % 4 * 7
		add("Egg", move(x, -2 - n % 3 * 0.8, z), V(20 + n % 4 * 3, 7, 10), rgb(252, 248, 252):Lerp(rgb(255, 214, 190), n % 3 * 0.25))
	end

	-- Ограда террасы
	for n = -10, 10 do
		local z = 19 - n * n * 0.07
		add("Block", move(n * 3.4, 0.8, z) * turn(0, n * 0.03, 0), V(3.5, 1.6 + n % 2 * 0.2, 1.1), STONE[n % 3 + 1], M.Slate)
		if n % 5 == 0 then
			add("Block", move(n * 3.4, 1.4, z), V(1.7, 2.8, 1.7), STONE[2], M.Slate)
			add("Block", move(n * 3.4, 3, z), V(2.1, 0.4, 2.1), CAP, M.Slate)
		end
	end

	-- Сцена: круглый каменный двор с узорным ковром
	add("Cylinder", move(0, 0.04, 0) * UP, V(0.1, 15, 15), STONE[1], M.Cobblestone)
	for n, ring in { { 11.6, RED }, { 10.4, GOLD }, { 9.8, rgb(48, 92, 130) }, { 6.4, GOLD }, { 5.8, RED } } do
		add("Cylinder", move(0, 0.08 + n * 0.03, 0) * UP, V(0.12, ring[1], ring[1]), ring[2], M.Fabric)
	end
	for n = 0, 11 do
		local a = n / 12 * PI * 2
		add("Block", move(math.cos(a) * 4.05, 0.2, math.sin(a) * 4.05) * turn(0, -a + PI / 4, 0), V(0.75, 0.12, 0.75), GOLD, M.Fabric)
	end

	-- Башня справа, дом слева
	for k = 0, 3 do
		add("Block", move(-14, 2.4 + k * 4.4, 13), V(7 - k * 0.6, 4.6, 7 - k * 0.6), STONE[k % 3 + 1], M.Brick)
		add("Block", move(-14, 20.4 + k * 1.1, 13), V(6.6 - k * 1.7, 1.1, 6.6 - k * 1.7), rgb(112, 106, 118), M.Slate)
	end
	add("Block", move(-14, 18.6, 13), V(6.4, 2.8, 6.4), STONE[3], M.Brick)
	add("Block", move(-14, 9, 9.9), V(1, 2, 0.4), GOLD, M.Neon)
	add("Block", move(-14, 14, 10.4), V(0.9, 1.6, 0.4), GOLD, M.Neon)
	add("Block", move(17, 3.6, 13), V(15, 7.2, 7), STONE[3], M.Brick)
	add("Block", move(17, 7.4, 13), V(16.4, 0.7, 8.4), CAP, M.Slate)
	for k = 0, 5 do
		add("Block", move(10.8 + k * 2.4, 6.7, 9.2), V(0.5, 0.5, 1.2), rgb(74, 54, 50), M.Wood)
	end
	for _, x in { 12.4, 15.4 } do
		add("Block", move(x, 4, 9.45), V(1.9, 2.4, 0.3), WOOD, M.Wood)
		add("Block", move(x, 4, 9.35), V(1.4, 1.9, 0.3), GOLD, M.Neon)
	end
	add("Block", move(19.4, 2.4, 9.4), V(2.8, 4.8, 0.4), rgb(170, 84, 60), M.WoodPlanks)

	-- Ковры на верёвке между башней и домом
	add("Block", move(-1.5, 9.2, 14), V(20, 0.14, 0.14), rgb(232, 216, 186))
	for n = 0, 3 do
		local x = -8.4 + n * 4.6
		local color = ({ RED, rgb(40, 104, 136), rgb(126, 56, 100), rgb(60, 130, 92) })[n + 1]
		add("Block", move(x, 7, 14), V(3.4, 4.4, 0.2), color, M.Fabric)
		add("Block", move(x, 7, 13.9) * turn(0, 0, PI / 4), V(1.5, 1.5, 0.12), GOLD, M.Fabric)
		add("Block", move(x, 7, 13.84) * turn(0, 0, PI / 4), V(0.8, 0.8, 0.12), color, M.Fabric)
		for _, y in { 5, 9 } do
			add("Block", move(x, y, 13.9), V(3.4, 0.3, 0.14), GOLD, M.Fabric)
		end
	end

	-- Накрытый стол справа: лепёшки, абрикосы, самовар
	add("Cylinder", move(9.4, 1.5, 5.4) * UP, V(0.4, 5, 5), WOOD, M.Wood)
	add("Cylinder", move(9.4, 0.7, 5.4) * UP, V(1.4, 1.4, 1.4), WOOD, M.Wood)
	add("Egg", move(9.4, 3, 6), V(1.7, 2.1, 1.7), rgb(236, 176, 84), M.Metal)
	add("Cylinder", move(9.4, 4.1, 6) * UP, V(0.4, 1, 1), rgb(214, 74, 66))
	for k = 0, 2 do
		add("Egg", move(7.9, 1.9 + k * 0.26, 5), V(1.8, 0.4, 1.8), rgb(240, 182, 104))
		add("Ball", move(10.6 + k % 2 * 0.6, 2, 4 + k * 0.5), Vector3.one * 0.7, rgb(255, 158, 62))
	end

	-- Абрикосовое дерево слева
	add("Block", move(-9, 2.2, 7) * turn(0, 0, 0.1), V(0.9, 4.6, 0.9), WOOD, M.Wood)
	for k = 0, 4 do
		local a = k * PI * 0.4
		local r = if k == 4 then 0 else 1.6
		add("Egg", move(-9.3 + math.cos(a) * r, 5 + k % 2 * 0.6 + (if k == 4 then 1.2 else 0), 7 + math.sin(a) * r), V(3.6, 3, 3.6), rgb(98 + k * 8, 152 + k * 6, 76), M.Grass)
		add("Ball", move(-9.3 + math.cos(a) * 3, 5 + k % 2, 7 - math.abs(math.sin(a)) * 2.6), Vector3.one * 0.7, rgb(255, 158, 62))
	end
end

Stage.effect = Fireworks.new

return Stage
