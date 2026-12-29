-- Место сцены на карте «Москва»: площадь с кирпичной стеной и башней, осенние листья и шарики вместо салюта.
local MoscowStage = {}

local M = Enum.Material
local BRICK, WHITE, GREEN = Color3.fromRGB(158, 66, 54), Color3.fromRGB(236, 226, 210), Color3.fromRGB(62, 116, 88)
local GOLD, IRON = Color3.fromRGB(235, 180, 80), Color3.fromRGB(52, 54, 66)
local WARM = Color3.fromRGB(255, 205, 125)
local LEAVES = { Color3.fromRGB(255, 140, 50), Color3.fromRGB(255, 205, 75), Color3.fromRGB(225, 85, 55) }
local FLAT = CFrame.Angles(0, 0, math.pi / 2)

function MoscowStage.build(stage: Instance, center: Vector3)
	local function add(class: string, shape: Enum.PartType?, size: Vector3, place: CFrame, color: Color3, material: Enum.Material): BasePart
		local p = Instance.new(class) :: any
		if shape then
			p.Shape = shape
		end
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.CFrame = CFrame.new(center) * place
		p.Color = color
		p.Material = material
		p.Parent = stage
		return p
	end
	local function box(x: number, y: number, z: number, w: number, h: number, d: number, color: Color3, material: Enum.Material)
		return add("Part", nil, Vector3.new(w, h, d), CFrame.new(x, y, z), color, material)
	end
	local function ball(x: number, y: number, z: number, size: number, color: Color3, material: Enum.Material)
		return add("Part", Enum.PartType.Ball, Vector3.one * size, CFrame.new(x, y, z), color, material)
	end
	local function pole(x: number, y: number, z: number, height: number, width: number, color: Color3, material: Enum.Material)
		return add("Part", Enum.PartType.Cylinder, Vector3.new(height, width, width), CFrame.new(x, y, z) * FLAT, color, material)
	end
	-- Крыша-шатёр из четырёх клиньев.
	local function tent(x: number, y: number, z: number, width: number, height: number, color: Color3)
		for i = 0, 3 do
			local side = CFrame.new(x, y + height / 2, z) * CFrame.Angles(0, i * math.pi / 2, 0)
			add("CornerWedgePart", nil, Vector3.new(width / 2, height, width / 2), side * CFrame.new(width / 4, 0, width / 4) * CFrame.Angles(0, math.pi / 2, 0), color, M.Slate)
		end
	end

	-- Брусчатка и круг, на котором стоит персонаж
	box(0, -0.5, 40, 300, 1, 160, Color3.fromRGB(168, 160, 166), M.Cobblestone)
	add("Part", Enum.PartType.Cylinder, Vector3.new(0.2, 13.4, 13.4), CFrame.new(0, 0.02, 0) * FLAT, BRICK, M.Brick)
	add("Part", Enum.PartType.Cylinder, Vector3.new(0.2, 12.2, 12.2), CFrame.new(0, 0.06, 0) * FLAT, Color3.fromRGB(226, 216, 206), M.Pavement)

	-- Кирпичная стена с зубцами
	box(0, 4, 26, 220, 8, 3, BRICK, M.Brick)
	box(0, 7.6, 24.4, 220, 0.5, 0.4, WHITE, M.SmoothPlastic)
	for x = -108, 108, 3 do
		if math.abs(x + 15) > 6 then
			for _, s in { -1, 1 } do -- зубец с выемкой посередине
				box(x + s * 0.55, 9.1, 25.2, 0.7, 2.2, 1, BRICK, M.Brick)
			end
			box(x, 8.7, 25.2, 1.8, 1.4, 1, BRICK, M.Brick)
		end
	end

	-- Башня с часами и звездой, чуть сбоку, чтобы её не закрывал персонаж
	local bx, bz = -15, 26
	box(bx, 4.75, bz, 9, 9.5, 9, BRICK, M.Brick)
	box(bx, 9.7, bz, 10, 0.8, 10, WHITE, M.SmoothPlastic)
	box(bx, 13, bz, 6.4, 6, 6.4, BRICK, M.Brick)
	box(bx, 16.2, bz, 7.2, 0.6, 7.2, WHITE, M.SmoothPlastic)
	add("Part", Enum.PartType.Cylinder, Vector3.new(0.3, 4.4, 4.4), CFrame.new(bx, 12.9, bz - 3.3) * CFrame.Angles(0, math.pi / 2, 0), GOLD, M.SmoothPlastic)
	add("Part", Enum.PartType.Cylinder, Vector3.new(0.3, 3.8, 3.8), CFrame.new(bx, 12.9, bz - 3.4) * CFrame.Angles(0, math.pi / 2, 0), IRON, M.SmoothPlastic)
	box(bx, 13.5, bz - 3.6, 0.25, 1.5, 0.1, GOLD, M.SmoothPlastic)
	box(bx - 0.5, 12.9, bz - 3.6, 1.1, 0.25, 0.1, GOLD, M.SmoothPlastic)
	box(bx, 2.6, bz - 4.6, 3.6, 5.2, 0.4, Color3.fromRGB(92, 58, 46), M.WoodPlanks)
	tent(bx, 16.5, bz, 6.4, 7, GREEN)
	for i = 0, 4 do -- пять лучей звезды
		add("Part", nil, Vector3.new(0.5, 1.5, 0.3), CFrame.new(bx, 24.2, bz) * CFrame.Angles(0, 0, i * math.pi * 0.4) * CFrame.new(0, 0.6, 0), Color3.fromRGB(235, 60, 60), M.SmoothPlastic)
	end

	-- Высотка вдалеке: ступеньки и шпиль
	local hx, hz, STONE = 24, 78, Color3.fromRGB(206, 186, 166)
	for _, s in { { 40, 14, 7 }, { 26, 24, 12 }, { 15, 36, 18 }, { 8, 44, 22 } } do
		box(hx, s[3], hz, s[1], s[2], 12, STONE, M.Concrete)
	end
	for _, s in { { 40, 0, 14 }, { 26, 14, 24 }, { 15, 24, 36 } } do -- полосы окон
		for x = -s[1] / 2 + 2, s[1] / 2 - 2, 2.75 do
			box(hx + x, (s[2] + s[3]) / 2, hz - 6.1, 1, s[3] - s[2] - 2.5, 0.2, Color3.fromRGB(120, 130, 150), M.SmoothPlastic)
		end
	end
	pole(hx, 53, hz, 18, 1, GOLD, M.SmoothPlastic)

	-- Берёзы в осенней листве
	for _, t in { { -31, 17, 1.2, 2 }, { 20, 16, 1, 1 }, { 33, 19, 1.3, 2 } } do
		local x, z, k, tone = t[1], t[2], t[3], t[4]
		pole(x, 4.5 * k, z, 9 * k, 0.8 * k, WHITE, M.SmoothPlastic)
		for i = 1, 4 do
			box(x + (i % 2 - 0.5) * 0.3, i * 1.7 * k, z - 0.38 * k, 0.4, 0.18, 0.12, IRON, M.SmoothPlastic)
		end
		ball(x, 10.5 * k, z, 6.5 * k, LEAVES[tone], M.Grass)
		ball(x - 2.4 * k, 8.8 * k, z - 0.6, 4.4 * k, LEAVES[tone % 3 + 1], M.Grass)
		ball(x + 2.4 * k, 9.1 * k, z + 0.5, 4.6 * k, LEAVES[tone], M.Grass)
	end

	-- Фонари и скамейки
	for _, s in { -1, 1 } do
		pole(s * 9.5, 3.8, 11, 7.6, 0.35, IRON, M.Metal)
		pole(s * 9.5, 0.4, 11, 0.8, 1, IRON, M.Metal)
		box(s * 9.5, 7.3, 11, 2.6, 0.2, 0.2, IRON, M.Metal)
		for _, side in { -1, 1 } do
			local lamp = ball(s * 9.5 + side * 1.3, 7.8, 11, 0.95, WARM, M.Neon)
			local light = Instance.new("PointLight")
			light.Color = WARM
			light.Range = 14
			light.Parent = lamp
		end
		box(s * 14, 1.3, 12, 4.6, 0.25, 1.4, Color3.fromRGB(140, 92, 58), M.WoodPlanks)
		box(s * 14, 2.3, 12.7, 4.6, 1, 0.2, Color3.fromRGB(140, 92, 58), M.WoodPlanks)
		for _, side in { -1.8, 1.8 } do
			box(s * 14 + side, 0.6, 12, 0.25, 1.2, 1.2, IRON, M.Metal)
		end
	end
