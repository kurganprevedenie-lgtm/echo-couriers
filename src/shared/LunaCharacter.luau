-- Персонажи карты «Луна-парк на Луне», собраны из обычных деталей.
-- Имена деталей объяснены в CharacterKit.luau, танцы в LunaDances.luau.
local Kit = require(script.Parent:WaitForChild("CharacterKit"))
local M = Enum.Material
local rgb = Color3.fromRGB
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, YELLOW, RED = rgb(250, 248, 252), rgb(40, 36, 60), rgb(255, 212, 92), rgb(236, 84, 100)
local ORANGE, BLUE, VIOLET, MINT = rgb(255, 156, 76), rgb(90, 146, 236), rgb(134, 98, 214), rgb(108, 216, 188)
local PINK, STEEL, WOOD, GREEN = rgb(255, 150, 192), rgb(180, 190, 214), rgb(168, 116, 78), rgb(110, 196, 110)

local make: { [string]: (k: any) -> () } = {}

local function mouth(k, y, z, w, color)
	k.egg("Head", C(0, y, z), V(w, 0.17, 0.2), color or INK)
end

-- Кролик Луник: белый, в шлеме-пузыре, уши торчат наружу, в лапе морковка
function make.lunik(k)
	k.feet(0.55, 1.2, WHITE)
	k.egg("Body", C(0, 1.9, 0), V(2.4, 2.8, 2), rgb(216, 224, 246))
	k.tube("Body", C(0, 1.5, 0), 2.45, 0.35, ORANGE)
	k.box("Body", C(0, 2.2, -0.98), V(0.9, 0.6, 0.16), BLUE)
	k.both(function(s) k.ball("Body", s * 0.24, 2.2, -1.08, 0.22, if s < 0 then RED else GREEN, M.Neon) end)
	k.ball("Body", 0, 1.3, 1.1, 0.8, WHITE)
	k.egg("Head", C(0, 4, 0), V(2.2, 2, 1.9), WHITE)
	k.face(4.1, -0.86, 0.5, 0.54)
	k.egg("Head", C(0, 3.78, -0.98), V(0.3, 0.2, 0.2), PINK)
	mouth(k, 3.52, -0.92, 0.42)
	k.tube("Head", C(0, 3.1, 0), 2, 0.3, ORANGE)
	k.both(function(s)
		k.egg("Head", C(s * 0.55, 5.6, 0.1) * A(0, 0, s * -0.18), V(0.6, 2.2, 0.45), WHITE)
		k.egg("Head", C(s * 0.55, 5.6, -0.1) * A(0, 0, s * -0.18), V(0.32, 1.6, 0.3), PINK)
	end)
	k.arm(false, V(-1.05, 2.6, 0), V(-1.6, 1.7, -0.6), 0.5, rgb(216, 224, 246), WHITE)
	k.arm(true, V(1.05, 2.6, 0), V(1.6, 2.2, -1), 0.5, rgb(216, 224, 246), WHITE)
	k.egg("Hold_R", C(1.75, 2.7, -1.4) * A(0.4, 0, -0.3), V(0.6, 1.9, 0.6), ORANGE)
	for i = -1, 1 do k.egg("Hold_R", C(1.95 + i * 0.2, 3.75, -1) * A(0.4, 0, -0.3 - i * 0.4), V(0.2, 0.8, 0.2), GREEN) end
end

