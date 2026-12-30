-- Жизнь в меню (klarik9107): небо по часам игрока, погода, созвездие-грузовик из звёзд карт, места по бокам сумки, облака при старте.
-- Без Roblox API, тест tests/menushow.luau. Показывает src/client/MenuLife.client.luau.
local MenuShow = { FLY = 0.85, DROPS = 22, WALK = 4.4 }

type Look = { at: number, top: { number }, bottom: { number }, planet: { number }, stars: number }
-- Час, верх неба, низ неба, планета внизу, насколько видно звёзды. Между часами цвет переходит плавно.
local HOURS: { Look } = {
	{ at = 0, top = { 13, 19, 49 }, bottom = { 41, 97, 136 }, planet = { 45, 145, 166 }, stars = 1 },
	{ at = 5, top = { 22, 26, 66 }, bottom = { 90, 92, 150 }, planet = { 60, 140, 160 }, stars = 0.9 },
	{ at = 7, top = { 74, 92, 158 }, bottom = { 255, 184, 150 }, planet = { 120, 190, 160 }, stars = 0.35 },
	{ at = 10, top = { 62, 134, 206 }, bottom = { 176, 226, 246 }, planet = { 104, 200, 140 }, stars = 0.12 },
	{ at = 16, top = { 66, 128, 200 }, bottom = { 196, 224, 236 }, planet = { 110, 196, 132 }, stars = 0.12 },
	{ at = 19, top = { 70, 58, 130 }, bottom = { 255, 150, 112 }, planet = { 120, 130, 150 }, stars = 0.5 },
	{ at = 21, top = { 22, 24, 66 }, bottom = { 84, 76, 146 }, planet = { 56, 128, 160 }, stars = 0.9 },
	{ at = 24, top = { 13, 19, 49 }, bottom = { 41, 97, 136 }, planet = { 45, 145, 166 }, stars = 1 },
}

local function mix(a: { number }, b: { number }, k: number): { number }
	return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k }
end

function MenuShow.sky(hour: number): Look
	hour = hour % 24
	for i = 1, #HOURS - 1 do
		local a, b = HOURS[i], HOURS[i + 1]
		if hour <= b.at then
			local k = (hour - a.at) / (b.at - a.at)
			return { at = hour, top = mix(a.top, b.top, k), bottom = mix(a.bottom, b.bottom, k), planet = mix(a.planet, b.planet, k), stars = a.stars + (b.stars - a.stars) * k }
		end
	end
	return HOURS[1]
end

-- Созвездие «Грузовик»: по звезде на карту. x и y от 0 до 1 внутри рамки, линии соединяют соседей по кругу.
MenuShow.TRUCK = {
	{ 0.02, 0.72 }, { 0.02, 0.18 }, { 0.3, 0.12 }, { 0.58, 0.18 }, { 0.6, 0.4 }, { 0.78, 0.4 }, { 0.93, 0.58 },
	{ 0.98, 0.76 }, { 0.84, 0.92 }, { 0.68, 0.78 }, { 0.46, 0.78 }, { 0.3, 0.94 }, { 0.14, 0.78 },
}

-- Место звезды номер i, если карт стало больше: лишние садятся кругом вокруг кабины.
function MenuShow.star(i: number): (number, number)
	local p = MenuShow.TRUCK[i]
	if p then
		return p[1], p[2]
	end
	local a = i * 2.4
	return 0.5 + math.cos(a) * 0.12, 0.5 + math.sin(a) * 0.12
end

-- Свободные места на экране: где рисовать созвездие и витрину питомца (в точках экрана). Не влезает: nil.
export type Box = { x: number, y: number, w: number, h: number }
function MenuShow.boxes(width: number, height: number): (Box?, Box?)
	local scale = math.min(2.25, width / 304, height / 232) -- так же считает размер сумки UiMenu
	local side = (width - 264 * scale) / 2
	if side >= 150 then
		local w = math.min(side - 36, 330)
		local h = math.min(w * 0.7, height * 0.4)
		return { x = (side - w) / 2, y = height * 0.14, w = w, h = h }, { x = width - side + (side - w) / 2, y = height * 0.2, w = w, h = math.min(w * 1.1, height * 0.5) }
	end
	local above = (height - 216 * scale) / 2
	if above >= 190 then
		local h = math.min(above - 100, 150)
		return { x = width / 2 - h * 0.75, y = 76, w = h * 1.5, h = h }, nil
	end
	return nil, nil
end

-- Капля погоды: x и y от 0 до 1 экрана.
function MenuShow.drop(i: number, t: number, fall: string): (number, number)
	local speed = if fall == "rain" then 0.9 elseif fall == "star" then 0.55 elseif fall == "snow" then 0.09 elseif fall == "leaf" then 0.12 else -0.05
	local lane = i * 0.618 % 1
	local y = (i * 0.377 + t * speed * (0.8 + lane * 0.4)) % 1
	local x = (lane + (if fall == "star" then t * 0.4 else math.sin(t * 0.7 + i) * 0.02)) % 1
	return x, y
end

-- Всё собрано: на каждой карте три звезды.
function MenuShow.full(ids: { string }, maps: { [string]: any }?): boolean
	for _, id in ids do
		local best = maps and maps[id]
		if not best or (best.stars or 0) < 3 then
			return false
		end
	end
	return true
end

-- Облака при старте разъезжаются от середины: сдвиг 0..1 и прозрачность. В спокойном режиме просто тают.
function MenuShow.cloud(t: number, calm: boolean): (number, number)
	local k = math.clamp(t / MenuShow.FLY, 0, 1)
	return if calm then 0 else k * k * 1.4, math.clamp(k * 1.5 - 0.35, if calm then k else 0, 1)
end

return MenuShow