end

-- Листья и шарики. Как у Fireworks.new: возвращает update(t), папку "Fireworks" удаляет сцена.
function MoscowStage.effect(parent: Instance, center: Vector3, colors: { Color3 }): (t: number) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Fireworks"
	folder.Parent = parent
	local random = Random.new()
	local leaves, balloons = {}, {}
	local function piece(size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = folder
		return p
	end
	for i = 1, 36 do
		table.insert(leaves, {
			part = piece(Vector3.new(0.42, 0.05, 0.36), LEAVES[i % #LEAVES + 1]),
			x = random:NextNumber(-13, 13),
			z = random:NextNumber(-4, 10),
			y = random:NextNumber(2, 18),
			fall = random:NextNumber(1.4, 2.6),
			phase = random:NextNumber(0, 6),
		})
	end
	for i = 1, 10 do
		local p = piece(Vector3.new(1.5, 1.8, 1.5), colors[i % #colors + 1])
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		table.insert(balloons, {
			part = p,
			thread = piece(Vector3.new(0.05, 2, 0.05), WHITE),
			x = (i - 5.5) * 3.4 + random:NextNumber(-1, 1),
			z = random:NextNumber(6, 13),
			start = 0.5 + i * 0.7 % 2.6,
			speed = random:NextNumber(3, 4.4),
		})
	end
	return function(t: number)
		for _, l in leaves do
			local y = (l.y - l.fall * t) % 18
			-- Ветер сносит листья вбок, у края они появляются с другой стороны.
			local x = (l.x + t * 1.6 + math.sin(t * 1.7 + l.phase) * 1.2 + 13) % 26 - 13
			l.part.CFrame = CFrame.new(center + Vector3.new(x, y + 0.15, l.z)) * CFrame.Angles(t * 2.2 + l.phase, l.phase, t * 1.5)
		end
		for i, b in balloons do
			local age = math.max(t - b.start, 0)
			local at = center + Vector3.new(b.x + math.sin(age * 1.3 + i) * 0.5, age * b.speed - 4, b.z)
			b.part.CFrame = CFrame.new(at)
			b.thread.CFrame = CFrame.new(at - Vector3.new(0, 1.9, 0))
		end
	end
end

return MoscowStage
