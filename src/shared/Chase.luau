-- Режим «Облава»: карта-лабиринт, пути дронов и список предметов. Без Roblox API, как Level и Driving.
local Chase = {}

Chase.N = 33 -- клеток по стороне
Chase.CELL = 16 -- studs в клетке
Chase.SIZE = Chase.N * Chase.CELL
Chase.TUNNEL = 16 -- ряд, по которому можно выехать с одного края и въехать с другого
local N, CELL, HALF = Chase.N, Chase.CELL, Chase.N // 2

-- Свой генератор случайных чисел: карта всегда одна и та же.
local function random(seed: number): (number) -> number
	local state = seed
	return function(n: number): number
		state = (state * 48271) % 2147483647
		return state % n + 1
	end
end

local open: { [number]: boolean } = {}

local function key(i: number, j: number): number
	return j * N + i
end

function Chase.open(i: number, j: number): boolean
	if j == Chase.TUNNEL then
		i %= N
	end
	return i >= 0 and i < N and j >= 0 and j < N and open[key(i, j)] == true
end

do -- лабиринт: сначала ходы во все комнаты, потом лишние проходы, чтобы было куда убегать
	local roll = random(7321)
	local stack = { { 1, 1 } }
	open[key(1, 1)] = true
	local DIRS = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }
	while #stack > 0 do
		local at = stack[#stack]
		local ways = {}
		for _, d in DIRS do
			local i, j = at[1] + d[1], at[2] + d[2]
			if i > 0 and i < N and j > 0 and j < N and not open[key(i, j)] then
				table.insert(ways, { i, j })
			end
		end
		if #ways == 0 then
			table.remove(stack)
		else
			local to = ways[roll(#ways)]
			open[key((at[1] + to[1]) // 2, (at[2] + to[2]) // 2)] = true
			open[key(to[1], to[2])] = true
			table.insert(stack, to)
		end
	end
	for j = 1, N - 2 do
		for i = 1, N - 2 do
			if (i + j) % 2 == 1 and roll(100) <= 30 then
				open[key(i, j)] = true
			end
		end
	end
	-- Площади: середина (старт) и четыре по углам.
	for _, c in { { HALF, HALF }, { 5, 5 }, { N - 6, 5 }, { 5, N - 6 }, { N - 6, N - 6 } } do
		for j = c[2] - 1, c[2] + 1 do
			for i = c[1] - 1, c[1] + 1 do
				open[key(i, j)] = true
			end
		end
	end
	for i = 0, N - 1 do
		if i < 3 or i > N - 4 then
			open[key(i, Chase.TUNNEL)] = true
		end
	end
end

function Chase.world(i: number, j: number): (number, number)
	return (i - HALF) * CELL, (j - HALF) * CELL
end

function Chase.cell(x: number, z: number): (number, number)
	return math.floor(x / CELL + HALF + 0.5), math.floor(z / CELL + HALF + 0.5)
end

function Chase.blocked(x: number, z: number, radius: number): boolean
	for _, dx in { -radius, radius } do
		for _, dz in { -radius, radius } do
			if not Chase.open(Chase.cell(x + dx, z + dz)) then
				return true
			end
		end
	end
	return false
end

local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

-- Соседние свободные клетки.
function Chase.neighbors(i: number, j: number): { { number } }
	local result = {}
	for _, d in DIRS do
		local a, b = i + d[1], j + d[2]
		if Chase.open(a, b) then
			table.insert(result, { a % N, b })
		end
	end
	return result
end

-- Склад: площадь 3 на 3 в середине. Дроны туда не заезжают.
function Chase.depot(i: number, j: number): boolean
	return math.abs(i - HALF) <= 1 and math.abs(j - HALF) <= 1
end

-- Район клетки: 1 порт, 2 рынок, 3 завод, 4 парк.
function Chase.district(i: number, j: number): number
	return (if i <= HALF then 1 else 2) + (if j <= HALF then 0 else 2)
end

-- Стены: первая клетка, последняя клетка, ряд, район. Соседние клетки одного района склеены в одну.
function Chase.runs(): { { number } }
	local result = {}
	for j = 0, N - 1 do
		local from: number? = nil
		for i = 0, N do
			local wall = i < N and not Chase.open(i, j)
			if from and (not wall or Chase.district(i, j) ~= Chase.district(from, j)) then
				table.insert(result, { from, i - 1, j, Chase.district(from, j) })
				from = nil
			end
			if wall and not from then
				from = i
			end
		end
	end
	return result
end

Chase.PARCELS = 30
Chase.CARRY = 5 -- столько посылок помещается на робота

-- Тревога растёт от сданных посылок, от 1 до 5.
function Chase.alert(delivered: number): number
	return math.min(1 + delivered // 6, 5)
end
Chase.DRONES = { 6, 8, 10, 13, 16 } -- сколько дронов на каждой ступени тревоги
Chase.SPEED = { 14, 16.5, 19, 21.5, 23.5 } -- их скорость, у робота без груза около 27

-- Сколько шагов от каждой клетки до цели в обход склада. Одно такое поле ведёт сразу всех дронов.
function Chase.field(i: number, j: number): { [number]: number }
	local field = { [key(i, j)] = 0 }
	local queue, head = { { i, j } }, 1
	while head <= #queue do
		local at = queue[head]
		head += 1
		local steps = field[key(at[1], at[2])] + 1
		for _, to in Chase.neighbors(at[1], at[2]) do
			local k = key(to[1], to[2])
			if not field[k] and not Chase.depot(to[1], to[2]) then
				field[k] = steps
				table.insert(queue, to)
			end
		end
	end
	return field
end

function Chase.distance(field: { [number]: number }, i: number, j: number): number
	return field[key(i % N, j)] or 9999
end

-- Все свободные клетки.
function Chase.cells(): { { number } }
	local result = {}
	for j = 0, N - 1 do
		for i = 0, N - 1 do
			if Chase.open(i, j) then
				table.insert(result, { i, j })
			end
		end
	end
	return result
end

-- Что лежит на карте. time = 0: действует сразу.
Chase.ITEMS = {
	turbo = { name = "Турбо", good = true, time = 4 },
	shield = { name = "Щит", good = true, time = 8 },
	phantom = { name = "Фантом", good = true, time = 5 },
	freeze = { name = "Заморозка", good = true, time = 5 },
	jammer = { name = "Глушилка: лови дронов!", good = true, time = 7 },
	magnet = { name = "Магнит", good = true, time = 8 },
	radar = { name = "Радар", good = true, time = 12 },
	wave = { name = "Ударная волна", good = true, time = 0 },
	life = { name = "+1 жизнь", good = true, time = 0 },
	oil = { name = "Масло", good = false, time = 3 },
	slime = { name = "Слизь", good = false, time = 3 },
	glitch = { name = "Руль наоборот", good = false, time = 3 },
	fog = { name = "Темнота", good = false, time = 7 },
	alarm = { name = "Сирена!", good = false, time = 8 },
	anchor = { name = "Якорь", good = false, time = 1.5 },
	portal = { name = "Портал", good = false, time = 0 },
	thief = { name = "Воришка: -3 посылки", good = false, time = 0 },
	-- keep: кладётся в карман и включается пробелом.
	decoy = { name = "Приманка", good = true, time = 8, keep = true },
	smoke = { name = "Дымовая завеса", good = true, time = 6, keep = true },
	spring = { name = "Пружина", good = true, time = 0, keep = true },
	watch = { name = "Часы: дроны медленнее", good = true, time = 6, keep = true },
	helper = { name = "Помощник", good = true, time = 0 },
	spikes = { name = "Колючки: колесо спустило", good = false, time = 5 },
	mark = { name = "Наклейка: тебя видно издалека", good = false, time = 12 },
} :: { [string]: { name: string, good: boolean, time: number, keep: boolean? } }
Chase.GOOD = { "turbo", "shield", "phantom", "freeze", "jammer", "magnet", "radar", "wave", "turbo", "life", "decoy", "smoke", "spring", "watch", "helper" }
Chase.BAD = { "oil", "slime", "glitch", "fog", "alarm", "anchor", "portal", "thief", "spikes", "mark" }

return Chase
