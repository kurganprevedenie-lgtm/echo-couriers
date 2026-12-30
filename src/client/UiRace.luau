-- Надписи гонки: кнопка, отсчёт, места и результаты. Файл интерфейса (WhoisGregory).
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Config = require(Shared:WaitForChild("Config"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local setText = require(script.Parent:WaitForChild("SetText"))

local ink = Color3.fromRGB(23, 30, 50)
local cream = Color3.fromRGB(255, 241, 202)
local green = Color3.fromRGB(72, 237, 171)

local gui = Instance.new("ScreenGui")
gui.Name = "RaceUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function rounded(object: GuiObject)
	object.BackgroundColor3 = ink
	object.BackgroundTransparency = 0.15
	object.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = object
end

local button = Instance.new("TextButton")
button.Name = "Race"
button.AnchorPoint = Vector2.new(0, 1)
button.Position = UDim2.new(0, 14, 1, -14)
button.Size = UDim2.fromOffset(118, 44)
button.TextColor3 = cream
button.TextSize = 15
button.Font = Enum.Font.GothamBlack
local buttonEdge = Instance.new("UIStroke") -- рамка как у остальных кнопок
buttonEdge.ApplyStrokeMode, buttonEdge.Color, buttonEdge.Thickness = Enum.ApplyStrokeMode.Border, Color3.fromRGB(52, 67, 91), 3
buttonEdge.Parent = button
button.Parent = gui
rounded(button)

local count = Instance.new("TextLabel")
count.Name = "Countdown"
count.AnchorPoint = Vector2.new(0.5, 0.5)
count.Position = UDim2.fromScale(0.5, 0.45)
count.Size = UDim2.fromOffset(300, 130)
count.BackgroundTransparency = 1
count.TextStrokeTransparency = 0.3
count.TextColor3 = green
count.TextSize = 110
count.Font = Enum.Font.GothamBlack
count.Parent = gui

-- Какая карта выпала, видно во время отсчёта.
local mapLabel = Instance.new("TextLabel")
mapLabel.Name = "Map"
mapLabel.AnchorPoint = Vector2.new(0.5, 0.5)
mapLabel.Position = UDim2.fromScale(0.5, 0.26)
mapLabel.Size = UDim2.fromOffset(500, 40)
mapLabel.BackgroundTransparency = 1
mapLabel.TextStrokeTransparency = 0.3
mapLabel.TextColor3 = cream
mapLabel.TextSize = 30
mapLabel.Font = Enum.Font.GothamBlack
mapLabel.Parent = gui

local places = Instance.new("TextLabel")
places.Name = "Places"
places.AutomaticSize = Enum.AutomaticSize.XY
places.TextXAlignment = Enum.TextXAlignment.Left
places.TextColor3 = cream
places.Font = Enum.Font.GothamBold
places.Parent = gui
rounded(places)
local padding = Instance.new("UIPadding")
padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
padding.Parent = places

local Input = game:GetService("UserInputService")
local phone = Input.TouchEnabled and not Input.KeyboardEnabled
local UiRace = { button = button.Activated }

local function clock(seconds: number): string
	return string.format("%d:%04.1f", seconds // 60, seconds % 60)
end

local function list(racers: { any }, me: number): string
	local lines = {}
	for i, racer in racers do
		local result = if racer.time then clock(racer.time) else `{racer.done}/{#Level.routes}`
		local name = if racer.id == me then "Ты" else racer.name
		table.insert(lines, `{i}. {name} · {result}{if racer.out then " · выбыл" else ""}{if racer.coins and racer.coins > 0 then `  +{racer.coins} мон.` else ""}`)
	end
	return table.concat(lines, "\n")
end

local lastNumber = 0
local hidPlayers = false

function UiRace.update(view: any)
	gui.Enabled = view.state ~= "scene" and view.state ~= "travel" and view.state ~= "parade" and view.state ~= "photo" and view.state ~= "boss" and view.state ~= "menu"

	-- На телефоне в пути кнопка попадала бы под палец.
	button.Visible = not view.active and not (phone and view.state == "drive")
	setText(button, if not view.queued
		then "Гонка"
		elseif view.phase == "gather" then `Старт через {math.max(math.ceil(view.wait), 0)}\nОтмена`
		elseif view.phase == "running" or view.phase == "countdown" then "Ждём конца гонки\nОтмена"
		else "Ждём соперника\nОтмена")
	button.Size = UDim2.fromOffset(if view.queued then 150 else 118, 44)

	-- 3, 2, 1, СТАРТ!
	local number = if view.active and view.wait > -0.8 then math.max(math.ceil(view.wait), 0) else -1
	count.Visible = number >= 0
	setText(count, if number > 0 then tostring(number) else "СТАРТ!")
	count.TextSize = if number > 0 then 110 else 64
	mapLabel.Visible = number > 0
	if number > 0 then
		setText(mapLabel, Level.nameOf(view.map))
	end
	if number ~= lastNumber then
		if number > 0 then
			Sounds.menu(false)
		elseif number == 0 then
			Sounds.start()
		end
		lastNumber = number
	end

	-- Во время гонки места справа сверху, после неё результаты в центре.
	places.Visible = view.active or view.results ~= nil
	if view.active then
		places.AnchorPoint = Vector2.new(1, 0)
		places.Position = UDim2.new(1, -14, 0, 10)
		places.TextSize = 15
		local lines = list(view.racers, view.me)
		-- Победитель уже есть: показываем, сколько осталось остальным.
		if view.phase == "running" and view.left < Config.RaceLast then
			lines ..= `\nДо конца: {math.max(math.ceil(view.left), 0)}`
		end
		setText(places, lines)
	elseif view.results then
		places.AnchorPoint = Vector2.new(0.5, 0.5)
		places.Position = UDim2.fromScale(0.5, 0.45)
		places.TextSize = 22
		local first = view.results[1]
		setText(places, (if first and first.id == view.me then "Победа!\n" else "Гонка окончена\n") .. list(view.results, view.me))
	end

	-- Стандартный список игроков занимает то же место.
	if view.active ~= hidPlayers then
		hidPlayers = view.active
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not hidPlayers)
	end
end

return UiRace
