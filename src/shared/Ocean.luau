-- Поверхность воды из точек (klarik9107): где у рек, прудов и моря стоят точки сетки и на какой высоте вода. Без Roblox API, тест tests/ocean.luau.
-- Сами волны в Gerstner.luau, места воды в Waters.luau, рисует src/client/OceanView.client.luau, по той же высоте качаются уточки в WaterView.client.luau.
local Waters = require("./Waters")
local Gerstner = require("./Gerstner")

export type Point = { x: number, z: number, bank: number } -- bank: 0 у берега, 1 на глубине
export type Patch = { points: { Point }, faces: { { number } }, x: number, z: number, w: number, d: number, y: number }
local Ocean = { CELL = 5, COLS = 36, ROWS = 28, LIFT = 0.04 } -- сетка моря ездит за камерой: 180 на 140 studs

-- base: верх старой плоской воды, выше неё и ходят волны. rise: во сколько раз волны ниже настоящих, чтобы не залить берег.
Ocean.seas = { iceport = { base = -1.7, rise = 0.75 }, volcano = { base = -0.8, rise = 0.5 } } :: { [string]: { base: number, rise: number } }
-- Реки и пруды: высота волн. В пруду кувшинки лежат у самой воды, там только рябь.
Ocean.rise = { village = 0.7, garden = 0.12, iceport = 0.6, aul = 1, mine = 1 } :: { [string]: number }
-- Цвет глубины и неба в отражении там, где настоящего неба нет.
Ocean.deep = {
	village = { 0.12, 0.47, 0.6 }, garden = { 0.2, 0.52, 0.66 }, iceport = { 0.1, 0.32, 0.5 }, aul = { 0.16, 0.5, 0.6 }, mine = { 0.1, 0.4, 0.55 }, volcano = { 0.12, 0.54, 0.66 },
} :: { [string]: { number } }
-- Цвет у берега: такой же, как у старой воды рядом, поэтому края не видно.
Ocean.shoal = {
	village = { 0.2, 0.6, 0.69 }, garden = { 0.3, 0.66, 0.78 }, iceport = { 0.23, 0.46, 0.63 }, aul = { 0.3, 0.66, 0.74 }, mine = { 0.16, 0.5, 0.65 }, volcano = { 0.47, 0.84, 0.84 },
} :: { [string]: { number } }
-- Цвет старого моря вдали: к нему сетка приходит на своём дальнем краю.
Ocean.open = { iceport = { 0.23, 0.46, 0.63 }, volcano = { 0.2, 0.62, 0.72 } } :: { [string]: { number } }
Ocean.sky = { mine = { 0.55, 0.5, 0.95 } } :: { [string]: { number } }

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Сетка cols на rows клеток. at: место точки по номеру столбца и ряда (с нуля).
local function grid(cols: number, rows: number, at: (c: number, r: number) -> Point): ({ Point }, { { number } })
	local points, faces = {}, {}
	for r = 0, rows do
		for c = 0, cols do
			table.insert(points, at(c, r))
			if c < cols and r < rows then
				local a = r * (cols + 1) + c + 1
				local b = a + cols + 1
				table.insert(faces, { a, b, a + 1 }) -- против часовой стрелки, если смотреть сверху: лицом вверх
				table.insert(faces, { a + 1, b, b + 1 })
			end
		end
	end
	return points, faces
end

local function patch(points: { Point }, faces: { { number } }, y: number): Patch
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, p in points do
		x0, x1, z0, z1 = math.min(x0, p.x), math.max(x1, p.x), math.min(z0, p.z), math.max(z1, p.z)
	end
	return { points = points, faces = faces, x = (x0 + x1) / 2, z = (z0 + z1) / 2, w = x1 - x0, d = z1 - z0, y = y }
end

