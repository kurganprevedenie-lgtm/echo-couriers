-- Вид карты «Садовый квартал»: ставит модель из GardenMesh, красит её и зажигает фонари.
-- Только внешний вид: стены и доставки в src/shared/Garden.luau.
-- Модели нет: остаются простые коробки, играть всё равно можно.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Garden = require(Shared:WaitForChild("Garden"))
local Level = require(Shared:WaitForChild("Level"))
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local meshes = Shared:FindFirstChild("GardenMesh")
if Level.id ~= "garden" or not meshes then
	return
end

local M = Enum.Material
-- Имя детали: цвет и материал.
local LOOKS: { [string]: { any } } = {
	Road = { Color3.fromRGB(92, 94, 124), M.Asphalt },
	Walk = { Color3.fromRGB(170, 170, 194), M.Concrete },
	Grass = { Color3.fromRGB(72, 116, 78), M.Grass },
	Path = { Color3.fromRGB(150, 134, 140), M.Cobblestone },
	RoofA = { Color3.fromRGB(196, 108, 92), M.Slate },
	RoofB = { Color3.fromRGB(86, 128, 158), M.Slate },
	RoofC = { Color3.fromRGB(214, 166, 96), M.Slate },
	Wall = { Color3.fromRGB(214, 204, 200), M.SmoothPlastic },
	Metal = { Color3.fromRGB(112, 122, 148), M.Metal },
	Dark = { Color3.fromRGB(44, 50, 70), M.SmoothPlastic },
	Orange = { Color3.fromRGB(240, 122, 40), M.SmoothPlastic },
	White = { Color3.fromRGB(228, 232, 240), M.SmoothPlastic },
	LeafA = { Color3.fromRGB(64, 118, 88), M.Grass },
	LeafB = { Color3.fromRGB(92, 132, 76), M.Grass },
	LeafC = { Color3.fromRGB(150, 96, 130), M.Grass },
	Flowers = { Color3.fromRGB(236, 178, 90), M.Grass },
	Line = { Color3.fromRGB(180, 190, 214), M.SmoothPlastic },
	Water = { Color3.fromRGB(34, 84, 112), M.Glass },
	Lamp_Neon = { Color3.fromRGB(255, 205, 125), M.Neon },
	Window_Neon = { Color3.fromRGB(225, 150, 70), M.Neon },
	Green_Neon = { Color3.fromRGB(0, 190, 80), M.Neon },
	Core_Neon = { Color3.fromRGB(60, 170, 220), M.Neon },
}
local FLAT = { Road = true, Walk = true, Grass = true, Path = true, Line = true, Water = true, Green_Neon = true }
local WARM, COOL = Color3.fromRGB(255, 200, 125), Color3.fromRGB(125, 215, 255)

local garden = Instance.new("Folder")
garden.Name = "Garden"
for _, mesh in meshes:GetChildren() do
	local p = mesh:Clone()
	local look = LOOKS[p.Name]
	if look then
		p.Color, p.Material = look[1], look[2]
	end
	p.CastShadow = not FLAT[p.Name]
	p.Parent = garden
end
for _, spot in Garden.lights do
	local holder = Instance.new("Attachment")
	holder.WorldPosition = Vector3.new(spot.x, spot.y, spot.z)
	local light = Instance.new("PointLight")
	light.Color = if spot.cool then COOL else WARM
	light.Range = 20
	light.Brightness = 1.2
	light.Shadows = false
	light.Parent = holder
	holder.Parent = workspace.Terrain
end
garden.Parent = workspace

-- Модель на месте: коробки стен и старый пол больше не видны.
local function hide(child: Instance)
	if child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end
