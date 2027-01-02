-- Рельеф за краем карты (klarik9107): холмы, дюны, кратеры и скалы считаются по формуле из шума, руками ничего не расставлено.
-- Без Roblox API, тест tests/relief.luau. Строит src/client/ReliefView.client.luau из настоящего Terrain: его материалы ложатся на склоны
-- с трёх сторон (трипланарно), поэтому на крутых местах текстура не тянется.
local Far = require("./Far")
local Traffic = require("./Traffic")

local Relief = { CELL = 4, OUT = 92, SKIRT = 1 } -- шаг сетки Terrain, сколько studs за край, на сколько подошва спрятана под землю карты

-- kind: какой рельеф. high: самая высокая точка. long: размер холма в studs. from: где начинается (studs от края).
-- flat, steep, top: материалы ровного места, склона и вершины. colors: цвета материалов под цвет земли карты.
export type Land = { kind: string, high: number, long: number, from: number, ground: number, ring: number?, flat: string, steep: string, top: string, colors: { [string]: { number } } }
Relief.maps = {
	garden = { kind = "hills", high = 15, long = 46, from = 5, ground = -0.4, ring = 122, flat = "Grass", steep = "Ground", top = "LeafyGrass", colors = { Grass = { 112, 178, 92 }, Ground = { 150, 122, 88 }, LeafyGrass = { 134, 196, 98 } } },
	village = { kind = "hills", high = 13, long = 42, from = 6, ground = -0.4, flat = "Grass", steep = "Ground", top = "LeafyGrass", colors = { Grass = { 111, 154, 70 }, Ground = { 142, 112, 72 }, LeafyGrass = { 140, 168, 74 } } },
	airport = { kind = "hills", high = 14, long = 56, from = 8, ground = -1.1, flat = "Grass", steep = "Rock", top = "LeafyGrass", colors = { Grass = { 134, 196, 122 }, Rock = { 150, 152, 150 }, LeafyGrass = { 156, 208, 128 } } },
	lunapark = { kind = "craters", high = 11, long = 34, from = 6, ground = -1.1, flat = "Slate", steep = "Basalt", top = "Limestone", colors = { Slate = { 134, 126, 168 }, Basalt = { 98, 90, 134 }, Limestone = { 176, 166, 206 } } },
	abyss = { kind = "dunes", high = 9, long = 30, from = 6, ground = -6.5, flat = "Sand", steep = "Rock", top = "Sand", colors = { Sand = { 36, 96, 120 }, Rock = { 26, 66, 92 } } },
	mine = { kind = "rocks", high = 17, long = 26, from = 7, ground = -16, flat = "Slate", steep = "Basalt", top = "CrackedLava", colors = { Slate = { 46, 46, 66 }, Basalt = { 38, 36, 54 }, CrackedLava = { 92, 66, 138 } } },
} :: { [string]: Land }

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Шум из нескольких слоёв: крупные холмы, на них бугры поменьше. Примерно от -1 до 1.
local function layers(x: number, z: number, seed: number, count: number): number
	local sum, size, all = 0, 1, 0
	for i = 1, count do
		sum += math.noise(x + i * 17.3, z - i * 9.1, seed) * size
		all += size
		x, z, size = x * 2.03, z * 2.03, size * 0.48
	end
	return math.clamp(sum / all * 1.9, -1, 1)
end

-- Кратеры: в каждой клетке свой, со своим местом и размером. Чаша, вал вокруг и ровное поле.
local function craters(x: number, z: number, seed: number): number
	local h = 0
	local cx, cz = math.floor(x), math.floor(z)
	for i = cx - 1, cx + 1 do
		for j = cz - 1, cz + 1 do
			local a, b = math.noise(i * 0.73 + 0.31, j * 0.91 + 0.17, seed), math.noise(i * 0.57 + 9.2, j * 0.67 + 4.4, seed)
			local r = 0.3 + math.abs(a) * 0.5
			local d = math.sqrt((x - i - 0.5 - a * 0.6) ^ 2 + (z - j - 0.5 - b * 0.6) ^ 2) / r
			if d < 1.7 then
				h = math.max(h, if d < 1 then 0.08 + 0.72 * d ^ 3 else 0.8 * (1 - smooth((d - 1) / 0.7)))
			end
		end
	end
	return h
end

-- Форма рельефа 0..1 в любой точке, ещё без краёв и предметов.
function Relief.shape(land: Land, x: number, z: number): number
	local u, v = x / land.long, z / land.long
	if land.kind == "craters" then
		return math.clamp(craters(u, v, 3.7) * 0.85 + (layers(u * 0.7, v * 0.7, 5.1, 2) + 1) * 0.1, 0, 1)
	elseif land.kind == "dunes" then -- гребни поперёк течения, ветвятся
		local bend = layers(u * 0.5, v * 0.5, 8.3, 2) * 1.6
		local s = 1 - math.abs(math.sin((u * 0.35 + v + bend) * math.pi * 0.5))
		return math.clamp(s * s * 0.8 + (layers(u, v, 1.9, 3) + 1) * 0.12, 0, 1)
	elseif land.kind == "rocks" then -- острые гряды
		local r = 1 - math.abs(layers(u, v, 6.6, 3))
		return math.clamp(r * r * 0.9 + layers(u * 2, v * 2, 2.2, 2) * 0.12, 0, 1)
	end
	local w = layers(u * 0.6, v * 0.6, 4.2, 2) * 0.5 -- холмы чуть закручены, чтобы не были одинаковыми
	return math.clamp((layers(u + w, v - w, 7.7, 4) + 0.55) * 0.72, 0, 1)
