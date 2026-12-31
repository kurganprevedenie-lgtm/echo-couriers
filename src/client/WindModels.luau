-- Вертушки, флажки и ленты (klarik9107): у каждой карты своё, всё шевелится от ветра. Стоят на y = 0, рост до 5 studs.
-- Ветер дует вдоль +X, лицо вертушки в +Z. Как двигать, говорит kind:
-- spin крутится (группа spin), flag полощется звеньями a, b, c, sway гнётся стеблем a, b, hang качаются подвески a, b, c, vane поворачивается по ветру.
-- pivots: вокруг какой точки двигается группа. Новой карте нужна своя строка и строка в Wind.maps.
local M = Enum.Material
local rgb, V, turn, pi = Color3.fromRGB, Vector3.new, CFrame.Angles, math.pi
local sin, cos = math.sin, math.cos
local WHITE, GOLD, WOOD, IRON, RED = rgb(250, 252, 255), rgb(255, 206, 96), rgb(140, 98, 66), rgb(74, 80, 106), rgb(226, 76, 80)

export type Look = { kind: string, pivots: { [string]: Vector3 }, build: (any) -> () }
local Models: { [string]: Look } = {}

-- Флаг из трёх звеньев: звено начинается там, где кончается прошлое.
local FLAG = { a = V(0.12, 3.6, 0), b = V(0.97, 3.6, 0), c = V(1.82, 3.6, 0) }
local function flag(k, colors: { Color3 }, high: { number })
	for i, name in { "a", "b", "c" } do
		k.g(name)
		k.box(0.12 + (i - 0.5) * 0.85, 3.6, 0, 0.9, high[i], 0.1, colors[i])
	end
end
-- Колесо вертушки: count лопастей вокруг оси.
local HUB = V(0, 3.2, 0.25)
local function wheel(k, count: number, blade: (number, CFrame) -> ())
	k.g("spin")
	for i = 1, count do blade(i, turn(0, 0, i / count * pi * 2)) end
end

