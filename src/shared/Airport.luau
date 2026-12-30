-- Карта «Птичий аэропорт»: в середине башня, к северу и югу от неё две взлётные полосы. Без Roblox API.
-- Новое здесь: багажные ленты везут машину, поворотные круги её крутят (Airport.carry), самолёты разбегаются по расписанию (Airport.plane).
-- Самолёт отрывается от земли на две трети полосы: дальше под ним можно ехать всегда.
local Airport = {}

Airport.size = 388
Airport.battery = 80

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
	{ id = "pelikan", name = "Пеликан Багаж", line = "Ещё один чемодан. Он хранит их в клюве.", after = "Влез! Теперь я говорю только «мф».", sx = -56, sz = 180, yaw = 0, gx = 0, gz = 62, cx = -34.5, cz = 150 },
	{ id = "kolibri", name = "Стюардесса Колибри", line = "Сок для пассажиров. Десять капель на всех.", after = "Напоила весь рейс! И ещё осталось.", sx = 180, sz = 126, yaw = pi / 2, gx = -156, gz = 117, cx = 0, cz = 130.5 },
	{ id = "strizh", name = "Диспетчер Стриж", line = "Бинокль. Он ищет потерянный самолёт.", after = "Нашёл! Самолёт всё время стоял за мной.", sx = 40, sz = 180, yaw = 0, gx = 38, gz = 14, cx = 31.5, cz = 84 },
	{ id = "straus", name = "Страус Разбег", line = "Шлем пилота. Летать не умеет, зато бегает!", after = "Взлетаю! Ладно, просто очень быстро бегу.", sx = -180, sz = -180, yaw = -pi / 2, gx = 0, gz = -135, cx = -95, cz = -147.5 },
	{ id = "pavlin", name = "Павлин Паспорт", line = "Фото на паспорт. Хвост не поместился.", after = "Печать стоит! Хвост полетит отдельно.", sx = 180, sz = -180, yaw = pi / 2, gx = 38, gz = -38, cx = 82.5, cz = -104 },
	{ id = "aist", name = "Капитан Аист", line = "Фуражка капитана. Гнездо в ней не вить!", after = "Сидит отлично! Гнездо совью в шарфе.", sx = -180, sz = 60, yaw = -pi / 2, gx = -38, gz = -38, cx = -104.5, cz = -10 },
	{ id = "kivi", name = "Механик Киви", line = "Крылья на пружинках. Своих ему не досталось.", after = "Машу! Отвёртка уже взлетела, я следующий.", sx = 180, sz = -84, yaw = pi / 2, gx = 100, gz = 60, cx = 115.5, cz = -10 },
	{ id = "flamingo", name = "Фламинго Йога", line = "Коврик для зала ожидания. Стоять на одной ноге.", after = "Рейс задержали? Прекрасно, постою ещё.", sx = -180, sz = -135, yaw = -pi / 2, gx = 56, gz = 117, cx = -17.5, cz = -104 },
	{ id = "dodo", name = "Турист Додо", line = "Билет. Его рейс был триста лет назад.", after = "Успел! Говорят, самолёт ещё прогревают.", sx = 180, sz = 180, yaw = pi / 2, gx = -180, gz = -84, cx = -31.5, cz = 84 },
	{ id = "kondor", name = "Кондор Громила", line = "Плюшевый мишка. Кто-то боится летать один.", after = "Мишка пристёгнут. Теперь мне не страшно.", sx = -180, sz = 180, yaw = -pi / 2, gx = 150, gz = -135, cx = 45.5, cz = -10 },
}

return Airport
