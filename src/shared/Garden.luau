-- Карта «Садовый квартал»: круглый сад-лабиринт из двух колец живой изгороди с проходами.
-- Без Roblox API, как Level.luau. Вид карты рисует src/client/Garden.client.luau по этим же числам,
-- поэтому стены и картинка всегда совпадают. Углы в градусах: 0 вправо, 90 вниз по карте.
local Garden = {}

Garden.rim = 99 -- радиус круглой карты

-- Кольца изгороди: радиус, половина толщины и дуги между проходами.
Garden.hedges = {
	{ r = 33, t = 2, arcs = { { 46, 134 }, { 166, 254 }, { 286, 374 } } },
	{ r = 65, t = 2, arcs = { { 99, 153 }, { 171, 225 }, { 243, 297 }, { 315, 369 }, { 27, 81 } } },
}

-- Круглые преграды: что стоит, угол, расстояние от центра и радиус.
Garden.things = {
	{ kind = "dome", a = 0, r = 0, t = 13 }, -- оранжерея в центре
	{ kind = "flowers", a = 90, r = 22.5, t = 2.6 },
	{ kind = "flowers", a = 210, r = 22.5, t = 2.6 },
	{ kind = "flowers", a = 330, r = 22.5, t = 2.6 },
	-- среднее кольцо
	{ kind = "pond", a = 90, r = 49, t = 7 },
	{ kind = "mushroom", a = 210, r = 49, t = 6 },
	{ kind = "pumpkin", a = 330, r = 49, t = 6 },
	{ kind = "tree", a = 30, r = 53, t = 2 },
	{ kind = "tree", a = 150, r = 53, t = 2 },
	{ kind = "tree", a = 270, r = 53, t = 2 },
	-- наружное кольцо
	{ kind = "pond", a = 54, r = 83, t = 8 },
	{ kind = "gazebo", a = 126, r = 83, t = 6 },
	{ kind = "mill", a = 198, r = 83, t = 6 },
	{ kind = "hives", a = 270, r = 83, t = 6 },
	{ kind = "cottage", a = 342, r = 83, t = 7 },
	{ kind = "tree", a = 18, r = 76, t = 2 },
	{ kind = "tree", a = 90, r = 77, t = 2 },
	{ kind = "tree", a = 162, r = 77, t = 2 },
	{ kind = "tree", a = 234, r = 76, t = 2 },
	{ kind = "tree", a = 306, r = 77, t = 2 },
}

Garden.curves = {}
for _, hedge in Garden.hedges do
	for _, arc in hedge.arcs do
		table.insert(Garden.curves, { x = 0, z = 0, r = hedge.r, t = hedge.t, from = arc[1], to = arc[2] })
	end
end
for _, thing in Garden.things do
	local a = math.rad(thing.a)
	table.insert(Garden.curves, { x = math.cos(a) * thing.r, z = math.sin(a) * thing.r, r = 0, t = thing.t })
end

-- Точка по углу и расстоянию от центра, округлённая до половины stud.
local function at(a: number, r: number): (number, number)
	return math.round(math.cos(math.rad(a)) * r * 2) / 2, math.round(math.sin(math.rad(a)) * r * 2) / 2
end

-- Старт, доставка и кружок: угол и расстояние от центра. face: куда смотрит робот на старте, тоже угол.
local function route(id: string, name: string, line: string, after: string, start: { number }, face: number, goal: { number }, cell: { number })
	local sx, sz = at(start[1], start[2])
	local gx, gz = at(goal[1], goal[2])
	local cx, cz = at(cell[1], cell[2])
	local a = math.rad(face)
	return { id = id, name = name, line = line, after = after, sx = sx, sz = sz, yaw = math.atan2(-math.cos(a), -math.sin(a)), gx = gx, gz = gz, cx = cx, cz = cz }
end

Garden.routes = {
	{ id = "leikin", name = "Садовник Лейкин", line = "Лейка для оранжереи. Полная!", after = "Полил всё. Даже начальника.", sx = -84, sz = 36, yaw = -math.pi / 4, gx = 17.5, gz = 10, cx = -40, cz = 75 },
	{ id = "gnom", name = "Гном Редис", line = "Редиска больше гнома.", after = "Дотащил! Теперь несите меня.", sx = 18, sz = 72, yaw = math.pi / 2, gx = 24.5, gz = -42.5, cx = -30, cz = 25 },
	{ id = "krot", name = "Крот Фонарёв", line = "Фонарь для оранжереи. Темно же!", after = "Нашёл дорогу на ощупь!", sx = 78, sz = -42, yaw = math.pi * 3 / 4, gx = -18, gz = 10.5, cx = -5, cz = -35 },
	{ id = "ulita", name = "Улита", line = "Срочная доставка. Правда, срочная.", after = "Мой личный рекорд!", sx = -42, sz = 78, yaw = 0, gx = 0, gz = -20, cx = 0, cz = 60 },
	{ id = "senya", name = "Подсолнух Сеня", line = "Семечки. Только не щёлкать!", after = "Половину привёз. Вкусно.", sx = -54, sz = -60, yaw = math.pi * 3 / 4, gx = -24.5, gz = 42.5, cx = 5, cz = -50 },
	{ id = "zhuzha", name = "Пчела Жужа", line = "Мёд на пасеку. Липкий груз.", after = "Жужжу от счастья!", sx = -6, sz = 90, yaw = math.pi / 4, gx = -24.5, gz = -42.5, cx = 30, cz = 50 },
	{ id = "tykva", name = "Тётя Тыква", line = "Пирог для соседей. Сама не ела.", after = "Пирог цел. Почти весь.", sx = 42, sz = -84, yaw = math.pi, gx = 24.5, gz = 42.5, cx = 55, cz = 45 },
	{ id = "ezh", name = "Ёж Колючкин", line = "Яблоки. Сами накололись.", after = "Обнимемся? Осторожно.", sx = -18, sz = -72, yaw = -math.pi / 2, gx = 46.5, gz = 8, cx = 25, cz = 30 },
	{ id = "tykva", name = "Тётя Тыква", line = "От пирога отъели край. Вези новую корочку.", after = "Кто-то грыз! Следы мелкие.", sx = 78, sz = 12, yaw = math.pi / 4, gx = -18, gz = -55, cx = 5, cz = -95 },
	{ id = "ezh", name = "Ёж Колючкин", line = "Лупа. Следы ведут под землю.", after = "Нашёл нору. Пахнет пирогом!", sx = -12, sz = -84, yaw = math.pi * 3 / 4, gx = -42, gz = -13, cx = -25, cz = -5 },
	{ id = "gnom", name = "Гном Редис", line = "Лестница. Кто-то живёт под редиской.", after = "Там дверь! И коврик.", sx = -28, sz = -86.5, yaw = -math.pi / 4, gx = 59, gz = 60, cx = 50, cz = -80 },
	{ id = "krot", name = "Крот Фонарёв", line = "Чай и вилки. Крот зовёт всех в гости.", after = "Простите за пирог. Он вкусный!", sx = 18, sz = -78, yaw = math.pi / 2, gx = -71, gz = 12, cx = -55, cz = 45 },
}

return Garden
