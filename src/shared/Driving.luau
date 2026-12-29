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
	local hitX = Level.blocked(nx, body.z, Config.Radius)
	if not hitX then
		body.x = nx
	end
	local hitZ = Level.blocked(body.x, nz, Config.Radius)
	if not hitZ then
		body.z = nz
	end
	if not hitX and not hitZ then
		return
	end

	-- Насколько прямо врезались: 0 вскользь, 1 в лоб.
	local impact = math.max(if hitX then math.abs(dx) else 0, if hitZ then math.abs(dz) else 0)
	if body.speed <= 0 then
		body.speed = 0
		return
	elseif impact > Config.BounceAngle and body.speed > Config.MinBounceSpeed then
		body.speed *= -Config.Bounce
		return
	elseif impact > Config.BounceAngle then
		body.speed = math.min(body.speed, Config.SlideSpeed)
	else
		body.speed -= body.speed * math.min(Config.WallFriction * dt, 1)
	end

	-- Доворачиваем вдоль стены, чтобы робот не прилипал.
	local maxTurn = Config.WallTurn * dt
	local along = if hitX then dz else dx
	if (hitX and hitZ) or math.abs(along) < 0.05 then
		-- Угол или удар точно в лоб: уходим туда, куда рулит игрок, иначе влево.
		body.yaw += if turn < 0 then -maxTurn else maxTurn
		return
	end
	local target
	if hitX then
		target = if dz < 0 then 0 else math.pi
	else
		target = if dx < 0 then math.pi / 2 else -math.pi / 2
	end
	local diff = (target - body.yaw + math.pi) % (2 * math.pi) - math.pi
	body.yaw += math.clamp(diff, -maxTurn, maxTurn)
end

return Driving
