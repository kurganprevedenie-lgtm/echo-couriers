-- Карта «Луна-парк на Луне»: в середине колесо обозрения, вокруг него едет поезд. Последняя и самая большая. Без Roblox API.
-- Новое здесь: упругие кратеры. Машина отскакивает от края и медленно пролетает над ямой, эхо там не мешает (Lunapark.float, Lunapark.lift).
-- И понемногу всё прежнее: каток, бегущие дорожки, карусели-круги, поезд по расписанию.
local Lunapark = {}

Lunapark.size = 408
Lunapark.battery = 70

Lunapark.walls = {
	-- Край парка
	{ x = 0, z = -203, w = 408, d = 2 },
	{ x = 0, z = 203, w = 408, d = 2 },
	{ x = -203, z = 0, w = 2, d = 408 },
	{ x = 203, z = 0, w = 2, d = 408 },
	-- Колесо обозрения
	{ x = 0, z = 0, w = 40, d = 24 },
	-- Киоски внутри кольца поезда: попкорн, вата, билеты, мороженое
	{ x = -44, z = -32, w = 20, d = 16 },
	{ x = 44, z = -32, w = 20, d = 16 },
	{ x = -44, z = 32, w = 20, d = 16 },
	{ x = 44, z = 32, w = 20, d = 16 },
	-- Юг, первый ряд: тир, комната смеха, шатёр гадалки, автодром
	{ x = -150, z = 92, w = 52, d = 28 },
	{ x = -80, z = 92, w = 44, d = 28 },
	{ x = 80, z = 92, w = 44, d = 28 },
	{ x = 150, z = 92, w = 52, d = 28 },
	-- Юг, второй ряд: ракетная площадка, вход, магазин шаров
	{ x = -112, z = 158, w = 56, d = 28 },
	{ x = 0, z = 158, w = 56, d = 28 },
	{ x = 112, z = 158, w = 56, d = 28 },
	-- Середина по бокам: ледовый домик и цирк
	{ x = -140, z = 0, w = 50, d = 44 },
	{ x = 140, z = 0, w = 50, d = 44 },
	-- Север, первый ряд: чашки, замок, музей Луны, лабиринт зеркал
	{ x = -150, z = -92, w = 52, d = 28 },
	{ x = -80, z = -92, w = 44, d = 28 },
	{ x = 80, z = -92, w = 44, d = 28 },
	{ x = 150, z = -92, w = 52, d = 28 },
	-- Север, второй ряд: горка, сцена, планетарий
	{ x = -112, z = -158, w = 56, d = 28 },
	{ x = 0, z = -158, w = 56, d = 28 },
	{ x = 112, z = -158, w = 56, d = 28 },
}

-- Упругие кратеры: r радиус. Над серединой машина выше всего.
Lunapark.craters = {
	{ x = 0, z = 94, r = 20 },
	{ x = 0, z = -94, r = 20 },
	{ x = -56, z = 158, r = 15 },
	{ x = 56, z = 158, r = 15 },
	{ x = -140, z = -50, r = 16 },
	{ x = 140, z = -50, r = 16 },
}

-- Кратер под этой точкой и как далеко от его середины: 0 в центре, 1 на краю.
local function over(x: number, z: number): (any, number)
	for _, c in Lunapark.craters do
		local far = math.sqrt((x - c.x) ^ 2 + (z - c.z) ^ 2) / c.r
		if far < 1 then
			return c, far
		end
	end
	return nil, 1
end

-- Летит ли здесь машина: в полёте она едет по инерции, тормоза и ленты не действуют.
function Lunapark.float(x: number, z: number): boolean
	return (over(x, z)) ~= nil
end

-- Высота полёта зависит только от места, поэтому эхо пролетает точно так же, как в своей поездке.
function Lunapark.lift(x: number, z: number, _t: number?): number
	local c, far = over(x, z)
	return if c then (3 + c.r * 0.45) * (1 - far * far) else 0
end

