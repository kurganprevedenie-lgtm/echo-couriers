-- Жители гуляют по карте (klarik9107): ходят в стороне от дорог, стоят, машут машине и подпрыгивают, если она пронеслась рядом.
-- В дождь раскрывают зонтики, в снегопад на голове растёт сугроб, на морозе идёт пар. После каждой доставки все радуются.
-- Остановились: метут, поливают, читают, жонглируют (Chores.luau). Показывают на большое событие, пугаются аварии, вечером зевают.
-- Гуляют те, кому посылку ещё не привезли. Только картинка, не твёрдые. Кто и где, решает src/shared/Strolls.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Riders = require(Shared:WaitForChild("Riders"))
local Strolls = require(Shared:WaitForChild("Strolls"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local Gait = require(Shared:WaitForChild("Gait"))
local Chores = require(Shared:WaitForChild("Chores"))
local MapEase = require(Shared:WaitForChild("MapEase"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Holiday = require(Shared:WaitForChild("Holiday"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))
local ChoreProps = require(script.Parent:WaitForChild("ChoreProps"))
local HolidayModels = require(script.Parent:WaitForChild("HolidayModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local goal = world:WaitForChild("Goal") :: BasePart
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local HEIGHT = 4.4 -- как у получателя у двери
local SEEN = 62 -- дальше от камеры не двигаем: телефону легче

type Person = { id: string, home: number, walker: Strolls.Walker, model: Model, face: FaceRig.Rig, pose: (t: number) -> any, lamp: PointLight, hello: number, tall: number, shade: Model?, open: number, cap: Part?, snow: number, crown: BasePart?, top: Vector3, act: string, prop: PetModel.Body, busy: number, kind: string, icon: PetModel.Body?, pop: number, hat: PetModel.Body? }
local COLD = { moscow = true, iceport = true } -- где изо рта идёт пар
local people: { Person } = {}
local homes: { Strolls.Home } = {}
local map = "" -- для какой карты посчитаны места
local folder = Instance.new("Folder")
folder.Name = "Strollers"
local gear = Instance.new("Folder") -- вещи в руках и значки
gear.Name = "Gear"
gear.Parent = folder

local pace, weak, odd, ticks = Pace.new(), false, false, 0
local lags: { number } = {}
local clock, check = 0, 0
local party, done = 0, 0 -- сколько ещё радоваться доставке и сколько поездок уже сделано
local SHADES = { { 236, 84, 92 }, { 80, 160, 240 }, { 250, 196, 70 }, { 110, 200, 130 } }
local driver: BasePart? = nil
local night = 0 -- насколько темно
local shock, crashes = 0, 0 -- машина ударилась: все оборачиваются
local show = false -- над картой большое событие: MapShow.client.luau
local last = Vector3.zero -- где машина была в прошлый раз

local function random(): number
	return math.random()
end

-- Поза прямо сейчас: шаг, взмах рукой, испуганный прыжок, спокойное дыхание.
local function posture(p: Person, t: number): any
	local w = p.walker
	local at = move(w.x, 0.1, w.z) * turn(0, w.yaw, 0)
	if w.mode == "scare" then
		local up = sin((1 - w.jump) * math.pi)
		return {
			root = at * move(0, up * 1.7, 0) * turn(0, 0, sin(t * 26) * 0.05), head = turn(-0.2, 0, 0),
			armL = turn(2.3 * up, 0, 0), armR = turn(2.3 * up, 0, 0), wingL = turn(0, 0, up), wingR = turn(0, 0, -up),
		}
	end
	if party > 0 then -- посылку довезли: хлопают в ладоши и подпрыгивают
		local up = math.abs(sin(t * 7 + w.seed))
		local clap = sin(t * 18 + w.seed) * 0.3
		return {
			root = at * move(0, up * 0.9, 0), head = turn(-0.12, 0, 0),
			armL = turn(1.7, 0, clap), armR = turn(1.7, 0, -clap), wingL = turn(0, 0, up * 0.7), wingR = turn(0, 0, -up * 0.7),
		}
	end
	if show and w.mode ~= "walk" then -- смотрит на событие и показывает рукой: оно всегда на севере
		local up = math.abs(sin(t * 5 + w.seed))
		return {
			root = move(w.x, 0.1 + up * 0.25, w.z) * turn(0, sin(t * 0.7 + w.seed) * 0.35, 0), head = turn(0.25, 0, 0),
			armL = turn(0.3, 0, 0), armR = turn(2.2 + sin(t * 6) * 0.15, 0, 0), wingR = turn(0, 0, -0.6 * up),
		}
	end
	local g = Gait.pose(w.phase, w.power, false)
	local calm = 1 - w.power
	local breath = sin(t * 2 + w.seed) * calm
	local wave = p.hello
	local flap = sin(t * 9) * 0.35 * wave
	local busy = p.busy
	if busy > 0.01 then -- занят делом
		local c = Chores.pose(p.act, t + w.seed)
		return {
			root = at * move(0, (if p.act == "sit" then 0.42 * p.busy else 0) + math.abs(breath) * 0.05, 0) * turn(c.lean * busy, c.sway * busy, 0),
			head = turn(c.nod * busy, c.look * busy, 0),
			armL = turn(c.armL * busy, 0, c.sideL * busy), armR = turn(c.armR * busy, 0, c.sideR * busy),
			legL = turn(c.low * 1.3 * busy, 0, 0), legR = turn(c.low * 1.3 * busy, 0, 0),
		}
	end
	local yawn = Chores.yawn(t, w.seed, night) * calm * (1 - wave)
	local rub = if COLD[map] then calm * (1 - wave) * (1 - yawn) else 0 -- на морозе трёт руки
	if yawn > 0 or rub > 0 then
		local quick = sin(t * 12 + w.seed) * 0.18 * rub
		return {
			root = at * move(0, math.abs(breath) * 0.05 + yawn * 0.12, 0), head = turn(0.3 * yawn - 0.1 * rub, sin(t * 0.8 + w.seed * 2) * 0.2, 0),
			armL = turn(1.1 * rub + quick + yawn * 0.4, 0, 0), armR = turn(1.1 * rub - quick + yawn * 1.9, 0, 0),
		}
	end
	return {
		root = at * move(0, g.bob + math.abs(breath) * 0.05, 0) * turn(0, 0, g.roll * 0.6),
		head = turn(g.nod - 0.1 * wave, sin(t * 0.8 + w.seed * 2) * 0.35 * calm * (1 - wave), breath * 0.04),
		armL = turn(g.armL + breath * 0.05, 0, 0),
		armR = turn(g.armR * (1 - wave) + 2.6 * wave, 0, flap),
		wingL = turn(0, 0, sin(t * 5) * 0.12 + flap), wingR = turn(0, 0, -sin(t * 5) * 0.12 - flap),
	}
end

-- Зонтик: восемь клиньев купола, макушка и ручка. Делаем в первый дождь.
local function umbrella(p: Person): Model
	local c = SHADES[p.home % #SHADES + 1]
	local model = Instance.new("Model")
	model.Name = "Umbrella"
	local function piece(size: Vector3, place: CFrame, color: Color3, egg: boolean?)
		local d = Instance.new("Part")
		d.Size, d.CFrame, d.Color, d.Material = size, place, color, Enum.Material.SmoothPlastic
		d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		if egg then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = d
		end
		d.Parent = model
	end
	local color = Color3.fromRGB(c[1], c[2], c[3])
	for n = 1, 8 do
		piece(Vector3.new(1.35, 0.14, 1.9), turn(0, n * math.pi / 4, 0) * move(0, 0, -0.95) * turn(-0.42, 0, 0), if n % 2 == 0 then color else color:Lerp(Color3.new(1, 1, 1), 0.55))
	end
	piece(Vector3.new(0.4, 0.5, 0.4), move(0, 0.45, 0), Color3.fromRGB(250, 240, 220), true)
	piece(Vector3.new(0.14, 2.6, 0.14), move(0, -0.9, 0), Color3.fromRGB(110, 76, 58))
	model.WorldPivot = CFrame.identity
	return model
end

local function shelter(p: Person, step: number)
	local rain = world:GetAttribute("Rain") == true
	local was = p.open
	p.open = math.clamp(p.open + (if rain then step else -step) * 2.5, 0, 1)
	if p.open == 0 then
		if p.shade then
			p.shade:Destroy()
			p.shade = nil
		end
		return
	end
	local shade = p.shade
	if not shade then
		shade = umbrella(p)
		p.shade = shade
	end
	assert(shade)
	local w = p.walker
	if p.open ~= was then
		shade:ScaleTo(0.3 + 0.7 * p.open)
	end
	shade:PivotTo(move(w.x, 0.1 + p.tall + 0.9, w.z) * turn(0, w.yaw, 0) * turn(-0.12, 0, sin(clock * 1.7 + w.seed) * 0.06))
	if shade.Parent ~= p.model.Parent then
		shade.Parent = p.model.Parent
	end
end

-- Сугроб на голове: растёт, пока идёт снег. Подпрыгнул от испуга или радости, снег осыпался.
local function snowcap(p: Person, step: number)
	local fall = world:GetAttribute("Fall") == "snow"
	local shaken = p.walker.mode == "scare" or party > 0
	local cap = p.cap
	if cap and shaken and p.snow > 0.2 then
		(cap:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter):Emit(10)
	end
	p.snow = if shaken then 0 else math.clamp(p.snow + (if fall then step / 14 else -step / 10), 0, 1)
	if not cap then
		if p.snow == 0 then
			return
		end
		cap = Instance.new("Part")
		assert(cap)
		cap.Name, cap.Color, cap.Material = "Snowcap", Color3.fromRGB(250, 252, 255), Enum.Material.SmoothPlastic
		cap.Anchored, cap.CanCollide, cap.CanQuery, cap.CanTouch, cap.CastShadow = true, false, false, false, false
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = cap
		local puff = Instance.new("ParticleEmitter")
		puff.Texture = "rbxasset://textures/particles/smoke_main.dds"
		puff.Color = ColorSequence.new(Color3.new(1, 1, 1))
		puff.Size, puff.Transparency = NumberSequence.new(0.7, 0.2), NumberSequence.new(0.2, 1)
		puff.Lifetime, puff.Speed, puff.Rate = NumberRange.new(0.4, 0.7), NumberRange.new(3, 6), 0
		puff.SpreadAngle, puff.Acceleration = Vector2.new(80, 80), Vector3.new(0, -14, 0)
		puff.Parent = cap
		cap.Parent = p.model.Parent
		p.cap = cap
	end
	assert(cap)
	cap.Transparency = if p.snow > 0.03 then 0 else 1
	cap.Size = Vector3.new(0.7 + 0.6 * p.snow, 0.1 + 0.6 * p.snow, 0.7 + 0.6 * p.snow)
	cap.CFrame = if p.crown then p.crown.CFrame * move(p.top) else move(p.walker.x, p.tall, p.walker.z)
end

-- Вещь в руках и значок над головой.
local function things(p: Person, step: number)
	local w = p.walker
	local still = w.mode == "rest" and party == 0 and not show and shock == 0
	p.busy = math.clamp(p.busy + (if still then step else -step * 2) * 1.8, 0, 1)
	p.prop.model.Parent = if p.busy > 0.05 then gear else nil
	if p.busy > 0.05 then
		local c = Chores.pose(p.act, clock + w.seed)
		local groups: { [string]: CFrame } = { tool = if p.act == "read" then turn(0, 0, c.tool * 0.9) elseif p.act == "water" then turn(c.tool, 0, 0) else turn(0, 0, c.tool) }
		if p.act == "juggle" then
			for i = 1, 3 do
				local x, y = Chores.ball(i, 3, clock + w.seed)
				groups["ball" .. i] = move(x, y, 0)
			end
		end
		PetModel.place(p.prop, move(w.x, 0.1, w.z) * turn(0, w.yaw, 0), groups, p.busy * math.clamp(p.tall / 4.4, 0.45, 1.2))
	end
	local want = if shock > 0 or w.mode == "scare" then "shock" elseif party > 0 then "heart" elseif show then "note" elseif w.mode == "wave" then "parcel" else ""
	if want ~= p.kind and p.pop == 0 then -- старый значок сжался: показываем новый
		p.kind = want
		if p.icon then
			p.icon.model:Destroy()
			p.icon = nil
		end
	end
	p.pop = math.clamp(p.pop + (if want ~= "" and want == p.kind then step else -step) * 4, 0, 1)
	if p.pop > 0 and p.kind ~= "" then
		local icon = p.icon
		if not icon then
			icon = ChoreProps.icon(p.kind)
			assert(icon)
			icon.model.Parent = gear
			p.icon = icon
		end
		assert(icon)
		-- Лицом к камере и выше зонтика.
		local up = p.tall + 1.3 + p.open * 1.1 + p.snow * 0.5 + sin(clock * 3 + w.seed) * 0.12
		PetModel.place(icon, move(w.x, up, w.z) * turn(-0.9, 0, 0), {}, p.pop)
	end
end

local function leave(i: number)
	people[i].prop.model:Destroy()
	if people[i].icon then
		(people[i].icon :: PetModel.Body).model:Destroy()
	end
	if people[i].hat then
		(people[i].hat :: PetModel.Body).model:Destroy()
	end
	if people[i].cap then
		(people[i].cap :: Part):Destroy()
	end
	if people[i].shade then
		(people[i].shade :: Model):Destroy()
	end
	people[i].model:Destroy()
	table.remove(people, i)
end
local function clear()
	for i = #people, 1, -1 do
		leave(i)
	end
end

-- Пуговицы и блёстки прохожего из машины не видно: убираем. Глаза, рот, веки, макушку и детали с огоньком не трогаем.
local function plain(model: Model, face: FaceRig.Rig, crown: BasePart?)
	local keep: { [Instance]: boolean } = {}
	if crown then
		keep[crown] = true
	end
	for _, eye in face.eyes do
		keep[eye.lid] = true
		for _, piece in eye.pieces do
			keep[piece.part] = true
		end
	end
	for _, list in { face.mouth, face.meshes } do
		for _, piece in list do
			keep[piece.part] = true
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and not keep[d] and d.Name ~= "Eye_Neon" and MapEase.speck(math.max(d.Size.X, d.Size.Y, d.Size.Z)) and not d:FindFirstChildWhichIsA("PointLight") and not d:FindFirstChildWhichIsA("Attachment") then
			d:Destroy()
		end
	end
end

local function arrive(id: string, home: number)
	local size = Riders.get(id).size
	local model = Cutscene.actor(id, home, HEIGHT * size, HEIGHT * size)
	local lamp = Instance.new("PointLight") -- вечером у каждого свой фонарик
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = Color3.fromRGB(255, 214, 150), 10, 0, false
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery, d.CanTouch, d.CastShadow = false, false, false
			if d.Name == "Head" and not lamp.Parent then
				lamp.Parent = d
			end
		end
	end
	local _, box = model:GetBoundingBox()
	local tall = box.Y
	-- Макушка: самая высокая видимая деталь не сбоку. На ней копится снег, вместе с ней качается.
	local crown: BasePart?, high, top = nil, -math.huge, Vector3.zero
	local middle = model:GetBoundingBox().Position
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 and math.abs(d.Position.X - middle.X) < 0.6 and math.abs(d.Position.Z - middle.Z) < 0.9 then
			local c = d.CFrame
			local up = d.Position.Y + (math.abs(c.RightVector.Y) * d.Size.X + math.abs(c.UpVector.Y) * d.Size.Y + math.abs(c.LookVector.Y) * d.Size.Z) / 2
			if up > high then
				crown, high = d, up
				top = c:PointToObjectSpace(Vector3.new(d.Position.X, up, d.Position.Z))
			end
		end
	end
	if COLD[map] and not weak then
		local mouth = Instance.new("Attachment")
		mouth.Position = Vector3.new(0, 0, -0.9)
		local steam = Instance.new("ParticleEmitter")
		steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
		steam.Color = ColorSequence.new(Color3.new(1, 1, 1))
		steam.Size, steam.Transparency = NumberSequence.new(0.25, 0.9), NumberSequence.new(0.6, 1)
		steam.Lifetime, steam.Speed, steam.Rate = NumberRange.new(0.8, 1.2), NumberRange.new(0.6, 1.1), 1.2
		steam.EmissionDirection = Enum.NormalId.Front
		steam.Parent = mouth
		local head = model:FindFirstChild("Head", true)
		mouth.Parent = if head and head:IsA("BasePart") then head else crown
	end
	local act = Chores.of(map, table.find(Level.ids, map) or 1, home)
	local walker = Strolls.new(homes[home], home, 1 / math.max(size, 0.5) ^ 0.4)
	local face = FaceRig.new(model)
	plain(model, face, crown)
	local person: Person
	local show: any = { beat = 1, sounds = {}, colors = {}, groups = Dances.get(id).groups, dance = function(t: number)
		return posture(person, t)
	end }
	person = { id = id, home = home, walker = walker, model = model, face = face, pose = Dances.rig(model, show, CFrame.identity), lamp = lamp, hello = 0, tall = tall, shade = nil, open = 0, cap = nil, snow = 0, crown = crown, top = top, act = act, prop = ChoreProps.new(act, home), busy = 0, kind = "", icon = nil, pop = 0 }
	person.prop.model.Parent = nil
	local fest = Holiday.of(workspace:GetServerTimeNow(), workspace:GetAttribute("Holiday"))
	if fest and crown and home % 3 ~= 0 then -- в праздник двое из троих в шапках
		person.hat = HolidayModels.new("cap", fest, math.clamp(tall / 4.4, 0.55, 1.15))
		;(person.hat :: PetModel.Body).model.Parent = folder
	end
	person.pose(clock)
	model.Parent = folder
	table.insert(people, person)
end

local function trip(): number
	for i, route in Level.routes do
		if math.abs(goal.Position.X - route.gx) < 0.1 and math.abs(goal.Position.Z - route.gz) < 0.1 then
			return i
		end
	end
	return 1
end

local function scan()
	driver = nil
	local race, count = false, 0
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") then
			if child:GetAttribute("Echo") then
				count += 1
			else
				driver = child
			end
			race = race or child:GetAttribute("UserId") ~= nil
		end
	end
	if count > done and count > 0 then
		party = 2.4
	end
	done = count
	local hide = race or world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	folder.Parent = if hide then nil else workspace
	if hide then
		return
	end
	if map ~= Level.id then
		clear()
		map = Level.id
		homes = Strolls.homes(Strolls.COUNT)
	end
	local now = trip()
	local who = Strolls.who(now, if weak then 2 else math.min(#homes, Strolls.COUNT))
	local taken = {}
	for i = #people, 1, -1 do
		if table.find(who, people[i].id) then
			taken[people[i].home] = true
		else
			leave(i) -- его очередь: ждёт уже у двери
		end
	end
	local dark = Daylight.dark(map, (now - 1) / #Level.routes)
	night = dark
	for _, p in people do
		p.lamp.Brightness = if weak or dark < 0.5 then 0 else dark * 1.1
	end
	for _, id in who do
		local here = false
		for _, p in people do
			here = here or p.id == id
		end
		if not here then
			for home = 1, #homes do
				if not taken[home] then
					arrive(id, home)
					return -- по одному за раз, чтобы игра не дёргалась
				end
			end
		end
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	clear()
	check = 1
end)

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.35
		scan()
	end
	if not folder.Parent then
		return
	end
	party = math.max(party - dt, 0)
	shock = math.max(shock - dt, 0)
	show = workspace:FindFirstChild("MapShow") ~= nil
	local bumps = if driver then driver:GetAttribute("Crashes") or 0 else 0
	if bumps > crashes then
		shock = 1.4
	end
	crashes = bumps
	odd = not odd
	if weak and odd then
		return
	end
	ticks += 1
	local step = if weak then dt * 2 else dt
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * (focus.Y / -eye.LookVector.Y)
	end
	local car: Strolls.Car? = nil
	if driver and driver.Parent then
		local at = driver.Position
		car = { x = at.X, z = at.Z, speed = (at - last).Magnitude / math.max(step, 1e-3) }
		last = at
	end
	-- Кто-то рядом машет: водитель машет в ответ (Costume.client.luau).
	local hello = false
	for _, p in people do
		local w = p.walker
		hello = hello or (car ~= nil and w.mode == "wave" and (w.x - car.x) ^ 2 + (w.z - car.z) ^ 2 < 260)
	end
	if (world:GetAttribute("Hello") == true) ~= hello then
		world:SetAttribute("Hello", hello)
	end
	for n, p in people do
		local w = p.walker
		Strolls.step(w, step, car, random)
		local near = (w.x - focus.X) ^ 2 + (w.z - focus.Z) ^ 2 < SEEN * SEEN
		lags[n] = math.min((lags[n] or 0) + step, 0.3) -- сколько времени прошло, пока его не двигали
		if (near or focus.Y > 90) and Eye.due(ticks + n, w.x, 3, w.z, 7, if weak or not car then 1 else Eye.slow(w.x, w.z, car.x, car.z)) then
			local gone = lags[n]
			lags[n] = 0
			p.hello += ((if w.mode == "wave" then 1 else 0) - p.hello) * (1 - math.exp(-7 * gone))
			p.pose(clock)
			shelter(p, gone)
			snowcap(p, gone)
			if p.hat and p.crown then
				PetModel.place(p.hat, p.crown.CFrame * move(p.top), {})
			end
			things(p, gone)
			FaceRig.update(p.face, clock + w.seed, 1, if w.mode == "scare" or party > 0 then 1 else 0)
		elseif not near and p.shade and world:GetAttribute("Rain") ~= true then
			shelter(p, 1) -- далеко от камеры: просто убираем
		end
	end
end)
