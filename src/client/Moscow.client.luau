-- Вид карты «Москва»: ставит модели из MoscowMesh, прячет коробки стен, включает закатный свет.
-- Файл графики (klarik9107). Только внешний вид: стены и маршруты в src/shared/Moscow.luau.
-- Работает, только когда в Level.luau выбрана карта "moscow".
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Moscow = require(Shared:WaitForChild("Moscow"))
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local meshes = Shared:FindFirstChild("MoscowMesh")
if Level.id ~= "moscow" or not meshes then
	return
end

local SINK = CFrame.new(0, -0.1, 0) -- город чуть утоплен, чтобы колёса не проваливались в дорогу

local city = Instance.new("Folder")
city.Name = "Moscow"
for _, spot in Moscow.places do
	local place = SINK * CFrame.new(spot.x, spot.y, spot.z) * CFrame.Angles(0, spot.yaw, 0)
	for _, mesh in meshes:WaitForChild(spot.model):GetChildren() do
		local p = mesh:Clone() :: MeshPart
		p.Size *= spot.scale
		p.CFrame = place * (p.CFrame.Rotation + p.CFrame.Position * spot.scale)
		p.CastShadow = spot.model ~= "base"
		p.Parent = city
	end
end
city.Parent = workspace

-- Тёплый вечер вместо полуночи.
Lighting.ClockTime = 16.6
Lighting.GeographicLatitude = 35
Lighting.Brightness = 2.6
Lighting.Ambient = Color3.fromRGB(125, 112, 135)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 135, 150)
Lighting.ColorShift_Top = Color3.fromRGB(70, 38, 8)

-- Город на месте: коробки стен и старый пол больше не видны.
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
