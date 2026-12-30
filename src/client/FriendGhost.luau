-- Лучшая смена друга едет рядом: прозрачная машина с именем, врезаться в неё нельзя, вблизи она исчезает.
-- Чьи записи есть на сервере, видно по атрибутам игроков Tape_карта (время смены). Запись проверяет сервер и Tape.luau.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Lesson = require(Shared:WaitForChild("Lesson"))
local Level = require(Shared:WaitForChild("Level"))
local Recording = require(Shared:WaitForChild("Recording"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Tape = require(Shared:WaitForChild("Tape"))
local Theme = require(Shared:WaitForChild("Theme"))
local PetData = require(script.Parent:WaitForChild("PetData"))

local me = Players.LocalPlayer
local COLOR = Color3.fromRGB(255, 130, 200) -- эхо голубые, своя машина оранжевая, дверь зелёная
local ALPHA = 0.35
local NEAR, FAR = 5, 12 -- ближе NEAR к моей машине её не видно совсем, дальше FAR видно хорошо

local mine: { { Recording.Frame } } = {} -- мои поездки этой смены
local loaded: { map: string, name: string, trips: { { Recording.Frame } } }? = nil
local asking = 0 -- номер запроса: поздний ответ для прошлой смены не нужен
local friends: { [number]: boolean } = {}

local car: Part? = nil
local tag: BillboardGui? = nil
local parts: { BasePart } = {}
local shown = -1

local cheerTag = Instance.new("BillboardGui")
cheerTag.Name = "FasterTag"
cheerTag.Size, cheerTag.StudsOffsetWorldSpace, cheerTag.AlwaysOnTop = UDim2.fromOffset(360, 34), Vector3.new(0, 9, 0), true
cheerTag.Enabled = false
local cheerText = Instance.new("TextLabel")
cheerText.BackgroundTransparency, cheerText.Size = 1, UDim2.fromScale(1, 1)
cheerText.Font, cheerText.TextSize, cheerText.TextColor3, cheerText.TextStrokeTransparency = Enum.Font.GothamBlack, 24, COLOR, 0.2
cheerText.Parent = cheerTag

local FriendGhost = {}

local function visible(k: number)
	k = math.floor(k * 5 + 0.5) / 5 -- меняем прозрачность ступенями, а не каждый кадр
	if k ~= shown then
		shown = k
		for _, p in parts do
			p.Transparency = 1 - (1 - ALPHA) * k
		end
		if tag then
			tag.Enabled = k > 0.5
		end
	end
end

local function build(name: string)
	if car then
		car:Destroy()
	end
	local robot = RobotModel.new({ Color = COLOR, Material = Enum.Material.SmoothPlastic }, Theme.Eye, ALPHA)
	robot.Name = "FriendGhost" -- не Robot: костюм, питомцы и машина ей не нужны
	table.clear(parts)
	for _, p in robot:GetDescendants() do
		if p:IsA("BasePart") then
			p.CastShadow = false
			table.insert(parts, p)
		end
	end
	local board = Instance.new("BillboardGui")
	board.Size, board.StudsOffsetWorldSpace, board.AlwaysOnTop = UDim2.fromOffset(180, 20), Vector3.new(0, 5, 0), true
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency, text.Size = 1, UDim2.fromScale(1, 1)
	text.Font, text.TextSize, text.TextColor3, text.TextStrokeTransparency = Enum.Font.GothamBold, 15, COLOR, 0.3
	text.Text = name
	text.Parent = board
	board.Parent = robot
	robot.Parent = workspace
	car, tag, shown = robot, board, -1
	visible(0)
end

local function isFriend(player: Player): boolean
	local known = friends[player.UserId]
	if known == nil then
		local ok, yes = pcall(me.IsFriendsWith, me, player.UserId)
		known = ok and yes
		friends[player.UserId] = known
	end
	return known
end

-- Ищет, с кем ехать. Работает в стороне: игра не ждёт ни друзей, ни сервер.
local function find(map: string)
	asking += 1
	local ticket = asking
	task.spawn(function()
		local list: { Tape.Rival } = {}
		for _, player in Players:GetPlayers() do
			local time = player:GetAttribute("Tape_" .. map)
			if player ~= me and type(time) == "number" then
				table.insert(list, { id = player.UserId, time = time, friend = isFriend(player) })
			end
		end
		local best = PetData.view and PetData.view.maps and PetData.view.maps[map]
		local rival = Tape.choose(list, if best then best.time else 0)
		local owner = if rival then Players:GetPlayerByUserId(rival.id) else nil
		if not owner or ticket ~= asking then
			return
		end
		local trips = Tape.read(map, PetData.ask("tapeOf", owner.UserId, map))
		if trips and ticket == asking then
			loaded = { map = map, name = owner.DisplayName, trips = trips }
			build(owner.DisplayName)
		end
	end)
end

-- Новая смена: свои поездки пишем заново и снова ищем, с кем ехать.
function FriendGhost.restart()
	table.clear(mine)
	loaded = nil
	asking += 1
	visible(0)
end

-- Старт поездки. allowed: обычная смена, не гонка и не «Смена дня».
function FriendGhost.start(allowed: boolean)
	cheerTag.Enabled = false
	visible(0)
	-- Новичку сначала хватит своих эхо.
	if allowed and not loaded and not Lesson.newcomer(PetData.view) then
		find(Level.id)
	end
end

-- Каждый кадр: где машина друга в эту секунду поездки.
function FriendGhost.update(route: number, clock: number, x: number, z: number, driving: boolean)
	local trip = if loaded and loaded.map == Level.id then loaded.trips[route] else nil
	if not car or not trip or not driving or clock > Tape.length(trip) + 1 then
		visible(0)
		return
	end
	local fx, fz, yaw = Recording.sample(trip, clock)
	visible(math.clamp((math.sqrt((fx - x) ^ 2 + (fz - z) ^ 2) - NEAR) / (FAR - NEAR), 0, 1))
	if shown > 0 then
		car.CFrame = CFrame.new(fx, 1.5 + Level.lift(fx, fz), fz) * CFrame.Angles(0, yaw, 0)
	end
end

-- Довёз посылку. Был быстрее друга: радуемся. Медленнее: молчим.
function FriendGhost.delivered(route: number, frames: { Recording.Frame }, robot: BasePart)
	mine[route] = frames
	local trip = if loaded and loaded.map == Level.id then loaded.trips[route] else nil
	if loaded and trip and Tape.length(frames) < Tape.length(trip) then
		cheerText.Text = `Быстрее, чем {loaded.name}!`
		cheerTag.Adornee = robot
		cheerTag.Parent = robot
		cheerTag.Enabled = true
	end
end

-- Сервер засчитал смену. Она лучше прошлой записи: отдаём её друзьям.
PetData.changed:Connect(function(extra)
	local shift = extra.shift
	if not shift or shift.twist or shift.unsure or shift.map ~= Level.id then
		return
	end
	local before = me:GetAttribute("Tape_" .. shift.map)
	if type(before) == "number" and before <= shift.time then
		return
	end
	local data = Tape.write(shift.map, mine)
	if data then
		task.spawn(PetData.ask, "tape", shift.map, data)
	end
end)

return FriendGhost
