-- Раскраски и наклейки для обычной тележки курьера (klarik9107). Только внешний вид: езда и удары те же.
-- Здесь одни числа, без Roblox API: тест tests/paints.luau. Детали на машину ставит CarPaint.luau.
-- Названия для игрока и перевод добавляет docs/paints/connect.patch: пока раскраски не подключены, их негде показать.
-- Как добавить свою раскраску: строка в list и функция в DRAW, потом luau tests/paints.luau.
--
-- Тележка смотрит в -Z, пол y = 0. Рисуем в четырёх местах:
--   door(s): борт между колёсами, back: задний борт, wing(s, z): верх крыла, hood: капот.
-- В середине двери и заднего борта круг для наклейки: свой узор туда не ставим.
local Paints = {
	LIMIT = 60, -- столько деталей у раскраски вместе с наклейкой, не больше
	ECHO = { 60, 160, 255 }, -- цвет эха: раскраска его только чуть подкрашивает
}

export type RGB = { number }
-- shape: box | egg | tube (вдоль X) | wedge. group: body едет с кузовом, tail покачивается.
export type Row = { shape: string, at: { number }, size: { number }, color: RGB, turn: { number }, neon: boolean, group: string }
export type Paint = { id: string, body: RGB, trim: RGB, wing: RGB } -- wing: крылья над колёсами

Paints.list = {
	{ id = "ametist", body = { 112, 50, 180 }, trim = { 226, 196, 255 }, wing = { 92, 54, 150 } }, -- из «Шахты самоцветов»
	{ id = "kover", body = { 178, 40, 50 }, trim = { 250, 206, 112 }, wing = { 124, 24, 40 } }, -- из «Аула над облаками»
	{ id = "zavod", body = { 38, 124, 106 }, trim = { 255, 240, 206 }, wing = { 198, 66, 62 } }, -- из «Чердака»
	{ id = "dozor", body = { 40, 48, 78 }, trim = { 255, 214, 64 }, wing = { 74, 86, 126 } }, -- из «Облавы»
} :: { Paint }

Paints.stickers = {
	{ id = "bolt" },
	{ id = "star" },
	{ id = "heart" },
	{ id = "leaf" },
	{ id = "moon" },
	{ id = "wave" },
	{ id = "gear" },
	{ id = "mush" },
}

-- Названия для игрока. Перевод в LangEn.luau.
Paints.NAMES = {
	ametist = "Аметистовая грань", kover = "Горный ковёр", zavod = "Заводная игрушка", dozor = "Дозорный",
	bolt = "Молния", star = "Звезда", heart = "Сердце", leaf = "Листик", moon = "Месяц", wave = "Волна", gear = "Шестерёнка", mush = "Гриб",
} :: { [string]: string }

Paints.byId = {} :: { [string]: Paint }
for _, p in Paints.list do
	Paints.byId[p.id] = p
end

local pi, sin, cos = math.pi, math.sin, math.cos
local WHITE, INK, GOLD = { 252, 250, 244 }, { 34, 32, 48 }, { 255, 206, 84 }

local rows: { Row } = {}
local group = "body"
local function put(shape: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: RGB, rx: number?, ry: number?, rz: number?, neon: boolean?)
	table.insert(rows, { shape = shape, at = { x, y, z }, size = { sx, sy, sz }, color = color, turn = { rx or 0, ry or 0, rz or 0 }, neon = neon == true, group = group })
end

-- Рисунок на плоскости: u вправо и v вверх, если смотреть на борт. depth: какой по счёту слой.
type Face = (shape: string, u: number, v: number, w: number, h: number, a: number, color: RGB, depth: number) -> ()
local function door(s: number): Face
	return function(shape, u, v, w, h, a, color, depth)
		put(shape, s * (1.75 + depth * 0.03), 1.1 + v, 0.05 - s * u, 0.06, h, w, color, s * a, 0, 0)
	end
