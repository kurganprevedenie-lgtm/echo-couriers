-- Персонажи карты «Остров Вулкан», собраны из обычных деталей.
-- Имена деталей объяснены в CharacterKit.luau, танцы в VolcanoDances.luau.
local Kit = require(script.Parent:WaitForChild("CharacterKit"))
local M = Enum.Material
local rgb = Color3.fromRGB
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, YELLOW, RED = rgb(250, 248, 240), rgb(38, 34, 46), rgb(255, 208, 84), rgb(224, 74, 66)
local ORANGE, LAVA, GREEN, LEAF = rgb(255, 146, 62), rgb(255, 120, 40), rgb(112, 190, 96), rgb(70, 150, 84)
local WOOD, STRAW, TEAL, BLUE = rgb(156, 106, 70), rgb(236, 200, 120), rgb(62, 178, 172), rgb(84, 142, 222)
local STONE, STEEL = rgb(150, 138, 136), rgb(178, 190, 208)

local make: { [string]: (k: any) -> () } = {}

-- Саламандра Жарик: огненный повар в колпаке и варежках, хвост с огоньком, в руке острый перец
function make.zharik(k)
	local c, light = rgb(240, 104, 62), rgb(255, 214, 150)
	k.feet(0.55, 0.95, c)
	k.egg("Body", C(0, 1.9, 0), V(2.3, 3, 2), c)
	k.egg("Body", C(0, 1.8, -0.42), V(1.7, 2.5, 1.5), light)
	k.box("Body", C(0, 1.4, -1.08), V(1.5, 1.4, 0.16), WHITE) -- фартук
	k.box("Body", C(0, 1.3, -1.18), V(0.7, 0.45, 0.08), RED)
	for i = 0, 4 do -- хвост
		k.egg("Body", C(0.15 * i * i * 0.4, 0.8 + i * i * 0.1, 1 + i * 0.55), V(0.95 - i * 0.14, 0.9 - i * 0.12, 0.95), c)
	end
	k.egg("Body", C(1, 3, 3.3), V(0.8, 1.3, 0.8), YELLOW, M.Neon)
	k.egg("Head", C(0, 3.95, -0.1), V(2.4, 1.9, 2.2), c)
	k.egg("Head", C(0, 3.55, -0.75), V(1.9, 1, 1.3), light)
	k.egg("Head", C(0, 3.42, -1.36), V(0.74, 0.16, 0.2), INK)
	k.face(4.35, -0.98, 0.6, 0.56)
	k.both(function(s)
		for i = 0, 2 do
			k.egg("Head", C(s * (1.15 + i * 0.05), 4.1 - i * 0.4, 0.3), V(0.7, 0.3, 0.4), LAVA, M.Neon)
		end
	end)
	k.tube("Head", C(0, 5, 0), 1.7, 0.6, WHITE) -- колпак
	for i = 0, 4 do
		k.ball("Head", math.cos(i * 1.257) * 0.55, 5.65, math.sin(i * 1.257) * 0.55, 1.25, WHITE)
	end
	k.arm(false, V(-1, 2.7, 0), V(-1.6, 1.8, -0.6), 0.5, c, TEAL)
	k.arm(true, V(1, 2.7, 0), V(1.6, 2.5, -1), 0.5, c, TEAL)
	k.egg("Hold_R", C(1.75, 3.2, -1.3) * A(0, 0, -0.3), V(0.7, 1.7, 0.7), RED)
	k.egg("Hold_R", C(1.95, 4.05, -1.3), V(0.4, 0.4, 0.4), LEAF)
end