-- Все реки и пруды карты. Река из кусочков становится одной лентой с плавными берегами.
function Ocean.patches(id: string): { Patch }
	local list: { Patch } = {}
	local run: { Waters.Body } = {}
	local function flush()
		if #run > 1 then
			local first, last = run[1], run[#run]
			local z0, z1 = first.z - first.d / 2, last.z + last.d / 2
			local rows = math.ceil((z1 - z0) / 2.5)
			local spot = 1
			local points, faces = grid(8, rows, function(c, r)
				local z = z0 + (z1 - z0) * r / rows
				while spot < #run - 1 and z > run[spot + 1].z do
					spot += 1
				end
				if r == 0 then
					spot = 1
				end
				local a, b = run[spot], run[spot + 1]
				local k = math.clamp((z - a.z) / (b.z - a.z), 0, 1)
				local x, w = a.x + (b.x - a.x) * k, a.w + (b.w - a.w) * k
				return { x = x + (c / 8 - 0.5) * w, z = z, bank = smooth(math.min(c, 8 - c) / 3) * smooth(math.min(r, rows - r) / 2) }
			end)
			table.insert(list, patch(points, faces, first.y))
		elseif run[1] then
			local b = run[1]
			local cols, rows = math.max(math.ceil(b.w / 2.5), 4), math.max(math.ceil(b.d / 2.5), 4)
			local points, faces = grid(cols, rows, function(c, r)
				if b.round then -- квадратная сетка, натянутая на круг
					local u, v = c / cols * 2 - 1, r / rows * 2 - 1
					local x, z = u * math.sqrt(1 - v * v / 2), v * math.sqrt(1 - u * u / 2)
					return { x = b.x + x * b.w / 2, z = b.z + z * b.w / 2, bank = smooth((1 - math.sqrt(x * x + z * z)) * 3) }
				end
				return { x = b.x + (c / cols - 0.5) * b.w, z = b.z + (r / rows - 0.5) * b.d, bank = smooth(math.min(c, cols - c) / 2) * smooth(math.min(r, rows - r) / 2) }
			end)
			table.insert(list, patch(points, faces, b.y))
		end
		run = {}
	end
	for _, b in Waters.of(id) do
		if b.kind == "water" then
			local last = run[#run]
			if last and (b.round or b.z <= last.z or math.abs(b.z - last.z) > (b.d + last.d) / 2 + 0.1 or math.abs(b.x - last.x) > b.w / 2) then
				flush()
			end
			table.insert(run, b)
		end
	end
	flush()
	return list
end

-- Сетка моря вокруг нуля, потом её двигают за камерой целыми клетками: точки остаются на своих местах, вода не «плывёт» за машиной.
function Ocean.net(): Patch
	local C, R, S = Ocean.COLS, Ocean.ROWS, Ocean.CELL
	local points, faces = grid(C, R, function(c, r)
		return { x = (c - C / 2) * S, z = (r - R / 2) * S, bank = smooth(math.min(c, C - c, r, R - r) / 7) }
	end)
	return patch(points, faces, 0)
end

-- Насколько море уже море: 0 под берегом и у берега, 1 вдали.
function Ocean.bank(id: string, half: number, x: number, z: number): number
	return smooth((math.max(math.abs(x), math.abs(z)) - half - Waters.sea[id].shore + 3) / 22)
end

-- Точка воды в момент t: сдвиг по x и z, высота над спокойной водой, нормаль, гребень -1..1.
function Ocean.move(sea: boolean, rise: number, bank: number, x: number, z: number, t: number): (number, number, number, number, number, number, number)
	local waves = if sea then Gerstner.SEA else Gerstner.RIVER
	local dx, dy, dz, nx, ny, nz = Gerstner.at(waves, x, z, t)
	local top = Gerstner.top(waves)
	local k = bank * rise
	return dx * k, Ocean.LIFT + (top + dy) * k, dz * k, nx * bank, 1 - (1 - ny) * bank, nz * bank, dy / top * bank
end

-- Высота воды в пруду или реке: на ней качаются уточки и лежат круги. bank тут берём по месту в куске воды.
function Ocean.level(id: string, b: Waters.Body, x: number, z: number, t: number): number
	local side = math.min(b.w / 2 - math.abs(x - b.x), if b.round or b.d > 8 then b.d / 2 - math.abs(z - b.z) else math.huge)
	local _, y = Ocean.move(false, Ocean.rise[id] or 0, smooth(side / 5), x, z, t)
	return b.y + y
end
function Ocean.seaLevel(id: string, half: number, x: number, z: number, t: number): number
	local _, y = Ocean.move(true, Ocean.seas[id].rise, Ocean.bank(id, half, x, z), x, z, t)
	return Ocean.seas[id].base + y
end

return Ocean
