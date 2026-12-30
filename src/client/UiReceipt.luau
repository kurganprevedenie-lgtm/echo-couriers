-- Чек после доставки: кому привёз, трюки, аварии и сколько монет дал сервер.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB
local PAPER, INK, FADED, GREEN = rgb(255, 250, 236), rgb(38, 44, 62), rgb(120, 118, 122), rgb(20, 140, 90)

local gui = Instance.new("ScreenGui")
gui.Name = "ReceiptUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 7
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local paper = Instance.new("Frame")
paper.Name = "Receipt"
paper.AnchorPoint, paper.Size = Vector2.new(1, 0.5), UDim2.fromOffset(196, 142)
paper.BackgroundColor3, paper.BorderSizePixel, paper.Rotation = PAPER, 0, 3
paper.Visible = false
paper.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = paper
-- Оторванный край: ряд повёрнутых квадратов.
for i = 0, 13 do
	local tooth = Instance.new("Frame")
	tooth.AnchorPoint, tooth.Position = Vector2.new(0.5, 0.5), UDim2.new(0, 7 + i * 14, 1, 0)
	tooth.Size, tooth.Rotation = UDim2.fromOffset(10, 10), 45
	tooth.BackgroundColor3, tooth.BorderSizePixel = PAPER, 0
	tooth.Parent = paper
end
local function line(y: number, size: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = UDim2.fromOffset(10, y), UDim2.new(1, -20, 0, size + 6)
	l.Font, l.TextSize, l.TextColor3 = Enum.Font.GothamBold, size, color
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = paper
	return l
end
local title = line(8, 12, FADED)
title.Text = "ДОСТАВЛЕНО"
local who = line(26, 17, INK)
local tricksLine, crashLine = line(54, 14, INK), line(74, 14, INK)
local rule = Instance.new("Frame")
rule.Position, rule.Size = UDim2.fromOffset(14, 97), UDim2.new(1, -28, 0, 2)
rule.BackgroundColor3, rule.BorderSizePixel = FADED, 0
rule.Parent = paper
local total = line(104, 23, GREEN)
total.Font = Enum.Font.GothamBlack

-- Кошелёк под чеком: монеты перелетают в него, число растёт.
local GOLD = rgb(255, 206, 78)
local function coin(parent: Instance, d: number): Frame
	local c = Instance.new("Frame")
	c.Size, c.BackgroundColor3, c.BorderSizePixel = UDim2.fromOffset(d, d), GOLD, 0
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	for i, look in { { 1, GOLD }, { 0.45, rgb(255, 236, 160) } } do
		local f = if i == 1 then c else Instance.new("Frame")
		if i == 2 then
			f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(look[1], look[1])
			f.BackgroundColor3, f.BorderSizePixel, f.Parent = look[2], 0, c
		end
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = f
	end
	c.Parent = parent
	return c
end
local wallet = Instance.new("Frame")
wallet.Name = "Wallet"
wallet.Position, wallet.Size = UDim2.fromOffset(36, 160), UDim2.fromOffset(150, 38)
wallet.BackgroundColor3, wallet.BorderSizePixel, wallet.Rotation = rgb(23, 30, 50), 0, 0
local walletCorner = Instance.new("UICorner")
walletCorner.CornerRadius = UDim.new(0.5, 0)
walletCorner.Parent = wallet
wallet.Parent = paper
coin(wallet, 24).Position = UDim2.fromOffset(20, 19)
local sum = Instance.new("TextLabel")
sum.BackgroundTransparency = 1
sum.Position, sum.Size = UDim2.fromOffset(36, 0), UDim2.new(1, -44, 1, 0)
sum.Font, sum.TextSize, sum.TextColor3 = Enum.Font.GothamBlack, 19, rgb(255, 241, 202)
sum.Parent = wallet

local FLYING = 5
local function pour(before: number, after: number, still: () -> boolean)
	sum.Text = tostring(before)
	for i = 1, FLYING do
		task.delay(0.55 + i * 0.1, function()
			if not still() then
				return
			end
			local c = coin(paper, 20)
			c.ZIndex, c.Position = 5, UDim2.fromOffset(70 + i * 12, 116)
			TweenService:Create(c, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(56, 179) }):Play()
			task.delay(0.35, function()
				c:Destroy()
				if still() then
					sum.Text = tostring(math.floor(before + (after - before) * i / FLYING + 0.5))
				end
			end)
		end)
	end
end

local UiReceipt = {}
local pending: { name: string, tricks: number, crashes: number }? = nil
local turnNumber = 0

-- Посылка отдана, ждём ответа сервера.
function UiReceipt.expect(name: string, tricks: number, crashes: number)
	pending = { name = name, tricks = tricks, crashes = crashes }
end

-- Сервер дал монеты. Возвращает false, если чека никто не ждёт: тогда монеты показывает UiPets.
-- balance: сколько монет стало всего.
function UiReceipt.print(coins: number, balance: number): boolean
	local order = pending
	if not order then
		return false
	end
	pending = nil
	turnNumber += 1
	local mine = turnNumber
	who.Text = order.name
	tricksLine.Text = `Трюки: {order.tricks}`
	crashLine.Text = if order.crashes == 0 then "Без аварий!" else `Аварии: {order.crashes}`
	crashLine.TextColor3 = if order.crashes == 0 then GREEN else INK
	total.Text = if coins > 0 then `+{coins} монет` else "Монеты на сегодня все"
	total.TextSize = if coins > 0 then 23 else 14
	local size = gui.AbsoluteSize
	scale.Scale = math.clamp(math.min(size.X / 800, size.Y / 480), 0.72, 1.2)
	paper.Position = UDim2.new(1, 260, 0.36, 0)
	paper.Visible = true
	pour(math.max(balance - coins, 0), balance, function()
		return mine == turnNumber and paper.Visible
	end)
	TweenService:Create(paper, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -16, 0.36, 0) }):Play()
	task.delay(3, function()
		if mine == turnNumber then
			UiReceipt.hide()
		end
	end)
	return true
end

function UiReceipt.hide()
	pending = nil
	paper.Visible = false
end

return UiReceipt
