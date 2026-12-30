-- Двери по теме карт из простых деталей: у точки доставки (Doorstep.luau) и на карточках уровней (UiMenu.luau).
local PetModel = require(script.Parent:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi = math.pi
local HINGE = Vector3.new(-1.25, 0, -0.3) -- петли двери

-- Двери. Лицо в -Z, порог на y = 0. Группа door открывается, когда посылку поймали.
local function basic(k, o)
	k.box(0, 2.35, 0.1, 3.7, 4.7, 0.5, o.frame)
	k.box(0, 2.05, -0.12, 2.7, 4.1, 0.3, o.inside or rgb(255, 226, 150), nil, M.Neon)
	k.g("door")
	k.box(0, 2.05, -0.32, 2.6, 4, 0.26, o.door)
	k.egg(0.9, 2, -0.52, 0.32, 0.32, 0.32, o.knob or rgb(255, 210, 90))
	k.g("body")
	k.box(0, 0.35, -1.9, 3, 0.1, 1.7, o.mat) -- коврик
end
local DOORS = {}
function DOORS.dock(k)
	basic(k, { frame = rgb(110, 130, 175), door = rgb(235, 240, 250), mat = rgb(255, 154, 53), inside = rgb(120, 230, 255) })
	k.both(function(s) k.box(s * 1.95, 2.35, -0.1, 0.22, 4.7, 0.5, rgb(90, 220, 255), nil, M.Neon) end)
	k.box(0, 4.95, -0.4, 4.2, 0.5, 1.2, rgb(255, 154, 53))
	k.g("door")
	k.tube(0, 2.9, -0.44, 0.14, 1.2, 1.2, rgb(60, 80, 130), turn(0, pi / 2, 0))
	k.tube(0, 2.9, -0.48, 0.14, 0.9, 0.9, rgb(120, 225, 255), turn(0, pi / 2, 0), M.Neon)
	k.box(0, 1, -0.47, 2.6, 0.3, 0.06, rgb(255, 154, 53))
end
function DOORS.moscow(k)
	basic(k, { frame = rgb(232, 214, 180), door = rgb(45, 120, 105), mat = rgb(190, 60, 70) })
	k.box(0, 5, -0.6, 4.6, 0.35, 1.9, rgb(120, 60, 60))
	k.egg(0, 5.25, -0.6, 4.7, 0.75, 2, rgb(250, 252, 255)) -- снег на козырьке
	k.egg(-2.3, 0.4, -0.8, 1.5, 0.9, 1.3, rgb(250, 252, 255))
	k.egg(2.3, 0.3, -0.6, 1.1, 0.7, 1, rgb(250, 252, 255))
	k.egg(1.55, 4.1, -0.7, 0.55, 0.7, 0.55, rgb(255, 225, 140), nil, M.Neon)
	k.g("door")
	for _, y in { 1.1, 2.9 } do k.box(0, y, -0.47, 1.7, 1.2, 0.08, rgb(65, 150, 130)) end
end
function DOORS.garden(k)
	local wood = rgb(150, 100, 60)
	k.tube(0, 2.3, 0.15, 0.6, 5, 5, wood, turn(0, pi / 2, 0)) -- круглая дверь
	k.tube(0, 2.3, -0.08, 0.3, 4.1, 4.1, rgb(255, 226, 150), turn(0, pi / 2, 0), M.Neon)
	k.g("door")
	k.tube(0, 2.3, -0.3, 0.26, 4, 4, rgb(105, 185, 90), turn(0, pi / 2, 0))
	k.egg(1.2, 2.2, -0.5, 0.35, 0.35, 0.35, rgb(255, 210, 90))
	k.g("body")
	for i = 0, 6 do -- цветы по кругу
		local a = pi * i / 6
		k.egg(math.cos(a) * 2.5, 2.3 + math.sin(a) * 2.5, -0.2, 0.85, 0.85, 0.5, ({ rgb(255, 130, 175), rgb(255, 225, 110), rgb(255, 255, 255) })[i % 3 + 1])
	end
	k.box(0, 0.35, -1.9, 3, 0.1, 1.7, rgb(200, 160, 100))
end
function DOORS.abyss(k)
	local shell = rgb(255, 175, 165)
	basic(k, { frame = rgb(60, 110, 140), door = rgb(250, 205, 180), mat = rgb(110, 220, 210), inside = rgb(130, 250, 230), knob = rgb(255, 255, 255) })
	for i = -2, 2 do -- ракушка сверху
		k.egg(i * 0.85, 5.2 - math.abs(i) * 0.3, -0.1, 1, 1.9, 0.8, if i % 2 == 0 then shell else rgb(255, 215, 200), turn(0, 0, i * -0.35))
	end
	k.both(function(s)
		k.egg(s * 2.2, 1, -0.3, 0.5, 2, 0.5, rgb(70, 210, 160), turn(0, 0, s * -0.15))
		k.egg(s * 2.5, 0.4, -0.7, 0.9, 0.7, 0.8, rgb(255, 120, 140))
	end)
end
function DOORS.village(k)
	basic(k, { frame = rgb(245, 235, 215), door = rgb(90, 140, 200), mat = rgb(200, 90, 70) })
	k.box(-1.2, 5.2, -0.4, 3.2, 0.35, 1.9, rgb(185, 75, 55), turn(0, 0, 0.5)) -- крыша
	k.box(1.2, 5.2, -0.4, 3.2, 0.35, 1.9, rgb(205, 90, 65), turn(0, 0, -0.5))
	k.up(2.4, 0.5, -0.8, 0.9, 1, rgb(200, 110, 70)) -- горшок с цветком
	k.egg(2.4, 1.5, -0.8, 0.9, 0.9, 0.9, rgb(255, 205, 70))
	k.egg(2.4, 1.5, -1.2, 0.4, 0.4, 0.2, rgb(120, 75, 45))
	k.g("door")
	for x = -1, 1 do k.box(x * 0.8, 2.05, -0.47, 0.1, 3.8, 0.06, rgb(65, 110, 165)) end
end
function DOORS.kitchen(k)
	basic(k, { frame = rgb(200, 130, 75), door = rgb(235, 175, 105), mat = rgb(255, 245, 225), knob = rgb(230, 60, 80) }) -- печенье с глазурью
	for i = -3, 3 do k.egg(i * 0.62, 4.85 - (i % 2) * 0.12, -0.25, 0.8, 0.9, 0.75, rgb(255, 250, 245)) end
	k.both(function(s) k.egg(s * 1.85, 2.4, -0.15, 0.4, 0.4, 0.4, if s < 0 then rgb(110, 205, 255) else rgb(255, 130, 175)) k.egg(s * 1.85, 1.1, -0.15, 0.4, 0.4, 0.4, rgb(255, 210, 90)) end)
	k.g("door")
	for _, d in { { -0.6, 3 }, { 0.5, 1.2 }, { -0.4, 0.8 }, { 0.6, 3.3 } } do k.egg(d[1], d[2], -0.46, 0.45, 0.45, 0.16, rgb(95, 55, 35)) end
end
-- Домик часов с кукушкой: циферблат на полночь, шишки-гири
function DOORS.attic(k)
	local wood, dark = rgb(150, 98, 74), rgb(100, 64, 60)
	basic(k, { frame = wood, door = rgb(72, 150, 145), mat = rgb(200, 80, 78), inside = rgb(255, 214, 140) })
	k.box(-1.2, 5.6, -0.2, 3.2, 0.35, 1.8, dark, turn(0, 0, 0.55)) -- крыша
	k.box(1.2, 5.6, -0.2, 3.2, 0.35, 1.8, dark, turn(0, 0, -0.55))
	k.box(0, 5, 0.1, 2.4, 1.1, 0.6, wood)
	k.tube(0, 4.95, -0.24, 0.16, 1.6, 1.6, rgb(255, 205, 100), turn(0, pi / 2, 0))
	k.tube(0, 4.95, -0.3, 0.16, 1.32, 1.32, rgb(255, 246, 222), turn(0, pi / 2, 0))
	k.box(0, 5.2, -0.4, 0.12, 0.5, 0.06, dark)
	k.box(0.03, 5.12, -0.43, 0.1, 0.36, 0.06, rgb(200, 80, 78), turn(0, 0, -0.3))
	k.both(function(s) -- гири на цепочках
		k.up(s * 2.25, 3.6 - s * 0.4, -0.3, 2.6, 0.08, rgb(255, 205, 100))
		k.egg(s * 2.25, 2.1 - s * 0.8, -0.3, 0.55, 1.1, 0.55, dark)
	end)
	k.g("door")
	k.egg(0, 2.9, -0.48, 0.7, 0.62, 0.1, rgb(255, 205, 100))
	k.egg(0, 1.5, -0.48, 1.3, 1.3, 0.1, rgb(95, 178, 170))
end
-- Иглу: снежные кирпичи дугой, дверца со снежинкой, сбоку полосатый буёк
function DOORS.iceport(k)
	local snow, ice = rgb(244, 249, 255), rgb(160, 218, 242)
	basic(k, { frame = ice, door = rgb(226, 92, 84), mat = rgb(66, 160, 170), inside = rgb(255, 218, 140) })
	k.egg(0, 2.4, 0.9, 5.4, 5.8, 2.2, rgb(214, 232, 248))
	for i = 0, 8 do
		local a = pi * i / 8
		k.box(math.cos(a) * 2.5, 2.4 + math.sin(a) * 2.7, -0.1, 1.05, 1.05, 1, if i % 2 == 0 then snow else ice, turn(0, 0, a))
	end
	k.both(function(s) k.box(s * 2.35, 1, -0.1, 1, 2, 1, if s < 0 then snow else ice) end)
	k.egg(3.4, 0.6, -0.8, 1.2, 1.1, 1.2, rgb(226, 92, 84))
	k.up(3.4, 1.4, -0.8, 0.8, 0.6, snow)
	k.egg(3.4, 2, -0.8, 0.5, 0.5, 0.5, rgb(255, 220, 130), nil, M.Neon)
	k.g("door")
	for j = 0, 2 do k.box(0, 2.6, -0.48, 1.4, 0.2, 0.08, snow, turn(0, 0, j * pi / 3)) end
end
-- Хижина: бамбук, соломенная крыша, на двери солнце, сбоку факел
function DOORS.volcano(k)
	local straw, bamboo = rgb(232, 192, 108), rgb(206, 170, 92)
	basic(k, { frame = bamboo, door = rgb(62, 176, 170), mat = rgb(226, 86, 74), inside = rgb(255, 216, 130) })
	k.both(function(s)
		k.up(s * 1.95, 2.5, -0.15, 5, 0.55, rgb(180, 142, 76))
		k.box(s * 1.25, 5.3, -0.3, 3.4, 0.5, 2, straw, turn(0, 0, s * -0.45))
		for i = 0, 3 do k.egg(s * (0.7 + i * 0.65), 5.1 - i * 0.3, -1.3, 0.6, 1, 0.4, if i % 2 == 0 then straw else rgb(214, 170, 88)) end
	end)
	k.up(2.9, 1.3, -0.6, 2.6, 0.35, rgb(150, 102, 66))
	k.egg(2.9, 3.1, -0.6, 0.75, 1.2, 0.75, rgb(255, 150, 50), nil, M.Neon)
	k.g("door")
	k.egg(0, 2.6, -0.48, 1, 1, 0.1, rgb(255, 208, 86))
	for i = 0, 7 do k.box(math.cos(i * pi / 4) * 0.78, 2.6 + math.sin(i * pi / 4) * 0.78, -0.48, 0.36, 0.14, 0.08, rgb(255, 208, 86), turn(0, 0, i * pi / 4)) end
end
-- Люк самолёта: круглый проём, трап, иллюминатор и крылья
function DOORS.airport(k)
	local white, blue, orange = rgb(250, 250, 252), rgb(84, 156, 232), rgb(255, 154, 72)
	basic(k, { frame = white, door = blue, mat = rgb(232, 88, 80), inside = rgb(255, 236, 170) })
	k.egg(0, 4.7, 0.1, 3.8, 1.8, 0.8, white)
	k.box(0, 4.75, -0.2, 4.4, 0.4, 0.5, orange)
	k.both(function(s)
		for i = 0, 2 do k.egg(s * (2.5 + i * 0.5), 3.9 - i * 0.5, 0.1, 2 - i * 0.3, 0.6, 0.4, if i % 2 == 0 then white else rgb(190, 224, 250), turn(0, 0, s * (0.5 - i * 0.2))) end
		k.up(s * 1.75, 1, -2, 1.9, 0.16, rgb(170, 184, 208))
		k.egg(s * 1.75, 2.1, -2, 0.4, 0.4, 0.4, orange, nil, M.Neon)
	end)
	k.g("door")
	k.tube(0, 2.9, -0.44, 0.14, 1.3, 1.3, white, turn(0, pi / 2, 0))
	k.tube(0, 2.9, -0.48, 0.14, 0.95, 0.95, rgb(170, 230, 255), turn(0, pi / 2, 0), M.Neon)
	k.box(0, 1.2, -0.47, 2.6, 0.35, 0.06, white)
end
-- Вход в шатёр: полосатая крыша, шторы, лампочки по арке, звезда на двери
function DOORS.mine(k)
	local wood, dark = rgb(150, 100, 70), rgb(84, 62, 74)
	basic(k, { frame = wood, door = rgb(120, 92, 170), mat = rgb(90, 86, 112), inside = rgb(214, 180, 255) })
	k.box(0, 5.35, -0.15, 5.4, 0.8, 1.3, dark) -- балка крепи
	k.both(function(s)
		k.box(s * 2.3, 2.6, -0.15, 0.7, 5.2, 1.1, wood)
		k.box(s * 1.85, 4.7, -0.3, 0.4, 1.7, 0.4, dark, turn(0, 0, s * 0.75))
		for i = 0, 2 do k.box(s * (2.7 + i * 0.3), 0.7 - i * 0.1, -0.3 + i * 0.3, 0.5, 1.7 - i * 0.4, 0.5, ({ rgb(180, 120, 245), rgb(90, 225, 165), rgb(255, 110, 130) })[i + 1], turn(0, 0.6, s * -0.35)) end
	end)
	k.egg(0, 5.3, -0.95, 0.7, 0.8, 0.5, rgb(255, 220, 130), nil, M.Neon) -- лампа
end
function DOORS.aul(k)
	local stone, light = rgb(196, 172, 138), rgb(224, 204, 170)
	basic(k, { frame = stone, door = rgb(52, 124, 132), mat = rgb(176, 48, 56), inside = rgb(255, 214, 150) })
	for i = 0, 6 do -- каменная арка
		local a = i * pi / 6
		k.box(math.cos(a) * 2.2, 4.5 + math.sin(a) * 1.5, -0.1, 0.95, 0.85, 1.2, if i % 2 == 0 then stone else light, turn(0, 0, a + pi / 2))
	end
	k.both(function(s) for i = 0, 3 do k.box(s * 2.35, 0.55 + i * 1.08, -0.1, 1, 1, 1.2, if i % 2 == 0 then light else stone) end end)
	k.tube(0, 5.1, -0.4, 0.16, 1, 1, rgb(236, 176, 84), turn(0, pi / 2, 0)) -- медный щит
end
function DOORS.lunapark(k)
	local red, cream, violet = rgb(240, 92, 110), rgb(255, 246, 232), rgb(120, 88, 200)
	basic(k, { frame = violet, door = rgb(255, 212, 92), mat = red, inside = rgb(255, 214, 240) })
	for i = -3, 3 do k.box(i * 0.68, 5.35 - math.abs(i) * 0.24, -0.5, 0.7, 1.3, 1.9, if i % 2 == 0 then red else cream, turn(0.25, 0, 0)) end
	k.egg(0, 6.3, -0.4, 0.6, 0.6, 0.6, rgb(255, 236, 150), nil, M.Neon)
	k.both(function(s)
		k.egg(s * 1.75, 2.8, -0.45, 0.7, 4.2, 0.6, red)
		k.egg(s * 1.6, 1.5, -0.5, 0.8, 0.3, 0.7, rgb(255, 212, 92))
		for i = 0, 3 do k.egg(s * 2.1, 1 + i * 1.05, -0.35, 0.34, 0.34, 0.34, if i % 2 == 0 then rgb(255, 236, 150) else rgb(255, 146, 196), nil, M.Neon) end
	end)
	k.g("door")
	for i = 0, 4 do k.egg(math.sin(i * pi * 0.4) * 0.4, 2.7 + math.cos(i * pi * 0.4) * 0.4, -0.48, 0.42, 0.95, 0.1, violet, turn(0, 0, -i * pi * 0.4)) end
end

local DoorModel = {}

-- id: карта. Группу door поворачивает PetModel.place.
function DoorModel.new(id: string): PetModel.Body
	local body = PetModel.make("Door", DOORS[id] or DOORS.dock)
	body.pivots = { door = HINGE }
	return body
end

return DoorModel
