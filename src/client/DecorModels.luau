-- Мелочи карт (klarik9107): рисунки на дороге (road), край дороги (edge), предметы у стен (wall) и окошки (nook).
-- Лицо предмета в -Z, пол на y = 0. Рисунки не выше 0,28: колёса их не задевают. Новой карте нужна своя строка в каждой таблице.
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local NEON = Enum.Material.Neon
local sin, cos = math.sin, math.cos
local WHITE, INK, GOLD = rgb(248, 250, 255), rgb(42, 46, 66), rgb(255, 206, 96)

local Models = {}

-- Плоский рисунок: верх на 0,26, низ уходит под любую дорогу.
local function flat(k: any, x: number, z: number, w: number, d: number, c: Color3, yaw: number?, up: number?)
	k.box(x, 0.12 + (up or 0), z, w, 0.28, d, c, turn(0, yaw or 0, 0))
end
local function spot(k: any, x: number, z: number, d: number, c: Color3, up: number?)
	k.up(x, 0.12 + (up or 0), z, 0.28, d, c)
end
local function tuft(k: any, x: number, z: number, h: number, c: Color3)
	for i = -1, 1 do k.box(x + i * 0.26, h / 2, z + i % 2 * 0.2, 0.22, h * (1 - math.abs(i) * 0.25), 0.22, c, turn(0, i, i * -0.32)) end
end

-- Дорога. n: номер места, чтобы соседние рисунки были разными.
local road: { [string]: (any, number) -> () } = {}
function road.dock(k, n) -- плиты со стрелками и заклёпками
	if n % 2 == 0 then
		k.both(function(s) flat(k, s * 0.75, 0, 0.5, 2, rgb(196, 148, 84), s * 0.75) end)
	else
		flat(k, 0, 0, 3.6, 3.6, rgb(104, 118, 156))
		for i = 0, 3 do spot(k, cos(i * pi / 2 + pi / 4) * 2.1, sin(i * pi / 2 + pi / 4) * 2.1, 0.4, rgb(150, 164, 200), 0.02) end
	end
end
function road.moscow(k, n) -- люк и клинья брусчатки
	if n % 3 == 0 then
		spot(k, 0, 0, 2.6, rgb(84, 82, 96)) spot(k, 0, 0, 2.1, rgb(112, 110, 126), 0.01) flat(k, 0, 0, 1.6, 0.2, rgb(84, 82, 96), 0.6, 0.02) flat(k, 0, 0, 1.6, 0.2, rgb(84, 82, 96), -0.6, 0.02)
	else
		for i = 0, 4 do flat(k, (i - 2) * 0.86, i % 2 * 0.8 - 0.4, 0.76, 0.7, if i % 2 == 0 then rgb(132, 124, 132) else rgb(118, 112, 124), i * 0.2) end
	end
end
function road.garden(k, n) -- камешки и ракушки
	for i = 0, 4 do local a = i * 1.26 + n k.egg(cos(a) * 1.5, 0.1, sin(a) * 1.3, 0.9, 0.3, 0.7, ({ rgb(226, 214, 196), rgb(206, 190, 172), rgb(240, 226, 210) })[i % 3 + 1]) end
end
function road.abyss(k, n) -- песчаная рябь
	for i = -1, 1 do k.egg(sin(i + n) * 0.5, 0.08, i * 1.1, 4.4 - math.abs(i), 0.32, 0.4, rgb(86, 132, 146)) end
end
function road.village(k, n) -- колеи, между ними трава
	k.both(function(s) for i = 0, 2 do flat(k, s * 1.3, (i - 1) * 1.3, 0.62, 0.9, rgb(112, 82, 56)) end end)
	if n % 2 == 0 then tuft(k, 0, 0.4, 0.5, rgb(116, 160, 76)) end
end
function road.kitchen(k, n) -- крошки
	for i = 0, 5 do local a = i * 2.4 + n k.egg(cos(a) * (0.5 + i * 0.3), 0.14, sin(a) * (0.5 + i * 0.3), 0.55 - i % 3 * 0.1, 0.32, 0.45, if i % 2 == 0 then rgb(222, 176, 112) else rgb(240, 206, 150)) end
end
function road.attic(k, n) -- щели и лоскуты ковра
	if n % 3 == 0 then flat(k, 0, 0, 3.4, 2.4, rgb(150, 74, 82)) flat(k, 0, 0, 2.7, 1.7, rgb(204, 156, 96), 0, 0.01) flat(k, 0, 0, 2, 1, rgb(82, 134, 132), 0, 0.02)
	else for i = -1, 1 do flat(k, i * 1.1, 0, 0.12, 3.6, rgb(84, 66, 82)) end end
end
function road.mine(k, n) -- шпалы, рельсы и блёстки
	if n % 2 == 0 then
		for i = -1, 1 do flat(k, 0, i * 1.2, 3, 0.5, rgb(104, 78, 64)) end k.both(function(s) flat(k, s * 1, 0, 0.2, 3.8, rgb(140, 148, 172), 0, 0.02) end)
	else for i = 0, 3 do k.box(sin(i * 2.4) * 1.5, 0.16, cos(i * 2.4) * 1.5, 0.3, 0.2, 0.3, ({ rgb(180, 120, 245), rgb(90, 225, 165), rgb(255, 130, 150) })[i % 3 + 1], turn(0, i, 0), NEON) end end
end
function road.aul(k, n) -- плоские камни и мох
	for i = 0, 3 do local a = i * pi / 2 + n k.egg(cos(a) * 1.3, 0.1, sin(a) * 1.3, 1.8, 0.32, 1.5, if i % 2 == 0 then rgb(178, 160, 132) else rgb(162, 146, 122)) end k.egg(0, 0.12, 0, 0.9, 0.3, 0.8, rgb(112, 142, 82))
