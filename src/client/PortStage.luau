-- Место сцены карты «Ледяной порт»: льдина вместо сцены, северное сияние, маяк, корабль во льду и гирлянда флажков.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local snow, ice, red, white = rgb(196, 212, 236), rgb(150, 216, 242), rgb(214, 82, 76), rgb(246, 249, 255)
	local night, glow, gold = rgb(40, 52, 108), rgb(255, 222, 150), rgb(255, 200, 90)

	add("Block", move(0, -0.5, 10), V(260, 1, 90), snow, M.Snow)
	add("Block", move(0, 24, 42), V(260, 70, 1), night)
	add("Block", move(0, 3, 41.4), V(260, 12, 0.4), rgb(96, 92, 160)) -- розовая полоска зари
	add("Block", move(0, -0.2, 26), V(260, 0.8, 26), rgb(44, 104, 156)) -- вода порта

	-- Северное сияние: полосы разной высоты
	for i = -12, 12 do
		local c = ({ rgb(110, 240, 190), rgb(90, 200, 240), rgb(170, 130, 240) })[i % 3 + 1]
		local h = 9 + math.sin(i * 0.9) * 3
		add("Block", move(i * 3.1, 24 + math.sin(i * 0.6) * 3.4, 40 - math.cos(i * 0.6) * 1.5), V(2.5, h, 0.3), c, M.Neon).Transparency = 0.55
	end
	for i = 1, 22 do
		add("Ball", move((i * 37 % 100 - 50) * 1.1, 14 + i * 53 % 24, 39.4), Vector3.one * (0.3 + i % 3 * 0.12), white, M.Neon)
	end

	-- Льдина, на которой выступают
	add("Cylinder", move(0, 0.06, 0) * UP, V(0.12, 14, 14), rgb(96, 170, 216))
	add("Cylinder", move(0, 0.1, 0) * UP, V(0.12, 13, 13), ice, M.Ice)
	for i = 0, 5 do
		local a = i * 1.05
		add("Egg", move(math.cos(a) * 3.8, 0.18, math.sin(a) * 3.8) * turn(0, a * 2, 0), V(0.16, 0.05, 2.2), white)
	end
	for i = 0, 9 do
		local a = i * math.pi / 5
		add("Ball", move(math.cos(a) * 6.7, 0.25, math.sin(a) * 6.7), Vector3.one * 0.44, glow, M.Neon)
	end

	-- Маяк слева
	for i = 0, 4 do
		add("Cylinder", move(-17, 1.6 + i * 3, 22) * UP, V(3, 6.4 - i * 0.7, 6.4 - i * 0.7), if i % 2 == 0 then red else white)
	end
	add("Cylinder", move(-17, 16.8, 22) * UP, V(2, 2.6, 2.6), glow, M.Neon)
	add("Egg", move(-17, 18.4, 22), V(4.4, 2.2, 4.4), red)
	add("Egg", move(-17, 0.6, 22), V(13, 2.6, 8), white)
	for _, s in { -1, 1 } do -- луч в обе стороны, прозрачный
		add("Egg", move(-17 + s * 9, 16.8, 24), V(17, 1.6, 0.4), glow, M.Neon).Transparency = 0.7
	end

	-- Кораблик справа вмёрз в лёд
	add("Egg", move(17, 1.6, 21), V(20, 5.4, 7), red)
	add("Block", move(17, 3.5, 21), V(15, 0.8, 6), white)
	add("Block", move(18, 6, 21), V(7.4, 4.4, 4.4), white)
	add("Block", move(18, 6.4, 18.7), V(5.4, 1.5, 0.2), glow, M.Neon)
	add("Cylinder", move(19.6, 9.8, 21) * UP, V(3.4, 2, 2), gold)
	add("Cylinder", move(19.6, 11.8, 21) * UP, V(0.7, 2.2, 2.2), night)
	for i = -1, 1 do
		add("Cylinder", move(14 + i * 3.4, 2, 17.7) * FACE, V(0.4, 1.3, 1.3), gold)
	end

	-- Льдины, сугробы, ящики
	for _, p in { { -6, 24, 7 }, { 4, 28, 9 }, { -28, 20, 9 }, { 31, 24, 8 } } do
		add("Egg", move(p[1], 0.35, p[2]), V(p[3], 1.2, p[3] * 0.6), white)
	end
	for _, s in { -1, 1 } do
		add("Egg", move(s * 12.5, 0.2, 9), V(8, 3.4, 5), white)
		add("Egg", move(s * 23, 0.2, 7), V(12, 5, 7), snow)
		-- Ёлочки
		add("Cylinder", move(s * 13, 1.4, 12) * UP, V(2.8, 0.7, 0.7), rgb(140, 96, 74), M.Wood)
		for j = 0, 2 do
			add("Egg", move(s * 13, 3 + j * 1.6, 12), V(4.6 - j * 1.2, 2.4, 4.6 - j * 1.2), rgb(52, 118, 108))
			add("Egg", move(s * 13, 3.7 + j * 1.6, 12), V(3.4 - j, 1.1, 3.4 - j), white)
		end
	end
	add("Block", move(-9, 1, 6.6) * turn(0, 0.4, 0), V(2, 2, 2), rgb(176, 126, 88), M.Wood)
	add("Block", move(-9, 1, 6.6) * turn(0, 0.4, 0), V(0.4, 2.06, 2.06), rgb(90, 200, 200))
	-- Флажки на верёвке, как на праздничном корабле
	for i = -7, 7 do
		add("Block", move(i * 2.2, 11.6 + (i / 7) ^ 2 * 3, 14) * turn(0, 0, i * 0.1 + math.pi / 4), V(1.1, 1.1, 0.14), ({ red, gold, rgb(90, 190, 200), white })[i % 4 + 1])
	end
end

Stage.effect = Fireworks.new

return Stage
