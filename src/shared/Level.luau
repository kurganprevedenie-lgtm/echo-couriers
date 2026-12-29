-- Уровень «Док 7»: стены и маршруты. x и z в studs, центр карты 0, 0.
export type Wall = { x: number, z: number, w: number, d: number }
-- id: имя модели в папке Characters, after: фраза в сцене после доставки
export type Route = { id: string, name: string, line: string, after: string, sx: number, sz: number, yaw: number, gx: number, gz: number, cx: number, cz: number }

local walls: { Wall } = {
	-- Края дока
	{ x = 0, z = -101, w = 204, d = 2 },
	{ x = 0, z = 101, w = 204, d = 2 },
	{ x = -101, z = 0, w = 2, d = 204 },
	{ x = 101, z = 0, w = 2, d = 204 },
	-- Четыре больших склада
	{ x = -45, z = -42, w = 42, d = 30 },
	{ x = 45, z = -42, w = 42, d = 30 },
	{ x = -45, z = 42, w = 42, d = 30 },
	{ x = 45, z = 42, w = 42, d = 30 },
	-- Диспетчерская в центре
	{ x = 0, z = 0, w = 16, d = 16 },
}

-- Точки доставки: сначала близко, у диспетчерской, потом у ворот складов на другом конце дока.
-- cx, cz: кружок с секундами у стены, в стороне от прямого пути, виден только в своей поездке.
-- yaw = 0 смотрит в сторону -Z
local routes: { Route } = {
	{ id = "bip3", name = "Бип-3", line = "Лампочки для оранжереи. Не трясти!", after = "Довёз! Ни одна лампочка не лопнула. Почти.", sx = 0, sz = 88, yaw = 0, gx = 0, gz = 20, cx = -19, cz = 50 },
	{ id = "gaika", name = "Тётя Гайка", line = "Суп для ремонтной бригады. Ещё горячий.", after = "Суп ещё горячий. Крышку, правда, потеряла.", sx = -88, sz = 0, yaw = -math.pi / 2, gx = 0, gz = -20, cx = -60, cz = 22 },
	{ id = "kvant", name = "Модуль Квант", line = "Коробка с надписью «не открывать». Она мурлычет.", after = "Коробка больше не мурлычет. Теперь она храпит.", sx = 88, sz = -86, yaw = math.pi / 2, gx = 45, gz = 20, cx = 95, cz = -20 },
	{ id = "polkilo", name = "Полкило", line = "Самый маленький робот везёт самый большой болт.", after = "Болт на месте. Можно я теперь прилягу?", sx = -88, sz = -86, yaw = -math.pi / 2, gx = 45, gz = -20, cx = -40, cz = -95 },
	-- Дальше путь длиннее и идёт мимо тех, кто уже доехал.
	{ id = "shpulya", name = "Шпуля", line = "Сорок метров кабеля. Уже запутался.", after = "Сорок метров кабеля. Тридцать девять на мне.", sx = 0, sz = -88, yaw = math.pi, gx = -45, gz = 20, cx = 19, cz = -45 },
	{ id = "foton", name = "Фотон Петрович", line = "Вчерашняя газета. Новости летели долго.", after = "Газета вчерашняя, зато новости хорошие.", sx = 88, sz = 0, yaw = math.pi / 2, gx = -45, gz = -20, cx = 60, cz = 22 },
	{ id = "rezistor", name = "Бабуля Резистор", line = "Кактус для капитана. Обнимать нельзя.", after = "Кактус доехал. Обняла один раз. Зря.", sx = -88, sz = 86, yaw = -math.pi / 2, gx = 45, gz = -66, cx = -95, cz = 20 },
	{ id = "nol", name = "Стажёр Ноль", line = "Первый рабочий день. Груз: собственная инструкция.", after = "Инструкцию доставил! Надо было сначала прочитать.", sx = 88, sz = 86, yaw = math.pi / 2, gx = -45, gz = -66, cx = 95, cz = -40 },
}

local Level = { size = 204, walls = walls, routes = routes }

function Level.blocked(x: number, z: number, radius: number): boolean
	for _, wall in walls do
		local dx = math.max(math.abs(x - wall.x) - wall.w / 2, 0)
		local dz = math.max(math.abs(z - wall.z) - wall.d / 2, 0)
		if dx * dx + dz * dz < radius * radius then
			return true
		end
	end
	return false
end

return Level
