local Input = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local UiPets = require(script.Parent:WaitForChild("UiPets"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Lesson = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Lesson"))

local Menu = {}

-- Карты в меню «Уровни», id из Level.luau. ready = false: кнопка серая.
local LEVELS = {
	{ id = "dock", name = "Док 7", ready = true },
	{ id = "moscow", name = "Москва", ready = true },
	{ id = "garden", name = "Садовый квартал", ready = true },
	{ id = "abyss", name = "Abyss 8", ready = true },
	{ id = "village", name = "Деревня", ready = true },
	{ id = "kitchen", name = "Ночная кухня", ready = true },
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

-- Возвращает, выбрал ли игрок гонку, и id карты. Гонка всегда на «Доке 7».
function Menu.show(bag: Frame, panel): (boolean, string)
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
	title.TextSize = 26
	title.Text = "ЭХО-КУРЬЕРЫ"
	title.Parent = pocket

	local rules = Instance.new("TextLabel")
	rules.Name = "Rules"
	rules.BackgroundTransparency = 1
	rules.Position = UDim2.fromOffset(9, 34)
	rules.Size = UDim2.fromOffset(226, 84)
	rules.Font = Enum.Font.GothamMedium
	rules.TextSize = 10
	rules.TextColor3 = cream
	rules.TextWrapped = true
	rules.Text = "Вези посылку по зелёной стрелке.\nТвои прошлые поездки едут рядом и мешают.\nКружок на полу даёт секунды, удар об эхо отнимает.\nПять ударов, и машина взорвётся.\nW: газ, W × 2: рывок, S: тормоз, A/D: поворот, R: на старт\nТелефон: зажми край экрана"
	rules.Visible = false
	rules.Parent = pocket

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
	local help = button("Help", "Как играть", 122, slate, cream)
	local started = Instance.new("BindableEvent")

	local cards = {}
	for i, level in LEVELS do
		local card = button("Level" .. i, if level.ready then level.name else level.name .. " · скоро", 30 + (i - 1) // 2 * 30, if level.ready then mint else slate, if level.ready then ink else cream)
		-- Два столбца: на телефоне в узкие полоски не попасть пальцем.
		card.Parent.Size = UDim2.fromOffset(104, 28)
		card.Parent.Position = UDim2.fromOffset(15 + (i - 1) % 2 * 110, 30 + (i - 1) // 2 * 30)
		card.TextSize = 10
		card.Active = level.ready
		card.AutoButtonColor = level.ready
		card.TextTransparency = if level.ready then 0 else 0.45
		card.Parent.Visible = false
		if level.ready then
			card.Activated:Connect(function()
				started:Fire(false, level.id)
			end)
		end
		cards[i] = card
	end

	-- Звёзды за карту прямо на её кнопке.
	local function drawStars()
		local maps = PetData.view and PetData.view.maps
		for i, level in LEVELS do
			local best = maps and maps[level.id]
			if best then
				cards[i].Text = `{level.name}\n{string.rep("★", best.stars)}{string.rep("☆", 3 - best.stars)}`
			end
		end
	end
	drawStars()
	local starsLink = PetData.changed:Connect(drawStars)

	-- Экраны меню: main, rules и levels. Нижняя кнопка на двух последних возвращает назад.
	local screen = "main"
	local function open(name: string)
		screen = name
		local main = name == "main"
		Sounds.menu(not main)
		rules.Visible = name == "rules"
		for _, action in { start, levels, pets, race, chase } do
			action.Parent.Visible = main
		end
		for _, card in cards do
			card.Parent.Visible = name == "levels"
		end
		title.Text = if name == "rules" then "Как играть" elseif name == "levels" then "УРОВНИ" else "ЭХО-КУРЬЕРЫ"
		title.TextSize = if main then 26 else 17
		title.Size = UDim2.new(1, 0, 0, if main then 46 elseif name == "rules" then 34 else 30)
		help.Text = if main then "Как играть" else "Назад"
	end
	levels.Activated:Connect(function()
		open("levels")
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
	help.Activated:Connect(function()
		open(if screen == "main" then "rules" else "main")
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
	local newcomer = Lesson.newcomer(PetData.view)
	menu.Visible = not newcomer
	TweenService:Create(menu, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()
	local wantsRace, level = nil, nil
	if not newcomer then
		wantsRace, level = started.Event:Wait()
	end
	Sounds.start()
	keyboard:Disconnect()
	starsLink:Disconnect()
	started:Destroy()
	gui:Destroy()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, showPlayers)
	return wantsRace == true, level or "dock"
end

return Menu