end
function road.iceport(k, n) -- следы ботинок на снегу или жёлтая разметка
	if n % 2 == 0 then for i = 0, 3 do k.egg((i % 2 * 2 - 1) * 0.45, 0.13, (i - 1.5) * 1.1, 0.5, 0.28, 0.85, rgb(156, 176, 210)) end
	else k.both(function(s) flat(k, s * 0.7, 0, 0.36, 2.6, rgb(222, 184, 96)) end) end
end
function road.volcano(k, n) -- узор из пальмовых листьев
	for i = 0, 4 do local a = (i - 2) * 0.55 k.egg(sin(a) * 1.3, 0.12, cos(a) * 1.3 - 0.6, 0.5, 0.3, 2.2, if (i + n) % 2 == 0 then rgb(150, 164, 88) else rgb(176, 150, 86), turn(0, a, 0)) end
end
function road.airport(k, n) -- разметка рулёжки
	if n % 2 == 0 then for i = -1, 1 do flat(k, 0, i * 1.4, 0.34, 0.9, rgb(240, 206, 110)) end
	else k.both(function(s) flat(k, s * 0.55, 0.3, 0.34, 1.9, WHITE, s * 0.6) end) flat(k, 0, -1.1, 0.34, 1.2, WHITE) end
end
function road.lunapark(k, n) -- звёзды и классики
	local c = ({ rgb(238, 190, 110), rgb(226, 146, 190), rgb(130, 200, 196) })[n % 3 + 1]
	for i = 0, 2 do flat(k, 0, 0, 0.5, 2.8, c, i * pi / 3, i * 0.01) end
end
Models.road = road

-- Край дороги.
local edge: { [string]: (any, number) -> () } = {}
function edge.dock(k, n)
	if n % 2 == 0 then k.up(0, 0.6, 0, 1.2, 0.5, rgb(255, 154, 53)) k.up(0, 1.24, 0, 0.16, 0.56, rgb(120, 235, 255), NEON)
	else k.box(0, 0.35, 0, 1.6, 0.7, 1.1, rgb(92, 108, 150)) k.box(0.4, 0.8, 0.1, 0.7, 0.3, 0.7, rgb(200, 208, 226), turn(0, 0.5, 0)) end
end
function edge.moscow(k, n)
	if n % 2 == 0 then k.up(0, 0.5, 0, 1, 1.1, rgb(150, 74, 66)) for i = 0, 3 do k.egg(sin(i * 1.6) * 0.3, 1.2, cos(i * 1.6) * 0.3, 0.5, 0.5, 0.5, ({ rgb(255, 120, 130), GOLD })[i % 2 + 1]) end
	else k.egg(0, 0.3, 0, 1.6, 0.8, 1.2, rgb(228, 150, 70)) k.egg(0.6, 0.25, 0.4, 0.9, 0.5, 0.8, rgb(206, 96, 60)) end
end
function edge.garden(k, n)
	tuft(k, 0, 0, 1.1, rgb(94, 160, 80))
	if n % 2 == 0 then k.egg(0.7, 0.35, 0.2, 0.9, 0.7, 0.6, rgb(250, 214, 200)) k.egg(0.7, 0.4, 0, 0.3, 0.3, 0.3, WHITE) else k.up(-0.6, 0.6, 0.2, 1.2, 0.12, rgb(94, 160, 80)) k.egg(-0.6, 1.3, 0.2, 0.7, 0.6, 0.7, ({ rgb(255, 140, 185), GOLD, rgb(160, 140, 255) })[n % 3 + 1]) end
end
function edge.abyss(k, n)
	if n % 2 == 0 then for i = 0, 2 do k.egg(i * 0.5 - 0.5, 0.9 + i % 2 * 0.4, 0, 0.36, 2 + i % 2, 0.3, rgb(70, 190, 150), turn(0, 0, (i - 1) * 0.25)) end
	else k.egg(0, 0.35, 0, 1.3, 0.7, 1, rgb(255, 180, 170)) k.egg(0.1, 0.55, -0.35, 0.36, 0.36, 0.36, rgb(200, 255, 245), nil, NEON) end
end
function edge.village(k, n)
	tuft(k, 0, 0, 1.2, rgb(126, 164, 70)) tuft(k, 0.8, 0.3, 0.9, rgb(156, 178, 84))
	if n % 3 == 0 then k.egg(-0.8, 0.45, 0, 1.1, 0.9, 1.1, rgb(236, 140, 56)) k.up(-0.8, 0.95, 0, 0.3, 0.2, rgb(96, 130, 60)) end
