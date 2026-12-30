-- Камера «Облавы» до старта и в конце раунда (klarik9107): показывает водителя вблизи. В погоне камеру ведёт ChaseFx.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Shots = require(Shared:WaitForChild("ChaseShots"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local V = Vector3.new
local ASIDE = V(7, 0, 0) -- в конце водитель слева, чтобы карточка с итогом его не закрывала

-- Возвращает, где камера и куда смотрит, если считать от водителя. nil: снимаем как обычно.
return function(state: string, t: number): (Vector3?, Vector3?)
	if state == "ready" then
		return V(table.unpack(Shots.ready(t, calm()))), V(0, 2.4, 0)
	elseif state == "over" then
		return V(table.unpack(Shots.over(t, calm()))) + ASIDE, V(0, 2, 0) + ASIDE
	end
	return nil, nil
end
