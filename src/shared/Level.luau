-- Карты: стены и маршруты. x и z в studs, центр карты 0, 0.
-- Большая карта: в таблице maps добавь size (ширина, studs) и battery (секунды на смену). Поездок может быть сколько угодно.
-- «Док 7» здесь, круглый «Садовый квартал» в Garden.luau, «Москва» целиком в Moscow.luau, «Abyss 8» в Abyss.luau.
local Config = require("./Config")
local Abyss = require("./Abyss")
local Airport = require("./Airport")
local Attic = require("./Attic")
local Garden = require("./Garden")
local IcePort = require("./IcePort")
local Kitchen = require("./Kitchen")
local Mine = require("./Mine")
local Aul = require("./Aul")
local Lunapark = require("./Lunapark")
local Moscow = require("./Moscow")
local Village = require("./LevelVillage")
local Volcano = require("./Volcano")

-- Круглая стена. Дуга вокруг x, z: r радиус, t половина толщины, from и to углы в градусах (0 вправо, 90 вниз по карте).
-- r = 0: просто круг радиусом t.
export type Curve = { x: number, z: number, r: number, t: number, from: number?, to: number? }
-- push: в какую сторону движущаяся стена сдвигает машину, "x" или "z"
export type Wall = { x: number, z: number, w: number, d: number, push: string? }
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

-- Дороги нарочно пересекаются: старты со всех сторон, твои прошлые поездки едут навстречу. Места подобраны перебором, встречи проверяет tests/dock.luau.
-- Персонажи возвращаются: это одна история про коробку, которая мурлычет.
-- cx, cz: кружок с секундами. До него крюк, в среднем две с половиной секунды.
-- yaw = 0 смотрит в сторону -Z
local routes: { Route } = {
	{ id = "bip3", name = "Бип-3", line = "Лампочки для оранжереи. Не трясти!", after = "Ни одна не лопнула. Почти!", sx = 0, sz = 90, yaw = 0, gx = 0, gz = -91, cx = 70, cz = -60 },
	{ id = "gaika", name = "Тётя Гайка", line = "Суп для ремонтной бригады. Ещё горячий.", after = "Суп горячий! А где крышка?", sx = 88, sz = -86, yaw = math.pi / 2, gx = -45, gz = 64, cx = -15, cz = 95 },
	{ id = "kvant", name = "Модуль Квант", line = "Коробка с надписью «не открывать». Она мурлычет.", after = "Она мурлычет. Не к добру.", sx = 90, sz = 0, yaw = math.pi / 2, gx = -73, gz = 42, cx = -95, cz = 50 },
	{ id = "polkilo", name = "Полкило", line = "Самый маленький робот везёт самый большой болт.", after = "Болт на месте. Я прилягу?", sx = -18, sz = 90, yaw = 0, gx = 73, gz = -42, cx = 95, cz = -35 },
	{ id = "shpulya", name = "Шпуля", line = "Сорок метров кабеля. Уже запутался.", after = "Кабель весь на мне. Помоги!", sx = -90, sz = 0, yaw = -math.pi / 2, gx = 73, gz = 42, cx = 95, cz = 50 },
	{ id = "foton", name = "Фотон Петрович", line = "Вчерашняя газета. Новости летели долго.", after = "Пишут: пропал котёнок!", sx = 18, sz = 90, yaw = 0, gx = -17, gz = -42, cx = -70, cz = 25 },
	{ id = "rezistor", name = "Бабуля Резистор", line = "Кактус для капитана. Обнимать нельзя.", after = "Обняла кактус. Зря.", sx = 90, sz = -14, yaw = math.pi / 2, gx = -91, gz = 30, cx = -50, cz = 95 },
	{ id = "nol", name = "Стажёр Ноль", line = "Первый рабочий день. Груз: собственная инструкция.", after = "Прочитал! Я всё делал не так.", sx = 18, sz = -90, yaw = math.pi, gx = 45, gz = 20, cx = 95, cz = -65 },
	{ id = "gaika", name = "Тётя Гайка", line = "Нашлась крышка от супа. Вся в шерсти.", after = "Крышка! Кто её облизал?", sx = 90, sz = 14, yaw = math.pi / 2, gx = -45, gz = -20, cx = 20, cz = -60 },
	{ id = "polkilo", name = "Полкило", line = "Подушка. Он всё-таки прилёг.", after = "Тише. На мне кто-то спит.", sx = -90, sz = -14, yaw = -math.pi / 2, gx = 91, gz = 70, cx = -95, cz = 15 },
	{ id = "kvant", name = "Модуль Квант", line = "Молоко. Коробка очень просила.", after = "Открыл. Это котёнок!", sx = -88, sz = -86, yaw = -math.pi / 2, gx = 45, gz = 64, cx = 50, cz = 95 },
	{ id = "bip3", name = "Бип-3", line = "Котёнок. Просто держи крепче.", after = "Нашёлся! Лампочкам конец.", sx = -18, sz = -90, yaw = math.pi, gx = 91, gz = 30, cx = 95, cz = 5 },
}

