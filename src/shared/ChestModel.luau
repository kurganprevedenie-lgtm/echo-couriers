-- Сундуки: у каждой карты свой, плюс золотой. Собраны из тех же деталей, что и питомцы.
local PetModel = require("./PetModel")

local M = Enum.Material
local rgb = Color3.fromRGB
local turn = CFrame.Angles
local GOLD, WHITE = rgb(255, 200, 70), rgb(250, 250, 255)

local ChestModel = {}

-- Главный цвет сундука: им светится комната.
ChestModel.glow = {
	dock = rgb(90, 220, 255), moscow = rgb(255, 90, 90), garden = rgb(130, 235, 120),
	abyss = rgb(60, 230, 210), village = rgb(255, 190, 110), kitchen = rgb(255, 160, 200), attic = rgb(170, 150, 255), iceport = rgb(140, 230, 255), volcano = rgb(255, 140, 60), airport = rgb(120, 200, 255), lunapark = rgb(200, 130, 255), gold = rgb(255, 214, 80),
}

-- Ящик с крышкой. Передняя стенка смотрит в -Z.
local function box(k, o)
	k.box(0, 1.1, 0, 4.4, 2.2, 3, o.color, nil, o.material)
	k.box(0, 0.2, 0, 4.7, 0.4, 3.3, o.trim, nil, o.trimMaterial)
	for _, x in { -1.75, 1.75 } do
		k.box(x, 1.15, 0, 0.42, 2.25, 3.16, o.trim, nil, o.trimMaterial)
	end
	k.box(0, 2.16, 0, 3.9, 0.1, 2.5, o.light, nil, M.Neon) -- свет внутри, виден, когда крышка открыта
	k.g("lid")
	k.tube(0, 2.25, 0, 4.4, 3, 3, o.color, nil, o.material)
	for _, x in { -1.75, 1.75 } do
		k.tube(x, 2.25, 0, 0.44, 3.18, 3.18, o.trim, nil, o.trimMaterial)
	end
	k.box(0, 2.2, 0, 4.6, 0.24, 3.24, o.trim, nil, o.trimMaterial)
	k.box(0, 2.05, -1.66, 0.9, 1, 0.24, GOLD, nil, M.Metal)
	k.egg(0, 1.95, -1.8, 0.3, 0.42, 0.16, rgb(40, 34, 40))
end

local builds: { [string]: (any) -> () } = {}
function builds.dock(k)
	local steel, blue = rgb(206, 216, 234), rgb(70, 96, 190)
	box(k, { color = steel, trim = blue, light = rgb(120, 240, 255), material = M.SmoothPlastic })
	for _, x in { -0.9, 0.9 } do
		k.tube(x, 2.25, 0, 0.16, 3.08, 3.08, rgb(90, 240, 255), nil, M.Neon)
	end
	k.up(0, 4.1, 0, 0.8, 0.16, blue)
	k.egg(0, 4.6, 0, 0.45, 0.45, 0.45, rgb(255, 90, 110), nil, M.Neon)
	k.g("body")
	k.box(0, 0.9, -1.55, 2.4, 0.22, 0.1, rgb(90, 240, 255), nil, M.Neon)
	for _, x in { -2.3, 2.3 } do
		k.egg(x, 1.2, 0, 0.7, 1.1, 1.1, blue)
	end
end
function builds.moscow(k)
	local red = rgb(206, 38, 52)
	box(k, { color = red, trim = GOLD, light = rgb(255, 230, 140), trimMaterial = M.Metal })
	for i, x in { -1.05, 1.05 } do
		PetModel.flower(k, x, 3.2, -1.05, 0.9, if i == 1 then rgb(255, 130, 160) else rgb(90, 150, 255), turn(0.8, 0, 0))
	end
	k.up(0, 3.9, 0, 0.4, 0.8, GOLD, M.Metal)
	k.egg(0, 4.5, 0, 1, 1.05, 1, rgb(60, 160, 130)) -- купол-луковка
	k.egg(0, 5.1, 0, 0.3, 0.7, 0.3, GOLD, nil, M.Metal)
	k.g("body")
	PetModel.flower(k, -1.05, 1, -1.54, 0.95, rgb(255, 214, 90))
	PetModel.flower(k, 1.05, 1, -1.54, 0.95, rgb(255, 214, 90))
	for _, x in { -1.8, 1.8 } do
		k.egg(x, 0.1, -1.2, 0.7, 0.5, 0.7, GOLD, nil, M.Metal)
	end
