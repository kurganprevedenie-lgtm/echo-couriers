-- Посылки, открытки и чек на вид (klarik9107): упаковка по карте, хрупкие и большие, рисунок карты на открытке, печать чека.
-- Без Roblox API, тест tests/parcelshow.luau. Рисует src/client/ParcelLife.client.luau, упаковки в src/client/ParcelModels.luau.
local ParcelShow = {}

-- Упаковка каждой карты: коробка, лента, марка и рисунок коробки. Новой карте нужны своя строка и украшение в ParcelModels.
ParcelShow.maps = {
	dock = { box = { 236, 150, 70 }, ribbon = { 60, 80, 110 }, mark = { 110, 225, 255 }, kind = "crate" },
	moscow = { box = { 206, 160, 108 }, ribbon = { 226, 62, 62 }, mark = { 255, 250, 240 }, kind = "cross" },
	garden = { box = { 150, 206, 120 }, ribbon = { 255, 150, 195 }, mark = { 255, 236, 130 }, kind = "dots" },
	abyss = { box = { 60, 130, 160 }, ribbon = { 255, 190, 110 }, mark = { 150, 250, 230 }, kind = "crate" },
	village = { box = { 224, 186, 110 }, ribbon = { 206, 80, 60 }, mark = { 255, 246, 220 }, kind = "weave" },
	kitchen = { box = { 255, 176, 204 }, ribbon = { 255, 255, 255 }, mark = { 110, 205, 255 }, kind = "dots" },
	attic = { box = { 128, 92, 76 }, ribbon = { 232, 190, 96 }, mark = { 92, 184, 172 }, kind = "crate" },
	mine = { box = { 112, 104, 128 }, ribbon = { 255, 200, 80 }, mark = { 190, 130, 250 }, kind = "crate" },
	aul = { box = { 186, 62, 66 }, ribbon = { 250, 214, 120 }, mark = { 60, 130, 150 }, kind = "weave" },
	iceport = { box = { 170, 220, 246 }, ribbon = { 250, 252, 255 }, mark = { 255, 120, 90 }, kind = "cross" },
	volcano = { box = { 110, 168, 96 }, ribbon = { 255, 130, 60 }, mark = { 255, 224, 110 }, kind = "weave" },
	airport = { box = { 80, 140, 214 }, ribbon = { 250, 250, 255 }, mark = { 255, 170, 80 }, kind = "stripes" },
	lunapark = { box = { 124, 96, 206 }, ribbon = { 255, 214, 92 }, mark = { 255, 146, 196 }, kind = "stripes" },
} :: { [string]: { box: { number }, ribbon: { number }, mark: { number }, kind: string } }

-- Какая посылка в этой поездке: каждая четвёртая хрупкая, каждая четвёртая большая. Только вид, езду не меняет.
function ParcelShow.trait(leg: number): string
	return ({ [2] = "fragile", [3] = "big" } :: { [number]: string })[leg % 4] or "plain"
end

-- Хрупкая дрожит после удара. since: секунд после удара.
ParcelShow.RING = 0.9
function ParcelShow.shiver(since: number, calm: boolean): number
	if calm or since >= ParcelShow.RING then
		return 0
	end
	return math.sin(since * 46) * 0.16 * (1 - since / ParcelShow.RING)
end

-- Открытка. Блёстки разгораются, когда машина ближе NEAR. Ореол на земле ярче, когда темно. Прозрачность 0..1.
ParcelShow.NEAR = 22
function ParcelShow.glitter(gap: number): number
	return math.clamp((ParcelShow.NEAR - gap) / 12, 0, 1)
end
function ParcelShow.halo(dark: number, t: number): number
	return 0.93 - 0.4 * math.clamp(dark, 0, 1) - 0.05 * math.sin(t * 2)
end

-- Чек печатается: сколько букв строки видно. line: номер строки, len: длина, since: секунд с начала. -1: вся строка.
function ParcelShow.typed(line: number, len: number, since: number): number
	local n = math.floor((since - 0.3 - (line - 1) * 0.16) * 60)
	return if n >= len then -1 else math.max(n, 0)
end

-- Рисунок карты для открытки: клетки CELLS на CELLS, соседние в строке склеены. Каждый кусок {столбец, строка, длина}.
ParcelShow.CELLS = 24
function ParcelShow.sketch(map: any): { { number } }
	local n, size = ParcelShow.CELLS, map.size or 204
	local cell = size / n
	local on: { [number]: boolean } = {}
	local function at(i: number): number
		return (i + 0.5) * cell - size / 2
	end
	for _, w in map.walls or {} do
		for i = math.max((w.x - w.w / 2 + size / 2) // cell, 0), math.min((w.x + w.w / 2 + size / 2 - 0.01) // cell, n - 1) do
			for j = math.max((w.z - w.d / 2 + size / 2) // cell, 0), math.min((w.z + w.d / 2 + size / 2 - 0.01) // cell, n - 1) do
				on[j * n + i] = true
			end
		end
	end
	for j = 0, n - 1 do
		for i = 0, n - 1 do
			local x, z = at(i), at(j)
			if map.rim and math.abs(math.sqrt(x * x + z * z) - map.rim) < cell * 0.5 then
				on[j * n + i] = true
			end
			for _, c in map.curves or {} do
				local px, pz = x - c.x, z - c.z
				local a = (math.deg(math.atan2(pz, px)) - (c.from or 0)) % 360
				if math.abs(math.sqrt(px * px + pz * pz) - c.r) < c.t + cell * 0.3 and (not c.from or a <= c.to - c.from) then
					on[j * n + i] = true
				end
			end
		end
	end
	local runs = {}
	for j = 0, n - 1 do
		local run: { number }? = nil
		for i = 0, n - 1 do
			if not on[j * n + i] then
				run = nil
			elseif run then
				run[3] += 1
			else
				run = { i, j, 1 }
				table.insert(runs, run :: { number })
			end
		end
	end
	return runs
end

return ParcelShow
