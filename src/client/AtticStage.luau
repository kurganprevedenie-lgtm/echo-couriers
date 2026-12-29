-- Место сцены карты «Чердак после полуночи»: крышка шкатулки вместо сцены, окно с луной, гирлянда и старые вещи.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))

local Stage = {}
local M = Enum.Material
local rgb = Color3.fromRGB

function Stage.build(set: Instance, center: Vector3)
	local function add(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		if shape == "Egg" then -- вытянутый шар
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		else
			p.Shape = (Enum.PartType :: any)[shape]
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.Color, p.Material = size, color, material or M.SmoothPlastic
		p.CFrame = CFrame.new(center) * place
		p.Parent = set
		return p
	end
	local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
	local UP, FACE = turn(0, 0, math.pi / 2), turn(0, math.pi / 2, 0)
	local wood, dark, pale = rgb(112, 76, 66), rgb(66, 46, 54), rgb(156, 110, 82)
	local brass, cream, red = rgb(206, 160, 88), rgb(232, 212, 178), rgb(160, 66, 62)
	local teal, plum, glow = rgb(62, 112, 112), rgb(104, 74, 116), rgb(255, 216, 140)

	-- Доски пола и стена
	for i = -19, 19 do
		add("Block", move(i * 6, -0.5, 10), V(5.9, 1, 90), if i % 2 == 0 then rgb(98, 70, 68) else rgb(88, 62, 64), M.Wood)
	end
	add("Block", move(0, 26, 25), V(240, 58, 1), rgb(72, 56, 78), M.Wood)
	for i = -14, 14 do
		add("Block", move(i * 8, 26, 24.4), V(0.4, 58, 0.4), dark)
	end
	for _, s in { -1, 1 } do -- балки крыши
		add("Block", move(s * 22, 18, 20) * turn(0, 0, s * 0.42), V(1.8, 52, 1.8), wood, M.Wood)
	end

	-- Круглое окно с луной
	add("Cylinder", move(0, 11, 24.2) * FACE, V(0.6, 17, 17), pale, M.Wood)
	add("Cylinder", move(0, 11, 24) * FACE, V(0.6, 15.4, 15.4), rgb(34, 48, 92))
	add("Cylinder", move(3.6, 13, 23.8) * FACE, V(0.6, 5, 5), rgb(196, 214, 240), M.Neon)
	add("Cylinder", move(4.7, 13.7, 23.7) * FACE, V(0.6, 4, 4), rgb(34, 48, 92))
	for _, p in { { -4, 14 }, { -5, 10 }, { -2, 16 }, { 5, 8.6 } } do
		add("Ball", move(p[1], p[2], 23.6), Vector3.one * 0.35, cream, M.Neon)
	end
	add("Block", move(0, 11, 23.5), V(0.6, 15.6, 0.4), pale, M.Wood)
	add("Block", move(0, 11, 23.5), V(15.6, 0.6, 0.4), pale, M.Wood)

	-- Сцена: крышка музыкальной шкатулки
	add("Cylinder", move(0, 0.05, 0) * UP, V(0.1, 12.4, 12.4), brass)
	add("Cylinder", move(0, 0.1, 0) * UP, V(0.12, 11.4, 11.4), red)
	add("Cylinder", move(0, 0.13, 0) * UP, V(0.12, 8.2, 8.2), rgb(150, 128, 116))
	for i = 0, 11 do
		local a = i * math.pi / 6
		add("Ball", move(math.cos(a) * 5.95, 0.2, math.sin(a) * 5.95), Vector3.one * 0.4, glow, M.Neon)
	end

	-- Гирлянда
	for i = -7, 7 do
		local colors = { glow, rgb(240, 130, 110), rgb(130, 200, 190) }
		add("Egg", move(i * 2.6, 8.4 + (i / 7) ^ 2 * 2.6, 15), V(0.5, 0.75, 0.5), colors[(i + 7) % 3 + 1], M.Neon)
	end

	-- Кубики слева, чемоданы справа, пуговицы и катушка
	for _, c in { { -11, 1.7, 10, 3.4, teal, 0.2 }, { -14.8, 1.7, 11, 3.4, red, -0.25 }, { -12.7, 5, 10.6, 3.2, brass, 0.5 } } do
		local place = move(c[1], c[2], c[3]) * turn(0, c[6], 0)
		add("Block", place, V(c[4], c[4], c[4]), c[5])
		add("Block", place * move(0, 0, -c[4] / 2), V(c[4] * 0.72, c[4] * 0.72, 0.1), cream)
		add("Cylinder", place * move(0, 0, -c[4] / 2 - 0.05) * FACE, V(0.1, c[4] * 0.4, c[4] * 0.4), c[5])
	end
	for i, c in { { 8, 3, rgb(126, 78, 58) }, { 6.6, 2.4, teal }, { 5, 2, red } } do
		local place = move(13.5, ({ 1.5, 4.2, 6.4 })[i], 11.5) * turn(0, ({ 0.1, -0.16, 0.2 })[i], 0)
		add("Block", place, V(c[1], c[2], 4.4), c[3])
		for _, s in { -1, 1 } do
			add("Block", place * move(s * c[1] * 0.3, 0, 0), V(0.5, c[2] + 0.1, 4.5), brass)
		end
		add("Block", place * move(0, 0.1, -2.3), V(1.4, 0.4, 0.4), dark)
	end
	for _, b in { { -7.6, 3, teal }, { 8, 2, plum }, { 9.6, 4.6, brass } } do
		add("Cylinder", move(b[1], 0.15, b[2]) * UP, V(0.3, 1.8, 1.8), b[3])
		for _, s in { -1, 1 } do
			add("Cylinder", move(b[1] + s * 0.25, 0.32, b[2]) * UP, V(0.06, 0.28, 0.28), dark)
		end
	end
	for _, s in { -1, 1 } do
		add("Cylinder", move(-9.4 + s * 1.1, 1.2, 6), V(0.4, 2.4, 2.4), pale, M.Wood)
	end
	add("Cylinder", move(-9.4, 1.2, 6), V(1.9, 1.8, 1.8), plum)
end

Stage.effect = Fireworks.new

return Stage
