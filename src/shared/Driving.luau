-- Движение робота: разгон, тормоз, отскок от стен. Без Roblox API, поэтому тестируется отдельно.
local Config = require("./Config")
local Level = require("./Level")

export type Body = { x: number, z: number, yaw: number, speed: number, crashes: number?,
    dashTap: number?, dashReadyAt: number?, dashRemaining: number?,
}

local Driving = {}

local function speedLimit(body: Body): number
    local damage = Config.CrashSpeed[math.min(body.crashes or 0, #Config.CrashSpeed)] or 1
    return Config.Speed * damage
end

function Driving.pressDash(body: Body, now: number): boolean
    if now < (body.dashReadyAt or 0) then
        return false
    end

    local previous = body.dashTap
    if not previous or now - previous > Config.DashTapWindow then
        body.dashTap = now
        return false
    end

    body.dashTap = nil
    body.dashReadyAt = now + Config.DashCooldown
    body.dashRemaining = Config.DashDuration
    body.speed = speedLimit(body) * Config.DashMultiplier
    return true
end

-- Возвращает true, если робот врезался в стену в лоб: удары считает вызывающий код в body.crashes, с каждым робот медленнее.
-- turn: от -1 (вправо) до 1 (влево). coast: газ отпущен, робот катится до остановки. Меняет body на месте.
function Driving.step(body: Body, turn: number, brake: boolean, dt: number, coast: boolean?): boolean
	local top = speedLimit(body)
	local remaining = body.dashRemaining or 0
	local dashing = remaining > 0 and not brake
	body.dashRemaining = if dashing then math.max(0, remaining - dt) else 0
	if dashing then
		top *= Config.DashMultiplier
	elseif body.speed > top then
		body.speed = top
	end
	body.yaw += math.clamp(turn, -1, 1) * Config.TurnSpeed * dt
	if brake or (coast and not dashing) then
		-- Тормозим до нуля, назад робот сам не едет.
		local drop = (if brake then Config.Brake else Config.Coast) * dt
		body.speed = if body.speed > 0 then math.max(body.speed - drop, 0) else math.min(body.speed + drop, 0)
	else
		body.speed = math.min(body.speed + Config.Acceleration * dt, top)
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
		return false
	end

	body.dashRemaining = 0

	-- Насколько прямо врезались: 0 вскользь, 1 в лоб.
	local impact = math.max(if hitX then math.abs(dx) else 0, if hitZ then math.abs(dz) else 0)
	if body.speed <= 0 then
		body.speed = 0
		return false
	elseif impact > Config.BounceAngle and body.speed > Config.MinBounceSpeed then
		body.speed *= -Config.Bounce
		return true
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
		return false
	end
	local target
	if hitX then
		target = if dz < 0 then 0 else math.pi
	else
		target = if dx < 0 then math.pi / 2 else -math.pi / 2
	end
	local diff = (target - body.yaw + math.pi) % (2 * math.pi) - math.pi
	body.yaw += math.clamp(diff, -maxTurn, maxTurn)
	return false
end

-- Удар об эхо. Корпуса считаем повёрнутыми прямоугольниками, то есть такими, какими их видно.
-- Если они пересеклись, выталкивает робота наружу, меняет скорость и возвращает true.
function Driving.hitEcho(body: Body, ex: number, ez: number, eyaw: number): boolean
	local halfW, halfL = Config.RobotWidth / 2, Config.RobotLength / 2
	local rx, rz = body.x - ex, body.z - ez
	local depth, nx, nz = math.huge, 0, 0
	for _, yaw in { body.yaw, body.yaw + math.pi / 2, eyaw, eyaw + math.pi / 2 } do
		local ax, az = -math.sin(yaw), -math.cos(yaw)
		local reach = 0
		for _, other in { body.yaw, eyaw } do
			reach += halfL * math.abs(math.cos(yaw - other)) + halfW * math.abs(math.sin(yaw - other))
		end
		local distance = rx * ax + rz * az
		local overlap = reach - math.abs(distance)
		if overlap <= 0 then
			return false
		end
		if overlap < depth then
			local side = if distance < 0 then -1 else 1
			depth, nx, nz = overlap, ax * side, az * side
		end
	end

	local x, z = body.x + nx * (depth + 0.01), body.z + nz * (depth + 0.01)
	local fx, fz = -math.sin(eyaw), -math.cos(eyaw)
	if nx * fx + nz * fz > 0.5 then
		-- Мы на пути эха: отбрасываем вбок, чтобы оно не толкало робота перед собой.
		local side = if rx * -fz + rz * fx < 0 then -1 else 1
		x += -fz * side * Config.SideKick * Config.MaxStep
		z += fx * side * Config.SideKick * Config.MaxStep
	end
	if not Level.blocked(x, body.z, Config.Radius) then
		body.x = x
	end
	if not Level.blocked(body.x, z, Config.Radius) then
		body.z = z
	end

	-- Насколько прямо едем в эхо: 1 в лоб, 0 вбок, меньше нуля, если эхо догнало сзади.
	local facing = math.sin(body.yaw) * nx + math.cos(body.yaw) * nz
	if facing > Config.BounceAngle and body.speed > Config.MinBounceSpeed then
		body.speed *= -Config.Bounce
	elseif facing > 0 and body.speed > Config.SlideSpeed then
		body.speed = math.max(body.speed * Config.EchoSlow, Config.SlideSpeed)
	end
	return true
end

return Driving
