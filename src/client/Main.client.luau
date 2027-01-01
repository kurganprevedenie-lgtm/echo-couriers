-- Игровой цикл прототипа: едем, записываем поездку, прошлые поездки едут рядом.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CellModel = require(Shared:WaitForChild("CellModel"))
local Driving = require(Shared:WaitForChild("Driving"))
local Checkpoint = require(script.Parent:WaitForChild("Checkpoint"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Doorstep = require(script.Parent:WaitForChild("Doorstep"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))
local Riders = require(Shared:WaitForChild("Riders"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local VillageTheme = require(Shared:WaitForChild("ThemeVillage"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Ui = require(script.Parent:WaitForChild("Ui"))
if Ui.level == "chase" then
	require(script.Parent:WaitForChild("ChaseMode")).run() -- отдельный режим «Облава»
	return
end
local ItemsView = require(script.Parent:WaitForChild("ItemsView"))
local UiNext = require(script.Parent:WaitForChild("UiNext"))
local UiPets = require(script.Parent:WaitForChild("UiPets"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local PostcardView = require(script.Parent:WaitForChild("PostcardView"))
local Party = require(script.Parent:WaitForChild("Party"))
local Travel = require(script.Parent:WaitForChild("Travel"))
local Continue = require(script.Parent:WaitForChild("Continue"))
local Race = require(script.Parent:WaitForChild("Race")) -- после Ui: он ждёт, пока закроют меню

local Items = require(Shared:WaitForChild("Items"))
local Lesson = require(Shared:WaitForChild("Lesson"))
local Pets = require(Shared:WaitForChild("Pets"))
local UiHint = require(script.Parent:WaitForChild("UiHint"))
local Silly = require(script.Parent:WaitForChild("Silly"))
local Remarks = require(Shared:WaitForChild("Remarks"))
local Friends = require(Shared:WaitForChild("Friends"))
local Cheers = require(Shared:WaitForChild("Cheers"))
local Tricks = require(Shared:WaitForChild("Tricks"))
local Twist = require(Shared:WaitForChild("Twist"))
local UiTricks = require(script.Parent:WaitForChild("UiTricks"))
local UiReceipt = require(script.Parent:WaitForChild("UiReceipt"))
local UiStars = require(script.Parent:WaitForChild("UiStars"))
local Parade = require(Shared:WaitForChild("Parade"))
local UiParade = require(script.Parent:WaitForChild("UiParade"))
local Photo = require(Shared:WaitForChild("Photo"))
local UiPhoto = require(script.Parent:WaitForChild("UiPhoto"))
local FriendGhost = require(script.Parent:WaitForChild("FriendGhost"))
local Pad = require(script.Parent:WaitForChild("Pad"))
local UiInvite = require(script.Parent:WaitForChild("UiInvite"))
local BossMode = require(script.Parent:WaitForChild("BossMode"))

type Look = { Color: Color3, Material: Enum.Material }

local world = Instance.new("Folder")
world.Name = "EchoCouriersWorld"

local function part(name: string, size: Vector3, position: Vector3, look: Look): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Position = position
	p.Color = look.Color
	p.Material = look.Material
	p.Parent = world
	return p
end

local ground: { Part } = {} -- пол и стены текущей карты
local cellModels: { Model } = {}

-- Строит карту. По атрибуту Level остальные скрипты узнают, что карта сменилась, стены появляются после него.
local function buildLevel(id: string)
	Level.select(id)
	local mapTheme = if id == "village" then VillageTheme else Theme
	for _, p in ground do
		p:Destroy()
	end
	for _, model in cellModels do
		model:Destroy()
	end
	table.clear(cellModels)
	world:SetAttribute("Level", id)
	ground = { part("Floor", Vector3.new(Level.size, 1, Level.size), Vector3.new(0, -0.5, 0), mapTheme.Floor) }
	ground[1].CanCollide = true -- по полу прыгают обломки
	for _, wall in Level.walls do
		table.insert(ground, part("Wall", Vector3.new(wall.w, 6, wall.d), Vector3.new(wall.x, 3, wall.z), mapTheme.Wall))
	end
	for i, route in Level.routes do
		cellModels[i] = CellModel.new(mapTheme.Cell, route.cx, route.cz, Config.CellBonus)
	end
	Ui.setLevel(Level.badge)
end
buildLevel(Ui.level)
local twist: any = if Ui.twist then select(2, Twist.pick(Ui.twist, Level.ids)) else nil -- «Смена дня»: правило действует, пока не сменили карту
if twist then
	Level.twist = twist.id
	Ui.setLevel("СМЕНА ДНЯ")
end
world.Parent = workspace
local goal = part("Goal", Vector3.new(8, 0.4, 8), Vector3.zero, Theme.Goal)

local function makeRobot(echo: boolean): Part -- эхо выглядит так же, как сам игрок
	local robot = RobotModel.new(Theme.Robot, Theme.Eye, 0, echo)
	robot.Parent = world
	return robot
end

local function place(robot: Part, x: number, z: number, yaw: number, hop: number?, ghost: boolean?, pitch: number?, roll: number?)
	local up = Level.lift(x, z) + Twist.height(Level.twist, Level.clock, ghost == true)
	if ghost and Level.floating(x, z) then
		up *= Config.EchoFloat -- игрок пролетает выше своих эхо
	end
	robot.CFrame = CFrame.new(x, 1.5 + (hop or 0) + up, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch or 0, 0, roll or 0)
end

type Echo = { frames: { Recording.Frame }, robot: Part, joy: ParticleEmitter, smoke: ParticleEmitter, cheer: number, crashedAt: number?, crashes: { number }, hitUntil: number }
local echoes: { Echo } = {}
local player = makeRobot(false)
local smoke, joy = Effects.smoke(player), Effects.joy(player)
local routeIndex, battery = 1, Level.battery
local state = "ready" -- menu | ready | drive | cheer | scene | boom | grid | boss | parade | photo | over | travel. boss: битва в конце смены, parade: все поездки смены разом, photo: парад замер, ребёнок снимает, grid: ждём общего старта гонки, travel: все едут на следующую карту
local canContinue = false -- проиграл в одиночной смене, раунд можно продолжить за Robux
local finished = false -- все посылки доставлены
local raced = false -- эта смена была гонкой
local crashes, nextCrash, boomTime = 0, 0, 0
local sceneTime = 0
local travelTime = 0
local travelTo: string? = nil -- карта, которую ещё не построили
local crashedAt: number? = nil -- когда робот впервые врезался, с этого момента дымится до конца поездки
local cheerTime = 0 -- сколько игрок уже радуется
local taken: { [number]: boolean } = {} -- в каких поездках кружок уже собран, до конца смены
local body: Driving.Body = { x = 0, z = 0, yaw = 0, speed = 0 }
local clock, nextSample, hitUntil = 0, 0, 0
local frames: { Recording.Frame } = {}
local items: { Items.Item } = {} -- бусты и помехи этой поездки
local effects: Items.Effects = {}
local lesson = Lesson.new(not Ui.wantsRace and Ui.level == "dock" and Lesson.newcomer(PetData.view))
UiInvite.onOpen = UiPets.show
local crashTimes: { number } = {} -- когда врезался в этой поездке, для парада
local legTime, legCrashes = 0, 0 -- секунды и аварии с прошлой доставки, вместе с повторами
local tripCrashes, scenes = 0, 0 -- аварии последней доставки и сколько сцен показали: для слов персонажа
local overTime = 0 -- сколько уже виден итог смены
local shiftTricks = 0 -- трюков за смену
local shiftTime, shiftCrashes = 0, 0 -- время и аварии довезённых поездок: для звёзд у таймера
local continued = false -- раунд продолжали: больше одной звезды не будет
local stopped = false -- управление ушло «Облаве»
local paradeTrips: { Parade.Trip } = {}
local paradePlan: Parade.Plan? = nil
local paradeTime, paradeShot = 0, 0
local FOV, DASH_ZOOM = 70, 7 -- угол камеры и насколько он шире на рывке
local zoom = 0
local photoCar = 0 -- какая машина сейчас в фоторежиме
local tricks = Tricks.new() -- «впритирку» в этой поездке

-- Каким всё было в начале поездки: сюда возвращает перемотка.
local before = { battery = battery, taken = false, time = 0, crashes = 0 }

local function startRoute(rewound: boolean?)
	if not rewound then
		before = { battery = battery, taken = taken[routeIndex] == true, time = legTime, crashes = legCrashes }
	end
	local route = Level.routes[routeIndex]
	body = { x = route.sx, z = route.sz, yaw = route.yaw, speed = 0, ride = Riders.get(Level.rider(routeIndex)) }
	clock, nextSample, hitUntil = 0, 0, 0
	Level.tick(0)
	frames = {}
	cheerTime = 0
	crashedAt = nil
	crashes, nextCrash, boomTime = 0, 0, 0
	player:SetAttribute("Crashes", 0) -- вмятины и лицо машины: SkinFollow.client.luau
	player:SetAttribute("Tricks", 0)
	player.Parent = world
	effects = {}
	tricks = Tricks.new()
	crashTimes = {}
	Silly.stop()
	items = if Race.active then {} else Items.place(routeIndex) -- в гонке без предметов
	ItemsView.show(world, items)
	PostcardView.show(world, Race.active) -- спрятанные открытки
	for i, model in cellModels do
		model.Parent = if i == routeIndex and not taken[i] then world else nil
	end
	goal.Position = Vector3.new(route.gx, 0.2, route.gz)
	Checkpoint.show(world, route.gx, route.gz)
	Doorstep.show(world, routeIndex) -- дверь и получатель
	player:SetAttribute("Empty", false) -- посылка снова в багажнике
	place(player, body.x, body.z, body.yaw)
	for _, echo in echoes do
		echo.hitUntil = 0
		echo.robot.Parent = world
		echo.joy.Enabled = false
		echo.smoke.Enabled = false
		local x, z, yaw = Twist.sample(Level.twist, echo.frames, 0)
		place(echo.robot, x, z, yaw, nil, true)
	end
	FriendGhost.start(not Race.active and not Ui.wantsRace and Level.twist == nil) -- рядом едет лучшая смена друга
	state = "ready"
end

-- Время кончилось.
local function lose()
	battery = 0
	state = "over"
	canContinue = not Race.active
	Race.quit()
end

-- Назад на старт поездки, стоит несколько секунд.
local function retryRoute()
	-- Перемотка: неудачной попытки как будто не было, остаётся только её цена.
	local cost = Config.RetryCost
	before.battery -= cost
	before.time += cost
	battery, legTime, legCrashes = math.max(before.battery, 0), before.time, before.crashes
	taken[routeIndex] = before.taken or nil
	Ui.addSeconds(-cost)
	if battery > 0 then
		startRoute(true)
	else
		lose()
	end
end

local function restartShift()
	for _, echo in echoes do
		echo.robot:Destroy()
	end
	echoes = {}
	taken = {}
	routeIndex, battery = 1, Level.battery
	finished, raced = false, false
	shiftTricks, shiftTime, shiftCrashes, continued = 0, 0, 0, false
	legTime, legCrashes = 0, 0
	UiStars.clear()
	FriendGhost.restart()
	canContinue = false
	startRoute()
end

-- Ещё раз после итога. Из гонки можно уйти только с пустой батареей: доехавшим ждать недолго.
local function again()
	if Race.active then
		if battery > 0 then
			return
		end
		Race.exit()
	end
	restartShift()
end

local usesTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local function mouseMode(): boolean
	return UserInputService.MouseEnabled and not usesTouch and not Pad.using
		and Players.LocalPlayer:GetAttribute("MouseDrive") ~= false
end

local function gas(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) or Pad.gas()
end

local function steering(): number
	local turn = Pad.turn()
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
		turn += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		turn -= 1
	end
	return turn
end

-- Курсор задаёт точку на полу. Руль доворачивает к ней, рядом робот тормозит.
local function mouseSteering(): (number, boolean)
	local camera = workspace.CurrentCamera
	if not camera then
		return 0, true
	end
	local pointer = UserInputService:GetMouseLocation()
	if pointer.X < 0 or pointer.Y < 0 or pointer.X > camera.ViewportSize.X or pointer.Y > camera.ViewportSize.Y then
		return 0, true
	end
	local ray = camera:ViewportPointToRay(pointer.X, pointer.Y)
	if ray.Direction.Y >= -0.01 then
		return 0, true
	end
	local target = ray.Origin + ray.Direction * (-ray.Origin.Y / ray.Direction.Y)
	local dx, dz = target.X - body.x, target.Z - body.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance < 5 then
		return 0, true
	end
	local wanted = math.atan2(-dx, -dz)
	local error = (wanted - body.yaw + math.pi) % (2 * math.pi) - math.pi
	return math.clamp(error * 1.7, -1, 1), math.abs(error) > 1.8
end

-- На телефоне робот едет сам: палец слева поворачивает влево, справа вправо, оба сразу тормозят.
local touches: { [InputObject]: number } = {}
local wHeld = false
local dashDust = { Color = Color3.fromRGB(239, 193, 139), Material = Enum.Material.SmoothPlastic }
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or stopped or state == "menu" then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch then
		local camera = workspace.CurrentCamera
		touches[input] = if input.Position.X < camera.ViewportSize.X / 2 then 1 else -1
	elseif input.UserInputType ~= Enum.UserInputType.Keyboard and not Pad.is(input) then
		return
	end
	usesTouch = input.UserInputType == Enum.UserInputType.Touch
	if input.KeyCode == Enum.KeyCode.M and UserInputService.MouseEnabled then
		Players.LocalPlayer:SetAttribute("MouseDrive", Players.LocalPlayer:GetAttribute("MouseDrive") == false)
		return
	end
	if state == "cheer" and not Race.active and routeIndex < #Level.routes and cheerTime > 0.5 and (not Pad.is(input) or Pad.isSkip(input)) then
		cheerTime = Config.TripPause -- короткую паузу тоже можно пропустить
	end
	if state == "cheer" or state == "boom" or state == "grid" or state == "photo" or Continue.busy or UiPets.open or UiInvite.open then
		return
	elseif Pad.is(input) and (state == "scene" or state == "travel" or state == "parade") and not Pad.isSkip(input) then
		return -- стик и курки сцену не пропускают
	elseif state == "scene" then
		-- Небольшая пауза, чтобы не пропустить сцену случайно.
		if sceneTime > 0.5 then
			sceneTime = Config.SceneTime
		end
	elseif state == "travel" then
		if travelTime > 0.7 then
			travelTime = Travel.time
		end
	elseif state == "parade" then
		if paradeTime > 0.7 and paradePlan then
			paradeTime = paradePlan.time
		end
	elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonY then
		if state == "over" then
			again()
		elseif state == "drive" then
			retryRoute()
		end
	elseif state == "ready" then
		-- Время идёт только после нажатия газа.
		if input.UserInputType == Enum.UserInputType.Touch or gas() or Pad.isGas(input) then
			state = "drive"
		elseif input.KeyCode == Enum.KeyCode.DPadUp and not Race.active then
			UiPets.show()
		end
	elseif state == "over" and overTime > 1.5 and input.UserInputType == Enum.UserInputType.Touch then
		again()
	end

	if input.KeyCode == Enum.KeyCode.ButtonX and state == "drive" then
		-- На геймпаде рывок одной кнопкой: это те же два нажатия W.
		body.dashTap = nil
		Driving.pressDash(body, os.clock())
		if Driving.pressDash(body, os.clock()) then
			Effects.burst(world, Vector3.new(body.x + math.sin(body.yaw) * 2, 0.45, body.z + math.cos(body.yaw) * 2), dashDust, 6)
		end
	end
	if input.KeyCode == Enum.KeyCode.W and not wHeld then
		wHeld = true
		local braking = UserInputService:IsKeyDown(Enum.KeyCode.S)
			or UserInputService:IsKeyDown(Enum.KeyCode.Down)
		if state == "drive" and not braking and Driving.pressDash(body, os.clock()) then
			local behind = Vector3.new(body.x + math.sin(body.yaw) * 2, 0.45, body.z + math.cos(body.yaw) * 2)
			Effects.burst(world, behind, dashDust, 6)
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	touches[input] = nil
	if input.KeyCode == Enum.KeyCode.W then
		wHeld = false
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	wHeld = false
	table.clear(touches) -- свернули игру с пальцем на экране: иначе машина поворачивала бы сама
	body.dashTap = nil
	body.dashRemaining = 0
end)

Ui.retry:Connect(function()
	if state == "drive" then
		retryRoute()
	end
end)

-- Столкновение: машина дымится и с каждым ударом едет медленнее, после пятого взрывается.
local function crash()
	if Items.active(effects, "shield", clock) then
		return
	end
	crashedAt = crashedAt or clock
	if clock < nextCrash then
		return
	end
	nextCrash = clock + Config.CrashCooldown
	crashes += 1
	table.insert(crashTimes, clock)
	legCrashes += 1
	body.crashes = crashes
	player:SetAttribute("Crashes", crashes)
	Tricks.crash(tricks)
	Silly.crash(world, Vector3.new(body.x, 1.5, body.z), crashes >= Config.MaxCrashes)
	if crashes < Config.MaxCrashes then
		Silly.dizzy(world, os.clock())
	else
		Silly.stop()
	end
	if crashes >= Config.MaxCrashes then
		state = "boom"
		player.Parent = nil
		Effects.boom(world, Vector3.new(body.x, 2, body.z), Theme.Robot)
		Sounds.boom()
	end
end

-- Эхо едет по записи, а доехав, крутится на месте и радуется.
local function moveEcho(echo: Echo): (number, number, number, boolean)
	local x, z, yaw = Twist.sample(Level.twist, echo.frames, clock)
	local parked = not Recording.active(echo.frames, clock)
	echo.joy.Enabled = parked
	echo.smoke.Enabled = echo.crashedAt ~= nil and clock >= echo.crashedAt
	if parked then
		local t = clock - echo.frames[#echo.frames].t
		yaw += t * Config.CheerSpin
		local up, pitch, roll = Cheers.pose(echo.cheer, t)
		place(echo.robot, x, z, yaw, up, true, pitch, roll)
	else
		place(echo.robot, x, z, yaw, nil, true)
	end
	return x, z, yaw, parked
end

local flying = false -- машина над упругим кратером
local function drive(dt: number)
	clock += dt
	Level.tick(clock) -- ледокол и другие движущиеся стены
	legTime += dt
	if not Lesson.freeTime(lesson, routeIndex, Race.active) then
		battery -= dt
	end

	local mouse = mouseMode()
	local mouseTurn, mouseBrake = 0, false
	if mouse then
		mouseTurn, mouseBrake = mouseSteering()
	end
	local turn = if mouse then mouseTurn else steering()
	local left, right = false, false
	for _, side in touches do
		turn += side
		left = left or side > 0
		right = right or side < 0
	end
	local brake = mouseBrake or (left and right)
		or UserInputService:IsKeyDown(Enum.KeyCode.S)
		or UserInputService:IsKeyDown(Enum.KeyCode.Down)
		or Pad.brake()
	turn, brake = Items.controls(effects, clock, turn, brake)
	body.power = Items.power(effects, clock)
	if Driving.step(body, turn, brake, dt, not usesTouch and not mouse and not gas()) then
		-- Куски стены летят от носа робота.
		Effects.burst(world, Vector3.new(body.x - math.sin(body.yaw) * 3, 2, body.z - math.cos(body.yaw) * 3), Theme.Wall, 10)
		Sounds.crash()
		crash()
	end

	for _, echo in echoes do
		-- Эхо всегда твёрдое. Доехавшее тоже, но удар об него не считается.
		local ex, ez, eyaw, parked = moveEcho(echo)
		local hitEcho = not Items.active(effects, "phantom", clock) and Driving.hitEcho(body, ex, ez, eyaw)
		if hitEcho then
			body.dashRemaining = 0
		end
		if hitEcho and not parked and not Items.active(effects, "shield", clock) and clock >= echo.hitUntil then
			Sounds.hit() -- секунд удар не стоит: машина мнётся, а после пятого взрывается
			echo.hitUntil = clock + Config.HitCooldown
			hitUntil = echo.hitUntil
			Silly.grumble(echo.robot)
			crash()
		end
		-- Доехавшее эхо стоит на месте, рядом с ним трюк не считаем.
		if not parked and state == "drive" and not Race.active then
			local trick = Tricks.step(tricks, echo, body, body.speed, { x = ex, z = ez, yaw = eyaw }, hitEcho, clock)
			if trick then
				UiTricks.show(trick)
				player:SetAttribute("Tricks", tricks.count)
				Sounds.trick(trick.combo)
				lesson.done.trick = true -- уже умеет
			end
		end
	end
	local x, z = body.x, body.z
	local flies = Level.floating(x, z)
	if flies ~= flying then
		flying = flies
		Sounds.hop(flies)
	end
	local cell = Level.routes[routeIndex]
	if not taken[routeIndex] and math.sqrt((cell.cx - x) ^ 2 + (cell.cz - z) ^ 2) < Config.CellRadius then
		taken[routeIndex] = true
		cellModels[routeIndex].Parent = nil
		Effects.pop(world, Vector3.new(cell.cx, 0.5, cell.cz), Theme.Cell.Color)
		battery += Config.CellBonus
		Ui.addSeconds(Config.CellBonus)
		Sounds.pickup()
	end
	local picked = Items.pick(items, effects, x, z, clock)
	if picked and Items.KINDS[picked.kind].good then
		Sounds.pickup()
	end
	place(player, x, z, body.yaw)

	if clock >= nextSample then
		Recording.add(frames, clock, x, z, body.yaw)
		nextSample = clock + Config.SampleRate
	end

	local route = Level.routes[routeIndex]
	if state == "boom" then
		return
	elseif battery <= 0 then
		lose()
	elseif math.sqrt((route.gx - x) ^ 2 + (route.gz - z) ^ 2) < Config.GoalRadius then
		Recording.add(frames, clock + 0.001, x, z, body.yaw)
		state = "cheer"
		Doorstep.deliver(Vector3.new(x, 0, z))
		Checkpoint.delivered()
		player:SetAttribute("Empty", true)
		if not Race.active then
			UiReceipt.expect(route.name, tricks.count, legCrashes)
		end
		Race.delivered(routeIndex)
		if not Race.active and Level.twist == nil then
			FriendGhost.delivered(routeIndex, frames, player)
		end
		Lesson.delivered(lesson)
		shiftTricks += tricks.count
		PetData.trip(Level.id, routeIndex, { tricks = tricks.points, count = tricks.count, time = if Race.active then nil else legTime, crashes = legCrashes, twist = Level.twist ~= nil }) -- монеты и звёзды считает сервер
		tripCrashes = legCrashes
		shiftTime += legTime
		shiftCrashes += legCrashes
		legTime, legCrashes = 0, 0
	end
end

-- Где машина этой поездки стоит в параде прямо сейчас: в «Смене дня» эхо едут не по записи.
local function tripAt(index: number): (number, number, number)
	local x, z, yaw
	if echoes[index] then
		x, z, yaw = Twist.sample(Level.twist, paradeTrips[index].frames, clock)
	else
		x, z, yaw = Recording.sample(paradeTrips[index].frames, clock)
	end
	return x, z, yaw
end

-- Парад эхо: все поездки смены едут одновременно и быстро. Это награда за пройденную смену.
local function startParade()
	paradeTrips = {}
	local bumps = 0
	for _, echo in echoes do
		table.insert(paradeTrips, { frames = echo.frames, crashes = echo.crashes })
	end
	table.insert(paradeTrips, { frames = frames, crashes = crashTimes })
	for _, trip in paradeTrips do
		bumps += #trip.crashes
	end
	paradePlan = Parade.plan(paradeTrips)
	paradeTime, paradeShot, clock, hitUntil = 0, 0, 0, 0
	effects = {}
	Silly.stop()
	ItemsView.show(world, {})
	Doorstep.hide()
	UiParade.show(#paradeTrips, bumps, shiftTricks)
	UiPhoto.offer(true)
	state = "parade"
end

-- Фоторежим: снимаем того, кого показывал парад, а на общем плане свою машину.
UiPhoto.onOpen = function()
	if state ~= "parade" then
		return
	end
	photoCar = Parade.shot(paradePlan :: Parade.Plan, paradeTime).trip or #paradeTrips
	local _, _, yaw = tripAt(photoCar)
	UiParade.pause(true)
	UiPhoto.open(Level.badge, #paradeTrips, photoCar, yaw)
	state = "photo"
end
UiPhoto.onDone = function()
	if state == "photo" then
		UiParade.pause(false)
		UiPhoto.offer(true)
		state = "parade"
	end
end

-- Время стоит. Выбранная машина встаёт в позу.
local function photo()
	local view = UiPhoto.view :: Photo.View
	for _, echo in echoes do
		moveEcho(echo)
	end
	place(player, body.x, body.z, body.yaw)
	local x, z, yaw = tripAt(view.car)
	if view.car ~= photoCar then
		photoCar = view.car
		view.turn = Photo.front(yaw)
	end
	local pose = Photo.poses[view.pose]
	local echo = echoes[view.car]
	place(if echo then echo.robot else player, x, z, yaw + pose.spin, pose.up, echo ~= nil, pose.pitch, pose.roll)
end

local function parade(dt: number)
	local plan = paradePlan :: Parade.Plan
	local before = clock
	paradeTime = math.min(paradeTime + dt, plan.time)
	clock = Parade.clock(plan, paradeTime)
	Level.tick(clock) -- ледокол плывёт так же, как в поездках
	for _, echo in echoes do
		moveEcho(echo)
	end
	local x, z, yaw = Recording.sample(frames, clock)
	body.x, body.z, body.yaw = x, z, yaw
	place(player, x, z, yaw)
	if paradeTime < plan.time then
		for _, index in Parade.crashed(paradeTrips, before, clock) do
			local cx, cz = tripAt(index)
			Silly.crash(world, Vector3.new(cx, 1.5, cz), false)
			Sounds.bump()
		end
		return
	end
	-- Дальше cheer: все стоят у своих точек и радуются.
	clock = plan.length
	cheerTime = Config.CheerTime
	UiParade.hide()
	UiPhoto.hide()
	state = "over"
end

-- Все посылки развезены: в конце каждой карты ждёт свой босс, после него парад.
local function startBoss(done: () -> ())
	local robots = {}
	for _, echo in echoes do
		echo.robot.Parent = world
		table.insert(robots, echo.robot)
	end
	effects = {}
	Silly.stop()
	ItemsView.show(world, {})
	Doorstep.hide()
	cellModels[routeIndex].Parent = nil
	goal.Position = Vector3.new(goal.Position.X, -20, goal.Position.Z) -- то же место, но под землёй: по нему узнают, кто за рулём
	state = "boss"
	BossMode.start({ world = world, player = player, robots = robots, place = place, ride = body.ride, x = body.x, z = body.z, done = done })
end

-- Только в Studio: клавиша B сразу начинает битву с боссом этой карты, потом поездка идёт заново.
if RunService:IsStudio() then
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or stopped or input.KeyCode ~= Enum.KeyCode.B or (state ~= "ready" and state ~= "drive") then
			return
		end
		if not (Race.active or Continue.busy or UiPets.open or UiInvite.open) then
			startBoss(startRoute)
		end
	end)
end

-- Следующая поездка или конец смены. Законченная поездка становится эхом.
local function nextTrip()
	UiPets.endTry() -- примерка была на одну поездку
	if routeIndex == #Level.routes then
		finished = true
		if Race.active or raced then
			state = "over"
		else
			startBoss(startParade)
		end
		return
	end
	local robot = makeRobot(true)
	table.insert(echoes, { frames = frames, robot = robot, joy = Effects.joy(robot), smoke = Effects.smoke(robot), cheer = Cheers.of(Level.rider(routeIndex)), crashedAt = crashedAt, crashes = crashTimes, hitUntil = 0 })
	routeIndex += 1
	startRoute()
end

-- Игрок доехал: крутится и радуется, остальные эхо доезжают. Потом следующая поездка.
local function cheer(dt: number)
	clock += dt
	Level.tick(clock) -- поезд, лава и прыжки не замирают
	cheerTime += dt
	-- У купленной машины свой танец, без неё танцует персонаж.
	local skin = Players.LocalPlayer:GetAttribute("TrySkin") or Players.LocalPlayer:GetAttribute("Skin") or ""
	local up, pitch, roll = Cheers.pose(Cheers.of(if skin ~= "" then skin else Level.rider(routeIndex)), cheerTime)
	place(player, body.x, body.z, body.yaw + cheerTime * Config.CheerSpin, up, false, pitch, roll)
	for _, echo in echoes do
		moveEcho(echo)
	end
	if state == "cheer" and cheerTime >= Config.CheerTime then
		if Race.active then
			nextTrip() -- в гонке без сцен
			return
		elseif routeIndex < #Level.routes then
			if cheerTime >= Config.TripPause then
				nextTrip() -- короткая пауза с фразой, сцена будет одна, в конце
			end
			return
		end
		state = "scene"
		sceneTime, zoom = 0, 0
		workspace.CurrentCamera.FieldOfView = FOV
		scenes += 1
		local met = PetData.view and PetData.view.friends and PetData.view.friends[Level.routes[routeIndex].id] -- сколько посылок уже привёз этому персонажу
		Cutscene.show(routeIndex, Remarks.pick({ crashes = tripCrashes, tricks = tricks.count, pet = (Players.LocalPlayer:GetAttribute("Pets") or "") ~= "", friend = Friends.level(met), grew = Friends.grew(met) }, scenes))
	end
end

-- Взрыв: эхо едут дальше, потом поездка начинается заново.
local function boom(dt: number)
	clock += dt
	Level.tick(clock) -- поезд, лава и прыжки не замирают
	boomTime += dt
	for _, echo in echoes do
		moveEcho(echo)
	end
	if boomTime >= Config.BoomTime then
		retryRoute()
	end
end

-- Сцена с персонажем. После неё следующая поездка или конец смены.
local function scene(dt: number)
	sceneTime += dt
	if sceneTime < Config.SceneTime then
		Cutscene.update(sceneTime)
		return
	end
	Cutscene.hide()
	nextTrip()
end

-- Дорога на следующую карту. Новую карту строим, пока экран тёмный.
local function travel(dt: number)
	travelTime += dt
	if travelTo and travelTime >= Travel.switchAt then
		Doorstep.hide()
		buildLevel(travelTo)
		routeIndex = 1 -- у новой карты поездок может быть меньше: с 12-й в «Луна-парке» на «Док 7», где их 8
		travelTo = nil
	end
	if travelTime < Travel.time then
		Travel.update(travelTime)
		return
	end
	Travel.hide()
	restartShift()
end

-- Экран телефона маленький: лёжа камера ближе, чтобы машины были крупнее. Стоймя экран узкий, там всё как на компьютере.
local function near(phoneScale: number): number
	local size = workspace.CurrentCamera.ViewportSize
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and size.X > size.Y then phoneScale else 1
end
-- До старта видна вся карта, во время езды камера приближается и следует за роботом.
local function overview(): (Vector3, Vector3) -- чем больше карта, тем дальше камера
	return Vector3.new(0, 1.12, 0.55) * Level.size * near(0.8), Vector3.new(0, 0, Level.size * -0.04)
end
local FOLLOW_OFFSET = Vector3.new(0, 52, 30)
local PHONE_NEAR, PHONE_AHEAD = 0.72, 6 -- на телефоне: во сколько раз ближе камера и на сколько studs она смотрит вперёд машины
local eye, focus = overview()

local CLOSE_OFFSET = Vector3.new(0, 34, 22) -- крупный план парада

-- Камера парада: вся карта, потом по очереди самые интересные машины. План меняется сразу, как в кино.
local function paradeCamera(dt: number)
	local shot, index = Parade.shot(paradePlan :: Parade.Plan, paradeTime)
	local wantedEye, wantedFocus = overview()
	wantedEye *= 0.72 / near(0.8) -- парад и так показан крупно
	if shot.trip then
		local x, z = tripAt(shot.trip)
		wantedFocus = Vector3.new(x, 0, z)
		wantedEye = wantedFocus + CLOSE_OFFSET
	end
	local cut = index ~= paradeShot and shot.trip ~= nil
	paradeShot = index
	local k = if cut then 1 else 1 - math.exp(-Config.CameraSpeed * 1.6 * dt)
	eye = eye:Lerp(wantedEye, k)
	focus = focus:Lerp(wantedFocus, k)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(eye, focus)
end

local function photoCamera(dt: number)
	local view = UiPhoto.view :: Photo.View
	local lookX, lookY = Pad.look()
	Photo.drag(view, -lookX * dt * 600, lookY * dt * 400, 720)
	local x, z = tripAt(view.car)
	local ex, ey, ez = Photo.eye(view)
	local wanted = Vector3.new(x, Photo.FOCUS + Level.lift(x, z), z)
	local k = 1 - math.exp(-14 * dt)
	eye = eye:Lerp(wanted + Vector3.new(ex, ey, ez), k)
	focus = focus:Lerp(wanted, k)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, focus)
end

local function updateCamera(dt: number)
	if state == "photo" then
		photoCamera(dt)
		return
	end
	if state == "parade" then
		paradeCamera(dt)
		return
	end
	local wantedEye, wantedFocus = overview()
	if state == "drive" or state == "cheer" or state == "boom" then
		local close = near(PHONE_NEAR)
		local ahead = if close < 1 and state == "drive" then PHONE_AHEAD else 0
		wantedFocus = Vector3.new(body.x - math.sin(body.yaw) * ahead, 0, body.z - math.cos(body.yaw) * ahead)
		wantedEye = wantedFocus + FOLLOW_OFFSET * close
	end
	local k = 1 - math.exp(-Config.CameraSpeed * dt)
	eye = eye:Lerp(wantedEye, k)
	focus = focus:Lerp(wantedFocus, k)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(eye, focus)
	-- На рывке камера чуть отдаляется, потом плавно возвращается.
	local dashing = state == "drive" and (body.dashRemaining or 0) > 0
	zoom += ((if dashing then DASH_ZOOM else 0) - zoom) * k
	camera.FieldOfView = FOV + zoom
end

startRoute()

-- Гонка: у всех новая смена и общий старт. После неё можно ехать дальше одному.
Race.onStart = function()
	BossMode.stop()
	if state == "menu" then
		Race.exit() -- гонка началась в ту секунду, когда игрок уходил в меню
		return
	end
	UiPets.hide() -- окно питомцев закрывало бы старт
	UiPets.endTry()
	UiInvite.hide()
	UiParade.hide()
	UiPhoto.hide()
	Cutscene.hide()
	Travel.hide()
	travelTo = nil
	if Level.id ~= Race.map then
		buildLevel(Race.map) -- гонка у всех на одной карте
	end
	Level.twist = nil -- в гонке правило дня не действует
	Ui.setLevel(Level.badge)
	restartShift()
	raced = true
	state = "grid"
end
Race.onEnd = function()
	if state ~= "over" then
		state = "over" -- время гонки вышло
	end
end
-- Смена пройдена: новая карта и новая смена.
local function canGoNext(): boolean
	return state == "over" and finished and not raced and not Race.active
end
UiNext.pressed:Connect(function()
	if canGoNext() then
		local id, name = Level.next()
		local crew = {}
		for _, route in Level.peopleOf(Level.id) do
			table.insert(crew, route.id)
		end
		state, travelTime, travelTo = "travel", 0, id
		Travel.show(Level.id, id, name, crew)
	end
end)
-- Все игроки сервера вместе довезли общую посылку: праздник вокруг машины.
PetData.changed:Connect(function(extra)
	if extra.big and extra.big.party then
		Party.start(Vector3.new(body.x, 0, body.z))
	end
end)
-- Раунд продолжается с той же поездки, эхо остаются.
Continue.onUse = function()
	canContinue = false
	battery = Config.ContinueBattery
	continued = true
	startRoute()
end
if Ui.wantsRace then
	Race.join()
end

-- Кнопка «В меню»: смена бросается, меню открывается поверх игры, выбор запускает новую смену.
local function toMenu()
	if state == "menu" or Continue.busy or UiPets.open then
		return
	end
	BossMode.stop()
	Race.leave()
	UiPets.endTry()
	UiInvite.hide()
	UiReceipt.hide()
	world:SetAttribute("Menu", true) -- музыка меню
	buildLevel("dock") -- свет и карта как при входе в игру
	restartShift()
	raced = false
	state = "menu"
	local opened = os.clock()
	Ui.menu()
	twist = if Ui.twist then select(2, Twist.pick(Ui.twist, Level.ids)) else nil
	if Ui.level == "chase" then
		-- «Облаве» нужна пустая сцена: обычная смена останавливается совсем.
		stopped = true
		Race.onStart, Race.onEnd, Continue.onUse = nil, nil, nil
		task.wait(math.max(opened + 1.5 - os.clock(), 0)) -- свет «Дока» ещё меняется
		for _, name in { "MapHaze", "MapBloom", "MapTone" } do
			local look = game:GetService("Lighting"):FindFirstChild(name)
			if look then
				look:Destroy()
			end
		end
		world.Parent = nil
		require(script.Parent:WaitForChild("ChaseMode")).run()
		return
	end
	if Ui.level ~= "dock" then
		buildLevel(Ui.level)
	end
	if twist then
		Level.twist = twist.id
		Ui.setLevel("СМЕНА ДНЯ")
	end
	world:SetAttribute("Menu", nil)
	lesson.active = lesson.active and Ui.level == "dock"
	eye, focus = overview()
	restartShift()
	if Ui.wantsRace then
		Race.join()
	end
end
Ui.leave:Connect(toMenu)

RunService.RenderStepped:Connect(function(dt)
	if stopped then
		return
	end
	-- Открыто окно питомцев: игра ждёт, камерой управляет оно. В гонке кнопки питомцев нет.
	UiPets.update(not Race.active and (state == "over" or state == "ready"))
	if UiPets.open then
		if Race.active then
			UiPets.hide() -- гонка началась, пока открывался сундук: окно уйдёт, как только он откроется
			if not UiPets.open then
				world:SetAttribute("Relight", os.clock()) -- комната сундука вернула свет прошлой карты: MapLight.luau ставит нужный
			end
		end
		return
	end
	-- Две посылки доставлены: зовём открыть бесплатный сундук.
	if Lesson.invites(lesson, PetData.view, routeIndex, state, Race.active) then
		lesson.done.invite = true
		UiInvite.show(Pets.chests[1].id)
	end
	if state == "grid" and Race.wait() <= 0 then
		state = "ready"
	end
	-- В гонке время идёт сразу, иначе один стоящий игрок задержит всех.
	if state == "ready" and (Race.active or (mouseMode() and not UiInvite.open)) then
		state = "drive"
	end
	if state == "drive" then
		local left = math.min(dt, 0.1)
		while left > 0 and state == "drive" do
			local step = math.min(left, Config.MaxStep)
			drive(step)
			left -= step
		end
	end
	if state == "scene" then
		scene(dt)
	elseif state == "travel" then
		travel(dt)
	elseif state == "boom" then
		boom(dt)
	elseif state == "boss" then
		BossMode.update(dt)
	elseif state == "parade" then
		parade(dt)
	elseif state == "photo" then
		photo()
	end
	local won = state == "cheer" or (state == "over" and finished)
	if won then
		cheer(dt)
	end
	joy.Enabled = (won and state ~= "ready") or ((state == "parade" or state == "photo") and not Recording.active(frames, clock))
	smoke.Enabled = crashedAt ~= nil and ((state ~= "parade" and state ~= "photo") or clock >= crashedAt)
	smoke.Rate = 15 + crashes * 12 -- чем больше ударов, тем гуще дым
	if state ~= "scene" and state ~= "travel" and state ~= "boss" then
		updateCamera(dt)
	end
	ItemsView.update(player, effects, clock)
	Silly.update(player.CFrame, os.clock())
	Doorstep.update(dt, focus, state == "cheer")
	FriendGhost.update(routeIndex, clock, body.x, body.z, state == "drive" and not Race.active)
	Checkpoint.update(Vector3.new(body.x, 0, body.z), state == "ready" or state == "drive" or state == "grid", if state == "drive" then 24 else 300)
	Continue.update(state == "over" and canContinue)
	local _, nextName = Level.next()
	UiNext.update(canGoNext(), nextName)
	overTime = if state == "over" then overTime + dt else 0
	UiStars.update(canGoNext())
	player.Color = if clock < hitUntil then Theme.HitColor else Theme.Robot.Color

	local route = Level.routes[routeIndex]
	local hint = if UiInvite.open then nil else Lesson.update(lesson, {
		state = state, route = routeIndex, race = Race.active, touch = usesTouch,
		turning = steering() ~= 0 or next(touches) ~= nil or (mouseMode() and math.abs(select(1, mouseSteering())) > 0.1), dashing = (body.dashRemaining or 0) > 0, hit = clock < hitUntil,
	}, dt)
	UiHint.update(hint, usesTouch, os.clock(), Pad.using, mouseMode())
	local surface = Level.terrainAt(body.x, body.z)
	Ui.update({
		surface = surface,
		state = state,
		battery = battery,
		routeIndex = routeIndex,
		routeCount = #Level.routes,
		name = route.name,
		said = if state == "cheer" and not Race.active then route.after else nil,
		line = if twist and Level.twist and routeIndex == 1 and state == "ready" then twist.hint else route.line,
		crashes = crashes,
		size = if body.ride then body.ride.size else 1,
		race = Race.active,
		hint = hint ~= nil,
		mouse = mouseMode(),
		shift = if Race.active or raced or continued then nil else { map = Level.id, time = shiftTime + legTime, crashes = shiftCrashes + legCrashes },
	})
	if PostcardView.update(dt, body.x, body.z, state == "drive" and not Race.active) then
		Sounds.pickup()
	end
	PostcardView.read(state == "ready" and not UiInvite.open and not Race.active, state == "drive")
	Race.update(dt, body.x, body.z, body.yaw, crashes, state)
end)
