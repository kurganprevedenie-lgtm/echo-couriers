-- Игровой цикл прототипа: едем, записываем поездку, прошлые поездки едут рядом.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))

local world = Instance.new("Folder")
world.Name = "EchoCouriersWorld"
world.Parent = workspace

local function part(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Position = position
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = world
	return p
end

part("Floor", Vector3.new(Level.size, 1, Level.size), Vector3.new(0, -0.5, 0), Color3.fromRGB(43, 52, 74))
for _, wall in Level.walls do
	part("Wall", Vector3.new(wall.w, 6, wall.d), Vector3.new(wall.x, 3, wall.z), Color3.fromRGB(96, 116, 150))
end
local goal = part("Goal", Vector3.new(8, 0.4, 8), Vector3.zero, Color3.fromRGB(90, 230, 150))
goal.Material = Enum.Material.Neon

local function makeRobot(color: Color3, transparency: number): Part
	local body = part("Robot", Vector3.new(3, 2.5, 4), Vector3.zero, color)
	body.Transparency = transparency
	local eye = part("Eye", Vector3.new(2, 0.6, 0.3), Vector3.new(0, 0.4, -2.1), Color3.fromRGB(150, 240, 255))
	eye.Material = Enum.Material.Neon
	eye.Transparency = transparency
	eye.Anchored = false
	eye.Massless = true
	local weld = Instance.new("Weld")
	weld.Part0 = body
	weld.Part1 = eye
	weld.C0 = CFrame.new(0, 0.4, -2.1)
	weld.Parent = eye
	eye.Parent = body
	return body
end

local function place(robot: Part, x: number, z: number, yaw: number)
	robot.CFrame = CFrame.new(x, 1.5, z) * CFrame.Angles(0, yaw, 0)
end

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.fromScale(0.5, 0.03)
label.Size = UDim2.new(0.9, 0, 0, 80)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextStrokeTransparency = 0.4
label.TextSize = 22
label.TextWrapped = true
label.Font = Enum.Font.GothamBold
label.Parent = gui

type Echo = { frames: { Recording.Frame }, robot: Part }
local echoes: { Echo } = {}
local player = makeRobot(Color3.fromRGB(255, 170, 60), 0)
local routeIndex, battery = 1, Config.Battery
local state = "ready" -- ready | drive | over
local x, z, yaw, clock, nextSample, hitUntil = 0, 0, 0, 0, 0, 0
local frames: { Recording.Frame } = {}

local function startRoute()
	local route = Level.routes[routeIndex]
	x, z, yaw = route.sx, route.sz, route.yaw
	clock, nextSample, hitUntil = 0, 0, 0
	frames = {}
	goal.Position = Vector3.new(route.gx, 0.2, route.gz)
	place(player, x, z, yaw)
	for _, echo in echoes do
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

-- На телефоне: палец на левой половине экрана поворачивает влево, на правой вправо.
local touches: { [InputObject]: number } = {}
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
		state = "drive"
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
	for _, side in touches do
		turn += side
	end
	yaw += math.clamp(turn, -1, 1) * Config.TurnSpeed * dt
	local nx = x - math.sin(yaw) * Config.Speed * dt
	local nz = z - math.cos(yaw) * Config.Speed * dt
	-- Оси проверяем отдельно, чтобы робот скользил вдоль стены.
	if not Level.blocked(nx, z, Config.Radius) then
		x = nx
	end
	if not Level.blocked(x, nz, Config.Radius) then
		z = nz
	end
	place(player, x, z, yaw)

	if clock >= nextSample then
		Recording.add(frames, clock, x, z, yaw)
		nextSample = clock + Config.SampleRate
	end

	for _, echo in echoes do
		local ex, ez, eyaw = Recording.sample(echo.frames, clock)
		place(echo.robot, ex, ez, eyaw)
		-- Доехавшее эхо больше не мешает.
		local active = clock < echo.frames[#echo.frames].t
		if active and clock >= hitUntil and math.sqrt((ex - x) ^ 2 + (ez - z) ^ 2) < Config.Radius * 2 then
			battery -= Config.HitCost
			hitUntil = clock + Config.HitCooldown
		end
	end

	local route = Level.routes[routeIndex]
	if battery <= 0 then
		battery = 0
		state = "over"
	elseif math.sqrt((route.gx - x) ^ 2 + (route.gz - z) ^ 2) < Config.GoalRadius then
		Recording.add(frames, clock + 0.001, x, z, yaw)
		table.insert(echoes, { frames = frames, robot = makeRobot(Color3.fromRGB(120, 150, 255), 0.35) })
		battery += Config.DeliveryBonus
		if routeIndex == #Level.routes then
			state = "over"
		else
			routeIndex += 1
			startRoute()
		end
	end
end

startRoute()
RunService.RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 125, 70), Vector3.new(0, 0, 5))
	if state == "drive" then
		drive(math.min(dt, 0.1))
	end
	player.Color = if clock < hitUntil then Color3.fromRGB(255, 80, 80) else Color3.fromRGB(255, 170, 60)

	local route = Level.routes[routeIndex]
	if state == "over" then
		label.Text = (if battery > 0 then "Смена закончена! Осталось заряда: " else "Батарея села. Заряд: ")
			.. math.ceil(battery) .. "\nR или касание: новая смена"
	else
		label.Text = `Заряд {math.ceil(battery)}  |  {route.name} ({routeIndex}/{#Level.routes})\n{route.line}`
			.. (if state == "ready" then "\nЛюбая клавиша: поехали. A/D: поворот, R: заново" else "")
	end
end)
