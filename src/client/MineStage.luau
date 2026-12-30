-- Место сцены «Шахты самоцветов» (klarik9107): грот с кристаллами, клеть подъёмника, вагонетка с камнями и подземное озеро.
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
	local UP, FACE = turn(0, 0, PI / 2), turn(0, PI / 2, 0)
	local rock = { rgb(70, 74, 98), rgb(60, 64, 88), rgb(84, 82, 108) }
	local brass, wood, dark = rgb(196, 140, 80), rgb(122, 86, 64), rgb(36, 42, 62)
	local gems = { rgb(160, 100, 236), rgb(70, 214, 150), rgb(240, 92, 114), rgb(245, 188, 92), rgb(96, 168, 250) }

	local function crystal(place: CFrame, tall: number, wide: number, color: Color3, neon: boolean?)
		local material = if neon then M.Neon else M.SmoothPlastic
		add("Block", place * move(0, tall * 0.32, 0), V(wide, tall * 0.64, wide), color, material)
		for _, s in { 0, PI } do
			add("Wedge", place * move(0, tall * 0.82, 0) * turn(0, s, 0) * move(0, 0, -wide / 4), V(wide, tall * 0.36, wide / 2), color:Lerp(rgb(255, 255, 255), if s == 0 then 0.32 else 0.14), material)
		end
	end

	-- Пол и задняя стена грота уступами
	add("Block", move(0, -0.5, 10), V(260, 1, 90), rgb(84, 82, 104), M.Slate)
	for n = -9, 9 do
		local tall = 16 + n * n * 0.5 + (n * 7) % 5
		add("Block", move(n * 6.4, tall / 2 - 1, 26 - n * n * 0.16) * turn(0, n * 0.05 + (n % 3 - 1) * 0.12, 0), V(7.4, tall, 7), rock[n % 3 + 1], M.Slate)
		if n % 2 == 0 then
			add("Block", move(n * 6.4 + 2, tall * 0.2, 22 - n * n * 0.16) * turn(0, n, 0), V(5, tall * 0.4, 4), rock[(n + 1) % 3 + 1], M.Slate)
		end
	end
	add("Block", move(0, 30, 32), V(260, 60, 2), rgb(26, 26, 44))
	-- Своды: каменные зубья сверху
	for n = -5, 5 do
		local long = 5 + (n * 5) % 4 * 1.6
		add("Block", move(n * 5.6, 21 - long / 2, 19) * turn(0, n, 0), V(3.2, long, 3.2), rock[(n + 2) % 3 + 1], M.Slate)
		add("Block", move(n * 5.6, 20 - long - 1, 19) * turn(0, n + 0.6, 0), V(1.7, 3, 1.7), rock[n % 3 + 1], M.Slate)
	end

	-- Озеро слева сзади
	add("Egg", move(-15, 0.02, 13), V(17, 0.12, 9), rgb(60, 170, 206), M.Glass, 0.1)
	for n = 0, 3 do
		add("Egg", move(-19 + n * 3, 0.1, 11.4 + n % 2 * 3), V(2.4, 0.06, 0.4), rgb(180, 240, 255), M.Neon, 0.35)
	end

	-- Сцена: срез большой геоды
	add("Cylinder", move(0, 0.05, 0) * UP, V(0.1, 13, 13), rgb(66, 62, 90), M.Slate)
	add("Cylinder", move(0, 0.1, 0) * UP, V(0.12, 11.6, 11.6), rgb(140, 100, 206))
	add("Cylinder", move(0, 0.13, 0) * UP, V(0.12, 9.4, 9.4), rgb(186, 156, 232))
	add("Cylinder", move(0, 0.16, 0) * UP, V(0.12, 6.6, 6.6), rgb(224, 206, 246))
	for n = 0, 13 do
		local a = n / 14 * PI * 2
		if math.sin(a) > -0.3 then -- спереди кристаллы закрыли бы ноги
			crystal(move(math.cos(a) * 6.3, 0, math.sin(a) * 6.3) * turn(math.sin(a) * 0.35, 0, -math.cos(a) * 0.35), 1.3 + n % 3 * 0.45, 0.55, gems[1]:Lerp(rgb(255, 255, 255), n % 3 * 0.15), n % 3 == 0)
		end
	end

	-- Большие кристаллы по бокам
	for n, c in { { -10.5, 9, 7.5, 2, 0.2 }, { -13, 10, 5, 1.6, 0.42 }, { -8.6, 11, 4.2, 1.3, -0.1 }, { 9.6, 11.5, 8.6, 2.2, -0.18 }, { 12.4, 11, 5.6, 1.7, -0.4 }, { 7.6, 13, 4.4, 1.3, 0.1 } } do
		crystal(move(c[1], -0.4, c[2]) * turn(0.1, n * 0.6, c[5]), c[3], c[4], gems[if n <= 3 then 2 else 3]:Lerp(rgb(255, 255, 255), n % 3 * 0.1), false)
	end

	-- Клеть подъёмника в глубине
	add("Block", move(0, 7, 21), V(10, 14, 1), rgb(22, 24, 42))
	for _, s in { -1, 1 } do
		add("Block", move(s * 5, 7, 20.4), V(1, 14, 1.2), wood, M.Wood)
		add("Block", move(s * 1.6, 8, 20.3), V(0.16, 12, 0.16), dark)
		add("Block", move(s * 3.4, 3.4, 20), V(0.4, 6.4, 0.4), brass, M.Metal)
	end
	add("Block", move(0, 14, 20.4), V(12, 1.2, 1.4), wood, M.Wood)
	add("Block", move(0, 6.7, 20), V(7.4, 0.5, 0.6), brass, M.Metal)
	add("Block", move(0, 0.4, 19.8), V(7.4, 0.5, 1.6), brass, M.Metal)
	add("Cylinder", move(0, 12, 20) * FACE, V(0.5, 3, 3), brass, M.Metal)
	add("Cylinder", move(0, 12, 19.8) * FACE, V(0.5, 1, 1), dark)

	-- Вагонетка справа, полная камней
	for _, s in { -1, 1 } do
		add("Block", move(16, 0.12, 6 + s * 1.1), V(17, 0.24, 0.24), rgb(120, 134, 156), M.Metal)
	end
	for n = -3, 3 do
		add("Block", move(16 + n * 2.4, 0.02, 6), V(0.7, 0.2, 3.6), wood, M.Wood)
	end
	add("Block", move(15.4, 2, 6), V(4.6, 2, 3), brass, M.Metal)
	add("Block", move(15.4, 3.1, 6), V(5, 0.3, 3.4), dark, M.Metal)
	for _, x in { 13.9, 16.9 } do
		add("Cylinder", move(x, 0.75, 4.6) * FACE, V(0.4, 1.4, 1.4), dark, M.Metal)
	end
	for n = 1, 5 do
		crystal(move(13.2 + n * 0.8, 2.9, 5.6 + n % 2) * turn(0.3 * (n % 3 - 1), n, 0.3 * (n % 2)), 1.5 + n % 3 * 0.4, 0.8, gems[n], n % 2 == 0)
	end

	-- Фонари
	for _, s in { -1, 1 } do
		add("Block", move(s * 8.4, 4.4, 8), V(0.5, 8.8, 0.5), wood, M.Wood)
		add("Block", move(s * 7.4, 8.6, 8), V(2.6, 0.4, 0.4), wood, M.Wood)
		add("Ball", move(s * 6.4, 7.5, 8), Vector3.one * 1.1, rgb(255, 222, 156), M.Neon)
		add("Cylinder", move(s * 6.4, 8.1, 8) * UP, V(0.24, 1.3, 1.3), brass, M.Metal)
	end
	-- Светящиеся грибы
	for n, p in { { -6.4, 7.6 }, { -7.4, 8.4 }, { 6.8, 8 }, { -17.6, 8 }, { 19, 9.6 } } do
		add("Cylinder", move(p[1], 0.6, p[2]) * UP, V(1.2, 0.3, 0.3), rgb(230, 224, 238))
		add("Egg", move(p[1], 1.2, p[2]), V(1.5, 0.8, 1.5), gems[n]:Lerp(rgb(255, 255, 255), 0.25), M.Neon)
	end
end

Stage.effect = Fireworks.new

return Stage
