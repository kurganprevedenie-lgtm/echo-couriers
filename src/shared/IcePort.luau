-- Карта «Ледяной порт»: канал поперёк порта, два моста по краям и проход посередине. Без Roblox API.
-- Новое здесь: скользкий лёд (IcePort.ice) и ледокол, который по расписанию закрывает проход (IcePort.ship).
local IcePort = {}

IcePort.size = 268
IcePort.battery = 70

IcePort.walls = {
	-- Края порта
	{ x = 0, z = -133, w = 268, d = 2 },
	{ x = 0, z = 133, w = 268, d = 2 },
	{ x = -133, z = 0, w = 2, d = 268 },
	{ x = 133, z = 0, w = 2, d = 268 },
	-- Канал с открытой водой. Между кусками: западный мост, проход ледокола, восточный мост.
	{ x = -119, z = 0, w = 26, d = 20 },
	{ x = -50, z = 0, w = 72, d = 20 },
	{ x = 50, z = 0, w = 72, d = 20 },
	{ x = 119, z = 0, w = 26, d = 20 },
	-- Северный берег: маяк, склады льда, рыбный рынок, ледяная гостиница
	{ x = 0, z = -62, w = 18, d = 18 },
	{ x = -66, z = -44, w = 40, d = 24 },
	{ x = 66, z = -46, w = 36, d = 26 },
	{ x = -68, z = -100, w = 48, d = 22 },
	{ x = 64, z = -100, w = 42, d = 24 },
	-- Южный берег: почта, верфь, контейнеры, столовая
	{ x = 0, z = 56, w = 22, d = 18 },
	{ x = -68, z = 46, w = 38, d = 28 },
	{ x = 68, z = 44, w = 42, d = 24 },
	{ x = -66, z = 100, w = 44, d = 20 },
	{ x = 66, z = 102, w = 48, d = 20 },
	{ x = 0, z = 106, w = 26, d = 14 },
}

-- Лёд: овалы x, z, полуоси rx, rz.
IcePort.ice = {
	{ x = 0, z = 82, rx = 44, rz = 9 },
	{ x = 106, z = 72, rx = 15, rz = 34 },
	{ x = -34, z = -72, rx = 22, rz = 11 },
	{ x = 32, z = -74, rx = 20, rz = 11 },
	{ x = 0, z = -30, rx = 30, rz = 10 },
	{ x = -106, z = -66, rx = 15, rz = 36 },
}

function IcePort.terrainAt(x: number, z: number): (string, number)
	for _, o in IcePort.ice do
		if ((x - o.x) / o.rx) ^ 2 + ((z - o.z) / o.rz) ^ 2 < 1 then
			return "ice", 1
		end
	end
	return "normal", 1
end

-- Ледокол ходит по каналу всегда одинаково, по времени поездки. Ждёт в стороне, подходит, стоит в проходе, уходит.
local SHIP = { period = 16, home = -56, wait = 6, move = 2, stay = 4, length = 28, width = 14 }
IcePort.SHIP = SHIP

function IcePort.shipX(t: number): number
	local p = t % SHIP.period
	local k = if p < SHIP.wait then 0
		elseif p < SHIP.wait + SHIP.move then (p - SHIP.wait) / SHIP.move
		elseif p < SHIP.wait + SHIP.move + SHIP.stay then 1
		elseif p < SHIP.wait + SHIP.move * 2 + SHIP.stay then 1 - (p - SHIP.wait - SHIP.move - SHIP.stay) / SHIP.move
		else 0
	k = k * k * (3 - 2 * k) -- трогается и тормозит плавно
	return SHIP.home * (1 - k)
end

-- За секунду до отплытия загорается предупреждение и до ухода не гаснет.
function IcePort.warning(t: number): boolean
	local p = t % SHIP.period
	return p >= SHIP.wait - 1 and p < SHIP.wait + SHIP.move * 2 + SHIP.stay
end

