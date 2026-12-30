-- Персонажи карты «Птичий аэропорт»: все птицы, собраны из обычных деталей.
-- Имена деталей объяснены в CharacterKit.luau, танцы в AirportDances.luau.
local Kit = require(script.Parent:WaitForChild("CharacterKit"))
local M = Enum.Material
local rgb = Color3.fromRGB
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, YELLOW, RED = rgb(250, 248, 242), rgb(40, 42, 60), rgb(255, 208, 84), rgb(230, 84, 78)
local ORANGE, BLUE, NAVY, MINT = rgb(255, 156, 70), rgb(92, 158, 232), rgb(52, 74, 130), rgb(104, 200, 174)
local PINK, STEEL, WOOD, GREEN = rgb(255, 146, 178), rgb(178, 190, 210), rgb(170, 118, 78), rgb(104, 184, 104)

local make: { [string]: (k: any) -> () } = {}

-- Крыло-рука: два пера, в конце кулачок из перьев. s: -1 левое, 1 правое
local function wing(k, s: number, x, y, z, long, color, tip)
	local name = if s > 0 then "Arm_R" else "Arm_L"
	k.egg(name, C(s * (x + long * 0.2), y - long * 0.38, z) * A(-0.2, 0, s * 0.4), V(0.55, long, 1.25), color)
	k.egg(name, C(s * (x + long * 0.42), y - long * 0.78, z - 0.25) * A(-0.35, 0, s * 0.35), V(0.45, long * 0.55, 0.95), tip)
end
-- Лапки: тонкие ножки и пальцы
local function legs(k, gap, h, color)
	k.both(function(s)
		k.tube("Body", C(s * gap, h / 2, 0), 0.24, h, color)
		for i = -1, 1 do k.egg("Body", C(s * gap + i * 0.2, 0.1, -0.3) * A(0, i * -0.4, 0), V(0.24, 0.2, 0.85), color) end
	end)
end
local function tail(k, y, z, color, tip)
	for i = -1, 1 do
		k.egg("Body", C(i * 0.4, y, z) * A(0.5, i * -0.25, 0), V(0.6, 0.25, 1.9), if i == 0 then tip else color)
	end
end

-- Пеликан Багаж: грузчик в жилете, огромный клюв-мешок, из него торчит чемодан
function make.pelikan(k)
	k.egg("Head", C(0, 4.5, -2.75), V(0.6, 0.16, 0.3), INK) -- рот
	local c = rgb(246, 240, 230)
	legs(k, 0.6, 0.9, ORANGE)
	k.egg("Body", C(0, 2.2, 0.1), V(3.3, 3.2, 2.9), c)
	k.egg("Body", C(0, 2.3, 0), V(3.4, 2.2, 3), ORANGE) -- жилет
	k.both(function(s) k.box("Body", C(s * 0.75, 2.3, -1.38) * A(0.05, s * -0.2, 0), V(0.32, 2, 0.12), rgb(255, 246, 170), M.Neon) end)
	k.box("Body", C(0, 2.3, -1.52), V(0.14, 1.9, 0.08), INK)
	tail(k, 1.9, 1.7, c, STEEL)
	k.egg("Body", C(0, 3.9, -0.1), V(1.2, 1.8, 1.2), c)
	k.egg("Head", C(0, 4.9, -0.1), V(2, 1.8, 1.9), c)
	k.face(5.1, -0.86, 0.5, 0.5)
	k.egg("Head", C(0, 4.72, -1.9) * A(0.12, 0, 0), V(1.1, 0.34, 2.9), YELLOW)
	k.egg("Head", C(0, 4.15, -1.7) * A(0.12, 0, 0), V(1.35, 1.4, 2.5), ORANGE) -- мешок под клювом
	k.box("Head", C(0.1, 4.85, -2.2) * A(0.1, 0.3, 0.5), V(1.1, 0.8, 0.5), RED)
	k.box("Head", C(0.1, 4.85, -2.2) * A(0.1, 0.3, 0.5), V(0.16, 0.84, 0.54), WHITE)
	k.egg("Head", C(0, 5.75, 0), V(1.9, 0.7, 1.9), BLUE)
	k.egg("Head", C(0, 5.6, -0.9), V(1.4, 0.18, 0.8), NAVY)
	wing(k, -1, 1.5, 3.2, 0, 2.2, c, STEEL)
	wing(k, 1, 1.5, 3.2, 0, 2.2, c, STEEL)
	k.box("Hold_R", C(2.5, 1.2, -0.7), V(0.7, 1.4, 1.9), BLUE)
	k.box("Hold_R", C(2.5, 1.2, -0.7), V(0.76, 1.44, 0.2), YELLOW)
	k.box("Hold_R", C(2.5, 2.02, -0.7), V(0.2, 0.24, 0.7), INK)