-- Дядя Попкорн: полосатое ведро с усами, вместо причёски попкорн
function make.popkorn(k)
	k.feet(0.6, 1.1, INK)
	k.tube("Body", C(0, 2.2, 0), 2.8, 2.8, WHITE)
	for i = 0, 7 do
		local a = i * math.pi / 4
		k.box("Body", C(math.sin(a) * 1.32, 2.2, math.cos(a) * 1.32) * A(0, a, 0), V(0.62, 2.84, 0.22), RED)
	end
	k.tube("Body", C(0, 3.65, 0), 3.1, 0.3, YELLOW)
	k.egg("Head", C(0, 4.2, 0), V(2.7, 1.5, 2.6), YELLOW)
	k.face(4.25, -1.14, 0.52, 0.56)
	k.egg("Head", C(0, 3.95, -1.4), V(0.5, 0.42, 0.4), ORANGE)
	k.both(function(s) k.egg("Head", C(s * 0.5, 3.7, -1.35) * A(0, 0, s * 0.3), V(1, 0.34, 0.34), WOOD) end)
	mouth(k, 3.45, -1.42, 0.5)
	for i = 0, 11 do
		local a, r = i * 2.4, 0.35 + i % 3 * 0.42
		k.egg("Head", C(math.cos(a) * r, 5.2 + (2 - i % 3) * 0.35, math.sin(a) * r), V(1, 0.85, 1), if i % 4 == 0 then YELLOW else WHITE)
	end
	k.arm(false, V(-1.35, 2.9, 0), V(-2, 1.9, -0.5), 0.42, WHITE, WHITE)
	k.arm(true, V(1.35, 2.9, 0), V(2, 2.4, -1), 0.42, WHITE, WHITE)
	k.tube("Hold_R", C(2.1, 3.1, -1.2), 0.8, 1.2, STEEL) -- солонка
	k.egg("Hold_R", C(2.1, 3.75, -1.2), V(0.8, 0.5, 0.8), BLUE)
end

-- Кассир Трёхглаз: зелёный, три глаза, козырёк, жилетка, лента билетов
function make.kassir(k)
	local c = rgb(134, 206, 116)
	k.feet(0.5, 1, INK)
	k.egg("Body", C(0, 1.9, 0), V(2.3, 2.8, 1.9), WHITE)
	k.egg("Body", C(0, 1.8, 0.05), V(2.36, 2.3, 1.95), VIOLET)
	k.box("Body", C(0, 2, -0.95), V(0.7, 1.9, 0.12), WHITE)
	k.both(function(s) k.egg("Body", C(s * 0.28, 2.85, -0.98), V(0.5, 0.36, 0.2), RED) end)
	k.egg("Head", C(0, 4.2, 0), V(2.8, 2.2, 2), c)
	k.both(function(s) k.egg("Head", C(s * 1.2, 3.8, -0.55), V(0.5, 0.3, 0.3), PINK) end)
	for i = -1, 1 do
		k.egg("Head", C(i * 0.78, 4.35 + (1 - math.abs(i)) * 0.25, -0.92 + math.abs(i) * 0.14), V(0.7, 0.82, 0.4), WHITE)
		k.egg("Eye_Neon", C(i * 0.72, 4.33 + (1 - math.abs(i)) * 0.25, -1.08 + math.abs(i) * 0.14), V(0.38, 0.5, 0.2), INK)
		k.ball("Head", i * 0.72 + 0.08, 4.45 + (1 - math.abs(i)) * 0.25, -1.18 + math.abs(i) * 0.14, 0.14, WHITE, M.Neon)
	end
	mouth(k, 3.5, -0.88, 0.7)
	k.tube("Head", C(0, 5.1, 0), 2.2, 0.35, MINT)
	k.egg("Head", C(0, 5.05, -1), V(2, 0.18, 1.3), MINT)
	k.both(function(s)
		k.stick("Head", V(s * 0.6, 5.2, 0), V(s * 0.95, 6, 0), 0.14, c)
		k.ball("Head", s * 0.95, 6.1, 0, 0.42, YELLOW, M.Neon)
	end)
	k.arm(false, V(-1, 2.6, 0), V(-1.6, 1.7, -0.6), 0.44, WHITE, c)
	k.arm(true, V(1, 2.6, 0), V(1.7, 2.2, -0.9), 0.44, WHITE, c)
	for i = 0, 4 do k.box("Hold_R", C(1.8 + math.sin(i * 1.2) * 0.2, 2.6 - i * 0.52, -1.3) * A(0.1, 0, math.sin(i * 1.2) * 0.2), V(0.8, 0.5, 0.08), if i % 2 == 0 then YELLOW else ORANGE) end
end

