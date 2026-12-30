-- Парад и фото на вид (klarik9107): дорожка, лепестки, оркестр, шары, новые рамки и позы, задник по погоде. Без Roblox API, тест tests/paradeshow.luau.
-- Сам парад в Parade.luau, фото в Photo.luau, рисует src/client/ParadeLife.client.luau.
local MapSky = require("./MapSky")
local ParadeShow = {}

-- Новые позы машины. Встают в конец списка Photo.poses, кнопка «Поза» листает их сама.
ParadeShow.poses = {
	{ up = 4.2, pitch = 0.15, roll = 0.5, spin = 0.9 }, -- разворот в прыжке
	{ up = 0.85, pitch = 0.24, roll = -0.22, spin = 0.7 }, -- кокетливый взгляд через плечо
}

-- Новые рамки: снежная, цветочная, ночная с огоньками. Встают перед пустой «без рамки».
ParadeShow.frames = {
	{ border = { 206, 236, 255 }, side = 0.05, top = 0.1, text = { 40, 86, 140 }, dots = { { 255, 255, 255 }, { 130, 196, 246 } }, round = true },
	{ border = { 122, 190, 112 }, side = 0.055, top = 0.1, text = { 255, 250, 232 }, dots = { { 255, 164, 200 }, { 255, 232, 130 }, { 255, 255, 255 } }, round = true },
	{ border = { 34, 30, 66 }, side = 0.05, top = 0.1, text = { 255, 214, 110 }, dots = { { 255, 214, 110 }, { 255, 128, 150 }, { 120, 210, 255 }, { 150, 235, 160 } }, round = false },
}

-- Дорожка разворачивается за твоей машиной: новый кусок через STEP studs. Размер куска по его возрасту, 0..1.
ParadeShow.STEP, ParadeShow.TILES = 3.2, 70
function ParadeShow.tile(age: number): number
	local k = math.clamp(age / 0.3, 0, 1)
	return k * (1 + 0.35 * math.sin(k * math.pi))
end

-- Лепесток: житель подбрасывает его, тот кружит и опускается. Сдвиг от жителя и прозрачность.
ParadeShow.FALL = 2.6
function ParadeShow.petal(seed: number, age: number): (number, number, number, number)
	local a, far = seed * 2.4, 2 + seed * 1.7 % 5
	local k = age / ParadeShow.FALL
	local y = 3.6 + 9 * k - 13.2 * k * k
	return math.cos(a) * far * k + math.sin(age * 3 + seed) * 0.5, math.max(y, 0.12), math.sin(a) * far * k, math.clamp((k - 0.8) * 5, 0, 1)
end

-- Оркестр: у каждого свой инструмент. Руки (0..1) и подскок в такт, доля 0,5 секунды.
ParadeShow.BAND = { "drum", "trumpet", "cymbals", "tuba" }
function ParadeShow.play(kind: string, t: number, calm: boolean): (number, number)
	local beat = t * 2 % 1
	local hop = if calm then 0 else math.sin(beat * math.pi) * 0.25
	if kind == "drum" then
		return hop, math.abs(math.sin(t * 2 * math.pi)) -- на каждую долю
	elseif kind == "cymbals" then
		return hop, if t * 2 % 4 < 1 then 1 - beat else 0.25 -- раз в четыре доли
	end
	return hop, 0.6 + 0.1 * math.sin(t * math.pi)
end

-- Шары над машиной: сдвиг от крыши, качаются и отстают на ходу. n: 1..3, vx, vz: скорость машины.
function ParadeShow.balloon(n: number, t: number, vx: number, vz: number, calm: boolean): (number, number, number)
	local sway = if calm then 0.05 else 0.28
	local lag = math.min(1, 14 / math.max(math.sqrt(vx * vx + vz * vz), 1)) * 0.1
	return (n - 2) * 1.5 + math.sin(t * 1.7 + n * 2) * sway - vx * lag, 7.4 + (if n == 2 then 1.4 else 0) + math.sin(t * 2.1 + n) * sway, math.cos(t * 1.4 + n) * sway - vz * lag
end

-- Задник фото по погоде карты: rainbow, flakes, petals, sparks, stars, clouds.
function ParadeShow.back(id: string): string
	local list = MapSky.maps[id] or {}
	for _, s in list do
		if s.rainbow then
			return "rainbow"
		end
	end
	local fall = if list[1] then list[1].fall else ""
	return ({ snow = "flakes", leaf = "petals", glint = "sparks", star = "stars", rain = "rainbow" } :: { [string]: string })[fall] or "clouds"
end

-- Где висит вещь задника: вбок, вверх и вглубь от машины. Всё позади машины, лицо не закрывает.
ParadeShow.BACK = 30 -- сколько вещей
function ParadeShow.spot(kind: string, n: number, t: number, calm: boolean): (number, number, number)
	if kind == "rainbow" then -- шесть полос по пять кусков
		local band, k = (n - 1) % 6, (n - 1) // 6
		local a = math.pi * (0.1 + 0.8 * k / 4)
		local r = 24 - band * 1.5
		return math.cos(a) * r, math.sin(a) * r - 2, 26
	end
	local x = (n * 7.31) % 44 - 22
	local y = 3 + (n * 5.17) % 17
	local drift = t * (if calm then 0.2 else 0.8)
	if kind == "flakes" or kind == "petals" then
		y = 2 + (y - drift * (1 + n % 3 * 0.4)) % 18
		x += math.sin(t * 0.8 + n) * 1.2
	elseif kind == "sparks" then
		y = 2 + (y + drift) % 18
	end
	return x, y, 14 + n % 4 * 3
end

return ParadeShow