-- battery: чтобы у робота-водителя в конце смены оставалось хотя бы 10 секунд, иначе ребёнку слишком трудно.
-- bonus: секунд в кружке. rewind: «R» возвращает время к началу поездки и берёт столько секунд. pause: столько секунд между поездками, большая сцена одна, в конце смены.
-- version: маршруты стали другими, старый рекорд времени на карте больше не сравнить.
local maps: { [string]: any } = {
	dock = { name = "Док 7", badge = "ДОК 7", battery = 40, walls = walls, routes = routes, bonus = 10, rewind = 1, pause = 2, version = 2 },
	moscow = { name = "Москва", badge = "МОСКВА", battery = 40, walls = Moscow.walls, routes = Moscow.routes, firstRider = Moscow.firstRider },
	garden = { name = "Садовый квартал", badge = "САД", battery = 36, walls = {}, routes = Garden.routes, curves = Garden.curves, rim = Garden.rim, firstRider = "sputnik" },
	abyss = { name = "Abyss 8", badge = "ABYSS 8", battery = 38, walls = Abyss.walls, routes = Abyss.routes, firstRider = "krot" },
	village = { name = "Деревня", badge = "ДЕРЕВНЯ", walls = Village.walls, routes = Village.routes, firstRider = "village_courier" },
	kitchen = { name = "Ночная кухня", badge = "КУХНЯ", walls = Kitchen.walls, routes = Kitchen.routes, firstRider = "village_rooster" },
	attic = { name = "Чердак после полуночи", badge = "ЧЕРДАК", walls = Attic.walls, routes = Attic.routes, curves = Attic.curves, firstRider = "kit_mayak" },
	mine = { name = "Шахта самоцветов", badge = "ШАХТА", walls = Mine.walls, routes = Mine.routes, curves = Mine.curves, firstRider = "attic_uh" },
	aul = { name = "Аул над облаками", badge = "АУЛ", walls = Aul.walls, routes = Aul.routes, curves = Aul.curves, firstRider = "mine_malahit" },
	iceport = { name = "Ледяной порт", badge = "ПОРТ", size = IcePort.size, battery = IcePort.battery, walls = IcePort.walls, routes = IcePort.routes, firstRider = "aul_madina",
		terrainAt = IcePort.terrainAt, moving = IcePort.moving, crossing = IcePort.crossing },
	volcano = { name = "Остров Вулкан", badge = "ВУЛКАН", size = Volcano.size, battery = Volcano.battery, walls = Volcano.walls, routes = Volcano.routes, firstRider = "aisberg",
		moving = Volcano.moving, crossing = Volcano.crossing, lift = Volcano.lift },
	airport = { name = "Птичий аэропорт", badge = "АЭРОПОРТ", size = Airport.size, battery = Airport.battery, walls = Airport.walls, routes = Airport.routes, firstRider = "tumba",
		moving = Airport.moving, crossing = Airport.crossing, carry = Airport.carry },
	lunapark = { name = "Луна-парк на Луне", badge = "ЛУНА-ПАРК", size = Lunapark.size, battery = Lunapark.battery, walls = Lunapark.walls, routes = Lunapark.routes, firstRider = "kondor",
		terrainAt = Lunapark.terrainAt, moving = Lunapark.moving, crossing = Lunapark.crossing, carry = Lunapark.carry, lift = Lunapark.lift, float = Lunapark.float },
}

