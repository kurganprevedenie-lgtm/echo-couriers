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
	route("leikin", "Садовник Лейкин", "Лейка для оранжереи. Полная!", "Полил всё. Даже начальника.", { 112, 91 }, 200, { 30, 20 }, { 103, 43.2 }),
	route("tykva", "Тётя Тыква", "Пирог для соседей. Сама не ела.", "Пирог цел. Почти весь.", { 318, 91 }, 50, { 60, 49 }, { 344, 58.2 }),
	route("zhuzha", "Пчела Жужа", "Мёд на пасеку. Липкий груз.", "Жужжу от счастья!", { 72, 91 }, 340, { 240, 49 }, { 138, 59.5 }),
	route("gnom", "Гном Редис", "Редиска больше гнома.", "Дотащил. Кто теперь меня дотащит?", { 180, 91 }, 270, { 300, 49 }, { 207, 58.1 }),
	route("ulita", "Улита", "Срочная доставка. Правда, срочная.", "Я сегодня рекорд поставила!", { 0, 91 }, 250, { 270, 20 }, { 0, 38.0 }),
	route("senya", "Подсолнух Сеня", "Семечки. Только не щёлкать!", "Половину привёз. Остальное вкусно.", { 252, 91 }, 160, { 120, 49 }, { 200, 59.5 }),
	route("ezh", "Ёж Колючкин", "Яблоки. Сами накололись.", "Обнимемся? Осторожно только.", { 145, 91 }, 30, { 10, 47 }, { 90, 72.0 }),
	route("krot", "Крот Фонарёв", "Фонарь для оранжереи. Темно же!", "Нашёл дорогу на ощупь!", { 35, 91 }, 300, { 150, 21 }, { 41, 39.5 }),
}

return Garden
