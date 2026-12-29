-- Кнопка «Следующий уровень» после пройденной смены.
local Players = game:GetService("Players")
local setText = require(script.Parent:WaitForChild("SetText"))

local ink = Color3.fromRGB(23, 30, 50)

local gui = Instance.new("ScreenGui")
gui.Name = "NextLevelUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Name = "NextLevel"
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.Position = UDim2.fromScale(0.5, 0.8) -- под звёздами
button.Size = UDim2.fromOffset(270, 66)
button.BackgroundColor3 = Color3.fromRGB(79, 238, 187)
button.TextColor3 = ink
button.TextSize = 19
button.Font = Enum.Font.GothamBlack
button.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = button
local edge = Instance.new("UIStroke")
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
edge.Color = ink
edge.Thickness = 4
edge.Parent = button

local UiNext = { pressed = button.Activated }

-- Каждый кадр: показывать ли кнопку и как называется следующая карта.
function UiNext.update(visible: boolean, name: string)
	gui.Enabled = visible
	setText(button, `Следующий уровень\n{name}`)
end

return UiNext
