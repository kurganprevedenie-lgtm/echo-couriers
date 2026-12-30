-- Движение робота: разгон, тормоз, отскок от стен. Без Roblox API, поэтому тестируется отдельно.
local Config = require("./Config")
local Level = require("./Level")
local Riders = require("./Riders")
local Twist = require("./Twist")
local VillageTerrain = require("./VillageTerrain")

export type Body = { x: number, z: number, yaw: number, speed: number, crashes: number?, ride: Riders.Ride?, power: number?, dashTap: number?, dashReadyAt: number?, dashRemaining: number?, way: number? } -- way: куда машину несёт на льду

local Driving = {}

-- Удар о круглую стену. wx, wz смотрит от стены к роботу, gap: сколько до неё осталось.
local function alongCurve(body: Body, turn: number, dt: number, nx: number, nz: number, dx: number, dz: number, gap: number, wx: number, wz: number): boolean
	-- Выталкиваем наружу. Дважды: рядом может быть вторая стена.
	for _ = 1, 2 do
		nx, nz = nx + wx * (Config.Radius - gap + 0.01), nz + wz * (Config.Radius - gap + 0.01)
		local ox, oz
		gap, ox, oz = Level.nearCurve(nx, nz)
		if gap >= Config.Radius then
			break
		end
		wx, wz = ox, oz
	end
	if not Level.blocked(nx, nz, Config.Radius) then
		body.x, body.z = nx, nz
	end
	if body.speed <= 0 then
		body.speed = 0
		return false
	end
	local impact = -(dx * wx + dz * wz) -- 0 вскользь, 1 в лоб
	if impact > Config.BounceAngle and body.speed > Config.MinBounceSpeed then
		body.speed *= -Config.Bounce
		return true
	elseif impact > Config.BounceAngle then
		body.speed = math.min(body.speed, Config.SlideSpeed)
	else
		body.speed -= body.speed * math.min(Config.WallFriction * dt, 1)
	end
	-- Доворачиваем вдоль стены в ту сторону, куда робот уже едет. Точно в лоб: куда рулит игрок, иначе влево.
	if impact > 0 then
		local side = dx * -wz + dz * wx
		if math.abs(side) < 0.05 then
			body.yaw += if turn < 0 then -Config.WallTurn * dt else Config.WallTurn * dt
			return false
		end
		local tx, tz = -wz * math.sign(side), wx * math.sign(side)
		local diff = (math.atan2(-tx, -tz) - body.yaw + math.pi) % (2 * math.pi) - math.pi
		body.yaw += math.clamp(diff, -Config.WallTurn * dt, Config.WallTurn * dt)
	end
	return false
end

