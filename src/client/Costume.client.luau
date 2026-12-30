-- Кто едет: после доставки игрок пересаживается за персонажа, которого только что открыл.
-- Первая поездка за курьера, вторая за Бип-3, третья за Тётю Гайку и так далее. Рост и скорость у всех разные: Riders.luau.
-- Файл графики (klarik9107). Только внешний вид: езда и столкновения остаются прежними.
-- Нет модели персонажа в Characters: поездку ведёт обычный курьер.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Characters = Shared:WaitForChild("Characters")
local Level = require(Shared:WaitForChild("Level")) :: any
local Riders = require(Shared:WaitForChild("Riders"))
local Theme = require(Shared:WaitForChild("Theme"))
local CarPaint = require(Shared:WaitForChild("CarPaint"))
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
-- Мир появляется только после меню, ждать можно сколько угодно.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local goal = world:WaitForChild("Goal")

local HEIGHT, WIDTH = 6.5, 6.5 -- под этот размер подгоняем персонажа на карте
local FEET = CFrame.new(0, -1.5, 0) -- пол на 1.5 studs ниже центра робота
local DARK = Color3.fromRGB(38, 44, 60)
local ON_CAR = 0.72 -- на машине-скине персонаж меньше, чтобы её было видно
local STEP, SWAY, BOB = 0.45, 0.12, 0.35 -- частота шага, наклон в стороны, подскок

-- Живые части водителя: голова смотрит в поворот, руки рулят. joint: вокруг чего крутится, нет сустава: стоит как в модели.
type Limb = { weld: Weld, rest: CFrame, group: string }
type Costume = { model: Model, walk: Weld, glow: Highlight?, limbs: { Limb }, joint: { [string]: Vector3 }, steer: number, lean: number }
local LIMBS = { Head = "head", Eye_Neon = "head", Arm_L = "armL", Arm_R = "armR" }
type Rider = { root: BasePart, seat: number, id: string?, costume: Costume?, hidden: { [BasePart]: number }, last: Vector3, phase: number }

local player: Rider? = nil
local echoes: { Rider } = {} -- по порядку поездок: первое эхо проехало первый маршрут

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

-- Эхо одноцветное и полупрозрачное, как голограмма.
local function makeGhost(p: BasePart)
	for _, child in p:GetChildren() do
		if child:IsA("SurfaceAppearance") then
			child:Destroy()
		end
	end
	if p:IsA("MeshPart") then
		p.TextureID = ""
	end
	p.Transparency = Theme.EchoTransparency
	if p.Name == "Eye_Neon" then
		p.Color, p.Material = Theme.Eye.Color, Theme.Eye.Material
	elseif p.Name == "Body" or p.Name == "Head" then
		p.Color, p.Material = Theme.Echo.Color, Theme.Echo.Material
	else
		p.Color, p.Material = Theme.Echo.Color:Lerp(DARK, 0.45), Enum.Material.SmoothPlastic
	end
end

local function makeCostume(id: string, root: BasePart, isEcho: boolean): Costume?
	local model = load(id)
	if not model then
		return nil
	end
	model.Name = "Costume"
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new()
	local _, size = model:GetBoundingBox()
	local onCar = (root:GetAttribute("Seat") or 0) > 0
	model:ScaleTo(model:GetScale() * math.min(HEIGHT / size.Y, WIDTH / math.max(size.X, size.Z)) * Riders.get(id).size * (if onCar then ON_CAR else 1))
	local box, scaled = model:GetBoundingBox()
	local ground = CFrame.new(box.Position - Vector3.new(0, scaled.Y / 2, 0))

	-- Невидимая деталь между роботом и персонажем: качаем её, и качается весь персонаж.
	local hub = Instance.new("Part")
	hub.Name = "Hub"
	hub.Size = Vector3.one
	hub.Transparency = 1
	hub.CanCollide = false
	hub.CastShadow = false
	hub.Massless = true
	local walk = Instance.new("Weld")
	walk.Part0 = root
	walk.Part1 = hub
	walk.C0 = FEET
	walk.Parent = hub

	local limbs: { Limb } = {}
	local low: { [string]: Vector3 }, high: { [string]: Vector3 } = {}, {}
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
			if isEcho then
				makeGhost(d)
			end
			local weld = Instance.new("Weld")
			weld.Part0 = hub
			weld.Part1 = d
			weld.C0 = ground:ToObjectSpace(d.CFrame)
			weld.Parent = d
			local group = LIMBS[d.Name]
			if group and not isEcho then
				table.insert(limbs, { weld = weld, rest = weld.C0, group = group })
				local p, half = weld.C0.Position, d.Size / 2
				low[group] = (low[group] or p - half):Min(p - half)
				high[group] = (high[group] or p + half):Max(p + half)
			end
		end
	end
	local joint: { [string]: Vector3 } = {}
	if high.head then
		joint.head = Vector3.new((low.head.X + high.head.X) / 2, low.head.Y, (low.head.Z + high.head.Z) / 2)
	end
	for _, group in { "armL", "armR" } do
		if high[group] then
			local a, b = low[group], high[group]
			joint[group] = Vector3.new((a.X + b.X) * 0.35, b.Y - (b.Y - a.Y) * 0.1, (a.Z + b.Z) / 2)
		end
	end
	hub.Parent = model

	-- Текстуры закрывают цвет корпуса, поэтому удар показываем красной подсветкой.
	local glow: Highlight? = nil
	if not isEcho then
		local h = Instance.new("Highlight")
		h.FillColor = Theme.HitColor
		h.FillTransparency = 0.35
		h.OutlineTransparency = 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Enabled = false
		h.Adornee = model
		h.Parent = model
		glow = h
	end
	model.Parent = root
	return { model = model, walk = walk, glow = glow, limbs = limbs, joint = joint, steer = 0, lean = 0 }
