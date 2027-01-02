--!native
--!optimize 2
-- Износ земли (klarik9107): грязь и сырость у стен, пятна, потёртости и трещины, и где лежат травинки и камешки.
-- Без Roblox API, тест tests/ground.luau. Картинку кладёт src/client/GroundView.client.luau, мелочи LitterView.client.luau.
local Level = require("./Level")
local Config = require("./EnvironmentConfig")
local P = require("./PbrMaps")

-- dirt: цвет грязи, alpha: насколько она видна, pale: цвет вытертых мест, crack: есть ли трещины.
-- litter: что валяется, {вид, цвет}. Виды: tuft травинки, stone камешек, leaf лист, twig веточка, clump сугробик.
export type Look = { dirt: { number }, alpha: number, pale: { number }, crack: number, litter: { { any } } }
local Ground = { GRID = 2, PAD = 16 }
Ground.maps = {
	dock = { dirt = { 14, 18, 36 }, alpha = 0.5, pale = { 120, 140, 190 }, crack = 0.5, litter = { { "stone", 92, 104, 140 }, { "stone", 60, 68, 100 } } },
	moscow = { dirt = { 52, 44, 42 }, alpha = 0.4, pale = { 226, 214, 200 }, crack = 0.4, litter = { { "leaf", 206, 140, 60 }, { "stone", 150, 146, 142 }, { "leaf", 190, 90, 60 }, { "tuft", 110, 150, 80 } } },
	garden = { dirt = { 74, 56, 34 }, alpha = 0.42, pale = { 250, 236, 196 }, crack = 0, litter = { { "tuft", 92, 160, 70 }, { "stone", 176, 168, 156 }, { "leaf", 150, 176, 74 }, { "tuft", 124, 180, 80 }, { "twig", 120, 88, 58 } } },
	abyss = { dirt = { 10, 24, 34 }, alpha = 0.45, pale = { 110, 170, 180 }, crack = 0.4, litter = { { "tuft", 40, 130, 120 }, { "stone", 70, 110, 124 }, { "stone", 96, 140, 146 } } },
	village = { dirt = { 70, 50, 30 }, alpha = 0.42, pale = { 196, 176, 120 }, crack = 0, litter = { { "tuft", 110, 156, 66 }, { "stone", 146, 140, 128 }, { "twig", 118, 84, 52 }, { "leaf", 196, 150, 62 }, { "tuft", 150, 168, 78 } } },
	kitchen = { dirt = { 70, 46, 34 }, alpha = 0.26, pale = { 255, 246, 226 }, crack = 0.15, litter = { { "stone", 214, 168, 104 }, { "stone", 196, 142, 82 } } },
	attic = { dirt = { 34, 24, 30 }, alpha = 0.42, pale = { 190, 170, 160 }, crack = 0.25, litter = { { "twig", 128, 98, 78 }, { "stone", 120, 104, 108 } } },
	mine = { dirt = { 14, 12, 24 }, alpha = 0.5, pale = { 110, 104, 140 }, crack = 0.6, litter = { { "stone", 74, 72, 100 }, { "stone", 96, 88, 124 }, { "stone", 54, 52, 74 } } },
	aul = { dirt = { 66, 52, 38 }, alpha = 0.4, pale = { 220, 204, 168 }, crack = 0.2, litter = { { "stone", 150, 144, 144 }, { "tuft", 126, 160, 82 }, { "stone", 120, 112, 114 }, { "twig", 120, 90, 62 } } },
	iceport = { dirt = { 70, 84, 120 }, alpha = 0.34, pale = { 250, 252, 255 }, crack = 0.35, litter = { { "clump", 226, 236, 250 }, { "clump", 206, 222, 246 }, { "stone", 120, 132, 164 } } },
	volcano = { dirt = { 74, 50, 36 }, alpha = 0.4, pale = { 250, 232, 190 }, crack = 0.15, litter = { { "stone", 96, 82, 90 }, { "tuft", 84, 150, 78 }, { "leaf", 120, 150, 70 }, { "stone", 236, 214, 176 } } },
	airport = { dirt = { 42, 44, 54 }, alpha = 0.36, pale = { 226, 232, 240 }, crack = 0.34, litter = { { "tuft", 110, 170, 96 }, { "stone", 140, 148, 160 } } },
	lunapark = { dirt = { 46, 36, 74 }, alpha = 0.4, pale = { 220, 210, 246 }, crack = 0.2, litter = { { "stone", 150, 142, 184 }, { "stone", 112, 102, 148 } } },
} :: { [string]: Look }