-- Попугай Перчик: яркий, с хохолком, в пиратской жилетке, под крылом будильник
function make.perchik(k)
	k.both(function(s) k.egg("Body", C(s * 0.45, 0.25, -0.2), V(0.7, 0.5, 1.1), YELLOW) end)
	k.egg("Body", C(0, 1.9, 0), V(2.4, 3.1, 2.1), RED)
	k.egg("Body", C(0, 1.7, -0.45), V(1.7, 2.4, 1.5), YELLOW)
	for i = -1, 1 do -- хвост
		k.egg("Body", C(i * 0.45, 0.9, 1.7) * A(-0.6, i * 0.2, 0), V(0.55, 0.3, 2.6), ({ BLUE, GREEN, YELLOW })[i + 2])
	end
	k.egg("Head", C(0, 3.95, -0.05), V(2.2, 2, 2), RED)
	k.both(function(s) k.egg("Head", C(s * 0.52, 4, -0.55), V(1.05, 1.1, 1), WHITE) end)
	k.face(4.1, -0.98, 0.52, 0.52)
	k.egg("Head", C(0, 3.8, -1.2), V(0.75, 0.9, 1), rgb(72, 62, 74))
	k.egg("Head", C(0, 3.42, -1.35), V(0.5, 0.55, 0.5), rgb(72, 62, 74))
	for i = 0, 3 do
		k.egg("Head", C(0, 5 + math.sin(i) * 0.25, -0.5 + i * 0.36) * A(0.4 - i * 0.35, 0, 0), V(0.4, 1.5, 0.45), ({ YELLOW, ORANGE, GREEN, BLUE })[i + 1])
	end
	k.both(function(s)
		local name = if s > 0 then "Arm_R" else "Arm_L"
		k.egg(name, C(s * 1.35, 2.1, 0.1) * A(0, 0, s * 0.35), V(0.6, 2.2, 1.6), BLUE)
		k.egg(name, C(s * 1.7, 1.4, 0.3) * A(0, 0, s * 0.35), V(0.45, 1.3, 1.2), GREEN)
	end)
	k.tube("Hold_R", C(2, 1.6, -1) * A(math.pi / 2, 0, 0), 1.5, 0.6, TEAL) -- будильник
	k.tube("Hold_R", C(2, 1.6, -1.32) * A(math.pi / 2, 0, 0), 1.2, 0.1, WHITE)
	k.box("Hold_R", C(2, 1.8, -1.4), V(0.12, 0.45, 0.06), INK)
	k.box("Hold_R", C(2.14, 1.6, -1.4), V(0.32, 0.12, 0.06), INK)
	k.both(function(s) k.ball("Hold_R", 2 + s * 0.5, 2.4, -1, 0.55, YELLOW) end)
end

-- Черепаха Пемза: каменный панцирь с цветком, повязка бегуна, в лапе кеды
function make.pemza(k)
	local c, light = rgb(126, 184, 120), rgb(226, 232, 176)
	k.feet(0.85, 1.25, c)
	k.egg("Body", C(0, 2.1, 0.5), V(3.7, 3.6, 2.6), STONE, M.Slate)
	for i, p in { { -0.9, 2.9 }, { 0.9, 2.7 }, { 0, 1.5 }, { -1, 1.5 } } do
		k.egg("Body", C(p[1], p[2], 1.6), V(1, 0.9, 0.5), if i % 2 == 0 then rgb(118, 106, 108) else rgb(178, 164, 158))
	end
	k.egg("Body", C(0, 1.9, -0.35), V(2.5, 3, 1.9), light)
	for i = 0, 2 do k.box("Body", C(0, 1.1 + i * 0.7, -1.28 + math.abs(i - 1) * 0.08), V(1.7, 0.1, 0.1), rgb(196, 200, 140)) end
	k.egg("Head", C(0, 4.3, -0.3), V(2, 1.9, 1.9), c)
	k.face(4.45, -1.18, 0.46, 0.48)
	k.egg("Head", C(0, 3.75, -1.18), V(0.56, 0.16, 0.2), INK)
	k.tube("Head", C(0, 4.95, -0.3), 1.85, 0.36, RED)
	k.both(function(s) k.egg("Head", C(1 + s * 0.12, 4.9 - s * 0.2, 0.55) * A(0, 0, s * 0.5), V(0.3, 0.9, 0.2), RED) end)
	for i = 0, 4 do -- цветок
		k.egg("Body", C(-1.1 + math.cos(i * 1.257) * 0.4, 3.9, 0.6 + math.sin(i * 1.257) * 0.4), V(0.5, 0.3, 0.5), rgb(255, 150, 190))
	end
	k.ball("Body", -1.1, 4, 0.6, 0.4, YELLOW)
	k.arm(false, V(-1.4, 2.8, -0.3), V(-2, 1.9, -0.9), 0.65, c, c)
	k.arm(true, V(1.4, 2.8, -0.3), V(2, 2.3, -1.2), 0.65, c, c)
	k.both(function(s) -- кеды на шнурке
		k.egg("Hold_R", C(2.1 + s * 0.4, 1.4, -1.6), V(0.62, 0.65, 1.3), if s < 0 then BLUE else TEAL)
		k.box("Hold_R", C(2.1 + s * 0.4, 1.12, -1.6), V(0.66, 0.2, 1.35), WHITE)
		k.stick("Hold_R", V(2.05, 2.2, -1.4), V(2.1 + s * 0.4, 1.7, -1.5), 0.08, WHITE)
	end)
