-- Городок «Док 7»: ставит модели зданий на место складов и кладёт дороги.
-- Файл графики (klarik9107). Только внешний вид: стены и столкновения остаются в Level.luau.
-- Если размер склада в уровне изменится, на его месте останется простая коробка.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local meshes = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CityMesh")
-- Мир появляется только после меню, ждать можно сколько угодно.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)

-- При загрузке в Roblox модели развернулись задом наперёд.
local TURN = CFrame.Angles(0, math.pi, 0)
local ROAD_X = { -16, 16 } -- середины двух улиц вдоль дока
local ROAD_TILE = 12

local LOOKS = {
	Windows_Neon = { Color = Color3.fromRGB(225, 125, 50), Material = Enum.Material.Neon, Transparency = 0 },
	Light_Neon = { Color = Color3.fromRGB(225, 125, 50), Material = Enum.Material.Neon, Transparency = 0 },
	Core_Neon = { Color = Color3.fromRGB(40, 140, 210), Material = Enum.Material.Neon, Transparency = 0 },
	Glass = { Color = Color3.fromRGB(120, 200, 200), Material = Enum.Material.Glass, Transparency = 0.7 },
}

local city = Instance.new("Folder")
city.Name = "City"
city.Parent = workspace

local function put(name: string, position: Vector3)
	for _, mesh in meshes:WaitForChild(name):GetChildren() do
		local p = mesh:Clone()
		local look = LOOKS[p.Name]
		if look then
			p.Color = look.Color
			p.Material = look.Material
			p.Transparency = look.Transparency
		end
		p.CFrame = CFrame.new(position) * TURN * p.CFrame
		p.Parent = city
	end
end

-- Какое здание стоит на месте этой стены. nil, если модели такого размера нет.
local function buildingFor(wall: BasePart): string?
	local size, position = wall.Size, wall.Position
	if size.X == 42 and size.Z == 30 then
		if position.Z < 0 then
			return if position.X < 0 then "HousesA" else "HousesB"
		end
		return if position.X < 0 then "Market" else "Greenhouse"
	elseif size.X == 16 and size.Z == 16 then
		return "ControlCenter"
	end
	return nil
end

local function dress(wall: Instance)
	if wall.Name ~= "Wall" or not wall:IsA("BasePart") or wall.Transparency == 1 then
		return
	end
	local name = buildingFor(wall)
	if name then
		wall.Transparency = 1
		wall.CastShadow = false
		put(name, Vector3.new(wall.Position.X, 0, wall.Position.Z))
	end
end

local function layRoads(floor: BasePart)
	local half = floor.Size.Z / 2
	for _, x in ROAD_X do
		for z = -half + ROAD_TILE / 2, half - ROAD_TILE / 2, ROAD_TILE do
			-- Чуть утоплена в пол, чтобы колёса не проваливались.
			put("RoadStraight", Vector3.new(x, -0.05, z))
		end
	end
end

-- Main.client.luau создаёт пол и стены при запуске, поэтому ждём пол и смотрим все стены.
layRoads(world:WaitForChild("Floor"))
world.ChildAdded:Connect(dress)
for _, child in world:GetChildren() do
	dress(child)
end
