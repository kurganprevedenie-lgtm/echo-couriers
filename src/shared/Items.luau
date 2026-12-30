-- Бусты и помехи на дороге: где лежат и что делают. Без Roblox API, как Level и Driving.
-- Предметы лежат чуть в стороне от удобного пути: буст надо подобрать, помеху можно объехать.
local Config = require("./Config")
local Level = require("./Level")

export type Item = { kind: string, x: number, z: number, taken: boolean }
export type Effects = { [string]: number } -- вид -> до какой секунды поездки действует

local Items = {}

Items.KINDS = {
	turbo = { name = "Турбо!", good = true, time = 3 }, -- быстрее
	shield = { name = "Щит", good = true, time = 6 }, -- удары не считаются
	phantom = { name = "Фантом", good = true, time = 4 }, -- сквозь эхо
	oil = { name = "Масло: занесло", good = false, time = 2.5 }, -- слабый руль, нет тормоза
	slime = { name = "Слизь: вязко", good = false, time = 2.5 }, -- медленнее
	glitch = { name = "Помехи: руль наоборот", good = false, time = 2.5 },
}
Items.PickRadius = 2.8

local GOOD = { "turbo", "shield", "phantom" }
local BAD = { "oil", "slime", "glitch" }
local STEP = 2 -- клетка сетки для поиска пути, studs
local SIDE = 3.5 -- насколько предмет сдвинут в сторону от пути

local grids: { [string]: { [number]: boolean } } = {}

-- Кратчайший путь по сетке от (ax, az) до (bx, bz): список точек {x, z}.
function Items.path(ax: number, az: number, bx: number, bz: number): { { number } }
	local half = Level.size / 2
	local n = math.floor(Level.size / STEP) + 1
	local blocked = grids[Level.id]
	if not blocked then
		blocked = {}
		grids[Level.id] = blocked
	end
	local function free(i: number, j: number): boolean
		if i < 0 or j < 0 or i >= n or j >= n then
			return false
		end
		local key = i * n + j
		if blocked[key] == nil then
			blocked[key] = Level.blocked(i * STEP - half, j * STEP - half, Config.Radius + 0.5) or Level.floating(i * STEP - half, j * STEP - half)
		end
		return not blocked[key]
	end
	local function cell(x: number, z: number): (number, number)
		return math.floor((x + half) / STEP + 0.5), math.floor((z + half) / STEP + 0.5)
	end

	local si, sj = cell(ax, az)
	local gi, gj = cell(bx, bz)
	local from = { [si * n + sj] = -1 }
	local queue, head = { si * n + sj }, 1
	while head <= #queue do
		local at = queue[head]
		head += 1
		local i, j = at // n, at % n
		if i == gi and j == gj then
			local result = {}
			while at >= 0 do
				table.insert(result, 1, { (at // n) * STEP - half, (at % n) * STEP - half })
				at = from[at]
			end
			return result
		end
		for di = -1, 1 do
			for dj = -1, 1 do
				local ni, nj = i + di, j + dj
				local key = ni * n + nj
				-- По диагонали углы стен не срезаем.
				if from[key] == nil and free(ni, nj) and free(i, nj) and free(ni, j) then
					from[key] = at
					table.insert(queue, key)
				end
			end
		end
	end
	return {}
end

-- Предметы одной поездки. Всегда на тех же местах, чтобы можно было выучить маршрут.
function Items.place(routeIndex: number): { Item }
	local route = Level.routes[routeIndex]
	local way = Items.path(route.sx, route.sz, route.cx, route.cz)
	for _, point in Items.path(route.cx, route.cz, route.gx, route.gz) do
		table.insert(way, point)
	end

	local result: { Item } = {}
	local function far(x: number, z: number): boolean
		for _, p in { { route.sx, route.sz }, { route.cx, route.cz }, { route.gx, route.gz } } do
			if math.sqrt((p[1] - x) ^ 2 + (p[2] - z) ^ 2) < 10 then
				return false
			end
		end
		return true
	end
	local function put(kind: string, share: number, side: number)
		local index = math.floor(#way * share)
		local a, b, at = way[index - 2], way[index + 2], way[index]
		if not a or not b or not at then
			return
		end
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local length = math.max(math.sqrt(dx * dx + dz * dz), 0.001)
		for _, offset in { side * SIDE, -side * SIDE, 0 } do
			local x, z = at[1] - dz / length * offset, at[2] + dx / length * offset
			if far(x, z) and not Level.blocked(x, z, 1.5) then
				table.insert(result, { kind = kind, x = x, z = z, taken = false })
				return
			end
		end
	end

	local turn = (routeIndex - 1) % 3 + 1
	put(GOOD[turn], 0.3, 1)
	if routeIndex > 1 then -- первая поездка без помех
		put(BAD[turn], 0.7, -1)
	end
	if routeIndex > 4 then
		put(BAD[turn % 3 + 1], 0.5, 1)
	end
	return result
end

function Items.active(effects: Effects, kind: string, clock: number): boolean
	return (effects[kind] or 0) > clock
end

-- Подбирает то, на что наехали. Возвращает подобранный предмет.
function Items.pick(list: { Item }, effects: Effects, x: number, z: number, clock: number): Item?
	for _, item in list do
		if not item.taken and math.sqrt((item.x - x) ^ 2 + (item.z - z) ^ 2) < Items.PickRadius then
			item.taken = true
			local kind = Items.KINDS[item.kind]
			-- Щит спасает от следующей помехи и на этом ломается.
			if not kind.good and Items.active(effects, "shield", clock) then
				effects.shield = 0
			else
				effects[item.kind] = clock + kind.time
			end
			return item
		end
	end
	return nil
end

-- Во сколько раз меняется наибольшая скорость.
function Items.power(effects: Effects, clock: number): number
	local power = 1
	if Items.active(effects, "turbo", clock) then
		power *= 1.4
	end
	if Items.active(effects, "slime", clock) then
		power *= 0.5
	end
	return power
end

-- Что станет с рулём и тормозом.
function Items.controls(effects: Effects, clock: number, turn: number, brake: boolean): (number, boolean)
	turn = math.clamp(turn, -1, 1)
	if Items.active(effects, "glitch", clock) then
		turn = -turn
	end
	if Items.active(effects, "oil", clock) then
		return turn * 0.35, false
	end
	return turn, brake
end

return Items
