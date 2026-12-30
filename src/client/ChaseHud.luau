-- Экран «Облавы»: карточка очков, выбор сложности и итог раунда. Файл графики (klarik9107).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared:WaitForChild("ChaseRules"))
local setText = require(script.Parent:WaitForChild("SetText"))

local rgb = Color3.fromRGB
local CREAM, GOLD, INK, DIM = rgb(255, 241, 202), rgb(255, 206, 78), rgb(23, 30, 50), rgb(74, 82, 112)

local ChaseHud = {}

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function panel(parent: Instance, position: UDim2, size: UDim2, color: Color3): Frame
	local f = Instance.new("Frame")
	f.Position, f.Size = position, size
	f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = color, 0.12, 0
	round(f, 14)
	f.Parent = parent
	return f
end

local function words(parent: Instance, position: UDim2, size: UDim2, height: number, color: Color3, left: boolean?): TextLabel
	local l = Instance.new("TextLabel")
	l.Position, l.Size = position, size
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextSize = height
	l.TextColor3 = color
	l.TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	l.TextWrapped = true
	l.Parent = parent
	return l
end

-- Очки и серия, слева сверху. Возвращает функцию обновления.
function ChaseHud.score(gui: Instance): (Rules.Score, number) -> ()
	local card = panel(gui, UDim2.fromOffset(12, 60), UDim2.fromOffset(190, 74), INK)
	card.Name = "Score"
	local points = words(card, UDim2.fromOffset(14, 6), UDim2.new(1, -28, 0, 30), 26, GOLD, true)
	local streak = words(card, UDim2.fromOffset(14, 36), UDim2.new(1, -28, 0, 20), 15, CREAM, true)
	local line = Instance.new("Frame")
	line.Position, line.Size = UDim2.new(0, 14, 1, -13), UDim2.new(1, -28, 0, 5)
	line.BackgroundColor3, line.BorderSizePixel = DIM, 0
	round(line, 3)
	line.Parent = card
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3, fill.BorderSizePixel = GOLD, 0
	round(fill, 3)
	fill.Parent = line
	return function(score: Rules.Score, clock: number)
		local left = Rules.streakLeft(score, clock)
		setText(points, Rules.write(score.points))
		setText(streak, if left > 0 then `Серия {score.streak} · дальше x{Rules.multiplier(score.streak + 1)}` else "Серии нет")
		fill.Size = UDim2.fromScale(left / (Rules.STREAK_TIME + (score.wait or 0)), 1)
	end
end

-- Плашка события под очками: где идёт и сколько ещё секунд.
local EVENTS = { double = { "очки x2", GOLD }, calm = { "затишье", rgb(130, 240, 160) }, raid = { "облава, очки x1.5", rgb(255, 120, 100) } }
local PLACES = { "Порт", "Рынок", "Завод", "Парк" }
function ChaseHud.event(gui: Instance): ({ kind: string, district: number, till: number }?, number) -> ()
	local card = panel(gui, UDim2.fromOffset(12, 140), UDim2.fromOffset(190, 30), INK)
	card.Name = "Event"
	local label = words(card, UDim2.fromOffset(12, 4), UDim2.new(1, -20, 1, -8), 13, GOLD, true)
	return function(event, clock)
		card.Visible = event ~= nil
		if event then
			local look = EVENTS[event.kind]
			-- Затишье и облава идут по всему городу, двойные очки только в своём районе.
			setText(label, `{if event.kind == "double" then PLACES[event.district] else "Город"}: {look[1]} · {math.max(math.ceil(event.till - clock), 0)}`)
			label.TextColor3 = look[2] :: any
		end
	end
end