end

-- Краб Кокос: сидит в кокосе, как в домике, большие клешни, глаза на ножках
function make.kokos(k)
	local c = rgb(236, 92, 72)
	for i = 0, 2 do
		k.both(function(s)
			k.stick("Body", V(s * 0.9, 1.1, -0.2 + i * 0.5), V(s * (1.7 + i * 0.1), 0.15, -0.4 + i * 0.8), 0.26, c)
		end)
	end
	k.egg("Body", C(0, 1.9, 0.5), V(3.2, 3, 2.9), rgb(122, 82, 58), M.Wood)
	for i = 0, 7 do
		k.egg("Body", C(math.cos(i * 0.785) * 1.2, 1.9 + math.sin(i * 0.785) * 1.15, -0.55), V(0.8, 0.8, 0.5), WHITE)
	end
	k.egg("Head", C(0, 2, -0.7), V(2.3, 1.9, 1.4), c)
	k.egg("Head", C(0, 1.65, -1.36), V(0.7, 0.2, 0.2), INK)
	k.both(function(s)
		k.stick("Head", V(s * 0.45, 2.7, -0.7), V(s * 0.6, 3.7, -0.85), 0.24, c)
		k.ball("Head", s * 0.6, 3.95, -0.85, 0.95, WHITE)
		k.ball("Eye_Neon", s * 0.58, 3.95, -1.22, 0.46, INK)
		k.ball("Head", s * 0.58 + 0.08, 4.07, -1.42, 0.16, WHITE, M.Neon)
		k.egg("Head", C(s * 0.8, 1.95, -1.25), V(0.4, 0.24, 0.2), rgb(255, 170, 160))
		local name = if s > 0 then "Arm_R" else "Arm_L"
		k.stick(name, V(s * 1.1, 1.7, -0.7), V(s * 2.1, 2.1, -1.2), 0.42, c)
		k.egg(name, C(s * 2.4, 2.8, -1.4) * A(0, 0, s * -0.2), V(1.3, 1.6, 0.8), c)
		k.egg(name, C(s * 2.05, 3.7, -1.4) * A(0, 0, s * 0.3), V(0.5, 1.1, 0.5), c)
		k.egg(name, C(s * 2.75, 3.7, -1.4) * A(0, 0, s * -0.35), V(0.6, 1.2, 0.5), c)
	end)
	k.egg("Body", C(0.3, 3.5, 0.6) * A(0, 0, -0.5), V(0.4, 1.4, 0.8), LEAF)
end

