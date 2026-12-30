-- Вид карты «Abyss 8» (klarik9107): подводная станция из AbyssParts, дороги, подводный свет.
-- Только внешний вид: стены и маршруты в src/shared/Abyss.luau.
-- Работает, только когда выбрана карта "abyss". Карта меняется на ходу: Main ставит миру атрибут Level.
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapEase = require(Shared:WaitForChild("MapEase"))
local Data = require(Shared:WaitForChild("AbyssData")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local ROAD = Color3.fromRGB(44, 82, 106)
local SEABED = Color3.fromRGB(24, 78, 104)
local BATCH = 700 -- столько деталей за кадр, чтобы игра не замирала

MapLight.add("abyss", {
	ExposureCompensation = 0.7, -- иначе дороги сливаются с дном
	Brightness = 2.4,
	Ambient = Color3.fromRGB(130, 185, 195),
	OutdoorAmbient = Color3.fromRGB(115, 170, 200),
})
local haze = Instance.new("Atmosphere")
haze.Density = 0.14
haze.Haze = 0.65
haze.Color = Color3.fromRGB(97, 167, 190)
haze.Decay = Color3.fromRGB(25, 73, 115)
local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.25
bloom.Size = 24
bloom.Threshold = 1.25

local station = Instance.new("Folder")
station.Name = "Abyss"

local count = 0
local function make(shape: Enum.PartType, size: Vector3, place: CFrame, color: Color3, material: Enum.Material, alpha: number)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = place
	p.Color = color
	p.Material = material
	p.Transparency = alpha
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = MapEase.cast(size, place, material == Enum.Material.Neon, alpha)
	p.Parent = station
	count += 1
	if count % BATCH == 0 then
		task.wait()
	end
end

local function build()
	-- Морское дно до горизонта вместо чёрного космоса.
	for x = -2, 2 do
		for z = -2, 2 do
			make(Enum.PartType.Block, Vector3.new(800, 1, 800), CFrame.new(x * 800, -7, z * 800), SEABED, Enum.Material.Sand, 0)
		end
	end
	-- Дороги: каждый кусок чуть выше прошлого, чтобы они не мерцали друг в друге.
	local lift = 0
	for _, road in Data.roads do
		for i, p in road do
			lift += 0.0004
			make(Enum.PartType.Cylinder, Vector3.new(0.05, 8.8, 8.8), CFrame.new(p[1], 0.15 + lift, p[2]) * CFrame.Angles(0, 0, math.pi / 2), ROAD, Enum.Material.SmoothPlastic, 0)
			local after = road[i + 1]
			if after then
				local a, b = Vector3.new(p[1], 0.125 + lift, p[2]), Vector3.new(after[1], 0.125 + lift, after[2])
				make(Enum.PartType.Block, Vector3.new(8.8, 0.05, (b - a).Magnitude + 0.3), CFrame.lookAt((a + b) / 2, b), ROAD, Enum.Material.SmoothPlastic, 0)
			end
		end
	end
	local shapes, materials, colors = {}, {}, {}
	for i, name in Data.shapes do
		shapes[i] = (Enum.PartType :: any)[name]
	end
	for i, name in Data.materials do
		materials[i] = (Enum.Material :: any)[name]
	end
	for i, c in Data.colors do
		colors[i] = Color3.fromRGB(c[1], c[2], c[3])
	end
	local files = Shared:WaitForChild("AbyssParts"):GetChildren()
	for _, file in files do
		for _, d in (require(file) :: any) do
			local place = if d[11] then CFrame.new(d[8], d[9], d[10], d[11], d[12], d[13], d[14], d[15], d[16], d[17], d[18], d[19]) else CFrame.new(d[8], d[9], d[10])
			make(shapes[d[1]], Vector3.new(d[5], d[6], d[7]), place, colors[d[3]], materials[d[2]], d[4])
		end
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built = false
local function refresh()
	local here = Level.id == "abyss"
	station.Parent = if here then workspace else nil
	haze.Parent = if here then Lighting else nil
	bloom.Parent = if here then Lighting else nil
	if here and not built then
		built = true
		task.spawn(build)
	end
end

-- Станция на месте: коробки стен и старый пол не видны.
local function hide(child: Instance)
	if Level.id == "abyss" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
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