-- Принцесса Вата: облако сахарной ваты на палочке, корона, платье-конус
function make.vata(k)
	local a, b = rgb(255, 176, 214), rgb(196, 190, 255)
	k.both(function(s) k.egg("Body", C(s * 0.35, 0.2, -0.2), V(0.55, 0.4, 0.9), WHITE) end)
	for i = 0, 3 do k.tube("Body", C(0, 0.75 + i * 0.6, 0), 2.7 - i * 0.55, 0.62, if i % 2 == 0 then WHITE else rgb(255, 226, 240)) end
	k.ball("Body", 0, 2.6, -0.5, 0.4, YELLOW, M.Neon)
	k.egg("Head", C(0, 4, 0), V(2.4, 2, 2), a)
	for i = 0, 8 do
		local w = i * math.pi * 2 / 9
		k.ball("Head", math.cos(w) * 1.25, 4.35 + math.sin(w) * 0.95, 0.35, 1.5, if i % 2 == 0 then a else b)
	end
	k.ball("Head", 0, 5.3, 0.2, 1.7, b)
	k.face(4.05, -0.92, 0.52, 0.56)
	mouth(k, 3.5, -0.92, 0.44)
	k.tube("Head", C(0, 6.1, 0), 1.1, 0.3, YELLOW)
	for i = 0, 4 do k.egg("Head", C(math.cos(i * 1.257) * 0.46, 6.4, math.sin(i * 1.257) * 0.46), V(0.24, 0.55, 0.24), YELLOW) end
	k.arm(false, V(-0.8, 2.8, 0), V(-1.7, 2.3, -0.5), 0.36, a, a)
	k.arm(true, V(0.8, 2.8, 0), V(1.7, 2.5, -0.8), 0.36, a, a)
	k.stick("Hold_R", V(1.75, 1.5, -1), V(1.85, 3.6, -1), 0.18, WOOD)
	k.egg("Hold_R", C(1.87, 4.1, -1), V(1.1, 1.3, 1), b)
	k.egg("Hold_R", C(1.87, 4.5, -1), V(0.8, 0.8, 0.8), a)
end

-- Дед Комета: круглый ледяной шар с бородой, хвост из света тянется назад
function make.kometych(k)
	local ice = rgb(150, 206, 246)
	k.feet(0.7, 1.1, rgb(96, 120, 190))
	for i = 0, 5 do k.egg("Body", C(0.3 * i, 2.4 + i * 0.34, 1.2 + i * 0.6), V(2.4 - i * 0.34, 2.2 - i * 0.32, 1.6), ({ YELLOW, ORANGE, PINK })[i % 3 + 1], M.Neon) end
	k.egg("Body", C(0, 2.4, 0), V(3.2, 3.4, 2.8), ice)
	k.both(function(s) k.egg("Body", C(s * 0.9, 1.6, -0.9), V(0.6, 0.6, 0.4), rgb(116, 172, 226)) end)
	k.egg("Head", C(0, 4.3, -0.2), V(2.5, 2.1, 2.1), ice)
	k.face(4.5, -1.16, 0.52, 0.5)
	k.both(function(s) k.egg("Head", C(s * 0.55, 5, -1.1) * A(0, 0, s * -0.2), V(0.9, 0.32, 0.34), WHITE) end)
	k.egg("Head", C(0, 4.2, -1.3), V(0.55, 0.5, 0.5), rgb(255, 170, 160))
	mouth(k, 3.92, -1.36, 0.5)
	for i = -2, 2 do k.egg("Head", C(i * 0.42, 3.4 - (2 - math.abs(i)) * 0.28, -1.15), V(0.75, 1.7 - math.abs(i) * 0.25, 0.7), if i % 2 == 0 then WHITE else rgb(228, 236, 252)) end
	k.arm(false, V(-1.45, 3, -0.2), V(-2, 2, -0.8), 0.6, ice, WHITE)
	k.arm(true, V(1.45, 3, -0.2), V(2, 2.4, -1.1), 0.6, ice, WHITE)
	k.box("Hold_R", C(2.1, 3.2, -1.3), V(0.4, 1.8, 0.24), VIOLET) -- расчёска
	for i = 0, 5 do k.box("Hold_R", C(2.45, 2.5 + i * 0.28, -1.3), V(0.5, 0.12, 0.16), VIOLET) end
end

