-- Геймпад: стик рулит, A или правый курок газ, B или левый курок тормоз, X рывок, Y заново, крестовина вверх питомцы.
-- В окнах выбирает первую кнопку сам, дальше между кнопками ходит Roblox.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local PadRules = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PadRules"))

local Pad = { using = false } -- using: последним трогали геймпад
local held: { [Enum.KeyCode]: boolean } = {}
local stick, look = 0, Vector2.zero

function Pad.is(input: InputObject): boolean
	return string.sub(input.UserInputType.Name, 1, 7) == "Gamepad"
end

local function reset()
	table.clear(held)
	stick, look = 0, Vector2.zero
end

UserInputService.InputBegan:Connect(function(input)
	if Pad.is(input) then
		Pad.using = true
		held[input.KeyCode] = true
	elseif input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		Pad.using = false
		GuiService.SelectedObject = nil
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if Pad.is(input) then
		held[input.KeyCode] = nil
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not Pad.is(input) then
		return
	elseif input.KeyCode == Enum.KeyCode.Thumbstick1 then
		stick = input.Position.X
		Pad.using = Pad.using or math.abs(stick) > 0.5
	elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
		look = Vector2.new(input.Position.X, input.Position.Y)
	end
end)
UserInputService.GamepadDisconnected:Connect(reset)
UserInputService.WindowFocusReleased:Connect(reset)

function Pad.gas(): boolean
	return held[Enum.KeyCode.ButtonA] == true or held[Enum.KeyCode.ButtonR2] == true
end
function Pad.brake(): boolean
	return held[Enum.KeyCode.ButtonB] == true or held[Enum.KeyCode.ButtonL2] == true
end
function Pad.turn(): number
	return PadRules.turn(stick)
end
-- Правый стик: камера фоторежима.
function Pad.look(): (number, number)
	return -PadRules.turn(look.X), -PadRules.turn(look.Y)
end

-- Нажатия, которые что-то значат в игре. Порядок обработчиков у Roblox не обещан, поэтому смотрим на само нажатие.
function Pad.isGas(input: InputObject): boolean
	return input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.ButtonR2
end
function Pad.isSkip(input: InputObject): boolean
	return input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.ButtonB
end

-- Выбрать кнопку открывшегося поверх окна.
function Pad.focus(button: GuiObject)
	if Pad.using then
		GuiService.SelectedObject = button
	end
end

local function seen(object: Instance): boolean
	local o: Instance? = object
	while o and not o:IsA("ScreenGui") do
		if o:IsA("GuiObject") and not o.Visible then
			return false
		end
		o = o.Parent
	end
	return o ~= nil and (o :: ScreenGui).Enabled
end

-- Пять раз в секунду: какое окно открыто и что в нём выбрать. Окон нет: выбор снят, и A снова газ.
local waited = 0
RunService.RenderStepped:Connect(function(dt)
	waited += dt
	if waited < 0.2 or not Pad.using then
		return
	end
	waited = 0
	local place = Players.LocalPlayer:FindFirstChild("PlayerGui")
	local now = GuiService.SelectedObject
	for _, name in PadRules.WINDOWS do
		local window = place and place:FindFirstChild(name)
		if window and window.Enabled then
			if now and now:IsDescendantOf(window) and seen(now) then
				return
			end
			local list, buttons = {}, {}
			for _, b in window:GetDescendants() do
				if b:IsA("GuiButton") and b.Active and b.Selectable and seen(b) then
					table.insert(list, { text = if b:IsA("TextButton") then b.Text else "", x = b.AbsolutePosition.X, y = b.AbsolutePosition.Y })
					table.insert(buttons, b)
				end
			end
			local index = PadRules.first(list)
			if index then
				GuiService.SelectedObject = buttons[index]
				return
			end
		end
	end
	if now then
		GuiService.SelectedObject = nil
	end
end)

return Pad
