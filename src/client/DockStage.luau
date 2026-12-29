-- Фон сцены «Дока 7»: круглое окно с планетой, посылки и робот-погрузчик. Пол и круглую сцену строит Cutscene.luau.
local StageKit = require(script.Parent:WaitForChild("StageKit"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local UP, FACE = StageKit.UP, StageKit.FACE

function Stage.build(set: Instance, center: Vector3)
	local add = StageKit.new(set, center)
	local steel, dark, orange, cyan, cream = rgb(120, 138, 178), rgb(46, 58, 98), rgb(255, 154, 53), rgb(90, 220, 255), rgb(236, 240, 250)

	-- Стена и окно в космос
	add("Block", move(0, 24, 26), V(240, 56, 1), dark)
	for i = -7, 7 do
		if math.abs(i) > 1 then
			add("Block", move(i * 8, 20, 25.2), V(0.8, 40, 0.8), steel)
		end
	end
	add("Cylinder", move(0, 11.5, 25.2) * FACE, V(0.8, 19, 19), steel)
	add("Cylinder", move(0, 11.5, 24.9) * FACE, V(0.8, 17, 17), rgb(16, 18, 52))
	add("Cylinder", move(-2.6, 13, 24.6) * FACE, V(0.6, 6.4, 6.4), rgb(255, 150, 96))
	add("Egg", move(-2.6, 13, 24.3) * turn(0, 0, 0.35), V(11, 1, 0.3), rgb(255, 214, 150))
	add("Cylinder", move(4.6, 9, 24.6) * FACE, V(0.6, 2, 2), rgb(130, 220, 235))
	for _, p in { { 3, 17 }, { 6, 14.4 }, { -6.4, 9 }, { 1, 6 }, { -3, 6.6 }, { 5.4, 12 }, { -5.8, 16.6 } } do
		add("Ball", move(p[1], p[2], 24.4), Vector3.one * 0.32, cream, M.Neon)
	end
	for i = 0, 7 do -- заклёпки
		local a = i * math.pi / 4
		add("Ball", move(math.cos(a) * 9, 11.5 + math.sin(a) * 9, 24.7), Vector3.one * 0.7, orange)
	end

	-- Посылки слева и справа
	for _, c in { { -12, 2, 12, 4, 0.15 }, { -16.2, 1.7, 12.5, 3.4, -0.3 }, { -13.4, 5.3, 12.2, 2.8, 0.5 }, { 16.4, 1.8, 13, 3.6, 0.25 } } do
		local place = move(c[1], c[2], c[3]) * turn(0, c[5], 0)
		add("Block", place, V(c[4], c[4], c[4]), rgb(214, 160, 100))
		add("Block", place, V(c[4] * 0.2, c[4] + 0.08, c[4] + 0.08), cyan)
		add("Block", place * move(-c[4] * 0.28, c[4] * 0.2, -c[4] / 2 - 0.03), V(c[4] * 0.3, c[4] * 0.22, 0.06), cream)
	end
	-- Погрузчик с глазами держит коробку
	add("Block", move(11.4, 2, 11.5), V(3.6, 2.6, 3.2), orange)
	add("Block", move(11.4, 4.3, 11.9), V(2.8, 2, 2.4), cream)
	add("Block", move(11.4, 4.4, 10.65), V(2.2, 1.1, 0.2), rgb(24, 32, 60))
	for _, s in { -1, 1 } do
		add("Egg", move(11.4 + s * 0.5, 4.4, 10.5), V(0.42, 0.62, 0.12), cyan, M.Neon)
		add("Cylinder", move(11.4 + s * 1.9, 0.8, 11.5), V(0.6, 1.6, 1.6), rgb(34, 40, 60))
		add("Block", move(11.4 + s * 1.2, 1, 8.8), V(0.4, 0.3, 2.6), steel, M.Metal)
	end
	add("Block", move(11.4, 2.2, 8.7), V(2.4, 2.1, 2.1), rgb(214, 160, 100))
	add("Cylinder", move(11.4, 5.9, 11.9) * UP, V(1.2, 0.16, 0.16), steel, M.Metal)
	add("Ball", move(11.4, 6.6, 11.9), Vector3.one * 0.5, orange, M.Neon)
	-- Огоньки вдоль стены
	for i = -6, 6 do
		if math.abs(i) > 1 then
			add("Block", move(i * 8 + 4, 10.4, 24.4), V(3, 0.5, 0.3), if i % 2 == 0 then cyan else orange, M.Neon)
		end
	end
end

return Stage