-- Ленивец Тихоня: пижама в горошек, маска для сна на лбу, обнимает подушку
function make.tihonya(k)
	local fur, face, pajama = rgb(150, 122, 100), rgb(240, 220, 190), rgb(126, 150, 214)
	k.feet(0.65, 1.1, fur)
	k.egg("Body", C(0, 2, 0), V(2.8, 3.4, 2.3), pajama)
	for i, p in { { -0.7, 2.8 }, { 0.6, 2.9 }, { -0.9, 1.7 }, { 0.8, 1.5 }, { 0, 1 } } do
		k.ball("Body", p[1], p[2], -1.02 + math.abs(p[1]) * 0.18 + math.abs(p[2] - 2) * 0.1, 0.34, if i % 2 == 0 then YELLOW else WHITE)
	end
	k.egg("Head", C(0, 4.3, 0), V(2.6, 2.2, 2.2), fur)
	k.egg("Head", C(0, 4.15, -0.5), V(2.1, 1.7, 1.5), face)
	k.both(function(s) k.egg("Head", C(s * 0.55, 4.2, -1) * A(0, 0, s * -0.4), V(1, 0.6, 0.5), rgb(116, 90, 76)) end)
	k.face(4.25, -1.22, 0.5, 0.42)
	k.egg("Head", C(0, 4, -1.3), V(0.42, 0.3, 0.3), INK)
	k.egg("Head", C(0, 3.7, -1.2), V(0.6, 0.14, 0.18), INK)
	k.box("Head", C(0, 5, -0.7) * A(-0.5, 0, 0), V(1.9, 0.65, 0.3), rgb(150, 110, 200)) -- маска для сна
	k.both(function(s) k.egg("Head", C(s * 0.45, 5.05, -0.92) * A(-0.5, 0, 0), V(0.5, 0.14, 0.1), WHITE) end)
	k.arm(false, V(-1.2, 3, 0), V(-1.7, 1.9, -1), 0.62, pajama, fur)
	k.arm(true, V(1.2, 3, 0), V(1.8, 2.3, -1.2), 0.62, pajama, fur)
	k.egg("Hold_R", C(2.2, 2.9, -1.6) * A(0, 0, 0.3), V(2.1, 1.5, 0.8), WHITE)
	k.egg("Hold_R", C(2.2, 2.9, -1.6) * A(0, 0, 0.3), V(2.15, 0.3, 0.84), rgb(255, 170, 190))
end

-- Профессор Магма: халат, огромные очки, седая причёска-облако, в руке градусник
function make.magma(k)
	local skin = rgb(236, 178, 138)
	k.feet(0.55, 1, rgb(110, 74, 60))
	k.tube("Body", C(0, 1.2, 0), 2.5, 1.7, WHITE)
	k.egg("Body", C(0, 2.2, 0), V(2.5, 2.7, 2.1), WHITE)
	k.box("Body", C(0, 2.4, -1.02), V(0.5, 1.4, 0.14), RED)
	k.both(function(s) k.box("Body", C(s * 0.75, 1.5, -1.12), V(0.6, 0.5, 0.14), rgb(214, 222, 236)) end)
	k.egg("Head", C(0, 4, 0), V(2.1, 2, 1.9), skin)
	for i, p in { { -1.05, 4.5, 1 }, { 1.05, 4.5, 1 }, { -0.7, 5.2, 1.2 }, { 0.7, 5.2, 1.2 }, { 0, 5.5, 1.3 } } do
		k.ball("Head", p[1], p[2], 0.15, p[3], if i % 2 == 0 then rgb(236, 238, 246) else rgb(214, 218, 232))
	end
	k.face(4.15, -0.86, 0.46, 0.46)
	k.both(function(s) -- очки
		for i = 0, 13 do
			local a = i * math.pi / 7
			k.ball("Head", s * 0.5 + math.cos(a) * 0.46, 4.13 + math.sin(a) * 0.46, -1.02, 0.24, rgb(96, 70, 120))
		end
	end)
	k.egg("Head", C(0, 3.75, -1.02), V(0.42, 0.4, 0.4), rgb(255, 160, 130))
	k.egg("Head", C(0, 3.42, -0.92), V(0.54, 0.16, 0.2), INK)
	k.arm(false, V(-1.1, 2.9, 0), V(-1.7, 1.8, -0.6), 0.52, WHITE, skin)
	k.arm(true, V(1.1, 2.9, 0), V(1.65, 2.5, -1.1), 0.52, WHITE, skin)
	k.stick("Hold_R", V(1.75, 1.9, -1.4), V(1.75, 4.7, -1.5), 0.5, rgb(236, 244, 250))
	k.stick("Hold_R", V(1.75, 2, -1.62), V(1.75, 3.7, -1.72), 0.2, RED, M.Neon)
	k.ball("Hold_R", 1.75, 1.8, -1.4, 0.85, RED)