end
local function back(shape: string, u: number, v: number, w: number, h: number, a: number, color: RGB, depth: number)
	put(shape, u, 1.95 + v, 3.25 + depth * 0.03, w, h, 0.06, color, 0, 0, a)
end
local function eachFace(draw: (Face) -> ())
	draw(door(-1))
	draw(door(1))
	draw(back)
end

local DRAW: { [string]: (Paint) -> () } = {}

-- Кристаллы растут из крыльев, по бортам косые грани.
function DRAW.ametist(p)
	local deep, mid = { 84, 46, 148 }, { 176, 124, 238 }
	for _, s in { -1, 1 } do
		local face = door(s)
		face("box", -0.62, 0, 0.3, 0.92, 0.45, deep, 0.4)
		face("box", 0.62, 0, 0.3, 0.92, 0.45, mid, 0.4)
		for i, c in { { 1.62, 0.95, 0.42, 0.12 }, { 2.02, 0.66, 0.34, 0.5 }, { 1.42, 0.5, 0.26, -0.35 } } do
			local z = 1.55 + i * 0.3
			local color = if i == 1 then mid elseif i == 2 then p.trim else deep
			put("box", s * c[1], 1.7 + c[2] / 2, z, c[3], c[2], c[3], color, 0.3, 0.4, -s * c[4])
			put("box", s * (c[1] + sin(c[4]) * c[2] / 2), 1.7 + c[2], z + 0.14, c[3] * 0.7, c[3] * 0.7, c[3] * 0.7, p.trim, 0.6, 0.4, 0.78)
		end
		put("box", s * 2.05, 1.86, -1.75, 0.32, 0.6, 0.32, mid, -0.2, 0.5, -s * 0.5)
		put("box", s * 1.75, 1.86, -1.35, 0.26, 0.44, 0.26, p.trim, 0.1, 0.2, -s * 0.2)
		back("box", s * 1.1, 0, 0.28, 0.86, -s * 0.5, if s < 0 then deep else mid, 0.4)
	end
	put("box", 0, 2.12, -1.62, 0.5, 0.42, 0.5, p.trim, 0.7, 0.4, 0.6, true) -- камень на капоте
	put("box", 0, 2, -1.62, 0.95, 0.16, 0.85, deep, -0.1, 0.78, 0)
end

-- Ковёр через капот и борта: ромбы, кайма, бахрома сзади.
function DRAW.kover(p)
	local blue, cream = { 38, 74, 126 }, { 250, 236, 206 }
	for _, s in { -1, 1 } do
		local face = door(s)
		face("box", 0, 0.38, 1.62, 0.12, 0, p.trim, 0.4)
		face("box", 0, -0.38, 1.62, 0.12, 0, p.trim, 0.4)
		for _, u in { -0.64, 0.64 } do
			face("box", u, 0, 0.36, 0.36, pi / 4, cream, 0.4)
			face("box", u, 0, 0.18, 0.18, pi / 4, blue, 1.1)
		end
		back("box", s * 1.05, 0, 0.5, 0.5, pi / 4, cream, 0.4)
		back("box", s * 1.05, 0, 0.26, 0.26, pi / 4, blue, 1.1)
		put("egg", s * 1.8, 1.75, 1.75, 0.8, 0.2, 1.3, blue) -- кайма на крыльях
		put("egg", s * 1.8, 1.8, 1.75, 0.46, 0.18, 0.8, p.trim)
		put("egg", s * 1.8, 1.75, -1.65, 0.8, 0.2, 1.3, blue)
	end
	for i = -3, 3 do -- бахрома
		put("box", i * 0.42, 1.2, 3.18, 0.14, 0.5, 0.08, if i % 2 == 0 then p.trim else cream, 0.12)
	end
	put("box", 0, 1.48, 3.2, 3, 0.12, 0.12, p.trim)
	-- дорожка по капоту
	put("box", 0, 2.02, -1.5, 1.1, 0.14, 0.9, blue, 0.14)
	put("box", 0, 2.06, -1.5, 0.52, 0.14, 0.52, p.trim, 0.14, pi / 4)
	put("box", 0, 2.09, -1.5, 0.26, 0.14, 0.26, p.body, 0.14, pi / 4)