Models.dock = { kind = "spin", pivots = { spin = HUB }, build = function(k) -- вентилятор станции
	k.up(0, 0.2, 0, 0.4, 1.3, rgb(104, 118, 156)) k.up(0, 1.6, 0, 3, 0.26, IRON)
	wheel(k, 4, function(i, a) local d = a * V(0, 0.85, 0) k.box(d.X, 3.2 + d.Y, 0.25, 0.6, 1.4, 0.12, if i % 2 == 0 then rgb(120, 200, 255) else WHITE, a * turn(0, 0.4, 0)) end)
	k.egg(0, 3.2, 0.32, 0.6, 0.6, 0.4, GOLD)
end }
Models.moscow = { kind = "flag", pivots = FLAG, build = function(k) -- праздничный вымпел
	k.up(0, 0.18, 0, 0.36, 1.1, IRON) k.up(0, 2.2, 0, 4.4, 0.2, rgb(220, 224, 236)) k.egg(0, 4.5, 0, 0.42, 0.42, 0.42, GOLD)
	flag(k, { rgb(90, 200, 210), GOLD, rgb(240, 120, 110) }, { 1.3, 1, 0.6 })
end }
Models.garden = { kind = "spin", pivots = { spin = HUB }, build = function(k) -- ромашка-вертушка
	k.up(0, 1.6, 0, 3.2, 0.18, rgb(96, 180, 98)) k.both(function(s) k.egg(s * 0.5, 0.8, 0, 1, 0.16, 0.42, rgb(86, 168, 92), turn(0, 0, s * 0.5)) end)
	wheel(k, 7, function(i, a) local d = a * V(0, 0.9, 0) k.egg(d.X, 3.2 + d.Y, 0.25, 0.7, 1.3, 0.16, if i % 2 == 0 then WHITE else rgb(255, 190, 214), a) end)
	k.egg(0, 3.2, 0.34, 0.9, 0.9, 0.4, GOLD)
end }
Models.abyss = { kind = "sway", pivots = { a = V(0, 0.5, 0), b = V(0, 2.1, 0) }, build = function(k) -- водоросли с огоньками
	k.egg(0, 0.2, 0, 1.8, 0.6, 1.5, rgb(78, 96, 118))
	for n, name in { "a", "b" } do
		k.g(name)
		for i = -1, 1 do k.box(i * 0.42, 0.5 + (n - 0.5) * 1.6, sin(i * 2) * 0.2, 0.34 - n * 0.06, 1.75, 0.12, if i == 0 then rgb(70, 214, 170) else rgb(46, 160, 140), turn(0, i * 0.5, i * -0.1)) end
	end
	for i = -1, 1 do k.egg(i * 0.52, 3.75, sin(i * 2) * 0.2, 0.34, 0.34, 0.34, rgb(150, 255, 230), nil, M.Neon) end
end }
Models.village = { kind = "vane", pivots = { spin = V(0, 3, 0) }, build = function(k) -- флюгер-петушок
	k.box(0, 1.4, 0, 0.28, 2.8, 0.28, WOOD) k.box(0, 2.3, 0, 1.7, 0.12, 0.12, IRON) k.box(0, 2.3, 0, 0.12, 0.12, 1.7, IRON)
	k.g("spin")
	k.box(0, 3.05, 0, 2.6, 0.12, 0.12, IRON) k.wedge(-1.45, 3.05, 0, 0.12, 0.5, 0.5, GOLD, turn(0, -pi / 2, 0))
	k.egg(0, 3.7, 0, 1.3, 1, 0.36, RED) k.egg(-0.5, 4.25, 0, 0.6, 0.7, 0.34, RED) k.box(-0.5, 4.65, 0, 0.5, 0.26, 0.14, GOLD) k.wedge(-0.88, 4.22, 0, 0.14, 0.22, 0.26, GOLD, turn(0, pi / 2, 0))
	for i = 0, 2 do k.egg(0.75 + i * 0.08, 3.95 + i * 0.22, 0, 0.9, 0.24, 0.2, ({ GOLD, rgb(70, 150, 120), rgb(60, 96, 170) })[i + 1], turn(0, 0, 0.35 + i * 0.35)) end
end }
Models.kitchen = { kind = "flag", pivots = FLAG, build = function(k) -- флажок на зубочистке в оливке
	k.egg(0, 0.45, 0, 1.3, 0.9, 1.1, rgb(140, 170, 70)) k.egg(0.5, 0.5, 0.2, 0.3, 0.4, 0.4, RED) k.up(0, 2.2, 0, 4.4, 0.16, rgb(236, 206, 150))
	flag(k, { rgb(255, 214, 110), rgb(240, 140, 90), rgb(255, 214, 110) }, { 1.3, 1.3, 1.3 })
end }
local CRANES = { a = V(-1, 4, 0), b = V(0, 4, 0), c = V(1, 4, 0) }
Models.attic = { kind = "hang", pivots = CRANES, build = function(k) -- бумажные журавлики на нитках
	k.up(0, 0.15, 0, 0.3, 1.5, WOOD) k.up(0, 2, -0.3, 4, 0.18, WOOD) k.box(0, 4.05, 0, 2.7, 0.14, 0.14, WOOD)
	for i, name in { "a", "b", "c" } do
		local x, y, c = i - 2, 2.9 - i % 2 * 0.6, ({ rgb(240, 130, 140), rgb(250, 214, 120), rgb(130, 190, 240) })[i]
		k.g(name) k.up(x, (4 + y) / 2, 0, 4 - y, 0.05, WHITE)
		k.wedge(x, y, 0.22, 0.24, 0.4, 0.5, c) k.both(function(s) k.box(x + s * 0.34, y + 0.16, 0, 0.62, 0.06, 0.4, c, turn(0, 0, s * 0.5)) end)
	end
end }
Models.mine = { kind = "hang", pivots = CRANES, build = function(k) -- поющие кристаллы
	k.both(function(s) k.box(s * 1.45, 2, 0, 0.26, 4, 0.26, rgb(104, 78, 64), turn(0, 0, s * 0.04)) end) k.box(0, 4.05, 0, 3.3, 0.26, 0.3, rgb(124, 92, 72))
	for i, name in { "a", "b", "c" } do
		local y, c = 2.6 - i % 2 * 0.4, ({ rgb(190, 130, 250), rgb(110, 230, 180), rgb(255, 140, 170) })[i]
		k.g(name) k.up(i - 2, (4 + y) / 2, 0, 4 - y, 0.06, GOLD) k.box(i - 2, y, 0, 0.42, 1.1, 0.42, c, turn(0, 0.8, 0), M.Neon)
	end
end }
Models.aul = { kind = "flag", pivots = { a = V(0.12, 4.1, 0), b = V(0.97, 4.1, 0), c = V(1.82, 4.1, 0) }, build = function(k) -- три ленты на шесте
	for i = 0, 2 do k.egg(cos(i * 2.1) * 0.4, 0.2, sin(i * 2.1) * 0.4, 0.8, 0.6, 0.7, rgb(150 + i * 14, 134 + i * 10, 116)) end
	k.up(0, 2.4, 0, 4.8, 0.2, WOOD) k.egg(0, 4.85, 0, 0.4, 0.4, 0.4, GOLD)
	for i, name in { "a", "b", "c" } do
		k.g(name)
		for r = 0, 2 do k.box(0.12 + (i - 0.5) * 0.85, 4.45 - r * 0.42, 0, 0.9, 0.3, 0.08, ({ RED, rgb(255, 216, 110), rgb(70, 160, 200) })[r + 1]) end
	end
end }
local function sock(k, one: Color3, two: Color3) -- полосатый конус, каждое звено тоньше прошлого
	for i, name in { "a", "b", "c" } do
		local d = 1.15 - i * 0.22
		k.g(name) k.tube(0.12 + (i - 0.5) * 0.85, 3.6, 0, 0.88, d, d, if i % 2 == 1 then one else two)
	end
