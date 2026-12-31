-- Праздничные вещи (klarik9107): у стен, у дороги, шапки жителей и венок над дверью. Какой сегодня праздник, решает src/shared/Holiday.luau.
-- Лицо в -Z, стоят на y = 0. wall не шире трёх studs: стоит там же, где обычные мелочи карты. Группа spin крутится вокруг (0, 1.8, -0.6).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local WHITE, GOLD, RED, GREEN, WOOD, DARK = rgb(250, 252, 255), rgb(255, 210, 92), rgb(226, 66, 72), rgb(58, 146, 96), rgb(150, 104, 66), rgb(52, 54, 82)
local PINK, BLUE, ORANGE = rgb(255, 164, 200), rgb(110, 200, 255), rgb(255, 146, 52)
local LIGHTS = { rgb(255, 96, 96), rgb(255, 220, 90), rgb(110, 230, 140), rgb(110, 190, 255) }

local Models = { wall = {}, edge = {}, cap = {}, wreath = {} } :: { [string]: { [string]: any } }
local wall, edge, cap, wreath = Models.wall, Models.edge, Models.cap, Models.wreath

-- Новый год --------------------------------------------------------------------
wall.newyear = {
	function(k) -- ёлка с огоньками
		k.up(0, 0.3, 0, 0.6, 1, RED)
		for i = 0, 3 do
			k.up(0, 1 + i * 0.85, 0, 0.8, 2.6 - i * 0.55, if i % 2 == 0 then GREEN else rgb(72, 166, 110))
			k.up(0, 1.42 + i * 0.85, 0, 0.12, 2.3 - i * 0.55, WHITE)
		end
		for i = 0, 11 do
			local a, h = i * 2.4, 0.9 + i * 0.26
			local far = 1.34 - i * 0.085
			k.egg(cos(a) * far, h, sin(a) * far, 0.3, 0.3, 0.3, LIGHTS[i % 4 + 1], nil, M.Neon)
		end
		for i = 0, 2 do k.box(0, 4.5, 0, 0.95, 0.26, 0.2, GOLD, turn(0, 0, i * pi / 3), M.Neon) end
	end,
	function(k) -- снеговик с ведром
		k.egg(0, 0.75, 0, 2, 1.7, 1.9, WHITE) k.egg(0, 2, 0, 1.45, 1.3, 1.4, WHITE) k.egg(0, 3, 0, 1.05, 1, 1, WHITE)
		k.up(0, 3.6, 0, 0.6, 0.85, BLUE)
		k.egg(0, 2.95, -0.62, 0.2, 0.2, 0.7, ORANGE)
		k.both(function(s) k.egg(s * 0.22, 3.15, -0.45, 0.14, 0.17, 0.1, DARK) k.box(s * 1, 2.2, -0.1, 1.1, 0.12, 0.12, WOOD, turn(0, 0, s * 0.5)) end)
		k.up(0, 2.55, 0, 0.26, 1.1, RED) k.box(0.35, 2.15, -0.62, 0.3, 0.8, 0.14, RED)
		for i = 0, 1 do k.egg(0, 1.75 + i * 0.4, -0.7, 0.17, 0.17, 0.12, DARK) end
	end,
	function(k) -- гора подарков
		for i, b in { { -0.65, 0.6, 0, 1.25, RED, GOLD }, { 0.7, 0.5, -0.1, 1.05, BLUE, WHITE }, { 0, 1.6, 0.05, 0.95, rgb(120, 206, 130), RED } } do
			k.box(b[1], b[2], b[3], b[4], b[4], b[4], b[5], turn(0, i * 0.4, 0))
			k.box(b[1], b[2], b[3], b[4] * 0.24, b[4] * 1.03, b[4] * 1.03, b[6], turn(0, i * 0.4, 0))
			k.both(function(s) k.egg(b[1] + s * 0.18, b[2] + b[4] * 0.58, b[3], 0.36, 0.24, 0.24, b[6], turn(0, 0, s * 0.5)) end)
		end
	end,
}
function edge.newyear(k, n)
	if n % 2 == 0 then -- сугроб с леденцом
		k.egg(0, 0.1, 0, 1.6, 0.6, 1.2, WHITE)
		for i = 0, 3 do k.up(0.2, 0.4 + i * 0.3, 0, 0.3, 0.2, if i % 2 == 0 then RED else WHITE) end
		k.egg(0.05, 1.62, 0, 0.55, 0.26, 0.2, RED)
	else -- фонарик в снегу
		k.egg(0, 0.05, 0, 1.3, 0.4, 1.1, WHITE)
		k.box(0, 0.6, 0, 0.46, 0.6, 0.46, LIGHTS[n % 4 + 1], nil, M.Neon)
		k.up(0, 0.96, 0, 0.14, 0.66, DARK)
	end