local NONE: { Wall } = {}
local Level = { bonus = maps.dock.bonus :: number, rewind = maps.dock.rewind :: number?, pause = maps.dock.pause :: number?, twist = nil :: string?, moving = NONE, clock = 0, icy = false, id = "dock", badge = maps.dock.badge, ids = { "dock", "moscow", "garden", "abyss", "village", "kitchen", "attic", "mine", "aul", "iceport", "volcano", "airport", "lunapark" }, size = 204, battery = maps.dock.battery, walls = walls, routes = routes, curves = {} :: { Curve }, rim = nil :: number?, firstRider = nil :: string? }

-- Все персонажи со всех карт: по этому списку Cutscene проверяет имена моделей.
Level.couriers = { village_courier = true } :: { [string]: boolean }
for _, map in maps do
	for _, route in map.routes do
		Level.couriers[route.id] = true
	end
end

-- Меняет карту. Мир после этого перестраивает Main.client.luau.
function Level.select(id: string)
	local map = maps[id]
	assert(map, "нет такой карты: " .. id)
	Level.id, Level.badge, Level.walls, Level.routes = id, map.badge, map.walls, map.routes
	Level.curves, Level.rim = map.curves or {}, map.rim
	Level.firstRider = map.firstRider
	Level.size, Level.battery = Level.sizeOf(id), Level.batteryOf(id)
	Level.icy = map.terrainAt ~= nil
	Level.bonus, Level.rewind, Level.pause = Level.bonusOf(id), map.rewind, map.pause
	Level.twist = nil -- правило «Смены дня» (Twist.luau) ставит Main после выбора карты
	Level.tick(0)
end

-- Движущиеся стены (ледокол) в эту секунду поездки. Main зовёт на каждом шаге езды.
function Level.tick(clock: number)
	local moving = maps[Level.id].moving
	Level.clock = clock
	Level.moving = if moving then moving(clock) else NONE
end

-- Размер и заряд любой карты, не переключая текущую: нужны серверу.
function Level.sizeOf(id: string): number
	return maps[id].size or 204
end

function Level.batteryOf(id: string): number
	return maps[id].battery or Config.Battery
end

function Level.bonusOf(id: string): number
	return maps[id].bonus or Config.CellBonus
end

-- Сколько секунд стоит вернуться на старт поездки.
function Level.retryCost(): number
	return Level.rewind or Config.RetryCost
end

function Level.versionOf(id: string): number
	return maps[id].version or 1
end

function Level.nameOf(id: string): string
	return maps[id].name
end

-- Маршруты любой карты, не переключая текущую: нужны серверу.
function Level.routesOf(id: string): { Route }
	return maps[id].routes
end

-- Персонажи карты по одному разу: на «Доке 7» некоторые получают две посылки.
function Level.peopleOf(id: string): { Route }
	local list, seen = {}, {}
	for _, route in maps[id].routes do
		if not seen[route.id] then
			seen[route.id] = true
			table.insert(list, route)
		end
	end
	return list
end

-- Кто за рулём в этой поездке: тот, кому доставили посылку в прошлой.
-- Первым едет последний персонаж прошлой карты, на «Доке 7» обычный курьер (nil).
function Level.rider(route: number): string?
	local previous = Level.routes[route - 1]
	return if previous then previous.id else Level.firstRider
end