end
function builds.garden(k)
	box(k, { color = rgb(166, 112, 68), trim = rgb(88, 160, 84), light = rgb(230, 255, 150), material = M.Wood })
	local colors = { rgb(255, 120, 170), rgb(255, 214, 90), rgb(180, 140, 255), rgb(255, 150, 90), rgb(120, 200, 255) }
	for i = 1, 5 do
		local a = (i - 3) * 0.36
		PetModel.flower(k, (i - 3) * 0.75, 3.72 - math.abs(a) * 0.35, -0.55, 0.95, colors[i], turn(1, 0, 0))
		k.egg((i - 3) * 0.75 + 0.3, 3.55, 0.35, 0.8, 0.14, 0.5, rgb(90, 176, 90), turn(0.2, i, 0))
	end
	k.g("body")
	for i = 0, 6 do
		k.egg(-2.1 + i * 0.7, 0.35 + (i % 2) * 0.25, -1.7, 0.85, 0.7, 0.4, if i % 2 == 0 then rgb(90, 176, 90) else rgb(120, 200, 100))
	end
end
function builds.abyss(k)
	box(k, { color = rgb(40, 110, 124), trim = rgb(196, 150, 90), light = rgb(130, 255, 230), trimMaterial = M.Metal, material = M.Slate })
	for i, a in { { -1, 3.55, -0.5 }, { 1.1, 3.6, 0.1 }, { 0.2, 3.75, 0.2 } } do
		k.egg(a[1], a[2], a[3], 0.7, 0.4, 0.7, ({ rgb(255, 170, 150), rgb(250, 240, 220), rgb(200, 150, 255) })[i])
	end
	k.g("body")
	for i = -1, 1, 2 do
		for j = 0, 2 do -- водоросли
			k.egg(i * (2.4 + j * 0.2), 0.9 + j * 0.3, -1 + j * 0.8, 0.24, 1.9 + j * 0.5, 0.3, rgb(60, 180, 120), turn(0, 0, i * -0.16))
		end
	end
	k.egg(-1, 0.85, -1.6, 0.7, 0.7, 0.36, rgb(250, 240, 246)) -- жемчужина
	k.egg(1.1, 0.6, -1.6, 0.95, 0.75, 0.36, rgb(255, 170, 150))
end
function builds.village(k)
	box(k, { color = rgb(70, 130, 196), trim = rgb(240, 226, 196), light = rgb(255, 226, 150), material = M.WoodPlanks })
	k.box(0, 3.78, 0, 2.6, 0.12, 2, rgb(255, 250, 240)) -- бабушкина салфетка
	for i = -2, 2 do
		k.egg(i * 0.55, 3.72, -1, 0.5, 0.14, 0.5, rgb(255, 250, 240))
	end
	k.egg(0, 4.2, 0, 1, 0.9, 1, rgb(226, 90, 90)) -- клубок
	k.egg(0, 4.2, 0, 1.04, 0.24, 1.04, rgb(255, 150, 140), turn(0.5, 0, 0.4))
	k.g("body")
	PetModel.flower(k, -0.95, 1.05, -1.54, 0.9, rgb(230, 70, 80))
	PetModel.flower(k, 0.95, 1.05, -1.54, 0.9, rgb(230, 70, 80))