-- Поезд едет по кольцу вокруг колеса: паровоз и два вагона, по часовой стрелке, всегда одинаково.
local TRAIN = { x = 70, z = 58, speed = 22, cars = 3, gap = 11, length = 9, width = 6 }
Lunapark.TRAIN = TRAIN
local LOOP = (TRAIN.x + TRAIN.z) * 4
Lunapark.LOOP = LOOP / TRAIN.speed -- секунд на круг

-- Место на рельсах через far studs от северо-западного угла: x, z и куда едет (1 вправо, 2 вниз, 3 влево, 4 вверх).
function Lunapark.rail(far: number): (number, number, number)
	local k = far % LOOP
	if k < TRAIN.x * 2 then
		return k - TRAIN.x, -TRAIN.z, 1
	end
	k -= TRAIN.x * 2
	if k < TRAIN.z * 2 then
		return TRAIN.x, k - TRAIN.z, 2
	end
	k -= TRAIN.z * 2
	if k < TRAIN.x * 2 then
		return TRAIN.x - k, TRAIN.z, 3
	end
	return -TRAIN.x, TRAIN.z - (k - TRAIN.x * 2), 4
end

-- Где вагон в эту секунду. 1: паровоз.
function Lunapark.car(index: number, t: number): (number, number, number)
	return Lunapark.rail(t * TRAIN.speed - (index - 1) * TRAIN.gap)
end

function Lunapark.moving(t: number): { any }
	local list = {}
	for i = 1, TRAIN.cars do
		local x, z, way = Lunapark.car(i, t)
		if way % 2 == 1 then
			list[i] = { x = x, z = z, w = TRAIN.length, d = TRAIN.width, push = "z" }
		else
			list[i] = { x = x, z = z, w = TRAIN.width, d = TRAIN.length, push = "x" }
		end
	end
	return list
end

-- Переезд в этой точке мигает: паровоз будет здесь меньше чем через две секунды или поезд ещё едет.
function Lunapark.warning(x: number, z: number, t: number): boolean
	for step = 0, 8 do
		local far = t * TRAIN.speed + step * TRAIN.speed / 4
		local tx, tz = Lunapark.rail(far)
		if math.abs(tx - x) < 7 and math.abs(tz - z) < 7 then
			return true
		end
	end
	for i = 1, TRAIN.cars do
		local tx, tz = Lunapark.car(i, t)
		if math.abs(tx - x) < 8 and math.abs(tz - z) < 8 then
			return true
		end
	end
	return false
end

-- На рельсах: здесь нельзя останавливаться и ждать.
function Lunapark.crossing(x: number, z: number): boolean
	local near = TRAIN.width / 2 + 3
	local ax, az = math.abs(x), math.abs(z)
	return (math.abs(ax - TRAIN.x) < near and az < TRAIN.z + near) or (math.abs(az - TRAIN.z) < near and ax < TRAIN.x + near)
end

-- Бегущие дорожки и карусели
Lunapark.belts = {
	{ x = 140, z = 42, w = 110, d = 12, vx = 13, vz = 0 },
	{ x = 140, z = 62, w = 110, d = 12, vx = -13, vz = 0 },
}
Lunapark.turntables = {
	{ x = -56, z = -158, r = 13, spin = 0.8 },
	{ x = 56, z = -158, r = 13, spin = -0.8 },
}
function Lunapark.carry(x: number, z: number): (number, number, number)
	for _, b in Lunapark.belts do
		if math.abs(x - b.x) < b.w / 2 and math.abs(z - b.z) < b.d / 2 then
			return b.vx, b.vz, 0
		end
	end
	for _, d in Lunapark.turntables do
		local px, pz = x - d.x, z - d.z
		if px * px + pz * pz < d.r * d.r then
			return d.spin * pz, -d.spin * px, d.spin
		end
	end
	return 0, 0, 0
end

