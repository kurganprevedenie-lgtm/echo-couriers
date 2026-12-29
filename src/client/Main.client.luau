-- Игровой цикл прототипа: едем, записываем поездку, прошлые поездки едут рядом.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Driving = require(Shared:WaitForChild("Driving"))
local GoalArrow = require(Shared:WaitForChild("GoalArrow"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local Ui = require(script.Parent:WaitForChild("Ui"))

type Look = { Color: Color3, Material: Enum.Material }

local world = Instance.new("Folder")
world.Name = "EchoCouriersWorld"
world.Parent = workspace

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

part("Floor", Vector3.new(Level.size, 1, Level.size), Vector3.new(0, -0.5, 0), Theme.Floor)
for _, wall in Level.walls do
	part("Wall", Vector3.new(wall.w, 6, wall.d), Vector3.new(wall.x, 3, wall.z), Theme.Wall)
end
local goal = part("Goal", Vector3.new(8, 0.4, 8), Vector3.zero, Theme.Goal)

local function makeRobot(look: Look, transparency: number): Part
	local robot = RobotModel.new(look, Theme.Eye, transparency)
	robot.Parent = world
	return robot
end

local function place(robot: Part, x: number, z: number, yaw: number)
	robot.CFrame = CFrame.new(x, 1.5, z) * CFrame.Angles(0, yaw, 0)
end

type Echo = { frames: { Recording.Frame }, robot: Part, hitUntil: number }
local echoes: { Echo } = {}
local player = makeRobot(Theme.Robot, 0)
local arrow = GoalArrow.new(Theme.Goal)
local routeIndex, battery = 1, Config.Battery
local state = "ready" -- ready | drive | over
local body: Driving.Body = { x = 0, z = 0, yaw = 0, speed = 0 }
local clock, nextSample, hitUntil = 0, 0, 0
local frames: { Recording.Frame } = {}

local function startRoute()
	local route = Level.routes[routeIndex]
	body = { x = route.sx, z = route.sz, yaw = route.yaw, speed = 0 }
	clock, nextSample, hitUntil = 0, 0, 0
	frames = {}
	goal.Position = Vector3.new(route.gx, 0.2, route.gz)
	place(player, body.x, body.z, body.yaw)
	for _, echo in echoes do
		echo.hitUntil = 0
		echo.robot.Parent = world
		place(echo.robot, Recording.sample(echo.frames, 0))
	end
	state = "ready"
end

local function restartShift()
	for _, echo in echoes do
		echo.robot:Destroy()
	end
	echoes = {}
	routeIndex, battery = 1, Config.Battery
	startRoute()
end

local function gas(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
end

local function steering(): number
	local turn = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
		turn += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		turn -= 1
	end
	return turn
end

-- На телефоне робот едет сам: палец слева поворачивает влево, справа вправо, оба сразу тормозят.
local touches: { [InputObject]: number } = {}
local usesTouch = false
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch then
		local camera = workspace.CurrentCamera
		touches[input] = if input.Position.X < camera.ViewportSize.X / 2 then 1 else -1
	elseif input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == Enum.KeyCode.R then
		if state == "over" then
			restartShift()
		else
			startRoute() -- заряд не возвращается
		end
	elseif state == "ready" then
		-- Время идёт только после нажатия газа.
		if input.UserInputType == Enum.UserInputType.Touch or gas() then
			usesTouch = input.UserInputType == Enum.UserInputType.Touch
			state = "drive"
		end
	elseif state == "over" and input.UserInputType == Enum.UserInputType.Touch then
		restartShift()
	end
end)
UserInputService.InputEnded:Connect(function(input)
	touches[input] = nil
end)

local function drive(dt: number)
	clock += dt
	battery -= dt

	local turn = steering()
	local left, right = false, false
	for _, side in touches do
		turn += side
		left = left or side > 0
		right = right or side < 0
	end
	local brake = (left and right)
		or UserInputService:IsKeyDown(Enum.KeyCode.S)
		or UserInputService:IsKeyDown(Enum.KeyCode.Down)
	Driving.step(body, turn, brake, dt, not usesTouch and not gas())

	for _, echo in echoes do
		-- Видимое эхо всегда твёрдое, доехавшее исчезает.
		local active = Recording.active(echo.frames, clock)
		echo.robot.Parent = if active then world else nil
		if active then
			local ex, ez, eyaw = Recording.sample(echo.frames, clock)
			place(echo.robot, ex, ez, eyaw)
			if Driving.hitEcho(body, ex, ez, eyaw) and clock >= echo.hitUntil then
				battery -= Config.HitCost
				echo.hitUntil = clock + Config.HitCooldown
				hitUntil = echo.hitUntil
			end
		end
	end
	local x, z = body.x, body.z
	place(player, x, z, body.yaw)

	if clock >= nextSample then
		Recording.add(frames, clock, x, z, body.yaw)
		nextSample = clock + Config.SampleRate
	end

	local route = Level.routes[routeIndex]
	if battery <= 0 then
		battery = 0
		state = "over"
	elseif math.sqrt((route.gx - x) ^ 2 + (route.gz - z) ^ 2) < Config.GoalRadius then
		Recording.add(frames, clock + 0.001, x, z, body.yaw)
		table.insert(echoes, { frames = frames, robot = makeRobot(Theme.Echo, Theme.EchoTransparency), hitUntil = 0 })
		battery += Config.DeliveryBonus
		if routeIndex == #Level.routes then
			state = "over"
		else
			routeIndex += 1
			startRoute()
		end
	end
end

-- До старта видна вся карта, во время езды камера приближается и следует за роботом.
local OVERVIEW_EYE, OVERVIEW_FOCUS = Vector3.new(0, 1, 0.56) * Level.size, Vector3.new(0, 0, Level.size * 0.04)
local FOLLOW_OFFSET = Vector3.new(0, 52, 30)
local eye, focus = OVERVIEW_EYE, OVERVIEW_FOCUS

local function updateCamera(dt: number)
	local wantedEye, wantedFocus = OVERVIEW_EYE, OVERVIEW_FOCUS
	if state == "drive" then
		wantedFocus = Vector3.new(body.x, 0, body.z)
		wantedEye = wantedFocus + FOLLOW_OFFSET
	end
	local k = 1 - math.exp(-Config.CameraSpeed * dt)
	eye = eye:Lerp(wantedEye, k)
	focus = focus:Lerp(wantedFocus, k)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(eye, focus)
end

local function updateArrow()
	local route = Level.routes[routeIndex]
	-- Выше стен (6 studs), чтобы стрелка не пряталась внутри ящиков.
	local from = Vector3.new(body.x, 7.5, body.z)
	local to = Vector3.new(route.gx, 7.5, route.gz)
	local distance = (to - from).Magnitude
	-- Возле самой цели стрелка не нужна.
	local visible = state ~= "over" and distance > 10
	arrow.Parent = if visible then world else nil
	if visible then
		local direction = (to - from) / distance
		arrow.CFrame = CFrame.lookAt(from + direction * 6, to)
	end
end

startRoute()
RunService.RenderStepped:Connect(function(dt)
	if state == "drive" then
		local left = math.min(dt, 0.1)
		while left > 0 and state == "drive" do
			local step = math.min(left, Config.MaxStep)
			drive(step)
			left -= step
		end
	end
	updateCamera(dt)
	updateArrow()
	player.Color = if clock < hitUntil then Theme.HitColor else Theme.Robot.Color

	local route = Level.routes[routeIndex]
	Ui.update({
		state = state,
		battery = battery,
		routeIndex = routeIndex,
		routeCount = #Level.routes,
		name = route.name,
		line = route.line,
	})
end)
