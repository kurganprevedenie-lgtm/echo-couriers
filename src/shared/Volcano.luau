-- Карта «Остров Вулкан»: в середине вулкан, от него три лавовые реки. Без Roblox API.
-- Новое здесь: лава в бродах поднимается и опускается по расписанию (Volcano.lava), гейзеры подбрасывают и разгоняют (Volcano.spout).
-- Через каждую реку есть каменный мост: дорога длиннее, но открыта всегда.
local Volcano = {}

Volcano.size = 306
Volcano.battery = 56

local W = 18 -- ширина реки
Volcano.walls = {
	-- Берег острова
	{ x = 0, z = -152, w = 306, d = 2 },
	{ x = 0, z = 152, w = 306, d = 2 },
	{ x = -152, z = 0, w = 2, d = 306 },
	{ x = 152, z = 0, w = 2, d = 306 },
	-- Вулкан
	{ x = 0, z = -10, w = 44, d = 44 },
	-- Южная река: у вулкана, между бродом и мостом, у моря
	{ x = 0, z = 26, w = W, d = 28 },
	{ x = 0, z = 87, w = W, d = 46 },
	{ x = 0, z = 140.5, w = W, d = 21 },
	-- Западная река
	{ x = -32, z = -10, w = 20, d = W },
	{ x = -88, z = -10, w = 44, d = W },
	{ x = -140.5, z = -10, w = 21, d = W },
	-- Восточная река
	{ x = 32, z = -10, w = 20, d = W },
	{ x = 88, z = -10, w = 44, d = W },
	{ x = 140.5, z = -10, w = 21, d = W },
	-- Север: обсерватория, кузница, каменные идолы, теплица, музей динозавров
	{ x = -90, z = -100, w = 44, d = 26 },
	{ x = 90, z = -100, w = 44, d = 26 },
	{ x = 0, z = -112, w = 36, d = 22 },
	{ x = -95, z = -50, w = 40, d = 26 },
	{ x = 95, z = -50, w = 40, d = 26 },
	-- Юг: горячие источники, рынок фруктов, хижины, лодочная, кафе, маяк-пальма
	{ x = -88, z = 46, w = 44, d = 28 },
	{ x = -46, z = 96, w = 34, d = 24 },
	{ x = -104, z = 104, w = 36, d = 24 },
	{ x = 88, z = 46, w = 44, d = 28 },
	{ x = 46, z = 96, w = 34, d = 24 },
	{ x = 104, z = 104, w = 36, d = 24 },
}

-- Броды: середина, размер и сдвиг расписания. push: в какую сторону лава выносит машину на берег.
Volcano.fords = {
	{ x = 0, z = 52, w = W, d = 24, shift = 0, push = "x" },
	{ x = -54, z = -10, w = 24, d = W, shift = 6, push = "z" },
	{ x = 54, z = -10, w = 24, d = W, shift = 12, push = "z" },
}
local LAVA = { period = 18, low = 10, rise = 1, high = 6 }
Volcano.LAVA = LAVA

-- Высота лавы в броде от 0 (камни сухие, можно ехать) до 1 (закрыто). Каждый круг одинаково.
function Volcano.lava(index: number, t: number): number
	local p = (t + Volcano.fords[index].shift) % LAVA.period
	local k = if p < LAVA.low then 0
		elseif p < LAVA.low + LAVA.rise then (p - LAVA.low) / LAVA.rise
		elseif p < LAVA.low + LAVA.rise + LAVA.high then 1
		else 1 - (p - LAVA.low - LAVA.rise - LAVA.high) / (LAVA.period - LAVA.low - LAVA.rise - LAVA.high)
	return k * k * (3 - 2 * k)
end

-- За полторы секунды до подъёма камни по краям брода мигают и не гаснут, пока закрыто.
function Volcano.warning(index: number, t: number): boolean
	return (t + Volcano.fords[index].shift) % LAVA.period >= LAVA.low - 1.5
end

local SHUT = 0.5 -- с такой высоты лава уже закрывает путь
function Volcano.moving(t: number): { any }
	local list = {}
	for i, ford in Volcano.fords do
		if Volcano.lava(i, t) > SHUT then
			table.insert(list, ford)
		end
	end
	return list
end

-- На реке или в броде: здесь нельзя останавливаться и ждать.
function Volcano.crossing(x: number, z: number): boolean
	return (math.abs(z + 10) < W / 2 + 2 and math.abs(x) > 20) or (math.abs(x) < W / 2 + 2 and z > 10)
end