-- Жонглёр Хоп: четыре руки, костюм ромбами, мячики летают над головой
function make.zhongler(k)
	local c = rgb(255, 168, 110)
	k.both(function(s) k.egg("Body", C(s * 0.55, 0.3, -0.25), V(0.8, 0.6, 1.5), if s < 0 then RED else BLUE) end)
	k.egg("Body", C(0, 2, 0), V(2.2, 3, 1.8), YELLOW)
	k.both(function(s) for i = 0, 2 do k.box("Body", C(s * 0.45, 1.2 + i * 0.75, -0.82 + math.abs(i - 1) * 0.08) * A(0, 0, math.pi / 4), V(0.5, 0.5, 0.14), if (i + s) % 2 == 0 then RED else BLUE) end end)
	for i = 0, 6 do k.ball("Body", math.cos(i * 0.9) * 0.9, 3.35, math.sin(i * 0.9) * 0.75, 0.55, WHITE) end
	k.egg("Head", C(0, 4.4, 0), V(2, 2, 1.8), c)
	k.face(4.5, -0.84, 0.46, 0.5)
	k.ball("Head", 0, 4.2, -0.98, 0.42, RED)
	mouth(k, 3.82, -0.9, 0.5)
	k.both(function(s) -- колпак с двумя хвостами
		k.egg("Head", C(s * 0.6, 5.4, 0) * A(0, 0, s * -0.7), V(1, 1.8, 0.9), if s < 0 then RED else BLUE)
		k.ball("Head", s * 1.35, 5.75, 0, 0.45, YELLOW, M.Neon)
	end)
	k.arm(false, V(-0.95, 2.8, 0), V(-1.7, 3.5, -0.6), 0.36, RED, c)
	k.arm(true, V(0.95, 2.8, 0), V(1.7, 3.5, -0.6), 0.36, BLUE, c)
	k.arm(false, V(-0.95, 2, 0), V(-1.6, 1.4, -0.7), 0.36, BLUE, c)
	k.arm(true, V(0.95, 2, 0), V(1.6, 1.4, -0.7), 0.36, RED, c)
	for i = 0, 4 do
		local a = 0.35 + i * 0.61
		k.ball("Toy", math.cos(a) * 1.9, 5.2 + math.sin(a) * 1.7, -0.8, 0.7, ({ RED, YELLOW, MINT, VIOLET, ORANGE })[i + 1])
	end
end

-- Силач Мышонок: крошечный, в полосатом трико, поднимает гантелю больше себя
function make.silach(k)
	local c = rgb(176, 170, 196)
	k.feet(0.45, 0.9, INK)
	k.egg("Body", C(0, 1.5, 0), V(2, 2.3, 1.7), RED)
	for i = 0, 2 do k.tube("Body", C(0, 0.95 + i * 0.5, 0), 1.86 + (if i == 1 then 0.14 else 0), 0.2, WHITE) end
	k.box("Body", C(0, 1, -0.86), V(0.8, 0.5, 0.14), YELLOW)
	k.stick("Body", V(0, 0.8, 0.8), V(0.9, 1.2, 1.9), 0.16, PINK)
	k.egg("Head", C(0, 3.2, 0), V(2, 1.8, 1.7), c)
	k.both(function(s)
		k.egg("Head", C(s * 1, 4.1, 0.1), V(1.2, 1.2, 0.35), c)
		k.egg("Head", C(s * 1, 4.1, -0.08), V(0.8, 0.8, 0.25), PINK)
		k.egg("Head", C(s * 0.42, 2.85, -1) * A(0, 0, s * 0.4), V(0.8, 0.28, 0.24), WOOD) -- усы
	end)
	k.face(3.35, -0.8, 0.46, 0.5)
	k.ball("Head", 0, 3.05, -1, 0.34, PINK)
	mouth(k, 2.62, -0.9, 0.4)
	k.arm(false, V(-0.9, 2, 0), V(-1.35, 3.4, -0.3), 0.55, c, c)
	k.arm(true, V(0.9, 2, 0), V(1.35, 3.4, -0.3), 0.55, c, c)
	k.stick("Hold_R", V(-1.9, 5.3, -0.3), V(1.9, 5.3, -0.3), 0.26, STEEL)
	k.both(function(s)
		k.ball("Hold_R", s * 2.3, 5.3, -0.3, 1.9, INK)
		k.box("Hold_R", C(s * 2.3, 5.3, -1.24), V(0.8, 0.4, 0.12), WHITE)
		k.stick("Hold_R", V(s * 1.35, 3.5, -0.3), V(s * 1.2, 5.3, -0.3), 0.5, c)
	end)
end

