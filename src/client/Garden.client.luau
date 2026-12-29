-- Вид карты «Садовый квартал». Есть модель из Blender (GardenMesh): ставим её.
-- Нет модели: собираем то же самое из обычных деталей Roblox.
-- Только внешний вид: стены и доставки в src/shared/Garden.luau, рисунок карты в maps/garden/build.py.
-- Меняешь место дома или дерева: поменяй и там, и там, иначе стена останется на старом месте.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Garden = require(Shared:WaitForChild("Garden"))
local Level = require(Shared:WaitForChild("Level"))
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)

local M = Enum.Material
local LOOKS: { [string]: { any } } = {
	Road = { Color3.fromRGB(132, 134, 168), M.Asphalt },
	Walk = { Color3.fromRGB(176, 176, 200), M.Concrete },
	Grass = { Color3.fromRGB(116, 184, 112), M.Grass },
	Path = { Color3.fromRGB(168, 146, 146), M.Cobblestone },
	Wood = { Color3.fromRGB(150, 112, 88), M.WoodPlanks },
	RoofA = { Color3.fromRGB(196, 100, 84), M.RoofShingles },
	RoofB = { Color3.fromRGB(80, 126, 164), M.RoofShingles },
	RoofC = { Color3.fromRGB(216, 164, 90), M.RoofShingles },
	Wall = { Color3.fromRGB(222, 210, 202), M.Plaster },
	Metal = { Color3.fromRGB(112, 122, 148), M.Metal },
	Dark = { Color3.fromRGB(44, 50, 70), M.SmoothPlastic },
	Orange = { Color3.fromRGB(240, 122, 40), M.SmoothPlastic },
	White = { Color3.fromRGB(228, 232, 240), M.SmoothPlastic },
	LeafA = { Color3.fromRGB(92, 180, 122), M.LeafyGrass },
	LeafB = { Color3.fromRGB(146, 200, 100), M.LeafyGrass },
	LeafC = { Color3.fromRGB(230, 140, 194), M.LeafyGrass },
	Flowers = { Color3.fromRGB(240, 180, 84), M.LeafyGrass },
	Glasshouse = { Color3.fromRGB(70, 140, 104), M.SmoothPlastic },
	Line = { Color3.fromRGB(190, 200, 222), M.SmoothPlastic },
	Water = { Color3.fromRGB(56, 138, 184), M.SmoothPlastic },
	Lamp = { Color3.fromRGB(255, 205, 125), M.Neon },
	Window = { Color3.fromRGB(225, 150, 70), M.Neon },
	Green = { Color3.fromRGB(0, 190, 80), M.Neon },
	Core = { Color3.fromRGB(60, 170, 220), M.Neon },
}
-- В модели из Blender светящиеся детали и стекло теплиц названы иначе.
LOOKS.Lamp_Neon, LOOKS.Window_Neon, LOOKS.Green_Neon, LOOKS.Core_Neon = LOOKS.Lamp, LOOKS.Window, LOOKS.Green, LOOKS.Core
local FLAT = { Road = true, Walk = true, Grass = true, Path = true, Line = true, Water = true, Green_Neon = true }
-- Газон вровень с полом, дорога чуть ниже: кружки и площадка доставки остаются сверху.
local DOWN = 0.18
local G = 0.12 -- верх газона до сдвига
local random = Random.new(7)

local garden = Instance.new("Folder")
garden.Name = "Garden"

local function add(p: BasePart, look: string, size: Vector3, place: CFrame): BasePart
	p.Name = look
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Color, p.Material = LOOKS[look][1], LOOKS[look][2]
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CastShadow = size.Y > 1
	p.Size = size
	p.CFrame = CFrame.new(0, -DOWN, 0) * place
	p.Parent = garden
	return p
end

-- Коробка: центр x, z, ширина, глубина, низ и верх.
local function box(x: number, z: number, w: number, d: number, y0: number, y1: number, look: string, turn: number?)
	return add(Instance.new("Part"), look, Vector3.new(w, y1 - y0, d), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, turn or 0, 0))
end

local UP = CFrame.Angles(0, 0, math.pi / 2)
local function disc(x: number, z: number, r: number, y0: number, y1: number, look: string)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	local result = add(p, look, Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(x, (y0 + y1) / 2, z) * UP)
	result.CastShadow = y1 - y0 > 1
	return result
end