end

-- Жестяная игрушка: ключ сзади покачивается, заклёпки, полоса и заплатка.
function DRAW.zavod(p)
	local red, brass = { 226, 84, 76 }, { 232, 178, 86 }
	for _, s in { -1, 1 } do
		local face = door(s)
		face("box", 0, -0.28, 1.66, 0.18, 0, red, 0.4)
		for _, u in { -0.7, 0.7 } do
			face("egg", u, 0.3, 0.16, 0.16, 0, brass, 0.8)
		end
		face("box", -s * 0.64, 0.02, 0.4, 0.34, 0.12, p.trim, 0.4) -- заплатка у задних колёс
		for _, z in { -1.65, 1.75 } do
			put("egg", s * 1.86, 1.72, z, 0.6, 0.24, 1, p.trim)
			put("egg", s * 1.88, 1.82, z, 0.3, 0.16, 0.5, p.body)
		end
		back("egg", s * 1.32, 0.28, 0.16, 0.16, 0, brass, 0.8)
		back("egg", s * 1.32, -0.28, 0.16, 0.16, 0, brass, 0.8)
		put("box", s * 0.26, 2.05, -1.55, 0.2, 0.14, 1.1, if s < 0 then red else p.trim, 0.12)
	end
	group = "tail"
	put("box", 0, 2.75, 3.5, 0.2, 0.2, 0.7, brass)
	for _, s in { -1, 1 } do
		put("egg", s * 0.42, 2.75, 3.95, 0.86, 0.66, 0.2, brass)
		put("egg", s * 0.46, 2.75, 3.95, 0.4, 0.28, 0.24, p.body)
	end
	group = "body"
end

-- Патрульная: жёлтые уголки, полоса огней за спиной курьера, тарелка-антенна.
function DRAW.dozor(p)
	local red, blue, steel = { 255, 86, 92 }, { 92, 176, 255 }, { 150, 162, 188 }
	for _, s in { -1, 1 } do
		local face = door(s)
		for i, u in { -0.72, 0.72 } do -- уголки смотрят вперёд
			face("box", u, 0.16, 0.16, 0.46, s * 0.7, p.trim, 0.4)
			face("box", u, -0.16, 0.16, 0.46, -s * 0.7, p.trim, if i == 1 then 0.5 else 0.6)
		end
		for i = 0, 1 do
			back("box", s * (0.76 + i * 0.42), 0, 0.18, 0.9, s * 0.5, if i == 0 then p.trim else WHITE, 0.4)
		end
		put("box", s * 1.5, 2.75, 1.35, 0.16, 0.9, 0.16, steel)
		put("egg", s * 0.85, 3.38, 1.35, 1, 0.42, 0.46, if s < 0 then red else blue, 0, 0, 0, true)
		put("egg", s * 1.85, 1.76, -1.65, 0.6, 0.2, 1.1, p.trim)
		put("egg", s * 1.85, 1.76, 1.75, 0.6, 0.2, 1.1, WHITE)
	end
	put("box", 0, 3.2, 1.35, 3.2, 0.18, 0.44, INK)
	put("egg", 0, 3.4, 1.35, 0.42, 0.36, 0.4, WHITE, 0, 0, 0, true)
	put("box", 0, 2.06, -1.5, 0.22, 0.12, 0.7, p.trim, 0.14, 0.6)
	put("box", 0.36, 2.03, -1.5, 0.22, 0.12, 0.7, p.trim, 0.14, -0.6)
end