-- Полоски над роботом: сколько ещё действуют предметы. Не больше четырёх, самые короткие сверху.
export type Bar = { name: string, color: Color3, share: number }
-- Нижняя жёлтая полоска: рывок перезаряжается, полная и пропала: можно снова.
function ChaseHud.bars(robot: BasePart): ({ Bar }, number?) -> ()
	local gui = Instance.new("BillboardGui")
	gui.Name = "Bars"
	gui.Size = UDim2.fromOffset(112, 74)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 11, 0)
	gui.AlwaysOnTop = true
	gui.Parent = robot
	local rows = {}
	for n = 0, 4 do
		local back = Instance.new("Frame")
		back.Position, back.Size = UDim2.new(0, 0, 1, -14 * (n + 1)), UDim2.new(1, 0, 0, 9)
		back.BackgroundColor3, back.BackgroundTransparency, back.BorderSizePixel, back.Visible = INK, 0.25, 0, false
		round(back, 5)
		back.Parent = gui
		local fill = Instance.new("Frame")
		fill.BorderSizePixel = 0
		round(fill, 5)
		fill.Parent = back
		rows[n] = { back, fill }
	end
	return function(bars: { Bar }, dash: number?)
		table.sort(bars, function(a, b)
			return a.share < b.share
		end)
		for n, row in rows do
			local bar: Bar? = if n > 0 then bars[n] elseif dash then { name = "", color = GOLD, share = dash } else nil
			row[1].Visible = bar ~= nil
			if bar then
				row[2].Size = UDim2.fromScale(math.clamp(bar.share, 0, 1), 1)
				row[2].BackgroundColor3 = bar.color
			end
		end
	end
end

-- Карман: предмет, который можно включить когда нужно. Возвращает функцию: вид, название и цвет, nil прячет.
function ChaseHud.pocket(gui: Instance, use: () -> ()): (string?, Color3?) -> ()
	local b = Instance.new("TextButton")
	b.Name = "Pocket"
	b.AnchorPoint = Vector2.new(0, 1)
	b.Position, b.Size = UDim2.new(0, 12, 1, -20), UDim2.fromOffset(190, 54)
	b.BackgroundColor3, b.BorderSizePixel, b.Text = INK, 0, ""
	round(b, 14)
	b.Parent = gui
	local dot = Instance.new("Frame")
	dot.Position, dot.Size, dot.BorderSizePixel = UDim2.fromOffset(12, 12), UDim2.fromOffset(30, 30), 0
	round(dot, 15)
	dot.Parent = b
	local name = words(b, UDim2.fromOffset(52, 6), UDim2.new(1, -60, 0, 24), 14, CREAM, true)
	local hint = words(b, UDim2.fromOffset(52, 28), UDim2.new(1, -60, 0, 18), 12, GOLD, true)
	hint.Name, hint.Text = "Hint", "Пробел: включить"
	b.Activated:Connect(use)
	return function(item: string?, color: Color3?)
		b.Visible = item ~= nil
		if item and color then
			setText(name, item)
			dot.BackgroundColor3 = color
		end
	end
end

-- Выбор сложности перед стартом. Возвращает функцию: показать ли и какая выбрана.
function ChaseHud.levels(gui: Instance, choose: (number) -> ()): (boolean, number) -> ()
	local row = Instance.new("Frame")
	row.Name = "Levels"
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position, row.Size = UDim2.new(0.5, 0, 1, -24), UDim2.new(0.94, 0, 0, 84)
	row.BackgroundTransparency = 1
	row.Parent = gui
	local most = Instance.new("UISizeConstraint")
	most.MaxSize = Vector2.new(600, 84)
	most.Parent = row
	local buttons: { TextButton } = {}
	for n, level in Rules.LEVELS do
		local b = Instance.new("TextButton")
		b.Position, b.Size = UDim2.new((n - 1) / 3, 5, 0, 0), UDim2.new(1 / 3, -10, 1, 0)
		b.Text = ""
		b.BorderSizePixel = 0
		round(b, 14)
		b.Parent = row
		words(b, UDim2.fromOffset(6, 10), UDim2.new(1, -12, 0, 24), 18, INK).Text = level.name
		words(b, UDim2.fromOffset(8, 36), UDim2.new(1, -16, 0, 40), 12, INK).Text = level.about
		b.Activated:Connect(function()
			choose(n)
		end)
		buttons[n] = b
	end
	return function(visible: boolean, chosen: number)
		row.Visible = visible
		if visible then
			for n, b in buttons do
				b.BackgroundColor3 = if n == chosen then GOLD else CREAM
				b.BackgroundTransparency = if n == chosen then 0 else 0.35
			end
		end
	end
end