-- Движущиеся стены в секунду t. Проход между x = -14 и 14.
function IcePort.moving(t: number): { { x: number, z: number, w: number, d: number } }
	return { { x = IcePort.shipX(t), z = 0, w = SHIP.length, d = SHIP.width } }
end

-- На канале или в проходе: здесь нельзя останавливаться и ждать.
function IcePort.crossing(_x: number, z: number): boolean
	return math.abs(z) <= 11
end

IcePort.routes = {
	{ id = "shlyop", name = "Тюлень Шлёп", line = "Мячик для чемпиона порта. Не уронить!", after = "Поймал носом! Почти сразу.", sx = 122, sz = -122, yaw = math.pi * 3 / 4, gx = 22, gz = 72, cx = -55, cz = 65 },
	{ id = "aisberg", name = "Айсберг Лёва", line = "Мороженое. Он говорит, что это родственники.", after = "Дядя Эскимо! Сколько зим!", sx = 122, sz = 72, yaw = math.pi / 4, gx = -106, gz = -66, cx = -45, cz = 45 },
	{ id = "morzhiha", name = "Моржиха Глыба", line = "Зубная щётка. Одна, зато огромная.", after = "Блестят оба! Бивня.", sx = -30, sz = 122, yaw = math.pi / 4, gx = 60, gz = -72, cx = -80, cz = 65 },
	{ id = "plombir", name = "Боцман Пломбир", line = "Тёплые носки. Четыре, и все левые.", after = "Лапам тепло! Все левые.", sx = -122, sz = 122, yaw = -math.pi / 4, gx = -32, gz = -26, cx = -5, cz = 70 },
	{ id = "migalych", name = "Маячник Мигалыч", line = "Лампа для маяка. Старая ушла в отпуск.", after = "Светит! Нашёл свои очки.", sx = 120, sz = -18, yaw = math.pi / 2, gx = 0, gz = 30, cx = -30, cz = 15 },
	{ id = "sosulka", name = "Капитан Сосулька", line = "Карта пролива. Льды на ней ещё шевелятся.", after = "По карте мы в супе!", sx = 78, sz = 120, yaw = -math.pi / 2, gx = 0, gz = -28, cx = 0, cz = 95 },
	{ id = "rogach", name = "Почтальон Рогач", line = "Сто открыток. Девяносто девять ему самому.", after = "Сотая тоже мне!", sx = 84, sz = 24, yaw = math.pi / 4, gx = -96, gz = 24, cx = 25, cz = -15 },
	{ id = "lastik", name = "Докер Ластик", line = "Ящик свежей рыбы. Пахнет завтраком.", after = "Одной не хватает. Это не я.", sx = -42, sz = -120, yaw = math.pi, gx = -30, gz = 22, cx = -70, cz = -15 },
	{ id = "rogach", name = "Почтальон Рогач", line = "Пропавшая рыба. Она оставила записку.", after = "Пишет: «Уплыла в отпуск».", sx = -120, sz = 18, yaw = -math.pi / 2, gx = 41, gz = 36, cx = -115, cz = -15 },
	{ id = "sosulka", name = "Капитан Сосулька", line = "Удочка. Рыбу надо догнать!", after = "Клюёт! Ой, это Шлёп.", sx = -78, sz = -66, yaw = -math.pi / 4, gx = 96, gz = 108, cx = -55, cz = 15 },
	{ id = "shlyop", name = "Тюлень Шлёп", line = "Маленький чемодан. С плавниками.", after = "Это её! Там купальник.", sx = -90, sz = -24, yaw = math.pi * 3 / 4, gx = -6, gz = 71, cx = -110, cz = 15 },
	{ id = "migalych", name = "Маячник Мигалыч", line = "Открытка от рыбы. Марка мокрая.", after = "Пишет, что скучает. По нам!", sx = -120, sz = 72, yaw = math.pi / 4, gx = 37, gz = -90, cx = -40, cz = -90 },
}

return IcePort
