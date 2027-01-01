-- Надписи на экране. Файл интерфейса (WhoisGregory).
-- Main вызывает Ui.update каждый кадр и ничего не знает о том, как всё нарисовано.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level"))
local Stars = require(Shared:WaitForChild("Stars"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local setText = require(script.Parent:WaitForChild("SetText"))
local Pad = require(script.Parent:WaitForChild("Pad")) -- раньше меню: в нём тоже можно выбирать с геймпада

export type View = {
	state: string, -- ready | drive | cheer | scene | boom | grid | parade | photo | over
	battery: number,
	routeIndex: number,
	routeCount: number,
	name: string,
	said: string?, -- фраза персонажа в короткой паузе после доставки
	line: string,
	crashes: number,
	race: boolean, -- идёт гонка
	hint: boolean?, -- на экране подсказка новичка, управление объясняет она
	mouse: boolean?, -- робот сам едет к курсору
	surface: string?,
	shift: { map: string, time: number, crashes: number }?, -- как идёт смена: для звёзд у таймера. nil: звёзд не будет
}

local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local gui = Instance.new("ScreenGui")
gui.Name = "EchoCouriersUi"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Таймер смены: главное число на экране.
local timer = Instance.new("TextLabel")
timer.Name = "Timer"
timer.AnchorPoint = Vector2.new(0.5, 0)
timer.Position = UDim2.new(0.5, 0, 0, 0)
timer.Size = UDim2.fromOffset(200, 44)
timer.BackgroundTransparency = 1
timer.TextSize = 42
timer.Font = Enum.Font.GothamBlack
timer.Parent = gui

local timerScale = Instance.new("UIScale")
timerScale.Parent = timer

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 46)
label.Size = UDim2.new(0.9, 0, 0, 50)
label.TextYAlignment = Enum.TextYAlignment.Top
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 20
label.TextWrapped = true
label.Font = Enum.Font.GothamBold
label.Parent = gui

-- Тёмный контур: белый текст читается и на светлом небе «Москвы».
for _, target in { timer, label } do
	local outline = Instance.new("UIStroke")
	outline.Color = Color3.fromRGB(18, 24, 42)
	outline.Thickness = if target == timer then 3 else 2
	outline.Parent = target
end

local function panel(parent, name, x, y, width, height, color, radius)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(width, height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local ink = Color3.fromRGB(23, 30, 50)
local webbing = Color3.fromRGB(52, 67, 91)
local cream = Color3.fromRGB(255, 241, 202)

local bag = Instance.new("Frame")
bag.Name = "CourierBag"
bag.BackgroundTransparency = 1
bag.AnchorPoint = Vector2.new(0.5, 1)
bag.Position = UDim2.new(0.5, 0, 1, -10)
bag.Size = UDim2.fromOffset(264, 90)
bag.Parent = gui

local scale = Instance.new("UIScale")
scale.Parent = bag
local function fitBag()
	local size = gui.AbsoluteSize
	scale.Scale = math.min(1, size.X / 310, math.max(if phone then 0.9 else 0.72, size.Y / 560))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBag)
fitBag()

-- Ручка с просветом над клапаном.
local handle = panel(bag, "Handle", 101, 4, 62, 26, ink, 8)
handle.BackgroundTransparency = 1
local outline = Instance.new("UIStroke")
outline.Color = ink
outline.Thickness = 7
outline.Parent = handle
panel(bag, "Grip", 111, 0, 42, 8, webbing, 4)
panel(bag, "Shell", 0, 14, 264, 76, ink, 15)
panel(bag, "Canvas", 4, 18, 256, 68, Color3.fromRGB(225, 92, 30), 11)
panel(bag, "Seam", 4, 20, 256, 30, Color3.fromRGB(150, 58, 29), 10)
local flap = panel(bag, "Flap", 4, 18, 256, 29, Color3.fromRGB(255, 154, 53), 10)
panel(flap, "Piping", 10, 2, 236, 2, Color3.fromRGB(255, 200, 100), 1)

for _, x in { 27, 219 } do
	local strap = panel(bag, "Strap", x, 16, 18, 36, ink, 4)
	panel(strap, "Ribbon", 3, 1, 12, 31, webbing, 2)
	panel(strap, "Buckle", -2, 15, 22, 14, ink, 4)
	panel(strap, "Clasp", 1, 18, 16, 8, cream, 2)
	panel(strap, "Slot", 5, 20, 8, 4, ink, 1)
end

local badge = Instance.new("TextLabel")
badge.Name = "Dock"
badge.BackgroundTransparency = 1
badge.Size = UDim2.fromScale(1, 1)
badge.Font = Enum.Font.GothamBlack
badge.TextSize = 17
badge.TextColor3 = ink
badge.Text = "ДОК 7"
badge.Parent = flap
local wings: { [Frame]: { x: number, direction: number } } = {}
for _, direction in { -1, 1 } do
	for row = 0, 2 do
		local width = 23 - row * 5
		local x = if direction == 1 then 163 else 93 - width
		wings[panel(flap, "Wing", x, 9 + row * 5, width, 3, cream, 2)] = { x = x, direction = direction }
	end
end
-- Длинное название карты раздвигает полоски, чтобы они не лежали на буквах.
local function spread()
	local shift = math.clamp(badge.TextBounds.X / scale.Scale / 2 - 31, 0, 24)
	for wing, home in wings do
		wing.Position = UDim2.fromOffset(home.x + home.direction * shift, wing.Position.Y.Offset)
	end
end
badge:GetPropertyChangedSignal("TextBounds"):Connect(spread)
spread()

local pocket = panel(bag, "BatteryPocket", 12, 53, 240, 30, ink, 8)
local track = panel(pocket, "Track", 9, 8, 222, 14, webbing, 4)
local full = Color3.fromRGB(72, 237, 171)
local low = Color3.fromRGB(255, 206, 78)
local critical = Color3.fromRGB(255, 100, 105)
local fill = panel(track, "Fill", 0, 0, 222, 14, full, 4)
for i = 1, 9 do
	panel(track, "Divider", math.round(222 * i / 10) - 1, 0, 2, 14, ink, 0)
end

local shown = Level.battery
local lastUpdate = os.clock()

local function updateBattery(charge: number)
	local now = os.clock()
	local elapsed = now - lastUpdate
	lastUpdate = now
	-- Сглаживаем скачки при столкновениях и доставках независимо от частоты кадров.
	if charge <= 0 or math.abs(charge - shown) < 0.1 then
		shown = charge
	else
		shown += (charge - shown) * (1 - math.exp(-12 * elapsed))
	end
	local ratio = charge / Level.battery
	local color = if ratio <= 0.2 then critical elseif ratio <= 0.5 then low else full
	fill.Size = UDim2.fromScale(math.clamp(shown / Level.battery, 0, 1), 1)
	fill.BackgroundColor3 = color
	local left = math.ceil(charge)
	timer.TextColor3 = color
	timer.Text = string.format("%d:%02d", left // 60, left % 60)
end

-- Пока меню открыто, Main ждёт загрузки Ui и ещё не принимает команды езды.
gui.Enabled = false
local wantsRace, level, twist = require(script.Parent:WaitForChild("UiMenu")).show(bag, panel)
gui.Enabled = true
lastUpdate = os.clock()

local Ui = { wantsRace = wantsRace, level = level, twist = twist :: number? } -- twist: день, если выбрали «Смену дня»

-- Меню ещё раз, посреди игры. Ждёт выбора игрока, новый выбор кладёт в те же поля.
function Ui.menu()
	gui.Enabled = false
	Ui.wantsRace, Ui.level, Ui.twist = require(script.Parent:WaitForChild("UiMenu")).show(bag, panel, true)
	lastUpdate = os.clock()
end

local VillageTerrainWidget = require(script.Parent:WaitForChild("UiVillageTerrain"))
local terrainLabel = VillageTerrainWidget.new(gui)

-- Короткое название карты на сумке, длинное туда не влезает.
function Ui.setLevel(badgeText: string)
	badge.Text = badgeText
end

-- Кнопка возврата на старт: на телефоне нет клавиши R.
local retry = Instance.new("TextButton")
retry.Name = "Retry"
retry.AnchorPoint = Vector2.new(1, 1)
retry.Position = UDim2.new(1, -14, 1, -14)
retry.Size = UDim2.fromOffset(118, 44)
retry.BackgroundColor3 = ink
retry.BackgroundTransparency = 0.15
retry.TextColor3 = cream
retry.TextSize = 15
retry.Font = Enum.Font.GothamBlack
local retryEdge = Instance.new("UIStroke") -- рамка как у остальных кнопок
retryEdge.ApplyStrokeMode, retryEdge.Color, retryEdge.Thickness = Enum.ApplyStrokeMode.Border, webbing, 3
retryEdge.Parent = retry
local function retryText()
	setText(retry, if phone then `Заново\n−{Config.RetryCost} с` else `R: перемотка\n−{Config.RetryCost} с`)
end
retryText()
if phone then
	-- Внизу лежат пальцы: случайное касание стоило бы двух секунд.
	retry.AnchorPoint = Vector2.zero
end
retry.Parent = gui
local retryCorner = Instance.new("UICorner")
retryCorner.CornerRadius = UDim.new(0, 10)
retryCorner.Parent = retry
Ui.retry = retry.Activated

-- Выход в главное меню. Посреди смены спрашивает второй раз: случайное нажатие стоило бы всей смены.
local leave = retry:Clone()
leave.Name = "Leave"
leave.Text = "В меню"
if phone then
	leave.AnchorPoint, leave.Position, leave.Size = Vector2.new(1, 0), UDim2.new(1, -14, 0, 8), UDim2.fromOffset(94, 44)
else
	leave.Position = UDim2.new(1, -14, 1, -68) -- над кнопкой «на старт»
end
leave.Parent = gui
local leaving = Instance.new("BindableEvent")
Ui.leave = leaving.Event
local askFirst, sureUntil = false, 0
leave.Activated:Connect(function()
	if askFirst and os.clock() > sureUntil then
		sureUntil = os.clock() + 3
		return
	end
	sureUntil = 0
	leaving:Fire()
end)

-- Три звезды рядом с таймером: сколько их будет, если так и доедешь. Под ними время и аварии за смену.
local held: { TextLabel } = {}
local starsBox = Instance.new("Frame")
starsBox.Name = "HeldStars"
starsBox.BackgroundTransparency = 1
starsBox.Position, starsBox.Size = UDim2.new(0.5, 62, 0, 6), UDim2.fromOffset(110, 40)
starsBox.Parent = gui
local function starText(size: number, position: UDim2, box: UDim2): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = position, box
	l.Font, l.TextSize, l.TextColor3 = Enum.Font.GothamBlack, size, cream
	l.TextXAlignment = Enum.TextXAlignment.Left
	local outline = Instance.new("UIStroke")
	outline.Color, outline.Thickness = Color3.fromRGB(18, 24, 42), 2
	outline.Parent = l
	l.Parent = starsBox
	return l
end
for i = 1, 3 do
	held[i] = starText(22, UDim2.fromOffset((i - 1) * 23, 0), UDim2.fromOffset(24, 24))
	held[i].Text = "★"
end
local heldWords = starText(11, UDim2.fromOffset(1, 25), UDim2.fromOffset(170, 13))

-- На телефоне лёжа надписи и кнопки крупнее, насколько хватает ширины. Стоймя экран узкий, там обычный размер.
if phone then
	local function fitPhone()
		local width = gui.AbsoluteSize.X
		local big = math.clamp(width / 550, 1, 1.45)
		timer.Size, timer.TextSize = UDim2.fromOffset(200 * big, 44 * big), 42 * big
		label.Position, label.TextSize = UDim2.new(0.5, 0, 0, 46 * big), 20 * big
		-- Телефон стоймя узкий: там кнопка под названием поездки, а не рядом.
		retry.Position, retry.Size, retry.TextSize = UDim2.fromOffset(14, if width < 560 then 122 else 8), UDim2.fromOffset(92 * big, 44 * big), 15 * big
		leave.Size, leave.TextSize = UDim2.fromOffset(94 * big, 44 * big), 15 * big
		starsBox.Position = UDim2.new(0.5, 62 * big, 0, 6)
		for i, star in held do
			star.Position, star.Size, star.TextSize = UDim2.fromOffset((i - 1) * 23 * big, 0), UDim2.fromOffset(24 * big, 24 * big), 22 * big
		end
		heldWords.Position, heldWords.Size, heldWords.TextSize = UDim2.fromOffset(1, 25 * big), UDim2.fromOffset(170 * big, 13 * big), 11 * big
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPhone)
	fitPhone()
end

-- Добавленные или потерянные секунды всплывают над сумкой.
function Ui.addSeconds(amount: number)
	local pop = Instance.new("TextLabel")
	pop.Name = "Seconds"
	pop.AnchorPoint = Vector2.new(0.5, 1)
	pop.Position = UDim2.new(0.5, 0, 1, -100 * scale.Scale)
	pop.Size = UDim2.fromOffset(200, 44)
	pop.BackgroundTransparency = 1
	pop.TextStrokeTransparency = 0.3
	pop.TextSize = 38 * scale.Scale
	pop.Font = Enum.Font.GothamBlack
	pop.TextColor3 = if amount > 0 then full else critical
	pop.Text = if amount > 0 then `+{amount} с` else `−{-amount} с`
	pop.Parent = gui
	TweenService:Create(pop, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, 0, 1, -160 * scale.Scale),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	Debris:AddItem(pop, 1.3)
end

function Ui.update(view: View)
	Sounds.update(view)
	VillageTerrainWidget.update(terrainLabel, view.state, view.surface)
	gui.Enabled = view.state ~= "scene" and view.state ~= "travel" and view.state ~= "parade" and view.state ~= "photo" and view.state ~= "boss" and view.state ~= "menu"
	bag.Visible = not (view.state == "over" and view.battery > 0) -- место для звёзд и кнопки
	retry.Visible = view.state == "drive"
	leave.Visible = not (view.race and phone) -- в гонке на телефоне там список мест
	if phone then
		leave.Position = UDim2.new(1, -14, 0, if gui.AbsoluteSize.X < 500 then 104 else 8) -- телефон стоймя: сверху звёзды и надпись
	end
	askFirst = view.race or view.routeIndex > 1 and view.state ~= "over" or view.state == "drive"
	setText(leave, if os.clock() < sureUntil then "Точно?" else "В меню")
	retryText()
	local shift = view.shift
	starsBox.Visible = shift ~= nil and view.state ~= "over"
	if shift then
		local count = Stars.count(shift.map, shift.time, shift.crashes)
		local par = Stars.PAR[shift.map]
		local lit = { true, count >= 2 and shift.crashes <= Stars.CRASHES, count >= 2 and shift.time <= par }
		for i, star in held do
			star.TextColor3 = if lit[i] then low else Color3.fromRGB(82, 92, 124)
		end
		-- На телефоне надписи крупные и рядом кнопка «В меню»: там только время.
		local small = phone and gui.AbsoluteSize.X < 900
		setText(heldWords, if small then `{math.floor(shift.time)}/{par} с` else `{math.floor(shift.time)}/{par} с · аварии {shift.crashes}/{Stars.CRASHES}`)
	end
	updateBattery(view.battery)
	-- Последние секунды: таймер мягко бьётся, как сердце.
	local hurry = view.state == "drive" and view.battery > 0 and view.battery <= 6
	timerScale.Scale = if hurry then 1.06 + 0.1 * math.sin(view.battery * math.pi * 2) else 1
	-- Только самое нужное: длинный текст во время езды никто не читает.
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local words
	if view.state == "over" and view.race then
		if view.battery > 0 then
			words = "Финиш!" .. "\nЖдём остальных"
		else
			words = "Батарея села" .. (if touch then "\nКоснись: дальше один" elseif Pad.using then "\nY: дальше один" else "\nR: дальше один")
		end
	elseif view.state == "over" then
		words = (if view.battery > 0 then "Смена закончена" else "Батарея села")
			.. (if touch then "\nКоснись: ещё раз" elseif Pad.using then "\nY: ещё раз" else "\nR: ещё раз")
	elseif view.state == "cheer" then
		words = if view.said then `{view.name}\n{view.said}` else "Доставлено!"
	elseif view.state == "boom" then
		words = `Взрыв! Заново, −{Config.RetryCost} с`
	else
		words = `{view.name} · {view.routeIndex}/{view.routeCount}`
		if view.crashes > 0 then
			words ..= `\nУдары: {view.crashes}/{Config.MaxCrashes}`
		end
		if view.state == "ready" and not view.hint then
			words ..= if touch then "\nКоснись: поехали" elseif Pad.using then "\nA: газ · B: тормоз · X: рывок" elseif view.mouse then "\nВеди курсор · M: клавиши" else "\nW: газ · A/D: поворот · S: тормоз"
		end
	end
	setText(label, words)
end

return Ui
