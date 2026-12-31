-- Гонка на вид (klarik9107): где ворота, лента, трибуны и флажки, кто кого обогнал, как стоит пьедестал. Без Roblox API, тест tests/raceshow.luau.
-- Правила гонки в RaceRules.luau, рисует src/client/RaceLife.client.luau. Езду не меняет, ничего твёрдого.
local Items = require("./Items")
local Level = require("./Level") :: any
local RaceShow = {}

-- Цвета ворот и что стоит на них сверху. Новой карте нужна своя строка.
RaceShow.maps = {
	dock = { a = { 255, 154, 53 }, b = { 90, 220, 255 }, top = "gear" }, moscow = { a = { 214, 60, 60 }, b = { 255, 212, 96 }, top = "star" },
	garden = { a = { 86, 168, 92 }, b = { 255, 150, 195 }, top = "flower" }, abyss = { a = { 60, 190, 190 }, b = { 255, 170, 150 }, top = "bubble" },
	village = { a = { 196, 90, 60 }, b = { 255, 212, 96 }, top = "flower" }, kitchen = { a = { 230, 160, 96 }, b = { 255, 150, 190 }, top = "bubble" },
	attic = { a = { 150, 104, 66 }, b = { 90, 180, 170 }, top = "gear" }, mine = { a = { 120, 90, 160 }, b = { 110, 230, 170 }, top = "gem" },
	aul = { a = { 190, 150, 110 }, b = { 40, 140, 140 }, top = "star" }, iceport = { a = { 110, 190, 240 }, b = { 250, 252, 255 }, top = "gem" },
	volcano = { a = { 230, 90, 50 }, b = { 60, 170, 120 }, top = "flower" }, airport = { a = { 70, 140, 220 }, b = { 250, 252, 255 }, top = "star" },
	lunapark = { a = { 224, 84, 120 }, b = { 255, 220, 120 }, top = "star" },
} :: { [string]: { a: { number }, b: { number }, top: string } }

export type Place = { x: number, z: number, yaw: number, wide: number }
export type Turn = { x: number, z: number, yaw: number }

local function ahead(x: number, z: number, yaw: number, far: number, side: number): (number, number)
	return x - math.sin(yaw) * far + math.cos(yaw) * side, z - math.cos(yaw) * far - math.sin(yaw) * side
end

-- Насколько широко можно расставить столбы, чтобы они не вросли в стены.
local function wide(x: number, z: number, yaw: number): number
	for w = 7, 3.5, -0.5 do
		local ax, az = ahead(x, z, yaw, 0, -w)
		local bx, bz = ahead(x, z, yaw, 0, w)
		if not Level.blocked(ax, az, 0.6) and not Level.blocked(bx, bz, 0.6) then
			return w
		end
	end
	return 3.5
end

-- Ворота перед стартом первой поездки.
function RaceShow.gate(): Place
	local r = Level.routes[1]
	local x, z = ahead(r.sx, r.sz, r.yaw, 9, 0)
	if Level.blocked(x, z, 2) then
		x, z = ahead(r.sx, r.sz, r.yaw, 4, 0)
	end
	return { x = x, z = z, yaw = r.yaw, wide = wide(x, z, r.yaw) }
end

function RaceShow.path(index: number): { { number } }
	local r = Level.routes[index]
	local list = Items.path(r.sx, r.sz, r.cx, r.cz)
	for _, p in Items.path(r.cx, r.cz, r.gx, r.gz) do
		table.insert(list, p)
	end
	return list
end

