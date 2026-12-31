-- Транспорт на заднем плане (klarik9107): по каким линиям и по какому расписанию ездит. Без Roblox API, тест tests/traffic.luau.
-- Рисует src/client/TrafficView.client.luau. Всё за краем карты: на дорогу не выезжает.
-- side: сторона карты, out: сколько за край, y: высота. ring: ездит по кругу такого радиуса. run: секунд на проезд, stop: стоянка посередине,
-- wait: пауза между проездами, cars: вагонов, gap: между ними. at: стоит на месте (доля края).
export type Lane = { kind: string, side: string?, ring: number?, out: number, y: number, run: number, stop: number, wait: number, cars: number, gap: number, at: number?, track: string?, ground: number? }
local Traffic = {}

Traffic.maps = {
	dock = {
		{ kind = "taxi", side = "N", out = 20, y = 8, run = 15, stop = 3, wait = 3, cars = 2, gap = 13 },
		{ kind = "taxi", side = "E", out = 13, y = 7, run = 13, stop = 0, wait = 6, cars = 1, gap = 0 },
	},
	moscow = { { kind = "metro", side = "W", out = 11, y = 13, run = 13, stop = 4, wait = 6, cars = 4, gap = 11.5, track = "bridge", ground = 1.2 } },
	garden = { { kind = "train", ring = 113, out = 11, y = 0, run = 62, stop = 0, wait = 0, cars = 4, gap = 6.4, track = "ring", ground = -0.3 } },
	abyss = { { kind = "sub", side = "N", out = 21, y = 5, run = 30, stop = 5, wait = 5, cars = 1, gap = 0 } },
	village = { { kind = "combine", side = "E", out = 19, y = -0.3, run = 52, stop = 0, wait = 4, cars = 1, gap = 0 } },
	kitchen = { { kind = "windup", side = "N", out = 2.8, y = 19.65, run = 16, stop = 4, wait = 5, cars = 1, gap = 0 } },
	attic = { { kind = "windup", side = "N", out = 32, y = -13.6, run = 14, stop = 4, wait = 5, cars = 2, gap = 12 } },
	mine = { { kind = "minecart", side = "N", out = 15, y = -1, run = 16, stop = 0, wait = 4, cars = 5, gap = 5.6, track = "trestle", ground = -16 } },
	aul = { { kind = "cabin", side = "N", out = 20, y = 13, run = 34, stop = 0, wait = 0, cars = 3, gap = 34, track = "cable", ground = -30 } },
	iceport = { { kind = "tugboat", side = "N", out = 15, y = -1.7, run = 38, stop = 4, wait = 4, cars = 1, gap = 0 } },
	volcano = {
		{ kind = "speedboat", side = "N", out = 17, y = -0.8, run = 15, stop = 0, wait = 6, cars = 1, gap = 0 },
		{ kind = "seaplane", side = "W", out = 19, y = 11, run = 17, stop = 0, wait = 8, cars = 1, gap = 0 },
	},
	airport = {
		{ kind = "luggage", side = "N", out = 14, y = -1, run = 34, stop = 5, wait = 3, cars = 5, gap = 5.4 },
		{ kind = "luggage", side = "E", out = 12, y = -1, run = 30, stop = 0, wait = 6, cars = 4, gap = 5.4 },
	},
	lunapark = {
		{ kind = "wheel", side = "N", out = 17, y = -1.1, run = 40, stop = 0, wait = 0, cars = 1, gap = 0, at = 0.55 },
		{ kind = "wheel", side = "W", out = 14, y = -1.1, run = 40, stop = 0, wait = 0, cars = 1, gap = 0, at = -0.2 },
		{ kind = "luggage", side = "E", out = 12, y = -1, run = 34, stop = 3, wait = 4, cars = 3, gap = 5.4 },
	},
} :: { [string]: { Lane } }

local OVER = 1.12 -- линия чуть длиннее края
local function smooth(k: number): number
	return k * k * (3 - 2 * k)
end

-- Доля пути 0..1 через t секунд после отправления. Со стоянкой посередине.
function Traffic.way(lane: Lane, t: number): number
	if lane.stop == 0 then
		return math.clamp(t / lane.run, 0, 1)
	end
	local half = lane.run / 2
	if t < half then
		return smooth(math.max(t, 0) / half) * 0.5
	elseif t < half + lane.stop then
		return 0.5
	end
	return 0.5 + smooth(math.min((t - half - lane.stop) / half, 1)) * 0.5
end

-- Место вагона car (с нуля): x, z, куда смотрит нос (yaw), рост 0..1 (у концов линии плавно исчезает).
function Traffic.place(lane: Lane, half: number, car: number, t: number): (number, number, number, number)
	if lane.ring then
		local r = lane.ring
		local a = t / lane.run * math.pi * 2 - car * lane.gap / r
		return math.cos(a) * r, math.sin(a) * r, math.atan2(math.sin(a), -math.cos(a)), 1
	end
	local far = half + lane.out
	local long = half * OVER * 2
	local along, face, grow = 0, 1, 1
	if lane.at then
		along = lane.at * half
	else
		local tail = (lane.cars - 1) * lane.gap
		local whole = lane.run + lane.stop + lane.wait
		face = if t // whole % 2 == 0 then 1 else -1
		local way = Traffic.way(lane, t % whole) * (long + tail) - car * lane.gap
		grow = smooth(math.clamp(math.min(way, long - way) / 7, 0, 1))
		along = (math.clamp(way, 0, long) - long / 2) * face
	end
	if lane.side == "N" or lane.side == "S" then
		return along, if lane.side == "N" then -far else far, if lane.at then math.pi / 2 else -face * math.pi / 2, grow
	end
	return if lane.side == "W" then -far else far, along, if lane.at then 0 elseif face > 0 then math.pi else 0, grow
end

return Traffic