end
function cap.newyear(k)
	k.up(0, 0.05, 0, 0.32, 1.35, WHITE)
	k.egg(0, 0.4, 0, 1.15, 0.9, 1.15, RED) k.egg(0.18, 0.78, 0.1, 0.75, 0.6, 0.7, RED) k.egg(0.52, 0.82, 0.14, 0.4, 0.4, 0.4, WHITE)
end
function wreath.newyear(k)
	for i = 0, 9 do
		local a = i * pi / 5
		k.egg(cos(a) * 0.95, sin(a) * 0.95, 0, 0.68, 0.68, 0.5, if i % 2 == 0 then GREEN else rgb(76, 170, 112))
		if i % 2 == 0 then k.egg(cos(a) * 0.95, sin(a) * 0.95, -0.28, 0.24, 0.24, 0.2, LIGHTS[i // 2 % 4 + 1], nil, M.Neon) end
	end
	k.both(function(s) k.egg(s * 0.32, -0.95, -0.3, 0.62, 0.4, 0.24, RED, turn(0, 0, s * 0.35)) end)
end

-- День космонавтики ------------------------------------------------------------
wall.space = {
	function(k) -- ракета на старте
		k.up(0, 0.2, 0, 0.4, 2.2, DARK)
		k.up(0, 2, 0, 2.6, 1.1, WHITE) k.egg(0, 3.4, 0, 1.12, 1.9, 1.12, RED)
		k.egg(0, 2.5, -0.5, 0.55, 0.55, 0.26, BLUE, nil, M.Neon) k.up(0, 1.4, 0, 0.26, 1.16, RED)
		for i = 0, 3 do local a = i * pi / 2 + pi / 4 k.box(cos(a) * 0.7, 0.95, sin(a) * 0.7, 0.5, 0.95, 0.16, RED, turn(0, -a, 0)) end
		k.egg(0, 0.6, 0, 0.75, 0.6, 0.75, ORANGE, nil, M.Neon)
	end,
	function(k) -- глобус с орбитой и спутником
		k.up(0, 0.35, 0, 0.7, 1.3, WOOD) k.up(0, 0.95, 0, 0.6, 0.25, GOLD)
		k.egg(0, 2.1, 0, 1.8, 1.8, 1.8, rgb(80, 160, 236))
		for i, p in { { -0.5, 2.5, -0.6 }, { 0.45, 1.9, -0.72 }, { 0.2, 2.75, -0.45 } } do k.egg(p[1], p[2], p[3], 0.85 - i * 0.12, 0.6, 0.34, rgb(120, 200, 110)) end
		k.g("spin")
		for i = 0, 7 do local a = i * pi / 4 k.egg(cos(a) * 1.35, 1.9 + sin(a) * 0.3, -0.6 + sin(a) * 1.1, 0.14, 0.14, 0.14, GOLD, nil, M.Neon) end
		k.egg(1.35, 1.95, -0.6, 0.46, 0.46, 0.46, WHITE)
	end,
	function(k) -- телескоп
		for i = 0, 2 do local a = i * pi * 2 / 3 k.up(cos(a) * 0.45, 0.8, sin(a) * 0.45, 1.7, 0.14, WOOD) end
		k.egg(0, 1.75, 0, 0.5, 0.5, 0.5, DARK)
		k.tube(0, 2.15, -0.1, 2.1, 0.7, 0.7, WHITE, turn(0, pi / 2, 0) * turn(0, 0, 0.55))
		k.tube(0, 2.7, -0.95, 0.3, 0.9, 0.9, GOLD, turn(0, pi / 2, 0) * turn(0, 0, 0.55))
	end,
}
function edge.space(k, n)
	if n % 2 == 0 then -- звёздочка на палочке
		k.up(0, 0.5, 0, 1, 0.1, DARK)
		for i = 0, 2 do k.box(0, 1.15, 0, 0.75, 0.2, 0.16, GOLD, turn(0, 0, i * pi / 3), M.Neon) end
	else -- осколок луны
		k.egg(0, 0.2, 0, 1.1, 0.7, 0.9, rgb(206, 210, 224)) k.egg(0.2, 0.46, -0.14, 0.34, 0.16, 0.3, rgb(170, 176, 196)) k.egg(-0.25, 0.4, -0.2, 0.22, 0.14, 0.2, rgb(170, 176, 196))
	end
end
function cap.space(k) -- ободок с антеннами
	k.up(0, 0, 0, 0.2, 1.2, WHITE)
	k.both(function(s) k.up(s * 0.36, 0.45, 0, 0.8, 0.09, DARK) k.egg(s * 0.36, 0.92, 0, 0.3, 0.3, 0.3, if s > 0 then RED else BLUE, nil, M.Neon) end)
end
function wreath.space(k)
	k.egg(0, 0, 0, 1.3, 1.3, 0.6, rgb(150, 120, 240)) k.egg(0, 0, 0, 2.5, 0.3, 0.7, GOLD, turn(0, 0, 0.35))
	for i = 0, 4 do local a = i * pi * 0.4 for j = 0, 1 do k.box(cos(a) * 1.4, sin(a) * 1.1, 0, 0.4, 0.13, 0.12, WHITE, turn(0, 0, j * pi / 2), M.Neon) end end
end

-- Весна ------------------------------------------------------------------------
wall.spring = {
	function(k) -- яблоня в цвету
		k.up(0, 0.9, 0, 1.8, 0.4, WOOD) k.box(0.4, 1.7, 0, 0.9, 0.2, 0.2, WOOD, turn(0, 0, 0.7))
		for i, p in { { 0, 2.6, 0, 2 }, { -0.7, 2.3, 0.1, 1.4 }, { 0.75, 2.4, -0.1, 1.5 }, { 0.1, 3.3, 0, 1.4 } } do k.egg(p[1], p[2], p[3], p[4], p[4] * 0.85, p[4] * 0.95, if i % 2 == 0 then PINK else rgb(255, 206, 224)) end
		for i = 0, 5 do local a = i * 1.1 k.egg(cos(a) * 0.95, 2.3 + i % 3 * 0.4, -0.8, 0.24, 0.24, 0.16, WHITE) end
	end,
	function(k) -- ящик тюльпанов
		k.box(0, 0.4, 0, 2.5, 0.8, 1.1, WOOD) k.box(0, 0.8, 0, 2.3, 0.14, 0.95, rgb(96, 66, 50))
		for i = 0, 4 do
			local x, c = -0.95 + i * 0.475, ({ RED, GOLD, PINK })[i % 3 + 1]
			k.up(x, 1.25, i % 2 * 0.3 - 0.15, 0.8, 0.1, GREEN) k.egg(x, 1.75, i % 2 * 0.3 - 0.15, 0.4, 0.55, 0.4, c)
			k.egg(x + 0.13, 1.15, i % 2 * 0.3 - 0.2, 0.14, 0.6, 0.2, GREEN, turn(0, 0, -0.3))
		end
	end,
	function(k) -- скворечник
		k.up(0, 1.4, 0, 2.8, 0.22, WOOD) k.box(0, 3.1, 0, 1.05, 1.15, 0.95, rgb(120, 196, 226))
		k.both(function(s) k.box(s * 0.38, 3.85, 0, 1, 0.16, 1.2, RED, turn(0, 0, s * -0.6)) end)
		k.egg(0, 3.2, -0.48, 0.42, 0.42, 0.12, DARK) k.box(0, 2.75, -0.65, 0.1, 0.1, 0.4, WOOD)
		k.egg(0, 3.02, -0.72, 0.4, 0.38, 0.45, GOLD) k.wedge(0, 3.02, -1, 0.14, 0.12, 0.2, ORANGE)
	end,
}
function edge.spring(k, n) -- подснежники и одуванчики
	k.egg(0, 0.05, 0, 1.3, 0.3, 1, rgb(120, 200, 104))
	for i = 0, 2 do
		local x, z = -0.35 + i * 0.35, (i % 2) * 0.3 - 0.1
		k.up(x, 0.4, z, 0.6, 0.07, GREEN) k.egg(x, 0.76, z, 0.32, if n % 2 == 0 then 0.42 else 0.24, 0.32, ({ WHITE, GOLD, PINK })[(n + i) % 3 + 1])
	end
end
function cap.spring(k) -- венок из цветов
	for i = 0, 6 do local a = i * pi * 2 / 7 k.egg(cos(a) * 0.56, 0, sin(a) * 0.56, 0.42, 0.34, 0.42, ({ PINK, WHITE, GOLD, RED })[i % 4 + 1]) end
	k.up(0, -0.08, 0, 0.14, 1.2, GREEN)
end
function wreath.spring(k)
	for i = 0, 9 do local a = i * pi / 5 k.egg(cos(a) * 0.95, sin(a) * 0.95, 0, 0.66, 0.66, 0.44, ({ PINK, WHITE, rgb(140, 210, 110), GOLD, rgb(140, 210, 110) })[i % 5 + 1]) end
end

-- Лето -------------------------------------------------------------------------
wall.summer = {
	function(k) -- тележка с мороженым
		k.box(0, 0.95, 0, 2.3, 1.1, 1.2, rgb(255, 236, 214)) k.box(0, 1.55, 0, 2.5, 0.16, 1.35, PINK)
		k.both(function(s) k.tube(s * 0.75, 0.38, -0.55, 0.2, 0.76, 0.76, DARK, turn(0, pi / 2, 0)) k.up(s * 1.05, 2.4, 0.3, 1.7, 0.1, WHITE) end)
		for i = -2, 2 do k.box(i * 0.5, 3.3, 0, 0.5, 0.2, 1.5, if i % 2 == 0 then WHITE else RED) end
		k.up(0, 1.95, -0.1, 0.65, 0.4, rgb(230, 176, 104)) k.egg(0, 2.4, -0.1, 0.68, 0.62, 0.68, rgb(255, 190, 214)) k.egg(0, 2.8, -0.1, 0.5, 0.48, 0.5, WHITE) k.egg(0, 3.05, -0.1, 0.2, 0.2, 0.2, RED)
	end,
	function(k) -- связка шаров
		k.box(0, 0.3, 0, 0.8, 0.6, 0.8, WOOD)
		for i = 0, 4 do
			local a = i * 1.26
			local x, y, z = cos(a) * 0.65, 3 + i % 3 * 0.5, sin(a) * 0.5
			k.box(x * 0.5, y / 2 + 0.2, z * 0.5, 0.05, y - 0.8, 0.05, WHITE, turn(0, 0, -x * 0.22))
			k.egg(x, y, z, 0.9, 1.05, 0.9, ({ RED, GOLD, BLUE, rgb(150, 226, 130), PINK })[i + 1])
		end
	end,
	function(k) -- шезлонг под зонтом
		k.up(0.6, 1.6, 0.2, 3.2, 0.14, WHITE)
		for i = 0, 7 do local a = i * pi / 4 k.box(0.4 + cos(a) * 0.55, 3.15, 0.1 + sin(a) * 0.55, 1.1, 0.12, 0.85, if i % 2 == 0 then BLUE else WHITE, turn(0, -a, 0) * turn(0, 0, -0.3)) end
		k.box(-0.3, 0.55, -0.1, 0.95, 0.16, 1.7, GOLD, turn(-0.2, 0, 0)) k.box(-0.3, 1.1, 0.65, 0.95, 1.1, 0.16, GOLD, turn(0.45, 0, 0))
		k.egg(0.75, 0.4, -0.6, 0.8, 0.8, 0.8, RED) k.egg(0.75, 0.4, -0.6, 0.3, 0.83, 0.83, WHITE)
	end,
}
function edge.summer(k, n)
	if n % 2 == 0 then -- мяч
		k.egg(0, 0.4, 0, 0.8, 0.8, 0.8, WHITE) k.egg(0, 0.4, 0, 0.28, 0.83, 0.83, BLUE) k.egg(0, 0.4, 0, 0.83, 0.83, 0.28, RED)
	else -- долька арбуза
		k.wedge(0, 0.35, 0, 0.4, 0.7, 0.9, rgb(246, 88, 96)) k.box(0, 0.08, 0, 0.46, 0.16, 1, rgb(86, 176, 90))
	end
end
function cap.summer(k) -- соломенная шляпа
	k.up(0, 0, 0, 0.12, 1.75, rgb(244, 212, 130)) k.egg(0, 0.2, 0, 1.1, 0.75, 1.1, rgb(250, 222, 146)) k.up(0, 0.14, 0, 0.2, 1.14, RED)
end
function wreath.summer(k) -- солнышко
	k.egg(0, 0, 0, 1.35, 1.35, 0.5, GOLD, nil, M.Neon)
	for i = 0, 7 do local a = i * pi / 4 k.box(cos(a) * 1.05, sin(a) * 1.05, 0, 0.55, 0.26, 0.2, ORANGE, turn(0, 0, a)) end
	k.both(function(s) k.egg(s * 0.24, 0.1, -0.25, 0.14, 0.2, 0.1, DARK) end) k.box(0, -0.22, -0.26, 0.36, 0.09, 0.08, DARK)
end

-- Осень ------------------------------------------------------------------------
local function pumpkin(k, x, y, z, d, face)
	for i = -1, 1 do k.egg(x + i * d * 0.26, y + d * 0.4, z, d * 0.62, d * 0.82, d * 0.9, if i == 0 then rgb(255, 156, 60) else ORANGE) end
	k.up(x, y + d * 0.88, z, d * 0.26, d * 0.16, GREEN)
	if face then
		k.both(function(s) k.box(x + s * d * 0.2, y + d * 0.52, z - d * 0.44, d * 0.16, d * 0.16, 0.08, rgb(255, 236, 130), turn(0, 0, pi / 4), M.Neon) end)
		k.box(x, y + d * 0.28, z - d * 0.45, d * 0.42, d * 0.1, 0.08, rgb(255, 236, 130), nil, M.Neon)
	end
end
wall.autumn = {
	function(k) -- клён
		k.up(0, 0.9, 0, 1.8, 0.45, WOOD)
		for i, p in { { 0, 2.6, 0, 2 }, { -0.7, 2.2, 0.1, 1.4 }, { 0.75, 2.3, -0.1, 1.5 }, { 0.1, 3.3, 0, 1.4 } } do k.egg(p[1], p[2], p[3], p[4], p[4] * 0.85, p[4] * 0.95, ({ ORANGE, rgb(232, 86, 60), GOLD })[i % 3 + 1]) end
		k.egg(0, 0.08, 0, 2.6, 0.24, 1.8, rgb(236, 150, 66))
	end,
	function(k) pumpkin(k, -0.35, 0, 0, 1.7, true) pumpkin(k, 0.85, 0, -0.25, 1, false) pumpkin(k, 0.55, 0.95, 0.3, 0.8, true) end,
	function(k) -- пугало
		k.up(0, 1.4, 0.1, 2.8, 0.16, WOOD) k.box(0, 2.1, 0.1, 2.6, 0.16, 0.16, WOOD)
		k.box(0, 1.85, 0, 1, 1.2, 0.6, rgb(90, 140, 210)) k.both(function(s) k.box(s * 0.85, 2.1, 0, 0.8, 0.45, 0.45, rgb(90, 140, 210)) k.egg(s * 1.35, 2.1, 0, 0.35, 0.3, 0.3, GOLD) end)
		k.egg(0, 2.95, 0, 0.95, 0.9, 0.9, rgb(246, 220, 160)) k.both(function(s) k.egg(s * 0.2, 3, -0.42, 0.13, 0.17, 0.1, DARK) end) k.wedge(0, 2.85, -0.5, 0.14, 0.14, 0.3, ORANGE)
		k.up(0, 3.35, 0, 0.12, 1.5, WOOD) k.up(0, 3.6, 0, 0.45, 0.8, WOOD)
	end,
}
function edge.autumn(k, n)
	if n % 2 == 0 then
		pumpkin(k, 0, 0, 0, 0.8, false)
	else -- кучка листьев с грибом
		for i = 0, 3 do k.egg(cos(i * 1.6) * 0.35, 0.12, sin(i * 1.6) * 0.3, 0.8, 0.26, 0.6, ({ ORANGE, GOLD, rgb(226, 84, 58) })[(i + n) % 3 + 1], turn(0, i, 0.15)) end
		k.up(0.1, 0.45, 0, 0.5, 0.2, WHITE) k.egg(0.1, 0.72, 0, 0.6, 0.36, 0.6, RED)
	end
end
function cap.autumn(k) -- венок из листьев
	for i = 0, 7 do local a = i * pi / 4 k.egg(cos(a) * 0.58, 0.04, sin(a) * 0.58, 0.5, 0.42, 0.24, ({ ORANGE, GOLD, rgb(226, 84, 58) })[i % 3 + 1], turn(0, -a + pi / 2, 0.3)) end
end
function wreath.autumn(k)
	for i = 0, 9 do local a = i * pi / 5 k.egg(cos(a) * 0.95, sin(a) * 0.95, 0, 0.8, 0.5, 0.34, ({ ORANGE, GOLD, rgb(226, 84, 58) })[i % 3 + 1], turn(0, 0, a + 0.6)) end
	pumpkin(k, 0, -1.3, -0.2, 0.7, false)
end

-- Собранная шапка или венок.
function Models.new(what: string, kind: string, scale: number?): PetModel.Body
	return PetModel.make("Holiday", Models[what][kind], scale)
end

return Models