-- Наклейка: белый кружок с рисунком на обеих дверях и сзади.
local STICK: { [string]: (Face) -> () } = {}
function STICK.bolt(f)
	f("box", -0.03, 0.13, 0.14, 0.32, -0.45, GOLD, 1.9)
	f("box", 0.01, 0.01, 0.34, 0.1, 0.2, GOLD, 2.1)
	f("box", 0.05, -0.14, 0.11, 0.32, -0.45, GOLD, 1.9)
end
function STICK.star(f)
	for i = 0, 4 do
		local a = pi / 2 + i * pi * 0.4
		f("egg", cos(a) * 0.13, sin(a) * 0.13, 0.32, 0.15, a, { 255, 166, 60 }, 1.9 + i * 0.05)
	end
end
function STICK.heart(f)
	for _, s in { -1, 1 } do
		f("egg", s * 0.085, 0.02, 0.25, 0.4, -s * 0.62, { 236, 70, 96 }, 1.9 + s * 0.05)
	end
	f("egg", -0.1, 0.13, 0.09, 0.07, 0.5, { 255, 190, 200 }, 2.7)
end
function STICK.leaf(f)
	f("egg", 0, 0.02, 0.28, 0.5, -0.6, { 72, 170, 92 }, 1.9)
	f("box", -0.03, -0.02, 0.04, 0.52, -0.6, { 30, 104, 62 }, 2.5)
end
function STICK.moon(f)
	f("egg", 0, 0, 0.46, 0.46, 0, { 92, 104, 200 }, 1.9)
	f("egg", 0.09, 0.05, 0.36, 0.36, 0, WHITE, 2.5)
	f("egg", 0.13, 0.03, 0.1, 0.1, 0, GOLD, 3.1)
end
function STICK.wave(f)
	for i = 0, 3 do
		local tilt = if i % 2 == 0 then 0.8 else -0.8
		f("box", (i - 1.5) * 0.125, 0.06, 0.2, 0.08, tilt, { 40, 140, 214 }, 1.9 + (i % 2) * 0.1)
	end
	f("egg", 0, -0.15, 0.36, 0.1, 0, { 120, 200, 240 }, 1.9)
end
function STICK.gear(f)
	for i = 0, 2 do
		f("box", 0, 0, 0.14, 0.5, i * pi / 3, { 110, 120, 146 }, 1.8 + i * 0.05)
	end
	f("egg", 0, 0, 0.38, 0.38, 0, { 110, 120, 146 }, 2.2)
	f("egg", 0, 0, 0.16, 0.16, 0, WHITE, 2.9)
end
function STICK.mush(f)
	f("box", 0, -0.12, 0.15, 0.24, 0, { 236, 214, 180 }, 1.8)
	f("egg", 0, 0.06, 0.48, 0.3, 0, { 226, 62, 60 }, 2)
	f("egg", -0.1, 0.09, 0.1, 0.08, 0, WHITE, 2.8)
	f("egg", 0.09, 0.05, 0.08, 0.07, 0, WHITE, 2.8)
end

-- Детали раскраски и наклейки. Неизвестное имя: просто без неё.
function Paints.rows(paint: string?, sticker: string?): { Row }
	rows, group = {}, "body"
	local p = paint and Paints.byId[paint]
	if p then
		DRAW[p.id](p)
	end
	if sticker and STICK[sticker] then
		eachFace(function(face)
			face("egg", 0, 0, 0.74, 0.74, 0, INK, 0.7)
			face("egg", 0, 0, 0.66, 0.66, 0, WHITE, 1.3)
			STICK[sticker](face)
		end)
	end
	return rows
end

function Paints.hasSticker(id: any): boolean
	return type(id) == "string" and STICK[id] ~= nil
end

-- Цвет эха машины в раскраске: на пятую часть свой, остальное цвет эха. Узора у эха нет.
function Paints.echo(paint: string?): RGB
	local p = paint and Paints.byId[paint]
	if not p then
		return Paints.ECHO
	end
	local mix = {}
	for i, c in Paints.ECHO do
		mix[i] = c + (p.trim[i] - c) * 0.2
	end
	return mix
end

return Paints
