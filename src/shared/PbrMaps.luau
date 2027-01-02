--!native
--!optimize 2
-- PBR-карты материалов из формул (klarik9107): цвет, рельеф (нормали) и шероховатость. Картинок и чужих ассетов нет.
-- Без Roblox API, тест tests/pbrmaps.luau. Файлы картинок для импорта делает python3 tests/materials.py, шум отсюда берёт и Ground.luau.
-- Roblox разрешает карты нормалей только загруженными картинками, поэтому прямо в игре их не посчитать.
-- Карта бесшовная: шум повторяется ровно через её край. Цвет почти белый, поэтому краска самой детали остаётся прежней.
local PbrMaps = {}

-- Решётка случайных чисел: одна на все шумы.
local RND = table.create(4096, 0)
do
	local s = 20011
	for i = 1, 4096 do
		s = s * 48271 % 2147483647
		RND[i] = s / 2147483647
	end
end
local floor, abs, sin, sqrt, min, max = math.floor, math.abs, math.sin, math.sqrt, math.min, math.max
local function rnd(x: number, y: number, seed: number): number
	return RND[(x * 73 + y * 179 + seed * 311) % 4096 + 1]
end

-- Шум, который повторяется через period клеток. 0..1
local function noise(x: number, y: number, px: number, py: number, seed: number): number
	local x0, y0 = floor(x), floor(y)
	local u, v = x - x0, y - y0
	u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
	local xa, xb, ya, yb = x0 % px, (x0 + 1) % px, y0 % py, (y0 + 1) % py
	local a, b, c, d = rnd(xa, ya, seed), rnd(xb, ya, seed), rnd(xa, yb, seed), rnd(xb, yb, seed)
	return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v
end

-- Fractal Brownian Motion: слои шума, каждый вдвое мельче. 0..1
local function fbm(u: number, v: number, px: number, py: number, octaves: number, seed: number): number
	local sum, size, all = 0, 1, 0
	for i = 1, octaves do
		sum += noise(u * px, v * py, px, py, seed + i) * size
		all += size
		px, py, size = px * 2, py * 2, size * 0.5
	end
	return sum / all
end

-- Worley: расстояния до первой и второй ближайшей точки и номер ближайшей. Из разницы получаются трещины и швы камней.
local function worley(u: number, v: number, cells: number, seed: number): (number, number, number)
	local x, y = u * cells, v * cells
	local x0, y0 = floor(x), floor(y)
	local a, b, who = 9, 9, 0
	for i = x0 - 1, x0 + 1 do
		for j = y0 - 1, y0 + 1 do
			local ci, cj = i % cells, j % cells
			local dx, dy = i + rnd(ci, cj, seed) - x, j + rnd(ci, cj, seed + 7) - y
			local d = dx * dx + dy * dy
			if d < a then
				a, b, who = d, a, rnd(ci, cj, seed + 13)
			elseif d < b then
				b = d
			end
		end
	end
	return sqrt(a), sqrt(b), who
end

local function step(a: number, b: number, x: number): number
	local k = min(max((x - a) / (b - a), 0), 1)
	return k * k * (3 - 2 * k)
end

-- Тонкие ветвистые трещины: 1 в самой трещине.
local function cracks(u: number, v: number, cells: number, width: number, seed: number): number
	local wu, wv = (fbm(u, v, 6, 6, 3, seed) - 0.5) * 0.16, (fbm(u, v, 6, 6, 3, seed + 40) - 0.5) * 0.16 -- domain warping: трещина виляет
	local a, b = worley(u + wu, v + wv, cells, seed + 3)
	return (1 - step(0, width, b - a)) * step(0.42, 0.6, fbm(u, v, 3, 3, 2, seed + 21)) -- не везде, а местами
end

-- Рецепт: по месту (u, v) 0..1 даёт высоту 0..1, яркость, сдвиг тепла (плюс рыжее, минус синее), шероховатость и металл.
type Recipe = (u: number, v: number) -> (number, number, number, number, number)
export type Kind = { base: string, studs: number, bump: number, organic: boolean, at: Recipe }

