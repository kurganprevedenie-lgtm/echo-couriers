-- Большое событие смены (klarik9107): раз за смену у верхнего края экрана пролетает корабль, шары, скаты, комета или гремит салют.
-- Когда и куда, решает src/shared/MapEvents.luau, модели в ShowModels.luau. Не твёрдое, на дорогу не залетает.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapEvents = require(Shared:WaitForChild("MapEvents"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local ShowModels = require(script.Parent:WaitForChild("ShowModels"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, sin = Vector3.new, CFrame.new, CFrame.Angles, math.sin
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local folder = Instance.new("Folder")
folder.Name = "MapShow"
local event: MapEvents.Event? = nil
local id, time, clock, check = "", 0, 0, 0
local shown = false -- в этой смене уже было
local middle = Vector3.zero -- место, вокруг которого всё летит: плавно идёт за камерой
local flyers: { { body: PetModel.Body, tail: BasePart? } } = {}
local ribbons: { Part } = {}
local fired = 0
local zoom = 1 -- на телефоне камера ближе: событие тоже ближе, иначе уйдёт за край экрана
local pace, weak = Pace.new(), false

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end
local function ghost(size: Vector3): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.Transparency = size, 1
	return p
end

local function stop()
	folder:ClearAllChildren()
	folder.Parent = nil
	table.clear(flyers)
	table.clear(ribbons)
	event, fired = nil, 0
end

local function start()
	stop()
	local e = MapEvents.maps[Level.id]
	event, id, time, shown = e, Level.id, 0, true
	if e.kind == "fly" then
		for i = 1, if weak then math.ceil(e.count / 2) else e.count do
			local body = ShowModels.new(id, i, e.size)
			body.model.Parent = folder
			local tail: Part? = nil
			if e.trail then
				local t = ghost(Vector3.one * 0.2)
				local smoke = Instance.new("ParticleEmitter")
				smoke.Texture = if id == "kitchen" or id == "airport" then SMOKE else SPARKLE
				smoke.Color = ColorSequence.new(rgb(e.trail[(i - 1) % #e.trail + 1]))
				smoke.Size, smoke.Transparency = NumberSequence.new(1.4, 3.2), NumberSequence.new(0.35, 1)
				smoke.Lifetime, smoke.Speed, smoke.Rate = NumberRange.new(1.4, 2.2), NumberRange.new(0.2, 1), if weak then 8 else 20
				smoke.SpreadAngle = Vector2.new(180, 180)
				smoke.Parent = t
				t.Parent = folder
				tail = t
			end
			table.insert(flyers, { body = body, tail = tail })
		end
	elseif e.kind == "glow" then
		for i = 1, if weak then 7 else e.count do
			local p = ghost(V(13, 0.3, 16))
			p.Material = Enum.Material.Neon
			p.Color = rgb((e.color :: any)[(i - 1) % #(e.color :: any) + 1])
			p.Parent = folder
			ribbons[i] = p
		end
	end
	folder.Parent = workspace
end

-- Одна вспышка: шар искр. В спокойном режиме мельче и без яркого света.
local function burst(e: MapEvents.Event, n: number)
	local colors = e.color :: any
	local core = ghost(Vector3.one * 0.2)
	core.Position = middle + V(((n * 0.618) % 1 - 0.5) * 120, (9 + (n * 5 % 3) * 2) * zoom, (-MapEvents.NORTH - (n * 7 % 4) * 4) * zoom)
	for ring = 1, 2 do
		local s = Instance.new("ParticleEmitter")
		s.Texture, s.Color = SPARKLE, ColorSequence.new(rgb(colors[(n + ring) % #colors + 1]))
		s.Size, s.Transparency = NumberSequence.new(1.7 * e.size, 0.3), NumberSequence.new(0, 1)
		s.Lifetime, s.Speed = NumberRange.new(1, 1.7), NumberRange.new(9 * ring, 11 * ring)
		s.SpreadAngle, s.Drag, s.Acceleration = Vector2.new(180, 180), 2, V(0, -5, 0)
		s.LightEmission = if calm() then 0.2 else 0.7
		s.Enabled = false
		s.Parent = core
	end
	core.Parent = folder
	for _, s in core:GetChildren() do
		(s :: ParticleEmitter):Emit(if weak or calm() then 16 else 40)
	end
	task.delay(2, core.Destroy, core)
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	stop()
	shown, check = false, 1
end)

local function scan()
	local race, count = false, 0
	for _, child in world:GetChildren() do
		if child.Name == "Robot" then
			count += if child:GetAttribute("Echo") then 1 else 0
			race = race or child:GetAttribute("UserId") ~= nil
		end
	end
	if count == 0 then
		shown = false -- новая смена
	end
	if race or world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if event then
			stop()
		end
	elseif not shown and not event and MapEvents.due(Level.id, count, #Level.routes) then
		start()
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.5
		scan()
	end
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * (focus.Y / -eye.LookVector.Y)
	end
	focus = V(focus.X, 0, focus.Z)
	local e = event
	if not e then
		middle = focus
		return
	end
	-- Сцена с персонажем далеко от карты: событие ждёт, пока камера вернётся.
	if math.abs(focus.X) > 300 or math.abs(focus.Z) > 300 then
		return
	end
	time += dt
	zoom = math.clamp(eye.Position.Y / 52, 0.6, 1.2)
	if time >= e.long + 2 then
		stop()
		return
	end
	middle = middle:Lerp(focus, 1 - math.exp(-2.5 * dt))
	for i, f in flyers do
		local x, y, z, roll = MapEvents.path(e, i, time)
		local at = move(middle + V(x, y * zoom, z * zoom)) * turn(roll, 0, sin(time * 1.1 + i) * 0.06)
		local flap = sin(time * (if id == "aul" or id == "abyss" then 2.6 else 9) + i) * 0.5
		PetModel.place(f.body, at, { wingL = turn(flap, 0, 0), wingR = turn(-flap, 0, 0), spin = turn(time * (if id == "lunapark" then 0 else 22), 0, if id == "lunapark" then time * 1.5 else 0), sway = turn(0, 0, sin(time * 2.2 + i) * 0.14) })
		if f.tail then
			f.tail.CFrame = at * move(-(if id == "dock" then 9 elseif id == "airport" then 3.8 else 2.6) * e.size, if id == "kitchen" then -1 else 0, 0)
			local smoke = f.tail:FindFirstChildOfClass("ParticleEmitter")
			if smoke and time > e.long then
				smoke.Enabled = false
			end
		end
	end
	for i, p in ribbons do -- лента сияния из светлых полос
		local a = (i - 0.5) / #ribbons - 0.5
		local wave = sin(time * 0.7 + i * 0.6) * e.wave
		p.CFrame = move(middle + V(a * 190, 3 + wave * 0.6, (-MapEvents.NORTH - 10 + wave * 2) * zoom)) * turn(0.5, sin(time * 0.5 + i * 0.7) * 0.3, 0)
		p.Transparency = 1 - MapEvents.fade(e, time) * (0.22 + 0.1 * sin(time * 1.1 + i * 0.9))
	end
	if e.kind == "burst" then
		local want = math.min(math.floor(time / e.long * e.count) + 1, e.count)
		if fired < want then
			fired += 1
			burst(e, fired)
		end
	end
end)
