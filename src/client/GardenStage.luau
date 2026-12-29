-- Место сцены на карте «Садовый квартал»: вечерний дворик, лепестки и летящие фонарики вместо салюта.
local GardenStage = {}

local M = Enum.Material
local WOOD, LEAF, PINK = Color3.fromRGB(110, 82, 70), Color3.fromRGB(66, 124, 86), Color3.fromRGB(196, 116, 160)
local WARM = Color3.fromRGB(255, 205, 125)
local FLAT = CFrame.Angles(0, 0, math.pi / 2)

function GardenStage.build(stage: Instance, center: Vector3)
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
	local function glow(parent: BasePart, range: number)
		local light = Instance.new("PointLight")
		light.Color = WARM
		light.Range = range
		light.Brightness = 1.2
		light.Parent = parent
	end

	box(0, -0.5, 25, 260, 1, 120, Color3.fromRGB(74, 124, 80), M.Grass)
	-- Каменный кружок, на нём стоит персонаж, и дорожка к дому.
	add("Part", Enum.PartType.Cylinder, Vector3.new(0.2, 12.5, 12.5), CFrame.new(0, 0.05, 0) * FLAT, Color3.fromRGB(176, 156, 150), M.Cobblestone)
	box(0, 0.02, 14, 4.5, 0.2, 18, Color3.fromRGB(160, 140, 138), M.Cobblestone)

	-- Дом с тёплыми окнами
	box(0, 5, 27, 26, 10, 8, Color3.fromRGB(222, 206, 196), M.Plaster)
	add("WedgePart", nil, Vector3.new(29, 7, 6), CFrame.new(0, 13.5, 24), Color3.fromRGB(190, 98, 84), M.RoofShingles)
	add("WedgePart", nil, Vector3.new(29, 7, 6), CFrame.new(0, 13.5, 30) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(190, 98, 84), M.RoofShingles)
	box(7, 15.5, 27, 2, 5, 2, WOOD, M.Brick)
	box(0, 3.2, 22.9, 3.4, 6.4, 0.4, WOOD, M.WoodPlanks)
	for _, x in { -8.5, 8.5 } do
		box(x, 5.4, 22.95, 4.6, 4.2, 0.2, WOOD, M.Wood)
		glow(box(x, 5.4, 22.8, 3.8, 3.4, 0.2, Color3.fromRGB(235, 165, 85), M.Neon), 16)
		box(x, 5.4, 22.65, 0.25, 3.4, 0.2, WOOD, M.Wood)
	end

	-- Забор, деревья и клумбы по бокам
	for x = -46, 46, 2 do
		if math.abs(x) > 14 then
			box(x, 1.5, 19, 0.9, 3, 0.3, Color3.fromRGB(226, 222, 214), M.WoodPlanks)
		end
	end
	for _, s in { -1, 1 } do
		box(s * 30.5, 2, 19.2, 32, 0.4, 0.2, Color3.fromRGB(226, 222, 214), M.WoodPlanks)
	end
	for _, t in { { -19, 15, 1.1, LEAF }, { 19, 14, 1, PINK }, { -31, 24, 1.4, PINK }, { 31, 25, 1.5, LEAF } } do
		local x, z, k, color = t[1] :: number, t[2] :: number, t[3] :: number, t[4] :: Color3
		add("Part", Enum.PartType.Cylinder, Vector3.new(7 * k, 1.1 * k, 1.1 * k), CFrame.new(x, 3.5 * k, z) * FLAT, WOOD, M.Wood)
		ball(x, 9 * k, z, 8 * k, color, M.LeafyGrass)
		ball(x - 3 * k, 7.6 * k, z - 0.6, 5.4 * k, color, M.LeafyGrass)
		ball(x + 3 * k, 7.9 * k, z + 0.6, 5.6 * k, color, M.LeafyGrass)
	end
	-- Клумбы: зелёные кусты, на них цветы.
	for i = 0, 4 do
		for _, s in { -1, 1 } do
			local x, z = s * (8 + i * 2), 8 + i * 1.5
			ball(x, 0.3, z, 2.2, LEAF, M.LeafyGrass)
			for k = 0, 2 do
				ball(x + (k - 1) * 0.7, 1.3 + (k % 2) * 0.2, z - 0.5 + k * 0.2, 0.55, if (i + k) % 2 == 0 then Color3.fromRGB(255, 200, 90) else Color3.fromRGB(255, 130, 180), M.SmoothPlastic)
			end
		end
	end
	-- Гирлянда над двором
	for i = 0, 16 do
		local x = (i - 8) * 2.1
		glow(ball(x, 9.2 + (x / 17) ^ 2 * 3, 12, 0.55, WARM, M.Neon), 7)
	end
end

-- Лепестки и фонарики. Как у Fireworks.new: возвращает update(t), папку "Fireworks" удаляет сцена.
function GardenStage.effect(parent: Instance, center: Vector3, colors: { Color3 }): (t: number) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Fireworks"
	folder.Parent = parent
	local random = Random.new()
	local petals, lanterns = {}, {}
	local function piece(size: Vector3, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = material
		p.Parent = folder
		return p
	end
	for i = 1, 40 do
		table.insert(petals, {
			part = piece(Vector3.new(0.34, 0.05, 0.24), if i % 2 == 0 then PINK else colors[i % #colors + 1], Enum.Material.SmoothPlastic),
			x = random:NextNumber(-13, 13),
			z = random:NextNumber(-5, 9),
			y = random:NextNumber(2, 20),
			fall = random:NextNumber(1.3, 2.4),
			phase = random:NextNumber(0, 6),
		})
	end
	for i = 1, 9 do
		local p = piece(Vector3.new(1.1, 1.4, 1.1), Color3.fromRGB(214, 112, 38), Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = WARM
		light.Range = 12
		light.Parent = p
		table.insert(lanterns, { part = p, x = (i - 5) * 3.8 + random:NextNumber(-1, 1), z = random:NextNumber(7, 13), start = 0.6 + i * 0.35 % 2.2, speed = random:NextNumber(2.2, 3.2), phase = i })
	end
	return function(t: number)
		for _, p in petals do
			local y = (p.y - p.fall * t) % 20
			p.part.CFrame = CFrame.new(center + Vector3.new(p.x + math.sin(t * 1.4 + p.phase) * 1.1, y + 0.1, p.z)) * CFrame.Angles(t * 2 + p.phase, p.phase, t * 1.6)
		end
		for _, l in lanterns do
			local age = math.max(t - l.start, 0)
			l.part.CFrame = CFrame.new(center + Vector3.new(l.x + math.sin(age + l.phase) * 0.5, age * l.speed - 1.5, l.z)) * CFrame.Angles(0, age * 0.4, 0)
		end
	end
end

return GardenStage
