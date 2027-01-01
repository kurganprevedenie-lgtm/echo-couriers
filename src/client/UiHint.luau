-- Подсказка в поездке: нарисованные клавиши или пальцы и пара слов. Что показать, решает Lesson.luau.
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Level = require(game:GetService("ReplicatedStorage").Shared.Level)
local rgb = Color3.fromRGB
local INK, CREAM, MINT, RED = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(255, 105, 125)

-- keys: что нарисовать на кнопках, text: не длиннее одной строки
type Hint = { keys: { string }?, text: string, color: Color3?, sides: boolean? }
local HINTS: { [string]: Hint } = {
	go = { keys = { "W" }, text = "Держи газ!" },
	turn = { keys = { "A", "D" }, text = "Поворот" },
	echo = { text = "Это эхо. Так ехал ты! Не врежься" },
	goal = { text = "Вези к зелёной стрелке" },
	cell = { text = "" }, -- секунды у каждой карты свои, текст ниже
	dash = { keys = { "W", "W" }, text = "Дважды: рывок!" },
	trick = { text = "Проедь впритирку к эху: монеты!" },
	hit = { text = `Ой! {Config.MaxCrashes} ударов, и взрыв`, color = RED },
}
local TOUCH: { [string]: Hint } = {
	go = { text = "Коснись экрана: поехали!" },
	turn = { text = "Держи палец слева или справа", sides = true },
	brake = { text = "Два пальца сразу: тормоз", sides = true },
}

local PAD: { [string]: Hint } = {
	go = { keys = { "A" }, text = "Держи газ!" },
	turn = { text = "Левый стик: поворот" },
	dash = { keys = { "X" }, text = "Рывок!" },
}
local MOUSE: { [string]: Hint } = {
	go = { text = "Веди курсор: робот едет сам" },
	turn = { text = "Курсор задаёт направление" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "HintUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end
local function edge(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.ApplyStrokeMode = color, thickness, Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end
local function label(parent: Instance, text: string, size: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Text, l.TextSize, l.TextColor3, l.Font = 1, text, size, color, Enum.Font.GothamBlack
	l.Size = UDim2.fromScale(1, 1)
	l.Parent = parent
	return l
end

-- Большие полупрозрачные стрелки: какой край экрана куда поворачивает.
local sides: { TextLabel } = {}
for i, arrow in { "‹", "›" } do
	local side = Instance.new("TextLabel")
	side.Name = "Side"
	side.AnchorPoint = Vector2.new(0.5, 0.5)
	side.Position = UDim2.fromScale(if i == 1 then 0.13 else 0.87, 0.5)
	side.Size = UDim2.fromOffset(96, 96)
	side.BackgroundColor3, side.BackgroundTransparency = MINT, 0.35
	side.Text, side.TextSize, side.TextColor3, side.Font = arrow, 78, INK, Enum.Font.GothamBlack
	corner(side, 48)
	edge(side, INK, 4)
	side.Parent = gui
	sides[i] = side
end

local pill = Instance.new("Frame")
pill.Name = "Pill"
pill.AnchorPoint = Vector2.new(0.5, 0.5)
pill.Position = UDim2.fromScale(0.5, 0.63)
pill.BackgroundColor3, pill.BorderSizePixel = INK, 0
pill.Parent = gui
corner(pill, 18)
local rim = edge(pill, MINT, 3)
local scale = Instance.new("UIScale")
scale.Parent = pill
local caps: { Frame } = {}
for i = 1, 2 do
	local cap = Instance.new("Frame")
	cap.Name = "Key"
	cap.Position, cap.Size = UDim2.fromOffset(12 + (i - 1) * 48, 9), UDim2.fromOffset(42, 40)
	cap.BackgroundColor3, cap.BorderSizePixel = CREAM, 0
	corner(cap, 9)
	label(cap, "", 24, INK).Name = "Letter"
	cap.Parent = pill
	caps[i] = cap
end
local words = label(pill, "", 22, CREAM)

local UiHint = {}
local shown = ""

local function draw(hint: Hint)
	local keys = hint.keys or {}
	for i, cap in caps do
		cap.Visible = keys[i] ~= nil
		if keys[i] then
			(cap :: any).Letter.Text = keys[i]
		end
	end
	for _, side in sides do
		side.Visible = hint.sides == true
	end
	local left = #keys * 48
	local width = (utf8.len(hint.text) or 0) * 14 + 36
	pill.Size = UDim2.fromOffset(left + width, 58)
	words.Position, words.Size = UDim2.fromOffset(left, 0), UDim2.fromOffset(width, 58)
	words.Text = hint.text
	rim.Color = hint.color or MINT
end

-- Каждый кадр: подсказка или nil. Клавиши слегка нажимаются, чтобы было понятно без чтения.
function UiHint.update(step: string?, touch: boolean, now: number, pad: boolean?, mouse: boolean?)
	HINTS.cell.text = `Кружок на полу: +{Config.CellBonus} секунд`
	local hint = if step then (if touch then TOUCH[step] elseif pad then PAD[step] elseif mouse then MOUSE[step] else nil) or HINTS[step] else nil
	gui.Enabled = hint ~= nil
	if not hint then
		shown = ""
		return
	end
	local key = step .. (if touch then "+" elseif pad then "p" elseif mouse then "m" else "")
	if key ~= shown then
		shown = key
		draw(hint)
	end
	local size = gui.AbsoluteSize
	scale.Scale = math.clamp(math.min(size.X / 520, size.Y / (if touch then 380 else 560)), 0.6, 1.25)
	-- «W W» нажимаются вместе, «A» и «D» по очереди.
	local together = step == "dash"
	for i, cap in caps do
		local beat = math.sin(now * (if together then 9 else 5) + (if together then 0 else (i - 1) * math.pi))
		cap.Position = UDim2.fromOffset(12 + (i - 1) * 48, 9 + math.max(beat, 0) * 4)
	end
	for i, side in sides do
		side.BackgroundTransparency = 0.4 + 0.2 * math.sin(now * 5 + (if step == "brake" then 0 else (i - 1) * math.pi))
	end
end

return UiHint
