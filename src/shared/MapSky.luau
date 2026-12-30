-- Погода на картах (klarik9107): у каждой своя, меняется по ходу смены. Только вид, на езду не влияет. Без Roblox API, тест tests/mapsky.luau.
-- Рисует src/client/MapWeather.client.luau. У «Облавы» погода отдельная: ChaseSky.luau.
export type Sky = {
	from: number, to: number, -- какая часть смены: 0 начало, 1 конец
	fall: string, -- rain дождь, snow снег, leaf листья и перья, glint искорки, star падающие звёзды
	drops: number, -- сколько деталей сразу
	speed: number, wind: number, -- studs в секунду. speed меньше нуля: поднимается вверх
	color: { { number } },
	gloom: number, -- насколько тучи закрыли солнце, 0..1
	storm: boolean?, -- вдали тихо сверкают зарницы
	rainbow: boolean?, -- после неё до конца смены стоит радуга
}

local MapSky = { LIMIT = 50, WIDE = 52, DEEP = 46, HIGH = 30 }

local WATER = { { 190, 220, 255 } }
MapSky.maps = {
	dock = { { from = 0.2, to = 1, fall = "star", drops = 6, speed = 90, wind = 60, color = { { 200, 235, 255 }, { 255, 230, 180 } }, gloom = 0 } },
	moscow = { { from = 0.15, to = 0.6, fall = "snow", drops = 40, speed = 8, wind = 6, color = { { 250, 252, 255 } }, gloom = 0.3 } }, -- снегопад: зима там и так
	garden = { { from = 0.25, to = 0.6, fall = "rain", drops = 44, speed = 46, wind = 5, color = WATER, gloom = 0.7, rainbow = true } },
	abyss = { { from = 0.2, to = 1, fall = "glint", drops = 26, speed = -5, wind = 1, color = { { 190, 245, 255 }, { 120, 250, 220 } }, gloom = 0 } },
	village = { { from = 0.3, to = 0.65, fall = "rain", drops = 40, speed = 42, wind = -6, color = WATER, gloom = 0.6, storm = true, rainbow = true } },
	kitchen = { { from = 0.3, to = 0.7, fall = "snow", drops = 26, speed = 4, wind = 1, color = { { 255, 250, 238 } }, gloom = 0 } }, -- сахарная пудра
	attic = { { from = 0, to = 1, fall = "glint", drops = 24, speed = 1.2, wind = 0.8, color = { { 255, 226, 170 } }, gloom = 0 } }, -- пылинки в луче
	mine = { { from = 0.2, to = 1, fall = "glint", drops = 26, speed = 3, wind = 0.5, color = { { 190, 140, 250 }, { 110, 230, 170 }, { 255, 130, 150 } }, gloom = 0 } },
	aul = { { from = 0.2, to = 0.6, fall = "leaf", drops = 28, speed = 4, wind = 6, color = { { 255, 190, 200 }, { 255, 225, 210 }, { 250, 170, 110 } }, gloom = 0 } }, -- лепестки абрикоса
	iceport = { { from = 0, to = 0.55, fall = "snow", drops = 46, speed = 9, wind = 9, color = { { 250, 252, 255 } }, gloom = 0.35 } },
	volcano = { { from = 0.3, to = 1, fall = "glint", drops = 30, speed = -4, wind = 3, color = { { 255, 150, 60 }, { 255, 210, 90 } }, gloom = 0 } }, -- искры от лавы
	airport = { { from = 0.3, to = 0.7, fall = "leaf", drops = 22, speed = 4, wind = 9, color = { { 255, 255, 255 }, { 214, 232, 250 } }, gloom = 0 } }, -- пёрышки
	lunapark = { { from = 0.1, to = 1, fall = "star", drops = 6, speed = 80, wind = -70, color = { { 255, 236, 180 }, { 255, 190, 225 } }, gloom = 0 } },
} :: { [string]: { Sky } }

-- part: какая часть смены позади.
function MapSky.at(id: string, part: number): Sky?
	for _, s in MapSky.maps[id] or {} do
		if part >= s.from and part < s.to or (part >= 1 and s.to == 1) then
			return s
		end
	end
	return nil
end

function MapSky.rainbow(id: string, part: number): boolean
	for _, s in MapSky.maps[id] or {} do
		if s.rainbow and part >= s.to then
			return true
		end
	end
	return false
end

-- Порывы: ветер то стихает, то налетает. На сколько умножить снос.
function MapSky.gust(t: number): number
	local wave = math.sin(t * 0.55) * 0.6 + math.sin(t * 1.37 + 2) * 0.4
	return 0.5 + 0.35 * (wave + 1) + 1.2 * math.max(wave, 0) ^ 2
end

-- Зарница: раз в 12 секунд, два мягких всплеска. В спокойном режиме её не показываем.
function MapSky.flash(t: number): number
	local at = t % 12 - 5 - (t // 12) % 4
	if at < 0 or at > 0.9 then
		return 0
	end
	local first, second = math.max(1 - math.abs(at - 0.15) / 0.15, 0), math.max(1 - math.abs(at - 0.55) / 0.35, 0)
	return math.max(first * 0.6, second)
end

return MapSky