PbrMaps.kinds = {
	-- Крашеная поверхность: тонкая шагрень, царапины, сбитая краска.
	paint = { base = "Plastic", studs = 9, bump = 0.5, organic = true, at = function(u, v)
		local skin = noise(u * 96, v * 96, 96, 96, 1)
		local stain = fbm(u, v, 4, 4, 4, 5)
		local scratch = step(0.93, 0.99, noise(u * 7 + fbm(u, v, 3, 3, 2, 8) * 2, v * 128, 7, 128, 9)) * step(0.5, 0.65, stain)
		return 0.6 + skin * 0.1 - scratch * 0.35, 0.97 - step(0.5, 0.8, stain) * 0.09 + scratch * 0.05, (stain - 0.5) * 0.05, 0.4 + stain * 0.22 + scratch * 0.25, 0
	end },
	plaster = { base = "Plaster", studs = 11, bump = 1.1, organic = true, at = function(u, v)
		local grain, big = fbm(u, v, 48, 48, 2, 2), fbm(u, v, 3, 3, 5, 12)
		local c = cracks(u, v, 4, 0.035, 30)
		return 0.5 + grain * 0.22 + big * 0.2 - c * 0.5, 0.98 - step(0.45, 0.8, big) * 0.14 - c * 0.35, (big - 0.45) * 0.1, 0.82 + grain * 0.12, 0
	end },
	concrete = { base = "Concrete", studs = 12, bump = 1.2, organic = true, at = function(u, v)
		local big, fine = fbm(u, v, 3, 3, 5, 3), fbm(u, v, 40, 40, 2, 14)
		local pore = worley(u, v, 26, 5)
		local hole = 1 - step(0.05, 0.17, pore)
		local c = cracks(u, v, 4, 0.045, 50)
		return 0.55 + big * 0.2 + fine * 0.1 - hole * 0.3 - c * 0.6, 0.98 - step(0.4, 0.75, big) * 0.17 - hole * 0.18 - c * 0.4, (big - 0.5) * 0.08, 0.74 + fine * 0.2, 0
	end },
	asphalt = { base = "Asphalt", studs = 10, bump = 1.5, organic = true, at = function(u, v)
		local a, b, who = worley(u, v, 44, 6)
		local big = fbm(u, v, 3, 3, 4, 17)
		local c = cracks(u, v, 3, 0.05, 70)
		return 0.35 + (1 - a) * 0.3 + who * 0.1 - c * 0.5, 0.9 + (who - 0.5) * 0.24 - step(0.5, 0.75, big) * 0.14 - c * 0.45, 0, 0.72 + step(0, 0.5, b - a) * 0.15 - step(0.55, 0.8, big) * 0.2, 0
	end },
	-- Скала: гребни, слои породы, глубокие трещины.
	rock = { base = "Rock", studs = 12, bump = 3, organic = true, at = function(u, v)
		local w = fbm(u, v, 3, 3, 3, 4)
		local ridge = 1 - abs(fbm(u + w * 0.12, v, 5, 5, 5, 24) * 2 - 1)
		local layer = sin((v * 7 + w * 2.4) * math.pi * 2) * 0.5 + 0.5
		local c = cracks(u, v, 5, 0.07, 90)
		local h = ridge * 0.55 + layer * 0.16 + fbm(u, v, 24, 24, 2, 33) * 0.2
		return h - c * 0.45, 0.72 + h * 0.34 - c * 0.35, (w - 0.5) * 0.16, 0.8 + (1 - h) * 0.16, 0
	end },
	-- Дерево: волокна вдоль V, сучки, трещинки.
	wood = { base = "Wood", studs = 7, bump = 1.3, organic = false, at = function(u, v)
		local a, _, who = worley(u, v, 3, 8)
		local knot = 1 - step(0.02, 0.3, a)
		local x = u + (fbm(u, v, 4, 2, 3, 15) - 0.5) * 0.09 + knot * 0.05 * (who - 0.5)
		local ring = sin((x * 14 + knot * 2.2) * math.pi * 2) * 0.5 + 0.5
		local fiber = noise(x * 90, v * 4, 90, 4, 19)
		local split = step(0.9, 0.97, noise(x * 30, v * 3, 30, 3, 27))
		return 0.55 + ring * 0.14 + fiber * 0.24 - split * 0.5 - knot * 0.12, 0.84 + ring * 0.1 + fiber * 0.12 - split * 0.3 - knot * 0.28, 0.02 + (ring - 0.5) * 0.05, 0.62 + fiber * 0.24, 0
	end },
	planks = { base = "WoodPlanks", studs = 9, bump = 2, organic = false, at = function(u, v)
		local row = floor(u * 5)
		local own = rnd(row, 0, 44)
		local edge = abs(u * 5 - row - 0.5) * 2
		local seam = step(0.93, 0.99, edge)
		local cut = step(0.988, 0.996, abs(((v + own) % 1) * 2 - 1))
		local x = u + (fbm(u, v, 5, 2, 3, 35) - 0.5) * 0.05
		local fiber = noise(x * 80, v * 4 + own * 4, 80, 4, 37)
		local gap = max(seam, cut)
		return 0.7 + fiber * 0.2 - gap * 0.7 - step(0.8, 1, edge) * 0.08, (0.8 + own * 0.2 + fiber * 0.1) * (1 - gap * 0.6), (own - 0.5) * 0.08, 0.6 + fiber * 0.25, 0
	end },
	-- Металл: шлифовка, царапины, в пятнах сырости ржавчина.
	metal = { base = "Metal", studs = 8, bump = 0.7, organic = true, at = function(u, v)
		local brush = noise(u * 5, v * 120, 5, 120, 11)
		local wet = fbm(u, v, 3, 3, 5, 46)
		local rust = step(0.6, 0.74, wet)
		local pit = fbm(u, v, 36, 36, 2, 48)
		return 0.6 + brush * 0.06 + rust * (pit * 0.4 - 0.1), 0.94 + brush * 0.06 - rust * (0.24 + pit * 0.2), rust * 0.3, 0.3 + brush * 0.14 + rust * 0.5, 0.9 * (1 - rust)
	end },
	-- Листва: мелкие листья внахлёст.
	foliage = { base = "LeafyGrass", studs = 7, bump = 3.4, organic = true, at = function(u, v)
		local a, b, who = worley(u + (fbm(u, v, 8, 8, 2, 52) - 0.5) * 0.05, v, 20, 51)
		local big = fbm(u, v, 4, 4, 3, 53)
		local leaf = step(0, 0.35, b - a)
		return leaf * (0.45 + who * 0.45) + (1 - a) * 0.1, 0.5 + leaf * 0.24 + who * 0.24 + (big - 0.5) * 0.3, (who - 0.5) * 0.14, 0.66 + who * 0.2, 0
	end },
	grass = { base = "Grass", studs = 9, bump = 2.6, organic = true, at = function(u, v)
		local bend = (fbm(u, v, 5, 5, 3, 61) - 0.5) * 0.12
		local one, two = noise((u + bend) * 70, (v + u) * 12, 70, 12, 62), noise((v + bend) * 64, (u - v) * 11, 64, 11, 63)
		local big = fbm(u, v, 3, 3, 4, 64)
		local h = max(one, two)
		return h, 0.56 + h * 0.36 + (big - 0.5) * 0.34, (big - 0.5) * 0.26, 0.8 + h * 0.1, 0
	end },
	-- Земля: комки, камешки, сырые места.
	soil = { base = "Ground", studs = 10, bump = 2.2, organic = true, at = function(u, v)
		local big, clod = fbm(u, v, 3, 3, 4, 71), fbm(u, v, 14, 14, 4, 72)
		local a, _, who = worley(u, v, 15, 73)
		local pebble = (1 - step(0.14, 0.26, a)) * step(0.62, 0.7, who)
		local damp = step(0.5, 0.72, big)
		return clod * 0.6 + pebble * 0.4, 0.72 + clod * 0.34 - damp * 0.22 + pebble * 0.16, (0.5 - big) * 0.1, 0.94 - damp * 0.34 - pebble * 0.2, 0
	end },
	sand = { base = "Sand", studs = 12, bump = 1.5, organic = true, at = function(u, v)
		local bend = fbm(u, v, 3, 3, 4, 81)
		local wave = sin((v * 9 + bend * 3.2) * math.pi * 2) * 0.5 + 0.5
		local grain = noise(u * 128, v * 128, 128, 128, 82)
		return wave * 0.5 * step(0.3, 0.6, bend) + grain * 0.18 + bend * 0.3, 0.9 + wave * 0.06 + grain * 0.07 - step(0.55, 0.8, bend) * 0.1, (bend - 0.5) * 0.06, 0.9, 0
	end },
	snow = { base = "Snow", studs = 14, bump = 1.3, organic = true, at = function(u, v)
		local soft, grain = fbm(u, v, 4, 4, 5, 86), noise(u * 110, v * 110, 110, 110, 87)
		return soft * 0.8 + grain * 0.12, 0.9 + soft * 0.1, (soft - 0.62) * 0.1, 0.62 + grain * 0.3, 0
	end },
	-- Булыжник и плитка: швы между камнями, у каждого камня свой тон.
	paving = { base = "Pavement", studs = 10, bump = 2.6, organic = false, at = function(u, v)
		local a, b, who = worley(u + (noise(u * 9, v * 9, 9, 9, 91) - 0.5) * 0.03, v, 8, 92)
		local stone = step(0.03, 0.16, b - a)
		local grain = fbm(u, v, 30, 30, 2, 93)
		return stone * (0.6 + (1 - a) * 0.2) + grain * 0.12, (0.74 + who * 0.24 + grain * 0.08) * (0.55 + stone * 0.45), (who - 0.5) * 0.08, 0.92 - stone * 0.24 + grain * 0.1, 0
	end },
	fabric = { base = "Fabric", studs = 4, bump = 1.1, organic = false, at = function(u, v)
		local x, y = u * 40, v * 40
		local over = (floor(x) + floor(y)) % 2
		local bow = if over == 0 then sin((x % 1) * math.pi) else sin((y % 1) * math.pi)
		local fold = fbm(u, v, 3, 3, 3, 96)
		return bow * 0.5 + fold * 0.4, 0.8 + bow * 0.14 + (fold - 0.5) * 0.2, 0, 0.94, 0
	end },
} :: { [string]: Kind }