local function ball(x: number, z: number, y: number, r: number, look: string)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	-- Случайный поворот, чтобы текстура листвы не повторялась.
	return add(p, look, Vector3.one * r * 2, CFrame.new(x, y, z) * CFrame.Angles(0, random:NextNumber(0, 6), 0))
end

-- Скат: высокая сторона смотрит туда, куда повёрнут turn (0: в сторону +Z).
local function wedge(x: number, z: number, w: number, d: number, y0: number, y1: number, look: string, turn: number)
	return add(Instance.new("WedgePart"), look, Vector3.new(w, y1 - y0, d), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, turn, 0))
end

-- Угол четырёхскатной крыши. sx, sz: в какую сторону от угла находится конёк.
local function corner(x: number, z: number, size: number, y0: number, y1: number, look: string, sx: number, sz: number)
	-- У CornerWedgePart без поворота вершина над углом +X, -Z.
	local turn = if sx > 0 then (if sz < 0 then 0 else -math.pi / 2) else (if sz < 0 then math.pi / 2 else math.pi)
	add(Instance.new("CornerWedgePart"), look, Vector3.new(size, y1 - y0, size), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, turn, 0))
end

local function tree(x: number, z: number, r: number)
	local pick = random:NextInteger(1, 4)
	local look = if pick <= 2 then "LeafA" elseif pick == 3 then "LeafB" else "LeafC"
	disc(x, z, r * 0.16, G, G + r, "Dark")
	ball(x, z, G + r * 1.3, r * 0.92, look)
	for i = 1, 4 do
		local a = i * 1.57 + random:NextNumber(-0.5, 0.5)
		ball(x + math.cos(a) * r * 0.6, z + math.sin(a) * r * 0.6, G + r * random:NextNumber(0.9, 1.4), r * random:NextNumber(0.5, 0.62), look)
	end
end

local function hedge(x0: number, z0: number, x1: number, z1: number, r: number)
	local n = math.max(1, math.floor(math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2) / (r * 1.6)))
	for i = 0, n do
		ball(x0 + (x1 - x0) * i / n, z0 + (z1 - z0) * i / n, G + r * 0.45, r * random:NextNumber(0.9, 1.1), "LeafB")
	end
end

local function lamp(x: number, z: number)
	disc(x, z, 0.22, G, G + 6, "Dark")
	disc(x, z, 0.7, G, G + 0.4, "Metal")
	ball(x, z, G + 6.3, 0.62, "Lamp")
end

local function house(x: number, z: number, w: number, d: number, roof: string)
	local h, long, short = 4.2, math.max(w, d), math.min(w, d)
	local along = d > w -- конёк вдоль Z
	box(x, z, w, d, G, G + h, "Wall")
	box(x, z, w + 0.3, d + 0.3, G, G + 0.5, "Walk") -- цоколь
	local eave, top = G + h - 0.1, G + h + short * 0.42
	local a = short / 2 + 0.7 -- ширина ската
	local ridge = (long - short) / 2 -- половина конька
	local function at(l: number, s: number): (number, number) -- вдоль дома и поперёк
		if along then
			return x + s, z + l
		end
		return x + l, z + s
	end
	for _, s in { -1, 1 } do
		local px, pz = at(0, s * a / 2)
		if along then
			wedge(px, pz, ridge * 2, a, eave, top, roof, -s * math.pi / 2)
		else
			wedge(px, pz, ridge * 2, a, eave, top, roof, if s < 0 then 0 else math.pi)
		end
		for _, l in { -1, 1 } do
			local cx, cz = at(l * (ridge + a / 2), s * a / 2)
			corner(cx, cz, a, eave, top, roof, math.sign(x - cx), math.sign(z - cz))
		end
	end
	box(x, z, if along then 0.5 else ridge * 2 + 0.4, if along then ridge * 2 + 0.4 else 0.5, top - 0.15, top + 0.15, "Metal")
	for _, k in { -0.22, 0.2 } do
		local px, pz = at(long * k, short * 0.22)
		box(px, pz, 1, 1, top - 2.2, top + 0.7, "Dark")
		box(px, pz, 0.55, 0.55, top + 0.7, top + 0.76, "Window")
	end
	local n = math.floor(long / 5)
	for i = 1, n do
		for _, s in { -1, 1 } do
			local px, pz = at(long * ((i - 0.5) / n - 0.5), s * short / 2)
			box(px, pz, if along then 0.2 else 1.7, if along then 1.7 else 0.2, G + 1.5, G + 3.1, "Window")
			box(px, pz, if along then 0.14 else 2.1, if along then 2.1 else 0.14, G + 1.3, G + 3.3, "Dark")
		end
	end