end

-- Стюардесса Колибри: крошечная, блестящая, с шарфиком и пилоткой, в руках поднос с соком
function make.kolibri(k)
	k.egg("Head", C(0, 3.52, -0.98), V(0.5, 0.16, 0.3), INK) -- рот
	local c, belly = rgb(48, 186, 150), rgb(232, 250, 238)
	legs(k, 0.32, 0.8, INK)
	k.egg("Body", C(0, 1.8, 0), V(1.9, 2.4, 1.7), c)
	k.egg("Body", C(0, 1.65, -0.35), V(1.4, 1.9, 1.2), belly)
	tail(k, 1.2, 1.3, c, rgb(120, 90, 210))
	k.tube("Body", C(0, 2.85, 0), 1.4, 0.34, PINK)
	k.egg("Body", C(0.6, 2.55, -0.75) * A(0, 0, 0.5), V(0.5, 1, 0.3), PINK)
	k.egg("Head", C(0, 3.75, 0), V(2, 1.9, 1.8), c)
	k.egg("Head", C(0, 3.3, -0.35), V(1.4, 1, 1.3), rgb(230, 70, 130)) -- горлышко
	k.face(3.95, -0.8, 0.5, 0.54)
	k.stick("Head", V(0, 3.62, -0.85), V(0, 3.5, -2.5), 0.2, INK)
	k.egg("Head", C(0.25, 4.7, 0) * A(0, 0, -0.25), V(1.5, 0.75, 0.9), NAVY)
	k.egg("Head", C(0.55, 4.75, -0.42), V(0.3, 0.3, 0.12), YELLOW, M.Neon)
	k.both(function(s)
		local name = if s > 0 then "Arm_R" else "Arm_L"
		for i = 0, 2 do
			k.egg(name, C(s * (1.3 + i * 0.35), 2.5 - i * 0.35, 0.1) * A(0, 0, s * (0.7 + i * 0.2)), V(0.3, 1.8 - i * 0.2, 0.7), ({ c, rgb(110, 220, 200), rgb(150, 120, 230) })[i + 1])
		end
	end)
	k.tube("Hold_R", C(1.9, 1.75, -1.2), 1.7, 0.14, STEEL)
	for i, col in { ORANGE, PINK, YELLOW } do
		local a = i * 2.1
		k.tube("Hold_R", C(1.9 + math.cos(a) * 0.45, 2.15, -1.2 + math.sin(a) * 0.45), 0.42, 0.7, col)
	end
end

-- Диспетчер Стриж: огромные наушники, микрофон, бинокль на груди, хвост вилочкой
function make.strizh(k)
	k.egg("Head", C(0, 3.6, -1.12), V(0.5, 0.16, 0.3), INK) -- рот
	local c, belly = rgb(64, 84, 150), rgb(246, 242, 230)
	legs(k, 0.42, 0.8, ORANGE)
	k.egg("Body", C(0, 2, 0), V(2.3, 2.9, 2), c)
	k.egg("Body", C(0, 1.85, -0.4), V(1.75, 2.4, 1.4), belly)
	k.both(function(s) k.egg("Body", C(s * 0.5, 1.3, 1.6) * A(0.45, s * -0.35, 0), V(0.45, 0.24, 2.3), NAVY) end)
	k.box("Body", C(0, 2.7, -0.98) * A(0.25, 0, 0), V(0.5, 1.1, 0.12), RED) -- галстук
	k.egg("Head", C(0, 4.1, 0), V(2.3, 2.1, 2), c)
	k.egg("Head", C(0, 3.75, -0.45), V(1.8, 1.2, 1.3), belly)
	k.face(4.3, -0.92, 0.56, 0.56)
	k.egg("Head", C(0, 3.9, -1.2), V(0.6, 0.4, 0.8), YELLOW)
	for i = 0, 6 do -- дужка наушников
		local a = i * math.pi / 6
		k.ball("Head", math.cos(a) * 1.2, 4.2 + math.sin(a) * 1.15, 0, 0.42, WHITE)
	end
	k.both(function(s)
		k.tube("Head", C(s * 1.22, 4.1, 0) * A(0, 0, math.pi / 2), 1.1, 0.5, RED)
		k.tube("Head", C(s * 1.45, 4.1, 0) * A(0, 0, math.pi / 2), 0.7, 0.2, WHITE)
	end)
	k.stick("Head", V(-1.3, 3.8, -0.3), V(-0.6, 3.35, -1.35), 0.14, WHITE)
	k.ball("Head", -0.55, 3.35, -1.4, 0.36, INK)
	wing(k, -1, 1.05, 3, 0, 2.3, c, NAVY)
	wing(k, 1, 1.05, 3, 0, 2.3, c, NAVY)
	k.both(function(s) -- бинокль
		k.tube("Hold_R", C(2 + s * 0.36, 1.6, -1) * A(math.pi / 2, 0, 0), 0.62, 1.2, INK)
		k.tube("Hold_R", C(2 + s * 0.36, 1.6, -1.62) * A(math.pi / 2, 0, 0), 0.5, 0.1, rgb(140, 224, 255), M.Neon)
	end)
	k.box("Hold_R", C(2, 1.6, -0.9), V(0.4, 0.3, 0.6), YELLOW)
