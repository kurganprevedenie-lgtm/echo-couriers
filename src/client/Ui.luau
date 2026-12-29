-- Надписи на экране. Файл интерфейса (WhoisGregory).
-- Main вызывает Ui.update каждый кадр и ничего не знает о том, как всё нарисовано.
local Players = game:GetService("Players")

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

local Ui = {}

function Ui.update(view: View)
	local battery = math.ceil(view.battery)
	if view.state == "over" then
		label.Text = (if battery > 0 then "Смена закончена! Осталось заряда: " else "Батарея села. Заряд: ")
			.. battery
			.. "\nR или касание: новая смена"
	else
		label.Text = `Заряд {battery}  |  {view.name} ({view.routeIndex}/{view.routeCount})\n{view.line}`
			.. (if view.state == "ready" then "\nЛюбая клавиша: поехали. A/D: поворот, R: заново" else "")
	end
end

return Ui