-- Гадалка Звездана: тюрбан со звездой, шаль, светящийся шар
function make.gadalka(k)
	local skin, robe = rgb(196, 160, 232), rgb(92, 62, 168)
	for i = 0, 3 do k.tube("Body", C(0, 0.4 + i * 0.7, 0), 3.2 - i * 0.5, 0.72, if i % 2 == 0 then robe else rgb(112, 80, 190)) end
	for i = 0, 6 do k.ball("Body", math.cos(i * 0.9 + 0.4) * 1.55, 0.4, math.sin(i * 0.9 + 0.4) * 1.55, 0.35, YELLOW, M.Neon) end
	k.egg("Body", C(0, 2.9, 0), V(2.4, 1.1, 1.9), PINK)
	k.egg("Head", C(0, 4.2, 0), V(2, 2, 1.8), skin)
	k.face(4.25, -0.84, 0.48, 0.54)
	k.egg("Head", C(0, 4, -0.96), V(0.24, 0.24, 0.2), rgb(176, 136, 216))
	mouth(k, 3.66, -0.86, 0.5)
	k.both(function(s) k.ball("Head", s * 1.02, 3.75, -0.1, 0.42, YELLOW, M.Metal) end)
	k.egg("Head", C(0, 5.2, 0), V(2.6, 1.5, 2.3), BLUE)
	k.egg("Head", C(0, 5.1, -0.1) * A(0, 0, 0.4), V(2.7, 0.7, 2.35), rgb(120, 176, 250))
	k.egg("Head", C(0, 6, 0), V(1.2, 1, 1.1), BLUE)
	for i = 0, 1 do k.box("Head", C(0, 5.3, -1.2) * A(0, 0, i * math.pi / 2 + math.pi / 4), V(0.8, 0.22, 0.12), YELLOW, M.Neon) end
	k.arm(false, V(-1, 3, 0), V(-1, 2.2, -1.4), 0.44, robe, skin)
	k.arm(true, V(1, 3, 0), V(1, 2.2, -1.4), 0.44, robe, skin)
	k.ball("Hold_R", 0, 2.6, -1.9, 1.5, rgb(150, 226, 255), M.Neon)
	k.tube("Hold_R", C(0, 1.85, -1.9), 1, 0.3, YELLOW)
end

-- Луноход Тузик: щенок-робот на шести колёсах, антенна-хвост, косточка в зубах
function make.tuzik(k)
	local c, dark = rgb(226, 230, 244), rgb(96, 104, 146)
	for i = -1, 1 do
		k.both(function(s)
			k.tube("Body", C(s * 1.3, 0.55, i * 1.1) * A(0, 0, math.pi / 2), 1.1, 0.5, dark)
			k.tube("Body", C(s * 1.58, 0.55, i * 1.1) * A(0, 0, math.pi / 2), 0.55, 0.1, ORANGE)
		end)
	end
	k.box("Body", C(0, 1.4, 0), V(2.1, 1.1, 3), c)
	k.box("Body", C(0, 2.05, 0.4) * A(0.12, 0, 0), V(2.6, 0.14, 2.2), BLUE) -- солнечная батарея
	for i = -1, 1 do k.box("Body", C(i * 0.8, 2.14, 0.4) * A(0.12, 0, 0), V(0.08, 0.06, 2.1), WHITE) end
	k.stick("Body", V(0, 1.8, 1.5), V(0, 3.4, 2.1), 0.14, STEEL)
	k.ball("Body", 0, 3.5, 2.15, 0.45, RED, M.Neon)
	k.stick("Body", V(0, 1.8, -1), V(0, 2.9, -1.2), 0.5, dark)
	k.egg("Head", C(0, 3.6, -1.2), V(2.3, 1.8, 1.8), c)
	k.egg("Head", C(0, 3.2, -2), V(1.2, 0.8, 1), WHITE)
	k.ball("Head", 0, 3.45, -2.45, 0.42, INK)
	mouth(k, 3, -2.42, 0.6)
	k.face(3.85, -2, 0.52, 0.5)
	k.both(function(s) k.egg("Head", C(s * 1.15, 3.5, -1.1) * A(0, 0, s * 0.3), V(0.5, 1.5, 0.9), ORANGE) end)
	k.arm(false, V(-0.9, 1.6, -1.4), V(-1.5, 1.2, -2.1), 0.3, STEEL, ORANGE)
	k.arm(true, V(0.9, 1.6, -1.4), V(1.6, 1.8, -2.2), 0.3, STEEL, ORANGE)
	k.stick("Hold_R", V(1.2, 2.3, -2.5), V(2.4, 2.3, -2.5), 0.3, WHITE)
	k.both(function(s) for _, v in { -0.18, 0.18 } do k.ball("Hold_R", 1.8 + s * 0.62, 2.3 + v, -2.5, 0.42, WHITE) end end)
