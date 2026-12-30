-- Персонажи карты «Ледяной порт», собраны из обычных деталей. Лицо смотрит в сторону -Z, правая рука при x > 0.
-- Имена деталей: Body, Head, Eye_Neon, Arm_L, Arm_R. Hold_L и Hold_R: вещь в руке, Toy: то, что крутится само. По ним двигают PortDances.
local M = Enum.Material
local rgb = Color3.fromRGB
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, PINK = rgb(250, 250, 255), rgb(34, 36, 52), rgb(255, 160, 172)
local ORANGE, YELLOW, RED = rgb(255, 150, 60), rgb(255, 206, 84), rgb(222, 74, 72)
local NAVY, BLUE, TEAL, ICE = rgb(44, 62, 110), rgb(92, 150, 220), rgb(64, 166, 172), rgb(176, 226, 248)
local GREY, STEEL, WOOD = rgb(134, 150, 178), rgb(178, 192, 212), rgb(168, 116, 78)

local function builder(model: Model)
	local k = {}
	local function part(name: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name, p.Anchored = name, true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.CFrame, p.Color, p.Material = size, place, color, material or M.SmoothPlastic
		p.CastShadow = size.Magnitude > 0.8
		p.Parent = model
		return p
	end
	k.box = part
	function k.egg(name, place: CFrame, size: Vector3, color, material: Enum.Material?)
		local p = part(name, place, size, color, material)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	function k.ball(name, x, y, z, d, color, material: Enum.Material?)
		return k.egg(name, C(x, y, z), Vector3.one * d, color, material)
	end
	function k.tube(name, place: CFrame, d, height, color, material: Enum.Material?) -- столбик вдоль Y
		local p = part(name, place * A(0, 0, math.pi / 2), V(height, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	function k.stick(name, a: Vector3, b: Vector3, d, color, material: Enum.Material?)
		local p = part(name, CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0), V((b - a).Magnitude, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	function k.both(f: (number) -> ())
		f(-1)
		f(1)
	end
	-- Глаза и румянец
	function k.face(y, z, gap, size)
		k.both(function(s)
			k.egg("Head", C(s * gap, y, z), V(size, size * 1.2, size * 0.5), WHITE)
			k.egg("Eye_Neon", C(s * gap * 0.92, y - size * 0.04, z - size * 0.2), V(size * 0.56, size * 0.72, size * 0.3), INK)
			k.ball("Head", s * gap * 0.92 + size * 0.1, y + size * 0.16, z - size * 0.34, size * 0.18, WHITE, M.Neon)
			k.egg("Head", C(s * gap * 1.75, y - size * 0.8, z + size * 0.22), V(size * 0.6, size * 0.36, size * 0.24), PINK)
		end)
	end
	function k.arm(right: boolean, from: Vector3, to: Vector3, d, sleeve, hand)
		local name = if right then "Arm_R" else "Arm_L"
		k.stick(name, from, to, d, sleeve)
		k.ball(name, from.X, from.Y, from.Z, d * 1.15, sleeve)
		k.ball(name, to.X, to.Y, to.Z, d * 1.4, hand)
	end
	function k.feet(gap, d, color)
		k.both(function(s) k.egg("Body", C(s * gap, d * 0.3, -d * 0.15), V(d, d * 0.6, d * 1.4), color) end)
	end
	return k
end

local make: { [string]: (k: any) -> () } = {}

-- Докер Ластик: пингвин в каске и оранжевом жилете, под крылом ящик рыбы
function make.lastik(k)
	k.feet(0.6, 1.05, ORANGE)
	k.egg("Body", C(0, 2.1, 0), V(3, 3.9, 2.7), NAVY)
	k.egg("Body", C(0, 1.95, -0.45), V(2.3, 3.2, 2.1), WHITE)
	k.both(function(s)
		k.egg("Body", C(s * 1.02, 2.3, -0.5) * A(0, 0, s * 0.08), V(0.85, 2.5, 1.9), ORANGE)
		k.box("Body", C(s * 0.92, 2.25, -1.38) * A(0, s * -0.45, s * 0.08), V(0.22, 1.5, 0.12), YELLOW, M.Neon)
	end)
	k.egg("Head", C(0, 4.35, 0), V(2.5, 2.2, 2.3), NAVY)
	k.both(function(s) k.egg("Head", C(s * 0.5, 4.3, -0.55), V(1.15, 1.45, 1.2), WHITE) end)
	k.face(4.45, -1.05, 0.48, 0.52)
	k.egg("Head", C(0, 4, -1.4), V(0.7, 0.36, 0.9), ORANGE)
	k.egg("Head", C(0, 3.82, -1.3), V(0.5, 0.2, 0.6), RED)
	k.egg("Head", C(0, 5.15, 0.05), V(2.6, 1.5, 2.4), YELLOW) -- каска
	k.tube("Head", C(0, 5.02, -0.1), 2.85, 0.18, YELLOW)
	k.box("Head", C(0, 5.75, 0.05), V(0.4, 0.4, 1.9), ORANGE)
	k.arm(false, V(-1.4, 3, 0), V(-1.9, 1.9, -0.6), 0.6, NAVY, NAVY)
	k.arm(true, V(1.4, 3, 0), V(1.8, 2.1, -0.9), 0.6, NAVY, NAVY)
	k.box("Hold_R", C(2.3, 1.9, -1.3), V(1.7, 1, 1.4), WOOD, M.Wood)
	for i = -1, 1 do
		k.egg("Hold_R", C(2.3 + i * 0.45, 2.6, -1.3) * A(0.3, 0, i * -0.2), V(0.36, 1.1, 0.6), if i == 0 then rgb(255, 170, 130) else BLUE)
		k.egg("Hold_R", C(2.3 + i * 0.52, 3.2, -1.3) * A(0, 0, i * -0.2), V(0.5, 0.36, 0.14), if i == 0 then rgb(255, 170, 130) else BLUE)
	end
end

-- Тюлень Шлёп: серебристый чемпион с медалью, на носу крутится мяч
function make.shlyop(k)
	local c, light = rgb(140, 164, 200), rgb(218, 230, 246)
	k.egg("Body", C(0, 1.1, 1.2) * A(0.25, 0, 0), V(2.3, 1.7, 3.6), c)
	k.both(function(s) k.egg("Body", C(s * 0.75, 0.55, 3) * A(0, s * 0.5, 0), V(1, 0.3, 1.7), GREY) end)
	k.egg("Body", C(0, 2, 0), V(2.7, 3.5, 2.6), c)
	k.egg("Body", C(0, 1.85, -0.5), V(2, 2.8, 1.9), light)
	for _, p in { { -1.15, 2.4, 0.4 }, { 1.2, 1.8, 0.5 }, { 0.7, 2.9, 1 } } do
		k.ball("Body", p[1], p[2], p[3], 0.5, GREY)
	end
	k.egg("Head", C(0, 3.95, -0.25), V(2.3, 2, 2.2), c)
	k.face(4.2, -1.2, 0.52, 0.56)
	k.both(function(s)
		k.egg("Head", C(s * 0.3, 3.65, -1.35), V(0.75, 0.6, 0.6), light)
		for i = -1, 1 do
			k.stick("Head", V(s * 0.5, 3.65 + i * 0.1, -1.5), V(s * 1.35, 3.65 + i * 0.28, -1.55), 0.05, INK)
		end
	end)
	k.ball("Head", 0, 3.9, -1.62, 0.36, INK)
	k.egg("Head", C(0, 3.38, -1.42), V(0.4, 0.2, 0.2), INK)
	k.ball("Toy", 0, 5.9, -0.4, 1.9, RED)
	k.egg("Toy", C(0, 5.9, -0.4), V(1.94, 0.5, 1.94), WHITE)
	k.egg("Toy", C(0, 5.9, -0.4), V(0.5, 1.94, 1.94), YELLOW)
	k.both(function(s)
		local name = if s > 0 then "Arm_R" else "Arm_L"
		k.egg(name, C(s * 1.6, 1.7, -0.4) * A(0, 0, s * 0.6), V(0.5, 1.9, 1.1), GREY)
		k.stick("Body", V(s * 0.75, 3.1, -0.95), V(0, 2.4, -1.5), 0.14, RED)
	end)
	k.egg("Body", C(0, 2.2, -1.5), V(0.75, 0.75, 0.2), YELLOW, M.Metal)
end

-- Капитан Сосулька: ледяной, борода из сосулек, большая фуражка и подзорная труба
function make.sosulka(k)
	k.feet(0.6, 1, INK)
	k.egg("Body", C(0, 1.9, 0), V(2.6, 3.4, 2.2), NAVY)
	k.both(function(s)
		for i = 0, 2 do
			k.ball("Body", s * 0.42, 1.2 + i * 0.6, -1.08 + i * 0.02, 0.26, YELLOW, M.Metal)
		end
		k.box("Body", C(s * 1.2, 3.05, 0), V(0.9, 0.2, 0.9), YELLOW)
	end)
	k.egg("Head", C(0, 4.1, 0), V(2.2, 2, 2), ICE)
	k.face(4.25, -0.92, 0.42, 0.48)
	k.ball("Head", 0, 3.98, -1.12, 0.42, rgb(130, 200, 236))
	for i = -3, 3 do -- борода
		local long = 1.7 - math.abs(i) * 0.32
		k.egg("Head", C(i * 0.3, 3.45 - long * 0.32, -0.95 + math.abs(i) * 0.12), V(0.42, long, 0.42), if i % 2 == 0 then WHITE else ICE)
	end
	k.both(function(s) k.egg("Head", C(s * 0.36, 3.72, -1.08) * A(0, 0, s * -0.3), V(0.85, 0.34, 0.36), WHITE) end)
	k.tube("Head", C(0, 5, 0), 2.1, 0.6, NAVY) -- фуражка
	k.tube("Head", C(0, 5.45, 0) * A(-0.12, 0, 0), 2.7, 0.45, WHITE)
	k.egg("Head", C(0, 4.75, -1.05) * A(-0.25, 0, 0), V(1.7, 0.18, 1), INK)
	k.ball("Head", 0, 5.1, -1.05, 0.42, YELLOW, M.Metal)
	k.arm(false, V(-1.15, 2.9, 0), V(-1.6, 1.7, -0.5), 0.55, NAVY, WHITE)
	k.arm(true, V(1.15, 2.9, 0), V(1.7, 2.5, -1), 0.55, NAVY, WHITE)
	k.stick("Hold_R", V(1.7, 2.7, -0.6), V(1.75, 3.2, -1.7), 0.42, WOOD)
	k.stick("Hold_R", V(1.75, 3.15, -1.6), V(1.8, 3.6, -2.6), 0.56, YELLOW, M.Metal)
	k.stick("Hold_R", V(1.8, 3.6, -2.58), V(1.805, 3.64, -2.68), 0.48, rgb(120, 220, 250), M.Neon)
end

-- Боцман Пломбир: белый медведь в тельняшке, на шее свисток, в лапе связка носков
function make.plombir(k)
	k.feet(0.8, 1.35, WHITE)
	k.egg("Body", C(0, 2.2, 0), V(3.7, 4, 3), WHITE)
	for i = 0, 3 do -- тельняшка
		local w = ({ 3.52, 3.74, 3.66, 3.2 })[i + 1]
		k.egg("Body", C(0, 1.5 + i * 0.6, 0), V(w, 0.34, w * 0.82), BLUE)
	end
	k.tube("Body", C(0, 1, 0), 3.1, 0.36, INK)
	k.egg("Head", C(0, 4.75, -0.2), V(2.7, 2.3, 2.3), WHITE)
	k.both(function(s)
		k.egg("Head", C(s * 1.05, 5.75, 0), V(0.85, 0.85, 0.45), WHITE)
		k.egg("Head", C(s * 1.05, 5.72, -0.12), V(0.5, 0.5, 0.36), PINK)
	end)
	k.egg("Head", C(0, 4.35, -1.25), V(1.35, 0.95, 0.9), rgb(238, 240, 250))
	k.egg("Head", C(0, 4.62, -1.68), V(0.52, 0.36, 0.3), INK)
	k.egg("Head", C(0, 4.12, -1.66), V(0.46, 0.16, 0.14), INK)
	k.face(4.95, -1.22, 0.56, 0.5)
	k.egg("Head", C(0.15, 5.85, -0.1) * A(0, 0, -0.12), V(2, 0.6, 1.9), NAVY) -- бескозырка
	k.tube("Head", C(0.1, 5.62, -0.1) * A(0, 0, -0.12), 1.7, 0.3, WHITE)
	k.egg("Body", C(0, 3.1, -1.4), V(0.4, 0.5, 0.36), YELLOW, M.Metal)
	k.arm(false, V(-1.6, 3.2, 0), V(-2.2, 1.9, -0.6), 0.85, WHITE, WHITE)
	k.arm(true, V(1.6, 3.2, 0), V(2.15, 2.5, -1.1), 0.85, WHITE, WHITE)
	for i = -1, 1 do -- носки на верёвочке
		local c = ({ RED, YELLOW, TEAL })[i + 2]
		k.egg("Hold_R", C(2.2 + i * 0.5, 1.75, -1.5), V(0.42, 1.3, 0.42), c)
		k.egg("Hold_R", C(2.2 + i * 0.5, 1.2, -1.75), V(0.42, 0.42, 0.85), c)
		k.tube("Hold_R", C(2.2 + i * 0.5, 2.3, -1.5), 0.46, 0.24, WHITE)
	end
end

-- Маячник Мигалыч: в жёлтом дождевике, вместо шапки маленький маяк, усы и ключи
function make.migalych(k)
	k.feet(0.55, 1, TEAL)
	k.tube("Body", C(0, 1.1, 0), 2.7, 1.3, YELLOW)
	k.egg("Body", C(0, 2.1, 0), V(2.6, 2.8, 2.3), YELLOW)
	for i = 0, 2 do
		k.ball("Body", 0, 1.3 + i * 0.6, -1.28 + i * 0.05, 0.24, INK)
	end
	k.egg("Head", C(0, 3.95, 0), V(2.1, 1.9, 1.9), rgb(255, 214, 184))
	k.egg("Head", C(0, 4.05, 0.25), V(2.5, 2.2, 2), YELLOW) -- капюшон
	k.face(4.1, -0.86, 0.42, 0.46)
	k.both(function(s) k.egg("Head", C(s * 0.42, 3.55, -0.98) * A(0, 0, s * -0.3), V(0.95, 0.4, 0.4), rgb(214, 220, 232)) end)
	k.ball("Head", 0, 3.8, -1.05, 0.42, rgb(255, 170, 150))
	k.tube("Head", C(0, 5.05, 0.1), 2, 0.3, INK) -- маяк на голове
	k.tube("Head", C(0, 5.45, 0.1), 1.5, 0.5, RED)
	k.tube("Head", C(0, 5.9, 0.1), 1.35, 0.4, WHITE)
	k.tube("Head", C(0, 6.35, 0.1), 0.9, 0.5, rgb(255, 230, 140), M.Neon)
	k.egg("Head", C(0, 6.7, 0.1), V(1.4, 0.6, 1.4), RED)
	k.egg("Toy", C(0, 6.35, 0.1), V(2.6, 0.24, 0.24), rgb(255, 240, 180), M.Neon)
	k.arm(false, V(-1.1, 2.8, 0), V(-1.7, 1.8, -0.6), 0.55, YELLOW, TEAL)
	k.arm(true, V(1.1, 2.8, 0), V(1.6, 2.4, -1.1), 0.55, YELLOW, TEAL)
	k.tube("Hold_R", C(1.7, 2.1, -1.5), 0.95, 0.2, STEEL, M.Metal) -- фонарь
	k.egg("Hold_R", C(1.7, 2.65, -1.5), V(0.85, 1, 0.85), rgb(255, 226, 130), M.Neon)
	k.tube("Hold_R", C(1.7, 3.2, -1.5), 0.95, 0.24, STEEL, M.Metal)
end

-- Почтальон Рогач: длинноногий олень с шарфом, на рогах висят открытки, через плечо сумка
function make.rogach(k)
	local c, light = rgb(170, 122, 88), rgb(240, 220, 194)
	k.both(function(s)
		k.stick("Body", V(s * 0.5, 0.3, 0), V(s * 0.55, 1.8, 0), 0.5, c)
		k.egg("Body", C(s * 0.5, 0.28, -0.12), V(0.75, 0.55, 1), INK)
	end)
	k.egg("Body", C(0, 2.5, 0), V(2.1, 2.6, 1.9), c)
	k.egg("Body", C(0, 2.4, -0.42), V(1.5, 2, 1.35), light)
	k.tube("Body", C(0, 3.5, 0), 1.7, 0.5, RED) -- шарф
	k.box("Body", C(0.45, 2.75, -1) * A(0.1, 0, 0.12), V(0.55, 1.5, 0.2), RED)
	k.box("Body", C(0.38, 2.15, -1.02) * A(0.1, 0, 0.12), V(0.57, 0.2, 0.22), WHITE)
	k.egg("Head", C(0, 4.45, -0.1), V(1.9, 1.7, 1.7), c)
	k.egg("Head", C(0, 4.1, -0.95), V(1.15, 0.9, 1), light)
	k.ball("Head", 0, 4.38, -1.45, 0.5, RED)
	k.egg("Head", C(0, 3.92, -1.42), V(0.4, 0.15, 0.14), INK)
	k.face(4.72, -0.82, 0.42, 0.46)
	k.both(function(s)
		k.egg("Head", C(s * 1.15, 4.75, 0.1) * A(0, 0, s * 0.9), V(0.4, 1, 0.3), c)
		k.stick("Head", V(s * 0.4, 5.15, 0), V(s * 0.9, 6.1, 0.1), 0.24, WOOD)
		k.stick("Head", V(s * 0.9, 6.05, 0.1), V(s * 0.75, 6.9, 0), 0.2, WOOD)
		k.stick("Head", V(s * 0.85, 6, 0.1), V(s * 1.6, 6.5, 0), 0.2, WOOD)
		k.box("Head", C(s * 1.55, 6.3, -0.12) * A(0, 0, s * 0.2), V(0.85, 0.6, 0.08), WHITE)
		k.box("Head", C(s * 1.55, 6.3, -0.18) * A(0, 0, s * 0.2), V(0.3, 0.26, 0.05), if s < 0 then BLUE else RED)
	end)
	k.box("Body", C(-1.25, 2, -0.2), V(0.7, 1.2, 1.4), BLUE)
	k.box("Body", C(-1.3, 2.35, -0.2), V(0.72, 0.6, 1.5), rgb(70, 120, 190))
	k.arm(false, V(-0.95, 3.1, 0), V(-1.45, 2.7, -0.9), 0.42, c, INK)
	k.arm(true, V(0.95, 3.1, 0), V(1.45, 2.6, -1), 0.42, c, INK)
	k.box("Hold_R", C(1.55, 3, -1.35) * A(0, 0, 0.12), V(1.3, 0.9, 0.12), WHITE)
	k.box("Hold_R", C(1.55, 3, -1.43) * A(0, 0, 0.12), V(0.4, 0.34, 0.05), TEAL)
end

-- Моржиха Глыба: самая большая, в платке с узором, блестящие бивни и щётка
function make.morzhiha(k)
	local c, light, scarf = rgb(178, 124, 116), rgb(222, 178, 164), rgb(206, 66, 110)
	k.egg("Body", C(0, 1.9, 0.1), V(4.6, 3.8, 3.8), c)
	k.egg("Body", C(0, 1.7, -0.6), V(3.5, 3, 2.8), light)
	k.egg("Body", C(0, 0.6, 2), V(2.6, 0.8, 1.6), c)
	k.both(function(s) k.egg("Body", C(s * 1.3, 0.35, -1.2), V(1.4, 0.6, 1.8), c) end)
	k.egg("Head", C(0, 4.25, -0.3), V(2.9, 2.4, 2.4), c)
	k.egg("Head", C(0, 4.65, 0), V(3.2, 2.3, 2.6), scarf) -- платок
	for i, p in { { -1, 5.35, -0.75 }, { 0, 5.72, -0.75 }, { 1, 5.35, -0.75 } } do
		k.ball("Head", p[1], p[2], p[3], 0.36, if i == 2 then YELLOW else WHITE)
	end
	k.both(function(s) k.egg("Head", C(s * 0.5, 3.05, -1) * A(0, 0, s * 0.8), V(0.5, 1.1, 0.36), scarf) end)
	k.egg("Head", C(0, 4.3, -0.85), V(2.4, 1.7, 1.5), c)
	k.face(4.6, -1.52, 0.55, 0.5)
	k.both(function(s)
		k.egg("Head", C(s * 0.42, 3.85, -1.65), V(1, 0.8, 0.75), light)
		k.egg("Head", C(s * 0.5, 3.05, -1.75) * A(0.1, 0, s * 0.06), V(0.34, 1.5, 0.34), WHITE)
		for i = 0, 2 do
			k.ball("Head", s * (0.3 + i * 0.16), 3.9 - i % 2 * 0.18, -2, 0.09, INK)
		end
	end)
	k.egg("Head", C(0, 4.12, -1.95), V(0.55, 0.36, 0.3), INK)
	k.both(function(s)
		local name = if s > 0 then "Arm_R" else "Arm_L"
		k.egg(name, C(s * 2.4, 2.3, -0.7) * A(0.3, 0, s * 0.6), V(0.8, 2.3, 1.3), c)
	end)
	k.stick("Hold_R", V(3, 1.3, -1.4), V(3, 4.4, -1.6), 0.36, TEAL) -- щётка
	k.box("Hold_R", C(3, 4.6, -1.62), V(0.5, 1.3, 0.4), TEAL)
	k.box("Hold_R", C(3, 4.6, -2), V(0.44, 1.2, 0.5), WHITE)
end

-- Айсберг Лёва: ледяная гора с добрым лицом, на макушке сугроб и пингвинёнок, в руке эскимо
function make.aisberg(k)
	k.egg("Body", C(0, 0.35, 0), V(5, 0.8, 4.2), rgb(120, 200, 236))
	k.egg("Body", C(0, 1.9, 0), V(4.1, 4, 3.4), ICE)
	k.egg("Body", C(-1.4, 1.2, 0.2) * A(0, 0, 0.3), V(2, 2.8, 2.4), rgb(150, 212, 242))
	k.egg("Body", C(1.45, 1.1, 0.3) * A(0, 0, -0.3), V(1.9, 2.5, 2.4), rgb(196, 236, 252))
	k.egg("Head", C(0, 3.9, 0), V(3, 2.9, 2.6), ICE)
	k.box("Head", C(-0.95, 5, 0.2) * A(0.2, 0.4, 0.35), V(0.9, 1.6, 0.9), rgb(204, 240, 254))
	k.box("Head", C(0.9, 5.05, 0.3) * A(-0.1, 0.3, -0.3), V(0.8, 1.4, 0.8), rgb(150, 212, 242))
	k.egg("Head", C(0, 5.15, 0), V(2.5, 1, 2.2), WHITE)
	k.face(4.15, -1.2, 0.56, 0.6)
	k.egg("Head", C(0, 3.52, -1.27), V(0.6, 0.2, 0.2), INK)
	k.egg("Toy", C(0, 5.95, 0), V(0.9, 1.1, 0.85), NAVY) -- пингвинёнок
	k.egg("Toy", C(0, 5.88, -0.18), V(0.66, 0.85, 0.64), WHITE)
	k.egg("Toy", C(0, 6.1, -0.5), V(0.2, 0.14, 0.3), ORANGE)
	k.both(function(s) k.ball("Toy", s * 0.16, 6.25, -0.42, 0.13, INK) end)
	k.arm(false, V(-1.7, 2.7, -0.3), V(-2.5, 2, -1), 0.7, rgb(150, 212, 242), ICE)
	k.arm(true, V(1.7, 2.7, -0.3), V(2.4, 2.5, -1.2), 0.7, rgb(150, 212, 242), ICE)
	k.stick("Hold_R", V(2.45, 2.2, -1.5), V(2.45, 3.1, -1.55), 0.22, rgb(236, 206, 160))
	k.egg("Hold_R", C(2.45, 3.9, -1.55), V(1.1, 1.9, 0.75), rgb(110, 66, 50))
	k.egg("Hold_R", C(2.45, 4.45, -1.55), V(0.95, 0.9, 0.7), rgb(255, 246, 230))
end

return function(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	make[id](builder(model))
	return model
end