local function byte(k: number): number
	return floor(min(max(k, 0), 1) * 255 + 0.5)
end

export type Maps = { size: number, color: buffer, normal: buffer, rough: buffer, metal: buffer? }
-- Считает карты материала. rest зовём после каждых rows строк: там клиент отдаёт кадр игре.
function PbrMaps.bake(name: string, size: number, wear: number, rest: (() -> ())?): Maps
	local kind = PbrMaps.kinds[name]
	local at, bytes = kind.at, size * size * 4
	local color, normal, rough, metal = buffer.create(bytes), buffer.create(bytes), buffer.create(bytes), buffer.create(bytes)
	local high = table.create(size * size, 0)
	local shiny = false
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local h, light, warm, r, m = at(x / size, y / size)
			high[y * size + x + 1] = h
			light = 1 - (1 - light) * wear
			warm *= wear
			local o = (y * size + x) * 4
			buffer.writeu32(color, o, byte(light * (1 + warm)) + byte(light * (1 + warm * 0.15)) * 256 + byte(light * (1 - warm)) * 65536 + 4278190080)
			local q = byte(r)
			buffer.writeu32(rough, o, q + q * 256 + q * 65536 + 4278190080)
			q = byte(m)
			shiny = shiny or q > 0
			buffer.writeu32(metal, o, q + q * 256 + q * 65536 + 4278190080)
		end
		if rest and y % 4 == 3 then
			rest()
		end
	end
	-- Нормаль: куда наклонена поверхность между соседними точками. Край берёт соседа с другой стороны, поэтому шва нет.
	local k = kind.bump * size / 128
	for y = 0, size - 1 do
		local up, down = (y - 1) % size * size, (y + 1) % size * size
		for x = 0, size - 1 do
			local dx = (high[y * size + (x + 1) % size + 1] - high[y * size + (x - 1) % size + 1]) * k
			local dy = (high[down + x + 1] - high[up + x + 1]) * k
			local m = 1 / sqrt(dx * dx + dy * dy + 1)
			buffer.writeu32(normal, (y * size + x) * 4, byte(0.5 - dx * m * 0.5) + byte(0.5 + dy * m * 0.5) * 256 + byte(0.5 + m * 0.5) * 65536 + 4278190080)
		end
		if rest and y % 16 == 15 then
			rest()
		end
	end
	return { size = size, color = color, normal = normal, rough = rough, metal = if shiny then metal else nil }
end

-- Грязь на земле карты одной картинкой (её кладёт GroundView.client.luau): тот же шум, но без повтора.
PbrMaps.fbm, PbrMaps.worley, PbrMaps.step, PbrMaps.cracks, PbrMaps.rnd = fbm, worley, step, cracks, rnd

return PbrMaps
