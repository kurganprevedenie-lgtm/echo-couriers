-- Вид карты «Москва»: ставит модели из MoscowMesh, прячет коробки стен, включает закатный свет.
-- Файл графики (klarik9107). Только внешний вид: стены и маршруты в src/shared/Moscow.luau.
-- Работает, только когда выбрана карта "moscow". Карта меняется на ходу: Main ставит миру атрибут Level.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Moscow = require(Shared:WaitForChild("Moscow"))
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local meshes = Shared:WaitForChild("MoscowMesh")

local SINK = CFrame.new(0, -0.1, 0) -- город чуть утоплен, чтобы колёса не проваливались в дорогу

local city = Instance.new("Folder")
city.Name = "Moscow"
local function build()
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
end

-- Тёплый вечер вместо полуночи.
local EVENING: { [string]: any } = {
	ClockTime = 16.6,
	GeographicLatitude = 35,
	Brightness = 2.6,
	Ambient = Color3.fromRGB(125, 112, 135),
	OutdoorAmbient = Color3.fromRGB(150, 135, 150),
	ColorShift_Top = Color3.fromRGB(70, 38, 8),
}
local usual: { [string]: any }? = nil -- свет остальных карт, возвращаем при уходе из «Москвы»
local function light(on: boolean)
	if on and not usual then
		local saved = {}
		for name, value in EVENING do
			saved[name] = (Lighting :: any)[name];
			(Lighting :: any)[name] = value
		end
		usual = saved
	elseif not on and usual then
		for name, value in usual do
			(Lighting :: any)[name] = value
		end
		usual = nil
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built = false
local function refresh()
	local here = Level.id == "moscow"
	light(here)
	if here and not built then
		built = true
		build()
	end
	city.Parent = if here then workspace else nil
end

-- Город на месте: коробки стен и старый пол не видны.
local function hide(child: Instance)
	if Level.id == "moscow" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end
