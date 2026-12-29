-- Персонажи карты «Садовый квартал», собраны из обычных деталей. Лицо смотрит в сторону -Z, правая рука (Arm_R) при x > 0.
-- Имена деталей как в Characters/README.md, по ним персонажа двигают танцы (src/client/GardenDances.luau).
local M = Enum.Material
local rgb = Color3.fromRGB
local WHITE, INK = rgb(250, 246, 236), rgb(34, 32, 44)
local LEAF, PINK, YELLOW = rgb(88, 166, 78), rgb(255, 150, 160), rgb(255, 204, 72)
local ORANGE, RED, WOOD = rgb(240, 134, 44), rgb(224, 66, 62), rgb(146, 98, 62)
local SKIN, STRAW, STEEL = rgb(255, 214, 178), rgb(238, 200, 116), rgb(140, 160, 176)
local PURPLE, BROWN = rgb(118, 82, 158), rgb(104, 74, 58)

local function builder(model: Model)
	local kit = {}
	local function part(name: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size = size
		p.CFrame = place
		p.Color = color
		p.Material = material or M.SmoothPlastic
		p.CastShadow = size.Magnitude > 0.8
		p.Parent = model
		return p
	end
	-- Шар или яйцо
	function kit.egg(name: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?)
		local p = part(name, place, size, color, material)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	function kit.ball(name: string, x: number, y: number, z: number, d: number, color: Color3, material: Enum.Material?)
		return kit.egg(name, CFrame.new(x, y, z), Vector3.one * d, color, material)
	end
	kit.box = part
	-- Столбик вдоль оси Y у place
	function kit.tube(name: string, place: CFrame, d: number, height: number, color: Color3, material: Enum.Material?)
		local p = part(name, place * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(height, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	-- Палочка между двумя точками
	function kit.stick(name: string, a: Vector3, b: Vector3, d: number, color: Color3, material: Enum.Material?)
		local p = part(name, CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new((b - a).Magnitude, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	-- Лицо: глаза, румянец и улыбка. z: где поверхность головы, gap: половина расстояния между глазами.
	function kit.face(y: number, z: number, gap: number, size: number)
		for _, s in { -1, 1 } do
			kit.egg("Head", CFrame.new(s * gap, y, z), Vector3.new(size, size * 1.2, size * 0.5), WHITE)
			kit.egg("Eye_Neon", CFrame.new(s * gap * 0.92, y - size * 0.04, z - size * 0.2), Vector3.new(size * 0.56, size * 0.72, size * 0.3), INK)
			kit.ball("Head", s * gap * 0.92 + size * 0.1, y + size * 0.16, z - size * 0.34, size * 0.18, WHITE, M.Neon)
			kit.egg("Head", CFrame.new(s * gap * 1.75, y - size * 0.8, z + size * 0.22), Vector3.new(size * 0.6, size * 0.36, size * 0.24), PINK)
		end
		for i = -2, 2 do
			kit.ball("Head", i * size * 0.17, y - size * 0.98 + math.abs(i) ^ 2 * size * 0.045, z - size * 0.02, size * 0.17, INK)
		end
	end
	-- Рука: плечо, кисть
	function kit.arm(right: boolean, from: Vector3, to: Vector3, d: number, sleeve: Color3, hand: Color3)
		local name = if right then "Arm_R" else "Arm_L"
		kit.stick(name, from, to, d, sleeve)
		kit.ball(name, from.X, from.Y, from.Z, d * 1.15, sleeve)
		kit.ball(name, to.X, to.Y, to.Z, d * 1.4, hand)
	end
	function kit.feet(gap: number, d: number, color: Color3)
		for _, s in { -1, 1 } do
			kit.egg("Body", CFrame.new(s * gap, d * 0.3, -d * 0.15), Vector3.new(d, d * 0.6, d * 1.4), color)
		end
	end
	return kit
end

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local make: { [string]: (k: any) -> () } = {}

-- Садовник Лейкин: соломенная шляпа, пышные усы, комбинезон и лейка
function make.leikin(k)
	k.feet(0.55, 0.95, rgb(196, 78, 60))
	k.egg("Body", C(0, 1.75, 0), V(2.5, 2.7, 2.1), rgb(74, 122, 176))
	k.egg("Body", C(0, 2.45, 0), V(2.25, 1.7, 1.95), rgb(250, 226, 170))
	k.box("Body", C(0, 2.2, -0.92), V(1.2, 1, 0.25), rgb(74, 122, 176))
	for _, s in { -1, 1 } do
		k.stick("Body", V(s * 0.5, 2.6, -0.95), V(s * 0.65, 3.2, -0.5), 0.2, rgb(74, 122, 176))
		k.ball("Body", s * 0.45, 2.55, -1.05, 0.22, YELLOW)
	end
	k.egg("Head", C(0, 4.1, 0), V(2.2, 2, 2), SKIN)
	k.face(4.25, -0.94, 0.42, 0.46)
	k.ball("Head", 0, 3.95, -1.05, 0.42, rgb(255, 178, 150))
	for _, s in { -1, 1 } do
		k.egg("Head", C(s * 0.42, 3.68, -1) * A(0, 0, -s * 0.35), V(0.95, 0.42, 0.4), rgb(236, 230, 220))
	end
	k.tube("Head", C(0, 4.85, 0), 3.5, 0.18, STRAW, M.Fabric)
	k.egg("Head", C(0, 5, 0), V(2, 1.5, 2), STRAW, M.Fabric)
	k.tube("Head", C(0, 5.02, 0), 2.04, 0.28, RED)
	k.ball("Head", 0.9, 5.15, -0.55, 0.45, WHITE)
	k.ball("Head", 0.98, 5.17, -0.76, 0.2, YELLOW)
	k.arm(false, V(-1.05, 2.75, 0), V(-1.6, 1.7, -0.35), 0.5, rgb(250, 226, 170), rgb(110, 170, 90))
	k.arm(true, V(1.05, 2.75, 0), V(1.55, 2.05, -0.9), 0.5, rgb(250, 226, 170), rgb(110, 170, 90))
	k.tube("Can", C(1.6, 1.6, -1.35), 1.15, 1.1, rgb(80, 180, 170), M.Metal)
	k.stick("Can", V(1.6, 1.4, -1.8), V(1.6, 2.15, -2.65), 0.24, rgb(80, 180, 170), M.Metal)
	k.tube("Can", C(1.6, 2.2, -2.7) * A(-0.8, 0, 0), 0.6, 0.2, YELLOW, M.Metal)
	k.stick("Can", V(1.6, 2.15, -1.7), V(1.6, 2.45, -1.3), 0.16, YELLOW)
	k.stick("Can", V(1.6, 2.45, -1.3), V(1.6, 2.1, -0.85), 0.16, YELLOW)
end

-- Тётя Тыква: круглая, в фартуке, с горячим пирогом
function make.tykva(k)
	k.feet(0.75, 1.05, rgb(120, 72, 48))
	for i = 0, 4 do
		k.egg("Body", C(0, 1.95, 0) * A(0, i * math.pi / 5, 0), V(4, 3.1, 1.7), if i % 2 == 0 then ORANGE else rgb(226, 116, 34))
	end
	k.egg("Body", C(0, 1.75, -1.35), V(2.2, 2.1, 1.2), WHITE)
	for i = -2, 2 do
		k.ball("Body", i * 0.42, 0.95 + math.abs(i) * 0.1, -1.75 + math.abs(i) * 0.12, 0.34, PINK)
	end
	for i = 0, 3 do
		k.egg("Head", C(0, 4.15, 0) * A(0, i * math.pi / 4, 0), V(2.5, 1.95, 1.3), if i % 2 == 0 then ORANGE else rgb(230, 120, 38))
	end
	k.face(4.3, -1.17, 0.45, 0.5)
	k.stick("Head", V(0, 4.95, 0), V(0.25, 5.6, 0), 0.38, rgb(92, 128, 58))
	k.egg("Head", C(0.75, 5.1, 0) * A(0, 0.3, -0.35), V(1.4, 0.22, 0.85), LEAF)
	k.egg("Head", C(-0.65, 5.1, -0.2) * A(0, -0.4, 0.35), V(1.2, 0.22, 0.75), LEAF)
	k.arm(false, V(-1.6, 2.7, -0.3), V(-0.95, 2.35, -1.95), 0.5, rgb(214, 92, 70), ORANGE)
	k.arm(true, V(1.6, 2.7, -0.3), V(0.95, 2.35, -1.95), 0.5, rgb(214, 92, 70), ORANGE)
	k.tube("Pie", C(0, 2.45, -2.2), 1.9, 0.35, STEEL, M.Metal)
	k.egg("Pie", C(0, 2.62, -2.2), V(1.8, 0.75, 1.8), rgb(234, 176, 92))
	for i = 0, 2 do
		k.box("Pie", C(0, 2.96 - math.abs(i - 1) * 0.06, -2.2 + (i - 1) * 0.42) , V(1.2 - math.abs(i - 1) * 0.3, 0.1, 0.14), rgb(255, 214, 140))
	end
	k.ball("Pie", 0, 3.05, -2.2, 0.3, RED)
end

-- Пчела Жужа: полоски, крылья и горшочек мёда
function make.zhuzha(k)
	k.feet(0.35, 0.55, INK)
	for _, s in { -1, 1 } do
		k.stick("Body", V(s * 0.35, 0.2, 0), V(s * 0.3, 1.1, 0.1), 0.18, INK)
	end
	k.egg("Body", C(0, 1.75, 0.1), V(1.9, 2.1, 1.9), YELLOW)
	for i, y in { 1.25, 1.85, 2.35 } do
		k.tube("Body", C(0, y, 0.1), ({ 1.78, 1.94, 1.66 })[i], 0.26, INK)
	end
	k.egg("Body", C(0, 1, 0.75) * A(0.7, 0, 0), V(0.3, 0.3, 0.8), INK)
	k.ball("Head", 0, 3.45, 0, 2, YELLOW)
	k.face(3.55, -0.9, 0.45, 0.58)
	for _, s in { -1, 1 } do
		k.stick("Head", V(s * 0.35, 4.3, -0.1), V(s * 0.7, 5, -0.35), 0.1, INK)
		k.ball("Head", s * 0.72, 5.05, -0.38, 0.32, ORANGE)
		local wing = if s < 0 then "Wing_L" else "Wing_R"
		k.egg(wing, C(s * 1.5, 2.9, 0.85) * A(0.2, s * 0.3, -s * 0.5), V(2.1, 1.35, 0.14), rgb(196, 232, 250)).Transparency = 0.25
		k.egg(wing, C(s * 1.2, 2, 0.85) * A(0.2, s * 0.3, s * 0.3), V(1.4, 0.95, 0.14), rgb(220, 242, 252)).Transparency = 0.25
	end
	k.arm(false, V(-0.8, 2.2, -0.3), V(-0.5, 1.75, -1.15), 0.26, INK, INK)
	k.arm(true, V(0.8, 2.2, -0.3), V(0.5, 1.75, -1.15), 0.26, INK, INK)
	k.egg("Honey", C(0, 1.65, -1.45), V(1.15, 1.1, 1.15), rgb(196, 112, 60))
	k.tube("Honey", C(0, 2.18, -1.45), 0.86, 0.22, rgb(255, 190, 60), M.Neon)
	k.egg("Honey", C(0.25, 1.95, -1.95), V(0.24, 0.6, 0.2), rgb(255, 190, 60))
end

-- Гном Редис: колпак, борода и редиска больше него
function make.gnom(k)
	k.feet(0.5, 0.95, BROWN)
	k.egg("Body", C(0, 1.4, 0), V(2.1, 2.2, 1.8), rgb(70, 140, 92))
	k.tube("Body", C(0, 1.2, 0), 2.08, 0.3, BROWN)
	k.box("Body", C(0, 1.2, -1), V(0.5, 0.42, 0.14), YELLOW, M.Metal)
	k.ball("Head", 0, 2.95, 0, 1.75, SKIN)
	k.face(3.1, -0.78, 0.36, 0.4)
	k.egg("Head", C(0, 2.25, -0.75), V(1.5, 1.5, 0.75), WHITE)
	k.egg("Head", C(0, 1.65, -0.85), V(0.8, 1, 0.55), WHITE)
	k.ball("Head", 0, 2.92, -0.95, 0.42, rgb(255, 166, 140))
	for i = 0, 5 do
		k.egg("Head", C(i * i * 0.022, 3.6 + i * 0.36, i * 0.05), V(1.95 - i * 0.32, 0.75, 1.95 - i * 0.32), RED)
	end
	k.ball("Head", 0.62, 5.65, 0.28, 0.42, WHITE)
	k.arm(false, V(-0.95, 2, -0.1), V(-1.3, 2.6, -1), 0.44, rgb(70, 140, 92), SKIN)
	k.arm(true, V(0.95, 2, -0.1), V(1.3, 2.6, -1), 0.44, rgb(70, 140, 92), SKIN)
	-- Редиска торчит сбоку, чтобы не закрывать лицо
	k.egg("Radish", C(1.95, 3.15, -1.1), V(1.7, 1.8, 1.7), rgb(232, 62, 110))
	k.egg("Radish", C(1.95, 2.15, -1.1), V(0.8, 1.2, 0.8), WHITE)
	k.stick("Radish", V(1.95, 1.9, -1.1), V(2.05, 1.15, -1.1), 0.12, WHITE)
	for i = -1, 1 do
		k.egg("Radish", C(1.95 + i * 0.4, 4.45, -1.1) * A(0, 0, -i * 0.4), V(0.5, 1.4, 0.2), LEAF)
	end
end

-- Улита: гоночный номер на раковине и срочное письмо
function make.ulita(k)
	k.egg("Body", C(0, 0.4, 0.4), V(1.9, 0.8, 4.6), rgb(238, 200, 150))
	k.egg("Body", C(0, 1.4, -0.85), V(1.5, 2.6, 1.3), rgb(238, 200, 150))
	local shell = C(0, 2.1, 0.9)
	k.egg("Shell", shell, V(2, 3.3, 3.3), rgb(196, 98, 116))
	for i, d in { 2.7, 1.9, 1.1 } do
		for _, s in { -1, 1 } do
			k.egg("Shell", shell * C(s * (0.62 + i * 0.16), 0, 0), V(0.6, d, d), if i % 2 == 1 then rgb(246, 176, 150) else rgb(196, 98, 116))
		end
	end
	k.tube("Shell", shell * C(0, 1.72, 0), 0.5, 0.2, YELLOW)
	k.stick("Shell", V(0, 3.8, 0.9), V(0, 4.9, 1.1), 0.1, STEEL)
	for i = 0, 3 do
		k.box("Shell", C(0, 4.72 - (i % 2) * 0.32, 1.35 + math.floor(i / 2) * 0.36), V(0.08, 0.32, 0.36), if i == 0 or i == 3 then INK else WHITE)
	end
	k.egg("Head", C(0, 3, -1.1), V(1.6, 1.5, 1.5), rgb(244, 208, 160))
	k.egg("Head", C(0, 3.35, -1.1), V(1.7, 1.15, 1.6), RED)
	k.box("Head", C(0, 3.72, -1.1), V(0.3, 0.35, 1.3), WHITE)
	for _, s in { -1, 1 } do
		k.stick("Head", V(s * 0.4, 3.5, -1.2), V(s * 0.62, 4.6, -1.4), 0.22, rgb(244, 208, 160))
		k.ball("Head", s * 0.62, 4.75, -1.4, 0.72, WHITE)
		k.ball("Eye_Neon", s * 0.6, 4.75, -1.68, 0.38, INK)
		k.egg("Head", C(s * 0.6, 2.85, -1.68), V(0.36, 0.22, 0.2), PINK)
	end
	for i = -2, 2 do
		k.ball("Head", i * 0.11, 2.65 + i * i * 0.03, -1.8, 0.12, INK)
	end
	k.arm(false, V(-0.65, 2, -1.2), V(-1.1, 1.75, -1.9), 0.24, rgb(238, 200, 150), rgb(238, 200, 150))
	k.arm(true, V(0.65, 2, -1.2), V(1.1, 1.75, -1.9), 0.24, rgb(238, 200, 150), rgb(238, 200, 150))
	k.box("Letter", C(1.15, 2.05, -2.1) * A(0, 0.25, 0.1), V(1.25, 0.85, 0.12), WHITE)
	k.ball("Letter", 1.13, 2.05, -2.18, 0.3, RED)
end

-- Подсолнух Сеня: горшок вместо ботинок и мешочек семечек
function make.senya(k)
	k.tube("Body", C(0, 0.55, 0), 1.9, 1.1, rgb(206, 110, 72), M.Plaster)
	k.tube("Body", C(0, 1.15, 0), 2.2, 0.32, rgb(222, 126, 84), M.Plaster)
	k.tube("Body", C(0, 1.33, 0), 1.8, 0.08, BROWN, M.Ground)
	k.tube("Body", C(0, 2.2, 0), 0.5, 1.9, LEAF)
	k.egg("Body", C(0, 1.6, -0.2), V(1.1, 0.4, 0.7), LEAF)
	for i = 0, 13 do
		local a = i * math.pi / 7
		k.egg("Head", C(math.cos(a) * 1.32, 4.4 + math.sin(a) * 1.32, 0.12) * A(0, 0, a), V(1.15, 0.62, 0.24), if i % 2 == 0 then YELLOW else rgb(255, 182, 48))
	end
	k.egg("Head", C(0, 4.4, 0), V(2.1, 2.1, 1), rgb(150, 96, 52))
	k.face(4.55, -0.44, 0.42, 0.48)
	k.arm(false, V(-0.2, 2.35, -0.05), V(-1.25, 2.15, -0.6), 0.2, LEAF, LEAF)
	k.egg("Arm_L", C(-1.35, 2.25, -0.6) * A(0, 0.4, 0.5), V(1.1, 0.22, 0.7), LEAF)
	k.arm(true, V(0.2, 2.35, -0.05), V(1.25, 2.45, -0.6), 0.2, LEAF, LEAF)
	k.egg("Arm_R", C(1.35, 2.55, -0.6) * A(0, -0.4, 0.5), V(1.1, 0.22, 0.7), LEAF)
	k.egg("Seeds", C(-1.4, 1.65, -0.8), V(1, 1.2, 0.9), rgb(214, 186, 140), M.Fabric)
	k.tube("Seeds", C(-1.4, 2.12, -0.8), 0.5, 0.16, RED)
	for i = -1, 1 do
		k.egg("Seeds", C(-1.4 + i * 0.22, 2.3, -0.85), V(0.16, 0.34, 0.12), INK)
	end
end

-- Ёж Колючкин: на иголках яблоки и листик
function make.ezh(k)
	k.feet(0.5, 0.7, rgb(150, 106, 76))
	k.egg("Body", C(0, 1.6, 0.25), V(2.6, 2.7, 2.4), BROWN)
	k.egg("Body", C(0, 1.45, -0.55), V(1.8, 2.1, 1.3), rgb(244, 214, 172))
	k.egg("Head", C(0, 3.1, -0.25), V(2, 1.8, 1.8), rgb(244, 214, 172))
	k.egg("Head", C(0, 3.35, 0.1), V(2.3, 1.95, 1.8), BROWN)
	k.face(3.15, -1.02, 0.42, 0.46)
	k.egg("Head", C(0, 2.92, -1.3), V(0.6, 0.45, 0.7), rgb(244, 214, 172))
	k.ball("Head", 0, 3.02, -1.65, 0.34, INK)
	for ring = 0, 3 do
		for i = 0, 6 do
			local up, side = 0.15 + ring * 0.42, (i - 3) * 0.42
			local dir = V(math.sin(side) * math.cos(up), math.sin(up), math.cos(side) * math.cos(up))
			local from = V(0, 1.75, 0.3) + dir * 1.1
			k.stick("Body", from, from + dir * 0.95, 0.17, if (i + ring) % 2 == 0 then rgb(214, 182, 140) else rgb(74, 52, 44))
		end
	end
	for i = -2, 2 do
		k.stick("Head", V(i * 0.35, 4, 0.2), V(i * 0.55, 4.75, 0.5), 0.17, if i % 2 == 0 then rgb(214, 182, 140) else rgb(74, 52, 44))
	end
	for _, a in { { -1, 2.9, 1.5, RED }, { 0.95, 2.6, 1.7, rgb(150, 200, 70) }, { 0.1, 3.4, 1.75, RED } } do
		k.ball("Apple", a[1], a[2], a[3], 0.95, a[4])
		k.stick("Apple", V(a[1], a[2] + 0.4, a[3]), V(a[1] + 0.08, a[2] + 0.72, a[3]), 0.08, WOOD)
	end
	k.arm(false, V(-0.95, 2.1, -0.5), V(-1.1, 1.6, -1.25), 0.4, rgb(150, 106, 76), rgb(244, 214, 172))
	k.arm(true, V(0.95, 2.1, -0.5), V(1.1, 1.75, -1.25), 0.4, rgb(150, 106, 76), rgb(244, 214, 172))
	k.ball("Snack", 1.15, 2.1, -1.55, 0.85, RED)
	k.egg("Snack", C(1.3, 2.62, -1.55) * A(0, 0, 0.5), V(0.45, 0.12, 0.25), LEAF)
end

-- Крот Фонарёв: каска с лампой, толстые очки, большие лапы и фонарь
function make.krot(k)
	k.feet(0.55, 0.95, PINK)
	k.egg("Body", C(0, 1.85, 0), V(2.6, 3.2, 2.3), rgb(78, 72, 98))
	k.egg("Body", C(0, 1.6, -0.65), V(1.7, 2.1, 1.3), rgb(128, 120, 150))
	k.egg("Head", C(0, 3.75, -0.1), V(2.1, 1.9, 2), rgb(78, 72, 98))
	k.egg("Head", C(0, 3.4, -1), V(1, 0.75, 0.9), rgb(128, 120, 150))
	k.ball("Head", 0, 3.5, -1.48, 0.45, PINK)
	for _, s in { -1, 1 } do
		k.tube("Head", C(s * 0.5, 3.95, -1.02) * A(math.pi / 2, 0, 0), 0.92, 0.16, YELLOW)
		k.tube("Head", C(s * 0.5, 3.95, -1.08) * A(math.pi / 2, 0, 0), 0.72, 0.16, rgb(214, 238, 250))
		k.ball("Eye_Neon", s * 0.46, 3.92, -1.18, 0.3, INK)
	end
	k.box("Head", C(0, 3.98, -1.06), V(0.24, 0.12, 0.12), YELLOW)
	for i = -2, 2 do
		k.ball("Head", i * 0.1, 3.12 + i * i * 0.03, -1.38, 0.11, INK)
	end
	k.egg("Head", C(0, 4.4, 0), V(2.3, 1.5, 2.3), YELLOW)
	k.tube("Head", C(0, 4.35, -0.1), 2.6, 0.16, rgb(236, 176, 50))
	k.tube("Head", C(0, 4.75, -1.02) * A(math.pi / 2, 0, 0), 0.6, 0.35, STEEL, M.Metal)
	k.tube("Head", C(0, 4.75, -1.2) * A(math.pi / 2, 0, 0), 0.46, 0.1, rgb(255, 240, 180), M.Neon)
	for _, s in { -1, 1 } do
		k.arm(s > 0, V(s * 1.05, 2.6, -0.1), V(s * 1.6, 1.95, -0.85), 0.5, rgb(78, 72, 98), PINK)
		for i = -1, 1 do
			k.stick(if s > 0 then "Arm_R" else "Arm_L", V(s * 1.6 + i * 0.2, 1.9, -1.05), V(s * 1.62 + i * 0.26, 1.75, -1.42), 0.14, WHITE)
		end
	end
	k.tube("Lantern", C(1.65, 0.75, -1.25), 0.85, 0.2, WOOD)
	k.tube("Lantern", C(1.65, 1.15, -1.25), 0.62, 0.7, rgb(255, 214, 110), M.Neon)
	k.tube("Lantern", C(1.65, 1.55, -1.25), 0.85, 0.2, WOOD)
	k.stick("Lantern", V(1.65, 1.6, -1.25), V(1.65, 1.95, -1.1), 0.12, WOOD)
end

return function(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	make[id](builder(model))
	return model
end