end

-- Плоский прямоугольник со скруглёнными углами.
local function slab(x0: number, x1: number, z0: number, z1: number, r: number, y1: number, look: string)
	local x, z, w, d = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
	box(x, z, w, d - r * 2, y1 - 0.5, y1, look)
	for _, s in { -1, 1 } do
		box(x, z + s * (d - r) / 2, w - r * 2, r, y1 - 0.5, y1, look)
		for _, t in { -1, 1 } do
			disc(x + t * (w / 2 - r), z + s * (d / 2 - r), r, y1 - 0.5, y1, look)
		end
	end
end

type Points = { { number } }
-- Плавная линия через точки.
local function smooth(points: Points, closed: boolean, steps: number): Points
	local out, n = {}, #points
	local function get(i: number)
		return if closed then points[(i - 1) % n + 1] else points[math.clamp(i, 1, n)]
	end
	for i = 1, if closed then n else n - 1 do
		local a, b, c, d = get(i - 1), get(i), get(i + 1), get(i + 2)
		for j = 0, steps - 1 do
			local t, p = j / steps, {}
			for k = 1, 2 do
				p[k] = 0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ^ 3)
			end
			table.insert(out, p)
		end
	end
	if not closed then
		table.insert(out, points[n])
	end
	return out
end

local function path(points: Points, width: number, top: number)
	local line = smooth(points, false, 5)
	for i, p in line do
		disc(p[1], p[2], width / 2, top - 0.3, top, "Path")
		local q = line[i + 1]
		if q then
			local dx, dz = q[1] - p[1], q[2] - p[2]
			box((p[1] + q[1]) / 2, (p[2] + q[2]) / 2, math.sqrt(dx * dx + dz * dz), width, top - 0.3, top - 0.01, "Path", -math.atan2(dz, dx))
		end
	end
end

