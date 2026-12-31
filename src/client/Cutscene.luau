-- Короткая сцена после доставки: персонаж выходит, танцует под салют и говорит одну фразу.
-- Танцы: Dances.luau, салют: Fireworks.luau, звуки: SoundFx.luau.
-- У остальных карт свои места и эффекты (GardenStage, MoscowStage, AbyssStage) и танцы (GardenDances, MoscowDances, AbyssDances).
-- Модели лежат в src/shared/Characters. Нет модели или она сломана: выходит временный робот.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = Shared:WaitForChild("Characters")
local Level = require(Shared:WaitForChild("Level"))
local Riders = require(Shared:WaitForChild("Riders"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local Config = require(Shared:WaitForChild("Config"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local GardenStage = require(script.Parent:WaitForChild("GardenStage"))
local MoscowStage = require(script.Parent:WaitForChild("MoscowStage"))
local AbyssStage = require(script.Parent:WaitForChild("AbyssStage"))
local VillageStage = require(script.Parent:WaitForChild("VillageStage"))
local AtticStage = require(script.Parent:WaitForChild("AtticStage"))
local MineStage = require(script.Parent:WaitForChild("MineStage"))
local AulStage = require(script.Parent:WaitForChild("AulStage"))
local KitchenStage = require(script.Parent:WaitForChild("KitchenStage"))
local PortStage = require(script.Parent:WaitForChild("PortStage"))
local VolcanoStage = require(script.Parent:WaitForChild("VolcanoStage"))
local AirportStage = require(script.Parent:WaitForChild("AirportStage"))
local LunaStage = require(script.Parent:WaitForChild("LunaStage"))
local DockStage = require(script.Parent:WaitForChild("DockStage"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))
local SceneExtras = require(script.Parent:WaitForChild("SceneExtras"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))
local Face = require(Shared:WaitForChild("Face"))
local SceneShow = require(Shared:WaitForChild("SceneShow"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local CargoModel = require(Shared:WaitForChild("CargoModel"))

local Cutscene = {}

local PLACES = { garden = GardenStage, moscow = MoscowStage, abyss = AbyssStage, village = VillageStage, attic = AtticStage, mine = MineStage, aul = AulStage, kitchen = KitchenStage, iceport = PortStage, volcano = VolcanoStage, airport = AirportStage, lunapark = LunaStage } -- остальные карты: сцена «Дока 7» и салют

local STAGE = Vector3.new(0, 0, 600) -- далеко от карты
local HEIGHT, WIDTH = 6, 7 -- под этот размер подгоняем любую модель

for _, file in Characters:GetChildren() do
	if not Level.couriers[file.Name] then
		warn(`Персонаж {file.Name}: такого имени нет, список в Characters/README.md`)
	end
end

local stage = Instance.new("Folder")
stage.Name = "CutsceneStage"
local set = Instance.new("Folder") -- декорации, у каждой карты свои
set.Name = "Set"
set.Parent = stage
-- Сцена «Дока 7».
local function buildDock(parent: Instance, center: Vector3)
	local function block(size: Vector3, offset: Vector3, look)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.Position = center + offset
		p.Color = look.Color
		p.Material = look.Material
		p.Parent = parent
	end
	block(Vector3.new(260, 1, 90), Vector3.new(0, -0.5, 10), Theme.Floor)
	DockStage.build(parent, center)
	-- Круглая сцена.
	for i, look in { Theme.Wall, Theme.Goal } do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide = false
		p.Size = if i == 1 then Vector3.new(0.2, 11, 11) else Vector3.new(0.1, 11.8, 11.8)
		p.CFrame = CFrame.new(center + Vector3.new(0, p.Size.X / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		p.Color = look.Color
		p.Material = look.Material
		p.Parent = parent
	end
end
-- Декорации карты на любом месте. Ими пользуется и Travel.
function Cutscene.build(id: string, parent: Instance, center: Vector3)
	local place = PLACES[id]
	if place then
		place.build(parent, center)
	else
		buildDock(parent, center)
	end
	-- Задник и земля шире: на вытянутом экране телефона иначе виден их край.
	for _, p in parent:GetDescendants() do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Size.X >= 200 and p.Size.X < 600 and not p:GetAttribute("Wide") then
			p:SetAttribute("Wide", true)
			local up = if p.Size.Y >= 50 then p.Size.Y * 0.8 else 0 -- высокая стена ещё и растёт вверх
			p.Size = Vector3.new(p.Size.X * 2.2, p.Size.Y + up, p.Size.Z)
			p.CFrame *= CFrame.new(0, up / 2, 0)
		end
	end
end
-- Прожектор спереди, чтобы лицо персонажа было видно ночью.
local lamp = Instance.new("Part")
lamp.Anchored = true
lamp.CanCollide = false
lamp.Transparency = 1
lamp.Size = Vector3.one
lamp.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, 11, -14), STAGE + Vector3.new(0, 3, 0))
lamp.Parent = stage
local light = Instance.new("SpotLight")
light.Face = Enum.NormalId.Front
light.Angle = 70
light.Range = 34
light.Brightness = 2.5
light.Color = Color3.fromRGB(255, 240, 215)
light.Parent = lamp

local gui = Instance.new("ScreenGui")
gui.Name = "CutsceneUi"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -16)
panel.Size = UDim2.new(0.9, 0, 0, 104)
panel.BackgroundColor3 = Color3.fromRGB(23, 30, 50)
panel.BackgroundTransparency = 0.1
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(560, 104)
limit.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel
local function text(y: number, height: number, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 16, 0, y)
	label.Size = UDim2.new(1, -32, 0, height)
	label.Font = Enum.Font.GothamBold
	label.TextSize = size
	label.TextColor3 = color
	label.TextWrapped = true
	label.Parent = panel
	return label
end
local nameLabel = text(8, 24, 20, Color3.fromRGB(255, 154, 53))
local lineLabel = text(32, 46, 18, Color3.fromRGB(255, 241, 202))
local hint = text(80, 18, 12, Color3.fromRGB(150, 165, 195))
hint.Text = "Дальше: любая кнопка"

-- Облачко со словами о поездке, всплывает над персонажем посреди сцены.
local REMARK = 3 -- на какой секунде: сначала персонаж договорит свою фразу
local SPEAK = 0.3 -- когда начинает говорить
local bubble = Instance.new("TextLabel")
bubble.Name = "Remark"
bubble.AnchorPoint, bubble.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14)
bubble.Size, bubble.AutomaticSize = UDim2.fromOffset(300, 46), Enum.AutomaticSize.None
bubble.BackgroundColor3, bubble.TextColor3 = Color3.fromRGB(255, 250, 236), Color3.fromRGB(23, 30, 50)
bubble.Font, bubble.TextSize, bubble.Visible = Enum.Font.GothamBlack, 18, false
bubble.Parent = gui
local bubbleCorner = Instance.new("UICorner")
bubbleCorner.CornerRadius = UDim.new(0.5, 0)
bubbleCorner.Parent = bubble
local bubbleScale = Instance.new("UIScale")
bubbleScale.Parent = bubble
local remark: string? = nil

local actor: Model? = nil
local show: Dances.Show? = nil
local animate: ((t: number) -> Dances.Pose)? = nil
local fireworks: ((t: number) -> ())? = nil
local face: FaceRig.Rig? = nil
local seed = 1 -- у каждого персонажа свой ритм моргания
local nextSound = 1
local peak = 0 -- как высоко персонаж подпрыгнул
local PRESENT = 0.95 -- когда он встал на место: тихое «та-дам»
local presented = false
local tall = HEIGHT -- какого роста вышла модель: туда смотрит камера
local trip = 1
local size = 1 -- рост персонажа из Riders
local built = "" -- для какой карты стоят декорации

-- Посылка сбоку от персонажа: крышка отлетает, и видно, что внутри.
local GIFT = CFrame.new(STAGE + Vector3.new(6, 0, -3.4)) * CFrame.Angles(0, -0.35, 0)
local OPEN = SceneShow.OPEN -- когда открывается
local cargo: PetModel.Body? = nil
local parcel = PetModel.make("Parcel", function(k)
	k.box(0, 0.75, 0, 2.6, 1.5, 2.2, Color3.fromRGB(214, 160, 100))
	k.box(0, 0.75, 0, 0.45, 1.54, 2.24, Color3.fromRGB(90, 220, 200))
	k.box(0, 1.46, 0, 2.2, 0.1, 1.8, Color3.fromRGB(255, 236, 170), nil, Enum.Material.Neon)
	k.g("lid")
	k.box(0, 1.65, 0, 2.8, 0.34, 2.4, Color3.fromRGB(228, 176, 114))
	k.box(0, 1.65, 0, 0.5, 0.38, 2.44, Color3.fromRGB(90, 220, 200))
end)
parcel.pivots = { lid = Vector3.new(0, 1.5, 1.1) }

local function load(id: string): Model?
	local file = Characters:FindFirstChild(id)
	if not file then
		return nil
	end
	local ok, result = pcall(function()
		local made = if file:IsA("ModuleScript") then (require(file) :: any)() else file:Clone()
		local model = made
		if not made:IsA("Model") then
			model = Instance.new("Model")
			made.Parent = model
		end
		assert(model:FindFirstChildWhichIsA("BasePart", true), "в модели нет деталей")
		return model
	end)
	if not ok then
		warn(`Персонаж {id} не загрузился: {result}`)
		return nil
	end
	return result
end

local function placeholder(index: number): Model
	local model = Instance.new("Model")
	local look = { Color = Color3.fromHSV((index * 0.13) % 1, 0.7, 0.95), Material = Enum.Material.SmoothPlastic }
	RobotModel.new(look, Theme.Eye, 0).Parent = model
	return model
end

-- Персонаж нужного размера, опора у него под ногами. Без модели в Characters выходит временный робот.
function Cutscene.actor(id: string, index: number, height: number, width: number): Model
	local model = load(id) or placeholder(index)
	-- Сварка двигает детали только в мире, поэтому ставим их на места сами. Несколько проходов для цепочек.
	for _ = 1, 4 do
		for _, d in model:GetDescendants() do
			if d:IsA("JointInstance") and d.Part0 and d.Part1 then
				d.Part1.CFrame = d.Part0.CFrame * d.C0 * d.C1:Inverse()
			end
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	-- Точка опоры: середина под ногами.
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new()
	local _, size = model:GetBoundingBox()
	model:ScaleTo(model:GetScale() * math.min(height / size.Y, width / math.max(size.X, size.Z)))
	local box, scaled = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(box.Position - Vector3.new(0, scaled.Y / 2, 0))
	return model
end

-- said: что персонаж скажет про поездку (Remarks.luau)
function Cutscene.show(index: number, said: string?)
	remark, bubble.Visible = said, false
	local place = PLACES[Level.id]
	if built ~= Level.id then -- карта могла смениться
		built = Level.id
		set:ClearAllChildren()
		Cutscene.build(Level.id, set, STAGE)
	end
	local route = Level.routes[index]
	local model = Cutscene.actor(route.id, index, HEIGHT, WIDTH)
	model.Parent = stage
	actor = model
	local _, bounds = model:GetBoundingBox()
	tall, trip = bounds.Y, index
	presented, size = false, Riders.get(route.id).size
	show = Dances.get(route.id)
	face, seed = FaceRig.new(model), index
	animate = Dances.rig(model, show, CFrame.new(STAGE + Vector3.new(0, 0.2, 0)))
	if cargo then
		cargo.model:Destroy()
	end
	cargo = CargoModel.new(route.id, 1.15)
	cargo.model.Parent, parcel.model.Parent = stage, stage
	fireworks = (if place then place.effect else Fireworks.new)(stage, STAGE, show.colors)
	nextSound, peak = 1, 0
	SoundFx.ambience(Level.id)
	SoundFx.entrance(Level.id)
	SceneExtras.show(stage, STAGE, GIFT, index, Cutscene.actor, light)
	stage.Parent = workspace
	nameLabel.Text = route.name
	lineLabel.Text = route.after
	gui.Enabled = true
	Cutscene.update(0)
end

-- Плавно от 0 до 1 между a и b.
local function glide(t: number, a: number, b: number): number
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end

local function unpack(t: number)
	local shiver = if t > OPEN - 0.6 and t < OPEN then math.sin(t * 50) * 0.04 else 0
	local lift = SceneShow.lid(t) -- крышка на пружине
	PetModel.place(parcel, GIFT * CFrame.Angles(0, 0, shiver), { lid = CFrame.Angles(lift * 2.1, 0, 0) })
	if cargo then
		-- Выпрыгивает, крутится и парит над коробкой.
		local out = glide(t, OPEN + 0.1, OPEN + 0.7)
		local pop = 1 + math.sin(math.clamp((t - OPEN - 0.1) / 0.7, 0, 1) * math.pi) * 0.25
		local up, spin, lean, grow = SceneShow.toy(Level.routes[trip].id, t)
		PetModel.place(cargo, GIFT * CFrame.new(0, 0.9 + out * 2.7 + up, 0) * CFrame.Angles(0, spin + (1 - out) * 5, lean), {}, math.max(out * pop * grow, 0.02))
	end
end

function Cutscene.update(t: number)
	if not actor or not animate or not fireworks or not show then
		return
	end
	local pose = animate(t)
	-- Фраза появляется по буквам, рот двигается вместе с ней. Потом так же говорит облачко.
	local total = utf8.len(lineLabel.Text) or #lineLabel.Text
	lineLabel.MaxVisibleGraphemes = if t >= SPEAK + total / Face.SPEED then -1 else Face.letters(t, SPEAK, total)
	if face then
		local open = Face.talk(t, SPEAK, total)
		if remark and t >= REMARK then
			open = Face.talk(t, REMARK, utf8.len(remark) or #remark)
		end
		FaceRig.update(face, t, seed, open)
	end
	fireworks(t)
	unpack(t)
	SceneExtras.update(t)

	if remark and t >= REMARK then
		bubble.Text, bubble.Visible = remark, true
		local k = math.clamp((t - REMARK) / 0.3, 0, 1)
		bubbleScale.Scale = 1 + (1 - k) * -0.6 + math.sin(k * math.pi) * 0.12 -- выскакивает и пружинит
	end

	-- Звуки персонажа, каждый в свой момент танца.
	while show.sounds[nextSound] and t >= show.sounds[nextSound][1] and t < Config.SceneTime do
		local cue = show.sounds[nextSound]
		SoundFx.cue(cue[2], cue[3], cue[4])
		nextSound += 1
	end

	if t >= PRESENT and t - PRESENT < 0.5 and not presented then
		presented = true
		SoundFx.present()
	end
	-- Приземлился после прыжка: мягкий топот, у больших персонажей ниже.
	local y = pose.root.Y
	if y > peak then
		peak = y
	elseif y < 0.12 and peak > 0.45 then
		if t < Config.SceneTime then
			SoundFx.land(peak, size)
		end
		peak = 0
	end

	-- Камера: один из трёх облётов, крупный план в момент радости и общее фото в конце (SceneShow.luau).
	-- При ударе о пол вздрагивает, если игрок не выключил тряску.
	local side, up, far, look = SceneShow.camera(trip, t, tall)
	local jolt = if Players.LocalPlayer:GetAttribute("Calm") then 0 else (pose.shake or 0) * 0.35
	local shake = Vector3.new(math.sin(t * 90), math.cos(t * 77), 0) * jolt
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(STAGE + Vector3.new(side, up, -far) + shake, STAGE + Vector3.new(0, look, 0) + shake)
end

function Cutscene.hide()
	gui.Enabled = false
	stage.Parent = nil
	SoundFx.stopScene()
	SceneExtras.hide()
	local salute = stage:FindFirstChild("Fireworks")
	if salute then
		salute:Destroy()
	end
	if actor then
		actor:Destroy()
		actor, face = nil, nil
	end
end

return Cutscene
