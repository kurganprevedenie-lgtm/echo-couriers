-- Спокойные места карты (klarik9107): где можно поставить кого-то живого, чтобы он не мешал ехать. Без Roblox API.
-- Проверяют tests/bossplace.luau и tests/strolls.luau.
local Level = require("./Level")
local Postcards = require("./Postcards")

local QuietPlace = { CELL = 3 }
local CELL = QuietPlace.CELL

-- road: сколько до ближайшей дороги, point: сколько до старта, кружка, двери или открытки
export type Cell = { x: number, z: number, road: number, point: number }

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

-- Все свободные места, где вокруг есть body studs, а до дороги не меньше away.
function QuietPlace.cells(body: number, away: number): { Cell }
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
	-- Ледокол, лава, самолёты и поезд ездят по расписанию: их дорогу целиком не занимаем.
	local clock, moving = Level.clock, {}
	for t = 0, 60, 0.5 do
		Level.tick(t)
		for _, wall in Level.moving do
			moving[`{math.floor(wall.x / 2)} {math.floor(wall.z / 2)}`] = wall
		end
	end
	Level.tick(clock)
	local function swept(x: number, z: number): boolean
		for _, w in moving do
			if math.abs(x - w.x) < w.w / 2 + 5 and math.abs(z - w.z) < w.d / 2 + 5 then
				return true
			end
		end
		return false
	end
	local function nearest(list: any, x: number, z: number): number
		local best = math.huge
		for _, p in list do
			best = math.min(best, (x - p[1]) ^ 2 + (z - p[2]) ^ 2)
		end
		return math.sqrt(best)
	end
	local list = {}
	local n = math.floor(half / CELL)
	for i = -n, n do
		for j = -n, n do
			local x, z = i * CELL, j * CELL
			if Level.blocked(x, z, body) or Level.floating(x, z) then
				continue
			end
			local far = nearest(ways, x, z)
			if far >= away and not swept(x, z) then
				table.insert(list, { x = x, z = z, road = far, point = nearest(points, x, z) })
			end
		end
	end
	return list
end

return QuietPlace
