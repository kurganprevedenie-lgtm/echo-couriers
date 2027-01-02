-- Где на карте стоят деревья, кусты, изгороди и камни из шаров и цилиндров (klarik9107). По ним NatureView ставит настоящие из Flora.
-- Здесь же: какая порода где растёт, где и какая трава, как дует ветер. Без Roblox API, тест tests/grove.luau.
local Grove = {}

-- shape: round шар, pole столбик стоймя, box брусок, leafy: листва или трава по материалу или цвету, rock: камень.
export type Item = { x: number, y: number, z: number, w: number, h: number, d: number, yaw: number, shape: string, leafy: boolean, rock: boolean, wood: boolean, r: number, g: number, b: number, name: string, ref: any }
export type Plant = { kind: string, species: string, seed: number, x: number, y: number, z: number, high: number, wide: number, deep: number, yaw: number, r: number, g: number, b: number, hide: { any } }

-- Породы каждой карты. Повтор в списке: встречается чаще.
Grove.species = {
	garden = { "oak", "maple", "birch", "maple", "apple", "oak", "apple" },
	village = { "apple", "oak", "maple" },
	aul = { "apple", "oak" },
	airport = { "maple", "birch", "oak", "young" },
	iceport = { "snowy" },
	volcano = { "palm" },
} :: { [string]: { string } }

-- Число от 0 до 1 для места: рядом стоящие деревья разные, но каждый запуск те же.
function Grove.hash(x: number, z: number, n: number): number
	local v = math.sin(x * 12.9898 + z * 78.233 + n * 37.719) * 43758.5453
	return v - math.floor(v)
end
local hash = Grove.hash