-- Выбор водителя над сложностями: стрелки, имя и чем он полезен.
function ChaseHud.crew(gui: Instance, turn: (number) -> ()): (boolean, string, string) -> ()
	local row = Instance.new("Frame")
	row.Name = "Crew"
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position, row.Size = UDim2.new(0.5, 0, 1, -118), UDim2.new(0.94, 0, 0, 54)
	row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = CREAM, 0.1, 0
	round(row, 14)
	row.Parent = gui
	local most = Instance.new("UISizeConstraint")
	most.MaxSize = Vector2.new(420, 54)
	most.Parent = row
	for _, side in { -1, 1 } do
		local b = Instance.new("TextButton")
		b.Name = if side < 0 then "Left" else "Right"
		b.AnchorPoint = Vector2.new(if side < 0 then 0 else 1, 0)
		b.Position, b.Size = UDim2.fromScale(if side < 0 then 0 else 1, 0), UDim2.new(0, 54, 1, 0)
		b.BackgroundColor3, b.BorderSizePixel, b.TextColor3 = GOLD, 0, INK
		b.Font, b.TextSize, b.Text = Enum.Font.GothamBlack, 24, if side < 0 then "<" else ">"
		round(b, 14)
		b.Parent = row
		b.Activated:Connect(function()
			turn(side)
		end)
	end
	local name = words(row, UDim2.fromOffset(58, 6), UDim2.new(1, -116, 0, 22), 17, INK)
	local about = words(row, UDim2.fromOffset(58, 28), UDim2.new(1, -116, 0, 20), 12, INK)
	return function(visible, who, what)
		row.Visible = visible
		if visible then
			setText(name, who)
			setText(about, what)
		end
	end
end

export type Result = { won: boolean, level: string, stars: number, points: number, best: number, record: boolean, rows: { { string } } }

-- Итог раунда посреди экрана. Возвращает функцию: nil прячет карточку.
function ChaseHud.result(gui: Instance, again: () -> ()): (Result?) -> ()
	local card: Frame? = nil
	return function(result: Result?)
		if card then
			card:Destroy()
			card = nil
		end
		if not result then
			return
		end
		local height = 214 + #result.rows * 26
		local made = panel(gui, UDim2.fromScale(0.5, 0.5), UDim2.new(0.9, 0, 0, height), INK)
		made.Name = "Result"
		made.AnchorPoint = Vector2.new(0.5, 0.5)
		made.BackgroundTransparency = 0.04
		made.ZIndex = 10
		card = made
		local most = Instance.new("UISizeConstraint")
		most.MaxSize = Vector2.new(400, height)
		most.Parent = made
		words(made, UDim2.fromOffset(12, 14), UDim2.new(1, -24, 0, 30), 24, CREAM).Text = if result.won then "Все посылки на складе!" else "Поймали!"
		for n = 1, 3 do
			local star = words(made, UDim2.new(0.5, (n - 2) * 58 - 28, 0, 44), UDim2.fromOffset(56, 52), if n == 2 then 52 else 42, if n <= result.stars then GOLD else DIM)
			star.Text = "★"
		end
		words(made, UDim2.fromOffset(12, 98), UDim2.new(1, -24, 0, 34), 30, GOLD).Text = Rules.write(result.points)
		words(made, UDim2.fromOffset(12, 130), UDim2.new(1, -24, 0, 18), 14, if result.record then rgb(130, 240, 160) else CREAM).Text =
			if result.record then `Новый рекорд! {result.level}` else `Рекорд: {Rules.write(result.best)} · {result.level}`
		for n, row in result.rows do
			local y = 130 + n * 26
			words(made, UDim2.fromOffset(28, y), UDim2.new(0.6, 0, 0, 22), 15, CREAM, true).Text = row[1]
			local value = words(made, UDim2.new(1, -128, 0, y), UDim2.fromOffset(100, 22), 15, CREAM)
			value.Text = row[2]
			value.TextXAlignment = Enum.TextXAlignment.Right
		end
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.Position, b.Size = UDim2.new(0.5, 0, 1, -12), UDim2.new(1, -56, 0, 42)
		b.BackgroundColor3, b.TextColor3, b.BorderSizePixel = GOLD, INK, 0
		b.Font, b.TextSize, b.Text = Enum.Font.GothamBlack, 18, "Ещё раз (R)"
		b.Name = "Again"
		round(b, 12)
		b.Parent = made
		b.Activated:Connect(again)
	end
end

return ChaseHud
