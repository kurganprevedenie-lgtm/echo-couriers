-- Режим «Облава»: собирай посылки в огромном лабиринте, вози их на склад и не попадись дронам.
-- Отдельный режим: обычную смену не трогает, Main только передаёт управление сюда.
local setText = require(script.Parent:WaitForChild("SetText"))
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local Drones = require(Shared:WaitForChild("ChaseDrones"))
local Crew = require(Shared:WaitForChild("ChaseCrew"))
local Sky = require(Shared:WaitForChild("ChaseSky"))
local Places = require(Shared:WaitForChild("ChasePlaces"))
local Rules = require(Shared:WaitForChild("ChaseRules"))
local Config = require(Shared:WaitForChild("Config"))
local Driving = require(Shared:WaitForChild("Driving"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local ChaseCity = require(script.Parent:WaitForChild("ChaseCity"))
local ChaseDroneView = require(script.Parent:WaitForChild("ChaseDroneView"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local ChaseRider = require(script.Parent:WaitForChild("ChaseRider"))
local ChaseFit = require(script.Parent:WaitForChild("ChaseFit"))
local stage = require(script.Parent:WaitForChild("ChaseStage"))
local ChaseWeather = require(script.Parent:WaitForChild("ChaseWeather"))
local ChaseLife = require(script.Parent:WaitForChild("ChaseLife"))
local ChaseFx = require(script.Parent:WaitForChild("ChaseFx"))
local ChaseGadgets = require(script.Parent:WaitForChild("ChaseGadgets"))
local ChaseHud = require(script.Parent:WaitForChild("ChaseHud"))
local ChasePad = require(script.Parent:WaitForChild("ChasePad"))
local ChaseParcels = require(script.Parent:WaitForChild("ChaseParcels"))
local ChasePlacesView = require(script.Parent:WaitForChild("ChasePlacesView"))
local ChaseScreen = require(script.Parent:WaitForChild("ChaseScreen"))
local ChaseView = require(script.Parent:WaitForChild("ChaseView"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local ItemsView = require(script.Parent:WaitForChild("ItemsView"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb = Color3.fromRGB
local CELL = Chase.CELL
local PARCELS, CARRY = Chase.PARCELS, Chase.CARRY
local CAMERA_OFFSET = Vector3.new(0, 66, 36)

local ChaseMode = {}

function ChaseMode.run()
	-- Езда берёт стены у Level.blocked. Обычная смена в этом режиме не запускается, поэтому подменяем.
	local usualBlocked = Level.blocked
	Level.blocked = function(x: number, z: number, radius: number): boolean
		return Chase.blocked(x, z, radius) or Places.blocked(x, z, radius)
	end
	local connections: { RBXScriptConnection } = {}

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local normal = playerGui:FindFirstChild("EchoCouriersUi") :: ScreenGui?
	if normal then
		normal.Enabled = false
	end

	local world = Instance.new("Folder")
	world.Name = "ChaseWorld"

	local runs = Chase.runs()
	local city = ChaseCity.new(world)
	ChaseView.city(world, city.at)
	city.decorate()
	local showDelivered = ChaseView.depot(world, PARCELS)
	local showStack = ChaseParcels.stack(world, CARRY)
	local showArrow = ChaseView.arrow(world, 1, 7.5)
	local showNearest = ChaseView.arrow(world, 0.65, 5.5)

	local spots = Places.new()
	local showPlaces = ChasePlacesView.new(world)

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

	-- Свободная клетка недалеко от места: сюда рассыпается груз пойманного робота.
	local function nearCell(used: { [number]: boolean }, i: number, j: number): { number }
		local field = Chase.field(i % Chase.N, j)
		local near = {}
		for _, c in cells do
			local steps = Chase.distance(field, c[1], c[2])
			if steps >= 2 and steps <= 7 and not used[c[2] * Chase.N + c[1]] and not Chase.depot(c[1], c[2]) then
				table.insert(near, c)
			end
		end
		if #near == 0 then
			return freeCell(used)
		end
		local c = near[rng:NextInteger(1, #near)]
		used[c[2] * Chase.N + c[1]] = true
		return c
	end

	-- Посылки и предметы.
	-- broken и due нужны только посылкам, см. ChaseRules.
	type Thing = { x: number, z: number, model: Model, kind: string, back: number, cell: { number }, broken: boolean?, due: number?, double: boolean? }
	local used: { [number]: boolean } = {}
	local parcels: { Thing } = {}
	local items: { Thing } = {}

	local function put(thing: Thing, c: { number })
		used[thing.cell[2] * Chase.N + thing.cell[1]] = nil -- прежнее место снова свободно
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
	local fx = ChaseFx.new(world)
	local life = ChaseLife.new(world)
	local weather, sky = ChaseWeather.new(world), nil :: Sky.Sky?
	local rider = ChaseRider.new(world, robot)
	local crew: Crew.Driver = Crew.list[1]
	local ending: string? = nil -- win или lose, когда раунд закончен
	local showBars = ChaseHud.bars(robot)
	local gadgets = ChaseGadgets.new(world, function(kind)
		return ChaseParcels.model(kind, 0.6)
	end)

	-- Дроны: ум в ChaseDrones, вид в ChaseDroneView.
	local pack = Drones.new(function()
		return rng:NextNumber()
	end)
	local drones = pack.drones
	local showDrones = ChaseDroneView.new(world)

	-- Эхо-охотник: повторяет твой путь с опозданием.
	local ECHO_DELAY = 8
	local echo = RobotModel.new(Theme.Robot, { Color = Theme.HitColor, Material = Enum.Material.Neon }, 0, true) -- обычный робот, от своего отличается красными глазами
	local trail: { Recording.Frame } = {}

	-- Надписи и мини-карта.
	local gui = Instance.new("ScreenGui")
	gui.Name = "ChaseHud"
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- иначе карточка итогов закрывает свой текст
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
	local status, active, message = text(58, 17), text(148, 16), text(172, 26)
	-- Карточка сверху: сдано, груз, жизни.
	status.Size = UDim2.fromOffset(430, 32)
	status.BackgroundColor3, status.BackgroundTransparency = rgb(23, 30, 50), 0.12
	local rounded = Instance.new("UICorner")
	rounded.CornerRadius = UDim.new(0, 12)
	rounded.Parent = status
	active.TextColor3 = rgb(255, 225, 120)
	message.Size = UDim2.new(0.8, 0, 0, 100)
	message.TextYAlignment = Enum.TextYAlignment.Top
	local alarm = Instance.new("Frame")
	alarm.BackgroundTransparency = 1
	alarm.Parent = gui
	local alarmBars: { Frame } = {} -- пять чёрточек тревоги
	for n = 1, 5 do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.new(0.5, (n - 3) * 38, 0, 0)
		f.Size = UDim2.fromOffset(34, 8)
		f.BorderSizePixel = 0
		f.Parent = alarm
		alarmBars[n] = f
	end

	local MAP = 180
	local map = Instance.new("Frame")
	map.AnchorPoint = Vector2.new(1, 1)
	map.Position = UDim2.new(1, -12, 1, -12)
	map.Size = UDim2.fromOffset(MAP, MAP)
	map.BackgroundColor3, map.BackgroundTransparency, map.BorderSizePixel = rgb(16, 20, 34), 0.15, 0
	map.Parent = gui
	local mapCorner = Instance.new("UICorner")
	mapCorner.CornerRadius = UDim.new(0, 10)
	mapCorner.Parent = map
	local unit = MAP / Chase.N
	local function dot(size: number, color: Color3, z: number): Frame
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.fromOffset(size, size)
		f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = color, 0, z
		f.Parent = map
		return f
	end
	-- Район с двойными очками мягко светится на карте.
	local zone = dot(1, rgb(255, 206, 78), 1)
	zone.AnchorPoint, zone.Size, zone.BackgroundTransparency, zone.Visible = Vector2.zero, UDim2.fromScale(0.5, 0.5), 0.6, false
	for _, run in runs do
		local f = dot(1, ChaseView.districts[run[4]].line:Lerp(rgb(16, 20, 34), 0.45), 1)
		f.AnchorPoint = Vector2.zero
		f.Position = UDim2.fromOffset(run[1] * unit, run[3] * unit)
		f.Size = UDim2.fromOffset((run[2] - run[1] + 1) * unit, unit)
	end
	local function onMap(f: Frame, x: number, z: number)
		f.Position = UDim2.fromOffset((x / CELL + Chase.N / 2) * unit, (z / CELL + Chase.N / 2) * unit)
	end
	onMap(dot(unit * 3, rgb(255, 206, 78), 1), 0, 0) -- склад
	for _, place in Places.all do
		local mark = ChasePlacesView.MARKS[place.kind]
		if mark then
			local f = dot(10, mark[2], 2)
			onMap(f, place.x, place.z)
			local l = Instance.new("TextLabel")
			l.Size, l.BackgroundTransparency, l.ZIndex = UDim2.fromScale(1, 1), 1, 2
			l.Font, l.TextSize, l.TextColor3, l.Text = Enum.Font.GothamBlack, 9, rgb(16, 20, 34), mark[1]
			l.Parent = f
		end
	end
	local myDot = dot(8, Theme.Robot.Color, 5)
	local path = ChaseFx.path(dot, onMap)
	local parcelDots, droneDots, itemDots = {}, {}, {}

	-- Состояние игры.
	local state = "ready" -- ready | count | drive | pause | caught | over
	local countdown = 0 -- до старта, а после поимки до возвращения на склад
	local body: Driving.Body = { x = 0, z = 0, yaw = 0, speed = 0 }
	local effects: { [string]: number } = {}
	local chosen = 2 -- сложность: номер в Rules.LEVELS
	local level = Rules.LEVELS[chosen]
	local score = Rules.new()
	local clock, lives, delivered, safe, shake, lean = 0, level.lives, 0, 0, 0, 0
	local carried: { Thing } = {} -- посылки на роботе
	type Errand = { path: { { number } }, step: number, x: number, z: number, parcel: Thing, loaded: boolean }
	local errand: Errand? = nil -- куда бежит помощник
	local decoyCell: { number }? = nil
	local jump: { x: number, z: number, tx: number, tz: number, from: number }? = nil
	local pocket: string? = nil
	local bossOut = false
	local inBush = false
	local place = 0 -- район, где сейчас робот
	local note, noteUntil = "", 0

	local function has(kind: string): boolean
		return (effects[kind] or 0) > clock
	end
	local function say(words: string, seconds: number?)
		note, noteUntil = words, os.clock() + (seconds or 2)
	end

	local showScore = ChaseHud.score(gui)
	local showEvent = ChaseHud.event(gui)
	local restart: () -> ()
	local showResult = ChaseHud.result(gui, function()
		restart()
	end)

	local showLoad = ChaseScreen.slots(gui, CARRY)
	local showDanger = ChaseScreen.danger(gui)
	local showCount = ChaseScreen.count(gui)
	local function togglePause()
		if state == "drive" then
			state = "pause"
		elseif state == "pause" then
			state = "drive"
		end
	end
	local showPause = ChaseScreen.pause(gui, togglePause)
	-- Подсказка новичку, один раз.
	local function tip(key: string)
		local words = ChaseScreen.hint(Players.LocalPlayer, key, UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
		if words then
			say(words, 4)
		end
	end

	local function respawn()
		body = { x = 0, z = 0, yaw = 0, speed = 0 }
		safe = clock + 3
		for i, d in drones do
			Drones.sendHome(d, 1 + i * 0.2)
		end
		table.clear(trail)
		echo.Parent = nil
	end

	-- Сколько дронов положено сейчас: зависит от тревоги и сложности.
	local function dronesNow(): number
		return math.max(math.floor(Chase.DRONES[Chase.alert(delivered)] * level.drones + 0.5), 1)
	end

	function restart()
		for _, list in { parcels, items } do
			for _, thing in list do
				thing.model:Destroy()
			end
			table.clear(list)
		end
		pack = Drones.new(pack.roll)
		drones = pack.drones
		table.clear(used)
		spots = Places.new()
		for _, place in Places.all do -- на особых местах ничего не лежит
			used[place.j * Chase.N + place.i] = true
		end
		table.clear(effects)
		for _, kind in Rules.deal(PARCELS) do
			local thing: Thing = { x = 0, z = 0, model = ChaseParcels.model(kind, 1, true), kind = kind, back = 0, cell = { 0, 0 } }
			put(thing, freeCell(used))
			table.insert(parcels, thing)
		end
		for n = 0, 35 do
			newItem(Chase.GOOD[n % #Chase.GOOD + 1])
		end
		for n = 0, 31 do
			newItem(Chase.BAD[n % #Chase.BAD + 1])
		end
		table.clear(carried)
		clock, lives, delivered, place = 0, level.lives, 0, 0
		bossOut = false
		pocket, errand, jump = nil, nil, nil
		score = Rules.new()
		score.wait = crew.streak
		ending = nil
		pocket = crew.pocket
		if crew.shield then
			effects.shield = crew.shield
		end
		fx.clear()
		life.clear()
		-- Погода каждый раунд новая. Только вид: езда та же.
		local today = Sky.pick(sky and sky.id, rng:NextNumber())
		sky = today
		weather.set(today)
		city.light(today.light)
		fx.lamps(today.lamps)
		path.clear()
		showDelivered(0)
		for _ = 1, dronesNow() do
			Drones.add(pack)
		end
		respawn()
		state = "ready"
		showResult(nil)
		say(if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
			then "Вози посылки на склад, до 5 за раз.\nНажми на экран: старт. Держи слева или справа: поворот"
			else "Вози посылки на склад, до 5 за раз.\nТам дроны не достанут. Газ: W, рывок: W дважды", 1e9)
	end

	local function choose(n: number)
		if state == "ready" and n ~= chosen then
			chosen, level = n, Rules.LEVELS[n]
			restart()
		end
	end
	local showLevels = ChaseHud.levels(gui, choose)
	-- Водителя меняем только до старта. Он остаётся и на следующий раунд.
	local function turnCrew(side: number)
		if state == "ready" then
			crew = Crew.list[Crew.turn(table.find(Crew.list, crew) or 1, side)]
			rider.set(crew.id)
			restart()
		end
	end
	local showCrew = ChaseHud.crew(gui, turnCrew)

	-- Конец раунда: карточка с итогом. Рекорд живёт, пока игрок на сервере.
	local function finish(won: boolean)
		state = "over"
		ending = if won then "win" else "lose"
		if won then
			fx.win()
		end
		local key = "ChaseBest_" .. level.id
		local best = Players.LocalPlayer:GetAttribute(key) or 0
		local record = won and score.points > best
		if record then
			Players.LocalPlayer:SetAttribute(key, score.points)
		end
		local seconds = math.floor(clock)
		note = ""
		showResult({
			won = won,
			level = level.name,
			stars = Rules.stars(score, won, PARCELS, level),
			points = score.points,
			best = best,
			record = record,
			rows = {
				{ "Сдано посылок", `{delivered} из {PARCELS}` },
				{ "Время", string.format("%d:%02d", seconds // 60, seconds % 60) },
				{ "Лучшая серия", tostring(score.best) },
				{ "На волоске", tostring(score.near) },
				{ "Треснуло и опоздало", tostring(score.cracked + score.late) },
			},
		})
	end

	-- Идёт ли событие в районе, где эта точка.
	local function inEvent(kind: string, x: number, z: number): boolean
		local event = spots.event
		return event ~= nil and event.kind == kind and Chase.district(Chase.cell(x, z)) == event.district
	end
	-- Уровень с поправкой: во время облавы очки в полтора раза дороже.
	local function rate(): Rules.Level
		if spots.event and spots.event.kind == "raid" then
			local better = table.clone(level)
			better.points *= 1.5
			return better
		end
		return level
	end

	local function take(parcel: Thing)
		parcel.back = math.huge
		parcel.model.Parent = nil
		parcel.double = inEvent("double", parcel.x, parcel.z)
		parcel.due = if parcel.kind == "urgent" then clock + Rules.URGENT_TIME + (crew.urgent or 0) else nil
		table.insert(carried, parcel)
		Sounds.pickup()
		local hint = Rules.KINDS[parcel.kind].hint
		if hint then
			say(hint)
		end
		if #carried == CARRY then
			say("Больше не поместится: вези на склад!")
		end
		tip("carry")
	end

	-- Груз рассыпается: посылки снова лежат на дороге рядом.
	local function spill(count: number): number
		local i, j = Chase.cell(body.x, body.z)
		local lost = math.min(count, #carried)
		for _ = 1, lost do
			local parcel = table.remove(carried) :: Thing
			parcel.due, parcel.double = nil, nil
			put(parcel, nearCell(used, i, j))
		end
		return lost
	end

	local function deliver()
		local before = Chase.alert(delivered)
		local kinds = {}
		for n, parcel in carried do
			kinds[n] = parcel.kind
		end
		fx.sell(kinds, robot.Position, delivered, function(left)
			showDelivered(delivered - left)
		end)
		delivered += #carried
		local earned = Rules.sell(score, carried :: any, clock, rate())
		ChaseScreen.fly(world, Vector3.new(body.x, 5, body.z), "+" .. Rules.write(earned), rgb(255, 206, 78))
		say(if score.streak > 1 then `+{Rules.write(earned)}! Серия {score.streak}` else `+{Rules.write(earned)}!`)
		table.clear(carried)
		Sounds.pickup()
		fx.sold(score.streak)
		Effects.burst(world, Vector3.new(body.x, 4, body.z), { Color = rgb(255, 206, 78), Material = Enum.Material.Neon }, 10)
		if delivered >= PARCELS then
			finish(true)
		elseif Chase.alert(delivered) > before then
			Sounds.start()
			say(`Тревога {Chase.alert(delivered)}! {if Chase.alert(delivered) == 5 then "Все дроны едут за тобой" else "Дроны быстрее, и их больше"}`, 3)
			tip("alert")
		else
			tip("sold")
		end
	end

	-- Помощник: бежит к ближайшей посылке и несёт её роботу.
	local function sendHelper()
		local i, j = Chase.cell(body.x, body.z)
		local field = Chase.field(i % Chase.N, j)
		local best, far = nil :: Thing?, 60
		for _, parcel in parcels do
			local steps = Chase.distance(field, parcel.cell[1], parcel.cell[2])
			if parcel.back == 0 and steps < far then
				best, far = parcel, steps
			end
		end
		if not best then
			return
		end
		-- Поле считалось от робота, поэтому путь собираем от посылки назад.
		local path = { best.cell }
		while #path < far do
			local at = path[1]
			for _, to in Chase.neighbors(at[1], at[2]) do
				if Chase.distance(field, to[1], to[2]) < Chase.distance(field, at[1], at[2]) then
					table.insert(path, 1, to)
					break
				end
			end
			if path[1] == at then
				break
			end
		end
		errand = { path = path, step = 1, x = body.x, z = body.z, parcel = best, loaded = false }
	end
	local function moveHelper(dt: number)
		local e = errand
		if not e then
			return
		end
		local tx, tz = body.x, body.z
		local at = e.path[e.step]
		if at then
			tx, tz = Chase.world(at[1], at[2])
		end
		local dx, dz = tx - e.x, tz - e.z
		local far = math.sqrt(dx * dx + dz * dz)
		local go = 46 * dt
		if far > go then
			e.x += dx / far * go
			e.z += dz / far * go
			return
		end
		e.x, e.z = tx, tz
		if e.loaded then
			if e.step > 1 then
				e.step -= 1
			elseif e.step == 1 then
				e.step = 0 -- дальше прямо к роботу
			else
				if #carried < CARRY then
					take(e.parcel)
				else
					local i, j = Chase.cell(body.x, body.z)
					put(e.parcel, nearCell(used, i, j))
				end
				errand = nil
			end
		elseif e.step < #e.path then
			e.step += 1
		elseif e.parcel.back == 0 then
			e.parcel.back = math.huge
			e.parcel.model.Parent = nil
			e.loaded = true
			Sounds.pickup()
		else
			errand = nil -- посылку уже забрали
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
		local color = ItemsView.COLORS[kind]
		Effects.burst(world, Vector3.new(body.x, 3, body.z), { Color = color, Material = Enum.Material.Neon }, 7)
		if kind == "decoy" then
			local i, j = Chase.cell(body.x, body.z)
			decoyCell = { i % Chase.N, j }
			gadgets.decoy(body.x, body.z)
		elseif kind == "spring" then
			local tx, tz = ChaseGadgets.leap(body.x, body.z, body.yaw)
			if tx and tz then
				jump = { x = body.x, z = body.z, tx = tx, tz = tz, from = clock }
				safe = math.max(safe, clock + 0.9)
			else
				say("Здесь не перепрыгнуть")
				pocket = pocket or "spring"
			end
		elseif kind == "helper" then
			sendHelper()
		end
		if info.time > 0 then
			effects[kind] = clock + info.time * (if info.good then crew.boost or 1 else 1)
		elseif kind == "life" then
			lives = math.min(lives + 1, 5)
		elseif kind == "wave" then
			for _, d in drones do
				if (d.x - body.x) ^ 2 + (d.z - body.z) ^ 2 < 90 ^ 2 then
					Drones.sendHome(d, 3)
				end
			end
		elseif kind == "portal" then
			local c = cells[rng:NextInteger(1, #cells)]
			body.x, body.z = Chase.world(c[1], c[2])
			body.speed = 0
			jump = nil
			safe = clock + 1.5
		elseif kind == "thief" then
			if spill(3) == 0 then
				say("Воришка ушёл ни с чем: на роботе пусто")
			end
		end
	end

	local EVENT_WORDS = {
		double = "двойные очки за посылки!",
		calm = "затишье, дроны едут медленнее",
		raid = "облава! Очки в полтора раза дороже",
	}
	-- Робот наехал на особое место.
	local function visit(what: string, place: Places.Place?)
		if what == "event" and spots.event then
			local where = if spots.event.kind == "double" then ChaseView.districts[spots.event.district].name else "Весь город"
			say(`{where}: {EVENT_WORDS[spots.event.kind]}`, 3)
			Sounds.start()
		elseif what == "pad" then
			effects.pad = clock + Places.PAD_TIME
			Sounds.start()
		elseif what == "hatch" and place then
			Effects.burst(world, Vector3.new(body.x, 2, body.z), { Color = rgb(120, 200, 255), Material = Enum.Material.Neon }, 6)
			body.x, body.z = place.x, place.z
			jump = nil
			safe = math.max(safe, clock + 1)
			Sounds.pickup()
		elseif what == "shop" and place then
			if lives >= 5 then
				place.readyAt = 0 -- жизней полно: мастерская подождёт
			else
				lives += 1
				Sounds.pickup()
				say("Мастерская: +1 жизнь")
			end
		elseif what == "switch" then
			effects.hush = clock + Places.SWITCH_TIME
			Sounds.start()
			say("Тревога выключена на 10 секунд", 2.5)
		elseif what == "stall" and place then
			-- Лавка берёт самую дешёвую посылку. Она считается сданной, но без очков.
			local cheap: number? = nil
			for n, parcel in carried do
				if not cheap or Rules.value(parcel :: any, clock) < Rules.value(carried[cheap] :: any, clock) then
					cheap = n
				end
			end
			if not cheap then
				say("Лавка: приезжай с посылкой")
				return
			end
			table.remove(carried, cheap)
			Places.rest(place, spots)
			delivered += 1
			showDelivered(delivered)
			if delivered >= PARCELS then
				finish(true)
				return
			end
			use(Chase.GOOD[rng:NextInteger(1, #Chase.GOOD)])
		end
	end

	local function usePocket()
		if state == "drive" and pocket and not jump then
			local kind = pocket
			pocket = nil
			use(kind)
		end
	end
	local showPocket = ChaseHud.pocket(gui, usePocket)

	local function caught()
		Effects.boom(world, Vector3.new(body.x, 2, body.z), Theme.Robot)
		Sounds.boom()
		lives -= 1
		spill(CARRY)
		-- Секунду всё стоит, камера у робота. Потом склад или итог.
		state, countdown = "caught", 0.9
		say(if lives > 0 then "Поймали! Осталось жизней: " .. lives else "Поймали!")
	end

	local touches: { [InputObject]: number } = {}
	local usesTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local pad: ChasePad.Pad
	local function gas(): boolean
		return pad.gas or UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
	end
	-- Рывок: W два раза, на телефоне кнопка. now: часы раунда, на паузе они стоят.
	local function dash(now: number)
		if state == "drive" and not has("anchor") and not has("spikes") and not jump and Driving.pressDash(body, now) then
			body.dashReadyAt = (body.dashReadyAt or now) - (crew.dash or 0)
			local behind = Vector3.new(body.x + math.sin(body.yaw) * 2, 0.45, body.z + math.cos(body.yaw) * 2)
			Effects.burst(world, behind, { Color = rgb(239, 193, 139), Material = Enum.Material.SmoothPlastic }, 6)
		end
	end

	local function button(words: string, anchor: Vector2, position: UDim2, size: UDim2, color: Color3): TextButton
		local b = Instance.new("TextButton")
		b.AnchorPoint, b.Position, b.Size = anchor, position, size
		b.BackgroundColor3, b.TextColor3 = color, rgb(23, 30, 50)
		b.Font, b.TextSize, b.Text = Enum.Font.GothamBlack, 16, words
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = b
		b.Parent = gui
		return b
	end
	local dashButton = button("Рывок", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -20), UDim2.fromOffset(130, 54), rgb(255, 206, 78))
	dashButton.Activated:Connect(function()
		local now = clock
		if now >= (body.dashReadyAt or 0) then
			body.dashTap = now
			dash(now)
		end
	end)

	-- Выход в меню: все скрипты игрока запускаются заново, как при входе в игру.
	local leave = button("В меню", Vector2.new(1, 0), UDim2.new(1, -12, 0, 60), UDim2.fromOffset(110, 38), rgb(255, 241, 202))
	local sure = 0
	leave.Activated:Connect(function()
		if state == "left" then
			return -- второе нажатие подряд
		end
		if state == "drive" and os.clock() > sure then
			sure = os.clock() + 3
			leave.Text = "Точно?"
			task.delay(3, function()
				leave.Text = "В меню"
			end)
			return
		end
		state = "left"
		world:Destroy()
		for _, connection in connections do
			connection:Disconnect()
		end
		Level.blocked = usualBlocked
		playerGui:ClearAllChildren()
		SoundService:ClearAllChildren()
		local old = script.Parent
		local fresh = old:Clone()
		fresh.Parent = old.Parent
		old:Destroy()
	end)

	local fit = ChaseFit(gui, { Status = status, Active = active, Message = message, Alarm = alarm, Map = map, Dash = dashButton, Leave = leave })

	local LEVEL_KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }
	local function begin()
		state, countdown = "count", 2.1
		if sky then
			say(`В городе {sky.name}`, 2)
		end
		note = ""
	end
	pad = ChasePad.new(connections, {
		pocket = usePocket,
		dash = function() -- на геймпаде рывок по одному нажатию
			local now = clock
			if now >= (body.dashReadyAt or 0) then
				body.dashTap = now
				dash(now)
			end
		end,
		pause = togglePause,
		go = function()
			if state == "ready" then
				begin()
			elseif state == "over" then
				restart()
			end
		end,
		level = function(side)
			choose(math.clamp(chosen + side, 1, #Rules.LEVELS))
		end,
		crew = turnCrew,
	})
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			usesTouch = true
			touches[input] = if input.Position.X < workspace.CurrentCamera.ViewportSize.X / 2 then 1 else -1
		elseif input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if state == "over" and input.KeyCode == Enum.KeyCode.R then
			restart()
		elseif state == "ready" and (input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left) then
			turnCrew(-1)
		elseif state == "ready" and (input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right) then
			turnCrew(1)
		elseif state == "ready" and LEVEL_KEYS[input.KeyCode] then
			choose(LEVEL_KEYS[input.KeyCode])
		elseif state == "ready" and (usesTouch or gas()) then
			begin()
		elseif input.KeyCode == Enum.KeyCode.P then
			togglePause()
		elseif input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.E then
			usePocket()
		elseif input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
			dash(clock)
		end
	end))
	-- Игрок ушёл в другое окно или открыл меню Roblox: сами ставим паузу и отпускаем пальцы.
	local function away()
		table.clear(touches)
		if state == "drive" then
			togglePause()
		end
	end
	table.insert(connections, UserInputService.WindowFocusReleased:Connect(away))
	table.insert(connections, GuiService.MenuOpened:Connect(away))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		touches[input] = nil
	end))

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

		turn = math.clamp(turn + pad.turn, -1, 1)
		brake = brake or pad.brake
		if has("glitch") then
			turn = -turn
		end
		if has("oil") then
			turn *= 0.35
			brake = false
		end
		lean += (turn * 0.09 * math.min(body.speed / 20, 1) - lean) * math.min(dt * 8, 1)
		body.power = 0.85 * Rules.load(carried :: any, crew.strong) * (if has("turbo") then 1.45 elseif has("pad") then 1.4 else 1) * (if has("slime") then 0.5 elseif has("spikes") then 0.65 else 1)
		if jump then
			-- Летит по дуге над стеной.
			local k = math.min((clock - jump.from) / 0.7, 1)
			body.x, body.z = jump.x + (jump.tx - jump.x) * k, jump.z + (jump.tz - jump.z) * k
			if k == 1 then
				jump = nil
				shake = if calm() then 0 else 0.15
				Effects.burst(world, Vector3.new(body.x, 0.5, body.z), { Color = rgb(239, 193, 139), Material = Enum.Material.SmoothPlastic }, 6)
			end
		elseif has("anchor") then
			body.speed = 0
		else
			if Driving.step(body, turn, brake, dt, not usesTouch and not gas()) then
				local cracked = if crew.gentle then 0 else Rules.crack(carried :: any)
				if cracked > 0 then
					Sounds.crash()
					say(if cracked == 1 then "Хрупкая треснула!" else "Хрупкие треснули!")
				end
			end
		end
		local px, pz = Places.step(spots, dt, body, pack.roll, visit)
		if state ~= "drive" then
			return
		end
		if not Level.blocked(body.x + px, body.z + pz, Config.Radius) then
			body.x += px
			body.z += pz
		end
		local half = Chase.SIZE / 2
		if body.x > half then
			body.x -= Chase.SIZE
		elseif body.x < -half then
			body.x += Chase.SIZE
		end

		for _, parcel in parcels do
			if parcel.back == 0 and #carried < CARRY then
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
				if Chase.ITEMS[item.kind].keep and not pocket then
					pocket = item.kind
					Sounds.pickup()
					Effects.burst(world, Vector3.new(body.x, 3, body.z), { Color = ItemsView.COLORS[item.kind], Material = Enum.Material.Neon }, 7)
					say(`{Chase.ITEMS[item.kind].name}: в кармане`)
					tip("pocket")
				else
					use(item.kind)
				end
			elseif item.back > 0 and clock >= item.back then
				put(item, freeCell(used))
			end
		end

		local ci, cj = Chase.cell(body.x, body.z)
		if #carried > 0 and Chase.depot(ci, cj) then
			deliver()
		end
		local here = Chase.district(ci, cj)
		if here ~= place and not Chase.depot(ci, cj) then
			place = here
			if os.clock() >= noteUntil then
				say(ChaseView.districts[here].name, 1.2)
			end
		end

		while #drones < dronesNow() + (if bossOut then 1 else 0) do
			Drones.add(pack)
		end
		-- На пятой тревоге выезжает Командир.
		if Chase.alert(delivered) == 5 and not bossOut then
			bossOut = true
			Drones.add(pack, "boss")
			say("Выехал Командир! Рядом с ним дроны быстрее", 3)
		end
		-- На складе и в кустах робота не видно. В кустах не спрятаться, если дрон уже вплотную.
		local hidden = Chase.depot(ci % Chase.N, cj)
		if has("smoke") then
			hidden = true
		elseif not hidden and Places.bush(body.x, body.z) then
			hidden = true
			for _, d in drones do
				if d.wait <= 0 and (d.x - body.x) ^ 2 + (d.z - body.z) ^ 2 < (crew.bush or Crew.BUSH) ^ 2 then
					hidden = false
				end
			end
		end
		inBush = hidden and not has("smoke") and Places.bush(body.x, body.z)
		local event = spots.event and spots.event.kind
		pack.closed = spots.closed
		Drones.step(pack, dt, {
			x = body.x, z = body.z, yaw = body.yaw, alert = if has("hush") then 1 else Chase.alert(delivered),
			power = level.speed * (if event == "calm" then 0.75 elseif event == "raid" then 1.08 else 1),
			hidden = hidden,
			marked = has("mark"), decoy = if has("decoy") then decoyCell else nil, slow = if has("watch") then 0.45 else 1,
			freeze = has("freeze"), alarm = has("alarm"), jammer = has("jammer"),
		})
		moveHelper(dt)
		for _, puddle in pack.puddles do
			if not has("slime") and (puddle.x - body.x) ^ 2 + (puddle.z - body.z) ^ 2 < 3.4 ^ 2 then
				puddle.till = 0
				use("slime")
			end
		end

		Recording.add(trail, clock, body.x, body.z, body.yaw)
		path.add(clock, body.x, body.z)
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
			-- «На волоске»: дрон был почти вплотную и отстал.
			local gap = math.sqrt((d.x - body.x) ^ 2 + (d.z - body.z) ^ 2) - reach
			if d.close and gap > Rules.NEAR_GAP + 3 then
				d.close = false
				if hunted and not has("freeze") then
					local earned = Rules.near(score, rate(), crew.near)
					ChaseScreen.fly(world, Vector3.new(body.x, 5, body.z), `На волоске +{earned}`, rgb(150, 230, 255))
					fx.near()
				end
			elseif gap > 0 and gap < Rules.NEAR_GAP and hunted and d.wait <= 0 and d.stun <= 0 and not has("freeze") and not has("jammer") then
				d.close = true
			end
			if state == "drive" and d.wait <= 0 and d.stun <= 0 and (d.x - body.x) ^ 2 + (d.z - body.z) ^ 2 < reach ^ 2 then
				if has("jammer") then
					Effects.boom(world, Vector3.new(d.x, 2, d.z), { Color = ChaseView.DRONES[d.kind.id], Material = Enum.Material.Neon })
					Drones.sendHome(d, 6)
				elseif (body.dashRemaining or 0) > 0 and Drones.behind(d, body.x, body.z, body.yaw) then
					Drones.stun(d)
					Sounds.crash()
					Effects.burst(world, Vector3.new(d.x, 3, d.z), { Color = rgb(255, 230, 120), Material = Enum.Material.Neon }, 6)
					ChaseScreen.fly(world, Vector3.new(d.x, 6, d.z), `Рывок в спину +{Rules.stun(score, rate())}`, rgb(255, 230, 120))
				elseif has("shield") then
					effects.shield = 0
					Drones.sendHome(d, 3)
					say("Щит спас!")
				elseif hunted and not has("freeze") then
					caught()
					break
				end
			end
		end
	end

	local light = { ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
	table.insert(connections, world.Destroying:Connect(function()
		for name, value in light do
			(Lighting :: any)[name] = value
		end
	end))
	Lighting.ClockTime = 0
	Lighting.Brightness = 3
	Lighting.Ambient = rgb(205, 206, 226)
	Lighting.OutdoorAmbient = rgb(205, 206, 226)

	world.Parent = workspace
	restart()

	-- Камера всегда у робота: вид всей карты Roblox издалека прорисовывает не целиком, для этого есть мини-карта.
	local eye, focus = CAMERA_OFFSET, Vector3.zero
	local load: { string } = {} -- что нарисовано на роботе
	table.insert(connections, RunService.RenderStepped:Connect(function(dt)
		if state == "drive" then
			local left = math.min(dt, 0.1)
			while left > 0 and state == "drive" do
				local s = math.min(left, Config.MaxStep)
				step(s)
				left -= s
			end
		end
		local air = if jump then math.sin(math.min((clock - jump.from) / 0.7, 1) * math.pi) * 13 else 0
		-- Пойманный робот крутится на месте и замирает.
		local spin = if state == "caught" and not calm() then (0.9 - countdown) * 9 * (0.4 + countdown) else 0
		robot.CFrame = CFrame.new(body.x, 1.5 + air, body.z) * CFrame.Angles(0, body.yaw + spin, 0)
		table.clear(load)
		for n, parcel in carried do
			load[n] = if parcel.broken then "broken" else parcel.kind
		end
		local base = rider.update(robot.CFrame, {
			pose = ending or (if state == "ready" then "show" elseif state ~= "drive" then "idle" elseif (body.dashRemaining or 0) > 0 then "dash" else "run"),
			speed = if state == "drive" then math.abs(body.speed) else 0,
			turn = lean / 0.09, -- тот же наклон, что у стопки
			dim = has("phantom") or inBush or (state == "drive" and clock < safe),
			dt = dt,
		})
		showStack(load, base, lean)
		showDrones(pack, state == "drive", ending, robot.Position, dt)
		showPlaces(spots, focus)
		weather.update(focus, dt)
		city.update(focus, if has("hush") then 1 else Chase.alert(delivered), dt)
		showEvent(spots.event, clock)
		local bars: { ChaseHud.Bar } = {}
		for kind, info in Chase.ITEMS do
			if has(kind) then
				table.insert(bars, { name = info.name, color = ItemsView.COLORS[kind], share = (effects[kind] - clock) / info.time })
			end
		end
		local rest = (body.dashReadyAt or 0) - clock
		showBars(bars, if rest > 0 and state == "drive" then 1 - rest / (Config.DashCooldown - (crew.dash or 0)) else nil)
		showPocket(pocket and Chase.ITEMS[pocket].name, pocket and ItemsView.COLORS[pocket])
		if not has("decoy") then
			gadgets.decoy(nil)
		end
		gadgets.pulse()
		gadgets.smoke(if has("smoke") then robot.Position else nil)
		gadgets.helper(errand and errand.x, errand and errand.z, if errand and errand.loaded then errand.parcel.kind else nil)
		if state == "count" then
			countdown -= dt
			if countdown <= 0 then
				state = "drive"
				say("Беги!", 1.5)
				tip("drive")
			end
		end
		if state == "caught" then
			countdown -= dt
			if countdown <= 0 then
				if lives <= 0 then
					finish(false)
				else
					state = "drive"
					respawn()
				end
			end
		end
		path.show(state == "over", dt)
		showCount(if state == "count" then math.max(countdown / 0.7, 0.01) else nil)
		showPause(state == "pause", state == "drive")
		showLoad(carried :: any, clock)
		fit(workspace.CurrentCamera.ViewportSize, usesTouch, state)
		zone.Visible = spots.event ~= nil and spots.event.kind == "double"
		if spots.event then
			zone.Position = UDim2.fromScale(if spots.event.district % 2 == 1 then 0 else 0.5, if spots.event.district <= 2 then 0 else 0.5)
		end
		-- Опасность: ближний дрон, который гонится. 60 studs ещё спокойно, 12 уже страшно.
		local danger = 0
		if state == "drive" and not has("freeze") then
			for _, d in drones do
				if d.mood == "chase" then
					local far = math.sqrt((d.x - body.x) ^ 2 + (d.z - body.z) ^ 2)
					danger = math.max(danger, (60 - far) / 48)
					if far < 60 then
						tip("seen")
					end
				end
			end
		end
		showDanger(danger, dt)
		local look: ChaseFx.Look = {
			place = robot.CFrame, speed = if state == "drive" then math.abs(body.speed) else 0, dash = state == "drive" and (body.dashRemaining or 0) > 0,
			air = jump ~= nil, depot = Chase.depot(Chase.cell(body.x, body.z)), caught = state == "caught", danger = math.clamp(danger, 0, 1), dt = dt,
		}
		fx.update(look)
		life.update({
			focus = focus, place = robot.CFrame, alert = if has("hush") then 1 else Chase.alert(delivered), sold = delivered,
			dash = look.dash, caught = look.caught, ending = ending, danger = look.danger, dt = dt,
		})
		local target, targetFar = nil :: Thing?, math.huge
		if #carried < CARRY then
			for _, parcel in parcels do
				local far = (parcel.x - body.x) ^ 2 + (parcel.z - body.z) ^ 2
				if parcel.back == 0 and far < targetFar then
					target, targetFar = parcel, far
				end
			end
		end
		showNearest(target ~= nil and state ~= "over", body.x, body.z, if target then target.x else 0, if target then target.z else 0, target and ChaseParcels.COLORS[target.kind])
		showScore(score, clock)
		showLevels(state == "ready", chosen)
		showCrew(state == "ready", crew.name, crew.about)
		showArrow(#carried > 0 and state ~= "over", body.x, body.z, 0, 0)
		dashButton.Visible = usesTouch and state == "drive"
		dashButton.BackgroundTransparency = if clock >= (body.dashReadyAt or 0) then 0 else 0.6
		smoke.Enabled = has("slime")

		local wantedFocus = Vector3.new(body.x, 0, body.z)
		local wantedEye = wantedFocus + fx.camera(CAMERA_OFFSET, look)
		local near, aim = stage(state, os.clock(), workspace.CurrentCamera.ViewportSize)
		if near and aim then
			wantedEye, wantedFocus = wantedFocus + near, wantedFocus + aim
		end
		local k = 1 - math.exp(-(if near then 2.2 else Config.CameraSpeed) * dt)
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

		setText(status, `Сдано {delivered}/{PARCELS}   На роботе {#carried}/{CARRY}   Жизни {string.rep("♥", lives)}`)
		for n, f in alarmBars do
			f.BackgroundColor3 = if n > Chase.alert(delivered) then rgb(60, 66, 92) else rgb(120, 230, 120):Lerp(rgb(255, 70, 60), (n - 1) / 4)
		end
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
			parcelDots[i].BackgroundColor3 = ChaseParcels.COLORS[parcel.kind]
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
				droneDots[i].BackgroundColor3 = ChaseView.DRONES[d.kind.id]
				onMap(droneDots[i], d.x, d.z)
			end
		end
	end))
end

return ChaseMode
