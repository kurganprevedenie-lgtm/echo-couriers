-- Надписи «Парада эхо»: полосы как в кино, название и итог смены. Удобно снимать на видео.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Parade = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Parade"))
local rgb = Color3.fromRGB
local INK, CREAM, MINT = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187)

local gui = Instance.new("ScreenGui")
gui.Name = "ParadeUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 8
gui.ScreenInsets = Enum.ScreenInsets.None
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local BAR = 0.13 -- высота полосы, доля экрана
local bars: { Frame } = {}
local labels: { TextLabel } = {}
for i = 1, 2 do
	local bar = Instance.new("Frame")
	bar.Name = if i == 1 then "Top" else "Bottom"
	bar.AnchorPoint = Vector2.new(0, i - 1)
	bar.Position, bar.Size = UDim2.fromScale(0, i - 1), UDim2.fromScale(1, BAR)
	bar.BackgroundColor3, bar.BorderSizePixel = INK, 0
	bar.Parent = gui
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font, label.TextColor3 = Enum.Font.GothamBlack, if i == 1 then MINT else CREAM
	label.Parent = bar
	bars[i], labels[i] = bar, label
end

local UiParade = {}

function UiParade.show(trips: number, crashes: number, tricks: number)
	local size = gui.AbsoluteSize
	local scale = math.clamp(math.min(size.X / 800, size.Y / 560), 0.6, 1.6)
	labels[1].Text, labels[1].TextSize = "ПАРАД ЭХО", 38 * scale
	labels[2].TextSize = 22 * scale
	labels[2].Text = Parade.words(trips, "посылка", "посылки", "посылок")
		.. " · " .. Parade.words(crashes, "авария", "аварии", "аварий")
		.. " · " .. Parade.words(tricks, "трюк", "трюка", "трюков")
	gui.Enabled = true
	for _, bar in bars do
		bar.Size = UDim2.fromScale(1, 0)
		TweenService:Create(bar, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, BAR) }):Play()
	end
end

-- Фоторежим открыт: полосы и итог не мешают снимку.
function UiParade.pause(on: boolean)
	gui.Enabled = not on
end

function UiParade.hide()
	gui.Enabled = false
end

return UiParade
