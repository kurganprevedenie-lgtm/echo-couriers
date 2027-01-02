-- Ветер на картах (klarik9107): порывы бегут волной через всю карту, машина поднимает свой ветерок. Без Roblox API, тест tests/wind.luau.
-- Вертушки и флажки src/client/WindModels.luau, показывает src/client/WindView.client.luau. На езду не влияет.
local Decor = require("./Decor")
local Lamps = require("./Lamps")
local Roadside = require("./Roadside")

export type Air = { angle: number, power: number, streak: { number } } -- куда дует, сила, цвет полосок порыва
local Wind = {
	MAX = 14, -- вертушек на карте
	EVERY = 9, -- секунд между порывами
	SPEED = 30, -- studs в секунду бежит порыв
	STREAKS = 3, -- полосок порыва сразу
	BITS = 6, -- деталей в полоске
	LIFE = 2.4, -- сколько секунд полоска видна
	WAKE = 8, -- машина ближе: ветерок от неё
	-- В помещении это сквозняк, под водой течение, на Луне солнечный ветер.
	maps = {
		dock = { angle = 0.3, power = 0.6, streak = { 170, 205, 255 } }, moscow = { angle = 0.5, power = 0.9, streak = { 240, 246, 255 } },
		garden = { angle = -0.3, power = 0.8, streak = { 255, 255, 240 } }, abyss = { angle = 0.1, power = 0.7, streak = { 150, 240, 230 } },
		village = { angle = 3.4, power = 1, streak = { 255, 250, 226 } }, kitchen = { angle = 0.2, power = 0.5, streak = { 255, 250, 240 } },
		attic = { angle = 0.6, power = 0.5, streak = { 255, 230, 180 } }, mine = { angle = -0.2, power = 0.5, streak = { 210, 180, 255 } },
		aul = { angle = 0.4, power = 1, streak = { 255, 244, 226 } }, iceport = { angle = 0.7, power = 1, streak = { 255, 255, 255 } },
		volcano = { angle = -0.4, power = 0.8, streak = { 255, 226, 180 } }, airport = { angle = 0.25, power = 1, streak = { 255, 255, 255 } },
		lunapark = { angle = 2.9, power = 0.7, streak = { 255, 214, 240 } },
	} :: { [string]: Air },
}

-- Вертушки стоят дальше от дороги, чем фонарики, и не рядом с ними.
Wind.spots = Roadside.once(function(known: Decor.Known): { Roadside.Spot }
	return Roadside.pick(known, { max = Wind.MAX, out = 7.6, gap = 24, body = 2, road = 6, mates = Lamps.spots(known), apart = 5 })
end)

-- Сколько секунд назад порыв прошёл через точку: 0 только что.
function Wind.phase(air: Air, x: number, z: number, t: number): number
	return (t - (x * math.cos(air.angle) + z * math.sin(air.angle)) / Wind.SPEED) % Wind.EVERY
end

-- Сила ветра в точке, 0..1. Всегда чуть дует, порыв налетает быстро и стихает медленно. wet: дождь или снег, тогда ветренее.
function Wind.at(air: Air, x: number, z: number, t: number, wet: boolean): number
	local p = Wind.phase(air, x, z, t)
	local gust = if p < 0.7 then p / 0.7 else math.max(1 - (p - 0.7) / 3.6, 0)
	local calmest = (if wet then 0.4 else 0.2) + math.sin(t * 0.9 + x * 0.05) * 0.06
	return math.clamp((calmest + (1 - calmest) * gust * gust * (3 - 2 * gust)) * air.power, 0, 1)
end

-- Ветерок от машины: чем ближе и быстрее, тем сильнее. top: скорость, при которой ветерок полный.
function Wind.wake(gap: number, speed: number, top: number): number
	return math.clamp(1 - gap / Wind.WAKE, 0, 1) ^ 0.5 * math.clamp(speed / top, 0, 1)
end

-- Вертушка разгоняется быстро, а останавливается сама, по инерции. Скорость в радианах в секунду.
function Wind.spin(speed: number, force: number, dt: number): number
	local want = force * 9
	return speed + (want - speed) * math.min(dt * (if want > speed then 3.5 else 0.7), 1)
end

-- Полоска порыва n: где её деталь i через age секунд. Вдоль ветра, вбок, вверх и насколько видна.
-- На середине пути полоска закручивает петельку, как рисуют ветер на картинках.
function Wind.streak(n: number, i: number, age: number): (number, number, number, number)
	local a = age - i * 0.07
	if a < 0 or age > Wind.LIFE then
		return 0, 0, 0, 0
	end
	local along = -34 + a * 30
	local side = (n - (Wind.STREAKS + 1) / 2) * 13 + math.sin(a * 2.2 + n * 2) * 1.6
	local up = 4 + n % 2 * 1.4 + math.sin(a * 3 + n) * 0.4
	local turn = math.clamp((a - 0.9 - n * 0.12) / 0.6, 0, 1)
	if turn > 0 and turn < 1 then
		along += math.sin(turn * math.pi * 2) * 2.2
		up += (1 - math.cos(turn * math.pi * 2)) * 1.6
	end
	return along, side, up, math.sin(math.clamp(age / Wind.LIFE, 0, 1) * math.pi) * (1 - i / (Wind.BITS + 1) * 0.6)
end

return Wind
