local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local UiPets = require(script.Parent:WaitForChild("UiPets"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local UiGuide = require(script.Parent:WaitForChild("UiGuide"))
local UiFriends = require(script.Parent:WaitForChild("UiFriends"))
local UiRating = require(script.Parent:WaitForChild("UiRating"))
local MenuScene = require(script.Parent:WaitForChild("MenuScene"))
local Language = require(script.Parent:WaitForChild("Language"))
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local DoorModel = require(Shared:WaitForChild("DoorModel"))
local Lesson = require(Shared:WaitForChild("Lesson"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Level = require(Shared:WaitForChild("Level"))
local Twist = require(Shared:WaitForChild("Twist"))

local Menu = {}

-- Карты в меню «Уровни», id из Level.luau. ready = false: кнопка серая.
-- top, bottom: небо карты на карточке, ground: земля, pet: легендарный питомец этой карты.
local function sky2(r1, g1, b1, r2, g2, b2)
	return Color3.fromRGB(r1, g1, b1), Color3.fromRGB(r2, g2, b2)
end
local LEVELS = {
	{ id = "dock", name = "Док 7", ready = true, pet = "zvezdoryk", ground = Color3.fromRGB(62, 82, 140), sky = { sky2(28, 34, 92, 70, 120, 200) } },
	{ id = "moscow", name = "Москва", ready = true, pet = "zharptica", ground = Color3.fromRGB(238, 244, 255), sky = { sky2(120, 110, 190, 255, 175, 130) } },
	{ id = "garden", name = "Садовый квартал", ready = true, pet = "cvetorog", ground = Color3.fromRGB(125, 200, 95), sky = { sky2(110, 200, 255, 225, 250, 215) } },
	{ id = "abyss", name = "Abyss 8", ready = true, pet = "leviafan", ground = Color3.fromRGB(50, 120, 140), sky = { sky2(12, 50, 95, 40, 165, 175) } },
	{ id = "village", name = "Деревня", ready = true, pet = "gorynych", ground = Color3.fromRGB(165, 185, 90), sky = { sky2(255, 190, 110, 255, 235, 180) } },
	{ id = "kitchen", name = "Ночная кухня", ready = true, pet = "tortozavr", ground = Color3.fromRGB(205, 150, 105), sky = { sky2(45, 35, 85, 215, 125, 95) } },
	{ id = "attic", name = "Чердак после полуночи", ready = true, pet = "grifon", ground = Color3.fromRGB(142, 101, 92), sky = { sky2(30, 32, 84, 150, 105, 160) } },
	{ id = "mine", name = "Шахта самоцветов", ready = true, pet = "zvezdoryk", ground = Color3.fromRGB(96, 92, 128), sky = { sky2(36, 28, 74, 130, 90, 200) } }, -- питомец пока с «Дока 7»: у шахты своих нет
	{ id = "aul", name = "Аул над облаками", ready = true, pet = "gorynych", ground = Color3.fromRGB(126, 168, 92), sky = { sky2(112, 158, 220, 255, 206, 160) } }, -- питомец пока из «Деревни»: у аула своих нет
	{ id = "iceport", name = "Ледяной порт", ready = true, pet = "avrora", ground = Color3.fromRGB(205, 224, 244), sky = { sky2(46, 60, 128, 235, 165, 195) } },
	{ id = "volcano", name = "Остров Вулкан", ready = true, pet = "vulkasha", ground = Color3.fromRGB(226, 192, 132), sky = { sky2(150, 80, 140, 255, 170, 100) } },
	{ id = "airport", name = "Птичий аэропорт", ready = true, pet = "turbin", ground = Color3.fromRGB(166, 178, 196), sky = { sky2(84, 152, 226, 196, 232, 252) } },
	{ id = "lunapark", name = "Луна-парк на Луне", ready = true, pet = "galaktion", ground = Color3.fromRGB(176, 166, 206), sky = { sky2(36, 28, 88, 150, 96, 190) } },
}

local function gradient(frame, top, bottom)
	local tint = Instance.new("UIGradient")
	tint.Color = ColorSequence.new(top, bottom)
	tint.Rotation = 90
	tint.Parent = frame
end

local function sky(gui, panel)
	local background = panel(gui, "Space", 0, 0, 0, 0, Color3.new(1, 1, 1), 0)
	background.Size = UDim2.fromScale(1, 1)
	gradient(background, Color3.fromRGB(13, 19, 49), Color3.fromRGB(41, 97, 136))
	local random = Random.new(7)
	for i = 1, 115 do
		local size = random:NextInteger(1, 3)
		local star = panel(background, "Star", 0, 0, size, size, Color3.new(1, 1, 1), 2)
		star.Position = UDim2.fromScale(random:NextNumber(), random:NextNumber())
		star.BackgroundTransparency = random:NextNumber(0.15, 0.7)
		if i % 12 == 0 then
			panel(star, "Ray", -4, 0, 10, 2, star.BackgroundColor3, 1)
			panel(star, "Ray", 0, -4, 2, 10, star.BackgroundColor3, 1)
		end
	end
	local planet = panel(background, "Horizon", 0, 0, 0, 0, Color3.new(1, 1, 1), 0)
	planet.AnchorPoint = Vector2.new(0.5, 0)
	planet.Position = UDim2.fromScale(0.5, 0.76)
	planet.SizeConstraint = Enum.SizeConstraint.RelativeXX
	planet.Size = UDim2.fromScale(1.8, 1.8)
	planet.UICorner.CornerRadius = UDim.new(0.5, 0)
	gradient(planet, Color3.fromRGB(45, 145, 166), Color3.fromRGB(17, 34, 71))
	local rim = Instance.new("UIStroke")
	rim.Color = Color3.fromRGB(130, 237, 226)
	rim.Thickness = 4
	rim.Parent = planet
end

-- Возвращает, выбрал ли игрок гонку, id карты и день, если выбрана «Смена дня».
-- again: игрок вернулся в меню из смены, новичка за руль сами не сажаем.
function Menu.show(bag: Frame, panel, again: boolean?): (boolean, string, number?)
	local gui = Instance.new("ScreenGui")
	gui.Name = "CourierMenu"
	gui.DisplayOrder = 100
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sky(gui, panel)

	-- Берём клапан, ручку и застёжки с той же сумки, что и у шкалы заряда.
	local menu = bag:Clone()
	menu.UIScale:Destroy()
	menu.BatteryPocket:Destroy()
	menu.AnchorPoint = Vector2.new(0.5, 0.5)
	menu.Position = UDim2.fromScale(0.5, 0.52)
	menu.Size = UDim2.fromOffset(264, 216)
	menu.Shell.Size = UDim2.fromOffset(264, 202)
	menu.Canvas.Size = UDim2.fromOffset(256, 194)
	menu.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Parent = menu
	local function fit()
		local size = gui.AbsoluteSize
		scale.Scale = math.min(2.25, size.X / 304, size.Y / 232) -- на низком телефоне сумка почти во весь экран, иначе кнопки мелкие
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local ink = menu.Shell.BackgroundColor3
	local cream = Color3.fromRGB(255, 241, 202)
	local pocket = panel(menu, "Pocket", 10, 55, 244, 151, ink, 11)
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 46)
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = cream
	title.TextSize = 24
	title.Text = "ЭХО-КУРЬЕРЫ"
	title.Parent = pocket

	local function button(name, caption, y, color, textColor)
		local base = panel(pocket, name, 15, y, 214, 23, color:Lerp(ink, 0.45), 8)
		local action = Instance.new("TextButton")
		action.Size = UDim2.new(1, 0, 1, -3)
		action.BackgroundColor3 = color
		action.TextColor3 = textColor
		action.Font = Enum.Font.GothamBold
		action.TextSize = 13
		action.Text = caption
		action.Parent = base
		base.UICorner:Clone().Parent = action
		return action
	end
	local mint, orange, slate = Color3.fromRGB(79, 238, 187), Color3.fromRGB(255, 154, 53), Color3.fromRGB(56, 74, 105)
	local start = button("Start", "Начать смену", 44, mint, ink)
	local levels = button("Levels", "Уровни", 70, Color3.fromRGB(110, 205, 255), ink)
	local race = button("Race", "Гонка", 96, orange, ink)
	-- «Питомцы»: сундуки, коллекция и магазин, кнопка делит строку с уровнями.
	local pets = button("Pets", "Питомцы", 70, Color3.fromRGB(255, 206, 78), ink)
	levels.Parent.Size = UDim2.fromOffset(105, 23)
	pets.Parent.Size = UDim2.fromOffset(105, 23)
	pets.Parent.Position = UDim2.fromOffset(124, 70)
	UiPets.addBadge(pets)
	-- «Облава»: отдельный режим, кнопка делит строку с гонкой.
	local chase = button("Chase", "Облава", 96, Color3.fromRGB(255, 105, 125), ink)
	race.Parent.Size = UDim2.fromOffset(105, 23)
	chase.Parent.Size = UDim2.fromOffset(105, 23)
	chase.Parent.Position = UDim2.fromOffset(124, 96)
	chase.Selectable = false -- с геймпада «Облава» пока не управляется
	-- Рейтинг всех игроков и своя статистика.
	local rating = button("Rating", "Рейтинг", 122, Color3.fromRGB(190, 150, 255), ink)
	local mine = button("Stats", "Статистика", 122, slate, cream)
	rating.Parent.Size = UDim2.fromOffset(105, 23)
	mine.Parent.Size = UDim2.fromOffset(105, 23)
	mine.Parent.Position = UDim2.fromOffset(124, 122)
	-- По бокам от названия: слева памятка «Как играть», справа язык.
	local help = button("Help", "?", 11, slate, cream)
	help.Parent.Position, help.Parent.Size, help.TextSize = UDim2.fromOffset(8, 11), UDim2.fromOffset(34, 24), 16
	local language = button("Language", "", 11, slate, cream)
	language.Parent.Position, language.Parent.Size, language.TextSize = UDim2.fromOffset(202, 11), UDim2.fromOffset(34, 24), 12
	local function drawLanguage()
		language.Text = if Language.english() then "EN" else "RU"
	end
	drawLanguage()
	local languageLink = Players.LocalPlayer:GetAttributeChangedSignal("Lang"):Connect(drawLanguage)
	language.Activated:Connect(function()
		Language.switch()
		Sounds.menu(true)
	end)
	local started = Instance.new("BindableEvent")

	-- Уровни: большие карточки с дверью и главным питомцем карты.
	local page = Instance.new("Frame")
	page.Name = "LevelPage"
	page.BackgroundTransparency = 1
	page.AnchorPoint, page.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	page.Visible = false
	page.Parent = gui
	local pageScale = Instance.new("UIScale")
	pageScale.Parent = page
	local function label(parent, y, height, size, color): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position, l.Size = UDim2.new(0, 10, 0, y), UDim2.new(1, -20, 0, height)
		l.Font, l.TextSize, l.TextColor3 = Enum.Font.GothamBlack, size, color
		l.Parent = parent
		return l
	end
	local heading = label(page, 0, 56, 34, cream)
	heading.Text = "УРОВНИ"
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.Position, back.Size = UDim2.fromOffset(12, 0), UDim2.fromOffset(150, 60)
	back.BackgroundColor3, back.TextColor3 = slate, cream
	back.Font, back.TextSize, back.Text = Enum.Font.GothamBlack, 22, "Назад"
	pocket.UICorner:Clone().Parent = back
	back.Parent = page
	-- Кого игрок уже встретил
	local friends = back:Clone()
	friends.Name, friends.Text = "Friends", "Знакомые"
	friends.BackgroundColor3, friends.TextColor3 = Color3.fromRGB(255, 206, 78), ink
	friends.Parent = page
	friends.Activated:Connect(function()
		page.Visible = false
		UiFriends.show(gui, function()
			page.Visible = true
			Sounds.menu(false)
		end)
		Sounds.menu(true)
	end)

	-- «Смена дня» первой карточкой: сегодняшняя карта с забавным правилом, золотая рамка.
	local day = math.floor(workspace:GetServerTimeNow() / 86400)
	local mapToday, rule = Twist.pick(day, Level.ids)
	local list: { any } = {}
	for _, level in LEVELS do
		if level.id == mapToday then
			local daily = table.clone(level) :: any
			daily.twist = day
			table.insert(list, 1, daily)
		end
		table.insert(list, level)
	end

	local cards = {}
	local pictures = false
	local function drawPictures() -- модели строим, только когда игрок открыл уровни, по одной за кадр
		if pictures then
			return
		end
		pictures = true
		local function draw(i: number, level: any)
			local view = Instance.new("ViewportFrame")
			view.BackgroundTransparency = 1
			view.Size = UDim2.new(1, 0, 1, -52)
			view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(190, 190, 205), Color3.fromRGB(255, 250, 240), Vector3.new(0.5, -1, 1)
			local floor = Instance.new("Part")
			floor.Shape = Enum.PartType.Cylinder
			floor.Anchored, floor.Size, floor.Color, floor.Material = true, Vector3.new(1, 24, 24), level.ground, Enum.Material.SmoothPlastic
			floor.CFrame = CFrame.new(0, -0.5, 3) * CFrame.Angles(0, 0, math.pi / 2)
			floor.Parent = view
			local door = DoorModel.new(level.id)
			PetModel.place(door, CFrame.new(1.9, 0, 1.6) * CFrame.Angles(0, 0.25, 0), { door = CFrame.Angles(0, 0.5, 0) })
			door.model.Parent = view
			local pet = PetModel.new(level.pet, 1.15)
			PetModel.pose(pet, CFrame.new(-2.2, 0, -1) * CFrame.Angles(0, -0.35, 0), 0.4, 0.6)
			pet.model.Parent = view
			local camera = Instance.new("Camera")
			camera.FieldOfView = 30
			camera.CFrame = CFrame.lookAt(Vector3.new(0, 5.2, -14.5), Vector3.new(0, 2.5, 0))
			camera.Parent = view
			view.CurrentCamera = camera
			view.Parent = cards[i].button
		end
		local ready = 0
		local link: RBXScriptConnection
		link = RunService.RenderStepped:Connect(function()
			ready += 1
			if ready > #list or not gui.Parent then -- всё готово или меню уже закрыли
				link:Disconnect()
				return
			end
			draw(ready, list[ready])
		end)
	end
	for i, level in list do
		local card = Instance.new("TextButton")
		card.Name = "Level" .. i
		card.Text = ""
		card.BackgroundColor3 = Color3.new(1, 1, 1)
		card.ClipsDescendants = true
		gradient(card, level.sky[1], level.sky[2])
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 20)
		corner.Parent = card
		local rim = Instance.new("UIStroke")
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Color, rim.Thickness = if level.twist then Color3.fromRGB(255, 206, 78) else cream, if level.twist then 8 else 4
		rim.Parent = card
		local bar = panel(card, "Bar", 0, 0, 0, 0, ink, 0)
		bar.Position, bar.Size, bar.ZIndex = UDim2.new(0, 0, 1, -58), UDim2.new(1, 0, 0, 58), 2
		local name = label(bar, 3, 30, 22, cream)
		name.Text, name.ZIndex = if level.twist then `Смена дня: {rule.name}` else level.name, 3
		local stars = label(bar, 31, 24, 20, Color3.fromRGB(255, 206, 78))
		stars.Text, stars.ZIndex = if level.twist then level.name else "☆☆☆", 3
		card.Parent = page
		card.Active = level.ready
		card.Activated:Connect(function()
			if level.ready then
				started:Fire(false, level.id, level.twist)
			end
		end)
		cards[i] = { button = card, stars = stars }
	end
	-- Столбцов столько, чтобы карточки вышли крупнее: стоймя обычно два, лёжа четыре. В узкие полоски не попасть пальцем.
	local function fitCards()
		local size = gui.AbsoluteSize
		local columns, best = 2, 0
		for n = 2, 4 do
			local fits = math.min(size.X / (n * 312 + 36), size.Y / (98 + math.ceil(#list / n) * 232), 1.6)
			if fits > best then
				columns, best = n, fits
			end
		end
		local rows = math.ceil(#list / columns)
		local width, height = columns * 312 + 12, 74 + rows * 232
		page.Size = UDim2.fromOffset(width, height)
		friends.Position = UDim2.fromOffset(width - 162, 0)
		pageScale.Scale = math.min(size.X / (width + 24), size.Y / (height + 24), 1.6)
		for i, card in cards do
			card.button.Position = UDim2.fromOffset(12 + (i - 1) % columns * 312, 74 + (i - 1) // columns * 232)
			card.button.Size = UDim2.fromOffset(300, 220)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCards)

	-- Звёзды за карту прямо на её кнопке.
	local function drawStars()
		local maps = PetData.view and PetData.view.maps
		for i, level in list do
			local best = maps and maps[level.id]
			if level.twist then
				local mine = PetData.view and PetData.view.twist
				if mine and mine.day == day and mine.time > 0 then
					cards[i].stars.Text = `Рекорд дня: {string.format("%.1f", mine.time)} с`
				end
			elseif best then
				cards[i].stars.Text = string.rep("★", best.stars) .. string.rep("☆", 3 - best.stars)
			end
		end
	end
	drawStars()
	local starsLink = PetData.changed:Connect(drawStars)

	-- Экраны меню: сумка, памятка по управлению и уровни.
	local screen = "main"
	local open: (string) -> ()
	local closePage: (() -> ())? = nil -- рейтинг или статистика поверх меню
	local guide = UiGuide.create(gui, function()
		open("main")
	end)
	open = function(name: string)
		screen = name
		if closePage then
			closePage()
			closePage = nil
		end
		if name == "rating" or name == "stats" then
			closePage = (if name == "rating" then UiRating.board else UiRating.stats)(gui, function()
				open("main")
			end)
		end
		local main = name == "main"
		Sounds.menu(not main)
		menu.Visible, page.Visible, guide.Visible = main, name == "levels", name == "rules"
		if name == "levels" then
			drawPictures()
			fitCards()
			local full = pageScale.Scale
			pageScale.Scale = full * 0.86
			TweenService:Create(pageScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = full }):Play()
		end
	end
	levels.Activated:Connect(function()
		open("levels")
	end)
	back.Activated:Connect(function()
		open("main")
	end)
	pets.Activated:Connect(function()
		UiPets.show()
	end)
	start.Activated:Connect(function()
		started:Fire()
	end)
	race.Activated:Connect(function()
		started:Fire(true)
	end)
	chase.Activated:Connect(function()
		started:Fire(false, "chase")
	end)
	rating.Activated:Connect(function()
		open("rating")
	end)
	mine.Activated:Connect(function()
		open("stats")
	end)
	help.Activated:Connect(function()
		open("rules")
	end)
	local keyboard = Input.InputEnded:Connect(function(input, processed)
		if processed or UiPets.open or input.KeyCode ~= Enum.KeyCode.Return then
			return
		end
		if screen ~= "main" then
			open("main")
		else
			started:Fire()
		end
	end)
	-- Список игроков может закрывать заголовок на узких экранах.
	local showPlayers = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	gui.Parent = bag.Parent.Parent
	fit()
	-- Новичок сразу садится за руль, без меню. Ждём ответа сервера недолго: не ответил, показываем меню.
	menu.Visible = false
	local waitUntil = os.clock() + 2.5
	while not PetData.view and os.clock() < waitUntil do
		task.wait()
	end
	local newcomer = not again and Lesson.newcomer(PetData.view)
	menu.Visible = not newcomer
	local stopScene = if newcomer then nil else MenuScene.new(gui.Space)
	bag.Parent.Parent:SetAttribute("MenuReady", true) -- заставка загрузки уходит: src/first
	TweenService:Create(menu, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()
	local wantsRace, level, twist = nil, nil, nil
	if not newcomer then
		wantsRace, level, twist = started.Event:Wait()
	end
	if stopScene then
		stopScene()
	end
	Sounds.start()
	keyboard:Disconnect()
	starsLink:Disconnect()
	languageLink:Disconnect()
	if closePage then
		closePage()
	end
	started:Destroy()
	gui:Destroy()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, showPlayers)
	return wantsRace == true, level or "dock", twist
end

return Menu