-- Вода полосками по форме берега, по берегу камни. bank: x моста, там камней нет.
local function pond(points: Points, bank: number)
	local line = smooth(points, true, 10)
	for z = 45.5, 80.5 do
		local left, right = math.huge, -math.huge
		for i, p in line do
			local q = line[i % #line + 1]
			if (p[2] <= z) ~= (q[2] <= z) then
				local x = p[1] + (q[1] - p[1]) * (z - p[2]) / (q[2] - p[2])
				left, right = math.min(left, x), math.max(right, x)
			end
		end
		if right > left then
			box((left + right) / 2, z, right - left, 1, -0.4, G + 0.03, "Water").Reflectance = 0.12
		end
	end
	for i = 1, #line, 2 do
		local p = line[i]
		if math.abs(p[1] - bank) > 2 then
			ball(p[1], p[2], G, random:NextNumber(0.55, 1), "Walk")
		end
	end
end

local function buildFromParts()
	-- Земля, край карты, кварталы и дороги
	box(0, 0, 204, 204, -1, 0, "Road")
	for _, e in { { 0, -101, 204, 2 }, { 0, 101, 204, 2 }, { -101, 0, 2, 200 }, { 101, 0, 2, 200 } } do
		box(e[1], e[2], e[3], e[4], 0, 4, "Metal")
		box(e[1], e[2], math.max(e[3] - 4, 0.5), math.max(e[4] - 4, 0.5), 4, 4.15, "Green")
	end
	local BLOCKS = {
		{ -89, -37, -89, -52 }, { -23, -8, -89, -52 }, { 3, 17, -89, -52 }, { 28, 41, -89, -52 }, { 55, 89, -89, -52 },
		{ -89, -37, -38, 18 }, { -23, 41, -38, 18 }, { 55, 89, -38, 18 },
		{ -89, -37, 32, 89 }, { -23, 41, 32, 89 }, { 55, 89, 32, 89 },
	}
	for _, b in BLOCKS do
		slab(b[1], b[2], b[3], b[4], 3, 0.08, "Walk")
		slab(b[1] + 2, b[2] - 2, b[3] + 2, b[4] - 2, 2, G, "Grass")
	end
	for _, x in { -95, -30, 48, 95 } do
		for z = -91, 91, 6.5 do
			if not (x == -30 and math.abs(z - 25) < 30) and not (x == 48 and math.abs(z - 62) < 15) then
				box(x, z, 0.35, 2.4, 0, 0.04, "Line")
			end
		end
	end
	for _, z in { -95, -45, 25, 95 } do
		for x = -91, 91, 6.5 do
			if not (z == 25 and math.abs(x + 30) < 30) then
				box(x, z, 2.4, 0.35, 0, 0.04, "Line")
			end
		end
	end

	-- Круглая площадь с маяком: бордюр, поверх него дорога и въезды
	disc(-30, 25, 29, -0.4, 0.14, "Walk")
	box(-30, 25, 14, 62, -0.4, 0.15, "Road")
	box(-30, 25, 62, 14, -0.4, 0.155, "Road")
	disc(-30, 25, 27, -0.4, 0.16, "Road")
	disc(-30, 25, 12.5, 0, 0.6, "Walk")
	disc(-30, 25, 11.2, 0, 0.8, "Grass")
	for i = 1, 40 do
		local a = i / 40 * 2 * math.pi
		ball(-30 + math.cos(a) * 9.4, 25 + math.sin(a) * 9.4, 0.95, random:NextNumber(0.65, 0.9), "Flowers")
	end
	disc(-30, 25, 4.6, 0, 1.6, "Metal")
	disc(-30, 25, 2.8, 1.6, 3, "White")
	disc(-30, 25, 2.1, 3, 4.6, "White")
	ball(-30, 25, 6.6, 2.3, "Core")
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		box(-30 + math.cos(a) * 3.1, 25 + math.sin(a) * 3.1, 0.6, 0.6, 1.4, 8.4, "Orange", a)
	end

	-- Теплицы: лежачие цилиндры, наполовину в земле
	local function tube(x: number, z: number, length: number, r: number, look: string)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		return add(p, look, Vector3.new(length, r * 2, r * 2), CFrame.new(x, G + 1.2, z))
	end
	for _, z in { -79, -63 } do
		box(-63, z, 40, 10.6, G, G + 1.2, "Metal")
		tube(-63, z, 39, 5, "Glasshouse").Reflectance = 0.08
		for k = 0, 8 do
			tube(-82.3 + k * 4.83, z, 0.5, 5.2, "White")
		end
		box(-63, z, 39, 0.6, G + 6.1, G + 6.5, "Window")
	end
	hedge(-85, -71, -41, -71, 0.8)

	-- Рядные дома
	for i, x in { -15.5, 10, 34.5 } do
		house(x, -79, 7.5, 13, ({ "RoofA", "RoofB", "RoofC" })[i])
		house(x, -62, 7.5, 13, ({ "RoofB", "RoofC", "RoofA" })[i])
		lamp(x + 4.6, -70.5)
		hedge(x - 5, -85, x - 5, -57, 0.6)
	end

	-- Станция связи с тарелкой
	house(78, -60, 14, 9, "RoofB")
	disc(68, -76, 6, G, G + 1.5, "Metal")
	disc(68, -76, 1.4, G + 1.5, G + 7, "White")
	local dish = CFrame.new(68, 10, -76) * CFrame.Angles(0.45, 0, -0.35)
	for i, r in { 2.6, 4.6, 6, 6.9 } do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		add(p, if i == 4 then "Metal" else "White", Vector3.new(0.7, r * 2, r * 2), dish * CFrame.new(0, i * 0.6 - 2, 0) * UP)
	end
	local face = Instance.new("Part")
	face.Shape = Enum.PartType.Cylinder
	add(face, "White", Vector3.new(0.1, 12.6, 12.6), dish * CFrame.new(0, 0.8, 0) * UP)
	add(Instance.new("Part"), "Dark", Vector3.new(0.3, 4, 0.3), dish * CFrame.new(0, 2.6, 0))
	local eye = Instance.new("Part")
	eye.Shape = Enum.PartType.Ball
	add(eye, "Core", Vector3.one * 1.4, dish * CFrame.new(0, 4.8, 0))
	lamp(66, -64)

	-- Коттеджи
	house(-76, -27, 15, 9, "RoofC")
	house(-51, -26, 9, 14, "RoofA")
	house(-78, -3, 9, 15, "RoofB")
	house(-64, 8, 15, 9, "RoofA")
	hedge(-85, -13, -68, -13, 0.9)
	hedge(-63, -34, -63, -16, 0.9)
	lamp(-66, -10)
	lamp(-44, -14)

	-- Парк и беседка
	path({ { -22.6, -26 }, { -8, -24 }, { 4, -12 }, { 14, -10 }, { 28, -20 }, { 40.6, -22 } }, 5, G + 0.04)
	path({ { 14, -10 }, { 10, 2 }, { 16, 10 }, { 15, 17.6 } }, 4.5, G + 0.05)
	disc(14, -10, 8, -0.2, G + 0.055, "Path")
	disc(14, -10, 4.2, G, G + 0.7, "White")
	for i = 0, 5 do
		disc(14, -10, 5 - i * 0.85, G + 5 + i * 0.45, G + 5.45 + i * 0.45, "RoofB")
	end
	for i = 1, 8 do
		local a = (i - 0.5) * math.pi / 4
		disc(14 + math.cos(a) * 3.7, -10 + math.sin(a) * 3.7, 0.25, G + 0.6, G + 5.1, "White")
	end
	lamp(-10, -18)
	lamp(33, -14)
	lamp(19, 6)
	for k = 0, 15 do
		local a = math.rad(-78 + k * 5.2)
		local x, z = -30 + math.cos(a) * 31.5, 25 + math.sin(a) * 31.5
		if z < 14 and x > -20 then
			ball(x, z, G + 0.5, 1.05, "LeafB")
		end
	end

	-- Мастерская с окнами в крыше
	box(73, -10, 24, 40, G, G + 7, "Wall")
	box(73, -10, 24.3, 40.3, G, G + 0.8, "Walk")
	box(73, -10, 25, 41, G + 7, G + 7.8, "Metal")
	for i = 0, 3 do
		local z = -24.5 + i * 9.7
		wedge(73, z, 20, 6, G + 7.8, G + 10.6, "RoofB", math.pi)
		add(Instance.new("Part"), "Window", Vector3.new(18, 0.2, 4.6), CFrame.new(73, G + 9.25, z + 0.05) * CFrame.Angles(math.atan2(2.8, 6), 0, 0))
	end
	box(60.8, -10, 0.5, 9, G, G + 5, "Orange")
	for y = 1, 4 do
		box(60.6, -10, 0.3, 8.6, G + y - 0.06, G + y + 0.06, "Dark")
	end
	lamp(59, -21)
	lamp(59, 1)

	-- Посадочная площадка с челноком
	local PX, PZ = -64, 62
	disc(PX, PZ, 21, -0.2, G + 0.04, "Metal")
	disc(PX, PZ, 18.6, -0.2, G + 0.06, "Dark")
	for i = 1, 24 do
		local a = i * math.pi / 12
		box(PX + math.cos(a) * 17.2, PZ + math.sin(a) * 17.2, 0.7, 2.2, 0, G + 0.09, "Green", -a)
	end
	box(PX, PZ + 2.5, 6.6, 15, G + 1.6, G + 5.4, "White")
	wedge(PX, PZ - 8, 6.6, 6, G + 1.6, G + 5.4, "White", 0)
	add(Instance.new("Part"), "Core", Vector3.new(3.6, 0.2, 3.6), CFrame.new(PX, G + 4.05, PZ - 7.2) * CFrame.Angles(-math.atan2(3.8, 6), 0, 0))
	for _, s in { -1, 1 } do
		box(PX + s * 6, PZ + 7.5, 6, 4, G + 2.2, G + 3, "Orange")
		-- Скошенная передняя кромка крыла: лежачий клин.
		add(Instance.new("WedgePart"), "Orange", Vector3.new(0.8, 6, 6), CFrame.new(PX + s * 6, G + 2.6, PZ + 2.5) * CFrame.Angles(0, 0, s * math.pi / 2) * CFrame.Angles(0, 0, 0))
		box(PX + s * 2, PZ + 10.4, 2, 0.8, G + 2.4, G + 4.4, "Core")
		box(PX + s * 2, PZ + 9.4, 2.6, 1.6, G + 2.1, G + 4.7, "Dark")
		box(PX + s * 2.6, PZ + 5, 0.6, 0.6, G, G + 1.7, "Dark")
	end
	box(PX, PZ - 7, 0.6, 0.6, G, G + 1.7, "Dark")
	box(PX, PZ + 6.5, 0.7, 5, G + 5.4, G + 8, "Orange")
	lamp(-43, 82)
	lamp(-84, 41)

	-- Пруд, мост и сад
	pond({ { 41.5, 50 }, { 30, 47 }, { 18, 52 }, { 6, 58 }, { 4, 67 }, { 14, 74 }, { 26, 71 }, { 34, 77 }, { 41.5, 74 } }, 41)
	pond({ { 54.5, 50 }, { 64, 46 }, { 76, 52 }, { 82, 62 }, { 76, 73 }, { 66, 78 }, { 54.5, 74 } }, 55)
	box(48, 62, 14.6, 27, 0, 0.14, "Wood")
	for i = 0, 17 do
		box(48, 49.3 + i * 1.5, 14, 0.16, 0, 0.17, "Dark")
	end
	for _, x in { 41, 55 } do
		box(x, 62, 1.2, 28, 0, 2.2, "White")
		box(x, 62, 0.5, 27, 2.2, 2.35, "Green")
		for _, z in { 48.5, 75.5 } do
			box(x, z, 2, 2, 0, 3.6, "Orange")
			ball(x, z, 4.3, 0.7, "Lamp")
		end
	end
	house(5, 41.5, 14, 9, "RoofC")
	house(-14, 78, 9, 13, "RoofB")
	for _, p in { { 17, 42 }, { -4, 66 }, { 22, 83 }, { 70, 40 }, { 72, 84 } } do
		lamp(p[1], p[2])
	end

	for _, t in {
		{ 82, -80, 2.8 }, { 84, -73, 2.8 }, { 62, -60, 2.8 },
		{ -60, -8, 3.2 }, { -54, -7, 2.4 }, { -84, 13, 2.6 }, { -84, -34, 2.6 }, { -43, -33, 2.4 },
		{ -16, -14, 3.6 }, { -10, -6, 4.4 }, { -2, -31, 3.4 }, { 8, -31, 2.8 }, { 20, -30, 4 }, { 34, -31, 3.4 }, { 36, -4, 4.2 }, { 29, 3, 3.2 },
		{ 35, 11, 3.6 }, { 25, 13, 2.6 }, { 3, 9, 3.4 }, { -2, 1, 2.6 }, { 24, -3, 2.4 }, { -17, -32, 2.6 }, { 4, -2, 2 }, { -84, 84, 3 },
		{ -16, 62, 3.6 }, { -6, 58, 2.6 }, { 6, 83, 3.6 }, { 14, 82, 2.6 }, { 32, 84, 3.2 }, { 24, 40, 3.2 }, { 34, 38, 2.6 }, { 62, 38, 2.6 },
		{ 84, 38, 2.8 }, { 84, 80, 3.2 }, { 62, 84, 2.8 },
	} do
		tree(t[1], t[2], t[3])
	end
end

local function placeModel(meshes: Instance)
	for _, mesh in meshes:GetChildren() do
		local p = mesh:Clone() :: MeshPart
		local look = LOOKS[(string.gsub(p.Name, "_Neon$", ""))]
		if look then
			p.Color, p.Material = look[1], look[2]
		end
		p.CFrame = CFrame.new(0, -DOWN, 0) * p.CFrame
		p.CastShadow = not FLAT[p.Name]
		p.Parent = garden
	end
end

local WARM, COOL = Color3.fromRGB(255, 200, 125), Color3.fromRGB(125, 215, 255)
local function lights()
	local holder = Instance.new("Part") -- невидимая деталь в центре карты, на ней все фонари
	holder.Name = "Lights"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Position = Vector3.zero
	holder.Parent = garden
	for _, spot in Garden.lights do
		local at = Instance.new("Attachment")
		at.Position = Vector3.new(spot.x, spot.y, spot.z)
		at.Parent = holder
		local light = Instance.new("PointLight")
		light.Color = if spot.cool then COOL else WARM
		light.Range = 20
		light.Brightness = 1.2
		light.Parent = at
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built = false
local function refresh()
	if Level.id ~= "garden" then
		garden.Parent = nil
		return
	end
	if not built then
		built = true
		local meshes = Shared:FindFirstChild("GardenMesh")
		if meshes then
			placeModel(meshes)
		else
			buildFromParts()
		end
		lights()
	end
	garden.Parent = workspace
end

-- Простые коробки стен и старый пол на этой карте не видны.
local function hide(child: Instance)
	if Level.id == "garden" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end
