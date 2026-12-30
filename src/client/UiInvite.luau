-- Приглашение открыть первый бесплатный сундук. Показывается один раз, «Потом» ничего не отнимает.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ChestModel = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ChestModel"))

local rgb = Color3.fromRGB
local INK, CREAM, MINT, GOLD, SLATE = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(255, 206, 78), rgb(56, 74, 105)

local UiInvite = { open = false, onOpen = nil :: (() -> ())? }

local gui = Instance.new("ScreenGui")
gui.Name = "InviteUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(340, 330)
card.BackgroundColor3, card.BorderSizePixel = INK, 0
card.Parent = gui
local function round(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end
round(card, 22)
local rim = Instance.new("UIStroke")
rim.Color, rim.Thickness = GOLD, 4
rim.Parent = card
local scale = Instance.new("UIScale")
scale.Parent = card

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position, title.Size = UDim2.fromOffset(10, 14), UDim2.fromOffset(320, 34)
title.Text, title.TextSize, title.TextColor3, title.Font = "Подарок курьеру!", 28, CREAM, Enum.Font.GothamBlack
title.Parent = card

local function button(name: string, text: string, x: number, width: number, color: Color3, ink: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Position, b.Size = UDim2.fromOffset(x, 258), UDim2.fromOffset(width, 54)
	b.BackgroundColor3, b.BorderSizePixel = color, 0
	b.Text, b.TextSize, b.TextColor3, b.Font = text, 21, ink, Enum.Font.GothamBlack
	b.Parent = card
	round(b, 14)
	return b
end

local view: ViewportFrame? = nil
local function hide()
	UiInvite.open, gui.Enabled = false, false
	if view then
		view:Destroy()
		view = nil
	end
end
UiInvite.hide = hide

button("Open", "Открыть", 20, 186, MINT, INK).Activated:Connect(function()
	hide()
	if UiInvite.onOpen then
		UiInvite.onOpen()
	end
end)
button("Later", "Потом", 218, 102, SLATE, CREAM).Activated:Connect(hide)

-- chest: какой сундук нарисовать
function UiInvite.show(chest: string)
	hide()
	local v = Instance.new("ViewportFrame")
	v.BackgroundTransparency = 1
	v.Position, v.Size = UDim2.fromOffset(40, 50), UDim2.fromOffset(260, 200)
	v.Ambient, v.LightColor, v.LightDirection = rgb(190, 190, 205), rgb(255, 250, 240), Vector3.new(0.5, -1, 1)
	ChestModel.new(chest).model.Parent = v
	local camera = Instance.new("Camera")
	camera.FieldOfView = 34
	camera.CFrame = CFrame.lookAt(Vector3.new(-5, 5.5, -11.5), Vector3.new(0, 1.9, 0))
	camera.Parent = v
	v.CurrentCamera = camera
	v.Parent = card
	view = v
	local size = gui.AbsoluteSize
	local fit = math.clamp(math.min(size.X / 380, size.Y / 370), 0.5, 1.4)
	scale.Scale = fit * 0.6
	UiInvite.open, gui.Enabled = true, true
	TweenService:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = fit }):Play()
end

return UiInvite