end

-- Страус Разбег: длинные ноги в кроссовках, шлем пилота с очками, шарф
function make.straus(k)
	k.egg("Head", C(0, 4.92, -1.8), V(0.5, 0.16, 0.3), INK) -- рот
	local fluff, skin = rgb(66, 62, 84), rgb(240, 190, 170)
	k.both(function(s)
		k.stick("Body", V(s * 0.5, 2, 0.1), V(s * 0.6, 0.45, 0), 0.34, skin)
		k.ball("Body", s * 0.55, 1.25, 0.1, 0.5, skin)
		k.egg("Body", C(s * 0.6, 0.28, -0.25), V(0.75, 0.55, 1.5), RED)
		k.box("Body", C(s * 0.6, 0.08, -0.25), V(0.72, 0.16, 1.4), WHITE)
	end)
	k.egg("Body", C(0, 2.8, 0.25), V(2.9, 2.3, 2.9), fluff)
	for i = 0, 4 do k.ball("Body", (i - 2) * 0.6, 3 + math.sin(i * 1.4) * 0.3, 1.6, 1.1, if i % 2 == 0 then WHITE else fluff) end
	k.stick("Body", V(0, 3.4, -0.5), V(0, 5, -0.6), 0.55, skin)
	k.tube("Body", C(0, 3.95, -0.55), 1.15, 0.45, RED)
	k.egg("Body", C(0.75, 3.85, 0.2) * A(0, 0.6, -0.2), V(1.7, 0.45, 0.4), RED)
	k.egg("Head", C(0, 5.5, -0.65), V(1.6, 1.5, 1.5), skin)
	k.egg("Head", C(0, 5.85, -0.5), V(1.8, 1.3, 1.7), WOOD) -- шлем
	k.both(function(s)
		k.egg("Head", C(s * 0.85, 5.35, -0.55), V(0.4, 1.1, 0.8), WOOD)
		k.tube("Head", C(s * 0.42, 6.15, -1.2) * A(math.pi / 2 - 0.35, 0, 0), 0.75, 0.24, YELLOW)
		k.tube("Head", C(s * 0.42, 6.18, -1.33) * A(math.pi / 2 - 0.35, 0, 0), 0.55, 0.12, rgb(150, 224, 250))
	end)
	k.face(5.5, -1.32, 0.4, 0.44)
	k.egg("Head", C(0, 5.1, -1.6), V(1, 0.42, 1.1), ORANGE)
	wing(k, -1, 1.25, 3.4, 0.1, 1.9, fluff, WHITE)
	wing(k, 1, 1.25, 3.4, 0.1, 1.9, fluff, WHITE)
	k.egg("Hold_R", C(2.2, 2.2, -0.8), V(1.1, 0.9, 1.1), BLUE)
	k.egg("Hold_R", C(2.2, 2.1, -1.15), V(0.9, 0.5, 0.6), rgb(150, 224, 250))
end

