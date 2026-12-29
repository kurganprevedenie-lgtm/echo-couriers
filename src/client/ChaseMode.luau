-- Режим «Облава»: собери все посылки в огромном лабиринте и не попадись дронам.
-- Отдельный режим: обычную смену не трогает, Main только передаёт управление сюда.
local setText = require(script.Parent:WaitForChild("SetText"))
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local Config = require(Shared:WaitForChild("Config"))
local Driving = require(Shared:WaitForChild("Driving"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local ItemsView = require(script.Parent:WaitForChild("ItemsView"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb = Color3.fromRGB
local CELL, TUNNEL = Chase.CELL, Chase.TUNNEL
local PARCELS, LIVES = 30, 3
local START_DRONES, MAX_DRONES, DRONE_EVERY = 6, 16, 12
local CAMERA_OFFSET = Vector3.new(0, 66, 36)

local ChaseMode = {}

function ChaseMode.run()
	-- Езда берёт стены у Level.blocked. Обычная смена в этом режиме не запускается, поэтому подменяем.
	Level.blocked = Chase.blocked

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local normal = playerGui:FindFirstChild("EchoCouriersUi") :: ScreenGui?
	if normal then
		normal.Enabled = false
	end

	local world = Instance.new("Folder")
	world.Name = "ChaseWorld"

	local function block(size: Vector3, position: Vector3, color: Color3, material: Enum.Material, parent: Instance?): Part
		local p = Instance.new("Part")
		p.Size, p.Position, p.Color, p.Material = size, position, color, material
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Parent = parent or world
		return p
	end

	-- Пол и стены. Соседние клетки стен склеены в одну деталь.
	local floor = block(Vector3.new(Chase.SIZE, 1, Chase.SIZE), Vector3.new(0, -0.5, 0), rgb(30, 34, 52), Enum.Material.Slate)
	floor.CanCollide = true
	local runs: { { number } } = {}
	for j = 0, Chase.N - 1 do
		local from: number? = nil
		for i = 0, Chase.N do
			local wall = i < Chase.N and not Chase.open(i, j)
			if wall and not from then
				from = i
			elseif not wall and from then
				table.insert(runs, { from, i - 1, j })
				from = nil
			end
		end
	end
	for index, run in runs do
		local x1, z = Chase.world(run[1], run[3])
		local x2 = Chase.world(run[2], run[3])
		local size = Vector3.new(x2 - x1 + CELL, 5, CELL)
		local at = Vector3.new((x1 + x2) / 2, 2.5, z)
		local tint = ({ rgb(62, 74, 120), rgb(78, 64, 118), rgb(52, 90, 118) })[index % 3 + 1]
		block(size, at, tint, Enum.Material.SmoothPlastic)
		block(Vector3.new(size.X - 2, 0.3, CELL - 2), at + Vector3.new(0, 2.6, 0), tint:Lerp(rgb(120, 230, 255), 0.45), Enum.Material.SmoothPlastic)
	end

	local cells = Chase.cells()
	local rng = Random.new()
	local center = Chase.N // 2

	local function freeCell(used: { [number]: boolean }): { number }
		while true do
			local c = cells[rng:NextInteger(1, #cells)]
			local k = c[2] * Chase.N + c[1]
			if not used[k] and math.abs(c[1] - center) + math.abs(c[2] - center) > 4 then
				used[k] = true
				return c
			end
		end
	end

	-- Посылки и предметы.
	type Thing = { x: number, z: number, model: Model, kind: string, back: number, cell: { number } }
	local used: { [number]: boolean } = {}
	local parcels: { Thing } = {}
	local items: { Thing } = {}

	local function parcelModel(): Model
		local model = Instance.new("Model")
		local box = block(Vector3.new(2.2, 1.8, 2.2), Vector3.new(0, 1.6, 0), rgb(215, 160, 95), Enum.Material.Wood, model)
		block(Vector3.new(2.3, 1.9, 0.45), box.Position, rgb(255, 225, 120), Enum.Material.SmoothPlastic, model)
		block(Vector3.new(0.25, 14, 0.25), Vector3.new(0, 10, 0), rgb(255, 215, 90), Enum.Material.Neon, model).Transparency = 0.6
		model.PrimaryPart = box
		model.WorldPivot = CFrame.new()
		box.PivotOffset = box.CFrame:Inverse()
		return model
	end

	local function put(thing: Thing, c: { number })
		thing.cell = c
		thing.x, thing.z = Chase.world(c[1], c[2])
		thing.back = 0
		thing.model:PivotTo(CFrame.new(thing.x, 0, thing.z))
		thing.model.Parent = world
	end

	local function newItem(kind: string)
		local thing: Thing = { x = 0, z = 0, model = ItemsView.build(kind), kind = kind, back = 0, cell = { 0, 0 } }
		put(thing, freeCell(used))
		table.insert(items, thing)
	end

	local robot = RobotModel.new(Theme.Robot, Theme.Eye, 0)
	robot.Parent = world
	local smoke = Effects.smoke(robot)

	-- Дроны.
	local KINDS = {
		{ id = "hound", color = rgb(255, 70, 70), speed = 1, size = 1 }, -- едет прямо за тобой
		{ id = "ambush", color = rgb(255, 120, 220), speed = 1.05, size = 1 }, -- перехватывает впереди
		{ id = "guard", color = rgb(90, 235, 130), speed = 0.95, size = 1 }, -- сторожит свой квартал
		{ id = "heavy", color = rgb(255, 165, 50), speed = 0.7, size = 1.6 }, -- медленный, но широкий
	}
	local HOMES = { { 5, 5 }, { Chase.N - 6, Chase.N - 6 }, { Chase.N - 6, 5 }, { 5, Chase.N - 6 } }
	type Drone = { kind: any, model: Model, x: number, z: number, i: number, j: number, ti: number, tj: number, home: { number }, roam: any, wait: number }
	local drones: { Drone } = {}

	local function droneModel(color: Color3, size: number): Model
		local model = Instance.new("Model")
		local function add(shape: Enum.PartType, s: Vector3, at: CFrame, c: Color3, glow: boolean?): Part
			local p = block(s * size, at.Position * size, c, if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic, model)
			p.Shape = shape
			p.CFrame = CFrame.new(at.Position * size) * at.Rotation
			return p
		end
		local up = CFrame.Angles(0, 0, math.pi / 2)
		local body = add(Enum.PartType.Cylinder, Vector3.new(1.2, 4, 4), CFrame.new(0, 2, 0) * up, rgb(45, 48, 70))
		add(Enum.PartType.Cylinder, Vector3.new(0.3, 4.6, 4.6), CFrame.new(0, 2, 0) * up, color, true)
		add(Enum.PartType.Ball, Vector3.new(2.6, 2.6, 2.6), CFrame.new(0, 2.6, 0), color)
		add(Enum.PartType.Ball, Vector3.new(1, 1, 1), CFrame.new(0, 2.9, -1.1), rgb(255, 255, 255), true)
		add(Enum.PartType.Ball, Vector3.new(0.45, 0.45, 0.45), CFrame.new(0, 2.9, -1.6), rgb(20, 20, 30))
		add(Enum.PartType.Block, Vector3.new(0.2, 1.4, 0.2), CFrame.new(0, 4.3, 0), rgb(200, 205, 220))
		add(Enum.PartType.Ball, Vector3.new(0.55, 0.55, 0.55), CFrame.new(0, 5.1, 0), color, true)
		body.PivotOffset = body.CFrame:Inverse()
		model.PrimaryPart = body
		return model
	end

	local function sendHome(d: Drone, wait: number)
		d.i, d.j = d.home[1], d.home[2]
		d.ti, d.tj = d.i, d.j
		d.x, d.z = Chase.world(d.i, d.j)
		d.wait = wait
		d.model:PivotTo(CFrame.new(d.x, 0, d.z))
	end

	local function addDrone()
		local n = #drones
		local kind = KINDS[n % #KINDS + 1]
		local model = droneModel(kind.color, kind.size)
		model.Parent = world
		local d: Drone = { kind = kind, model = model, x = 0, z = 0, i = 0, j = 0, ti = 0, tj = 0, home = HOMES[n % #HOMES + 1], roam = nil, wait = 0 }
		sendHome(d, 2)
		table.insert(drones, d)
	end

	-- Эхо-охотник: повторяет твой путь с опозданием.
	local ECHO_DELAY = 8
	local echo = RobotModel.new(Theme.Echo, Theme.Eye, Theme.EchoTransparency)
	local trail: { Recording.Frame } = {}

	-- Надписи и мини-карта.
	local gui = Instance.new("ScreenGui")
	gui.Name = "ChaseHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui

	local dark: { Frame } = {} -- «темнота»: видно только середину экрана
	for _, spot in { { 0, 0, 1, 0.3 }, { 0, 0.7, 1, 0.3 }, { 0, 0.3, 0.32, 0.4 }, { 0.68, 0.3, 0.32, 0.4 } } do
		local f = Instance.new("Frame")
		f.Position, f.Size = UDim2.fromScale(spot[1], spot[2]), UDim2.fromScale(spot[3], spot[4])
		f.BackgroundColor3, f.BorderSizePixel, f.Visible = rgb(6, 4, 14), 0, false
		f.Parent = gui
		table.insert(dark, f)
	end

	local function text(y: number, size: number): TextLabel
		local l = Instance.new("TextLabel")
		l.AnchorPoint = Vector2.new(0.5, 0)
		l.Position = UDim2.new(0.5, 0, 0, y)
		l.Size = UDim2.new(0.9, 0, 0, size * 1.5)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextSize = size
		l.TextColor3 = Color3.new(1, 1, 1)
		l.TextStrokeTransparency = 0.2
		l.TextWrapped = true
		l.Parent = gui
		return l
	end
	local status, active, message = text(56, 24), text(92, 18), text(150, 26)

	local MAP = 180
	local map = Instance.new("Frame")
	map.AnchorPoint = Vector2.new(1, 1)
	map.Position = UDim2.new(1, -12, 1, -12)
	map.Size = UDim2.fromOffset(MAP, MAP)
	map.BackgroundColor3, map.BackgroundTransparency, map.BorderSizePixel = rgb(16, 20, 34), 0.15, 0
	map.Parent = gui
	local unit = MAP / Chase.N
	local function dot(size: number, color: Color3, z: number): Frame
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.fromOffset(size, size)
		f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = color, 0, z
		f.Parent = map
		return f
	end
	for _, run in runs do
		local f = dot(1, rgb(90, 105, 160), 1)
		f.AnchorPoint = Vector2.zero
		f.Position = UDim2.fromOffset(run[1] * unit, run[3] * unit)
		f.Size = UDim2.fromOffset((run[2] - run[1] + 1) * unit, unit)
	end
	local function onMap(f: Frame, x: number, z: number)
		f.Position = UDim2.fromOffset((x / CELL + Chase.N / 2) * unit, (z / CELL + Chase.N / 2) * unit)
	end
	local myDot = dot(8, Theme.Robot.Color, 5)
	local parcelDots, droneDots, itemDots = {}, {}, {}

	-- Состояние игры.
	local state = "ready" -- ready | drive | over
	local body: Driving.Body = { x = 0, z = 0, yaw = 0, speed = 0 }
	local effects: { [string]: number } = {}
	local clock, lives, collected, safe, shake = 0, LIVES, 0, 0, 0
	local note, noteUntil = "", 0

	local function has(kind: string): boolean
		return (effects[kind] or 0) > clock
	end
	local function say(words: string, seconds: number?)
		note, noteUntil = words, os.clock() + (seconds or 2)
	end

	local function respawn()
		body = { x = 0, z = 0, yaw = 0, speed = 0 }
		safe = clock + 3
		for i, d in drones do
			sendHome(d, 1 + i * 0.2)
		end
		table.clear(trail)
		echo.Parent = nil
	end

	local function restart()
		for _, list in { parcels, items } do
			for _, thing in list do
				thing.model:Destroy()
			end
			table.clear(list)
		end
		for _, d in drones do
			d.model:Destroy()
		end
		table.clear(drones)
		table.clear(used)
		table.clear(effects)
		for _ = 1, PARCELS do
			local thing: Thing = { x = 0, z = 0, model = parcelModel(), kind = "parcel", back = 0, cell = { 0, 0 } }
			put(thing, freeCell(used))
			table.insert(parcels, thing)
		end
		for n = 0, 35 do
			newItem(Chase.GOOD[n % #Chase.GOOD + 1])
		end
		for n = 0, 31 do
			newItem(Chase.BAD[n % #Chase.BAD + 1])
		end
		clock, lives, collected = 0, LIVES, 0
		for _ = 1, START_DRONES do
			addDrone()
		end
		respawn()
		state = "ready"
		say("Собери все посылки и не попадись! Жми газ (W)", 1e9)
	end

	local function take(parcel: Thing)
		parcel.back = math.huge
		parcel.model.Parent = nil
		collected += 1
		Sounds.pickup()
		if collected >= PARCELS then
			state = "over"
			say(`Победа! Все посылки за {math.floor(clock)} с. R: ещё раз`, 1e9)
		end
	end

	local function use(kind: string)
		local info = Chase.ITEMS[kind]
		if not info.good and has("shield") then
			effects.shield = 0
			say("Щит спас!")
			return
		end
		say(info.name)
		if info.good then
			Sounds.pickup()
		else
			Sounds.crash()
		end
		if info.time > 0 then
			effects[kind] = clock + info.time
		elseif kind == "life" then
			lives = math.min(lives + 1, 5)
		elseif kind == "wave" then
			for _, d in drones do
				if (d.x - body.x) ^ 2 + (d.z - body.z) ^ 2 < 90 ^ 2 then
					sendHome(d, 3)
				end
			end
		elseif kind == "portal" then
			local c = cells[rng:NextInteger(1, #cells)]
			body.x, body.z = Chase.world(c[1], c[2])
			body.speed = 0
			safe = clock + 1.5
		elseif kind == "thief" then
			local lost = 0
			for _, parcel in parcels do
				if lost < 3 and parcel.back == math.huge then
					lost += 1
					collected -= 1
					put(parcel, freeCell(used))
				end
			end
		end
	end

	local function caught()
		Effects.boom(world, Vector3.new(body.x, 2, body.z), Theme.Robot)
		Sounds.boom()
		lives -= 1
		shake = 0.6
		if lives <= 0 then
			state = "over"
			say(`Поймали! Собрано {collected} из {PARCELS}. R: ещё раз`, 1e9)
		else
			respawn()
			say("Поймали! Осталось жизней: " .. lives)
		end
	end

	-- Один шаг дронов.
	local fields: { [string]: any } = {}
	local nextFields = 0
	local function moveDrones(dt: number)
		local pi, pj = Chase.cell(body.x, body.z)
		if clock >= nextFields then
			nextFields = clock + 0.25
			fields.player = Chase.field(pi % Chase.N, pj)
			-- Засадник целит на три клетки вперёд по ходу робота.
			local ai, aj = pi, pj
			for n = 3, 1, -1 do
				local i, j = Chase.cell(body.x - math.sin(body.yaw) * CELL * n, body.z - math.cos(body.yaw) * CELL * n)
				if Chase.open(i, j) then
					ai, aj = i % Chase.N, j
					break
				end
			end
			fields.ahead = Chase.field(ai, aj)
		end
		local base = math.min(14 + #drones * 0.35, 20)
		for _, d in drones do
			if d.wait > 0 then
				d.wait -= dt
				continue
			end
			if has("freeze") then
				continue
			end
			local tx, tz = Chase.world(d.ti, d.tj)
			local dx, dz = tx - d.x, tz - d.z
			local far = math.sqrt(dx * dx + dz * dz)
			local speed = base * d.kind.speed * (if has("alarm") then 1.35 elseif has("jammer") then 0.65 else 1)
			if far > speed * dt then
				d.x += dx / far * speed * dt
				d.z += dz / far * speed * dt
				d.model:PivotTo(CFrame.new(d.x, 0.4 * math.sin(clock * 5 + d.x), d.z) * CFrame.Angles(0, math.atan2(-dx, -dz), 0))
				continue
			end
			-- Доехал до середины клетки: выбираем следующую.
			d.x, d.z, d.i, d.j = tx, tz, d.ti, d.tj
			local field, flee = fields.player, false
			if has("jammer") then
				flee = true
			elseif has("alarm") then
				field = fields.player
			elseif d.kind.id == "ambush" then
				field = if Chase.distance(fields.player, d.i, d.j) > 4 then fields.ahead else fields.player
			elseif d.kind.id == "guard" and Chase.distance(fields.player, d.i, d.j) > 8 then
				if not d.roam or Chase.distance(d.roam, d.i, d.j) == 0 then
					local c
					repeat
						c = cells[rng:NextInteger(1, #cells)]
					until math.abs(c[1] - d.home[1]) + math.abs(c[2] - d.home[2]) < 10
					d.roam = Chase.field(c[1], c[2])
				end
				field = d.roam
			end
			local best, score = nil, math.huge
			for _, to in Chase.neighbors(d.i, d.j) do
				local s = Chase.distance(field, to[1], to[2])
				s = (if flee then -s else s) + rng:NextNumber() * 0.5
				if s < score then
					best, score = to, s
				end
			end
			if best then
				d.ti, d.tj = best[1], best[2]
				-- Туннель: переезжаем на другой край карты.
				if math.abs(d.ti - d.i) > 1 then
					d.x = Chase.world(d.ti, d.tj)
				end
			end
		end
	end

	local touches: { [InputObject]: number } = {}
	local usesTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local function gas(): boolean
		return UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			usesTouch = true
			touches[input] = if input.Position.X < workspace.CurrentCamera.ViewportSize.X / 2 then 1 else -1
		elseif input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if state == "over" and (input.KeyCode == Enum.KeyCode.R or input.UserInputType == Enum.UserInputType.Touch) then
			restart()
		elseif state == "ready" and (usesTouch or gas()) then
			state = "drive"
			say("Беги!", 2)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		touches[input] = nil
	end)

	local function step(dt: number)
		clock += dt
		local turn = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
			turn += 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
			turn -= 1
		end
		local left, right = false, false
		for _, side in touches do
			turn += side
			left = left or side > 0
			right = right or side < 0
		end
		local brake = (left and right) or UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)

		turn = math.clamp(turn, -1, 1)
		if has("glitch") then
			turn = -turn
		end
		if has("oil") then
			turn *= 0.35
			brake = false
		end
		body.power = 0.85 * (if has("turbo") then 1.45 else 1) * (if has("slime") then 0.5 else 1)
		if has("anchor") then
			body.speed = 0
		else
			Driving.step(body, turn, brake, dt, not usesTouch and not gas())
		end
		local half = Chase.SIZE / 2
		if body.x > half then
			body.x -= Chase.SIZE
		elseif body.x < -half then
			body.x += Chase.SIZE
		end

		for _, parcel in parcels do
			if parcel.back == 0 then
				local reach = if has("magnet") then 34 else 5
				if (parcel.x - body.x) ^ 2 + (parcel.z - body.z) ^ 2 < reach ^ 2 then
					take(parcel)
				end
			end
		end
		for _, item in items do
			if item.back == 0 and (item.x - body.x) ^ 2 + (item.z - body.z) ^ 2 < 3.5 ^ 2 then
				item.back = clock + 25
				item.model.Parent = nil
				use(item.kind)
			elseif item.back > 0 and clock >= item.back then
				put(item, freeCell(used))
			end
		end

		while #drones < math.min(START_DRONES + math.floor(clock / DRONE_EVERY), MAX_DRONES) do
			addDrone()
		end
		moveDrones(dt)

		Recording.add(trail, clock, body.x, body.z, body.yaw)
		local hunted = state == "drive" and clock >= safe and not has("phantom")
		if clock - trail[1].t > ECHO_DELAY then
			local x, z, yaw = Recording.sample(trail, clock - ECHO_DELAY)
			echo.Parent = world
			echo.CFrame = CFrame.new(x, 1.5, z) * CFrame.Angles(0, yaw, 0)
			if hunted and not has("freeze") and not has("jammer") and (x - body.x) ^ 2 + (z - body.z) ^ 2 < 3.6 ^ 2 then
				hunted = false
				if has("shield") then
					effects.shield, safe = 0, clock + 2
					say("Щит спас от эха!")
				else
					caught()
				end
			end
		end
		for _, d in drones do
			local reach = 2.4 + 1.6 * d.kind.size
			if state == "drive" and d.wait <= 0 and (d.x - body.x) ^ 2 + (d.z - body.z) ^ 2 < reach ^ 2 then
				if has("jammer") then
					Effects.boom(world, Vector3.new(d.x, 2, d.z), { Color = d.kind.color, Material = Enum.Material.Neon })
					sendHome(d, 6)
				elseif has("shield") then
					effects.shield = 0
					sendHome(d, 3)
					say("Щит спас!")
				elseif hunted and not has("freeze") then
					caught()
					break
				end
			end
		end
	end

	Lighting.ClockTime = 0
	Lighting.Brightness = 2
	Lighting.Ambient = rgb(120, 125, 165)
	Lighting.OutdoorAmbient = rgb(120, 125, 165)

	world.Parent = workspace
	restart()

	-- Камера всегда у робота: вид всей карты Roblox издалека прорисовывает не целиком, для этого есть мини-карта.
	local eye, focus = CAMERA_OFFSET, Vector3.zero
	RunService.RenderStepped:Connect(function(dt)
		if state == "drive" then
			local left = math.min(dt, 0.1)
			while left > 0 and state == "drive" do
				local s = math.min(left, Config.MaxStep)
				step(s)
				left -= s
			end
		end
		robot.CFrame = CFrame.new(body.x, 1.5, body.z) * CFrame.Angles(0, body.yaw, 0)
		robot.Transparency = if has("phantom") or (state == "drive" and clock < safe) then 0.5 else 0
		smoke.Enabled = has("slime")

		local wantedFocus = Vector3.new(body.x, 0, body.z)
		local wantedEye = wantedFocus + CAMERA_OFFSET
		local k = 1 - math.exp(-Config.CameraSpeed * dt)
		-- После туннеля и портала камера прыгает сразу, а не летит через всю карту.
		if (wantedFocus - focus).Magnitude > 120 and state == "drive" then
			k = 1
		end
		eye, focus = eye:Lerp(wantedEye, k), focus:Lerp(wantedFocus, k)
		shake = math.max(shake - dt, 0)
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(eye + Vector3.new(rng:NextNumber(-shake, shake), 0, rng:NextNumber(-shake, shake)), focus)

		for _, list in { parcels, items } do
			for _, thing in list do
				if thing.back == 0 and (thing.x - focus.X) ^ 2 + (thing.z - focus.Z) ^ 2 < 130 ^ 2 then
					thing.model:PivotTo(CFrame.new(thing.x, 0.35 * math.sin(os.clock() * 3 + thing.x), thing.z) * CFrame.Angles(0, os.clock() * 1.4, 0))
				end
			end
		end

		setText(status, `Посылки {collected}/{PARCELS}   Жизни {string.rep("♥", lives)}   Дроны {#drones}`)
		local words = {}
		for kind, info in Chase.ITEMS do
			if has(kind) then
				table.insert(words, `{info.name} {math.ceil(effects[kind] - clock)}`)
			end
		end
		setText(active, table.concat(words, " · "))
		setText(message, if os.clock() < noteUntil then note else "")
		for _, f in dark do
			f.Visible = has("fog")
		end

		onMap(myDot, body.x, body.z)
		map.Visible = not has("fog")
		for i, parcel in parcels do
			parcelDots[i] = parcelDots[i] or dot(4, rgb(255, 215, 90), 3)
			parcelDots[i].Visible = parcel.back == 0
			onMap(parcelDots[i], parcel.x, parcel.z)
		end
		for i, item in items do
			itemDots[i] = itemDots[i] or dot(3, if Chase.ITEMS[item.kind].good then rgb(90, 255, 150) else rgb(255, 90, 90), 2)
			itemDots[i].Visible = item.back == 0 and has("radar")
			onMap(itemDots[i], item.x, item.z)
		end
		for i = 1, math.max(#drones, #droneDots) do
			local d = drones[i]
			droneDots[i] = droneDots[i] or dot(6, Color3.new(1, 1, 1), 4)
			droneDots[i].Visible = d ~= nil
			if d then
				droneDots[i].BackgroundColor3 = d.kind.color
				onMap(droneDots[i], d.x, d.z)
			end
		end
	end)
end

return ChaseMode