end

-- Мим Тишина: белое лицо, полосатая кофта, берет, держит невидимую коробку
function make.mim(k)
	k.feet(0.45, 0.95, INK)
	k.both(function(s) k.tube("Body", C(s * 0.42, 0.9, 0), 0.7, 1.1, INK) end)
	k.egg("Body", C(0, 2.2, 0), V(2, 2.4, 1.6), WHITE)
	for i = 0, 3 do k.tube("Body", C(0, 1.5 + i * 0.45, 0), 1.72 + (if i == 1 or i == 2 then 0.2 else 0), 0.2, INK) end
	k.both(function(s) k.box("Body", C(s * 0.5, 2.1, -0.76), V(0.24, 1.7, 0.1), RED) end)
	k.egg("Head", C(0, 4.1, 0), V(1.9, 2, 1.7), WHITE)
	k.both(function(s) k.box("Head", C(s * 0.46, 4.2, -0.74), V(0.14, 1.2, 0.12), INK) end)
	k.face(4.25, -0.78, 0.46, 0.52)
	mouth(k, 3.55, -0.78, 0.44)
	k.egg("Head", C(0.2, 5.1, 0) * A(0, 0, -0.15), V(2.2, 0.7, 2), INK)
	k.ball("Head", 0.25, 5.5, 0, 0.3, INK)
	k.egg("Body", C(0, 3.15, -0.5), V(1.1, 0.4, 0.6), RED)
	k.arm(false, V(-0.9, 2.9, 0), V(-1.1, 2.6, -1.4), 0.34, WHITE, WHITE)
	k.arm(true, V(0.9, 2.9, 0), V(1.1, 2.6, -1.4), 0.34, WHITE, WHITE)
	for i = 0, 3 do -- уголки невидимой коробки чуть блестят
		local x, y = if i % 2 == 0 then -0.8 else 0.8, if i < 2 then 2 else 3.4
		k.box("Hold_R", C(x, y, -1.8), V(0.4, 0.08, 0.08), rgb(190, 236, 255), M.Neon)
		k.box("Hold_R", C(x, y, -1.8), V(0.08, 0.4, 0.08), rgb(190, 236, 255), M.Neon)
	end
end

-- Фотограф Вспых: голова-фотоаппарат на треноге, вспышка-хохолок, полоски плёнки
function make.fotograf(k)
	local c = rgb(78, 84, 128)
	for i = 0, 2 do
		local a = i * 2.094 + math.pi / 2
		k.stick("Body", V(0, 2.5, 0), V(math.cos(a) * 1.2, 0.1, math.sin(a) * 1.2), 0.26, WOOD)
		k.ball("Body", math.cos(a) * 1.2, 0.15, math.sin(a) * 1.2, 0.4, INK)
	end
	k.egg("Body", C(0, 2.5, 0), V(1.7, 1.4, 1.4), ORANGE)
	k.box("Body", C(0, 2.6, -0.7), V(0.5, 0.9, 0.14), YELLOW)
	k.box("Head", C(0, 4.4, 0), V(3, 2.1, 1.5), c)
	k.box("Head", C(0, 5.05, 0), V(3.06, 0.5, 1.56), STEEL)
	k.tube("Head", C(0, 3.95, -0.95) * A(math.pi / 2, 0, 0), 1.2, 0.6, INK) -- объектив-нос
	k.tube("Head", C(0, 3.95, -1.28) * A(math.pi / 2, 0, 0), 0.8, 0.1, rgb(140, 220, 255), M.Neon)
	k.face(4.75, -0.84, 0.95, 0.56)
	mouth(k, 3.2, -0.86, 0.6)
	k.box("Head", C(0, 5.9, 0), V(1.3, 0.8, 0.7), INK)
	k.box("Head", C(0, 5.9, -0.38), V(1.1, 0.6, 0.1), rgb(255, 250, 220), M.Neon)
	k.tube("Head", C(1.1, 5.5, 0), 0.5, 0.35, RED)
	k.arm(false, V(-0.75, 2.8, 0), V(-1.7, 2.2, -0.6), 0.36, ORANGE, WHITE)
	k.arm(true, V(0.75, 2.8, 0), V(1.8, 2.7, -0.9), 0.36, ORANGE, WHITE)
	for i = 0, 3 do
		k.box("Hold_R", C(1.9 + i * 0.1, 2.7 - i * 0.6, -1.2) * A(0, 0, math.sin(i * 1.3) * 0.25), V(0.9, 0.58, 0.08), INK)
		k.box("Hold_R", C(1.9 + i * 0.1, 2.7 - i * 0.6, -1.26) * A(0, 0, math.sin(i * 1.3) * 0.25), V(0.55, 0.36, 0.06), ({ MINT, PINK, YELLOW, BLUE })[i + 1])
	end