local function heading(path: { { number } }, i: number, span: number): number
	local a, b = path[math.max(i - span, 1)], path[math.min(i + span, #path)]
	return math.atan2(-(b[1] - a[1]), -(b[2] - a[2]))
end

-- Лента перед последней дверью, поперёк дороги.
function RaceShow.tape(): Place
	local r = Level.routes[#Level.routes]
	local path = RaceShow.path(#Level.routes)
	local at = #path
	while at > 3 and (path[at][1] - r.gx) ^ 2 + (path[at][2] - r.gz) ^ 2 < 49 do
		at -= 1
	end
	local yaw = heading(path, at, 2)
	return { x = path[at][1], z = path[at][2], yaw = yaw, wide = wide(path[at][1], path[at][2], yaw) }
end

-- Флажки с наружной стороны крутых поворотов этой поездки.
function RaceShow.turns(index: number): { Turn }
	local path, list = RaceShow.path(index), {}
	for i = 6, #path - 5 do
		local before, after = heading(path, i - 3, 2), heading(path, i + 3, 2)
		local bend = (after - before + math.pi) % (2 * math.pi) - math.pi
		if math.abs(bend) > 0.65 and #list < 10 then
			local out = if bend > 0 then 1 else -1 -- поворот влево: флажок справа
			for _, far in { 5.5, 4.5, 3.6 } do
				local x, z = ahead(path[i][1], path[i][2], (before + after) / 2, 0, out * far)
				if math.abs(after - before) > math.pi then
					x, z = 2 * path[i][1] - x, 2 * path[i][2] - z -- середина углов попала на другую сторону круга
				end
				local near = false
				for _, t in list do
					near = near or (t.x - x) ^ 2 + (t.z - z) ^ 2 < 13 * 13
				end
				for _, p in path do -- вторая половина пути может идти тут же
					near = near or (p[1] - x) ^ 2 + (p[2] - z) ^ 2 < 6.5
				end
				if not near and not Level.blocked(x, z, 0.8) then
					table.insert(list, { x = x, z = z, yaw = after })
					break
				end
			end
		end
	end
	return list
end

-- Трибуны: свободные места в стороне от дороги старта и финиша. Зритель смотрит на свою точку.
function RaceShow.stands(): { Turn }
	local list = {}
	local first, last = Level.routes[1], Level.routes[#Level.routes]
	local ways = RaceShow.path(1)
	for _, p in RaceShow.path(#Level.routes) do
		table.insert(ways, p)
	end
	for _, c in { { first.sx, first.sz }, { last.gx, last.gz } } do
		local count = 0
		for ring = 8, 26, 3 do
			for n = 0, 11 do
				local a = n * math.pi / 6 + ring
				local x, z = c[1] + math.cos(a) * ring, c[2] + math.sin(a) * ring
				local ok = count < 5 and math.max(math.abs(x), math.abs(z)) < Level.size / 2 - 3 and not Level.blocked(x, z, 1.4) and not Level.floating(x, z)
				for _, p in ways do
					ok = ok and (p[1] - x) ^ 2 + (p[2] - z) ^ 2 > 25
				end
				for _, r in Level.routes do
					ok = ok and (r.sx - x) ^ 2 + (r.sz - z) ^ 2 > 36 and (r.gx - x) ^ 2 + (r.gz - z) ^ 2 > 36
				end
				for _, s in list do
					ok = ok and (s.x - x) ^ 2 + (s.z - z) ^ 2 > 16
				end
				if ok then
					count += 1
					table.insert(list, { x = x, z = z, yaw = math.atan2(-(c[1] - x), -(c[2] - z)) })
				end
			end
		end
	end
	return list
end

-- Обгон: соперник был впереди рядом с машиной, а стал позади (1) или наоборот (-1). was: что вернули в прошлый раз вторым числом.
function RaceShow.pass(was: number, dx: number, dz: number, yaw: number): (number, number)
	local along = -dx * math.sin(yaw) - dz * math.cos(yaw)
	local aside = math.abs(dx * math.cos(yaw) - dz * math.sin(yaw))
	if aside > 9 or math.abs(along) > 14 then
		return 0, 0 -- далеко: начинаем следить заново
	end
	local now = if along > 1.2 then 1 elseif along < -1.2 then -1 else was
	return if was ~= 0 and now ~= was then -now else 0, now
end

-- Камера видит примерно столько studs вокруг машины. Дальше соперника показывает стрелка.
function RaceShow.outside(dx: number, dz: number): boolean
	return math.abs(dx) > 42 or dz < -44 or dz > 24
end

-- Места на пьедестале: сдвиг вбок и высота ступени.
RaceShow.STEPS = { { 0, 3.4 }, { -4.6, 2.4 }, { 4.6, 1.6 }, { 8.8, 0.5 } }
RaceShow.RISE = 0.9

-- Ступени поднимаются по очереди: сначала третье место, победитель последним. 0..1
function RaceShow.rise(place: number, t: number): number
	local k = math.clamp((t - (4 - place) * 0.5) / RaceShow.RISE, 0, 1)
	return 1 - (1 - k) ^ 3
end

-- Конфетти над победителем: номер бумажки, время. Возвращает место относительно пьедестала.
function RaceShow.paper(n: number, t: number): (number, number, number)
	local k = (t * 0.32 + n * 0.137) % 1
	return math.sin(n * 2.4) * 9 + math.sin(t * 2 + n) * 0.8, 15 - k * 15, math.cos(n * 3.7) * 4
end

return RaceShow
