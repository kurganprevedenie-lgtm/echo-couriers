-- Жизнь в гараже курьера (klarik9107): вымпелы, окно с погодой, подъёмник, краска, лампы и лежанки. Где что и когда движется.
-- Без Roblox API, тест tests/garageshow.luau. Показывает src/client/GarageLife.client.luau.
local GarageShow = { DROPS = 12, WINDOW = { w = 9, h = 6.4 }, LIFT = 7, PAINT = 9 }

-- Цвет вымпела, небо за окном и подарок босса на полке: egg (шар), box (коробка), star (звезда), cone (колпак).
GarageShow.maps = {
	dock = { flag = { 90, 220, 255 }, sky = { 40, 44, 96 }, hill = { 70, 96, 170 }, gift = "star" },
	moscow = { flag = { 236, 76, 84 }, sky = { 176, 208, 236 }, hill = { 246, 250, 255 }, gift = "egg" },
	garden = { flag = { 120, 214, 110 }, sky = { 150, 216, 250 }, hill = { 96, 184, 92 }, gift = "cone" },
	abyss = { flag = { 60, 220, 205 }, sky = { 22, 78, 116 }, hill = { 40, 128, 140 }, gift = "egg" },
	village = { flag = { 255, 190, 100 }, sky = { 255, 214, 160 }, hill = { 146, 180, 82 }, gift = "box" },
	kitchen = { flag = { 255, 150, 196 }, sky = { 255, 236, 214 }, hill = { 236, 170, 130 }, gift = "cone" },
	attic = { flag = { 170, 146, 255 }, sky = { 74, 62, 112 }, hill = { 150, 106, 82 }, gift = "box" },
	mine = { flag = { 186, 120, 240 }, sky = { 48, 40, 66 }, hill = { 110, 84, 124 }, gift = "star" },
	aul = { flag = { 255, 128, 104 }, sky = { 180, 224, 246 }, hill = { 150, 176, 104 }, gift = "egg" },
	iceport = { flag = { 150, 232, 255 }, sky = { 170, 214, 240 }, hill = { 232, 248, 255 }, gift = "star" },
	volcano = { flag = { 255, 136, 60 }, sky = { 255, 176, 120 }, hill = { 104, 78, 84 }, gift = "cone" },
	airport = { flag = { 110, 180, 255 }, sky = { 140, 206, 255 }, hill = { 190, 220, 236 }, gift = "egg" },
	lunapark = { flag = { 206, 130, 255 }, sky = { 46, 34, 86 }, hill = { 190, 180, 214 }, gift = "star" },
} :: { [string]: any }

-- Карта за окном: последняя, где есть звёзды, иначе первая. cups: звёзды по порядку карт.
function GarageShow.last(ids: { string }, cups: { number }): string
	local id = ids[1]
	for i, map in ids do
		if (cups[i] or 0) > 0 then
			id = map
		end
	end
	return id
end

-- Лампа номер i включается по очереди: 0 темно, 1 горит.
function GarageShow.lamp(i: number, t: number): number
	return math.clamp((t - 0.15 - i * 0.16) * 6, 0, 1)
end

-- Высота подъёмника: вверх, постоять, вниз, постоять. Всегда плавно.
function GarageShow.lift(t: number): number
	local k = t % 16
	local up = if k < 4 then k / 4 elseif k < 9 then 1 elseif k < 13 then 1 - (k - 9) / 4 else 0
	return up * up * (3 - 2 * up) * 3.2
end

-- Капля краски: высота (1 у банки, 0 на полу), размер лужицы 0..1, насколько высохла 0..1, номер цвета.
function GarageShow.paint(t: number): (number, number, number, number)
	local k = t % GarageShow.PAINT
	local fall = if k < 0.6 then 1 - (k / 0.6) ^ 2 else 0
	local size = math.clamp((k - 0.6) / 0.5, 0, 1)
	local dry = math.clamp((k - 2.5) / (GarageShow.PAINT - 3), 0, 1)
	return fall, size, dry, math.floor(t / GarageShow.PAINT)
end

-- Капля, снежинка или лист за окном: x и y от -0.5 до 0.5 рамы. Наружу не вылетает.
function GarageShow.drop(i: number, t: number, speed: number, wind: number): (number, number)
	local y = 0.5 - ((i * 0.377 + t * math.clamp(speed, -40, 40) / 26) % 1)
	local x = ((i * 0.618 + t * math.clamp(wind, -8, 8) / 40 + math.sin(t + i) * 0.02) % 1) - 0.5
	return x, y
end

-- Питомцы на лежанках: те, кому не хватило места на прогулке. Не больше трёх.
function GarageShow.sleepers(all: { [string]: any }, walking: { string }): { string }
	local list = {}
	for id in all do
		if not table.find(walking, id) then
			table.insert(list, id)
		end
	end
	table.sort(list)
	for i = #list, 4, -1 do
		table.remove(list, i)
	end
	return list
end

return GarageShow
