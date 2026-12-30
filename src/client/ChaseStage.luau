-- Камера «Облавы» до старта и в конце раунда (klarik9107): показывает водителя вблизи. В погоне камеру ведёт ChaseFx.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("ChaseLayout"))
local Shots = require(Shared:WaitForChild("ChaseShots"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local V = Vector3.new

-- Возвращает, где камера и куда смотрит, если считать от водителя. nil: снимаем как обычно.
return function(state: string, t: number, viewport: Vector2): (Vector3?, Vector3?)
	if state == "ready" then
		return V(table.unpack(Shots.ready(t, calm()))), V(0, 2.4, 0)
	elseif state == "over" then
		local right, up = Layout.driver(viewport.X, viewport.Y)
		local x, z = Shots.aside(right, up, viewport.Y)
		local aside = V(x, 0, z)
		return V(table.unpack(Shots.over(t, calm()))) + aside, V(0, 2, 0) + aside
	end
	return nil, nil
end