-- Гейзеры: круг на земле, раз в 8 секунд бьёт струя.
Volcano.geysers = {
	{ x = 0, z = -72, shift = 0 },
	{ x = -70, z = 72, shift = 3 },
	{ x = 70, z = 72, shift = 5 },
	{ x = -128, z = -75, shift = 6 },
	{ x = 128, z = -75, shift = 2 },
}
local SPOUT = { period = 8, quiet = 5, reach = 5.5, height = 5 }
Volcano.SPOUT = SPOUT

-- Сила струи от 0 до 1.
function Volcano.spout(index: number, t: number): number
	local p = (t + Volcano.geysers[index].shift) % SPOUT.period
	return if p < SPOUT.quiet then 0 else math.sin((p - SPOUT.quiet) / (SPOUT.period - SPOUT.quiet) * math.pi)
end

-- Насколько струя приподнимает машину в этой точке, studs. По месту и времени, поэтому эхо подлетает там же, где и в своей поездке.
function Volcano.lift(x: number, z: number, t: number): number
	for i, g in Volcano.geysers do
		local far = math.sqrt((x - g.x) ^ 2 + (z - g.z) ^ 2)
		if far < SPOUT.reach then
			local k = 1 - (far / SPOUT.reach) ^ 2
			return SPOUT.height * k * Volcano.spout(i, t)
		end
	end
	return 0
end

local pi = math.pi
Volcano.routes = {
	{ id = "perchik", name = "Попугай Перчик", line = "Будильник. Он повторяет всё за мной.", after = "Доброе утро! Ой, это же я.", sx = 30, sz = -102, yaw = math.pi * 3 / 4, gx = 24, gz = 72, cx = 115, cz = 50 },
	{ id = "magma", name = "Профессор Магма", line = "Градусник для вулкана. Держать под мышкой.", after = "Тридцать шесть и шесть!", sx = -126, sz = 6, yaw = -math.pi / 4, gx = 54, gz = 20, cx = 80, cz = 65 },
	{ id = "dinya", name = "Динозаврик Диня", line = "Большое яйцо. Шевелится и хихикает.", after = "Это братик! Весь в меня.", sx = -75, sz = 140, yaw = -math.pi / 4, gx = 136, gz = 20, cx = -85, cz = 120 },
	{ id = "pemza", name = "Черепаха Пемза", line = "Кеды для пробежки. Старт был вчера.", after = "Бегу! Вот сейчас. Почти.", sx = 12, sz = 126, yaw = 0, gx = 0, gz = -90, cx = 100, cz = 65 },
	{ id = "kapi", name = "Капибара Нега", line = "Резиновая уточка для горячей ванны.", after = "Плавает! Нас уже двое.", sx = 78, sz = 114, yaw = math.pi / 4, gx = -36, gz = -50, cx = -90, cz = 65 },
	{ id = "tihonya", name = "Ленивец Тихоня", line = "Подушка. Срочно! Ну, как получится.", after = "Так быстро? Я не уснул.", sx = 102, sz = 126, yaw = math.pi / 4, gx = -54, gz = -40, cx = -120, cz = -50 },
	{ id = "kokos", name = "Краб Кокос", line = "Кокос. Внутри, кажется, кто-то живёт.", after = "Это мой дом! Спасибо!", sx = -90, sz = -24, yaw = -math.pi / 4, gx = 50, gz = 30, cx = -25, cz = 85 },
	{ id = "zharik", name = "Саламандра Жарик", line = "Перец для супа. Нести в варежках!", after = "Суп дымится. И я немного.", sx = 108, sz = -30, yaw = -math.pi * 3 / 4, gx = -30, gz = 14, cx = 70, cz = -45 },
	{ id = "tumba", name = "Идол Тумба", line = "Крем от солнца. Стоит на пляже тысячу лет.", after = "Ещё тысячу лет простою!", sx = -12, sz = 48, yaw = math.pi / 4, gx = -140, gz = 130, cx = -115, cz = 45 },
	{ id = "perchik", name = "Попугай Перчик", line = "Рупор. Вулкан что-то бормочет.", after = "Говорит: «Апчхи». Бежим?", sx = 120, sz = 24, yaw = math.pi / 4, gx = -69, gz = 84, cx = 65, cz = 80 },
	{ id = "zharik", name = "Саламандра Жарик", line = "Самый большой платок. У вулкана насморк.", after = "Высморкался! Пепел везде.", sx = 140, sz = 140, yaw = math.pi / 4, gx = 15, gz = 30, cx = 25, cz = 110 },
	{ id = "magma", name = "Профессор Магма", line = "Малиновое варенье. Лечим вулкан.", after = "Булькает «спасибо»!", sx = -132, sz = 84, yaw = -math.pi / 4, gx = 108, gz = 5, cx = 120, cz = -40 },
}

return Volcano