-- Павлин Паспорт: пограничник с печатью, за спиной огромный веер
function make.pavlin(k)
	k.egg("Head", C(0, 3.68, -1.02), V(0.44, 0.16, 0.3), INK) -- рот
	local c, belly = rgb(48, 110, 196), rgb(84, 166, 226)
	legs(k, 0.42, 0.8, WOOD)
	for i = -4, 4 do -- хвост
		local a = i * 0.32
		k.egg("Body", C(0, 1.8, 1.1) * A(0, 0, -a) * C(0, 2.2, 0), V(0.8, 3.8, 0.24), if i % 2 == 0 then rgb(54, 168, 130) else rgb(94, 196, 130))
		k.egg("Body", C(0, 1.8, 0.95) * A(0, 0, -a) * C(0, 3.5, 0), V(0.72, 0.8, 0.16), YELLOW)
		k.egg("Body", C(0, 1.8, 0.86) * A(0, 0, -a) * C(0, 3.5, 0), V(0.42, 0.48, 0.12), NAVY)
	end
	k.egg("Body", C(0, 1.95, 0), V(2.1, 2.7, 1.9), c)
	k.egg("Body", C(0, 1.85, -0.35), V(1.6, 2.2, 1.4), belly)
	k.both(function(s) k.egg("Body", C(s * 0.95, 2.85, -0.1), V(0.8, 0.3, 0.8), YELLOW) end)
	k.box("Body", C(-0.45, 2.3, -1) * A(0.1, 0, 0), V(0.55, 0.36, 0.1), YELLOW)
	k.egg("Body", C(0, 3.2, -0.1), V(1, 1.4, 1), c)
	k.egg("Head", C(0, 4.15, -0.1), V(1.9, 1.75, 1.7), c)
	k.face(4.3, -0.86, 0.48, 0.5)
	k.egg("Head", C(0, 3.9, -1.1), V(0.5, 0.36, 0.7), ORANGE)
	k.tube("Head", C(0, 5, -0.1), 1.7, 0.5, NAVY) -- фуражка
	k.tube("Head", C(0, 5.3, -0.1), 2.1, 0.2, NAVY)
	k.egg("Head", C(0, 4.85, -0.95), V(1.4, 0.16, 0.7), INK)
	k.ball("Head", 0, 5.1, -0.98, 0.3, YELLOW, M.Neon)
	for i = -1, 1 do
		k.stick("Head", V(i * 0.2, 5.4, 0), V(i * 0.45, 6, 0.1), 0.08, c)
		k.ball("Head", i * 0.45, 6.05, 0.1, 0.3, rgb(94, 220, 160))
	end
	wing(k, -1, 1, 2.9, -0.1, 1.9, c, belly)
	wing(k, 1, 1, 2.9, -0.1, 1.9, c, belly)
	k.tube("Hold_R", C(1.9, 1.8, -0.9), 0.4, 0.8, WOOD) -- печать
	k.ball("Hold_R", 1.9, 2.3, -0.9, 0.6, RED)
	k.tube("Hold_R", C(1.9, 1.3, -0.9), 1, 0.3, RED)
	k.box("Hold_L", C(-1.9, 1.7, -0.9) * A(-0.4, 0.2, 0), V(1, 1.3, 0.16), RED) -- паспорт
	k.tube("Hold_L", C(-1.9, 1.75, -1) * A(math.pi / 2 - 0.4, 0.2, 0), 0.5, 0.08, YELLOW)
end

