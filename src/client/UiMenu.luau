local Input = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local Menu = {}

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

-- Возвращает true, если игрок выбрал гонку.
function Menu.show(bag: Frame, panel): boolean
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
		scale.Scale = math.min(2.25, size.X / 304, size.Y / 282)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local ink = menu.Shell.BackgroundColor3
	local cream = Color3.fromRGB(255, 241, 202)
	local pocket = panel(menu, "Pocket", 10, 55, 244, 151, ink, 11)
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 49)
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = cream
	title.TextSize = 26
	title.Text = "ЭХО-КУРЬЕРЫ"
	title.Parent = pocket

	local rules = Instance.new("TextLabel")
	rules.Name = "Rules"
	rules.BackgroundTransparency = 1
	rules.Position = UDim2.fromOffset(9, 34)
	rules.Size = UDim2.fromOffset(226, 73)
	rules.Font = Enum.Font.GothamMedium
	rules.TextSize = 10
	rules.TextColor3 = cream
	rules.TextWrapped = true
	rules.Text = "Довези посылку до светящейся точки.\nТвои прошлые поездки станут эхом.\nКружок по пути даёт секунды, удар об эхо отнимает.\nС каждым ударом едешь медленнее, после пятого взрыв.\nГонка: побеждает тот, кто первым развезёт всё.\nW — газ, A/D — поворот, S — тормоз, R — на старт (−2 с).\nНа телефоне зажми край экрана для поворота, оба края для торможения."
	rules.Visible = false
	rules.Parent = pocket

	local function button(name, caption, y, color, textColor)
		local base = panel(pocket, name, 15, y, 214, 30, color:Lerp(ink, 0.45), 8)
		local action = Instance.new("TextButton")
		action.Size = UDim2.new(1, 0, 1, -3)
		action.BackgroundColor3 = color
		action.TextColor3 = textColor
		action.Font = Enum.Font.GothamBold
		action.TextSize = 15
		action.Text = caption
		action.Parent = base
		base.UICorner:Clone().Parent = action
		return action
	end
	local start = button("Start", "Начать смену", 46, Color3.fromRGB(79, 238, 187), ink)
	local race = button("Race", "Гонка", 80, Color3.fromRGB(255, 154, 53), ink)
	local help = button("Help", "Как играть", 114, Color3.fromRGB(56, 74, 105), cream)
	local started = Instance.new("BindableEvent")
	local function toggleRules()
		rules.Visible = not rules.Visible
		Sounds.menu(rules.Visible)
		start.Parent.Visible = not rules.Visible
		race.Parent.Visible = not rules.Visible
		title.Text = if rules.Visible then "Как играть" else "ЭХО-КУРЬЕРЫ"
		title.TextSize = if rules.Visible then 17 else 26
		title.Size = UDim2.new(1, 0, 0, if rules.Visible then 34 else 49)
		help.Text = if rules.Visible then "Назад" else "Как играть"
		help.Parent.Position = UDim2.fromOffset(15, 114)
	end
	start.Activated:Connect(function()
		started:Fire()
	end)
	race.Activated:Connect(function()
		started:Fire(true)
	end)
	help.Activated:Connect(toggleRules)
	local keyboard = Input.InputEnded:Connect(function(input, processed)
		if processed or input.KeyCode ~= Enum.KeyCode.Return then
			return
		end
		if rules.Visible then
			toggleRules()
		else
			started:Fire()
		end
	end)
	-- Список игроков может закрывать заголовок на узких экранах.
	local showPlayers = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	gui.Parent = bag.Parent.Parent
	fit()
	TweenService:Create(menu, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()
	local wantsRace = started.Event:Wait() == true
	Sounds.start()
	keyboard:Disconnect()
	started:Destroy()
	gui:Destroy()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, showPlayers)
	return wantsRace
end

return Menu
