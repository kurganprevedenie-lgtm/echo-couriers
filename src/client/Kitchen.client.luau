-- Вид карты «Ночная кухня»: плитка, дорожки и предметы на столе из простых деталей, тёплый свет.
-- Только внешний вид: стены и маршруты в src/shared/Kitchen.luau.
-- Работает, только когда выбрана карта "kitchen". Карта меняется на ходу: Main ставит миру атрибут Level.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapEase = require(Shared:WaitForChild("MapEase"))
local Data = require(Shared:WaitForChild("KitchenData")) :: any
local Room = require(Shared:WaitForChild("KitchenRoom")) :: any -- комната вокруг стола
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local ROAD = Color3.fromRGB(172, 137, 109)
local BATCH = 700 -- столько деталей за кадр, чтобы игра не замирала

MapLight.add("kitchen", {
	ClockTime = 0,
	Brightness = 2,
	Ambient = Color3.fromRGB(165, 140, 120),
	OutdoorAmbient = Color3.fromRGB(150, 130, 125),
})

local station = Instance.new("Folder")
station.Name = "Kitchen"

local count = 0
local function make(shape: Enum.PartType, size: Vector3, place: CFrame, color: Color3, material: Enum.Material, alpha: number): Part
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
	return p
end

local function build()
	local lift = 0
	for _, road in Data.roads do
		for i, p in road do
			lift += 0.0004
			make(Enum.PartType.Cylinder, Vector3.new(0.05, 8.8, 8.8), CFrame.new(p[1], 0.15 + lift, p[2]) * CFrame.Angles(0, 0, math.pi / 2), ROAD, Enum.Material.SmoothPlastic, 0)
			local after = road[i + 1]
			if after then
				local from, to = Vector3.new(p[1], 0.125 + lift, p[2]), Vector3.new(after[1], 0.125 + lift, after[2])
				make(Enum.PartType.Block, Vector3.new(8.8, 0.05, (to - from).Magnitude + 0.3), CFrame.lookAt((from + to) / 2, to), ROAD, Enum.Material.SmoothPlastic, 0)
			end
		end
	end
	for _, row in Data.parts do
		local _, shape, size, place, color, material, alpha = table.unpack(row)
		make((Enum.PartType :: any)[shape], Vector3.new(table.unpack(size)), CFrame.new(table.unpack(place)), Color3.fromRGB(table.unpack(color)), (Enum.Material :: any)[material], alpha)
	end
	for _, d in Room do
		-- Деталь-шар в Roblox всегда круглая, поэтому "Egg" это блок со сферой внутри.
		local egg = d[1] == "Egg"
		local place = CFrame.new(d[2], d[3], d[4]) * CFrame.Angles(math.rad(d[12]), math.rad(d[13]), math.rad(d[14]))
		local p = make((Enum.PartType :: any)[if egg then "Block" else d[1]], Vector3.new(d[5], d[6], d[7]), place, Color3.fromRGB(d[8], d[9], d[10]), (Enum.Material :: any)[d[11]], 0)
		if egg then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built = false
local function refresh()
	local here = Level.id == "kitchen"
	station.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(build)
	end
end

-- Кухня на месте: коробки стен и старый пол не видны.
local function hide(child: Instance)
	if Level.id == "kitchen" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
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