-- Капитан Аист: высокий, в кителе с пуговицами, длинный клюв, под мышкой карта
function make.aist(k)
	k.egg("Head", C(0, 4.98, -1.0), V(0.5, 0.16, 0.3), INK) -- рот
	legs(k, 0.42, 1.9, RED)
	k.egg("Body", C(0, 3, 0.1), V(2.2, 2.9, 2), NAVY)
	k.egg("Body", C(0, 3.5, -0.5), V(1, 1.4, 1.2), WHITE)
	k.box("Body", C(0, 3.4, -1.05), V(0.26, 1, 0.1), RED)
	for i = 0, 2 do k.both(function(s) k.ball("Body", s * 0.42, 2.2 + i * 0.5, -0.92 - (if i == 1 then 0.06 else 0), 0.2, YELLOW) end) end
	k.both(function(s)
		k.box("Body", C(s * 1.05, 4, 0) * A(0, 0, s * -0.3), V(0.8, 0.2, 0.7), YELLOW)
	end)
	tail(k, 2.3, 1.5, INK, INK)
	k.stick("Body", V(0, 4, -0.1), V(0, 5, -0.2), 0.7, WHITE)
	k.egg("Head", C(0, 5.5, -0.2), V(1.8, 1.7, 1.7), WHITE)
	k.face(5.65, -0.95, 0.46, 0.48)
	k.stick("Head", V(0, 5.3, -0.95), V(0, 4.95, -2.9), 0.36, RED)
	k.tube("Head", C(0, 6.3, -0.2), 1.6, 0.5, INK)
	k.egg("Head", C(0, 6.65, -0.2), V(2.3, 0.6, 2.2), WHITE)
	k.egg("Head", C(0, 6.15, -1.05), V(1.4, 0.16, 0.8), INK)
	k.both(function(s) k.egg("Head", C(s * 0.35, 6.4, -1.02) * A(0, 0, s * 0.35), V(0.6, 0.22, 0.12), YELLOW) end)
	wing(k, -1, 1, 3.9, 0, 2.3, NAVY, INK)
	wing(k, 1, 1, 3.9, 0, 2.3, NAVY, INK)
	k.tube("Hold_R", C(2, 2.5, -0.9) * A(math.pi / 2 - 0.3, 0, 0), 0.55, 2.4, rgb(250, 232, 190))
	k.tube("Hold_R", C(2, 2.5, -0.9) * A(math.pi / 2 - 0.3, 0, 0), 0.6, 0.3, RED)
end

-- Механик Киви: пушистый шар на ножках, комбинезон, крылья на пружинках, отвёртка
function make.kivi(k)
	k.egg("Head", C(0, 3.5, -1.15), V(0.5, 0.16, 0.3), INK) -- рот
	local c = rgb(150, 112, 78)
	legs(k, 0.55, 0.8, ORANGE)
	k.egg("Body", C(0, 2.1, 0.1), V(3, 2.9, 2.8), c)
	k.egg("Body", C(0, 1.6, 0.05), V(3.05, 2.1, 2.86), BLUE)
	k.box("Body", C(0, 2.3, -1.3), V(1.3, 1, 0.16), BLUE)
	k.box("Body", C(0, 2.1, -1.42), V(0.7, 0.45, 0.08), rgb(120, 180, 240))
	k.both(function(s)
		k.stick("Body", V(s * 0.6, 2.7, -1.2), V(s * 0.75, 3.3, -0.4), 0.22, BLUE)
		k.ball("Body", s * 0.55, 2.7, -1.36, 0.24, YELLOW)
	end)
	k.egg("Head", C(0, 4, -0.3), V(2, 1.8, 1.8), c)
	k.face(4.15, -1.08, 0.5, 0.52)
	k.stick("Head", V(0, 3.85, -1.1), V(0, 3.2, -2.7), 0.26, rgb(250, 214, 160))
	k.egg("Head", C(0, 4.7, -0.2), V(1.9, 0.8, 1.7), RED)
	k.egg("Head", C(0.7, 4.7, 0.5) * A(0, 0.6, 0.4), V(0.9, 0.3, 0.4), RED)
	k.both(function(s) -- самодельные крылья на пружинках
		local name = if s > 0 then "Arm_R" else "Arm_L"
		for i = 0, 2 do k.tube(name, C(s * (1.5 + i * 0.26), 2.7 + i * 0.1, 0) * A(0, 0, math.pi / 2 + s * 0.2), 0.5 - i * 0.05, 0.12, STEEL) end
		k.egg(name, C(s * 2.7, 3, 0) * A(0, 0, s * 0.25), V(1.9, 0.24, 1.3), YELLOW)
		k.egg(name, C(s * 3.2, 2.9, 0.1) * A(0, 0, s * 0.1), V(1.3, 0.2, 0.9), ORANGE)
		k.ball(name, s * 1.55, 2.6, -0.4, 0.5, c)
	end)
	k.stick("Hold_R", V(1.6, 2.4, -0.8), V(1.7, 2.2, -1.5), 0.42, RED)
	k.stick("Hold_R", V(1.7, 2.2, -1.5), V(1.8, 2, -2.3), 0.16, STEEL)
end

