-- Где на карте живёт побеждённый босс и где из-под пола выглядывает будущий (klarik9107). Без Roblox API, тест tests/bossplace.luau.
-- Место считается само: босс-друг стоит в стороне от всех дорог, дверей, кружков и открыток.
local Level = require("./Level")
local Postcards = require("./Postcards")
local Rules = require("./BossRules")

local BossPlace = { SCALE = 0.36, BODY = 3.6, ROAD = 7 } -- размер друга, сколько места ему нужно, как далеко он от дорог
local CELL = 3

export type Spot = { x: number, z: number, yaw: number }

-- Кратчайшая дорога по клеткам.
local function road(ax: number, az: number, bx: number, bz: number, free: (number, number) -> boolean): { { number } }
	local function cell(v: number): number
		return math.floor(v / CELL + 0.5)
	end
	local function key(i: number, j: number): number
		return (i + 500) * 1000 + j + 500
	end
	local gi, gj = cell(bx), cell(bz)
	local queue, from, head = { { cell(ax), cell(az) } }, { [key(cell(ax), cell(az))] = 0 }, 1
	while head <= #queue do
		local i, j = queue[head][1], queue[head][2]
		if math.abs(i - gi) <= 1 and math.abs(j - gj) <= 1 then
			local way, at = {}, head
			while at > 0 do
				table.insert(way, { queue[at][1] * CELL, queue[at][2] * CELL })
				at = from[key(queue[at][1], queue[at][2])]
			end
			return way
		end
		for di = -1, 1 do
			for dj = -1, 1 do
				local a, b = i + di, j + dj
				if from[key(a, b)] == nil and free(a, b) and free(i, b) and free(a, j) then
					from[key(a, b)] = head
					table.insert(queue, { a, b })
				end
			end
		end
		head += 1
	end
	return {}
end

-- Место друга на текущей карте или nil, если всё занято дорогами.
function BossPlace.friend(): Spot?
	local half = Level.size / 2 - 5
	local known: { [number]: boolean } = {}
	local function free(i: number, j: number): boolean
		if math.max(math.abs(i), math.abs(j)) * CELL > half then
			return false
		end
		local k = (i + 500) * 1000 + j + 500
		if known[k] == nil then
			known[k] = not Level.blocked(i * CELL, j * CELL, 2.6)
		end
		return known[k]
	end
	local ways, points = {}, {}
	for _, r in Level.routes do
		for _, leg in { road(r.sx, r.sz, r.cx, r.cz, free), road(r.cx, r.cz, r.gx, r.gz, free), road(r.sx, r.sz, r.gx, r.gz, free) } do
			for _, p in leg do
				ways[p[1] * 1000 + p[2]] = p
			end
		end
		for _, p in { { r.sx, r.sz }, { r.cx, r.cz }, { r.gx, r.gz } } do
			table.insert(points, p)
		end
	end
	for _, p in Postcards.places[Level.id] or {} do
		table.insert(points, p)
	end
	local best: Spot?, value = nil, -math.huge
	local n = math.floor(half / CELL)
	for i = -n, n do
		for j = -n, n do
			local x, z = i * CELL, j * CELL
			if Level.blocked(x, z, BossPlace.BODY) or Level.inMoving(x, z, 6) ~= nil or Level.floating(x, z) then
				continue
			end
			local near = math.huge
			for _, p in ways do
				near = math.min(near, Rules.far(x, z, p[1], p[2]))
			end
			if near < BossPlace.ROAD then
				continue
			end
			for _, p in points do
				near = math.min(near, Rules.far(x, z, p[1], p[2]) - 4)
			end
			-- Дальше двенадцати уже не лучше: пусть его видно с дороги. Ближе к середине карты приятнее.
			local v = -math.abs(near - 12) - math.sqrt(x * x + z * z) * 0.02
			if near >= BossPlace.ROAD and v > value then
				best, value = { x = x, z = z, yaw = math.pi }, v -- лицом к камере: она всегда с юга
			end
		end
	end
	return best
end

-- Откуда он выглядывает до битвы: самое просторное место у середины арены.
function BossPlace.sign(arena: Rules.Arena): { x: number, z: number }
	local best, value = arena.cells[1], -math.huge
	for _, c in arena.cells do
		local v = -Rules.far(c.x, c.z, arena.x, arena.z)
		for a = 0, 7 do
			if Level.blocked(c.x + math.sin(a * math.pi / 4) * 6, c.z + math.cos(a * math.pi / 4) * 6, 0.5) then
				v -= 4
			end
		end
		if v > value then
			best, value = c, v
		end
	end
	return best
end

-- Насколько близок босс: 0 ещё рано, 3 последняя поездка.
function BossPlace.stage(done: number, total: number): number
	return math.clamp(4 - (total - done), 0, 3)
end

return BossPlace
