-- «Впритирку!» посреди поездки: слово, монеты и серия. Считает Tricks.luau.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB
local COLORS = { rgb(79, 238, 187), rgb(110, 205, 255), rgb(255, 206, 78), rgb(255, 154, 53), rgb(255, 105, 185) }
local INK = rgb(23, 30, 50)

local gui = Instance.new("ScreenGui")
gui.Name = "TricksUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local UiTricks = {}
local old: Frame? = nil

local function label(parent: Instance, text: string, y: number, size: number, color: Color3)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(360, size + 8)
	l.Font, l.Text, l.TextSize, l.TextColor3 = Enum.Font.GothamBlack, text, size, color
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = INK, 3
	stroke.Parent = l
	l.Parent = parent
	return l, stroke
end

function UiTricks.show(trick: { combo: number, coins: number, front: boolean })
	if old then
		old:Destroy()
	end
	local box = Instance.new("Frame")
	box.Name = "Trick"
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position, box.Size = UDim2.fromScale(0.5, if gui.AbsoluteSize.Y < 420 then 0.46 else 0.28), UDim2.fromOffset(360, 66) -- на телефоне сверху крупные надписи
	box.Rotation = if trick.combo % 2 == 0 then 4 else -4
	local color = COLORS[math.min(trick.combo, #COLORS)]
	local word, a = label(box, if trick.front then "Перед носом!" else "Впритирку!", 0, 30 + trick.combo * 2, color)
	local sum, b = label(box, (if trick.combo > 1 then `Серия ×{trick.combo}  ` else "") .. `+{trick.coins} мон.`, 40, 20, rgb(255, 241, 202))
	local scale = Instance.new("UIScale")
	scale.Scale = 0.4
	scale.Parent = box
	box.Parent = gui
	old = box
	local size = gui.AbsoluteSize
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = math.clamp(size.Y / 560, 0.95, 1.3) }):Play()
	local fade = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.75)
	for _, l in { word, sum } do
		TweenService:Create(l, fade, { TextTransparency = 1 }):Play()
	end
	for _, s in { a, b } do
		TweenService:Create(s, fade, { Transparency = 1 }):Play()
	end
	task.delay(1.1, box.Destroy, box)
end

return UiTricks