-- Фламинго Йога: стоит на одной ноге, повязка на лбу, длинная шея, коврик под крылом
function make.flamingo(k)
	k.egg("Head", C(0, 5.42, -1.62), V(0.44, 0.16, 0.3), INK) -- рот
	local c, dark = rgb(255, 146, 176), rgb(238, 100, 140)
	k.stick("Body", V(0, 2.4, 0), V(0, 0.1, 0), 0.26, dark)
	for i = -1, 1 do k.egg("Body", C(i * 0.24, 0.1, -0.3) * A(0, i * -0.4, 0), V(0.26, 0.2, 0.9), dark) end
	k.stick("Body", V(0.5, 2.3, -0.2), V(1.1, 1.6, -0.6), 0.24, dark) -- вторая нога поджата
	k.stick("Body", V(1.1, 1.6, -0.6), V(0.25, 1.35, -0.3), 0.22, dark)
	k.egg("Body", C(0, 3, 0.2), V(2.3, 2, 2.6), c)
	k.tube("Body", C(0, 2.5, 0.1), 2.2, 0.4, MINT)
	tail(k, 3, 1.7, c, dark)
	for i = 0, 5 do -- шея вопросительным знаком
		k.ball("Body", 0, 3.5 + i * 0.36, -0.9 - math.sin(i * 0.65) * 0.35, 0.72, c)
	end
	k.egg("Head", C(0, 5.9, -0.9), V(1.6, 1.5, 1.5), c)
	k.face(6, -1.56, 0.42, 0.44)
	k.egg("Head", C(0, 5.7, -1.85), V(0.6, 0.5, 0.8), WHITE)
	k.egg("Head", C(0, 5.45, -2.15) * A(0.6, 0, 0), V(0.5, 0.42, 0.7), INK)
	k.tube("Head", C(0, 6.35, -0.9), 1.55, 0.3, MINT)
	k.ball("Head", 0, 6.36, -1.66, 0.26, YELLOW, M.Neon)
	for i = -1, 1 do k.egg("Head", C(i * 0.24, 6.8, -0.8) * A(0, 0, i * -0.4), V(0.24, 0.7, 0.24), dark) end
	wing(k, -1, 1.05, 3.5, 0.2, 1.9, c, dark)
	wing(k, 1, 1.05, 3.5, 0.2, 1.9, c, dark)
	k.tube("Hold_R", C(2.1, 2.1, -0.4) * A(math.pi / 2, 0, 0), 0.85, 2.2, rgb(140, 120, 220))
	k.tube("Hold_R", C(2.1, 2.1, -1.52) * A(math.pi / 2, 0, 0), 0.5, 0.06, rgb(190, 170, 250))
end

-- Турист Додо: панама, рубашка в цветочек, фотоаппарат на груди и круг-уточка
function make.dodo(k)
	k.egg("Head", C(0, 3.86, -1.55), V(0.6, 0.16, 0.3), INK) -- рот
	local c, shirt = rgb(134, 150, 182), rgb(64, 186, 190)
	k.feet(0.7, 1.15, YELLOW)
	k.egg("Body", C(0, 2.2, 0.1), V(3.2, 3.3, 2.9), c)
	k.egg("Body", C(0, 2.4, 0.05), V(3.3, 2.4, 3), shirt)
	for i, p in { { -1, 2.7 }, { 0.95, 2.9 }, { -0.85, 1.8 }, { 1, 1.8 } } do
		for j = 0, 4 do k.egg("Body", C(p[1] + math.cos(j * 1.257) * 0.24, p[2] + math.sin(j * 1.257) * 0.24, -1.2), V(0.28, 0.28, 0.16), if i % 2 == 0 then YELLOW else WHITE) end
		k.ball("Body", p[1], p[2], -1.28, 0.2, RED)
	end
	for i = -1, 1 do k.ball("Body", i * 0.4, 2.6 + math.abs(i) * -0.2, 1.7, 0.9, WHITE) end
	k.box("Body", C(0, 2.2, -1.6), V(1, 0.7, 0.5), INK) -- фотоаппарат
	k.tube("Body", C(0, 2.2, -1.95) * A(math.pi / 2, 0, 0), 0.55, 0.3, STEEL)
	k.tube("Body", C(0, 2.2, -2.12) * A(math.pi / 2, 0, 0), 0.36, 0.06, rgb(140, 220, 255), M.Neon)
	k.both(function(s) k.stick("Body", V(s * 0.45, 2.5, -1.5), V(s * 0.75, 3.6, -0.5), 0.1, RED) end)
	k.egg("Head", C(0, 4.5, -0.1), V(2.2, 2.1, 2), c)
	k.face(4.75, -0.98, 0.55, 0.54)
	k.egg("Head", C(0, 4.25, -1.4), V(0.95, 0.8, 1.6), YELLOW)
	k.egg("Head", C(0, 4.05, -2.05) * A(0.7, 0, 0), V(0.7, 0.6, 0.9), ORANGE)
	k.tube("Head", C(0, 5.4, -0.1), 3, 0.18, rgb(250, 226, 170))
	k.egg("Head", C(0, 5.7, -0.1), V(2, 1.2, 1.9), rgb(250, 226, 170))
	k.tube("Head", C(0, 5.52, -0.1), 2.05, 0.26, RED)
	wing(k, -1, 1.45, 3, 0, 1.7, shirt, c)
	wing(k, 1, 1.45, 3, 0, 1.7, shirt, c)
	k.box("Hold_R", C(2.3, 2.2, -1.1) * A(-0.2, 0, 0.2), V(0.9, 1.7, 0.1), WHITE) -- билет
	k.box("Hold_R", C(2.3, 2.6, -1.18) * A(-0.2, 0, 0.2), V(0.92, 0.4, 0.08), BLUE)
