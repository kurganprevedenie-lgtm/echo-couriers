-- Экран битвы с боссом (klarik9107): полосы кино, имя босса, здоровье, сердца, подсказки, рывок, итог.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared:WaitForChild("BossRules"))
local setText = require(script.Parent:WaitForChild("SetText"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local rgb, S, O = Color3.fromRGB, UDim2.fromScale, UDim2.fromOffset
local CREAM, GOLD, INK, DIM, RED, GREEN = rgb(255, 241, 202), rgb(255, 206, 78), rgb(23, 30, 50), rgb(74, 82, 112), rgb(255, 74, 92), rgb(96, 255, 176)

local BossHud = {}

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end
local function frame(parent: Instance, position: UDim2, size: UDim2, color: Color3, alpha: number, radius: number?): Frame
	local f = Instance.new("Frame")
	f.Position, f.Size, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = position, size, color, alpha, 0
	if radius then
		round(f, radius)
	end
	f.Parent = parent
	return f
end
local function words(parent: Instance, position: UDim2, size: UDim2, height: number, color: Color3, kind: string?): any
	local l: any = Instance.new((kind or "TextLabel") :: any)
	l.Position, l.Size, l.TextSize, l.TextColor3 = position, size, height, color
	l.BackgroundTransparency, l.BorderSizePixel, l.Text = 1, 0, ""
	l.Font = Enum.Font.GothamBlack
	l.TextWrapped = true
	l.TextStrokeColor3, l.TextStrokeTransparency = INK, 0.4
	l.Parent = parent
	return l
end

-- need: сколько ударов в каждой фазе
function BossHud.new(boss: any, need: number): any
	local a, b = rgb(boss.a[1], boss.a[2], boss.a[3]), rgb(boss.b[1], boss.b[2], boss.b[3])
	local gui = Instance.new("ScreenGui")
	gui.Name = "BossUi"
	gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = false, true, 40
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local hud: any = { gui = gui }

	-- кино
	local flash = frame(gui, S(0, 0), S(1, 1), rgb(0, 0, 0), 1)
	flash.ZIndex = 1
	local top = frame(gui, S(0, 0), S(1, 0), rgb(0, 0, 0), 0)
	local bottom = frame(gui, S(0, 1), S(1, 0), rgb(0, 0, 0), 0)
	top.ZIndex, bottom.ZIndex = 2, 2
	bottom.AnchorPoint = Vector2.new(0, 1)

	-- всё остальное тянется под размер экрана
	local board = frame(gui, S(0, 0), S(1, 1), INK, 1)
	board.ZIndex = 5
	local scale = Instance.new("UIScale")
	scale.Parent = board

	local alarm = words(board, S(0, 0.4), S(1, 0.12), 46, RED)
	local alarmLine = words(board, S(0, 0.52), S(1, 0.07), 22, CREAM)

	-- карточка имени въезжает сбоку
	local card = frame(board, S(-1, 0.62), O(620, 128), INK, 0.12, 18)
	local stripe = frame(card, O(0, 0), UDim2.new(0, 14, 1, 0), a, 0, 6)
	stripe.ZIndex = 2
	local name = words(card, O(34, 10), O(570, 50), 42, GOLD)
	local title = words(card, O(34, 58), O(570, 24), 19, CREAM)
	local cry = words(card, O(34, 84), O(570, 36), 17, b)
	for _, l in { name, title, cry } do
		l.TextXAlignment = Enum.TextXAlignment.Left
	end
	name.Text, title.Text, cry.Text = boss.name, boss.title, `«{boss.cry}»`

	-- здоровье: три части по фазам, в каждой деления
	local bar = frame(board, UDim2.new(0.5, -260, 0, 40), O(520, 58), INK, 0.2, 16)
	local barName = words(bar, O(0, 4), UDim2.new(1, 0, 0, 24), 19, CREAM)
	barName.Text = boss.name
	local pips: { Frame } = {}
	local total = Rules.PHASES * need
	local wide = (520 - 28 - (Rules.PHASES - 1) * 10) / total
	for i = 1, total do
		local phase = math.floor((i - 1) / need)
		table.insert(pips, frame(bar, O(14 + (i - 1) * wide + phase * 10, 32), O(wide - 4, 16), a, 0, 5))
	end
	local lastLeft, blink, from, to = total, 0, 0, 0
	local hearts: { any } = {}
	for i = 1, Rules.MAX_HEARTS do
		local l = words(board, UDim2.new(0.5, 0, 0, 104), O(38, 38), 34, RED)
		l.Text = "♥"
		hearts[i] = l
	end
	local tip = words(board, S(0.22, 0.74), S(0.56, 0.18), 24, CREAM)
	local shout = words(board, S(0, 0.37), S(1, 0.16), 60, GOLD)
	local shoutTime = 0

	local dash = words(board, UDim2.new(1, -176, 1, -176), O(136, 136), 22, CREAM, "TextButton")
	dash.BackgroundTransparency, dash.BackgroundColor3, dash.AutoButtonColor = 1, INK, false
	round(dash, 68)
	-- Кружок наливается зелёным снизу вверх: полный значит рывок готов.
	local fill = Instance.new("UIGradient")
	fill.Rotation = -90
	local face = frame(dash, S(0, 0), S(1, 1), Color3.new(1, 1, 1), 0.1, 68)
	face.Active = false
	fill.Parent = face -- отдельная рамка: градиент красит и текст, если повесить его на кнопку
	local dashWord = words(dash, S(0, 0), S(1, 1), 22, CREAM)
	dashWord.ZIndex = 2
	local filled = -1
	local ring = Instance.new("UIStroke")
	ring.Thickness, ring.Color, ring.ApplyStrokeMode = 6, GREEN, Enum.ApplyStrokeMode.Border
	ring.Parent = dash
	dashWord.Text = "РЫВОК"
	hud.dash = dash

	-- поражение
	local panel = frame(board, UDim2.new(0.5, -270, 0.5, -130), O(540, 260), INK, 0.06, 24)
	panel.Visible = false
	local panelTitle = words(panel, O(20, 22), O(500, 44), 34, GOLD)
	local panelLine = words(panel, O(30, 72), O(480, 70), 20, CREAM)
	local again = words(panel, O(30, 164), O(235, 70), 22, INK, "TextButton")
	local go = words(panel, O(275, 164), O(235, 70), 22, CREAM, "TextButton")
	for _, x in { again, go } do
		x.BackgroundTransparency, x.TextStrokeTransparency = 0, 1
		round(x, 16)
	end
	again.BackgroundColor3, go.BackgroundColor3 = GREEN, DIM
	hud.again, hud.go = again, go

	-- победа
	local trophy = frame(board, UDim2.new(0.5, -300, 0, 40), O(600, 150), INK, 0.1, 22)
	trophy.Visible = false
	local cup = words(trophy, O(16, 20), O(110, 110), 76, GOLD)
	cup.Text = "🏆"
	local won = words(trophy, O(130, 20), O(450, 40), 30, GOLD)
	won.Text = "Новый друг!"
	local wonName = words(trophy, O(130, 60), O(450, 28), 22, CREAM)
	wonName.Text = boss.name
	local thanks = words(trophy, O(130, 90), O(450, 48), 18, GREEN)
	thanks.Text = `«{boss.thanks}»`

	function hud.shout(text: string, color: Color3?, seconds: number?)
		shout.Text = text
		shout.TextColor3 = color or GOLD
		shoutTime = seconds or 1.4
	end
	function hud.tip(text: string)
		setText(tip, text)
	end
	-- Вспышка или темнота на весь экран.
	function hud.cover(color: Color3, alpha: number)
		flash.BackgroundColor3 = color
		flash.BackgroundTransparency = alpha
	end
	function hud.lost(tired: boolean, last: boolean, tries: number)
		panel.Visible = tired
		if tired then
			panelTitle.Text = "Искры кончились!"
			panelLine.Text = if last then "Босс тоже устал: осталось чуть-чуть. Попробуем ещё раз с этого места?" else "Ничего страшного. Начнём с этого же места, сердец будет больше."
			setText(again, `Ещё раз ({tries} ♥)`)
			setText(go, "Ехать дальше")
		end
	end
	function hud.won(visible: boolean)
		trophy.Visible = visible
	end

	-- view: letter 0..1, alarm 0..1, card 0..1, fight, hp, phase, hearts, dash 0..1 готовность, time
	function hud.update(dt: number, view: any)
		local size = gui.AbsoluteSize
		scale.Scale = math.clamp(math.min(size.X / 760, size.Y / 430), 0.55, 1.3)
		board.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
		top.Size, bottom.Size = S(1, view.letter * 0.11), S(1, view.letter * 0.11)
		alarm.Visible, alarmLine.Visible = view.alarm > 0, view.alarm > 0
		if view.alarm > 0 then
			setText(alarm, "ТРЕВОГА!")
			setText(alarmLine, "Помехи разбудили кого-то очень большого")
			alarm.TextTransparency = if calm() then 0 else 0.3 + 0.3 * math.sin(view.time * 14)
		end
		card.Visible = view.card > 0
		local u = 1 - (1 - math.clamp(view.card, 0, 1)) ^ 3
		card.Position = UDim2.new(-0.8 + 0.85 * u, 0, 0.62, 0)
		local play = view.fight and not panel.Visible
		bar.Visible, dash.Visible, tip.Visible = play, play, play
		local left = (Rules.PHASES - view.phase) * need + view.hp
		if view.fight and left < lastLeft then
			blink = 0.5 -- только что сбитые деления вспыхивают белым
			from, to = left + 1, lastLeft
		end
		lastLeft = if view.fight then left else lastLeft
		blink = math.max(blink - dt, 0)
		for i, p in pips do
			p.BackgroundColor3 = if i <= left then (if i > left - view.hp then b else a) else DIM
			p.BackgroundTransparency = if i <= left then 0 else 0.5
			if blink > 0 and i >= from and i <= to then
				p.BackgroundColor3, p.BackgroundTransparency = Color3.new(1, 1, 1), 1 - blink * 2
			end
		end
		for i, l in hearts do
			l.Visible = view.fight and i <= view.max
			l.Position = UDim2.new(0.5, (i - 1 - view.max / 2) * 42, 0, 104)
			l.TextColor3 = if i <= view.hearts then RED else DIM
			l.TextSize = if i <= view.hearts and view.hearts == 1 then 34 + 5 * math.sin(view.time * 8) else 34
		end
		ring.Color = if view.dash >= 1 then GREEN else DIM
		local level = math.floor(math.clamp(view.dash, 0, 1) * 20) / 20
		if level ~= filled then
			filled = level
			fill.Color = if level >= 1 or level <= 0
				then ColorSequence.new(if level >= 1 then rgb(30, 92, 78) else INK)
				else ColorSequence.new({
					ColorSequenceKeypoint.new(0, rgb(44, 120, 98)), ColorSequenceKeypoint.new(level * 0.98, rgb(44, 120, 98)),
					ColorSequenceKeypoint.new(level * 0.98 + 0.01, INK), ColorSequenceKeypoint.new(1, INK),
				})
		end
		dashWord.TextTransparency = if view.dash >= 1 then 0 else 0.55
		shoutTime = math.max(shoutTime - dt, 0)
		shout.Visible = shoutTime > 0
		shout.TextTransparency = math.clamp(1 - shoutTime * 3, 0, 1)
		shout.TextStrokeTransparency = shout.TextTransparency
	end
	function hud.destroy()
		gui:Destroy()
	end
	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	return hud
end

return BossHud