end
function edge.kitchen(k, n)
	if n % 2 == 0 then k.box(0, 0.3, 0, 1.1, 0.6, 1.1, WHITE, turn(0, n, 0)) k.box(0.9, 0.25, 0.4, 0.7, 0.5, 0.7, rgb(236, 240, 250), turn(0, n * 2, 0))
	else k.egg(0, 0.4, 0, 1, 0.8, 1, ({ rgb(228, 70, 84), rgb(120, 190, 90) })[n % 4 // 2 + 1]) k.egg(0.2, 0.9, 0, 0.5, 0.16, 0.3, rgb(96, 160, 80)) end
end
function edge.attic(k, n)
	if n % 2 == 0 then k.up(0, 0.5, 0, 0.8, 0.9, ({ rgb(228, 90, 86), rgb(86, 170, 160), GOLD })[n % 3 + 1]) k.up(0, 0.1, 0, 0.2, 1.3, rgb(190, 140, 90)) k.up(0, 1, 0, 0.2, 1.3, rgb(190, 140, 90))
	else k.box(0, 0.4, 0, 0.9, 0.8, 0.9, ({ rgb(238, 120, 90), rgb(110, 170, 220) })[n % 4 // 2 + 1], turn(0, n, 0)) k.egg(0, 0.4, 0, 0.6, 0.9, 0.6, WHITE) end
end
function edge.mine(k, n)
	for i = 0, 2 do k.box((i - 1) * 0.6, 0.5 + i % 2 * 0.3, 0, 0.45, 1.1 + i % 2 * 0.6, 0.45, ({ rgb(170, 112, 240), rgb(84, 214, 156), rgb(250, 110, 134) })[(n + i) % 3 + 1], turn(0.1, i, (i - 1) * -0.3), if n % 2 == 0 then NEON else nil) end
	k.egg(0.3, 0.2, 0.5, 1.4, 0.6, 1, rgb(90, 84, 106))
end
function edge.aul(k, n)
	k.egg(0, 0.35, 0, 1.4, 0.8, 1.1, rgb(168, 152, 126)) k.egg(0.1, 0.72, 0, 0.9, 0.24, 0.7, rgb(118, 146, 84)) tuft(k, -0.9, 0.2, 0.9, rgb(142, 160, 84))
	if n % 3 == 0 then k.egg(0.9, 0.5, 0.2, 0.5, 0.5, 0.5, rgb(210, 120, 196)) end
end
function edge.iceport(k, n)
	k.egg(0, 0.2, 0, 2.2, 0.8, 1.6, WHITE)
	if n % 2 == 0 then k.up(0.3, 0.8, 0, 1.6, 0.3, rgb(224, 84, 78)) k.egg(0.3, 1.7, 0, 0.5, 0.5, 0.5, rgb(255, 224, 140), nil, NEON) else k.box(0.2, 0.8, 0, 0.5, 1.2, 0.5, rgb(170, 222, 246), turn(0.2, n, 0.3)) end
end
function edge.volcano(k, n)
	if n % 2 == 0 then for i = 0, 4 do k.egg(sin(i * 1.26) * 0.7, 0.7, cos(i * 1.26) * 0.7, 0.4, 0.2, 1.5, rgb(84, 170, 92), turn(-0.5, i * 1.26, 0)) end k.egg(0, 0.6, 0, 0.7, 0.9, 0.7, ({ rgb(255, 120, 150), rgb(255, 180, 70) })[n % 4 // 2 + 1])
	else k.egg(0, 0.3, 0, 1.5, 0.8, 1.2, rgb(92, 78, 92)) k.egg(0.2, 0.55, -0.2, 0.7, 0.3, 0.6, rgb(255, 130, 60), nil, NEON) end
end
function edge.airport(k, n)
	if n % 2 == 0 then k.wedge(0, 0.45, 0, 0.9, 0.9, 0.9, rgb(255, 150, 70)) k.box(0, 0.08, 0, 1.3, 0.14, 1.3, rgb(255, 150, 70)) k.box(0, 0.4, 0, 0.95, 0.24, 0.95, WHITE)
	else k.up(0, 0.25, 0, 0.5, 0.6, rgb(90, 104, 140)) k.egg(0, 0.6, 0, 0.5, 0.5, 0.5, if n % 4 == 1 then rgb(110, 180, 255) else rgb(120, 240, 170), nil, NEON) end
end
function edge.lunapark(k, n)
	if n % 2 == 0 then k.up(0, 0.9, 0, 1.8, 0.16, WHITE) k.egg(0, 2, 0, 1.1, 1.1, 0.4, ({ rgb(255, 146, 196), GOLD, rgb(110, 224, 196) })[n % 3 + 1]) k.egg(0, 2, 0, 0.6, 0.6, 0.46, WHITE)
	else k.box(0, 0.5, 0, 1, 1, 1, rgb(124, 92, 206), turn(0, n, 0)) k.box(0, 0.5, 0, 0.26, 1.04, 1.04, GOLD, turn(0, n, 0)) k.egg(0, 1.2, 0, 0.8, 0.4, 0.4, GOLD) end
end
Models.edge = edge

-- У стен: по три предмета на карту.
local wall: { [string]: { (any) -> () } } = {
	dock = {
		function(k) k.both(function(s) k.up(s * 0.7, 2.4, 0.3, 4.8, 0.5, rgb(150, 164, 196)) for y = 1, 4, 1.5 do k.up(s * 0.7, y, 0.3, 0.3, 0.7, rgb(255, 154, 53)) end end) k.tube(0, 4.8, 0.3, 1.9, 0.5, 0.5, rgb(150, 164, 196)) k.egg(0.7, 2.6, -0.1, 0.8, 0.8, 0.3, rgb(228, 80, 76)) end, -- трубы с вентилем
		function(k) k.box(0, 1.6, 0.2, 2.6, 3.2, 1.2, rgb(94, 110, 156)) k.tube(0, 1.8, -0.4, 0.3, 2.1, 2.1, INK, turn(0, pi / 2, 0)) k.g("spin") for i = 0, 1 do k.box(0, 1.8, -0.6, 1.8, 0.4, 0.1, rgb(206, 216, 236), turn(0, 0, i * pi / 2)) end end, -- вентилятор
		function(k) for i = 0, 2 do k.up((i - 1) * 1, 0.8, i % 2 * 0.3, 1.6, 0.9, if i == 1 then rgb(90, 200, 220) else rgb(255, 154, 53)) k.up((i - 1) * 1, 1.66, i % 2 * 0.3, 0.2, 0.5, rgb(200, 208, 226)) end end, -- баллоны
	},
	moscow = {
		function(k) k.box(0, 0.8, 0, 3, 0.24, 1, rgb(170, 110, 70)) k.box(0, 1.5, 0.45, 3, 0.7, 0.2, rgb(170, 110, 70)) k.both(function(s) k.box(s * 1.2, 0.4, 0, 0.2, 0.8, 0.9, INK) end) k.egg(0.6, 1.2, 0, 0.6, 0.6, 0.8, rgb(150, 150, 168)) k.egg(0.6, 1.6, -0.3, 0.4, 0.4, 0.4, rgb(120, 122, 146)) end, -- лавка с голубем
		function(k) k.up(0, 1.4, 0, 2.8, 1.8, rgb(70, 116, 92)) k.up(0, 2.9, 0, 0.4, 2.2, rgb(52, 90, 72)) k.egg(0, 3.4, 0, 0.8, 1, 0.8, GOLD) for i = -1, 1 do k.box(i * 0.5, 1.5, -0.8, 0.42, 1.3, 0.14, ({ rgb(240, 120, 110), WHITE, rgb(110, 170, 230) })[i + 2]) end end, -- афишная тумба
		function(k) k.box(0, 1.1, 0, 2.6, 2.2, 1.1, rgb(214, 70, 74)) k.box(0, 2.4, -0.1, 3, 0.3, 1.5, WHITE) for i = -1, 1 do k.egg(i * 0.8, 2.8, -0.1, 0.6, 0.7, 0.6, ({ rgb(255, 236, 200), rgb(255, 170, 190), rgb(170, 110, 80) })[i + 2]) end end, -- мороженое
		function(k) k.box(0, 2.2, 0, 3, 0.3, 1.5, rgb(214, 196, 170)) k.box(0, 3.4, 0.5, 1.6, 2.2, 0.2, rgb(255, 224, 150), nil, NEON) for i = -3, 3 do k.box(i * 0.46, 2.9, -0.65, 0.12, 1.1, 0.12, INK) end k.box(0, 3.5, -0.65, 3, 0.16, 0.2, INK) k.both(function(s) k.box(s * 1.2, 1, 0.3, 0.3, 2.1, 0.4, rgb(196, 176, 150)) k.egg(s * 0.9, 2.7, -0.3, 0.7, 0.7, 0.6, rgb(230, 90, 110)) end) end, -- балкон с цветами
		function(k) k.up(0, 2.2, 0.3, 4.4, 0.2, INK) for i = 0, 2 do k.box(0, 3 + i * 0.55, 0.3, 2 - i * 0.5, 0.12, 0.12, rgb(170, 178, 200)) end k.box(0, 1.9, 0, 2.8, 1, 0.3, rgb(140, 50, 60)) k.box(0, 1.9, -0.16, 2.3, 0.6, 0.1, GOLD, nil, NEON) end, -- вывеска и антенна
	},
	garden = {
		function(k) for i = 0, 6 do k.egg(sin(i * 2.1) * 1, 0.6 + i * 0.6, 0.3, 1.5 - i * 0.1, 1, 0.7, if i % 2 == 0 then rgb(82, 146, 76) else rgb(110, 172, 88)) end k.egg(0.4, 2.4, -0.1, 0.5, 0.5, 0.3, rgb(250, 160, 200)) end, -- плющ
		function(k) k.up(0, 1.6, 0, 3.2, 0.26, rgb(150, 104, 66)) k.box(0, 3.6, 0, 1.4, 1.4, 1.2, rgb(238, 196, 130)) k.both(function(s) k.box(s * 0.5, 4.5, 0, 1.3, 0.2, 1.6, rgb(210, 90, 80), turn(0, 0, s * -0.65)) end) k.egg(0, 3.6, -0.6, 0.5, 0.5, 0.2, INK) k.egg(0, 3.1, -0.8, 0.3, 0.2, 0.3, rgb(110, 180, 240)) end, -- скворечник
		function(k) k.box(0, 0.6, 0, 2.6, 1.2, 1.1, rgb(196, 140, 90)) for i = -1, 1 do k.egg(i * 0.8, 1.5, 0, 0.9, 0.8, 0.9, ({ rgb(255, 140, 185), GOLD, rgb(170, 150, 255) })[i + 2]) end k.box(1.7, 0.6, -0.4, 0.5, 0.9, 0.5, rgb(110, 170, 200)) end, -- цветочный ящик
	},
	abyss = {
		function(k) for i = 0, 4 do k.egg((i - 2) * 0.6, 1.2 + (i % 2) * 0.6, 0.2, 0.7, 2.4 + i % 2 * 1.2, 0.5, if i % 2 == 0 then rgb(255, 140, 130) else rgb(255, 190, 120), turn(0, 0, (i - 2) * -0.2)) end end, -- кораллы
		function(k) k.box(0, 0.7, 0, 2.2, 1.4, 1.3, rgb(140, 96, 66)) k.box(0, 1.5, 0.3, 2.3, 0.3, 1.3, rgb(166, 116, 78), turn(-0.5, 0, 0)) k.egg(0, 1.4, -0.1, 1.7, 0.6, 0.9, GOLD, nil, NEON) end, -- сундук с жемчугом
		function(k) k.up(0, 1.7, 0.2, 3.4, 1.4, rgb(74, 130, 156)) for y = 0.6, 3, 1.2 do k.up(0, y, 0.2, 0.3, 1.7, rgb(120, 180, 190)) end for i = -1, 1 do for y = 0.6, 3, 1.2 do k.egg(i * 0.55, y, -0.62, 0.2, 0.2, 0.14, GOLD) end end k.egg(1, 0.4, -0.4, 1, 0.8, 0.7, rgb(255, 190, 170)) k.tube(0, 2, -0.5, 0.3, 1, 1, rgb(150, 250, 235), turn(0, pi / 2, 0), NEON) end, -- бак с заклёпками
	},
	village = {
		function(k) for i = 0, 8 do k.tube((i % 3 - 1) * 0.9 + (i // 3) % 2 * 0.3, 0.45 + (i // 3) * 0.8, 0.1, 0.9, 0.85, 0.85, if i % 2 == 0 then rgb(176, 122, 76) else rgb(206, 156, 102), turn(0, pi / 2, 0)) end end, -- поленница
		function(k) k.box(0, 2.4, 0.3, 2.4, 2.4, 0.4, rgb(90, 150, 200)) k.box(0, 2.4, 0.05, 1.5, 1.7, 0.2, rgb(255, 224, 150), nil, NEON) k.both(function(s) k.box(s * 1.5, 2.4, 0.1, 0.7, 2.3, 0.2, WHITE) k.egg(s * 0.6, 3.9, 0.1, 1, 0.6, 0.3, WHITE) end) k.box(0, 1.1, -0.1, 2.6, 0.3, 0.8, WHITE) k.both(function(s) k.box(s * 1, 0.5, 0.2, 0.24, 1, 0.24, rgb(150, 104, 64)) end) end, -- наличник на столбиках
		function(k) k.up(0, 0.9, 0, 1.8, 1.6, rgb(150, 104, 64)) k.up(0, 0.6, 0, 0.2, 1.75, rgb(96, 100, 116)) k.up(0, 1.4, 0, 0.2, 1.75, rgb(96, 100, 116)) k.up(0, 1.82, 0, 0.1, 1.4, rgb(110, 190, 230)) k.box(1.4, 1.4, 0.2, 0.14, 2.8, 0.14, rgb(196, 150, 96), turn(0, 0, -0.16)) end, -- бочка с водой
	},
	kitchen = {
		function(k) k.box(0, 0.2, 0.2, 3.2, 0.3, 1.2, rgb(196, 134, 84)) k.box(0, 2.4, 0.2, 3.2, 0.3, 1.2, rgb(196, 134, 84)) k.both(function(s) k.box(s * 1.5, 1.6, 0.2, 0.2, 3, 1.1, rgb(170, 110, 68)) end) for i = -1, 1 do k.up(i * 0.95, 0.9, 0, 1.1, 0.8, ({ rgb(255, 130, 150), WHITE, rgb(120, 200, 230) })[i + 2]) k.tube(i * 0.95, 3, 0.4, 0.2, 1, 1, ({ WHITE, rgb(140, 190, 240), WHITE })[i + 2], turn(0, pi / 2, 0)) end end, -- полка с посудой
		function(k) k.up(0, 1, 0, 2, 1.7, rgb(170, 220, 240)) k.up(0, 0.8, 0, 1.4, 1.5, rgb(236, 150, 90)) k.up(0, 2.1, 0, 0.3, 1.8, rgb(228, 88, 96)) end, -- банка варенья
		function(k) k.up(0, 0.9, 0, 1.8, 1.3, WHITE) k.both(function(s) k.box(s * 0.25, 2.4, 0, 0.16, 2, 0.16, rgb(190, 130, 80), turn(0, 0, s * -0.2)) end) k.egg(0.45, 3.4, 0, 0.7, 0.9, 0.3, rgb(190, 130, 80)) k.egg(-0.5, 3.4, 0, 0.6, 0.8, 0.5, rgb(200, 210, 224)) end, -- ложки в кружке
	},
	attic = {
		function(k) for i = 0, 2 do k.box(i % 2 * 0.2, 0.55 + i * 1.05, 0, 2.8 - i * 0.5, 1, 1.4, ({ rgb(150, 92, 66), rgb(86, 150, 146), rgb(200, 150, 90) })[i + 1]) k.box(i % 2 * 0.2, 0.55 + i * 1.05, -0.72, 0.5, 0.3, 0.1, GOLD) end end, -- чемоданы
		function(k) k.box(0, 2.3, 0.3, 2.6, 3, 0.3, rgb(214, 168, 92)) k.box(0, 2.3, 0.1, 2, 2.4, 0.2, rgb(120, 170, 210)) k.egg(0, 1.8, 0, 1.4, 1.2, 0.2, rgb(110, 160, 96)) k.egg(0.5, 2.9, 0, 0.5, 0.5, 0.2, GOLD) end, -- картина
		function(k) k.up(0, 0.1, 0, 0.3, 1.6, rgb(120, 80, 60)) k.up(0, 1.8, 0, 3.4, 0.2, rgb(150, 100, 70)) k.egg(0, 3.4, 0, 1.6, 1.4, 1.6, rgb(240, 196, 130), nil, NEON) k.both(function(s) k.egg(s * 0.7, 2.6, -0.1, 0.4, 0.9, 0.3, rgb(200, 80, 90)) end) end, -- торшер
	},
	mine = {
		function(k) k.both(function(s) k.box(s * 1.3, 2.2, 0.1, 0.5, 4.4, 0.6, rgb(150, 102, 72)) end) k.box(0, 4.5, 0.1, 3.6, 0.6, 0.7, rgb(130, 88, 62)) k.up(0, 3.8, 0, 0.8, 0.06, INK) k.egg(0, 3.2, 0, 0.8, 1, 0.8, GOLD, nil, NEON) end, -- крепь с лампой
		function(k) k.box(0, 1, 0, 2.4, 1.2, 1.4, rgb(110, 122, 148)) k.both(function(s) k.tube(s * 0.7, 0.4, -0.6, 0.3, 0.8, 0.8, INK, turn(0, pi / 2, 0)) end) for i = -1, 1 do k.box(i * 0.7, 1.8, 0, 0.7, 0.8, 0.7, ({ rgb(180, 120, 245), rgb(90, 225, 165), rgb(255, 120, 140) })[i + 2], turn(0.5, i, 0.5), NEON) end end, -- вагонетка
		function(k) k.up(0, 0.8, 0, 1.6, 1.3, rgb(140, 94, 66)) k.both(function(s) k.box(s * 0.3, 2.1, 0, 0.16, 2.4, 0.16, rgb(180, 130, 86), turn(0, 0, s * -0.2)) k.box(s * 0.55, 3.2, 0, 1.3, 0.24, 0.24, rgb(170, 180, 204), turn(0, 0, s * 0.3)) end) end, -- кирки в бочке
	},
	aul = {
		function(k) k.box(0, 2.4, 0.4, 2.8, 3.6, 0.2, rgb(176, 48, 56)) for i = 0, 2 do k.box(0, 1.3 + i * 1.1, 0.26, 0.8, 0.8, 0.12, if i % 2 == 0 then GOLD else rgb(60, 110, 140), turn(0, 0, pi / 4)) end k.box(0, 4.3, 0.3, 3.4, 0.24, 0.3, rgb(140, 96, 64)) end, -- ковёр
		function(k) for i = 0, 2 do local h = 1 + i % 2 * 0.6 k.egg((i - 1) * 1, h * 0.6, i % 2 * 0.3, 1, h * 1.2, 1, ({ rgb(200, 110, 74), rgb(226, 170, 100), rgb(110, 150, 160) })[i + 1]) k.up((i - 1) * 1, h * 1.25, i % 2 * 0.3, 0.4, 0.44, rgb(170, 90, 62)) end end, -- кувшины
		function(k) k.both(function(s) k.box(s * 1.3, 1.6, 0.2, 0.2, 3.2, 0.2, rgb(150, 104, 70)) end) k.box(0, 3.1, 0.2, 3, 0.16, 0.16, rgb(150, 104, 70)) for i = -2, 2 do k.egg(i * 0.5, 2.5 - i % 2 * 0.2, 0.2, 0.34, 1, 0.34, if i % 2 == 0 then rgb(214, 60, 54) else rgb(240, 200, 130)) end end, -- перцы сушатся
	},
	iceport = {
		function(k) for i = 0, 2 do k.up((i - 1) * 1.05, 0.8, 0, 1.6, 0.95, ({ rgb(66, 130, 190), rgb(224, 84, 78), rgb(240, 190, 90) })[i + 1]) k.egg((i - 1) * 1.05, 1.7, 0, 1.1, 0.4, 1.1, WHITE) end end, -- бочки под снегом
		function(k) k.box(0, 2.2, 0.3, 2.8, 2.8, 0.3, rgb(150, 104, 72)) k.tube(0, 2.4, 0, 0.4, 2, 2, WHITE, turn(0, pi / 2, 0)) for i = 0, 3 do k.box(cos(i * pi / 2) * 0.8, 2.4 + sin(i * pi / 2) * 0.8, -0.1, 0.6, 0.6, 0.36, rgb(228, 80, 74)) end k.tube(0, 2.4, -0.1, 0.42, 1.1, 1.1, rgb(150, 104, 72), turn(0, pi / 2, 0)) end, -- спасательный круг
		function(k) k.box(0, 0.7, 0, 2.6, 1.4, 1.4, rgb(176, 128, 84)) for i = -1, 1 do k.egg(i * 0.7, 1.5, 0, 0.9, 0.4, 0.4, rgb(150, 200, 226), turn(0, 0.6, 0)) end k.egg(0, 0.3, 0.9, 3.4, 1, 1, WHITE) end, -- ящик рыбы
	},
	volcano = {
		function(k) for i = -1, 1 do k.box(i * 1, 2, 0.2, 0.8, 3.8 - math.abs(i) * 0.5, 0.2, ({ rgb(255, 120, 100), rgb(70, 190, 180), GOLD })[i + 2], turn(-0.12, 0, 0)) k.egg(i * 1, 3.8 - math.abs(i) * 0.3, 0, 0.8, 1, 0.24, ({ rgb(255, 120, 100), rgb(70, 190, 180), GOLD })[i + 2]) end end, -- доски для волн
		function(k) k.box(0, 1.8, 0.2, 1.8, 3.6, 1, rgb(170, 110, 66)) k.both(function(s) k.egg(s * 0.45, 2.5, -0.35, 0.6, 0.8, 0.3, WHITE) k.egg(s * 0.45, 2.5, -0.5, 0.26, 0.3, 0.2, INK) end) k.box(0, 1.3, -0.35, 1.2, 0.6, 0.2, rgb(228, 90, 74)) k.box(0, 3.8, 0.2, 2.2, 0.4, 1.2, rgb(232, 192, 108)) end, -- тотем
		function(k) k.box(0, 0.6, 0, 2.4, 1.2, 1.2, rgb(196, 150, 86)) for i = 0, 3 do k.egg((i - 1.5) * 0.6, 1.4, i % 2 * 0.3, 0.8, 0.8, 0.8, ({ rgb(255, 176, 70), rgb(120, 180, 90), rgb(236, 100, 90), rgb(150, 96, 62) })[i + 1]) end end, -- фрукты
	},
	airport = {
		function(k) for i = 0, 3 do k.box((i % 2 - 0.5) * 1.3, 0.6 + i // 2 * 1.2, 0, 1.2, 1.1, 1, ({ rgb(232, 88, 80), rgb(84, 156, 232), GOLD, rgb(120, 190, 130) })[i + 1]) k.box((i % 2 - 0.5) * 1.3, 1.24 + i // 2 * 1.2, 0, 0.5, 0.2, 0.2, INK) end end, -- чемоданы
		function(k) k.box(0, 2.6, 0.3, 3, 2, 0.4, INK) for i = 0, 2 do k.box(-0.3, 3.2 - i * 0.6, 0.06, 1.7, 0.26, 0.1, if i == 1 then rgb(120, 240, 170) else GOLD, nil, NEON) k.egg(1.1, 3.2 - i * 0.6, 0.06, 0.3, 0.3, 0.12, WHITE, nil, NEON) end k.both(function(s) k.box(s * 1.2, 0.8, 0.3, 0.2, 1.7, 0.3, rgb(150, 160, 186)) end) end, -- табло
		function(k) k.up(0, 2, 0, 4, 0.2, WHITE) for i = 0, 2 do k.tube(0.6 + i * 0.7, 3.8 - i * 0.12, 0, 0.7, 1 - i * 0.2, 1 - i * 0.2, if i % 2 == 0 then rgb(255, 140, 70) else WHITE) end end, -- ветроуказатель
	},
	lunapark = {
		function(k) k.box(0, 0.8, 0, 2.6, 1.6, 1.2, rgb(240, 92, 110)) k.both(function(s) k.box(s * 1.2, 2.4, 0, 0.16, 1.8, 0.16, GOLD) end) for i = -2, 2 do k.box(i * 0.6, 3.5, -0.1, 0.6, 0.3, 1.8, if i % 2 == 0 then rgb(240, 92, 110) else WHITE) end for i = -1, 1 do k.egg(i * 0.7, 2, 0, 0.8, 0.8, 0.8, rgb(255, 180, 214)) end end, -- сладкая вата
		function(k) k.up(0, 0.3, 0, 0.6, 0.9, rgb(124, 92, 206)) for i = 0, 5 do k.egg(cos(i * 1.05) * 0.8, 3 + sin(i * 1.05) * 0.7, i % 2 * 0.4, 1, 1.2, 1, ({ rgb(255, 120, 130), GOLD, rgb(110, 200, 240) })[i % 3 + 1]) end k.up(0, 1.4, 0, 2, 0.08, WHITE) end, -- шарики
		function(k) k.up(0, 2, 0.2, 4, 0.5, rgb(124, 92, 206)) k.box(0, 1, 0.2, 1.8, 2, 0.8, rgb(124, 92, 206)) for i = 0, 3 do k.egg(0, 2.2 + i * 0.6, -0.1, 0.4, 0.4, 0.3, if i % 2 == 0 then GOLD else rgb(255, 146, 196), nil, NEON) end k.egg(0, 4.6, 0.2, 1, 1, 1, GOLD, nil, NEON) end, -- силомер
	},
}
Models.wall = wall

-- Окошко: рама, комната внутри, занавески. Жильца, свет и телевизор двигает DecorView.
-- frame: стены и рама, room: стена комнаты, cloth: занавески, roof: форма крыши
export type Nook = { frame: Color3, trim: Color3, room: Color3, cloth: Color3, roof: string, who: Color3 }
Models.nook = {
	dock = { frame = rgb(98, 114, 160), trim = rgb(255, 154, 53), room = rgb(70, 86, 130), cloth = rgb(120, 225, 255), roof = "flat", who = rgb(226, 232, 244) },
	moscow = { frame = rgb(226, 206, 172), trim = rgb(140, 66, 60), room = rgb(150, 110, 90), cloth = rgb(200, 70, 80), roof = "snow", who = rgb(255, 208, 168) },
	garden = { frame = rgb(246, 236, 214), trim = rgb(120, 176, 96), room = rgb(196, 160, 120), cloth = rgb(255, 170, 205), roof = "tent", who = rgb(170, 220, 130) },
	abyss = { frame = rgb(70, 126, 152), trim = rgb(255, 160, 150), room = rgb(44, 90, 120), cloth = rgb(120, 230, 210), roof = "dome", who = rgb(150, 230, 230) },
	village = { frame = rgb(176, 124, 78), trim = rgb(246, 240, 224), room = rgb(150, 100, 70), cloth = rgb(220, 90, 80), roof = "tent", who = rgb(255, 214, 170) },
	kitchen = { frame = rgb(238, 190, 130), trim = rgb(240, 110, 140), room = rgb(170, 110, 80), cloth = WHITE, roof = "dome", who = rgb(250, 230, 200) },
	attic = { frame = rgb(134, 90, 76), trim = rgb(90, 160, 150), room = rgb(96, 70, 90), cloth = rgb(236, 180, 100), roof = "tent", who = rgb(210, 160, 110) },
	mine = { frame = rgb(116, 100, 122), trim = rgb(170, 116, 76), room = rgb(70, 58, 92), cloth = rgb(180, 120, 245), roof = "flat", who = rgb(190, 170, 220) },
	aul = { frame = rgb(204, 182, 146), trim = rgb(64, 124, 134), room = rgb(150, 116, 84), cloth = rgb(180, 54, 60), roof = "flat", who = rgb(240, 200, 150) },
	iceport = { frame = rgb(60, 120, 166), trim = WHITE, room = rgb(120, 90, 80), cloth = rgb(228, 86, 80), roof = "snow", who = rgb(90, 110, 150) },
	volcano = { frame = rgb(202, 164, 92), trim = rgb(62, 176, 170), room = rgb(150, 100, 62), cloth = rgb(255, 130, 100), roof = "tent", who = rgb(120, 200, 130) },
	airport = { frame = rgb(240, 244, 250), trim = rgb(84, 156, 232), room = rgb(120, 140, 170), cloth = rgb(255, 170, 90), roof = "flat", who = rgb(255, 200, 110) },
	lunapark = { frame = rgb(124, 92, 206), trim = rgb(255, 212, 92), room = rgb(80, 58, 140), cloth = rgb(240, 92, 110), roof = "dome", who = rgb(230, 226, 250) },
} :: { [string]: Nook }

-- n решает, что в комнате: телевизор, кот, цветы с часами или ёлка огоньков.
function Models.room(k: any, o: Nook, n: number)
	k.box(0, 0.9, 0, 3.8, 1.8, 1.4, o.frame)
	k.box(0, 4.4, 0, 3.8, 0.8, 1.4, o.frame)
	k.both(function(s) k.box(s * 1.7, 2.9, 0, 0.4, 2.4, 1.4, o.frame) end)
	k.box(0, 2.9, 0.55, 3, 2.3, 0.2, o.room)
	k.box(0, 1.75, -0.6, 3.6, 0.24, 0.9, o.trim) -- подоконник
	k.box(0, 4.05, -0.72, 3.4, 0.2, 0.2, o.trim)
	k.box(0, 2.9, -0.66, 0.12, 2.2, 0.1, o.trim)
	if o.roof == "tent" then
		k.both(function(s) k.box(s * 1.1, 5.3, 0, 2.7, 0.3, 1.9, o.trim, turn(0, 0, s * -0.5)) end)
	elseif o.roof == "dome" then
		k.egg(0, 4.8, 0, 4, 2, 1.8, o.trim)
	else
		k.box(0, 4.95, 0, 4.3, 0.4, 1.9, o.trim)
		if o.roof == "snow" then k.egg(0, 5.2, 0, 4.3, 0.7, 1.9, WHITE) end
	end
	local kind = n % 4
	if kind == 0 then -- телевизор стоит к нам боком, экран светит в комнату
		k.box(-0.9, 2.3, 0.3, 0.9, 0.8, 0.3, INK)
	elseif kind == 1 then -- часы и полка
		k.tube(0.8, 3.4, 0.4, 0.1, 0.8, 0.8, WHITE, turn(0, pi / 2, 0)) k.box(0.8, 3.5, 0.32, 0.08, 0.3, 0.06, INK) k.box(-0.8, 3.3, 0.35, 1, 0.12, 0.3, o.trim) k.box(-0.9, 3.55, 0.35, 0.3, 0.4, 0.2, o.cloth)
	elseif kind == 2 then -- лампа и картина
		k.up(0.9, 3.7, 0.1, 0.5, 0.06, INK) k.egg(0.9, 3.4, 0.1, 0.6, 0.4, 0.4, GOLD, nil, NEON) k.box(-0.7, 3.2, 0.42, 0.9, 0.7, 0.1, o.cloth) k.box(-0.7, 3.2, 0.38, 0.6, 0.4, 0.08, o.who)
	else -- полка с банками
		for i = -1, 1 do k.up(i * 0.6 + 0.3, 3.4, 0.35, 0.4, 0.34, ({ o.cloth, o.trim, o.who })[i + 2]) end k.box(0.3, 3.15, 0.35, 2, 0.1, 0.3, o.trim)
	end
	-- Цветы на подоконнике
	for i = 0, 1 do
		k.up(1.1 - i * 0.6, 2, -0.75, 0.3, 0.36, o.frame:Lerp(INK, 0.25))
		k.egg(1.1 - i * 0.6, 2.35, -0.75, 0.42, 0.42, 0.42, if i == 0 then rgb(255, 140, 170) else GOLD)
	end
	k.both(function(s) k.g(if s < 0 then "L" else "R") k.box(s * 1.15, 2.95, -0.5, 0.75, 2.1, 0.12, o.cloth) end) -- занавески
end

function Models.cat(k: any, c: Color3) -- кот на подоконнике
	k.egg(0, 0.35, 0, 0.9, 0.6, 0.45, c)
	k.g("head") k.egg(-0.45, 0.65, -0.1, 0.5, 0.45, 0.45, c)
	for i = 0, 1 do k.egg(-0.6 + i * 0.28, 0.92, -0.08, 0.16, 0.26, 0.12, c) k.egg(-0.56 + i * 0.2, 0.68, -0.3, 0.1, 0.13, 0.06, INK) end
	k.g("tail") k.egg(0.5, 0, -0.1, 0.18, 0.8, 0.18, c)
end
function Models.tenant(k: any, o: Nook, n: number)
	k.egg(0, -0.7, 0, 0.8, 1.1, 0.4, o.cloth)
	k.egg(0, 0.05, 0, 0.8, 0.8, 0.5, o.who)
	k.both(function(s) k.egg(s * 0.18, 0.1, -0.24, 0.13, 0.17, 0.08, INK) end)
	if n % 3 == 0 then k.egg(0, 0.4, 0, 0.86, 0.36, 0.56, o.trim) elseif n % 3 == 1 then k.both(function(s) k.egg(s * 0.3, 0.42, 0, 0.26, 0.3, 0.26, o.trim) end) else k.up(0, 0.5, 0, 0.5, 0.5, INK) end
end

return Models