end
-- Жестяная банка печенья: в горошек, на крышке пончик
function builds.kitchen(k)
	box(k, { color = rgb(255, 236, 208), trim = rgb(226, 84, 96), light = rgb(255, 214, 150) })
	for i = 0, 9 do -- пончик из колечка
		local a = i / 10 * math.pi * 2
		k.egg(math.cos(a) * 0.52, 4.05, math.sin(a) * 0.52, 0.62, 0.55, 0.62, rgb(224, 160, 92))
		k.egg(math.cos(a) * 0.52, 4.2, math.sin(a) * 0.52, 0.6, 0.42, 0.6, rgb(255, 130, 180))
	end
	for i, c in { rgb(120, 220, 255), rgb(255, 230, 100), WHITE, rgb(150, 240, 150), rgb(120, 220, 255) } do
		k.box(math.cos(i * 1.3) * 0.52, 4.43, math.sin(i * 1.3) * 0.52, 0.08, 0.08, 0.26, c, turn(0, i, 0))
	end
	k.g("body")
	for i = 0, 7 do -- горошек
		k.egg(-1.2 + i % 4 * 0.8, 0.75 + i // 4 * 0.75, -1.52, 0.34, 0.34, 0.08, rgb(255, 160, 190))
	end
	for i, x in { -1.6, -0.5, 1.5 } do -- печенье рядом
		k.up(x, 0.12 + i % 2 * 0.1, -2.1, 0.2, 0.85, rgb(214, 150, 84))
		k.egg(x + 0.12, 0.26 + i % 2 * 0.1, -2.15, 0.18, 0.1, 0.18, rgb(90, 52, 36))
	end
end
-- Старый сундук: ремни, наклейки, на крышке мишка и кубик
function builds.attic(k)
	local leather, strap = rgb(166, 102, 70), rgb(96, 58, 52)
	box(k, { color = leather, trim = strap, light = rgb(205, 190, 255) })
	k.box(0, 3.78, 0, 1.5, 0.16, 0.5, strap) -- ручка
	k.box(-1.05, 4.05, 0.1, 0.95, 0.95, 0.95, rgb(80, 165, 160), turn(0, 0.4, 0))
	k.box(-1.05, 4.05, 0.1, 0.6, 0.6, 1.02, rgb(250, 232, 196), turn(0, 0.4, 0))
	local bear = rgb(214, 158, 104)
	k.egg(0.95, 4.05, 0.1, 0.95, 0.95, 0.85, bear)
	k.egg(0.95, 4.8, 0, 0.95, 0.85, 0.85, bear)
	k.both(function(s)
		k.egg(0.95 + s * 0.36, 5.2, 0.05, 0.36, 0.36, 0.22, bear)
		k.egg(0.95 + s * 0.17, 4.9, -0.4, 0.13, 0.15, 0.08, rgb(40, 34, 40))
		k.egg(0.95 + s * 0.42, 3.85, -0.35, 0.4, 0.4, 0.6, bear)
	end)
	k.egg(0.95, 4.68, -0.42, 0.42, 0.32, 0.2, rgb(250, 226, 186))
	k.egg(0.95, 4.74, -0.52, 0.14, 0.1, 0.08, rgb(40, 34, 40))
	k.g("body")
	for i, c in { rgb(255, 205, 90), rgb(110, 180, 235), rgb(240, 120, 110) } do -- наклейки из поездок
		k.box(-1.95 + i * 0.98, 0.95 + i % 2 * 0.35, -1.52, 0.72, 0.6, 0.06, c, turn(0, 0, i * 0.5 - 1))
		k.egg(-1.95 + i * 0.98, 0.95 + i % 2 * 0.35, -1.56, 0.36, 0.36, 0.06, WHITE)
	end
	for _, x in { -2.2, 2.2 } do
		for _, y in { 0.35, 1.9 } do k.egg(x, y, -1.45, 0.5, 0.5, 0.5, GOLD, nil, M.Metal) end
	end
end
-- Морской рундук во льду: канаты, спасательный круг, на крышке пингвинёнок
function builds.iceport(k)
	local blue, rope = rgb(74, 126, 184), rgb(238, 214, 164)
	box(k, { color = blue, trim = rgb(236, 244, 252), light = rgb(170, 240, 255) })
	k.egg(-0.9, 3.75, 0, 2.2, 0.5, 1.9, WHITE) -- снег на крышке
	k.egg(0.7, 4.35, 0, 1.15, 1.35, 1.05, rgb(44, 62, 110))
	k.egg(0.7, 4.25, -0.2, 0.85, 1.05, 0.8, WHITE)
	k.both(function(s)
		k.egg(0.7 + s * 0.2, 4.62, -0.55, 0.15, 0.18, 0.08, rgb(34, 34, 46))
		k.egg(0.7 + s * 0.62, 4.3, 0, 0.24, 0.75, 0.45, rgb(44, 62, 110), turn(0, 0, s * 0.4))
	end)
	k.egg(0.7, 4.45, -0.66, 0.26, 0.16, 0.3, rgb(255, 160, 60))
	k.g("body")
	for i = 0, 11 do -- спасательный круг
		local a = i * math.pi / 6
		k.egg(math.cos(a) * 0.72, 1.05 + math.sin(a) * 0.72, -1.62, 0.46, 0.46, 0.34, if i // 2 % 2 == 0 then rgb(226, 84, 76) else WHITE)
	end
	for i, x in { -1.75, 1.75 } do
		k.up(x + (i - 1.5) * 1.3, 0.3, -1.5, 0.5, 0.9, rope)
		k.box(x + (i - 1.5) * 1.6, 0.5, -0.6, 0.9, 1.4, 0.9, rgb(170, 226, 248), turn(0.1, i, 0.2))
	end
end
-- Каменный сундук вулкана: трещины с лавой, на крышке маленький вулкан с пальмой
function builds.volcano(k)
	local rock, lava = rgb(104, 88, 100), rgb(255, 124, 44)
	box(k, { color = rock, trim = rgb(196, 148, 84), light = rgb(255, 176, 80), material = M.Slate })
	for i = 0, 2 do k.up(-0.3, 3.85 + i * 0.4, 0, 0.42, 1.9 - i * 0.45, if i % 2 == 0 then rgb(124, 104, 112) else rock) end
	k.up(-0.3, 4.95, 0, 0.16, 0.75, lava, M.Neon)
	k.up(1.1, 4.3, 0.1, 1.1, 0.22, rgb(156, 106, 70))
	for i = 0, 4 do k.egg(1.1 + math.cos(i * 1.257) * 0.42, 4.85, 0.1 + math.sin(i * 1.257) * 0.42, 0.95, 0.16, 0.34, rgb(80, 164, 92), turn(0, -i * 1.257, 0)) end
	k.g("body")
	for i, c in { { -1, 0.9, 0.5 }, { -0.55, 1.35, -0.7 }, { 0.6, 0.75, -0.4 }, { 1.05, 1.3, 0.6 } } do -- трещины
		k.box(c[1], c[2], -1.52, 0.16, 1, 0.08, if i % 2 == 0 then rgb(255, 190, 80) else lava, turn(0, 0, c[3]), M.Neon)
	end
	for _, x in { -2.1, 2.1 } do
		k.egg(x, 0.3, -1.4, 1, 0.8, 0.9, rgb(122, 104, 112))
		k.egg(x * 1.12, 0.35, -0.4, 0.8, 0.7, 0.8, rock)
	end
end
-- Чемодан путешественника: наклейки из разных мест, ручка, крылышки по бокам
function builds.airport(k)
	local blue, trim = rgb(74, 146, 224), rgb(250, 236, 204)
	box(k, { color = blue, trim = trim, light = rgb(190, 236, 255) })
	k.tube(0, 4.35, 0, 1.7, 0.36, 0.36, rgb(170, 110, 70))
	k.both(function(s) k.box(s * 0.75, 4.05, 0, 0.3, 0.7, 0.36, rgb(170, 110, 70)) end)
	k.tube(0, 3.55, -0.92, 0.12, 0.95, 0.95, rgb(255, 208, 84), turn(0, math.pi / 2, 0) * turn(0, 0, 0.7))
	k.g("body")
	k.tube(-1, 1.15, -1.52, 0.1, 1.05, 1.05, rgb(255, 154, 72), turn(0, math.pi / 2, 0)) -- наклейки
	k.egg(-1, 1.15, -1.6, 0.6, 0.2, 0.08, WHITE, turn(0, 0, 0.5))
	k.box(1, 1.3, -1.53, 1.1, 0.75, 0.08, rgb(110, 206, 150), turn(0, 0, 0.2))
	k.egg(1, 1.3, -1.6, 0.4, 0.4, 0.08, rgb(232, 88, 80))
	k.both(function(s)
		for i = 0, 2 do k.egg(s * (2.7 + i * 0.35), 1.5 + i * 0.35, 0.2, 0.5, 0.42, 2 - i * 0.4, WHITE, turn(0.3, 0, s * (0.5 + i * 0.2))) end
		k.egg(s * 1.6, -0.02, -1.2, 0.6, 0.5, 0.6, rgb(60, 66, 90))
	end)
end
-- Сундук фокусника: звёзды, цилиндр на крышке, из него выглядывают кроличьи уши
function builds.lunapark(k)
	local violet, star = rgb(104, 74, 190), rgb(255, 236, 150)
	box(k, { color = violet, trim = GOLD, light = rgb(255, 190, 250) })
	k.up(0, 3.85, 0, 0.18, 2, rgb(44, 40, 70))
	k.up(0, 4.5, 0, 1.2, 1.3, rgb(44, 40, 70))
	k.up(0, 4.15, 0, 0.3, 1.36, rgb(240, 92, 110))
	k.both(function(s)
		k.egg(s * 0.28, 5.6, 0, 0.36, 1.3, 0.28, WHITE, turn(0, 0, s * -0.2))
		k.egg(s * 0.28, 5.6, -0.12, 0.18, 0.95, 0.14, rgb(255, 160, 190), turn(0, 0, s * -0.2))
	end)
	k.g("body")
	for i, p in { { -1, 0.9 }, { 1, 1.3 }, { 0, 0.65 } } do
		for j = 0, 1 do k.box(p[1], p[2], -1.54, 0.85 - i % 2 * 0.2, 0.2, 0.08, star, turn(0, 0, j * math.pi / 2 + i * 0.3), M.Neon) end
	end
	k.both(function(s) k.egg(s * 2.35, 1.2, 0, 0.6, 1.2, 1.2, rgb(240, 92, 110)) k.egg(s * 2.5, 1.2, 0, 0.5, 0.6, 0.6, star) end)
end
function builds.gold(k)
	box(k, { color = GOLD, trim = rgb(214, 130, 40), light = rgb(255, 255, 210), material = M.Metal, trimMaterial = M.Metal })
	local gems = { rgb(255, 70, 110), rgb(90, 200, 255), rgb(120, 255, 150) }
	for i = 1, 3 do
		k.egg((i - 2) * 1.05, 3.3, -1.12, 0.5, 0.5, 0.3, gems[i], turn(0.8, 0, 0), M.Neon)
	end
	PetModel.crown(k, 3.95, 0, 1.6)
	k.g("body")
	for i = 1, 3 do
		k.egg((i - 2) * 1.05, 0.95, -1.56, 0.55, 0.55, 0.26, gems[4 - i], nil, M.Neon)
	end
	for i = 0, 8 do
		k.egg(-2 + i * 0.5, 0.1, -2 - (i % 3) * 0.3, 0.5, 0.14, 0.5, GOLD, turn(0.2, 0, i), M.Metal)
	end
end

function ChestModel.new(id: string, scale: number?)
	local body = PetModel.make(id, builds[id], scale)
	body.pivots = { lid = Vector3.new(0, 2.2, 1.5) }
	ChestModel.pose(body, CFrame.identity, 0)
	return body
end

-- open: от 0 (закрыт) до 1 (крышка откинута).
function ChestModel.pose(body, at: CFrame, open: number, grow: number?)
	PetModel.place(body, at, { lid = turn(open * 1.9, 0, 0) }, grow)
end

return ChestModel
