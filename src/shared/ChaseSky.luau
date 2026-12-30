-- Погода «Облавы» (klarik9107): каждый раунд своя. Только вид, на езду и дронов не влияет. Без Roblox API, тест tests/chasesky.luau.
export type RGB = { number }
export type Sky = {
	id: string,
	name: string, -- стоит в надписи «В городе ...»
	light: RGB, -- общий свет. Дорогу видно всегда: темнее 150 не ставим
	fall: string?, -- что падает: rain | snow | leaf
	drops: number, -- сколько падает сразу вокруг робота
	speed: number, -- как быстро падает, studs в секунду
	wind: number, -- как сносит вбок
	color: { RGB },
	wet: boolean?, -- лужи на дороге и круги от капель
	drift: boolean?, -- сугробы у стен
	haze: number, -- густота тумана, 0..10
	lamps: number, -- во сколько раз ярче фары, 1..1.6
}

local Sky = { LIMIT = 90, FLOOR = 150 }

Sky.list = {
	{ id = "clear", name = "ясная ночь", light = { 205, 206, 226 }, drops = 0, speed = 0, wind = 0, color = {}, haze = 0, lamps = 1 },
	{ id = "rain", name = "дождь", light = { 172, 186, 214 }, fall = "rain", drops = 46, speed = 46, wind = 5, color = { { 190, 220, 255 } }, wet = true, haze = 0, lamps = 1.4 },
	{ id = "snow", name = "снегопад", light = { 208, 218, 240 }, fall = "snow", drops = 54, speed = 7, wind = 3, color = { { 250, 252, 255 } }, drift = true, haze = 0, lamps = 1.2 },
	{ id = "leaf", name = "листопад", light = { 226, 200, 178 }, fall = "leaf", drops = 30, speed = 5, wind = 7, color = { { 236, 150, 60 }, { 214, 92, 60 }, { 240, 200, 90 } }, haze = 0, lamps = 1 },
	{ id = "fog", name = "туман", light = { 188, 198, 206 }, drops = 0, speed = 0, wind = 2, color = {}, haze = 9, lamps = 1.6 },
	{ id = "dawn", name = "рассвет", light = { 236, 206, 200 }, drops = 0, speed = 0, wind = 0, color = {}, haze = 3, lamps = 1 },
} :: { Sky }

-- Следующая погода: любая, кроме прошлой. roll от 0 до 1.
function Sky.pick(last: string?, roll: number): Sky
	local left = {}
	for _, s in Sky.list do
		if s.id ~= last then
			table.insert(left, s)
		end
	end
	return left[math.min(math.floor(roll * #left) + 1, #left)]
end

-- Капля живёт в коробке вокруг робота: ушла за край, появилась с другой стороны. Так хватает малого числа деталей.
function Sky.wrap(at: number, middle: number, half: number): number
	return middle + (at - middle + half) % (2 * half) - half
end

return Sky