end

-- Кондор Громила: огромные плечи, лысина с пушистым воротником, кожанка, в крыле мишка
function make.kondor(k)
	k.egg("Head", C(0, 4.48, -1.42), V(0.55, 0.16, 0.3), INK) -- рот
	local c, skin = rgb(58, 56, 76), rgb(240, 158, 140)
	k.feet(0.85, 1.3, rgb(100, 92, 100))
	k.egg("Body", C(0, 2.5, 0), V(3.9, 3.7, 2.8), c)
	k.egg("Body", C(0, 2.4, -0.5), V(1.9, 3, 2), WHITE)
	k.both(function(s)
		k.egg("Body", C(s * 1.7, 3.5, 0), V(1.7, 1.5, 1.8), c)
		k.box("Body", C(s * 0.95, 2.9, -1.35) * A(0.2, s * -0.25, s * 0.25), V(0.7, 1.5, 0.14), rgb(120, 74, 60))
	end)
	k.box("Body", C(0, 1.25, -1.15), V(2.4, 0.35, 0.3), WOOD)
	k.box("Body", C(0, 1.25, -1.35), V(0.5, 0.5, 0.12), YELLOW)
	for i = 0, 8 do -- воротник
		local a = i * math.pi * 2 / 9
		k.ball("Body", math.cos(a) * 1, 4.2, math.sin(a) * 0.85, 0.95, WHITE)
	end
	k.egg("Head", C(0, 5.1, -0.2), V(1.9, 1.9, 1.8), skin)
	k.face(5.25, -0.98, 0.48, 0.46)
	k.both(function(s) k.egg("Head", C(s * 0.5, 5.75, -1) * A(0, 0, s * 0.3), V(0.8, 0.24, 0.3), INK) end)
	k.egg("Head", C(0, 4.85, -1.35), V(0.8, 0.6, 1), WHITE)
	k.egg("Head", C(0, 4.6, -1.8) * A(0.6, 0, 0), V(0.5, 0.5, 0.6), YELLOW)
	k.egg("Head", C(0, 6.05, -0.5), V(0.5, 0.6, 1), RED) -- гребешок
	wing(k, -1, 2, 3.7, 0, 2.9, c, INK)
	wing(k, 1, 2, 3.7, 0, 2.9, c, INK)
	local bear = rgb(214, 160, 104)
	k.egg("Hold_R", C(3.1, 1.9, -1.1), V(1.1, 1.3, 1), bear)
	k.ball("Hold_R", 3.1, 2.9, -1.2, 1.05, bear)
	k.both(function(s)
		k.ball("Hold_R", 3.1 + s * 0.42, 3.35, -1.15, 0.42, bear)
		k.ball("Hold_R", 3.1 + s * 0.2, 3, -1.7, 0.14, INK)
		k.ball("Hold_R", 3.1 + s * 0.55, 1.9, -1.4, 0.45, bear)
		k.ball("Hold_R", 3.1 + s * 0.35, 1.25, -1.3, 0.5, bear)
	end)
	k.egg("Hold_R", C(3.1, 2.75, -1.65), V(0.5, 0.4, 0.3), rgb(250, 224, 184))
end

return Kit(make)
