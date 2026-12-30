-- Как машина двигается на вид: крен в повороте, клевок при торможении, вращение колёс, занос, настроение.
-- Считается по тому, куда уехал робот, поэтому работает у игрока, эха и соперников. На езду не влияет.
-- Без Roblox API, тест tests/motion.luau.
export type Motion = {
	x: number, z: number, yaw: number, speed: number, -- где была машина в прошлом кадре и как быстро ехала
	roll: number, pitch: number, steer: number, spin: number, -- углы в радианах
	slide: number, skid: boolean, spinning: boolean, -- сколько секунд несёт боком, оставляет следы, крутится от радости
	crashes: number, scaredUntil: number, thrillUntil: number,
}

local CarMotion = {}

CarMotion.ROLL, CarMotion.PITCH = 0.2, 0.15 -- наибольший наклон
local WHEEL = 0.75 -- радиус колеса
local JUMP = 10 -- дальше за один кадр: новая поездка, а не езда
local SIDE, STOP = 50, 45 -- с какого бокового ускорения и торможения шины скользят
local FAST = 42 -- быстрее: рывок

local function near(value: number, goal: number, k: number): number
	return value + (goal - value) * k
end

function CarMotion.new(x: number, z: number, yaw: number): Motion
	return { x = x, z = z, yaw = yaw, speed = 0, roll = 0, pitch = 0, steer = 0, spin = 0, slide = 0, skid = false, spinning = false, crashes = 0, scaredUntil = 0, thrillUntil = 0 }
end

function CarMotion.step(m: Motion, x: number, z: number, yaw: number, dt: number)
	if dt <= 0 then
		return
	end
	local dx, dz = x - m.x, z - m.z
	local turned = (yaw - m.yaw + math.pi) % (2 * math.pi) - math.pi
	m.x, m.z, m.yaw = x, z, yaw
	if dx * dx + dz * dz > JUMP * JUMP then -- поставили на старт: стоит ровно
		m.speed, m.roll, m.pitch, m.steer, m.slide, m.skid, m.spinning = 0, 0, 0, 0, 0, false, false
		return
	end
	local speed = (-math.sin(yaw) * dx - math.cos(yaw) * dz) / dt
	local rate = turned / dt
	local push = (speed - m.speed) / dt
	local side = rate * speed
	m.speed = speed
	local k = 1 - math.exp(-9 * dt)
	m.roll = near(m.roll, math.clamp(-side * 0.0026, -CarMotion.ROLL, CarMotion.ROLL), k)
	m.pitch = near(m.pitch, math.clamp(push * 0.0026, -CarMotion.PITCH, CarMotion.PITCH), k)
	m.spinning = math.abs(rate) > 5 and math.abs(speed) < 2
	m.steer = near(m.steer, if m.spinning then 0 else math.clamp(rate * 0.18, -0.5, 0.5), k)
	m.spin = (m.spin + speed * dt / WHEEL) % (2 * math.pi)
	-- Короткий поворот следов не оставляет, только настоящий занос.
	local slides = math.abs(side) > SIDE or (push < -STOP and speed > 4)
	m.slide = if slides then math.min(m.slide + dt, 0.4) else math.max(m.slide - dt * 2, 0)
	m.skid = m.slide > 0.12
end

function CarMotion.dashing(m: Motion): boolean
	return m.speed > FAST
end

-- Тормозит, стоит или сдаёт назад: горят красные огни.
function CarMotion.stopping(m: Motion): boolean
	return m.pitch < -0.03 or m.speed < 0.5
end

-- Ударов стало больше: испугалась. Меньше: новая поездка, машина снова целая.
function CarMotion.hits(m: Motion, crashes: number, now: number)
	if crashes > m.crashes then
		m.scaredUntil = now + 1.2
	elseif crashes < m.crashes then
		m.scaredUntil, m.thrillUntil = 0, 0
	end
	m.crashes = crashes
end

-- Лицо машины: scared испуг, joy радость, thrill азарт, calm спокойно
function CarMotion.mood(m: Motion, now: number): string
	if m.spinning then
		return "joy"
	elseif now < m.scaredUntil then
		return "scared"
	elseif now < m.thrillUntil or CarMotion.dashing(m) then
		return "thrill"
	end
	return "calm"
end

return CarMotion