end
Models.iceport = { kind = "flag", pivots = FLAG, build = function(k) -- ветроуказатель в снегу
	k.egg(0, 0.2, 0, 1.6, 0.7, 1.6, WHITE) k.up(0, 2.1, 0, 4.2, 0.2, rgb(206, 226, 244))
	sock(k, rgb(240, 90, 80), WHITE)
end }
Models.volcano = { kind = "sway", pivots = { a = V(0, 0.4, 0), b = V(0, 2, 0) }, build = function(k) -- молодая пальма
	k.egg(0, 0.15, 0, 1.5, 0.5, 1.5, rgb(206, 176, 120))
	k.g("a") k.up(0, 1.2, 0, 1.8, 0.42, rgb(156, 112, 74))
	k.g("b") k.up(0, 2.7, 0, 1.6, 0.34, rgb(172, 126, 84))
	for i = 0, 4 do local a = i * pi * 0.4 k.egg(cos(a) * 0.95, 3.45, sin(a) * 0.95, 1.9, 0.16, 0.6, if i % 2 == 0 then rgb(76, 176, 96) else rgb(104, 200, 104), turn(0, -a, 0) * turn(0, 0, -0.3)) end
	for i = 0, 1 do k.egg(i * 0.4 - 0.2, 3.25, 0.25, 0.4, 0.4, 0.4, rgb(120, 78, 54)) end
end }
Models.airport = { kind = "vane", pivots = { spin = V(0, 3.2, 0) }, build = function(k) -- самолётик-флюгер
	k.up(0, 0.15, 0, 0.3, 1.2, rgb(246, 190, 60)) k.up(0, 1.6, 0, 3.2, 0.2, rgb(210, 218, 232))
	k.g("spin") k.egg(0, 3.5, 0, 2.5, 0.8, 0.8, WHITE) k.box(-0.15, 3.5, 0, 0.7, 0.12, 3, rgb(90, 160, 240)) k.box(1.05, 3.9, 0, 0.5, 0.8, 0.12, RED) k.box(1.05, 3.6, 0, 0.45, 0.1, 1.1, rgb(90, 160, 240)) k.egg(-0.75, 3.68, 0, 0.6, 0.44, 0.6, rgb(110, 190, 240))
end }
Models.lunapark = { kind = "spin", pivots = { spin = HUB }, build = function(k) -- карнавальная вертушка
	k.up(0, 0.15, 0, 0.3, 1.1, rgb(120, 96, 190)) for i = 0, 3 do k.up(0, 0.65 + i * 0.7, 0, 0.7, 0.24, if i % 2 == 0 then WHITE else rgb(240, 96, 140)) end
	wheel(k, 6, function(i, a) local d = a * V(0.16, 0.8, 0) k.box(d.X, 3.2 + d.Y, 0.25, 0.62, 1.35, 0.12, ({ rgb(255, 120, 170), rgb(255, 214, 100), rgb(120, 210, 255) })[i % 3 + 1], a * turn(0, 0.45, 0)) end)
	k.egg(0, 3.2, 0.34, 0.55, 0.55, 0.4, WHITE, nil, M.Neon)
end }

return Models