end

-- Капибара Нега: в халате и полотенце-тюрбане, на голове мандарин, крутится уточка
function make.kapi(k)
	local c = rgb(178, 128, 88)
	k.feet(0.7, 1.05, rgb(140, 98, 70))
	k.egg("Body", C(0, 1.95, 0), V(3, 3.3, 2.6), c)
	k.egg("Body", C(0, 1.7, 0), V(3.1, 2.7, 2.7), WHITE)
	k.box("Body", C(0, 1.7, -1.32), V(0.7, 0.3, 0.16), TEAL)
	k.tube("Body", C(0, 1.65, 0), 3.12, 0.3, TEAL)
	k.egg("Head", C(0, 4.05, -0.3), V(2.3, 2, 2.4), c)
	k.egg("Head", C(0, 3.75, -1.3), V(1.7, 1.3, 1), rgb(156, 108, 76))
	k.egg("Head", C(0, 4.05, -1.75), V(0.9, 0.4, 0.3), INK)
	k.egg("Head", C(0, 3.45, -1.76), V(0.7, 0.14, 0.16), INK)
	k.face(4.6, -1.25, 0.62, 0.42)
	k.both(function(s) k.egg("Head", C(s * 0.95, 4.95, 0.2), V(0.5, 0.55, 0.35), rgb(140, 98, 70)) end)
	k.ball("Head", 0, 5.35, -0.3, 1, ORANGE) -- мандарин
	k.egg("Head", C(0.2, 5.85, -0.3) * A(0, 0, 0.4), V(0.6, 0.12, 0.35), LEAF)
	k.arm(false, V(-1.3, 2.8, 0), V(-1.8, 2, -0.9), 0.6, WHITE, c)
	k.arm(true, V(1.3, 2.8, 0), V(1.8, 2.2, -1), 0.6, WHITE, c)
	k.egg("Hold_R", C(2.1, 2.75, -1.35), V(1.2, 0.8, 1.4), YELLOW)
	k.ball("Hold_R", 2.1, 3.4, -1.6, 0.8, YELLOW)
	k.egg("Hold_R", C(2.1, 3.35, -2.05), V(0.4, 0.2, 0.35), ORANGE)
	k.both(function(s) k.ball("Hold_R", 2.1 + s * 0.2, 3.55, -1.95, 0.14, INK) end)
end

-- Динозаврик Диня: зелёный, с полосками арбуза на спине, гребень, в лапах яйцо
function make.dinya(k)
	local c, dark, light = rgb(116, 200, 110), rgb(66, 146, 84), rgb(250, 240, 180)
	k.feet(0.8, 1.35, c)
	k.egg("Body", C(0, 2.1, 0.1), V(3, 3.5, 2.7), c)
	k.egg("Body", C(0, 1.95, -0.5), V(2.2, 2.9, 1.8), light)
	k.both(function(s)
		for i = 0, 1 do k.egg("Body", C(s * (1.15 - i * 0.35), 2.4, 0.6 + i * 0.55), V(0.4, 2.4, 0.5), dark) end
	end)
	for i = 0, 3 do k.egg("Body", C(0, 0.9 - i * 0.12, 1.6 + i * 0.6), V(1.5 - i * 0.32, 1.2 - i * 0.25, 1), c) end
	k.egg("Head", C(0, 4.65, -0.2), V(2.5, 2.1, 2.3), c)
	k.egg("Head", C(0, 4.25, -1.15), V(2, 1.2, 1.2), c)
	k.egg("Head", C(0, 4, -1.68), V(0.72, 0.18, 0.2), INK)
	k.both(function(s)
		k.egg("Head", C(s * 0.42, 3.86, -1.68), V(0.22, 0.3, 0.16), WHITE)
		k.ball("Head", s * 0.35, 4.6, -1.62, 0.16, dark)
	end)
	k.face(5, -1.02, 0.6, 0.56)
	for i = 0, 4 do -- гребень
		k.egg("Head", C(0, 5.75 - i * i * 0.13, -0.5 + i * 0.5), V(0.4, 0.95, 0.65), ORANGE)
	end
	k.arm(false, V(-1.25, 2.9, -0.4), V(-1.6, 2.1, -1.2), 0.5, c, c)
	k.arm(true, V(1.25, 2.9, -0.4), V(1.7, 2.3, -1.3), 0.5, c, c)
	k.egg("Hold_R", C(2.1, 3.1, -1.7) * A(0, 0, -0.1), V(1.4, 1.8, 1.4), WHITE)
	for i, p in { { 1.8, 3.4 }, { 2.4, 3.1 }, { 2, 2.6 } } do k.ball("Hold_R", p[1], p[2], -2.24 + (i % 2) * 0.05, 0.4, if i == 2 then GREEN else ORANGE) end