end

-- Директор Месяц: сам лунный серп в цилиндре и фраке, в руке трость, на лице вся доброта парка
function make.direktor(k)
	local moon, coat = rgb(255, 234, 164), rgb(196, 56, 86)
	k.feet(0.55, 1.1, INK)
	k.both(function(s) k.tube("Body", C(s * 0.5, 0.95, 0), 0.8, 1, WHITE) end)
	k.egg("Body", C(0, 2.3, 0), V(2.7, 2.7, 2.1), coat)
	k.egg("Body", C(0, 2.3, -0.4), V(1.3, 2.3, 1.5), WHITE)
	for i = 0, 2 do k.ball("Body", 0, 1.7 + i * 0.5, -1.16 + math.abs(i - 1) * 0.08, 0.22, YELLOW, M.Neon) end
	k.both(function(s)
		k.egg("Body", C(s * 1.15, 3.2, 0), V(1, 0.36, 1), YELLOW)
		k.egg("Body", C(s * 0.6, 1.4, 1) * A(-0.3, 0, 0), V(0.8, 1.8, 0.3), coat)
		k.egg("Body", C(s * 0.34, 3.4, -0.98), V(0.6, 0.44, 0.24), INK)
	end)
	k.egg("Head", C(0, 5.1, 0), V(3, 3, 2), moon)
	for i = -3, 3 do -- тёмный край, как у растущей Луны
		local a = i * 0.4
		k.egg("Head", C(math.cos(a) * 1.35, 5.1 + math.sin(a) * 1.35, 0.1), V(0.7 - math.abs(i) * 0.12, 0.95, 1.5 - math.abs(i) * 0.2), rgb(214, 180, 116))
	end
	k.egg("Head", C(-0.9, 5.9, -0.68), V(0.5, 0.42, 0.24), rgb(236, 208, 140))
	k.egg("Head", C(-1, 4.5, -0.62), V(0.36, 0.3, 0.24), rgb(236, 208, 140))
	k.face(5.35, -0.92, 0.52, 0.58)
	k.egg("Head", C(0, 5, -1.1), V(0.5, 0.5, 0.7), rgb(255, 216, 130))
	k.both(function(s) k.egg("Head", C(s * 0.42, 4.62, -1.12) * A(0, 0, s * -0.35), V(0.8, 0.24, 0.24), WOOD) end)
	mouth(k, 4.3, -0.94, 0.5)
	k.tube("Head", C(0, 6.35, -0.1), 2.6, 0.22, INK) -- цилиндр
	k.tube("Head", C(0, 7.15, -0.1), 1.7, 1.5, INK)
	k.tube("Head", C(0, 6.65, -0.1), 1.76, 0.36, YELLOW)
	k.arm(false, V(-1.25, 3, 0), V(-1.9, 2, -0.7), 0.52, coat, WHITE)
	k.arm(true, V(1.25, 3, 0), V(1.9, 2.5, -1), 0.52, coat, WHITE)
	k.stick("Hold_R", V(1.95, 0.2, -1.2), V(1.95, 3.6, -1.2), 0.2, INK)
	k.ball("Hold_R", 1.95, 3.8, -1.2, 0.6, rgb(150, 230, 255), M.Neon)
end

return Kit(make)