-- Сколько studs от каждой точки дороги до ближайшей стены. Внутри стены: минус.
export type Field = { n: number, half: number, gap: { number } }
function Ground.field(rest: (() -> ())?): Field
	local G = Ground.GRID
	local half = Level.size / 2 + Ground.PAD
	local n = math.floor(half * 2 / G) + 1
	local solid, gap, deep = table.create(n * n, false), table.create(n * n, 99), table.create(n * n, 99)
	for i = 0, n - 1 do
		for j = 0, n - 1 do
			local at = i * n + j + 1
			if Level.blocked(i * G - half, j * G - half, 0.3) then
				solid[at], gap[at] = true, 0
			else
				deep[at] = 0
			end
		end
		if rest and i % 4 == 3 then
			rest()
		end
	end
	for _, map in { gap, deep } do -- расстояние растекается за два прохода
		for pass = 1, 2 do
			local d = if pass == 1 then -1 else 1
			for a = 0, n - 1 do
				local i = if pass == 1 then a else n - 1 - a
				for b = 0, n - 1 do
					local j = if pass == 1 then b else n - 1 - b
					local at = i * n + j + 1
					local best = map[at]
					if i + d >= 0 and i + d < n then
						best = math.min(best, map[at + d * n] + G)
						if j > 0 then best = math.min(best, map[at + d * n - 1] + G * 1.414) end
						if j < n - 1 then best = math.min(best, map[at + d * n + 1] + G * 1.414) end
					end
					if j + d >= 0 and j + d < n then best = math.min(best, map[at + d] + G) end
					map[at] = best
				end
			end
		end
	end
	for at, inside in solid do
		if inside then
			gap[at] = -deep[at]
		end
	end
	return { n = n, half = half, gap = gap }
end

-- Расстояние до стены в любой точке, без ступенек.
function Ground.gap(f: Field, x: number, z: number): number
	local u, v = math.clamp((x + f.half) / Ground.GRID, 0, f.n - 1.001), math.clamp((z + f.half) / Ground.GRID, 0, f.n - 1.001)
	local i, j = math.floor(u), math.floor(v)
	local a, b = u - i, v - j
	local at = i * f.n + j + 1
	local g = f.gap
	return (g[at] * (1 - a) + g[at + f.n] * a) * (1 - b) + (g[at + 1] * (1 - a) + g[at + f.n + 1] * a) * b
end

-- Картинка износа всей карты: строка это z, столбец это x.
function Ground.paint(f: Field, size: number, wear: number, rest: (() -> ())?): buffer
	local look = Ground.maps[Level.id]
	local out = buffer.create(size * size * 4)
	local wide = f.half * 2
	local dirt, pale = look.dirt, look.pale
	local dr, dg, db, pr, pg, pb = dirt[1], dirt[2], dirt[3], pale[1], pale[2], pale[3]
	local cells = math.round(wide / 34)
	for y = 0, size - 1 do
		local v = (y + 0.5) / size
		for x = 0, size - 1 do
			local u = (x + 0.5) / size
			local gap = Ground.gap(f, u * wide - f.half, v * wide - f.half)
			if gap < -2.5 then
				continue -- под домом
			end
			local big = P.fbm(u, v, cells, cells, 4, 3)
			local fine = P.fbm(u, v, cells * 9, cells * 9, 2, 9)
			-- У стен грязь копится неровной полосой: там и тень, и сырость, и никто не ходит.
			local near = (1 - P.step(0, 3 + big * 5, gap)) * (0.55 + fine * 0.6)
			local stain = P.step(0.52, 0.74, big) * (0.3 + fine * 0.5)
			local a = (near + stain * 0.55) * look.alpha
			if look.crack > 0 then
				a = math.max(a, P.cracks(u, v, cells, 0.02, 5) * look.crack)
			end
			local rub = P.step(0.56, 0.78, 1 - big) * (0.4 + fine * 0.6) * P.step(3, 9, gap) * 0.3 -- посередине дороги вытерто
			a *= wear
			rub *= wear
			local o = (y * size + x) * 4
			if a >= rub then
				buffer.writeu32(out, o, dr + dg * 256 + db * 65536 + math.floor(math.clamp(a, 0, 0.8) * 255) * 16777216)
			else
				buffer.writeu32(out, o, pr + pg * 256 + pb * 65536 + math.floor(math.clamp(rub, 0, 0.5) * 255) * 16777216)
			end
		end
		if rest then
			rest()
		end
	end
	return out
end

export type Bit = { x: number, z: number, kind: string, r: number, g: number, b: number, size: number, yaw: number }
-- Мелочи у стен: растут и копятся там, где никто не ездит. Середина дороги чистая.
function Ground.litter(f: Field): { Bit }
	local look = Ground.maps[Level.id]
	local list, step = {}, 1.7
	local rnd = P.rnd
	local count = math.floor(f.half * 2 / step)
	for i = 0, count do
		for j = 0, count do
			local a, b, c = rnd(i, j, Config.Seed), rnd(i, j, Config.Seed + 1), rnd(i, j, Config.Seed + 2)
			local x, z = (i + a) * step - f.half, (j + b) * step - f.half
			local gap = Ground.gap(f, x, z)
			if gap < 0.9 or gap > 3.4 then
				continue
			end
			local patch = P.fbm(i / count, j / count, 9, 9, 2, Config.Seed + 5) -- кучками, а не ровным слоем
			if c < (patch - 0.4) * 1.5 * Config.Density * (1 - (gap - 0.9) / 3) then
				local what = look.litter[math.floor(rnd(i, j, Config.Seed + 3) * patch * 1.9 * #look.litter) % #look.litter + 1]
				local tone = 0.84 + rnd(i, j, Config.Seed + 4) * 0.3
				table.insert(list, { x = x, z = z, kind = what[1], r = math.min(what[2] * tone, 255), g = math.min(what[3] * tone, 255), b = math.min(what[4] * tone, 255), size = 0.65 + rnd(i, j, Config.Seed + 6) * 0.7, yaw = a * 6.28 })
			end
		end
	end
	return list
end

return Ground
