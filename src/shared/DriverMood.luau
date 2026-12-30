-- Что делает водитель за рулём (klarik9107): держит шапку на рывке, хватается за голову после удара, радуется, машет жителям,
-- кивает в такт на прямой, пригибается от непогоды, к концу смены клюёт носом. Без Roblox API, тест tests/drivermood.luau.
-- Углы ставит Costume.client.luau. На езду не влияет.
export type Look = { -- что сейчас происходит
	speed: number, steer: number, dash: boolean, fall: string?, hello: boolean, part: number, -- part: какая часть смены прошла
}
export type Mood = { ouch: number, cheer: number, hat: number, wave: number, song: number, duck: number, tired: number, straight: number, idle: number, t: number }
-- nod, turn, tilt: голова. armL, armR: вперёд и вверх. mouth: рот открыт 0..1
export type Pose = { nod: number, turn: number, tilt: number, armL: number, armR: number, spread: number, mouth: number }
local DriverMood = { OUCH = 1.1, CHEER = 1.3 }

function DriverMood.new(): Mood
	return { ouch = 0, cheer = 0, hat = 0, wave = 0, song = 0, duck = 0, tired = 0, straight = 0, idle = 0, t = 0 }
end
function DriverMood.crash(m: Mood)
	m.ouch, m.cheer, m.straight = DriverMood.OUCH, 0, 0
end
function DriverMood.joy(m: Mood)
	if m.ouch == 0 then
		m.cheer = DriverMood.CHEER
	end
end

function DriverMood.step(m: Mood, s: Look, dt: number): Pose
	m.t += dt
	m.ouch, m.cheer = math.max(m.ouch - dt, 0), math.max(m.cheer - dt, 0)
	m.straight = if s.speed > 14 and math.abs(s.steer) < 0.08 then m.straight + dt else 0
	m.idle = if s.speed < 1 then m.idle + dt else 0
	local function ease(name: string, on: boolean, pace: number)
		local all = m :: any
		all[name] += ((if on then 1 else 0) - all[name]) * (1 - math.exp(-pace * dt))
	end
	local busy = m.ouch > 0 or m.cheer > 0
	ease("hat", s.dash and not busy, 12)
	ease("wave", s.hello and not busy and not s.dash, 8)
	ease("song", m.straight > 2 and not busy, 3)
	ease("duck", s.fall ~= nil and s.speed > 8, 3)
	ease("tired", s.part > 0.7 and m.idle > 1.5 and not busy, 2)
	local ouch = math.min(m.ouch / 0.25, 1) * math.min((DriverMood.OUCH - m.ouch) / 0.1 + 0.3, 1)
	local cheer = math.min(m.cheer / 0.25, 1)
	local beat = math.sin(m.t * 10.5)
	local sleepy = m.tired * (0.5 + 0.5 * math.sin(m.t * 1.4))
	return {
		nod = -0.16 * m.duck - 0.38 * sleepy + 0.09 * beat * m.song + 0.18 * cheer - 0.22 * ouch,
		turn = -0.5 * m.wave + math.sin(m.t * 22) * 0.14 * ouch,
		tilt = math.sin(m.t * 5.25) * 0.12 * m.song + 0.1 * sleepy,
		armL = 2.3 * ouch + (2.2 + math.sin(m.t * 16) * 0.25) * cheer,
		armR = 2.3 * ouch + (2.2 - math.sin(m.t * 16) * 0.25) * cheer + 2.2 * m.hat + 2.3 * m.wave,
		spread = math.sin(m.t * 11) * 0.35 * m.wave,
		mouth = math.clamp(ouch + cheer + m.hat * 0.7 + m.song * math.max(beat, 0) * 0.6 + sleepy * 0.5, 0, 1),
	}
end

return DriverMood