-- Собирает из деталей растения. Каждая деталь попадает только в одно.
function Grove.sort(map: string, items: { Item }): { Plant }
	local out: { Plant } = {}
	local taken: { [Item]: boolean } = {}
	local crowns, poles = {}, {}
	for _, i in items do
		if i.shape == "round" and i.leafy and math.min(i.w, i.d) >= 1.3 then
			table.insert(crowns, i)
		elseif i.wood and i.h >= 2.4 and math.max(i.w, i.d) <= 4 and i.h > i.w * 1.1 then
			table.insert(poles, i)
		end
	end
	local function plant(kind, species, x, y, z, high, wide, deep, yaw, c: Item, hide): Plant
		local p = { kind = kind, species = species, seed = math.floor(hash(x, z, 3) * 3) + 1, x = x, y = y, z = z, high = high, wide = wide, deep = deep, yaw = yaw, r = c.r, g = c.g, b = c.b, hide = hide }
		table.insert(out, p)
		return p
	end
	-- Пальмы: над верхушкой наклонного ствола длинные плоские листья.
	local leaves = {}
	for _, i in items do
		if i.shape == "round" and i.leafy and i.d > 5 and i.h < 1 and i.w < 3 then
			table.insert(leaves, i)
		end
	end
	if #leaves >= 5 then
		table.sort(poles, function(a, b) return a.y > b.y end)
		for _, top in poles do
			if taken[top] then continue end
			local hide, c = { top.ref }, nil
			for _, l in leaves do
				if not taken[l] and (l.x - top.x) ^ 2 + (l.z - top.z) ^ 2 < 36 and math.abs(l.y - (top.y + top.h / 2)) < 4 then
					taken[l], c = true, l
					table.insert(hide, l.ref)
				end
			end
			if c then
				taken[top] = true
				local foot = top
				for _, p in poles do
					if not taken[p] and (p.x - top.x) ^ 2 + (p.z - top.z) ^ 2 < 12 then
						taken[p] = true
						table.insert(hide, p.ref)
						if p.y < foot.y then foot = p end
					end
				end
				for _, i in items do -- кокосы
					if not taken[i] and i.shape == "round" and i.w < 1.6 and i.h < 1.6 and (i.x - top.x) ^ 2 + (i.z - top.z) ^ 2 < 9 and math.abs(i.y - top.y - top.h / 2) < 2.5 then
						taken[i] = true
						table.insert(hide, i.ref)
					end
				end
				local high = top.y + top.h / 2 - (foot.y - foot.h / 2)
				plant("tree", "palm", foot.x, foot.y - foot.h / 2, foot.z, high * 1.16, 12.5, 12.5, math.atan2(-(top.z - foot.z), top.x - foot.x), c, hide)
			end
		end
	end
	-- Деревья: столбик и шары листвы над ним. У ёлки ярусы стоят друг на друге: идём снизу вверх.
	table.sort(crowns, function(a, b) return a.y < b.y end)
	for _, pole in poles do
		if taken[pole] then continue end
		local top = pole.y + pole.h / 2
		local mine: { Item } = {}
		local reach = top
		for _, c in crowns do
			if not taken[c] then
				local d = math.sqrt((c.x - pole.x) ^ 2 + (c.z - pole.z) ^ 2)
				if d < c.w * 0.75 and c.y > pole.y and (c.y - c.h / 2 < top + 1.5 or d < 0.5 and c.y - c.h / 2 < reach) then
					table.insert(mine, c)
					reach = math.max(reach, c.y + c.h / 2)
				end
			end
		end
		if #mine > 0 then
			local hide, main, high, wide, needle = { pole.ref }, mine[1], 0, 0, false
			for _, c in mine do
				taken[c] = true
				table.insert(hide, c.ref)
				if c.w * c.h > main.w * main.h then main = c end
				high = math.max(high, c.y + c.h / 2)
				wide = math.max(wide, math.sqrt((c.x - pole.x) ^ 2 + (c.z - pole.z) ^ 2) + c.w / 2)
				needle = needle or string.find(c.name, "Хвойная", 1, true) ~= nil
			end
			taken[pole] = true
			local birch = false
			for _, i in items do
				if i.name == "Береста" and not taken[i] and (i.x - pole.x) ^ 2 + (i.z - pole.z) ^ 2 < 1 then
					taken[i], birch = true, true
					table.insert(hide, i.ref)
				end
			end
			local list = Grove.species[map] or { "oak", "maple" }
			local species = list[math.floor(hash(pole.x, pole.z, 1) * #list) + 1]
			if needle then
				species = if hash(pole.x, pole.z, 2) < 0.5 then "pine" else "spruce"
			elseif birch then
				species = "birch"
			elseif main.r > main.g then -- цветущее дерево: вишня
				species = "apple"
			end
			if high < 7.5 and (species == "oak" or species == "willow") then
				species = "apple" -- в кадке и на клумбе деревце поменьше
			end
			local foot = pole.y - pole.h / 2
			plant("tree", species, pole.x, foot, pole.z, high - foot, wide * 2, wide * 2, hash(pole.x, pole.z, 4) * 6.28, main, hide)
		end
	end
	-- Остальная листва: изгороди брусками, шары это кусты.
	for _, i in items do
		if not taken[i] and i.leafy then
			if i.shape == "box" and i.h > 1.4 and i.h < 4 and math.max(i.w, i.d) < 8 and math.min(i.w, i.d) > 1.5 then
				taken[i] = true
				plant("hedge", "hedge", i.x, i.y, i.z, i.h, i.w, i.d, i.yaw, i, {})
			elseif i.shape == "round" and math.min(i.w, i.d) >= 1.3 and i.h > i.w * 0.45 and (map ~= "airport" or i.y < 4) then -- в аэропорту высоко только эмблемы на крышах
				taken[i] = true
				plant("bush", "bush", i.x, i.y - i.h / 2, i.z, i.h, i.w, i.d, hash(i.x, i.z, 4) * 6.28, i, { i.ref })
			end
		elseif not taken[i] and map == "garden" and i.shape == "round" and not i.rock and i.y > 1.2 and i.w > 0.66 and i.w < 1.1 and math.abs(i.w - i.h) < 0.01 and math.max(i.r, i.g, i.b) - math.min(i.r, i.g, i.b) > 0.1 then
			taken[i] = true -- цветы изгороди
			plant("blossom", "blossom", i.x, i.y, i.z, i.h, i.w, i.d, 0, i, { i.ref })
		elseif not taken[i] and map == "garden" and i.shape == "round" and math.abs(i.w - 0.9) < 0.01 and math.abs(i.h - 0.6) < 0.01 and i.y < 2 then
			taken[i] = true
			plant("lily", "lily", i.x, i.y - 0.25, i.z, i.h, i.w, i.d, hash(i.x, i.z, 4) * 6.28, i, { i.ref })
		elseif not taken[i] and map == "garden" and i.shape == "pole" and i.h < 0.2 and math.abs(i.w - 2.1) < 0.01 then
			taken[i] = true
			plant("pad", "pad", i.x, i.y + 0.1, i.z, i.h, i.w, i.d, hash(i.x, i.z, 4) * 6.28, i, { i.ref })
		elseif not taken[i] and i.rock and i.shape == "round" and math.max(i.w, i.h, i.d) >= 0.9 then
			taken[i] = true
			plant("rock", "rock", i.x, i.y, i.z, i.h, i.w, i.d, hash(i.x, i.z, 4) * 6.28, i, { i.ref })
		end
	end
	return out
end

-- Трава -----------------------------------------------------------------------------------
-- Плоские детали у земли раскладываем по клеткам: сверху трава, дорога или предмет.
Grove.STEP = 2
export type Field = { n: number, half: number, top: { number }, green: { boolean }, shut: { number } }
function Grove.field(half: number): Field
	local n = math.floor(half * 2 / Grove.STEP) + 1
	return { n = n, half = half, top = table.create(n * n, -99), green = table.create(n * n, false), shut = table.create(n * n, -99) }
end
-- Кладёт деталь. cos, sin: поворот. round: круглая. low, high: низ и верх.
function Grove.lay(f: Field, x: number, z: number, w: number, d: number, yaw: number, round: boolean, low: number, high: number, green: boolean)
	if high < -3 or low > 3 then return end
	local S, n, c, s = Grove.STEP, f.n, math.cos(yaw), math.sin(yaw)
	local rx, rz = math.abs(c) * w / 2 + math.abs(s) * d / 2, math.abs(s) * w / 2 + math.abs(c) * d / 2
	local flat = high < 1.2 and math.min(w, d) > 2.5
	for i = math.max(math.ceil((x - rx + f.half) / S), 0), math.min(math.floor((x + rx + f.half) / S), n - 1) do
		for j = math.max(math.ceil((z - rz + f.half) / S), 0), math.min(math.floor((z + rz + f.half) / S), n - 1) do
			local dx, dz = i * S - f.half - x, j * S - f.half - z
			local u, v = dx * c - dz * s, dx * s + dz * c
			local inside = if round then (u / w) ^ 2 + (v / d) ^ 2 <= 0.25 else math.abs(u) <= w / 2 and math.abs(v) <= d / 2
			if inside then
				local at = i * n + j + 1
				if flat then
					if high > f.top[at] then
						f.top[at], f.green[at] = high, green
					end
				else
					f.shut[at] = math.max(f.shut[at], high)
				end
			end
		end
	end
end

export type Tuft = { kind: string, seed: number, x: number, y: number, z: number, yaw: number, size: number, high: number, tint: number, bloom: number }
Grove.PATCH = 5 -- сторона участка травы
-- gap(x, z): сколько до ближайшей стены (меньше нуля: за ней). Трава только там, где сверху травяная земля.
-- На проезжей траве редкая и низкая, у стен и за ними густая и высокая, полянами.
function Grove.meadow(f: Field, map: string, gap: (number, number) -> number, noise: (number, number, number) -> number, rest: (() -> ())?): { Tuft }
	local out = {}
	local P, S = Grove.PATCH, Grove.STEP
	local count = math.floor(f.half * 2 / P)
	local function at(x: number, z: number): (boolean, number)
		local i, j = math.floor((x + f.half) / S + 0.5), math.floor((z + f.half) / S + 0.5)
		if i < 0 or j < 0 or i >= f.n or j >= f.n then
			return false, 0
		end
		local k = i * f.n + j + 1
		return f.green[k] and f.shut[k] < f.top[k] + 0.25, f.top[k]
	end
	for a = 0, count - 1 do
		for b = 0, count - 1 do
			local x = (a + 0.5 + (hash(a, b, 1) - 0.5) * 0.55) * P - f.half
			local z = (b + 0.5 + (hash(a, b, 2) - 0.5) * 0.55) * P - f.half
			local ok, y = at(x, z)
			if not ok then continue end
			local free = 0
			for q = 0, 3 do
				local good, yy = at(x + math.cos(q * 1.571 + 0.78) * P * 0.42, z + math.sin(q * 1.571 + 0.78) * P * 0.42)
				free += if good and math.abs(yy - y) < 0.15 then 1 else 0
			end
			local g = gap(x, z)
			local patchy = noise(x * 0.045, z * 0.045, 3.3)
			local wet = noise(x * 0.02, z * 0.02, 9.1)
			local luck = hash(a, b, 5)
			local road = g > 1.6
			if road and (luck > 0.34 + patchy * 0.5 or free < 4) then continue end
			if not road and (luck > 0.9 + patchy * 0.5 or free < 2) then continue end -- проплешины
			local dry = map == "aul" or map == "airport" and wet > 0.1
			local kind = if road then "lawn" elseif dry and luck < 0.55 then "dry" elseif patchy > -0.05 then "meadow" else "lawn"
			local size = if free < 4 then 0.55 else 0.9 + hash(a, b, 6) * 0.25
			table.insert(out, { kind = kind, seed = math.floor(hash(a, b, 7) * 2) + 1, x = x, y = y, z = z, yaw = hash(a, b, 8) * 6.28, size = size,
				high = if road then 0.55 else 0.75 + patchy * 0.7 + hash(a, b, 9) * 0.3, tint = patchy, bloom = if not road and hash(a, b, 10) < 0.24 then math.floor(hash(a, b, 11) * 3) + 1 elseif g < -1 and hash(a, b, 10) > 0.9 then 4 else 0 })
		end
		if rest then rest() end
	end
	return out
end

-- Камыш у воды: пучки по берегам, с просветами. Списки: вода из Waters.of.
function Grove.reeds(map: string, waters: { any }): { Tuft }
	local out = {}
	if map ~= "garden" and map ~= "village" and map ~= "aul" then
		return out
	end
	local function open(x: number, z: number, own: any): boolean -- уже не край: соседний кусок реки шире
		for _, b in waters do
			if b ~= own and not b.round and math.abs(x - b.x) < b.w / 2 - 2 and math.abs(z - b.z) < b.d / 2 + 0.2 then
				return true
			end
		end
		return false
	end
	local function add(x: number, z: number, y: number, own: any)
		if hash(x, z, 21) < 0.42 and not open(x, z, own) then
			table.insert(out, { kind = "reed", seed = 1, x = x, y = y, z = z, yaw = hash(x, z, 22) * 6.28, size = 0.24 + hash(x, z, 23) * 0.12, high = 0.62 + hash(x, z, 24) * 0.35, tint = hash(x, z, 25) - 0.5, bloom = 0 })
		end
	end
	for _, b in waters do
		if b.kind ~= "water" then continue end
		if b.round then
			for k = 0, 11 do
				local a = k / 12 * 6.28
				add(b.x + math.cos(a) * (b.w / 2 - 0.9), b.z + math.sin(a) * (b.w / 2 - 0.9), b.y - 0.35, b)
			end
		else
			-- Реки текут вдоль z и сложены из полосок поперёк течения: берега слева и справа.
			local steps = math.max(math.floor(b.d / 3.2), 1)
			for k = 1, steps do
				for side = -1, 1, 2 do
					add(b.x + side * (b.w / 2 - 0.9), b.z + ((k - 0.5) / steps - 0.5) * b.d, b.y - 0.3, b)
				end
			end
		end
	end
	return out
end
-- Опавший лист: t секунд с отрыва, n номер. Сдвиг в сторону ветра, высота, поворот. Качается, как лодочка, внизу лежит.
function Grove.fall(t: number, n: number, high: number, push: number): (number, number, number, number)
	local land = high / 1.7
	local k = math.min(t, land)
	local swing = math.sin(k * 2.4 + n)
	return k * push * 2.2 + swing * 0.7, math.max(high - k * 1.7 - math.abs(swing) * 0.25, 0.12), if t < land then swing * 0.9 else 0.08, k * (1.1 + n % 3 * 0.4) + n
end

-- Ветер --------------------------------------------------------------------------------------
-- Один на всю игру: направление медленно гуляет, порывы бегут по карте волной, между ними затишье.
function Grove.wind(t: number): (number, number, number)
	local a = 0.7 + math.sin(t * 0.021) * 0.6 + math.sin(t * 0.0083 + 2) * 0.5
	local calm = math.clamp(0.55 + math.sin(t * 0.047) * 0.5 + math.sin(t * 0.113 + 1) * 0.25, 0.12, 1)
	return math.cos(a), math.sin(a), calm
end
-- Насколько сейчас гнёт в этой точке: 0 стоит, 1 сильный порыв. wx, wz, calm: из Grove.wind.
function Grove.gust(t: number, x: number, z: number, wx: number, wz: number, calm: number): number
	local along, across = x * wx + z * wz, -x * wz + z * wx
	local front = math.sin(along * 0.055 - t * 1.1 + math.sin(across * 0.04) * 1.4)
	local small = math.sin(along * 0.19 - t * 2.3 + across * 0.09)
	return calm * math.clamp(0.42 + front * 0.4 + small * 0.16, 0, 1)
end

return Grove