-- Наибольшая скорость: персонаж, удары, турбо и слизь (Items.luau).
local function speedLimit(body: Body): number
	local ride = body.ride or Riders.get(nil)
	return Config.Speed * Twist.speed(Level.twist) * ride.speed * (Config.CrashSpeed[math.min(body.crashes or 0, #Config.CrashSpeed)] or 1) * (body.power or 1)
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

-- На льду машина поворачивает нос сразу, а едет ещё немного по-старому. На дороге колёса быстро цепляются.
local function drift(body: Body, dt: number): number
	local rink = Level.twist == "ice" -- «Смена дня»: скользко везде
	if not Level.icy and not rink then
		body.way = nil
		return body.yaw
	end
	local way = body.way or body.yaw
	local grip = if Level.icy and Level.terrainAt(body.x, body.z) == "ice" then Config.IceGrip elseif rink then Config.RinkGrip else Config.RoadGrip
	local diff = (body.yaw - way + math.pi) % (2 * math.pi) - math.pi
	way += diff * (1 - math.exp(-grip * dt))
	body.way = way
	return way
end

-- Ледокол зашёл на машину или в броде поднялась лава: мягко сдвигаем её на берег, это не авария. true: сдвинули.
local function shoved(body: Body, dt: number): boolean
	local wall = Level.inMoving(body.x, body.z, Config.Radius)
	if not wall then
		return false
	end
	if wall.push == "x" then
		local side = if body.x ~= wall.x then math.sign(body.x - wall.x) else (if math.sin(body.yaw) > 0 then -1 else 1)
		body.x += side * Config.ShoveSpeed * dt
	else
		local side = if body.z ~= wall.z then math.sign(body.z - wall.z) else (if math.cos(body.yaw) > 0 then -1 else 1)
		body.z += side * Config.ShoveSpeed * dt
	end
	body.speed = math.min(body.speed, Config.SlideSpeed)
	body.dashRemaining = 0
	return true
end

-- Пол едет сам: лента везёт, круг крутит. В стену пол не толкает.
local function carried(body: Body, dt: number)
	local vx, vz, spin = Level.carry(body.x, body.z)
	if spin ~= 0 then
		body.yaw += spin * dt
	end
	if vx ~= 0 and not Level.blocked(body.x + vx * dt, body.z, Config.Radius) then
		body.x += vx * dt
	end
	if vz ~= 0 and not Level.blocked(body.x, body.z + vz * dt, Config.Radius) then
		body.z += vz * dt
	end
end

-- Возвращает true, если робот врезался в стену в лоб: удары считает вызывающий код в body.crashes, с каждым робот медленнее.
-- turn: от -1 (вправо) до 1 (влево). coast: газ отпущен, робот катится до остановки. Меняет body на месте.
function Driving.step(body: Body, turn: number, brake: boolean, dt: number, coast: boolean?): boolean
	if shoved(body, dt) then
		return false
	end
	local flying = Level.floating(body.x, body.z)
	if flying then -- над кратером: ни газ, ни тормоз, ни ленты не действуют
		turn, brake, coast = math.clamp(turn, -1, 1) * Config.FloatTurn, false, false
		body.dashRemaining = 0
	else
		carried(body, dt)
	end
	local ride = body.ride or Riders.get(nil) -- у каждого персонажа своя езда
	local top = speedLimit(body) * VillageTerrain.speedFactor(Level, body.x, body.z) -- в деревне грязь и ямы
	-- Гейзер подбросил: дальше машину немного несёт, как после рывка.
	if not brake and not flying and Level.lift(body.x, body.z) > 1 then
		body.dashRemaining = math.max(body.dashRemaining or 0, Config.GeyserPush)
		body.speed = math.max(body.speed, top * Config.DashMultiplier)
	end
	-- Рывок: недолго быстрее обычного, потом скорость сразу возвращается.
	local remaining = body.dashRemaining or 0
	local dashing = remaining > 0 and not brake
	body.dashRemaining = if dashing then math.max(0, remaining - dt) else 0
	if dashing then
		top *= Config.DashMultiplier
	elseif body.speed > top and Level.id ~= "village" then
		body.speed = top
	end
	body.yaw += math.clamp(turn, -1, 1) * Config.TurnSpeed * ride.turn * dt
	if brake or (coast and not dashing) then
		-- Тормозим до нуля, назад робот сам не едет.
		local drop = (if brake then Config.Brake else Config.Coast) * dt
		body.speed = if body.speed > 0 then math.max(body.speed - drop, 0) else math.min(body.speed + drop, 0)
	else
		if Level.id == "village" and body.speed > top then
			body.speed = math.max(top, body.speed - Config.Brake * dt)
		else
			body.speed = math.min(body.speed + Config.Acceleration * ride.start * (body.power or 1) * dt, top)
		end
	end

	if flying then
		body.speed = Config.FloatSpeed -- из кратера всегда вылетаем
	end

	local way = drift(body, dt)
	local dx, dz = -math.sin(way), -math.cos(way)
	local nx, nz = body.x + dx * body.speed * dt, body.z + dz * body.speed * dt
	if Level.rim or Level.curves[1] then
		local gap, wx, wz = Level.nearCurve(nx, nz)
		if gap < Config.Radius then
			body.dashRemaining = 0
			return alongCurve(body, turn, dt, nx, nz, dx, dz, gap, wx, wz)
		end
	end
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
	body.way = nil -- стена остановила занос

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
	if Level.floating(body.x, body.z) or Level.floating(ex, ez) then
		return false -- над кратером один пролетает над другим
	end
	if Twist.apart(Level.twist, Level.clock) then
		return false -- один прыгнул, другой внизу
	end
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
