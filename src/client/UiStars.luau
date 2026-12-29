-- Итог смены: три звезды, время и рекорд. Числа приходят с сервера (Stars.luau).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Stars = require(Shared:WaitForChild("Stars"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb = Color3.fromRGB
local INK, CREAM, GOLD, DIM, MINT = rgb(23, 30, 50), rgb(255, 241, 202), rgb(255, 206, 78), rgb(62, 76, 108), rgb(79, 238, 187)

local gui = Instance.new("ScreenGui")
gui.Name = "StarsUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint, card.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.44)
card.Size = UDim2.fromOffset(400, 196)
card.BackgroundColor3, card.BorderSizePixel = INK, 0
card.BackgroundTransparency = 0.08
card.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 22)
corner.Parent = card
local cardScale = Instance.new("UIScale")
cardScale.Parent = card

local function label(x: number, y: number, w: number, h: number, size: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position, l.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	l.Font, l.TextSize, l.TextColor3 = Enum.Font.GothamBlack, size, color
	l.Parent = card
	return l
end

local icons: { { label: TextLabel, scale: UIScale } } = {}
local reasons: { TextLabel } = {}
for i = 1, 3 do
	local x = 200 + (i - 2) * 122
	local star = label(x, 54, 100, 90, 84, DIM)
	star.Text = "★"
	local scale = Instance.new("UIScale")
	scale.Parent = star
	icons[i] = { label = star, scale = scale }
	reasons[i] = label(x, 108, 118, 24, 14, CREAM)
end
local timeLabel = label(200, 142, 380, 32, 25, CREAM)
local bonus = label(200, 172, 380, 26, 18, GOLD)

local function seconds(value: number): string
	return string.format("%.1f с", value)
end

local shift: Stars.Shift? = nil
local shown = false
PetData.changed:Connect(function(extra)
	if extra.shift then
		shift = extra.shift
	end
end)

local UiStars = {}

function UiStars.clear()
	shift, shown, gui.Enabled = nil, false, false
end

local function draw(s: Stars.Shift)
	local size = gui.AbsoluteSize
	cardScale.Scale = math.clamp(math.min(size.X / 460, size.Y / 480), 0.6, 1.3)
	local quick = s.time <= Stars.LIMIT
	-- Какие именно звёзды получены: видно, что улучшить в следующий раз.
	local won = { true, quick and s.crashes <= Stars.CRASHES, quick and s.time <= Stars.PAR[s.map] }
	reasons[1].Text = "Всё довёз"
	reasons[2].Text = `Аварий {s.crashes}/{Stars.CRASHES}`
	reasons[3].Text = `До {Stars.PAR[s.map]} с`
	for i, icon in icons do
		icon.label.TextColor3 = DIM
		reasons[i].TextTransparency = if won[i] then 0 else 0.4
		if won[i] then
			task.delay(0.25 + i * 0.3, function()
				if shift ~= s then
					return
				end
				icon.label.TextColor3 = GOLD
				icon.scale.Scale = 1.7
				TweenService:Create(icon.scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
				Sounds.star(i)
			end)
		end
	end
	timeLabel.Text = if s.record then `Рекорд! {seconds(s.time)}` elseif s.before > 0 then `{seconds(s.time)} · рекорд {seconds(s.before)}` else seconds(s.time)
	timeLabel.TextColor3 = if s.record then MINT else CREAM
	bonus.Text = if s.coins > 0 then `Новые звёзды: +{s.coins} монет` else ""
end

-- Каждый кадр: можно ли показать итог.
function UiStars.update(visible: boolean)
	local ready = visible and shift ~= nil
	gui.Enabled = ready
	if ready and not shown then
		shown = true
		draw(shift :: Stars.Shift)
	end
end

return UiStars
