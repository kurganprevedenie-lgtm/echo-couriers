-- Место сцены на карте «Abyss 8»: дно у станции, кораллы и водоросли, пузыри и медузы вместо салюта.
local AbyssStage = {}

local M = Enum.Material
local SAND, ROCK, STEEL = Color3.fromRGB(86, 132, 140), Color3.fromRGB(44, 74, 96), Color3.fromRGB(93, 148, 159)
local GOLD, CYAN, CORAL = Color3.fromRGB(232, 165, 72), Color3.fromRGB(70, 200, 215), Color3.fromRGB(226, 104, 110)
local KELP, VIOLET = Color3.fromRGB(46, 134, 104), Color3.fromRGB(150, 104, 196)
local WINDOW = Color3.fromRGB(214, 168, 90)
local FLAT = CFrame.Angles(0, 0, math.pi / 2)

function AbyssStage.build(stage: Instance, center: Vector3)
	local function add(shape: Enum.PartType, size: Vector3, place: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Shape = shape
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
		return add(Enum.PartType.Block, Vector3.new(w, h, d), CFrame.new(x, y, z), color, material)
	end
	local function ball(x: number, y: number, z: number, size: number, color: Color3, material: Enum.Material)
		return add(Enum.PartType.Ball, Vector3.one * size, CFrame.new(x, y, z), color, material)
	end
	local function disc(x: number, y: number, z: number, height: number, width: number, color: Color3, material: Enum.Material)
		return add(Enum.PartType.Cylinder, Vector3.new(height, width, width), CFrame.new(x, y, z) * FLAT, color, material)
	end
	local function glow(parent: BasePart, color: Color3, range: number)
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = range
		light.Parent = parent
	end

	-- Толща воды позади, песчаное дно и платформа с кольцом
	box(0, 60, 120, 1800, 400, 2, Color3.fromRGB(24, 92, 128), M.SmoothPlastic).CastShadow = false
	box(0, -0.5, 40, 1800, 1, 180, SAND, M.Sand)
	disc(0, 0.02, 0, 0.3, 13.4, GOLD, M.Metal)
	disc(0, 0.08, 0, 0.3, 12.4, ROCK, M.DiamondPlate)
	disc(0, 0.1, 0, 0.3, 9, STEEL, M.Metal)

	-- Станция: три купола с окнами и переходами
	for _, d in { { 0, 38, 24 }, { -27, 42, 17 }, { 27, 42, 17 } } do
		local x, z, w = d[1], d[2], d[3]
		disc(x, 2.2, z, 4.4, w, STEEL, M.Metal)
		disc(x, 4.5, z, 0.5, w + 1, GOLD, M.Metal)
		ball(x, 4.6, z, w * 0.94, Color3.fromRGB(38, 106, 128), M.SmoothPlastic)
		for i = -2, 2 do -- круглые окна по передней стороне
			local side = CFrame.new(x, 2.3, z) * CFrame.Angles(0, i * 0.42, 0)
			add(Enum.PartType.Cylinder, Vector3.new(0.4, 2.7, 2.7), side * CFrame.new(0, 0, -w / 2) * CFrame.Angles(0, math.pi / 2, 0), GOLD, M.Metal)
			local pane = add(Enum.PartType.Cylinder, Vector3.new(0.5, 2, 2), side * CFrame.new(0, 0, -w / 2) * CFrame.Angles(0, math.pi / 2, 0), WINDOW, M.Neon)
			if i == 0 then
				glow(pane, WINDOW, 14)
			end
		end
		disc(x, w * 0.47 + 5.6, z, 3, 0.4, GOLD, M.Metal)
		glow(ball(x, w * 0.47 + 7.4, z, 1.1, CYAN, M.Neon), CYAN, 16)
	end
	for _, s in { -1, 1 } do
		add(Enum.PartType.Cylinder, Vector3.new(16, 3, 3), CFrame.new(s * 14, 1.9, 40), STEEL, M.Metal)
	end

	-- Кораллы: ветки веером, на концах светлые шарики
	for _, c in { { -11, 9, 1, CORAL }, { 11, 9, 1, VIOLET }, { -17, 15, 1.5, VIOLET }, { 18, 16, 1.6, CORAL }, { -26, 20, 1.8, CORAL }, { 28, 21, 1.8, VIOLET } } do
		local x, z, k, color = c[1] :: number, c[2] :: number, c[3] :: number, c[4] :: Color3
		ball(x, 0, z, 2.6 * k, ROCK, M.Slate)
		for i = -2, 2 do
			local branch = CFrame.new(x, 0.6 * k, z) * CFrame.Angles(0, i * 0.7, -i * 0.38)
			local long = (3.4 - math.abs(i) * 0.4) * k
			add(Enum.PartType.Cylinder, Vector3.new(long, 0.45 * k, 0.45 * k), branch * CFrame.new(0, long / 2, 0) * FLAT, color, M.SmoothPlastic)
			add(Enum.PartType.Ball, Vector3.one * 0.75 * k, branch * CFrame.new(0, long, 0), color:Lerp(Color3.new(1, 1, 1), 0.35), M.SmoothPlastic)
		end
	end
	-- Водоросли волной
	for _, w in { { -14, 12 }, { -20.5, 13 }, { 14.5, 12 }, { 22, 13 }, { -33, 18 }, { 34, 18 } } do
		for blade = -1, 1 do
			for i = 0, 5 do
				local bend = math.sin(i * 0.9 + blade + w[1])
				add(Enum.PartType.Block, Vector3.new(0.7 - i * 0.07, 1.7, 0.16), CFrame.new(w[1] + blade * 0.9 + bend * 0.35, 0.8 + i * 1.5, w[2] + blade * 0.4) * CFrame.Angles(0, blade * 0.5, bend * 0.18), KELP:Lerp(CYAN, i * 0.05), M.SmoothPlastic)
			end
		end
	end
	for _, r in { { -7.5, 13, 2 }, { 8, 14, 2.4 }, { -40, 24, 9 }, { 43, 26, 11 } } do
		ball(r[1], 0, r[2], r[3], ROCK, M.Slate)
	end
end

-- Пузыри и медузы. Как у Fireworks.new: возвращает update(t), папку "Fireworks" удаляет сцена.
function AbyssStage.effect(parent: Instance, center: Vector3, colors: { Color3 }): (t: number) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Fireworks"
	folder.Parent = parent
	local random = Random.new()
	local bubbles, jellies = {}, {}
	local function piece(size: Vector3, color: Color3, transparency: number): Part
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Transparency = transparency
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = folder
		return p
	end
	for _ = 1, 34 do
		table.insert(bubbles, {
			part = piece(Vector3.one * random:NextNumber(0.2, 0.75), Color3.fromRGB(200, 240, 255), 0.45),
			x = random:NextNumber(-13, 13),
			z = random:NextNumber(-3, 11),
			y = random:NextNumber(0, 18),
			speed = random:NextNumber(2, 4.5),
			phase = random:NextNumber(0, 6),
		})
	end
	for i = 1, 7 do
		local color = colors[i % #colors + 1]
		local dome = piece(Vector3.one * 1.7, color, 0.25)
		dome.Shape = Enum.PartType.Block
		dome.Size = Vector3.new(1.8, 1.3, 1.8)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = dome
		local legs = {}
		for k = 1, 4 do
			local leg = piece(Vector3.one, color:Lerp(Color3.new(1, 1, 1), 0.3), 0.3)
			leg.Shape = Enum.PartType.Block
			leg.Size = Vector3.new(0.12, 1.5, 0.12)
			legs[k] = leg
		end
		table.insert(jellies, { dome = dome, legs = legs, x = (i - 4) * 4.4 + random:NextNumber(-1, 1), y = random:NextNumber(5.5, 11), z = random:NextNumber(7, 13), phase = i * 1.3 })
	end
	return function(t: number)
		for _, b in bubbles do
			b.part.Position = center + Vector3.new(b.x + math.sin(t * 2 + b.phase) * 0.5, (b.y + b.speed * t) % 18, b.z)
		end
		for _, j in jellies do
			-- Медуза сжимается и толчком поднимается.
			local pulse = math.sin(t * 2.6 + j.phase)
			local at = CFrame.new(center + Vector3.new(j.x + math.sin(t * 0.7 + j.phase) * 1.2, j.y + t * 0.4 + pulse * 0.35, j.z))
			j.dome.Size = Vector3.new(1.8 + pulse * 0.25, 1.3 - pulse * 0.2, 1.8 + pulse * 0.25)
			j.dome.CFrame = at
			for k, leg in j.legs do
				leg.CFrame = at * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0.4, -1.1, 0) * CFrame.Angles(0, 0, math.sin(t * 2.6 + j.phase - 0.8) * 0.3)
			end
		end
	end
end

return AbyssStage
