-- Геймпад в «Облаве»: стик рулит, RT или A газ, LT или B тормоз, X предмет, Y рывок, Start пауза. Файл графики (klarik9107).
local UserInputService = game:GetService("UserInputService")

export type Pad = { turn: number, gas: boolean, brake: boolean, active: boolean }
export type Actions = { pocket: () -> (), dash: () -> (), pause: () -> (), go: () -> (), level: (number) -> (), crew: (number) -> () }

local ChasePad = {}
local K = Enum.KeyCode
local DEAD = 0.2 -- мелкое дрожание стика не считаем

function ChasePad.new(connections: { RBXScriptConnection }, actions: Actions): Pad
	local pad: Pad = { turn = 0, gas = false, brake = false, active = false }
	local down: { [Enum.KeyCode]: boolean } = {}
	local function refresh()
		pad.gas = down[K.ButtonR2] or down[K.ButtonA] or false
		pad.brake = down[K.ButtonL2] or down[K.ButtonB] or false
	end
	local function isPad(input: InputObject): boolean
		return string.sub(input.UserInputType.Name, 1, 7) == "Gamepad"
	end
	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if isPad(input) and input.KeyCode == K.Thumbstick1 then
			local x = input.Position.X
			-- Влево это плюс, как у клавиши A.
			pad.turn = if math.abs(x) < DEAD then 0 else -math.sign(x) * (math.abs(x) - DEAD) / (1 - DEAD)
			pad.active = pad.active or pad.turn ~= 0
		end
	end))
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not isPad(input) then
			return
		end
		pad.active = true
		down[input.KeyCode] = true
		refresh()
		if input.KeyCode == K.ButtonX then
			actions.pocket()
		elseif input.KeyCode == K.ButtonY then
			actions.dash()
		elseif input.KeyCode == K.ButtonStart then
			actions.pause()
		elseif input.KeyCode == K.DPadLeft then
			actions.level(-1)
		elseif input.KeyCode == K.DPadRight then
			actions.level(1)
		elseif input.KeyCode == K.DPadUp then
			actions.crew(-1)
		elseif input.KeyCode == K.DPadDown then
			actions.crew(1)
		elseif input.KeyCode == K.ButtonA or input.KeyCode == K.ButtonR2 then
			actions.go()
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if isPad(input) then
			down[input.KeyCode] = nil
			refresh()
		end
	end))
	return pad
end

return ChasePad