end

-- id = nil возвращает обычного курьера.
local function wear(rider: Rider, id: string?, isEcho: boolean)
	if rider.id == id then
		return
	end
	rider.id = id
	if rider.costume then
		rider.costume.model:Destroy()
		rider.costume = nil
	end
	local costume = if id then makeCostume(id, rider.root, isEcho) else nil
	rider.costume = costume
	for p, transparency in rider.hidden do
		p.Transparency = if costume then 1 else transparency
	end
end

-- Номер поездки узнаём по месту доставки: у каждой поездки оно своё.
local function currentRoute(): number
	for i, route in Level.routes do
		if math.abs(goal.Position.X - route.gx) < 0.1 and math.abs(goal.Position.Z - route.gz) < 0.1 then
			return i
		end
	end
	return 1
end

local function dressPlayer()
	if player then
		local id = Level.rider(currentRoute())
		player.root:SetAttribute("Rider", if id then id else "") -- SkinFollow.client.luau даёт персонажу тележку
		-- Сменили машину: персонажа собираем заново, рост и высота другие.
		local seat = player.root:GetAttribute("Seat") or 0
		if seat ~= player.seat then
			player.seat = seat
			wear(player, nil, false)
		end
		wear(player, id, false)
	end
end

local function newRider(root: BasePart): Rider
	local hidden = {}
	for _, p in root:GetChildren() do
		if p:IsA("BasePart") then
			hidden[p] = p.Transparency
		end
	end
	return { root = root, seat = 0, id = nil, costume = nil, hidden = hidden, last = root.Position, phase = 0 }
end

local function added(child: Instance)
	if child.Name ~= "Robot" or not child:IsA("BasePart") then
		return
	end
	if child:GetAttribute("Echo") then
		local rider = newRider(child)
		table.insert(echoes, rider)
		local id = Level.rider(#echoes)
		CarLook.echo(child)
		if id then -- эхо персонажа тоже на тележке
			rider.seat = SkinModel.ghost(child, CarPaint.echo(game:GetService("Players").LocalPlayer:GetAttribute("Paint") :: any), Theme.EchoTransparency)
			child:SetAttribute("Seat", rider.seat)
		end
		wear(rider, id, true)
	elseif not player then
		player = newRider(child)
		child:GetAttributeChangedSignal("Seat"):Connect(dressPlayer)
		dressPlayer()
	end
end

world.ChildAdded:Connect(added)
world.ChildRemoved:Connect(function(child)
	-- Новая смена: старые эхо удалены, счёт начинается заново.
	for i, rider in echoes do
		if rider.root == child then
			table.remove(echoes, i)
			break
		end
	end
end)
for _, child in world:GetChildren() do
	added(child)
end
goal:GetPropertyChangedSignal("Position"):Connect(dressPlayer)

-- Водитель смотрит туда, куда поворачивает, крутит руками руль и клюёт носом при торможении.
local function drive(rider: Rider, costume: Costume, dt: number)
	if #costume.limbs == 0 then
		return
	end
	local m = CarLook.motion(rider.root, 0)
	local k = 1 - math.exp(-9 * dt)
	local steer = costume.steer + (m.steer - costume.steer) * k
	local lean = costume.lean + (m.pitch - costume.lean) * k
	if math.abs(steer - costume.steer) + math.abs(lean - costume.lean) < 0.0005 then
		return -- ничего не изменилось: телефону легче
	end
	costume.steer, costume.lean = steer, lean
	local pose = {
		head = CFrame.Angles(math.clamp(lean * 1.6, -0.25, 0.25), steer * 1.1, steer * 0.25),
		armL = CFrame.Angles(-steer * 0.7, 0, 0),
		armR = CFrame.Angles(steer * 0.7, 0, 0),
	}
	for group, turn in pose do
		local at = costume.joint[group]
		if at then
			pose[group] = CFrame.new(at) * turn * CFrame.new(-at)
		end
	end
	for _, limb in costume.limbs do
		limb.weld.C0 = pose[limb.group] * limb.rest
	end
end

-- Персонаж переваливается с ноги на ногу, пока едет.
local function animate(rider: Rider, dt: number)
	local now = rider.root.Position
	local moved = (now - rider.last) * Vector3.new(1, 0, 1)
	rider.last = now
	local costume = rider.costume
	if not costume then
		return
	end
	local speed = math.min(moved.Magnitude / math.max(dt, 1e-3), 40)
	rider.phase += speed * STEP * dt
	local power = math.min(speed / 12, 1)
	local swing = math.sin(rider.phase)
	if rider.seat > 0 then -- на машине не шагает, а кренится вместе с ней и немного пружинит
		power *= 0.35
	end
	costume.walk.C0 = FEET * CarLook.tilt(rider.root) * CFrame.new(0, rider.seat + math.abs(swing) * BOB * power, 0) * CFrame.Angles(0, 0, swing * SWAY * power)
	if costume.glow then
		costume.glow.Enabled = rider.root.Color == Theme.HitColor
	end
end

RunService.RenderStepped:Connect(function(dt)
	if player then
		animate(player, dt)
		if player.costume then
			drive(player, player.costume, dt)
		end
	end
	for _, rider in echoes do
		animate(rider, dt)
	end
end)
