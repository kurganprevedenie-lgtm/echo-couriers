-- Надписи на экране. Файл интерфейса (WhoisGregory).
-- Main вызывает Ui.update каждый кадр и ничего не знает о том, как всё нарисовано.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

export type View = {
	state: string, -- ready | drive | over
	battery: number,
	routeIndex: number,
	routeCount: number,
	name: string,
	line: string,
}

local gui = Instance.new("ScreenGui")
gui.Name = "EchoCouriersUi"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.fromScale(0.5, 0.03)
label.Size = UDim2.new(0.9, 0, 0, 80)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextStrokeTransparency = 0.4
label.TextSize = 22
label.TextWrapped = true
label.Font = Enum.Font.GothamBold
label.Parent = gui

local function panel(name, parent, color, radius)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local meter = panel("Battery", gui, Color3.fromRGB(12, 23, 40), 14)
meter.AnchorPoint = Vector2.new(0.5, 1)
meter.Position = UDim2.new(0.5, 0, 1, -16)
meter.Size = UDim2.new(0.72, 0, 0, 46)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(340, 46)
limit.Parent = meter

local track = panel("Track", meter, Color3.fromRGB(51, 67, 86), 5)
track.Position = UDim2.fromOffset(16, 16)
track.Size = UDim2.new(1, -94, 0, 14)
local full = Color3.fromRGB(72, 237, 171)
local low = Color3.fromRGB(255, 206, 78)
local critical = Color3.fromRGB(255, 100, 105)
local fill = panel("Fill", track, full, 5)
local terminal = panel("Terminal", meter, full, 2)
terminal.Position = UDim2.new(1, -75, 0, 19)
terminal.Size = UDim2.fromOffset(4, 8)

local seconds = Instance.new("TextLabel")
seconds.Name = "Seconds"
seconds.BackgroundTransparency = 1
seconds.Position = UDim2.new(1, -67, 0, 0)
seconds.Size = UDim2.new(0, 56, 1, 0)
seconds.Font = Enum.Font.GothamBold
seconds.TextSize = 19
seconds.Parent = meter

local shown = Config.Battery
local lastUpdate = os.clock()

local function updateBattery(charge: number)
	local now = os.clock()
	local elapsed = now - lastUpdate
	lastUpdate = now
	-- Сглаживаем скачки при столкновениях и доставках независимо от частоты кадров.
	if charge <= 0 or math.abs(charge - shown) < 0.1 then
		shown = charge
	else
		shown += (charge - shown) * (1 - math.exp(-12 * elapsed))
	end
	local ratio = charge / Config.Battery
	local color = if ratio <= 0.2 then critical elseif ratio <= 0.5 then low else full
	fill.Size = UDim2.fromScale(math.clamp(shown / Config.Battery, 0, 1), 1)
	fill.BackgroundColor3 = color
	terminal.BackgroundColor3 = color
	seconds.TextColor3 = color
	seconds.Text = `{math.ceil(charge)} с`
end

local Ui = {}

function Ui.update(view: View)
	updateBattery(view.battery)
	if view.state == "over" then
		label.Text = (if view.battery > 0 then "Смена закончена!" else "Батарея села.")
			.. "\nR или касание: новая смена"
	else
		label.Text = `{view.name} ({view.routeIndex}/{view.routeCount})\n{view.line}`
			.. (if view.state == "ready" then "\nЛюбая клавиша: поехали. A/D: поворот, R: заново" else "")
	end
end

return Ui