end

-- Идол Тумба: деревянный столб-великан из трёх лиц, на голове перья, брови-листья
function make.tumba(k)
	local dark = rgb(112, 74, 54)
	k.tube("Body", C(0, 0.3, 0), 3.4, 0.6, STONE, M.Slate)
	k.tube("Body", C(0, 1.6, 0), 2.7, 2.1, WOOD, M.Wood)
	k.both(function(s) -- нижнее лицо
		k.egg("Body", C(s * 0.55, 1.95, -1.2), V(0.7, 0.5, 0.4), TEAL)
		k.egg("Body", C(s * 0.55, 1.95, -1.38), V(0.3, 0.3, 0.2), INK)
	end)
	k.box("Body", C(0, 1.15, -1.25), V(1.5, 0.45, 0.3), dark)
	for i = -1, 1 do k.box("Body", C(i * 0.42, 1.15, -1.42), V(0.3, 0.3, 0.1), WHITE) end
	k.tube("Body", C(0, 2.75, 0), 2.95, 0.35, YELLOW)
	k.tube("Head", C(0, 4.15, 0), 2.9, 2.4, rgb(180, 124, 80), M.Wood)
	k.face(4.55, -1.4, 0.62, 0.62)
	k.both(function(s)
		k.egg("Head", C(s * 0.66, 5.15, -1.3) * A(0, 0, s * -0.25), V(1.2, 0.36, 0.5), LEAF)
		k.egg("Head", C(s * 1.55, 4.3, 0), V(0.5, 1.3, 0.9), dark)
		k.ball("Head", s * 1.65, 3.6, -0.1, 0.5, YELLOW)
	end)
	k.box("Head", C(0, 4, -1.6), V(0.55, 1, 0.5), dark)
	k.egg("Head", C(0, 3.3, -1.45), V(0.76, 0.26, 0.3), INK)
	k.tube("Head", C(0, 5.45, 0), 3.05, 0.35, RED)
	for i = -2, 2 do
		k.egg("Head", C(i * 0.6, 6.3 - math.abs(i) * 0.2, 0.1) * A(0, 0, i * -0.22), V(0.6, 1.7, 0.3), ({ TEAL, YELLOW, RED, ORANGE, GREEN })[i + 3])
	end
	k.arm(false, V(-1.4, 2.5, 0), V(-2.2, 1.8, -0.7), 0.6, dark, WOOD)
	k.arm(true, V(1.4, 2.5, 0), V(2.2, 2.3, -0.9), 0.6, dark, WOOD)
	k.box("Hold_R", C(2.4, 3.3, -1.2), V(0.95, 1.7, 0.6), YELLOW) -- тюбик крема
	k.box("Hold_R", C(2.4, 3.3, -1.54), V(0.7, 0.6, 0.06), ORANGE)
	k.tube("Hold_R", C(2.4, 4.3, -1.2), 0.5, 0.4, WHITE)
end

return Kit(make)
