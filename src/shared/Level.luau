-- Уровень «Док 7»: стены и маршруты. x и z в studs, центр карты 0, 0.
export type Wall = { x: number, z: number, w: number, d: number }
export type Route = { name: string, line: string, sx: number, sz: number, yaw: number, gx: number, gz: number }

local walls: { Wall } = {
	{ x = 0, z = -61, w = 124, d = 2 },
	{ x = 0, z = 61, w = 124, d = 2 },
	{ x = -61, z = 0, w = 2, d = 124 },
	{ x = 61, z = 0, w = 2, d = 124 },
	{ x = -28, z = -26, w = 26, d = 18 },
	{ x = 28, z = -26, w = 26, d = 18 },
	{ x = -28, z = 26, w = 26, d = 18 },
	{ x = 28, z = 26, w = 26, d = 18 },
	{ x = 0, z = 0, w = 10, d = 10 },
}

-- yaw = 0 смотрит в сторону -Z
local routes: { Route } = {
	{ name = "Бип-3", line = "Лампочки для оранжереи. Не трясти!", sx = 0, sz = 52, yaw = 0, gx = 0, gz = -50 },
	{ name = "Тётя Гайка", line = "Суп для ремонтной бригады. Ещё горячий.", sx = -52, sz = 0, yaw = -math.pi / 2, gx = 50, gz = 0 },
	{ name = "Модуль Квант", line = "Коробка с надписью «не открывать». Она мурлычет.", sx = 52, sz = -50, yaw = math.pi / 2, gx = -50, gz = 50 },
	{ name = "Полкило", line = "Самый маленький робот везёт самый большой болт.", sx = -52, sz = -50, yaw = -math.pi / 2, gx = 50, gz = 50 },
	-- Вторая половина смены: навстречу собственным эхо.
	{ name = "Шпуля", line = "Сорок метров кабеля. Уже запутался.", sx = 0, sz = -52, yaw = math.pi, gx = 0, gz = 50 },
	{ name = "Фотон Петрович", line = "Вчерашняя газета. Новости летели долго.", sx = 52, sz = 0, yaw = math.pi / 2, gx = -50, gz = 0 },
	{ name = "Бабуля Резистор", line = "Кактус для капитана. Обнимать нельзя.", sx = -52, sz = 50, yaw = -math.pi / 2, gx = 50, gz = -50 },
	{ name = "Стажёр Ноль", line = "Первый рабочий день. Груз: собственная инструкция.", sx = 52, sz = 50, yaw = math.pi / 2, gx = -50, gz = -50 },
}

local Level = { size = 124, walls = walls, routes = routes }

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
