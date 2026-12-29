-- Движение робота: разгон, тормоз, отскок от стен. Без Roblox API, поэтому тестируется отдельно.
local Config = require("./Config")
local Level = require("./Level")

export type Body = { x: number, z: number, yaw: number, speed: number }

local Driving = {}

-- turn: от -1 (вправо) до 1 (влево). Меняет body на месте.
function Driving.step(body: Body, turn: number, brake: boolean, dt: number)
	body.yaw += math.clamp(turn, -1, 1) * Config.TurnSpeed * dt
	if brake then
		-- Тормозим до нуля, назад робот сам не едет.
		local drop = Config.Brake * dt
		body.speed = if body.speed > 0 then math.max(body.speed - drop, 0) else math.min(body.speed + drop, 0)
	else
		body.speed = math.min(body.speed + Config.Acceleration * dt, Config.Speed)
	end

	local dx, dz = -math.sin(body.yaw), -math.cos(body.yaw)
	local nx, nz = body.x + dx * body.speed * dt, body.z + dz * body.speed * dt
	-- Оси проверяем отдельно, чтобы робот скользил вдоль стены.
	local impact = 0 -- насколько прямо врезались: 0 вскользь, 1 в лоб
	if Level.blocked(nx, body.z, Config.Radius) then
		impact = math.abs(dx)
	else
		body.x = nx
	end
	if Level.blocked(body.x, nz, Config.Radius) then
		impact = math.max(impact, math.abs(dz))
	else
		body.z = nz
	end

	if impact > Config.BounceAngle then
		body.speed = if body.speed > Config.MinBounceSpeed then -body.speed * Config.Bounce else 0
	elseif impact > 0 then
		body.speed -= body.speed * math.min(Config.WallFriction * dt, 1)
	end
end

return Driving