-- Карта после текущей. После последней снова первая.
function Level.next(): (string, string)
	local id = Level.ids[(table.find(Level.ids, Level.id) or 0) % #Level.ids + 1]
	return id, maps[id].name
end

-- Ближайшая круглая стена: расстояние до неё и направление от стены к точке.
function Level.nearCurve(x: number, z: number): (number, number, number)
	local best, nx, nz = math.huge, 0, 0
	if Level.rim then -- край круглой карты, мы внутри него
		local d = math.max(math.sqrt(x * x + z * z), 1e-6)
		best, nx, nz = Level.rim - d, -x / d, -z / d
	end
	for _, c in Level.curves do
		local px, pz = x - c.x, z - c.z
		local d = math.max(math.sqrt(px * px + pz * pz), 1e-6)
		if math.abs(d - c.r) - c.t < best then -- иначе эта стена точно дальше
			local qx, qz = px / d * c.r, pz / d * c.r -- ближайшая точка на середине дуги
			if c.from and c.to then
				local span = c.to - c.from
				local a = (math.deg(math.atan2(pz, px)) - c.from) % 360
				if a > span then -- мимо дуги: ближе всего один из её концов
					local tip = math.rad(if a - span < 360 - a then c.to else c.from)
					qx, qz = math.cos(tip) * c.r, math.sin(tip) * c.r
				end
			end
			local ox, oz = px - qx, pz - qz
			local gap = math.max(math.sqrt(ox * ox + oz * oz), 1e-6)
			if gap - c.t < best then
				best, nx, nz = gap - c.t, ox / gap, oz / gap
			end
		end
	end
	return best, nx, nz
end

-- Стены по клеткам: в Москве их больше шестисот, а рядом с машиной всего несколько.
local CELL, REACH = 16, 4 -- размер клетки и до какого расстояния от точки клетки достаточно
local WIDE = 4096 -- строка клеток в одном числе
local cells: { [{ Wall }]: { [number]: { Wall } } } = {}

local function wallsNear(x: number, z: number, radius: number): { Wall }
	local all = Level.walls
	if radius > REACH then
		return all
	end
	local grid = cells[all]
	if not grid then
		grid = {}
		for _, wall in all do
			for i = (wall.x - wall.w / 2 - REACH) // CELL, (wall.x + wall.w / 2 + REACH) // CELL do
				for j = (wall.z - wall.d / 2 - REACH) // CELL, (wall.z + wall.d / 2 + REACH) // CELL do
					local key = i * WIDE + j
					grid[key] = grid[key] or {}
					table.insert(grid[key], wall)
				end
			end
		end
		cells[all] = grid
	end
	return grid[(x // CELL) * WIDE + z // CELL] or NONE
end

function Level.blocked(x: number, z: number, radius: number): boolean
	if (Level.rim or Level.curves[1]) and (Level.nearCurve(x, z)) < radius then
		return true
	end
	for _, wall in wallsNear(x, z, radius) do
		local dx = math.max(math.abs(x - wall.x) - wall.w / 2, 0)
		local dz = math.max(math.abs(z - wall.z) - wall.d / 2, 0)
		if dx * dx + dz * dz < radius * radius then
			return true
		end
	end
	return Level.inMoving(x, z, radius) ~= nil
end

-- Насколько гейзер подбрасывает машину в этой точке. На картах без гейзеров всегда 0.
function Level.lift(x: number, z: number): number
	local lift = maps[Level.id].lift
	return if lift then lift(x, z, Level.clock) else 0
end

-- Летит ли машина над упругим кратером. Только в «Луна-парке».
function Level.floating(x: number, z: number): boolean
	local float = maps[Level.id].float
	return float ~= nil and float(x, z)
end

-- Багажная лента или поворотный круг под машиной: сдвиг по x и z в секунду и поворот. На остальных картах нули.
function Level.carry(x: number, z: number): (number, number, number)
	local carry = maps[Level.id].carry
	if carry then
		return carry(x, z)
	end
	return 0, 0, 0
end

-- Движущаяся стена, которая задела точку.
function Level.inMoving(x: number, z: number, radius: number): Wall?
	for _, wall in Level.moving do
		local dx = math.max(math.abs(x - wall.x) - wall.w / 2, 0)
		local dz = math.max(math.abs(z - wall.z) - wall.d / 2, 0)
		if dx * dx + dz * dz < radius * radius then
			return wall
		end
	end
	return nil
end

-- Покрытие замедляет только в деревне. Остальные карты сохраняют прежнюю физику.
function Level.terrainAt(x: number, z: number): (string, number)
	if Level.id == "village" then return Village.terrainAt(x, z) end
	if Level.icy then return maps[Level.id].terrainAt(x, z) end
	return "normal", 1
end

Level.maps = maps -- тест tests/bigmap.luau добавляет сюда пробную большую карту

return Level
