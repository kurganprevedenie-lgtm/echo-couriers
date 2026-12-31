-- Машина под персонажем: у своего робота и у соперников в гонке. Только картинка, на езду и удары не влияет.
-- Какая машина надета, сервер пишет в атрибут игрока Skin. Не надета: персонаж едет на обычной тележке,
-- а робот-курьер на своих колёсах. Сколько ударов, пишет Main в атрибут робота Crashes, трюки в Tricks.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local CarMotion = require(Shared:WaitForChild("CarMotion"))
local CarPaint = require(Shared:WaitForChild("CarPaint"))
local CarBody = require(Shared:WaitForChild("CarBody"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local FLOOR = CFrame.new(0, -1.5, 0) -- пол на 1.5 studs ниже центра робота
local FX = {
	fire = { "rbxasset://textures/particles/fire_main.dds", Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 80, 30), 1.6, 9, 24 },
	ice = { "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(235, 250, 255), Color3.fromRGB(110, 180, 255), 1.3, 9, 22 },
	foam = { "rbxasset://textures/particles/sparkles_main.dds", Color3.new(1, 1, 1), Color3.fromRGB(180, 230, 255), 0.8, 3, 8 },
	spark = { "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(255, 240, 150), Color3.fromRGB(130, 255, 210), 0.9, 4, 10 },
}

-- Грязь, снег, дым и блеск. tints: какой цвет был у детали и какой поставили мы: раскраску гаража не портим.
type Mud = { level: number, tints: { [BasePart]: { Color3 } }, snow: Part?, smoke: ParticleEmitter, shine: ParticleEmitter, ground: string, look: number }
local MUD = { moscow = Color3.fromRGB(150, 160, 180), iceport = Color3.fromRGB(150, 160, 180) }
local BROWN = Color3.fromRGB(116, 84, 58)
type Crew = { root: BasePart, owner: Player, car: SkinModel.Car?, rest: { [Weld]: CFrame }, fx: { Instance }, links: { RBXScriptConnection }, run: number, look: CarLook.Look, motion: CarMotion.Motion, wheels: { [Weld]: number }, body: CarBody.Body, bump: number, mud: Mud }
local crews: { [BasePart]: Crew } = {}

local function strip(crew: Crew)
	if crew.car then
		crew.car.body.model:Destroy()
		crew.car = nil
	end
	for _, piece in crew.fx do
		piece:Destroy()
	end
	table.clear(crew.fx)
	table.clear(crew.mud.tints)
	crew.mud.level = 0
	if crew.mud.snow then
		crew.mud.snow:Destroy()
		crew.mud.snow = nil
	end
	for weld, rest in crew.rest do
		weld.C0 = rest
	end
end

-- Посылку отдали: багажник пустой до следующей поездки.
local function load(crew: Crew)
	local alpha = if crew.root:GetAttribute("Empty") then 1 else 0
	if crew.car then
		for _, piece in crew.car.body.pieces do
			if piece.group == "parcel" then
				piece.part.Transparency = alpha
			end
		end
	end
	local own = crew.root:FindFirstChild("Parcel")
	if own and own:IsA("BasePart") and not crew.root:FindFirstChild("Costume") then
		own.Transparency = alpha
	end
end

local function dress(crew: Crew)
	strip(crew)
	-- TrySkin: примерка, её видит только сам игрок
	local id = crew.owner:GetAttribute("TrySkin") or crew.owner:GetAttribute("Skin") or ""
	if id == "" and (crew.root:GetAttribute("Rider") or "") ~= "" then
		id = "cart"
	end
	local seat = 0
	if SkinModel.has(id) then
		local car = SkinModel.new(id)
		for _, piece in car.body.pieces do
			piece.part.CastShadow = false
		end
		car.body.model.Name = "SkinCar"
		car.body.model.Parent = world
		crew.car = car
		SkinModel.damage(car, crew.motion.crashes)
		if id == "cart" then
			SkinModel.paint(car, crew.root.Color)
			CarPaint.dress(car, crew.owner:GetAttribute("Paint") :: any, crew.owner:GetAttribute("Sticker") :: any)
		end
		seat = car.seat
		-- Робот-курьер тоже встаёт на машину.
		for weld, rest in crew.rest do
			weld.C0 = CFrame.new(0, seat, 0) * rest
		end
		for _, fx in car.fx do
			local look = FX[fx.kind]
			local at = Instance.new("Attachment")
			at.CFrame = FLOOR * CFrame.new(fx.at)
			at.Parent = crew.root
			local e = Instance.new("ParticleEmitter")
			e.Texture = look[1]
			e.Color = ColorSequence.new(look[2], look[3])
			e.Size = NumberSequence.new(look[4], 0)
			e.Lifetime = NumberRange.new(0.35, 0.6)
			e.Speed = NumberRange.new(look[5] * 0.6, look[5])
			e.Rate = look[6]
			e.LightEmission = 0.7
			-- Огонь летит от машины: у ракеты назад, у дракона вперёд.
			if fx.kind == "fire" or fx.kind == "ice" then
				e.EmissionDirection = if fx.at.Z > 0 then Enum.NormalId.Back else Enum.NormalId.Front
			end
			e.Parent = at
			table.insert(crew.fx, at)
		end
	end
	load(crew)
	crew.root:SetAttribute("Seat", seat) -- Costume.client.luau поднимает персонажа на эту высоту
end

local function mud(root: BasePart): Mud
	local function emitter(at: Vector3, texture: string, color: Color3): ParticleEmitter
		local a = Instance.new("Attachment")
		a.Name, a.Position, a.Parent = "BodyFx", at, root
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.Rate = texture, ColorSequence.new(color), 0
		e.Parent = a
		return e
	end
	local smoke = emitter(Vector3.new(1.1, -0.7, 2.9), "rbxasset://textures/particles/smoke_main.dds", Color3.fromRGB(214, 218, 230))
	smoke.Size, smoke.Transparency = NumberSequence.new(0.4, 1.3), NumberSequence.new(0.55, 1)
	smoke.Lifetime, smoke.Speed, smoke.EmissionDirection = NumberRange.new(0.5, 0.9), NumberRange.new(1.5, 3), Enum.NormalId.Back
	local shine = emitter(Vector3.new(0, 1, 0), "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(255, 250, 225))
	shine.Size, shine.Lifetime, shine.Speed = NumberSequence.new(0.9, 0), NumberRange.new(0.4, 0.8), NumberRange.new(2, 5)
	shine.SpreadAngle = Vector2.new(180, 180)
	return { level = 0, tints = {}, snow = nil, smoke = smoke, shine = shine, ground = "", look = 0 }
end

-- Кузов: пружины, грязь по чуть-чуть меняет цвет, на посылке растёт сугроб, труба дымит.
local function wearBody(crew: Crew, dt: number, map: string, fall: string?, weak: boolean)
	local m, b = crew.mud, crew.body
	local root = crew.root
	m.look -= dt
	if m.look <= 0 then
		m.look = 0.1
		m.ground = if root.Position.Y < 4 then (Level.terrainAt(root.Position.X, root.Position.Z)) else ""
	end
	local crashes = root:GetAttribute("Crashes") or 0
	CarBody.step(b, crew.motion, dt, m.ground, fall, crashes > crew.bump)
	crew.bump = crashes
	CarLook.setLift(root, b.y)
	local rate = if weak then 0 else math.floor(b.smoke * 3 + 0.5) * 4 + (if crashes >= 3 then 6 else 0)
	if m.smoke.Rate ~= rate then
		m.smoke.Rate = rate
	end
	local shine = if b.shine > 0 then 14 else 0
	if m.shine.Rate ~= shine then
		m.shine.Rate = shine
	end
	local car = crew.car
	if not car then
		return
	end
	local level = math.floor(b.dirt * 8 + 0.5) / 8
	if level ~= m.level then
		m.level = level
		local tone = MUD[map] or BROWN
		for _, piece in car.body.pieces do
			local p = piece.part
			if p.Material == Enum.Material.Neon or piece.eye or piece.group == "pupils" or piece.group == "parcel" or string.sub(piece.group, 1, 3) == "lid" then
				continue
			end
			local t = m.tints[p]
			if not t or t[2] ~= p.Color then -- машину перекрасили: запоминаем новый цвет
				t = { p.Color, p.Color }
				m.tints[p] = t
			end
			-- Низ пачкается сильнее верха.
			t[2] = (t[1] :: Color3):Lerp(tone, level * (if piece.rest.Y < 1.3 then 0.6 else 0.25))
			p.Color = t[2]
			t[2] = p.Color
		end
	end
	local size = if car.id == "cart" and root:GetAttribute("Empty") ~= true then b.snow else 0
	if size < 0.05 then
		if m.snow then
			m.snow:Destroy()
			m.snow = nil
		end
		return
	end
	local snow = m.snow
	if not snow then
		snow = Instance.new("Part")
		assert(snow)
		snow.Name, snow.Color, snow.Material = "CarSnow", Color3.fromRGB(250, 252, 255), Enum.Material.SmoothPlastic
		snow.Anchored, snow.CanCollide, snow.CanQuery, snow.CanTouch, snow.CastShadow = true, false, false, false, false
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = snow
		snow.Parent = world
		m.snow = snow
	end
	assert(snow)
	for _, piece in car.body.pieces do
		if piece.group == "parcel" then -- сугроб сидит на посылке и ездит вместе с ней
			local p = piece.part
			snow.Size = Vector3.new(p.Size.X * 0.95, 0.15 + 0.7 * size, p.Size.Z * 0.95)
			snow.CFrame = p.CFrame * CFrame.new(0, p.Size.Y / 2, 0)
			break
		end
	end
end

local echoes: { [BasePart]: boolean } = {}
local function add(root: Instance)
	if root.Name ~= "Robot" or not root:IsA("BasePart") or crews[root] then
		return
	elseif root:GetAttribute("Echo") then
		echoes[root] = true
		return
	end
	local id = root:GetAttribute("UserId")
	local owner = if id then Players:GetPlayerByUserId(id) else Players.LocalPlayer
	if not owner then
		return
	end
	local rest, wheels = {}, {} -- детали робота-курьера и его колёса, передние ещё и поворачивают
	for _, p in root:GetChildren() do
		local weld = p:IsA("BasePart") and p:FindFirstChildWhichIsA("Weld")
		if weld then
			rest[weld] = weld.C0
			if string.sub(p.Name, 1, 6) == "Wheel_" then
				wheels[weld] = if string.sub(p.Name, 7, 7) == "F" then 1 else 0
			end
		end
	end
	local crew = {
		root = root, owner = owner, car = nil, rest = rest, fx = {}, run = 0,
		links = {}, look = CarLook.new(root), motion = CarLook.motion(root, 0), wheels = wheels,
		body = CarBody.new(), bump = root:GetAttribute("Crashes") or 0, mud = mud(root),
	} :: Crew
	crews[root] = crew
	local function on(signal: RBXScriptSignal, act: () -> ())
		table.insert(crew.links, signal:Connect(act))
	end
	local function redress()
		dress(crew)
	end
	on(owner:GetAttributeChangedSignal("Skin"), redress)
	on(owner:GetAttributeChangedSignal("TrySkin"), redress)
	on(owner:GetAttributeChangedSignal("Paint"), redress)
	on(owner:GetAttributeChangedSignal("Sticker"), redress)
	on(root:GetAttributeChangedSignal("Rider"), redress)
	on(root:GetAttributeChangedSignal("Crashes"), function()
		CarMotion.hits(crew.motion, root:GetAttribute("Crashes") or 0, os.clock())
		if crew.car then
			SkinModel.damage(crew.car, crew.motion.crashes)
		end
	end)
	on(root:GetAttributeChangedSignal("Empty"), function()
		load(crew)
	end)
	on(root:GetAttributeChangedSignal("Tricks"), function()
		crew.motion.thrillUntil = if (root:GetAttribute("Tricks") or 0) > 0 then os.clock() + 1.2 else 0
	end)
	on(root:GetPropertyChangedSignal("Color"), function()
		if crew.car and (owner:GetAttribute("Paint") or "") == "" then
			SkinModel.paint(crew.car, root.Color)
		end
	end)
	dress(crew)
end
local function remove(root: Instance)
	echoes[root :: BasePart] = nil
	local crew = crews[root :: BasePart]
	if crew then
		crews[root :: BasePart] = nil
		for _, link in crew.links do
			link:Disconnect()
		end
		strip(crew)
		CarLook.clear(crew.look)
		for _, fx in { crew.mud.smoke, crew.mud.shine } do
			if fx.Parent then
				fx.Parent:Destroy()
			end
		end
	end
end

world.ChildAdded:Connect(add)
workspace.ChildAdded:Connect(function(child)
	if child:GetAttribute("UserId") then
		add(child)
	end
end)
world.ChildRemoved:Connect(remove) -- взорвалась: машина прячется вместе с роботом
workspace.ChildRemoved:Connect(remove)
for _, child in world:GetChildren() do
	add(child)
end

-- Робот-курьер на своих колёсах: колёса крутятся и поворачивают, кузов кренится.
local function roll(crew: Crew)
	local m = crew.motion
	local stunt = FLOOR * CarLook.stunt(crew.root) * FLOOR:Inverse()
	local tilt = stunt * FLOOR * CFrame.Angles(m.pitch, 0, m.roll) * FLOOR:Inverse()
	for weld, rest in crew.rest do
		local front = crew.wheels[weld]
		weld.C0 = if front then stunt * rest * CFrame.Angles(0, m.steer * front, 0) * CFrame.Angles(m.spin, 0, 0) else tilt * rest
	end
end

local pace = Pace.new()
RunService.RenderStepped:Connect(function(dt)
	local weak = Pace.feed(pace, dt)
	local dark = MapLight.dark()
	local now = os.clock()
	local map = world:GetAttribute("Level") or "dock"
	local fall = world:GetAttribute("Fall")
	for _, crew in crews do
		local m = CarLook.motion(crew.root, dt)
		crew.run += (math.min(math.abs(m.speed) / 32, 1) - crew.run) * math.min(dt * 8, 1)
		wearBody(crew, dt, map, fall, weak)
		if crew.car then
			SkinModel.pose(crew.car, crew.root.CFrame * FLOOR * CarLook.stunt(crew.root), now, crew.run, m, CarMotion.mood(m, now), crew.body)
		elseif not crew.root:FindFirstChild("Costume") then
			roll(crew)
		end
		CarLook.update(crew.look, m, map, fall)
		CarLook.lights(crew.look, m, dark, weak)
	end
	-- Эхо только кренится, поэтому считаем его прямо здесь.
	for child in echoes do
		CarLook.motion(child, dt)
		CarLook.echoLights(child, dark)
	end
end)
