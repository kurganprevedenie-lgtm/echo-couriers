-- Вид карты «Москва»: ставит модели из MoscowMesh, прячет коробки стен, включает закатный свет.
-- Файл графики (klarik9107). Только внешний вид: стены и маршруты в src/shared/Moscow.luau.
-- Показывается, только когда в Level.luau выбрана карта "moscow".
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Moscow = require(Shared:WaitForChild("Moscow"))
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local meshes = Shared:FindFirstChild("MoscowMesh")
if not meshes then
	return
end

local SINK = CFrame.new(0, -0.1, 0) -- город чуть утоплен, чтобы колёса не проваливались в дорогу

local art = Instance.new("Folder")
art.Name = "Moscow"
local effects: { Instance } = {}
local function build()
	for _, spot in Moscow.places do
		local place = SINK * CFrame.new(spot.x, spot.y, spot.z) * CFrame.Angles(0, spot.yaw, 0)
		for _, mesh in meshes:WaitForChild(spot.model):GetChildren() do
			local p = mesh:Clone() :: MeshPart
			p.Size *= spot.scale
			p.CFrame = place * (p.CFrame.Rotation + p.CFrame.Position * spot.scale)
			p.CastShadow = spot.model ~= "base"
			p.Parent = art
		end
	end
end

-- Тёплый вечер вместо полуночи.
local LIGHT: { [string]: any } = {
	ClockTime = 16.6,
	GeographicLatitude = 35,
	Brightness = 2.6,
	Ambient = Color3.fromRGB(125, 112, 135),
	OutdoorAmbient = Color3.fromRGB(150, 135, 150),
	ColorShift_Top = Color3.fromRGB(70, 38, 8),
}

-- Карту могут сменить после смены: тогда меняется атрибут Level и ставятся новые стены.
local function hide(child: Instance)
	if Level.id == "moscow" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
local built = false
local saved: { [string]: any }? = nil
local function refresh()
	if Level.id ~= "moscow" then
		art.Parent = nil
		for _, effect in effects do
			effect.Parent = nil
		end
		if saved then
			for key, value in saved do
				(Lighting :: any)[key] = value
			end
			saved = nil
		end
		return
	end
	if not built then
		built = true
		build()
	end
	art.Parent = workspace
	-- Отложенно: сначала прошлая карта возвращает свой свет.
	task.defer(function()
		if Level.id ~= "moscow" then
			return
		end
		if not saved then
			local old = {}
			for key in LIGHT do
				old[key] = (Lighting :: any)[key]
			end
			saved = old
		end
		for key, value in LIGHT do
			(Lighting :: any)[key] = value
		end
		for _, effect in effects do
			effect.Parent = Lighting
		end
		for _, child in world:GetChildren() do
			hide(child)
		end
	end)
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