-- Каток
Lunapark.rink = { x = -141, z = 50, w = 114, d = 46 }
function Lunapark.terrainAt(x: number, z: number): (string, number)
	local r = Lunapark.rink
	if math.abs(x - r.x) < r.w / 2 and math.abs(z - r.z) < r.d / 2 then
		return "ice", 1
	end
	return "normal", 1
end

local pi = math.pi
Lunapark.routes = {
	{ id = "lunik", name = "Кролик Луник", line = "Морковка. Тут она легче пёрышка.", after = "Хрум! Ой, улетела. Лови её!", sx = -56, sz = 192, yaw = 0, gx = -34, gz = 74, cx = -32.5, cz = 158 },
	{ id = "popkorn", name = "Дядя Попкорн", line = "Соль. Его зёрна долетают до самой Земли.", after = "Солю аккуратно. Упс, посолил космос.", sx = 190, sz = 190, yaw = pi / 2, gx = 26, gz = 126, cx = 112, cz = 139.5 },
	{ id = "kassir", name = "Кассир Трёхглаз", line = "Очки на три глаза. Еле нашли!", after = "Вижу вас! И вас! И вас! А, вы тут один.", sx = 192, sz = 52, yaw = pi / 2, gx = 46, gz = 14, cx = 140, cz = 26.5 },
	{ id = "vata", name = "Принцесса Вата", line = "Палочка. Без неё она расползается.", after = "Держусь! Только не облизывайте меня.", sx = -190, sz = 50, yaw = -pi / 2, gx = -46, gz = 14, cx = -140, cz = 26.5 },
	{ id = "kometych", name = "Дед Комета", line = "Расчёска для хвоста. Хвост длиной с улицу.", after = "Причешусь к следующему прилёту. Лет через сто.", sx = -190, sz = -190, yaw = -pi / 2, gx = 36, gz = -74, cx = -112, cz = -139.5 },
	{ id = "zhongler", name = "Жонглёр Хоп", line = "Шестой мячик. Остальные пять в воздухе.", after = "Поймал все! Тут они падают очень медленно.", sx = 190, sz = -190, yaw = pi / 2, gx = -36, gz = -74, cx = 112, cz = -139.5 },
	{ id = "silach", name = "Силач Мышонок", line = "Гантеля. На Луне он поднимает автобус!", after = "Раз! Два! На Земле об этом ни слова.", sx = -190, sz = 0, yaw = -pi / 2, gx = 0, gz = -30, cx = -140, cz = -26.5 },
	{ id = "gadalka", name = "Гадалка Звездана", line = "Новый шар. В старом всё время шёл футбол.", after = "Вижу, вижу! Вы сейчас поедете дальше.", sx = 190, sz = 0, yaw = pi / 2, gx = 0, gz = 30, cx = 140, cz = -26.5 },
	{ id = "tuzik", name = "Луноход Тузик", line = "Косточка. Зарыть негде, кругом одни ямы.", after = "Зарыл! Теперь тут на одну яму больше.", sx = 0, sz = 190, yaw = 0, gx = 104, gz = -26, cx = 58.5, cz = 32 },
	{ id = "mim", name = "Мим Тишина", line = "Невидимая коробка. Осторожно, тяжёлая!", after = "Молчит, но показывает: коробка что надо!", sx = 0, sz = -190, yaw = pi, gx = -104, gz = 26, cx = -58.5, cz = -32 },
	{ id = "fotograf", name = "Фотограф Вспых", line = "Плёнка. На его снимках все моргают.", after = "Скажите «сыр»! Ой, Луна откусила краешек.", sx = 190, sz = -126, yaw = pi / 2, gx = -150, gz = 126, cx = 24.5, cz = 0 },
	{ id = "direktor", name = "Директор Месяц", line = "Праздничный торт. Сегодня парку сто лет!", after = "Спасибо, курьеры! Без вас праздника бы не было.", sx = -190, sz = 126, yaw = -pi / 2, gx = 150, gz = -126, cx = -24.5, cz = 0 },
}

return Lunapark
