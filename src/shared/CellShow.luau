-- Как живёт кружок с секундами и предупреждают помехи (klarik9107). Только вид. Без Roblox API, тест tests/cellshow.luau.
-- Рисует src/client/CellView.client.luau.
local CellShow = { BUILD = 0.9, FLY = 0.55, WARN = 34, LOW = 0.2, MARK = 3.2 } -- LOW: какая доля заряда считается малой, MARK: шаг следа от буста

export type Style = { shape: string, size: { number }, colors: { { number } }, tilt: number } -- tilt: наклон детали вокруг своей оси

-- Восемь украшений по краю кружка: у каждой карты свои.
CellShow.styles = {
	dock = { shape = "box", size = { 0.9, 0.24, 0.9 }, colors = { { 255, 154, 53 }, { 110, 230, 255 } }, tilt = 0.4 }, -- гайки
	moscow = { shape = "star", size = { 0.5, 0.24, 1.3 }, colors = { { 255, 90, 90 }, { 255, 214, 110 } }, tilt = 0 }, -- звёзды
	garden = { shape = "egg", size = { 1, 0.3, 1.7 }, colors = { { 255, 150, 195 }, { 255, 236, 130 } }, tilt = 0 }, -- лепестки
	abyss = { shape = "egg", size = { 0.8, 0.8, 0.8 }, colors = { { 170, 240, 255 }, { 255, 180, 170 } }, tilt = 0 }, -- пузыри и жемчуг
	village = { shape = "egg", size = { 0.7, 0.3, 1.8 }, colors = { { 255, 205, 70 }, { 255, 170, 60 } }, tilt = 0 }, -- подсолнух
	kitchen = { shape = "egg", size = { 1.1, 0.5, 1.1 }, colors = { { 255, 130, 175 }, { 120, 215, 255 } }, tilt = 0 }, -- конфеты
	attic = { shape = "egg", size = { 1.1, 0.22, 1.1 }, colors = { { 230, 90, 85 }, { 90, 190, 180 } }, tilt = 0 }, -- пуговицы
	mine = { shape = "box", size = { 0.6, 0.9, 0.6 }, colors = { { 190, 130, 255 }, { 100, 235, 175 } }, tilt = 0.8 }, -- самоцветы
	aul = { shape = "box", size = { 0.9, 0.2, 0.9 }, colors = { { 200, 60, 66 }, { 255, 206, 120 } }, tilt = 0.785 }, -- узор ковра
	iceport = { shape = "star", size = { 0.26, 0.2, 1.5 }, colors = { { 250, 252, 255 }, { 160, 222, 250 } }, tilt = 0 }, -- снежинки
	volcano = { shape = "egg", size = { 0.7, 0.9, 1.2 }, colors = { { 255, 130, 50 }, { 255, 214, 90 } }, tilt = 0 }, -- язычки огня
	airport = { shape = "box", size = { 0.4, 0.2, 1.5 }, colors = { { 250, 251, 255 }, { 110, 185, 245 } }, tilt = 0.6 }, -- перья
	lunapark = { shape = "egg", size = { 0.6, 0.6, 0.6 }, colors = { { 255, 236, 150 }, { 255, 146, 196 } }, tilt = 0 }, -- лампочки
} :: { [string]: Style }

-- Кружок собирается: деталь i из count прилетает сверху по очереди. Возвращает 0..1.
function CellShow.build(i: number, count: number, age: number): number
	local k = math.clamp((age / CellShow.BUILD - (i - 1) / count * 0.6) / 0.4, 0, 1)
	return 1 - (1 - k) ^ 3
end

-- Биение: мало заряда, кружок зовёт к себе. В спокойном режиме не мигает, а просто крупнее.
function CellShow.beat(low: boolean, calm: boolean, t: number): number
	return if not low then 1 elseif calm then 1.1 else 1.08 + math.sin(t * 7) * 0.08
end

-- Луч: издалека виден, вблизи тает, чтобы не закрывать дорогу. Возвращает прозрачность.
function CellShow.beam(gap: number): number
	return 0.95 - math.clamp((gap - 12) / 40, 0, 1) * 0.3
end

-- Помеха предупреждает: насколько поднялись знаки вокруг неё.
function CellShow.warn(gap: number): number
	return math.clamp((CellShow.WARN - gap) / 10, 0, 1)
end

-- Секунда номер i летит к машине по дуге. Возвращает, какую часть пути прошла, и высоту дуги.
function CellShow.fly(i: number, age: number): (number, number)
	local k = math.clamp((age - (i - 1) * 0.07) / CellShow.FLY, 0, 1)
	return k * k, math.sin(k * math.pi) * 4
end

return CellShow
