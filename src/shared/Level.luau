-- Уровень «Док 7»: стены и маршруты. x и z в studs, центр карты 0, 0.
export type Wall = { x: number, z: number, w: number, d: number }
export type Route = { name: string, line: string, sx: number, sz: number, yaw: number, gx: number, gz: number }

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
	-- Диспетчерская и ящики на перекрёстках
	{ x = 0, z = 0, w = 16, d = 16 },
	{ x = 0, z = -46, w = 10, d = 10 },
	{ x = 0, z = 46, w = 10, d = 10 },
	{ x = -46, z = 0, w = 10, d = 10 },
	{ x = 46, z = 0, w = 10, d = 10 },
}

-- Ящики, которые ломаются от удара. Перед каждой поездкой снова целые.
local crates: { { x: number, z: number } } = {}
for _, sx in { -1, 1 } do
	for _, sz in { -1, 1 } do
		table.insert(crates, { x = 14 * sx, z = 46 * sz })
		table.insert(crates, { x = 46 * sx, z = 16 * sz })
		table.insert(crates, { x = 82 * sx, z = 42 * sz })
		table.insert(crates, { x = 42 * sx, z = 78 * sz })
	end
end

-- Батарейки с секундами. Каждую можно взять один раз за смену.
local cells: { { x: number, z: number } } = {}
for _, sx in { -1, 1 } do
	for _, sz in { -1, 1 } do
		table.insert(cells, { x = 14 * sx, z = 28 * sz })
		table.insert(cells, { x = 28 * sx, z = 16 * sz })
		table.insert(cells, { x = 84 * sx, z = 66 * sz })
		table.insert(cells, { x = 66 * sx, z = 82 * sz })
	end
end

-- yaw = 0 смотрит в сторону -Z
local routes: { Route } = {
	{ name = "Бип-3", line = "Лампочки для оранжереи. Не трясти!", sx = 0, sz = 88, yaw = 0, gx = 0, gz = -86 },
	{ name = "Тётя Гайка", line = "Суп для ремонтной бригады. Ещё горячий.", sx = -88, sz = 0, yaw = -math.pi / 2, gx = 86, gz = 0 },
	{ name = "Модуль Квант", line = "Коробка с надписью «не открывать». Она мурлычет.", sx = 88, sz = -86, yaw = math.pi / 2, gx = -86, gz = 86 },
	{ name = "Полкило", line = "Самый маленький робот везёт самый большой болт.", sx = -88, sz = -86, yaw = -math.pi / 2, gx = 86, gz = 86 },
	-- Вторая половина смены: навстречу собственным эхо.
	{ name = "Шпуля", line = "Сорок метров кабеля. Уже запутался.", sx = 0, sz = -88, yaw = math.pi, gx = 0, gz = 86 },
	{ name = "Фотон Петрович", line = "Вчерашняя газета. Новости летели долго.", sx = 88, sz = 0, yaw = math.pi / 2, gx = -86, gz = 0 },
	{ name = "Бабуля Резистор", line = "Кактус для капитана. Обнимать нельзя.", sx = -88, sz = 86, yaw = -math.pi / 2, gx = 86, gz = -86 },
	{ name = "Стажёр Ноль", line = "Первый рабочий день. Груз: собственная инструкция.", sx = 88, sz = 86, yaw = math.pi / 2, gx = -86, gz = -86 },
}

local Level = { size = 204, walls = walls, crates = crates, cells = cells, routes = routes }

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

-- Номер целого ящика, которого касается робот, или nil.
function Level.touchedCrate(x: number, z: number, radius: number, size: number, broken: { [number]: boolean }): number?
	for i, crate in crates do
		local dx = math.max(math.abs(x - crate.x) - size / 2, 0)
		local dz = math.max(math.abs(z - crate.z) - size / 2, 0)
		if not broken[i] and dx * dx + dz * dz < radius * radius then
			return i
		end
	end
	return nil
end

-- Номер несобранной батарейки рядом с роботом, или nil.
function Level.touchedCell(x: number, z: number, radius: number, taken: { [number]: boolean }): number?
	for i, cell in cells do
		if not taken[i] and (x - cell.x) ^ 2 + (z - cell.z) ^ 2 < radius * radius then
			return i
		end
	end
	return nil
end

return Level
