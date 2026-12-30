-- Ворота каждой карты для переездов (klarik9107): шлюз, вокзал, садовая арка, батисфера, околица, кухонный лифт, камин,
-- шахтный подъёмник, канатная дорога, причал, хижина у шара, терминал, вход на ракету. Стоят за транспортом.
-- Группы L и R разъезжаются, up поднимается, spin крутится. Новой карте нужны свои ворота.
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local NEON = Enum.Material.Neon
local WHITE, INK, GOLD = rgb(248, 250, 255), rgb(38, 42, 62), rgb(255, 206, 96)
local sin, cos = math.sin, math.cos

local G: { [string]: (any) -> () } = {}
local HALF = 17 -- половина проёма

local function posts(k: any, h: number, w: number, color: Color3, cap: Color3?)
	k.both(function(s)
		k.box(s * (HALF + w / 2), h / 2, 0, w, h, w, color)
		k.box(s * (HALF + w / 2), h + 0.4, 0, w + 1, 0.8, w + 1, cap or color)
	end)
end
local function bulbs(k: any, y: number, bow: number, count: number, colors: { Color3 })
	for i = 0, count do
		local a = i / count * 2 - 1
		k.egg(a * HALF, y + (1 - a * a) * bow, -1.4, 0.9, 0.9, 0.9, colors[i % #colors + 1], nil, NEON)
	end
end

function G.dock(k) -- шлюз: створки разъезжаются
	local steel, orange = rgb(110, 128, 172), rgb(255, 154, 53)
	posts(k, 19, 4, steel, orange)
	k.box(0, 20.5, 0, HALF * 2 + 8, 3, 4, steel)
	for i = -4, 4 do k.box(i * 4, 20.5, -2.1, 2, 1.2, 0.2, if i % 2 == 0 then orange else INK, turn(0, 0, 0.5)) end
	k.both(function(s) k.egg(s * 15, 22.8, 0, 1.6, 1.6, 1.6, rgb(110, 240, 255), nil, NEON) end)
	k.both(function(s)
		k.g(if s < 0 then "L" else "R")
		k.box(s * 8.5, 9.5, 0.6, 17, 19, 1, rgb(74, 88, 128))
		k.box(s * 8.5, 13, 0, 9, 5, 0.3, rgb(120, 225, 255), nil, NEON)
		for i = 0, 2 do k.box(s * (2 + i * 5.4), 4, 0, 2.4, 1, 0.3, orange, turn(0, 0, 0.6)) end
	end)
end
function G.moscow(k) -- вокзал: арка, часы и колонны
	local cream, brick = rgb(242, 226, 196), rgb(176, 72, 62)
	posts(k, 16, 4.4, cream, brick)
	k.both(function(s) for i = 0, 2 do k.up(s * (HALF + 7 + i * 5), 7, 1, 14, 1.8, cream) end k.box(s * (HALF + 12), 14.6, 1, 15, 1.4, 3, brick) end)
	for i = 0, 10 do local a = i / 10 * pi k.box(cos(a) * HALF, 16 + sin(a) * 7, 0, 5.6, 1.8, 3, if i % 2 == 0 then brick else cream, turn(0, 0, a + pi / 2)) end
	k.tube(0, 23.4, -1.8, 0.6, 7, 7, brick, turn(0, pi / 2, 0))
	k.tube(0, 23.4, -2.1, 0.6, 5.8, 5.8, WHITE, turn(0, pi / 2, 0), NEON)
	k.egg(0, 28.6, 0, 1.6, 2.4, 1.6, GOLD)
	k.g("spin") k.box(0, 24.5, -2.6, 0.4, 2.4, 0.2, INK)
	k.g("body") k.box(0.8, 23.4, -2.6, 1.8, 0.4, 0.2, brick)
end
function G.garden(k) -- арка из роз и калитка
	local leaf = rgb(92, 158, 78)
	for i = 0, 16 do
		local a = i / 16 * pi
		local x, y = cos(a) * (HALF + 1.5), 4 + sin(a) * 17
		k.egg(x, y, 0, 5, 4.4, 4, if i % 2 == 0 then leaf else rgb(116, 182, 92))
		k.egg(x * 1.02, y + 0.6, -2, 1.8, 1.8, 1.2, ({ rgb(255, 130, 175), rgb(255, 226, 110), WHITE })[i % 3 + 1])
	end
	k.both(function(s)
		k.g(if s < 0 then "L" else "R")
		for i = 0, 5 do k.box(s * (1.5 + i * 2.8), 3, 0, 1, 6 - i % 2, 0.5, WHITE) end
		k.box(s * 8.5, 2, 0.3, 16, 0.6, 0.4, WHITE) k.box(s * 8.5, 4.2, 0.3, 16, 0.6, 0.4, WHITE)
	end)
end
function G.abyss(k) -- купол батисферы и створки-ракушки
	local shell = rgb(255, 176, 166)
	for i = 0, 12 do
		local a = i / 12 * pi
		k.egg(cos(a) * (HALF + 2), 2 + sin(a) * 19, 0, 4.4, 4.4, 4.4, if i % 2 == 0 then rgb(62, 122, 152) else rgb(84, 160, 176))
		k.egg(cos(a) * (HALF - 0.6), 2 + sin(a) * 16.6, -1.4, 1.2, 1.2, 1.2, rgb(140, 250, 230), nil, NEON)
	end
	k.both(function(s)
		for i = 0, 3 do k.egg(s * (HALF + 6 + i * 2), 3 + i % 2 * 2, 1, 1.2, 9 + i % 2 * 5, 1.2, rgb(70, 200, 150), turn(0, 0, s * -0.12)) end
		k.g(if s < 0 then "L" else "R")
		for i = 0, 4 do k.egg(s * (1.8 + i * 3.4), 7.5 - i * 0.5, 0.8, 4, 15 - i * 1.6, 1.4, if i % 2 == 0 then shell else rgb(255, 216, 202)) end
	end)
end
function G.village(k) -- околица: столбы, крыша, подсолнухи и шлагбаум
	local wood, red = rgb(158, 108, 66), rgb(204, 82, 62)
	posts(k, 13, 2, wood)
	k.both(function(s) k.box(s * 9.4, 16.4, 0, 20.5, 1, 4.6, red, turn(0, 0, s * -0.26)) end)
	k.box(0, 13, 0, HALF * 2 + 4, 1.4, 1.4, wood)
	bulbs(k, 11.8, -1.4, 12, { GOLD, rgb(255, 160, 90), rgb(190, 230, 120) })
	k.both(function(s) for i = 0, 1 do
		local x, h = s * (HALF + 5 + i * 4), 8 + i * 2
		k.up(x, h / 2, 1, h, 0.5, rgb(96, 150, 70)) k.egg(x, h, 0.4, 4.4, 4.4, 0.8, GOLD) k.egg(x, h, 0, 2, 2, 0.8, rgb(120, 76, 46))
	end end)
	k.g("up") for i = 0, 7 do k.box(-14.9 + i * 4.25, 4, -0.6, 4.25, 0.9, 0.7, if i % 2 == 0 then red else WHITE) end
end
function G.kitchen(k) -- кухонный лифт: рама, верёвки и поднимающаяся дверца
	local wood, metal = rgb(190, 124, 74), rgb(206, 214, 226)
	posts(k, 18, 3, wood, rgb(255, 236, 206))
	k.box(0, 19, 0, HALF * 2 + 6, 2.4, 3, wood)
	k.both(function(s) k.up(s * 12, 24, 0, 9, 0.4, rgb(232, 206, 150)) k.tube(s * 12, 21.4, 0, 1, 3, 3, metal, turn(0, pi / 2, 0)) k.egg(s * (HALF + 7), 3, 0, 6, 6, 6, rgb(228, 88, 96)) k.box(s * (HALF + 7), 6.4, 0, 3, 1, 3, rgb(255, 236, 206)) end)
	k.g("up") k.box(0, 9, 0.8, HALF * 2, 18, 0.8, rgb(226, 168, 108))
	for i = -1, 1 do k.box(i * 10.6, 9, 0.2, 8.6, 13, 0.4, rgb(240, 194, 136)) k.egg(i * 10.6, 4.5, -0.3, 1.2, 1.2, 1, metal) end
end
function G.attic(k) -- камин: дрова прогорели, внутри дорога в трубу
	local brick, dark = rgb(168, 92, 78), rgb(78, 52, 66)
	for i = 0, 6 do k.both(function(s) k.box(s * (HALF + 2 + i % 2 * 0.4), 1.4 + i * 2.6, 0, 5, 2.3, 4, if i % 2 == 0 then brick else rgb(190, 110, 90)) end) end
	k.box(0, 20, 0, HALF * 2 + 12, 2.4, 6, dark)
	k.tube(0, 24.4, 0, 1.6, 6, 6, GOLD, turn(0, pi / 2, 0)) k.tube(0, 24.4, -0.6, 1.4, 4.8, 4.8, WHITE, turn(0, pi / 2, 0))
	k.both(function(s) k.up(s * 11, 23.4, 0, 3.4, 1.2, WHITE) k.egg(s * 11, 26, 0, 1, 2, 1, rgb(255, 190, 80), nil, NEON) k.up(s * 15, 22.6, 0, 3, 2.4, rgb(86, 160, 150)) end)
	k.g("spin") k.box(0, 25.2, -1.5, 0.4, 2, 0.2, dark)
	k.g("up") for i = -6, 6 do k.box(i * 2.7, 7, 0.4, 0.3, 14, 0.3, GOLD) end k.box(0, 14, 0.4, HALF * 2, 0.6, 0.6, GOLD)
end
function G.mine(k) -- подъёмник: копёр с колесом и решётка
	local wood, steel = rgb(150, 102, 72), rgb(122, 136, 160)
	posts(k, 18, 2.6, wood, steel)
	k.both(function(s) k.box(s * 11, 22, 0, 18, 1.4, 1.6, wood, turn(0, 0, s * -0.55)) k.box(s * (HALF + 5), 7, 1, 1.6, 17, 1.6, wood, turn(0, 0, s * 0.35))
		for i = 0, 2 do k.box(s * (HALF + 7 + i * 2.4), 2 + i % 2, -2, 1.8, 5 + i % 2 * 2, 1.8, ({ rgb(180, 120, 245), rgb(90, 225, 165), rgb(255, 110, 130) })[i + 1], turn(0, 0.6, s * -0.2), NEON) end end)
	k.box(0, 18.4, 0, HALF * 2 + 6, 1.6, 2.4, wood)
	k.g("spin") k.tube(0, 24.5, -1.4, 0.8, 7, 7, steel, turn(0, pi / 2, 0)) for i = 0, 2 do k.box(0, 24.5, -2, 6.4, 0.6, 0.3, GOLD, turn(0, 0, i * pi / 3)) end
	k.g("up") for i = -5, 5 do k.box(i * 3.1, 8.5, 0.6, 0.5, 17, 0.5, steel) end for i = 0, 3 do k.box(0, 2 + i * 4.6, 0.6, HALF * 2, 0.5, 0.6, steel) end
end
function G.aul(k) -- каменная арка и канатная дорога
	local stone, light = rgb(192, 168, 134), rgb(224, 204, 170)
	for i = 0, 5 do k.both(function(s) k.box(s * (HALF + 2), 1.5 + i * 2.9, 0, 4.6 - i % 2 * 0.5, 2.7, 4, if i % 2 == 0 then stone else light) end) end
	for i = 0, 8 do local a = i / 8 * pi k.box(cos(a) * HALF, 17 + sin(a) * 6, 0, 6.4, 2.6, 4, if i % 2 == 0 then light else stone, turn(0, 0, a + pi / 2)) end
	k.box(0, 27, 1, 90, 0.3, 0.3, INK)
	k.both(function(s) k.box(s * 13.6, 8, -2, 4, 12, 0.3, rgb(176, 48, 56)) for i = 0, 2 do k.box(s * 13.6, 4.5 + i * 3.6, -2.2, 2, 2, 0.2, GOLD, turn(0, 0, pi / 4)) end end)
	k.g("L") k.up(-22, 25.4, 1, 3, 0.3, INK) k.box(-22, 21.8, 1, 6, 4.6, 4, rgb(226, 92, 74)) k.box(-22, 22.6, -1.1, 4.6, 2, 0.2, rgb(180, 232, 250), nil, NEON)
end
function G.iceport(k) -- причал: маяки, флажки и цепь
	local red = rgb(224, 84, 78)
	k.both(function(s)
		for i = 0, 5 do k.up(s * (HALF + 3), 1.8 + i * 3.4, 0, 3.4, 6.2 - i * 0.5, if i % 2 == 0 then red else WHITE) end
		k.up(s * (HALF + 3), 23, 0, 2.6, 2.8, rgb(255, 226, 140), NEON) k.egg(s * (HALF + 3), 25, 0, 4, 2.4, 4, red)
		k.egg(s * (HALF + 9), 0.6, -1, 9, 4, 6, WHITE)
	end)
	for i = 0, 12 do local a = i / 6 - 1 k.box(a * 15, 20 - (1 - a * a) * 4, -0.6, 1.8, 2, 0.2, ({ red, WHITE, rgb(80, 150, 220), GOLD })[i % 4 + 1], turn(0, 0, pi / 4)) end
	k.g("up") for i = 0, 11 do k.egg(-15.4 + i * 2.8, 3.2 - sin(i / 11 * pi) * 1.4, -0.6, 2.4, 1.1, 0.8, rgb(150, 166, 190)) end
end
function G.volcano(k) -- маски-тики, солома и факелы
	local straw = rgb(232, 192, 108)
	k.both(function(s)
		for i = 0, 2 do k.box(s * (HALF + 2.4), 3 + i * 5.6, 0, 5, 5.2, 4, ({ rgb(196, 120, 66), rgb(62, 176, 170), rgb(226, 96, 74) })[i + 1])
			k.both(function(e) k.egg(s * (HALF + 2.4) + e * 1.2, 3.8 + i * 5.6, -2.1, 1.1, 1.4, 0.5, WHITE) end) k.box(s * (HALF + 2.4), 1.8 + i * 5.6, -2.1, 2.8, 0.8, 0.4, INK) end
		k.up(s * (HALF + 8), 5, -1, 10, 0.8, rgb(150, 102, 66)) k.egg(s * (HALF + 8), 11.4, -1, 2.2, 3.6, 2.2, rgb(255, 150, 50), nil, NEON)
		k.box(s * 9.6, 20, 0, 21, 1.6, 6, straw, turn(0, 0, s * -0.3))
	end)
	bulbs(k, 15.4, 2.6, 10, { rgb(255, 120, 150), rgb(255, 214, 90), WHITE })
	k.g("up") for i = -5, 5 do k.egg(i * 3, 8, 0.6, 1, 14, 0.8, if i % 2 == 0 then rgb(88, 170, 96) else rgb(112, 196, 108)) end
end
function G.airport(k) -- терминал: диспетчерская вышка и огни полосы
	local blue = rgb(84, 156, 232)
	posts(k, 15, 3, WHITE, blue)
	k.box(0, 16.6, 0, HALF * 2 + 8, 3, 4, WHITE) k.box(0, 16.6, -2.1, HALF * 2 + 6, 1.4, 0.3, rgb(170, 230, 255), nil, NEON)
	k.up(HALF + 9, 9, 1, 18, 3.4, WHITE) k.up(HALF + 9, 20, 1, 4.4, 7, rgb(150, 222, 250), NEON) k.up(HALF + 9, 22.8, 1, 1.2, 8, blue)
	for i = -5, 5 do k.egg(i * 3.2, 0.4, -3, 1, 0.8, 1, if i % 2 == 0 then rgb(110, 240, 160) else rgb(255, 170, 80), nil, NEON) end
	k.g("spin") k.box(HALF + 9, 25, 1, 7, 1.2, 0.6, rgb(255, 154, 72))
	k.both(function(s) k.g(if s < 0 then "L" else "R") k.box(s * 8.5, 7.4, 0.8, 16.6, 14.8, 0.6, rgb(190, 226, 250)) k.box(s * 8.5, 9, 0.4, 12, 1, 0.3, blue) end)
end
function G.lunapark(k) -- вход в парк: полосатые башни, лампочки, звезда крутится
	local red, violet = rgb(240, 92, 110), rgb(124, 92, 206)
	k.both(function(s)
		for i = 0, 4 do k.up(s * (HALF + 3), 2 + i * 4, 0, 4, 6, if i % 2 == 0 then red else WHITE) end
		k.egg(s * (HALF + 3), 21.4, 0, 7.4, 7, 7.4, violet) k.egg(s * (HALF + 3), 25.6, 0, 1.4, 1.8, 1.4, GOLD, nil, NEON)
	end)
	bulbs(k, 17, 6, 14, { GOLD, rgb(255, 146, 196), rgb(110, 224, 196) })
	for i = 0, 8 do local a = i / 8 * 2 - 1 k.box(a * 15.4, 18.6 + (1 - a * a) * 6, 0, 4.4, 1.8, 1.6, violet, turn(0, 0, -a * 0.7)) end
	k.g("spin") for i = 0, 4 do k.egg(sin(i * pi * 0.4) * 1.7, 27.4 + cos(i * pi * 0.4) * 1.7, -0.6, 1.7, 3.4, 0.8, GOLD, turn(0, 0, -i * pi * 0.4), NEON) end
	k.both(function(s) k.g(if s < 0 then "L" else "R") for i = 0, 3 do k.egg(s * (2 + i * 4.2), 8, 0.8, 4.6, 18, 1.4, if i % 2 == 0 then red else WHITE) end end)
end

return { build = G, spin = { dock = 0, moscow = 23.4, attic = 24.4, mine = 24.5, airport = 25, lunapark = 27.4 } :: { [string]: number }, half = HALF }