end

-- Сколько studs от края карты до точки. У круглой карты край круглый.
function Relief.edge(land: Land, half: number, x: number, z: number): number
	return if land.ring then math.sqrt(x * x + z * z) - land.ring else math.max(math.abs(x), math.abs(z)) - half
end

-- Внешний край рельефа: углы скруглены, берег волнистый, сверху не видно ровного квадрата. Сколько studs осталось до конца земли.
function Relief.left(land: Land, half: number, x: number, z: number): number
	local d = if land.ring then math.sqrt(x * x + z * z) - land.ring else math.sqrt(math.max(math.abs(x) - half, 0) ^ 2 + math.max(math.abs(z) - half, 0) ^ 2)
	return Relief.OUT - 14 + math.clamp(math.noise(x / 31, z / 31, 6.3) * 2, -1, 1) * 12 - d
end

-- Предметы вдали и дороги транспорта: {x, z, радиус}. Под ними земля остаётся ровной.
function Relief.keep(id: string, half: number): { { number } }
	local list = {}
	for _, item in Far.maps[id] and Far.maps[id].items or {} do
		for k = 0, if item.go then 12 else 0 do
			local x, z = Far.place(item, half, if item.go then item.go[2] * k / 6 else 0)
			table.insert(list, { x, z, Far.REACH[item.kind] * item.size * 0.8 + 2 })
		end
	end
	for _, lane in Traffic.maps[id] or {} do
		for k = 0, 60 do
			local x, z = 0, 0
			if lane.ring then
				x, z = math.cos(k / 60 * math.pi * 2) * lane.ring, math.sin(k / 60 * math.pi * 2) * lane.ring
			else
				local along, far = (if lane.at then lane.at else (k / 30 - 1) * 1.12) * half, half + lane.out
				x = if lane.side == "W" then -far elseif lane.side == "E" then far else along
				z = if lane.side == "N" then -far elseif lane.side == "S" then far else along
			end
			table.insert(list, { x, z, if lane.at then 12 else 7 })
		end
	end
	return list
end

-- Сетка «сколько studs до ближайшего предмета». boxes: {x, z, полуширина, полуглубина} всего, что уже стоит за краем карты.
export type Field = { n: number, gap: { number }, reach: number }
function Relief.field(id: string, half: number, boxes: { { number } }): Field
	local land, C = Relief.maps[id], Relief.CELL
	local reach = math.ceil(((land.ring or half) + Relief.OUT) / C) * C
	local n = reach * 2 / C + 1
	local gap = table.create(n * n, 99)
	local function mark(x: number, z: number, w: number, d: number, round: boolean)
		for i = math.max(math.floor((x - w + reach) / C), 0), math.min(math.ceil((x + w + reach) / C), n - 1) do
			for j = math.max(math.floor((z - d + reach) / C), 0), math.min(math.ceil((z + d + reach) / C), n - 1) do
				local px, pz = i * C - reach - x, j * C - reach - z
				local far = if round then math.sqrt(px * px + pz * pz) - w else math.max(math.abs(px) - w, math.abs(pz) - d)
				local at = i * n + j + 1
				gap[at] = math.min(gap[at], math.max(far, 0))
			end
		end
	end
	for _, o in Relief.keep(id, half) do
		mark(o[1], o[2], o[3], o[3], true)
	end
	for _, b in boxes do
		mark(b[1], b[2], b[3], b[4], false)
	end
	-- Расстояние растекается по сетке за два прохода: туда и обратно.
	local S = C * math.sqrt(2)
	for pass = 1, 2 do
		local d = if pass == 1 then -1 else 1
		for a = 0, n - 1 do
			local i = if pass == 1 then a else n - 1 - a
			for b = 0, n - 1 do
				local j = if pass == 1 then b else n - 1 - b
				local at = i * n + j + 1
				local best = gap[at]
				if i + d >= 0 and i + d < n then
					best = math.min(best, gap[at + d * n] + C)
					if j > 0 then best = math.min(best, gap[at + d * n - 1] + S) end
					if j < n - 1 then best = math.min(best, gap[at + d * n + 1] + S) end
				end
				if j + d >= 0 and j + d < n then best = math.min(best, gap[at + d] + C) end
				gap[at] = best
			end
		end
	end
	return { n = n, gap = gap, reach = reach }
end

-- Высота над землёй карты. gap: сколько studs до ближайшего предмета. У края, у предметов и на внешней границе сходит на нет.
function Relief.height(land: Land, half: number, x: number, z: number, gap: number): number
	local d = Relief.edge(land, half, x, z)
	local k = smooth((d - land.from) / 34) * smooth((Relief.left(land, half, x, z) - 2) / 22) * smooth((gap - 1) / 11)
	if k <= 0 then
		return 0
	end
	return Relief.shape(land, x, z) * land.high * k
end

-- Из чего сделано место: slope, подъём на stud, high 0..1 от самой высокой точки.
-- На выпасе трава объедена: высокие травинки Roblox не закрывают коров. x, z, радиус.
Relief.pasture = { village = { { -125, 5, 10 }, { -117, 18, 10 }, { -126, 28, 10 } } } :: { [string]: { { number } } }
function Relief.material(land: Land, slope: number, high: number, map: string?, x: number?, z: number?): string
	for _, p in map and Relief.pasture[map] or {} do
		if ((x :: number) - p[1]) ^ 2 + ((z :: number) - p[2]) ^ 2 < p[3] ^ 2 then
			return "LeafyGrass"
		end
	end
	return if slope > 0.62 then land.steep elseif high > 0.62 then land.top else land.flat
end

return Relief
