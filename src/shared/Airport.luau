-- Карта «Птичий аэропорт»: в середине башня, к северу и югу от неё две взлётные полосы. Без Roblox API.
-- Новое здесь: багажные ленты везут машину, поворотные круги её крутят (Airport.carry), самолёты разбегаются по расписанию (Airport.plane).
-- Самолёт отрывается от земли на две трети полосы: дальше под ним можно ехать всегда.
local Airport = {}

Airport.size = 388
Airport.battery = 87

Airport.walls = {
	-- Забор аэропорта
	{ x = 0, z = -193, w = 388, d = 2 },
	{ x = 0, z = 193, w = 388, d = 2 },
	{ x = -193, z = 0, w = 2, d = 388 },
	{ x = 193, z = 0, w = 2, d = 388 },
	-- Башня в центре
	{ x = 0, z = -10, w = 26, d = 26 },
	-- Середина: ангар, мастерская, гостиница-скворечник, кафе
	{ x = -145, z = -10, w = 50, d = 34 },
	{ x = -75, z = -10, w = 50, d = 34 },
	{ x = 75, z = -10, w = 50, d = 34 },
	{ x = 145, z = -10, w = 50, d = 34 },
	-- Юг, первый ряд: багаж, зал ожидания, магазин, пожарные
	{ x = -145, z = 84, w = 56, d = 30 },
	{ x = -62, z = 84, w = 52, d = 30 },
	{ x = 62, z = 84, w = 52, d = 30 },
	{ x = 145, z = 84, w = 56, d = 30 },
	-- Юг, второй ряд: парковка, главный вход, автобусы
	{ x = -110, z = 150, w = 60, d = 30 },
	{ x = 0, z = 150, w = 60, d = 30 },
	{ x = 110, z = 150, w = 60, d = 30 },
	-- Север, первый ряд: топливо, школа полётов, музей, радар
	{ x = -140, z = -104, w = 60, d = 30 },
	{ x = -50, z = -104, w = 56, d = 30 },
	{ x = 50, z = -104, w = 56, d = 30 },
	{ x = 140, z = -104, w = 60, d = 30 },
	-- Север, второй ряд: склад, сад на крыше, воздушные шары
	{ x = -100, z = -165, w = 70, d = 26 },
	{ x = 0, z = -165, w = 60, d = 26 },
	{ x = 100, z = -165, w = 70, d = 26 },
}

-- Полосы: way: куда разбегается самолёт по X, shift: сдвиг расписания.
Airport.runways = {
	{ z = 40, d = 26, way = 1, shift = 0 },
	{ z = -60, d = 26, way = -1, shift = 9 },
}
-- Круг расписания: пауза, разбег от ворот за забором, отрыв, самолёт набирает высоту и улетает.
local PLANE = { period = 18, quiet = 7, from = 215, up = 70, slow = 16, gain = 6.8, length = 26, width = 12 }
Airport.PLANE = PLANE
-- За столько секунд самолёт добегает от ворот до отрыва.
local ROLL = (math.sqrt(PLANE.slow ^ 2 + 2 * PLANE.gain * (PLANE.from + PLANE.up)) - PLANE.slow) / PLANE.gain
Airport.ROLL = ROLL

-- Где самолёт: x вдоль полосы и высота над землёй. nil: его сейчас нет.
function Airport.plane(index: number, t: number): (number?, number)
	local run = Airport.runways[index]
	local p = (t + run.shift) % PLANE.period - PLANE.quiet
	if p < 0 then
		return nil, 0
	end
	local far = PLANE.slow * p + PLANE.gain * p * p / 2 - PLANE.from
	local air = math.max(p - ROLL, 0)
	return run.way * far, air * air * 9 + air * 6
end

-- Огни у края полосы в точке x красные: самолёт будет здесь меньше чем через две секунды.
function Airport.warning(index: number, x: number, t: number): boolean
	local run = Airport.runways[index]
	local along = x * run.way
	if along > PLANE.up + PLANE.length / 2 then
		return false
	end
	local now = Airport.plane(index, t)
	if now and now * run.way - PLANE.length / 2 > along then
		return false -- уже проехал
	end
	local soon = Airport.plane(index, t + 2)
	return soon ~= nil and soon * run.way + PLANE.length / 2 >= along
end

function Airport.moving(t: number): { any }
	local list = {}
	for i, run in Airport.runways do
		local x, y = Airport.plane(i, t)
		if x and y < 1.5 then
			table.insert(list, { x = x, z = run.z, w = PLANE.length, d = PLANE.width, push = "z" })
		end
	end
	return list
end

-- На взлётной полосе: здесь нельзя останавливаться и ждать.
function Airport.crossing(_x: number, z: number): boolean
	for _, run in Airport.runways do
		if math.abs(z - run.z) < PLANE.width / 2 + 3 then
			return true
		end
	end
	return false
end

-- Багажные ленты: прямые и кольцо вокруг башни, по часовой стрелке. vx, vz: куда везёт, studs в секунду.
local BELT = 13
Airport.belts = {
	{ x = 0, z = 108, w = 280, d = 12, vx = BELT, vz = 0 },
	{ x = 0, z = 126, w = 280, d = 12, vx = -BELT, vz = 0 },
	{ x = -110, z = -10, w = 12, d = 34, vx = 0, vz = -BELT },
	{ x = 110, z = -10, w = 12, d = 34, vx = 0, vz = BELT },
}
Airport.ring = { x = 0, z = -10, inner = 13, outer = 25, speed = BELT }
-- Поворотные круги: spin в радианах в секунду, больше нуля крутит влево.
Airport.turntables = {
	{ x = 0, z = 84, r = 13, spin = 0.8 },
	{ x = -95, z = -135, r = 13, spin = -0.8 },
	{ x = 95, z = -135, r = 13, spin = 0.8 },
}

-- Что пол делает с машиной в этой точке: сдвиг по x и z в секунду и поворот.
function Airport.carry(x: number, z: number): (number, number, number)
	for _, b in Airport.belts do
		if math.abs(x - b.x) < b.w / 2 and math.abs(z - b.z) < b.d / 2 then
			return b.vx, b.vz, 0
		end
	end
	local ring = Airport.ring
	local dx, dz = x - ring.x, z - ring.z
	local far = math.max(math.abs(dx), math.abs(dz))
	if far > ring.inner - 1 and far < ring.outer then
		if math.abs(dx) > math.abs(dz) then
			return 0, math.sign(dx) * ring.speed, 0
		end
		return -math.sign(dz) * ring.speed, 0, 0
	end
	for _, d in Airport.turntables do
		local px, pz = x - d.x, z - d.z
		if px * px + pz * pz < d.r * d.r then
			return d.spin * pz, -d.spin * px, d.spin
		end
	end
	return 0, 0, 0
end

local pi = math.pi
Airport.routes = {
	{ id = "kolibri", name = "Стюардесса Колибри", line = "Сок для пассажиров. Десять капель на всех.", after = "Напоила весь рейс!", sx = 60, sz = -180, yaw = math.pi * 3 / 4, gx = -156, gz = 117, cx = -125, cz = 130 },
	{ id = "aist", name = "Капитан Аист", line = "Фуражка капитана. Гнездо в ней не вить!", after = "Гнездо совью в шарфе.", sx = -180, sz = 180, yaw = 0, gx = -38, gz = -38, cx = -75, cz = 150 },
	{ id = "kondor", name = "Кондор Громила", line = "Плюшевый мишка. Кто-то боится летать один.", after = "Мишка пристёгнут. Не страшно.", sx = -120, sz = -84, yaw = -math.pi / 2, gx = 150, gz = -135, cx = -115, cz = -10 },
	{ id = "dodo", name = "Турист Додо", line = "Билет. Его рейс был триста лет назад.", after = "Успел! Мотор ещё греют.", sx = 72, sz = 60, yaw = math.pi / 4, gx = -180, gz = -84, cx = 25, cz = -85 },
	{ id = "pavlin", name = "Павлин Паспорт", line = "Фото на паспорт. Хвост не поместился.", after = "Хвост полетит отдельно.", sx = -180, sz = -180, yaw = -math.pi / 2, gx = 38, gz = -38, cx = -115, cz = -85 },
	{ id = "pelikan", name = "Пеликан Багаж", line = "Ещё один чемодан. Он хранит их в клюве.", after = "Влез! Говорю только «мф».", sx = -180, sz = -135, yaw = math.pi * 3 / 4, gx = 0, gz = 62, cx = -35, cz = -165 },
	{ id = "flamingo", name = "Фламинго Йога", line = "Коврик для зала ожидания. Стоять на одной ноге.", after = "Задержали? Постою ещё.", sx = -42, sz = -174, yaw = math.pi * 3 / 4, gx = 56, gz = 117, cx = 60, cz = -175 },
	{ id = "strizh", name = "Диспетчер Стриж", line = "Бинокль. Он ищет потерянный самолёт.", after = "Нашёл! Он стоял за мной.", sx = -156, sz = -36, yaw = -math.pi / 4, gx = 38, gz = 14, cx = -140, cz = 65 },
	{ id = "straus", name = "Страус Разбег", line = "Шлем пилота. Летать не умеет, зато бегает!", after = "Взлетаю! Ладно, бегу.", sx = 6, sz = 174, yaw = -math.pi / 4, gx = 0, gz = -135, cx = 75, cz = 150 },
	{ id = "kivi", name = "Механик Киви", line = "Крылья на пружинках. Своих ему не досталось.", after = "Машу! Отвёртка улетела.", sx = -144, sz = 12, yaw = -math.pi / 2, gx = 100, gz = 60, cx = -130, cz = -85 },
	{ id = "strizh", name = "Диспетчер Стриж", line = "Пропуск. На радаре кто-то без крыльев.", after = "Это дирижабль! Или арбуз.", sx = 180, sz = -78, yaw = math.pi / 4, gx = -44, gz = -18, cx = 60, cz = 65 },
	{ id = "kivi", name = "Механик Киви", line = "Воздушный шар. Он всё-таки взлетит!", after = "Лечу! Снимите меня!", sx = 162, sz = 60, yaw = math.pi / 4, gx = -12, gz = -146, cx = 130, cz = 65 },
}

return Airport
