-- Модели питомцев: собираются из простых деталей, поэтому ничего не нужно загружать в Roblox.
-- Питомец смотрит в -Z, стоит на y = 0, рост около 3 studs. Движения: PetModel.pose.
local PetModel = {}

local M = Enum.Material
local rgb = Color3.fromRGB
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi

type Piece = { part: BasePart, rest: CFrame, size: Vector3, group: string, look: { any }?, eye: boolean?, tone: Color3? }
export type Body = { model: Model, pieces: { Piece }, scale: number, pivots: { [string]: Vector3 }, floats: boolean, shown: number, shut: boolean? }

local WHITE, INK, GOLD, PINK = rgb(248, 248, 252), rgb(30, 32, 46), rgb(255, 200, 70), rgb(255, 150, 170)

-- Набор для сборки. k.g(группа): следующие детали двигаются вместе с ней.
local function kit(pieces: { Piece }, model: Instance)
	local k = { group = "body" }
	function k.g(name: string)
		k.group = name
	end
	local function add(shape: string, x, y, z, sx, sy, sz, color, r: CFrame?, material: Enum.Material?, see: number?): Part
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.Color, p.Material = V(sx, sy, sz), color, material or M.SmoothPlastic
		p.Transparency = see or 0
		if shape == "egg" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		elseif shape == "tube" then
			p.Shape = Enum.PartType.Cylinder
		elseif shape == "wedge" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Wedge
			mesh.Parent = p
		end
		p.Parent = model
		table.insert(pieces, { part = p, rest = move(x, y, z) * (r or CFrame.identity), size = p.Size, group = k.group })
		return p
	end
	function k.egg(...) return add("egg", ...) end
	function k.box(...) return add("box", ...) end
	function k.wedge(...) return add("wedge", ...) end
	-- Цилиндр вдоль X: длина, толщина, толщина
	function k.tube(...) return add("tube", ...) end
	function k.up(x, y, z, h, d, color, material: Enum.Material?) -- стоячий цилиндр
		return add("tube", x, y, z, h, d, d, color, turn(0, 0, pi / 2), material)
	end
	function k.both(f: (number) -> ())
		f(-1)
		f(1)
	end
	-- Глаза с бликом. d: размер, mood: sleepy прикрыты, star горят
	function k.eyes(x, y, z, d, mood: string?)
		local first = #pieces + 1
		k.both(function(s)
			if mood == "robot" then
				k.egg(s * x, y, z, d * 0.8, d, d * 0.4, rgb(110, 250, 255), nil, M.Neon)
				return
			end
			k.egg(s * x, y, z, d, d * 1.15, d * 0.5, WHITE)
			k.egg(s * x * 0.94, y - d * 0.04, z - d * 0.16, d * 0.66, d * 0.8, d * 0.3, INK)
			k.egg(s * x * 0.94 - d * 0.14, y + d * 0.18, z - d * 0.29, d * 0.24, d * 0.24, d * 0.1, WHITE, nil, M.Neon)
			if mood == "sleepy" then
				k.egg(s * x, y + d * 0.3, z - d * 0.05, d * 1.1, d * 0.7, d * 0.62, rgb(150, 130, 150))
			end
		end)
		for i = first, #pieces do
			pieces[i].eye = true
		end
	end
	function k.cheeks(x, y, z, color: Color3?)
		k.both(function(s) k.egg(s * x, y, z, 0.3, 0.18, 0.12, color or PINK) end)
	end
	return k
end

-- Заготовки тела ---------------------------------------------------------------

-- Четыре лапы: щенки, коты, лисы. ears: point | round | long | floppy, tail: thin | fluffy | short | curl
local function quad(k, o)
	local c, light = o.color, o.light or WHITE
	local far = o.long or 0 -- вытянутое тело
	k.egg(0, 1.05, 0.35 + far / 2, 1.45, 1.3, 1.9 + far, c)
	k.egg(0, 0.95, 0.1, 1.15, 1.1, 1.5, light)
	for i, z in { -0.2, 0.95 + far } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.42, 0.42, z, 0.8, 0.42, c)
			k.egg(s * 0.42, 0.14, z - 0.08, 0.5, 0.3, 0.62, o.paw or light)
		end)
	end
	k.g("head")
	local y, z = 2.05, -0.55
	k.egg(0, y, z, 1.75, 1.55, 1.5, o.face or c)
	if not o.nosnout then
		k.egg(0, y - 0.28, z - 0.68, 0.8, 0.55, 0.55, light)
		k.egg(0, y - 0.12, z - 0.94, 0.28, 0.2, 0.2, o.nose or INK)
	end
	k.eyes(0.4, y + 0.12, z - 0.62, o.eye or 0.44, o.mood)
	k.cheeks(0.62, y - 0.24, z - 0.58, o.cheek)
	k.both(function(s)
		local kind = o.ears or "point"
		if kind == "point" then
			k.egg(s * 0.55, y + 0.78, z + 0.05, 0.5, 0.95, 0.28, c, turn(0, 0, s * -0.28))
			k.egg(s * 0.55, y + 0.74, z - 0.06, 0.28, 0.62, 0.2, o.inner or PINK, turn(0, 0, s * -0.28))
		elseif kind == "round" then
			k.egg(s * 0.68, y + 0.65, z + 0.05, 0.62, 0.62, 0.3, c)
			k.egg(s * 0.68, y + 0.65, z - 0.06, 0.36, 0.36, 0.2, o.inner or PINK)
		elseif kind == "long" then
			k.egg(s * 0.38, y + 1.25, z + 0.1, 0.42, 1.6, 0.3, c, turn(0, 0, s * -0.16))
			k.egg(s * 0.38, y + 1.22, z, 0.22, 1.2, 0.2, o.inner or PINK, turn(0, 0, s * -0.16))
		elseif kind == "floppy" then
			k.egg(s * 0.9, y + 0.05, z + 0.02, 0.36, 1.05, 0.6, o.ear or c, turn(0, 0, s * 0.3))
		end
	end)
	k.g("tail")
	local tz = 1.25 + far
	local kind, tc = o.tail or "thin", o.tailColor or c
	if kind == "thin" then
		k.egg(0, 1.5, tz + 0.1, 0.28, 1.1, 0.28, tc, turn(0.5, 0, 0))
		k.egg(0, 2.1, tz + 0.3, 0.3, 0.6, 0.3, o.tip or tc)
	elseif kind == "fluffy" then
		k.egg(0, 1.55, tz + 0.35, 0.75, 1.5, 0.75, tc, turn(0.6, 0, 0))
		k.egg(0, 2.15, tz + 0.72, 0.5, 0.7, 0.5, o.tip or light, turn(0.6, 0, 0))
	elseif kind == "short" then
		k.egg(0, 1.3, tz + 0.05, 0.5, 0.5, 0.5, o.tip or tc)
	elseif kind == "curl" then
		for i = 0, 4 do
			local a = i * 1.1
			k.egg(math.cos(a) * 0.16, 1.4 + math.sin(a) * 0.16, tz + i * 0.07, 0.17, 0.17, 0.17, tc)
		end
	end
	k.g("body")
end

-- Птицы: круглое тело, клюв, крылья
local function bird(k, o)
	local c, belly = o.color, o.light or WHITE
	local fat = o.fat or 1
	k.egg(0, 1.15, 0.1, 1.5 * fat, 1.6, 1.7 * fat, c)
	k.egg(0, 1.02, -0.2, 1.15 * fat, 1.25, 1.35 * fat, belly)
	k.g("legA")
	k.both(function(s)
		k.up(s * 0.32, 0.25, 0, 0.5, 0.14, o.beak or GOLD)
		k.egg(s * 0.32, 0.06, -0.14, 0.4, 0.13, 0.55, o.beak or GOLD)
	end)
	k.g("head")
	local y, z = 2.15 + (o.neck or 0), -0.4
	if o.neck then
		k.egg(0, 1.9, -0.32, 0.62, 1 + o.neck * 1.5, 0.62, o.face or c)
	end
	k.egg(0, y, z, 1.35, 1.25, 1.25, o.face or c)
	k.egg(0, y - 0.1, z - 0.72, o.beakWide or 0.36, 0.26, o.beakLong or 0.5, o.beak or GOLD)
	k.eyes(0.36, y + 0.12, z - 0.52, o.eye or 0.38)
	k.cheeks(0.52, y - 0.16, z - 0.46)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * (0.82 * fat), 1.25, 0.2, 0.3, 1, 1.35, o.wing or c, turn(0.3, 0, s * 0.15))
		k.egg(s * (0.92 * fat), 1.1, 0.42, 0.24, 0.66, 0.95, o.wingTip or o.wing or c, turn(0.4, 0, s * 0.15))
	end)
	k.g("tail")
	for i = -1, 1 do
		k.egg(i * 0.26, 1.25, 1.15, 0.36, 0.18, 1, o.tail or o.wing or c, turn(0.35, i * 0.25, 0))
	end
	k.g("body")
end

-- Рыбы: плывут над полом
local function fish(k, o)
	local c, belly = o.color, o.light or WHITE
	local w, h, l = o.w or 1.3, o.h or 1.5, o.l or 2.1
	k.egg(0, 1.5, 0, w, h, l, c)
	k.egg(0, 1.5 - h * 0.13, -l * 0.06, w * 0.88, h * 0.8, l * 0.86, belly)
	k.eyes(w * 0.32, 1.62, -l * 0.41, o.eye or 0.44, o.mood)
	k.cheeks(w * 0.42, 1.3, -l * 0.38)
	k.g("tail")
	k.both(function(s)
		k.egg(0, 1.5 + s * 0.36, l * 0.5 + 0.4, 0.2, 0.62, 1, o.fin or c, turn(s * -0.65, 0, 0))
	end)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * (w * 0.5 + 0.2), 1.3, 0.1, 0.85, 0.16, 0.6, o.fin or c, turn(0, s * -0.4, s * -0.35))
	end)
	k.g("body")
	if not o.nofin then
		k.egg(0, 1.5 + h * 0.52, 0.15, 0.18, 0.75, 1.1, o.fin or c, turn(-0.35, 0, 0))
	end
end

-- Круглые малыши: слаймы, матрёшки, планеты
local function blob(k, o)
	local y = o.y or 1.25
	k.egg(0, y, 0, o.w or 2.1, o.h or 2.1, o.d or 2, o.color, nil, o.material, o.see)
	k.eyes(0.42, y + (o.eyeY or 0.2), -(o.d or 2) * 0.46, o.eye or 0.5, o.mood)
	k.cheeks(0.68, y - 0.12, -(o.d or 2) * 0.43)
	k.egg(0, y - 0.16, -(o.d or 2) * 0.49, 0.26, 0.14, 0.1, INK)
	if not o.nofeet then
		k.g("legA")
		k.both(function(s) k.egg(s * 0.5, 0.18, -0.15, 0.62, 0.36, 0.8, o.feet or o.color) end)
	end
	k.g("body")
end

-- Жуки: усики, лапки, крылья если есть
local function bug(k, o)
	local c = o.color
	k.egg(0, 1.05, 0.45, 1.6, 1.35, 1.9, c, nil, o.material)
	for i, z in { -0.1, 0.45, 1 } do
		k.g(if i == 2 then "legB" else "legA")
		k.both(function(s) k.egg(s * 0.75, 0.3, z, 0.2, 0.75, 0.2, INK, turn(0, 0, s * 0.45)) end)
	end
	k.g("head")
	k.egg(0, 1.5, -0.7, 1.3, 1.2, 1.1, o.face or c)
	k.eyes(0.34, 1.6, -1.15, o.eye or 0.44, o.mood)
	k.cheeks(0.5, 1.28, -1.12)
	k.both(function(s)
		k.egg(s * 0.35, 2.3, -0.75, 0.1, 0.9, 0.1, INK, turn(0, 0, s * -0.4))
		k.egg(s * 0.54, 2.75, -0.75, 0.28, 0.28, 0.28, o.tip or GOLD, nil, o.tipMaterial)
	end)
	if o.wing then
		k.both(function(s)
			k.g(if s < 0 then "wingL" else "wingR")
			k.egg(s * 0.95, 1.95, 0.5, 1.7, 0.12, 1.1, o.wing, turn(0, s * -0.3, s * 0.35), o.wingMaterial, o.wingSee or 0.25)
		end)
	end
	k.g("body")
end

local function crown(k, y, z, w: number?)
	local r = (w or 0.8) / 2
	k.up(0, y, z, 0.24, r * 2, GOLD, M.Metal)
	for i = 0, 5 do
		local a = i * pi / 3
		k.egg(math.cos(a) * r * 0.86, y + 0.24, z + math.sin(a) * r * 0.86, 0.17, 0.36, 0.17, GOLD, nil, M.Metal)
	end
	k.egg(0, y + 0.05, z - r, 0.17, 0.17, 0.1, rgb(255, 70, 110), nil, M.Neon)
end
local function spikes(k, color, n, rise: number?, material: Enum.Material?)
	for i = 0, n - 1 do
		for j = -2, 2 do
			local a, b = j * 0.5, -0.5 + i * 0.5
			local at = turn(b, 0, a) * V(0, 1.02, 0)
			k.egg(at.X * 0.95, 1.05 + at.Y * (rise or 0.95), 0.5 + at.Z * 1.1, 0.2, 0.95, 0.2, color, turn(b, 0, a), material)
		end
	end
end
local function flower(k, x, y, z, d, color, r: CFrame?)
	local base = move(x, y, z) * (r or CFrame.identity)
	for i = 0, 4 do
		local c = base * turn(0, 0, i * pi * 2 / 5) * move(0, d * 0.36, 0)
		k.egg(c.X, c.Y, c.Z, d * 0.5, d * 0.5, d * 0.22, color)
	end
	k.egg(base.X, base.Y, base.Z, d * 0.4, d * 0.4, d * 0.34, GOLD)
end
local function stripes(k, color)
	for i = 0, 2 do
		k.egg(0, 1.42, 0.05 + i * 0.45, 1.3, 0.72, 0.17, color)
	end
	k.g("head")
	for i = -1, 1 do
		k.egg(i * 0.26, 2.68, -0.72, 0.13, 0.36, 0.5, color)
	end
	k.g("body")
end

-- Питомцы ----------------------------------------------------------------------
local builds: { [string]: (any) -> boolean? } = {} -- true: летает или плавает

-- «Док 7»
function builds.boltik(k)
	local steel, orange = rgb(176, 190, 212), rgb(255, 140, 60)
	quad(k, { color = steel, light = rgb(226, 234, 246), ears = "floppy", ear = orange, paw = orange, tail = "thin", tip = orange, mood = "robot", nose = orange })
	k.g("head")
	k.up(0, 3.05, -0.5, 0.5, 0.12, steel, M.Metal)
	k.egg(0, 3.35, -0.5, 0.3, 0.3, 0.3, rgb(255, 90, 90), nil, M.Neon)
end
function builds.iskra(k)
	quad(k, { color = rgb(120, 126, 176), ears = "round", inner = rgb(120, 240, 255), tail = "thin", tip = rgb(120, 240, 255), light = rgb(214, 218, 246) })
	k.box(0, 1.25, 1.3, 0.7, 0.8, 0.4, rgb(255, 160, 70))
	k.both(function(s) k.egg(s * 0.2, 0.75, 1.45, 0.24, 0.5, 0.24, rgb(120, 240, 255), nil, M.Neon) end)
end
function builds.kubik(k)
	local c = rgb(96, 226, 200)
	k.box(0, 1.1, 0, 1.9, 1.9, 1.9, c, nil, M.Glass, 0.25)
	k.box(0, 1.05, 0.1, 1.2, 1.2, 1.2, rgb(60, 170, 190))
	k.eyes(0.42, 1.35, -1, 0.5)
	k.cheeks(0.66, 1.02, -0.98)
	k.egg(0, 0.95, -0.98, 0.3, 0.18, 0.12, INK)
	k.g("head")
	k.box(0.5, 2.25, 0.3, 0.45, 0.45, 0.45, c, turn(0.3, 0.5, 0.2), M.Glass, 0.2)
end
local function turtle(k, skin, shell, mark, material)
	k.egg(0, 1.05, 0.35, 2.2, 1.5, 2.3, shell, nil, material)
	k.egg(0, 0.72, 0.35, 2.35, 0.5, 2.45, mark)
	for i = 0, 5 do
		local a = i * pi / 3
		k.egg(math.cos(a) * 0.62, 1.55, 0.35 + math.sin(a) * 0.66, 0.55, 0.36, 0.55, mark)
	end
	k.egg(0, 1.74, 0.35, 0.6, 0.24, 0.6, mark)
	for i, z in { -0.45, 1.15 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s) k.egg(s * 0.95, 0.35, z, 0.7, 0.5, 0.75, skin) end)
	end
	k.g("tail")
	k.egg(0, 0.7, 1.65, 0.3, 0.26, 0.5, skin)
	k.g("head")
	k.egg(0, 1.5, -1.15, 1.35, 1.25, 1.2, skin)
	k.eyes(0.36, 1.65, -1.62, 0.42)
	k.cheeks(0.52, 1.32, -1.6)
	k.egg(0, 1.36, -1.72, 0.26, 0.1, 0.1, INK)
	k.g("body")
end
function builds.gaechka(k)
	turtle(k, rgb(150, 220, 190), rgb(140, 152, 176), rgb(255, 180, 70), M.DiamondPlate)
	k.g("body")
	k.up(0, 2, 0.35, 0.3, 0.7, rgb(210, 220, 234), M.Metal)
	k.up(0, 2.08, 0.35, 0.3, 0.34, INK)
end
function builds.orbi(k)
	blob(k, { color = rgb(255, 160, 110), y = 1.6, nofeet = true })
	k.egg(0.3, 2.1, -0.55, 0.9, 0.4, 0.9, rgb(255, 196, 140))
	k.egg(-0.4, 1, -0.1, 1.2, 0.4, 1.5, rgb(236, 120, 96))
	k.g("spin")
	for i = 0, 19 do
		local a = i * pi / 10
		k.egg(math.cos(a) * 1.65, 1.2 + math.cos(a) * 0.12, math.sin(a) * 1.65, 0.62, 0.14, 0.62, if i % 2 == 0 then rgb(255, 226, 150) else rgb(190, 150, 255), nil, M.Neon)
	end
	return true
end
function builds.kometa(k)
	quad(k, { color = rgb(80, 96, 190), light = rgb(214, 232, 255), ears = "point", inner = rgb(120, 220, 255), tail = "fluffy", tailColor = rgb(120, 220, 255), tip = WHITE })
	k.g("tail")
	for i = 1, 3 do
		k.egg((i - 2) * 0.35, 2.4 + i % 2 * 0.3, 2.3 + i * 0.15, 0.3, 0.3, 0.3, rgb(190, 246, 255), nil, M.Neon)
	end
	k.g("head")
	k.egg(0, 2.72, -0.95, 0.3, 0.3, 0.16, rgb(255, 230, 120), nil, M.Neon)
end
function builds.antenka(k)
	bug(k, { color = rgb(150, 110, 230), face = rgb(180, 236, 120), tip = rgb(120, 255, 230), tipMaterial = M.Neon, eye = 0.58 })
	for i = 0, 2 do
		k.egg(0, 1.72 - math.abs(i - 1) * 0.12, 0.05 + i * 0.45, 0.42, 0.2, 0.34, rgb(120, 255, 230), nil, M.Neon)
	end
end
function builds.neonik(k)
	local glow = rgb(255, 80, 200)
	quad(k, { color = rgb(38, 34, 66), light = rgb(66, 58, 110), ears = "point", inner = glow, tail = "thin", tip = rgb(80, 240, 255), paw = rgb(80, 240, 255), nose = glow, cheek = glow })
	for i = 0, 2 do
		k.egg(0, 1.5, 0.05 + i * 0.45, 1.1, 0.5, 0.1, if i == 1 then glow else rgb(80, 240, 255), nil, M.Neon)
	end
	k.g("head")
	k.box(0, 2.17, -1.22, 1.35, 0.42, 0.18, rgb(80, 240, 255), nil, M.Neon, 0.3)
end
function builds.meteor(k)
	quad(k, { color = rgb(104, 88, 96), light = rgb(222, 196, 176), ears = "round", inner = rgb(255, 150, 80), tail = "none" })
	spikes(k, rgb(74, 62, 72), 4, 1, M.Slate)
	for _, a in { { -0.4, 1.9, 0.3 }, { 0.5, 1.7, 0.8 }, { 0, 2.05, 0.9 }, { 0.2, 1.95, 0 } } do
		k.egg(a[1], a[2], a[3], 0.36, 0.36, 0.36, rgb(255, 130, 40), nil, M.Neon)
	end
end
function builds.zvezdoryk(k)
	local gold, night = rgb(255, 206, 90), rgb(70, 56, 150)
	quad(k, { color = gold, light = rgb(255, 240, 200), ears = "none", tail = "thin", tip = night, eye = 0.48 })
	k.g("head")
	for i = 0, 13 do
		local a = i * pi / 7
		k.egg(math.cos(a) * 0.98, 2.05 + math.sin(a) * 0.92, -0.3, 0.72, 0.72, 0.5, if i % 2 == 0 then night else rgb(140, 100, 240))
	end
	for i = 0, 6 do
		local a = i * pi * 2 / 7 + 0.3
		k.egg(math.cos(a) * 1.22, 2.05 + math.sin(a) * 1.15, -0.45, 0.2, 0.2, 0.2, rgb(255, 246, 190), nil, M.Neon)
	end
	crown(k, 3.1, -0.55)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 2 do
			k.egg(s * (1.25 + i * 0.35), 1.85 + i * 0.25, 0.6 + i * 0.2, 1.1, 0.16, 0.6, if i == 1 then rgb(180, 150, 255) else night, turn(0, s * -0.4, s * (0.5 + i * 0.15)), M.Neon, 0.1)
		end
	end)
end
function builds.nloshka(k)
	k.egg(0, 1.4, 0, 3, 0.9, 3, rgb(176, 188, 214), nil, M.Metal)
	k.egg(0, 1.2, 0, 1.8, 0.7, 1.8, rgb(120, 255, 200), nil, M.Neon)
	k.egg(0, 2.1, 0, 1.15, 1.2, 1.1, rgb(150, 236, 130))
	k.eyes(0.28, 2.2, -0.5, 0.42)
	k.egg(0, 1.86, -0.54, 0.24, 0.1, 0.1, INK)
	k.egg(0, 2.05, 0, 1.75, 1.8, 1.75, rgb(190, 240, 255), nil, M.Glass, 0.72)
	k.g("spin")
	for i = 0, 7 do
		local a = i * pi / 4
		k.egg(math.cos(a) * 1.32, 1.4, math.sin(a) * 1.32, 0.3, 0.3, 0.3, if i % 2 == 0 then rgb(255, 220, 90) else rgb(255, 110, 180), nil, M.Neon)
	end
	return true
end

-- «Москва»
function builds.gosha(k)
	bird(k, { color = rgb(140, 152, 176), light = rgb(190, 200, 218), wing = rgb(110, 122, 150), wingTip = rgb(70, 78, 104), face = rgb(96, 130, 150), beak = rgb(236, 160, 130) })
	k.g("head")
	k.egg(0, 1.78, -0.35, 1.08, 0.36, 1.05, rgb(110, 200, 150))
	k.up(0.1, 2.8, -0.35, 0.14, 1.2, rgb(60, 76, 120))
	k.egg(0.1, 2.88, -0.35, 1.15, 0.5, 1.1, rgb(70, 90, 150))
end
function builds.murka(k)
	quad(k, { color = rgb(236, 150, 76), light = rgb(255, 236, 212), ears = "point", tail = "fluffy", tailColor = rgb(236, 150, 76), nose = PINK })
	stripes(k, rgb(186, 98, 44))
	k.egg(0, 1.42, -0.72, 0.95, 0.24, 0.5, rgb(210, 50, 70))
	k.egg(0, 1.25, -1.02, 0.28, 0.28, 0.28, GOLD, nil, M.Metal)
end
function builds.chik(k)
	bird(k, { color = rgb(160, 112, 78), light = rgb(240, 222, 196), wing = rgb(120, 80, 56), wingTip = rgb(76, 52, 42), beak = rgb(80, 70, 70), fat = 0.95, beakLong = 0.36 })
	k.g("head")
	k.egg(0, 2.62, -0.3, 0.95, 0.5, 1, rgb(120, 80, 56))
	k.egg(0, 1.72, -0.72, 0.7, 0.4, 0.5, rgb(64, 52, 52))
end
function builds.taksik(k)
	local yellow = rgb(255, 206, 60)
	quad(k, { color = yellow, light = rgb(255, 240, 200), ears = "floppy", ear = rgb(186, 120, 40), long = 0.9, tail = "thin", paw = INK })
	for i = 0, 6 do
		k.both(function(s)
			k.box(s * 0.7, 1.15 + (i % 2) * 0.17, -0.1 + i * 0.26, 0.1, 0.17, 0.26, INK)
		end)
	end
	k.box(0, 1.9, 0.8, 0.8, 0.34, 0.4, rgb(255, 160, 40), nil, M.Neon)
end
function builds.matreshik(k)
	local red = rgb(214, 48, 66)
	k.egg(0, 1.05, 0, 2, 2.1, 1.9, red)
	k.egg(0, 2.2, 0, 1.55, 1.5, 1.5, red)
	k.egg(0, 2.2, -0.36, 1.12, 1.08, 0.9, rgb(255, 222, 190))
	k.egg(0, 2.62, -0.5, 0.95, 0.4, 0.62, rgb(120, 70, 40))
	k.eyes(0.26, 2.22, -0.76, 0.32)
	k.cheeks(0.4, 2, -0.72, rgb(255, 110, 120))
	k.egg(0, 1.9, -0.79, 0.2, 0.12, 0.1, rgb(214, 48, 66))
	k.egg(0, 1, -0.3, 1.45, 1.45, 1.42, rgb(255, 226, 130))
	flower(k, 0, 1.05, -1.02, 0.7, rgb(255, 90, 130))
	flower(k, -0.5, 0.6, -0.92, 0.42, rgb(90, 140, 240))
	flower(k, 0.5, 0.6, -0.92, 0.42, rgb(90, 140, 240))
	k.up(0, 0.12, 0, 0.24, 1.5, GOLD)
end
function builds.belka(k)
	quad(k, { color = rgb(200, 96, 52), light = rgb(255, 230, 204), ears = "point", tail = "none", eye = 0.48 })
	k.g("tail")
	k.egg(0, 1.7, 1.5, 0.95, 1.9, 0.85, rgb(214, 108, 58), turn(-0.15, 0, 0))
	k.egg(0, 2.75, 1.25, 0.9, 1, 1.1, rgb(236, 140, 84))
	k.g("legA")
	k.egg(0, 1.05, -1.02, 0.5, 0.55, 0.5, rgb(190, 130, 70))
	k.egg(0, 1.32, -1.02, 0.56, 0.3, 0.56, rgb(120, 78, 46))
end
function builds.samovar(k)
	k.egg(0, 1.5, 0, 1.9, 1.95, 1.9, GOLD, nil, M.Metal)
	k.up(0, 0.35, 0, 0.5, 1.1, rgb(220, 150, 50), M.Metal)
	k.up(0, 0.12, 0, 0.24, 1.5, rgb(220, 150, 50), M.Metal)
	k.up(0, 2.45, 0, 0.24, 1.25, rgb(220, 150, 50), M.Metal)
	k.eyes(0.42, 1.75, -0.86, 0.48)
	k.cheeks(0.66, 1.42, -0.78)
	k.up(0, 1.15, -1.1, 0.5, 0.22, rgb(220, 150, 50), M.Metal)
	k.egg(0, 1.42, -1.1, 0.42, 0.2, 0.3, rgb(210, 50, 60))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.12, 1.7, 0, 0.5, 0.24, 0.24, rgb(210, 50, 60))
		k.egg(s * 1.32, 1.95, 0, 0.24, 0.6, 0.24, rgb(210, 50, 60))
	end)
	k.g("head")
	k.egg(0, 2.85, 0, 0.95, 0.75, 0.95, rgb(240, 246, 255))
	k.egg(0, 2.85, -0.1, 0.8, 0.4, 0.85, rgb(80, 130, 220))
	k.egg(0.7, 2.95, 0, 0.5, 0.18, 0.18, rgb(240, 246, 255), turn(0, 0, 0.6))
end
function builds.mishka(k)
	local brown = rgb(136, 88, 58)
	quad(k, { color = brown, light = rgb(222, 184, 144), ears = "none", tail = "short", eye = 0.42 })
	k.g("head")
	k.egg(0, 2.72, -0.45, 1.95, 0.75, 1.7, rgb(96, 88, 92))
	k.egg(0, 2.72, -1.12, 1.25, 0.72, 0.5, rgb(130, 120, 122))
	k.both(function(s) k.egg(s * 0.98, 2.2, -0.45, 0.42, 1.25, 0.75, rgb(130, 120, 122)) end)
	k.egg(0, 2.8, -1.38, 0.34, 0.34, 0.14, rgb(230, 60, 60), nil, M.Neon)
	k.g("body")
	k.egg(0, 1.5, -0.45, 1.25, 0.35, 0.95, rgb(214, 50, 62))
	k.egg(0.42, 1.12, -0.85, 0.36, 0.8, 0.2, rgb(214, 50, 62))
end
function builds.mashinist(k)
	quad(k, { color = rgb(92, 100, 120), light = rgb(230, 234, 242), ears = "point", tail = "thin", tip = WHITE, nose = PINK })
	k.egg(0, 1.12, 0.35, 1.52, 1.25, 1.45, rgb(40, 84, 170))
	k.egg(0, 1.3, -0.42, 0.24, 0.24, 0.2, GOLD, nil, M.Metal)
	k.g("head")
	k.up(0, 2.82, -0.55, 0.36, 1.25, rgb(36, 60, 130))
	k.egg(0, 3.02, -0.5, 1.6, 0.36, 1.5, rgb(40, 84, 170))
	k.egg(0, 2.68, -1.18, 1, 0.14, 0.62, INK)
	k.egg(0, 2.88, -1.17, 0.36, 0.36, 0.12, rgb(230, 50, 60), nil, M.Neon)
end
function builds.zharptica(k)
	local fire, hot = rgb(255, 120, 40), rgb(255, 214, 80)
	bird(k, { color = fire, light = hot, wing = rgb(236, 64, 50), wingTip = hot, face = rgb(255, 150, 50), beak = GOLD, tail = fire, eye = 0.42 })
	k.g("head")
	for i = -1, 1 do
		k.egg(i * 0.28, 3.05 + (1 - math.abs(i)) * 0.2, -0.3, 0.17, 0.9, 0.17, hot, turn(0, 0, i * -0.4), M.Neon)
		k.egg(i * 0.5, 3.5 + (1 - math.abs(i)) * 0.25, -0.3, 0.3, 0.3, 0.3, rgb(255, 80, 120), nil, M.Neon)
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 3 do
			k.egg(s * (1.3 + i * 0.32), 1.6 + i * 0.28, 0.3 + i * 0.1, 1.2, 0.14, 0.5, if i % 2 == 0 then hot else fire, turn(0, s * -0.2, s * (0.3 + i * 0.2)), M.Neon)
		end
	end)
	k.g("tail")
	for i = -2, 2 do
		k.egg(i * 0.42, 1.55 + (2 - math.abs(i)) * 0.35, 1.9, 0.3, 0.2, 2, fire, turn(0.55, i * 0.3, 0), M.Neon)
		local tip = turn(0.55, i * 0.3, 0) * V(0, 0, 1)
		k.egg(i * 0.42 + tip.X, 1.55 + (2 - math.abs(i)) * 0.35 + tip.Y, 1.9 + tip.Z, 0.55, 0.24, 0.6, hot, nil, M.Neon)
		k.egg(i * 0.42 + tip.X, 1.65 + (2 - math.abs(i)) * 0.35 + tip.Y, 1.9 + tip.Z, 0.26, 0.24, 0.3, rgb(60, 120, 255), nil, M.Neon)
	end
end
function builds.petushok(k)
	local red = rgb(224, 48, 56)
	bird(k, { color = GOLD, light = rgb(255, 236, 160), wing = rgb(240, 160, 40), wingTip = red, beak = rgb(255, 150, 40), neck = 0.25 })
	k.g("head")
	for i = 0, 2 do
		k.egg(0, 3.08 - math.abs(i - 1) * 0.1, -0.7 + i * 0.32, 0.24, 0.5, 0.4, red)
	end
	k.egg(0, 1.98, -1.05, 0.26, 0.45, 0.2, red)
	k.g("tail")
	for i = -2, 2 do
		k.egg(i * 0.2, 2 + (2 - math.abs(i)) * 0.18, 1.45, 0.24, 1.7, 0.5, if i % 2 == 0 then red else rgb(40, 130, 120), turn(0.65, 0, i * -0.22))
	end
end

-- «Садовый квартал»
function builds.tochka(k)
	bug(k, { color = rgb(226, 52, 52), face = INK, tip = rgb(226, 52, 52) })
	k.egg(0, 1.12, 0.45, 0.1, 1.34, 1.92, INK)
	k.both(function(s)
		for i = 0, 2 do
			k.egg(s * (0.42 + (i % 2) * 0.16), 1.5 - (i % 2) * 0.14, -0.05 + i * 0.5, 0.36, 0.24, 0.36, INK)
		end
	end)
end
function builds.ulitik(k)
	k.egg(0, 0.35, 0.2, 1.1, 0.62, 3, rgb(240, 212, 160))
	k.g("spin2")
	k.egg(0, 1.35, 0.55, 1.1, 1.8, 1.85, rgb(236, 130, 150))
	k.both(function(s)
		k.egg(s * 0.36, 1.35, 0.55, 0.5, 1.25, 1.25, rgb(255, 200, 150))
		k.egg(s * 0.52, 1.35, 0.55, 0.4, 0.62, 0.62, rgb(236, 130, 150))
	end)
	k.g("head")
	k.egg(0, 1.05, -1.05, 1, 1.3, 0.95, rgb(240, 212, 160))
	k.cheeks(0.38, 0.95, -1.46)
	k.egg(0, 0.95, -1.51, 0.26, 0.12, 0.1, INK)
	k.both(function(s) k.egg(s * 0.3, 1.8, -1.1, 0.16, 0.8, 0.16, rgb(240, 212, 160), turn(0, 0, s * -0.2)) end)
	k.eyes(0.38, 2.2, -1.15, 0.5)
end
function builds.kvak(k)
	local green = rgb(112, 200, 84)
	k.egg(0, 0.95, 0.1, 1.9, 1.4, 1.8, green)
	k.egg(0, 0.8, -0.2, 1.5, 1.15, 1.45, rgb(230, 246, 190))
	k.g("legB")
	k.both(function(s) k.egg(s * 0.95, 0.5, 0.5, 0.7, 0.85, 1.1, green) k.egg(s * 1.05, 0.12, -0.05, 0.62, 0.22, 0.85, green) end)
	k.g("head")
	k.egg(0, 1.75, -0.25, 1.95, 1.2, 1.5, green)
	k.both(function(s) k.egg(s * 0.55, 2.35, -0.3, 0.72, 0.72, 0.7, green) end)
	k.eyes(0.55, 2.4, -0.62, 0.5)
	k.egg(0, 1.55, -0.92, 0.9, 0.12, 0.16, rgb(60, 110, 50))
	k.cheeks(0.72, 1.62, -0.82)
end
function builds.zhora(k)
	for i = 0, 4 do
		k.g(if i % 2 == 0 then "body" else "wave")
		k.egg(0, 0.62 + (if i % 2 == 1 then 0.28 else 0), 1.7 - i * 0.6, 1 - (4 - i) * 0.08, 0.98 - (4 - i) * 0.08, 0.95, if i % 2 == 0 then rgb(244, 150, 160) else rgb(255, 180, 180))
	end
	k.g("head")
	k.egg(0, 1.35, -1.15, 1.35, 1.35, 1.25, rgb(244, 150, 160))
	k.eyes(0.36, 1.5, -1.64, 0.44)
	k.cheeks(0.5, 1.2, -1.62, rgb(255, 100, 130))
	k.egg(0, 1.15, -1.74, 0.26, 0.14, 0.1, INK)
	k.up(0, 2.05, -1.1, 0.14, 1.3, rgb(230, 190, 90))
	k.up(0, 2.25, -1.1, 0.4, 0.8, rgb(230, 190, 90))
end
function builds.pyltsa(k)
	bug(k, { color = rgb(96, 70, 120), face = rgb(255, 214, 190), tip = rgb(255, 130, 200), eye = 0.42 })
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.45, 2.35, 0.35, 2, 1.7, 0.16, rgb(255, 140, 210), turn(0, s * 0.35, s * 0.35))
		k.egg(s * 1.5, 2.38, 0.25, 1.1, 0.9, 0.16, rgb(255, 226, 110), turn(0, s * 0.35, s * 0.35))
		k.egg(s * 1.15, 1.2, 0.5, 1.3, 1.1, 0.16, rgb(170, 120, 255), turn(0, s * 0.35, s * -0.4))
	end)
	return true
end
function builds.klever(k)
	quad(k, { color = rgb(244, 240, 236), light = WHITE, ears = "long", tail = "short", nose = PINK, eye = 0.48 })
	k.g("head")
	for i = 0, 3 do
		local a = i * pi / 2 + pi / 4
		k.egg(0.62 + math.cos(a) * 0.17, 2.72 + math.sin(a) * 0.17, -0.95, 0.32, 0.32, 0.14, rgb(80, 190, 90))
	end
	k.g("body")
	k.egg(0, 1.35, -0.6, 0.95, 0.26, 0.7, rgb(80, 190, 90))
end
function builds.listik(k)
	quad(k, { color = rgb(180, 134, 96), light = rgb(248, 226, 196), ears = "round", tail = "none" })
	spikes(k, rgb(112, 80, 60), 4)
	for i, a in { { -0.5, 2.05, 0.2 }, { 0.45, 2.1, 0.7 }, { 0, 2.3, 0.4 } } do
		k.egg(a[1], a[2], a[3], 0.62, 0.12, 0.42, ({ rgb(236, 130, 50), rgb(120, 190, 80), rgb(226, 70, 60) })[i], turn(0.2, i, 0.3))
	end
end
function builds.kaktus(k)
	local green = rgb(84, 176, 104)
	k.up(0, 0.45, 0, 0.9, 1.5, rgb(206, 110, 70))
	k.up(0, 0.88, 0, 0.24, 1.75, rgb(226, 130, 84))
	k.g("head")
	k.egg(0, 1.95, 0, 1.6, 2.2, 1.55, green)
	k.eyes(0.36, 2.2, -0.7, 0.46)
	k.cheeks(0.56, 1.88, -0.68)
	k.egg(0, 1.85, -0.78, 0.26, 0.14, 0.1, INK)
	for i = 0, 11 do
		local a, y = i * 2.4, 1.25 + i * 0.14
		k.egg(math.cos(a) * 0.74, y, math.sin(a) * 0.72, 0.1, 0.1, 0.1, WHITE)
	end
	flower(k, 0.2, 3.12, -0.1, 0.9, rgb(255, 110, 170), turn(-0.9, 0, 0))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.98, 1.75, 0, 0.75, 0.42, 0.45, green)
		k.egg(s * 1.25, 2.1, 0, 0.44, 0.95, 0.44, green)
	end)
end
function builds.roza(k)
	quad(k, { color = rgb(244, 120, 130), light = rgb(255, 236, 234), ears = "point", inner = rgb(200, 50, 90), tail = "fluffy", tailColor = rgb(230, 80, 110), tip = rgb(255, 210, 220) })
	k.g("head")
	for i = 0, 5 do
		local a = i * pi / 3
		flower(k, math.cos(a) * 0.72, 2.75, -0.5 + math.sin(a) * 0.62, 0.42, if i % 2 == 0 then rgb(226, 40, 80) else rgb(255, 190, 210), turn(-0.6, 0, 0))
	end
	k.g("tail")
	flower(k, 0, 1.9, 2.25, 0.6, rgb(226, 40, 80), turn(0.4, 0, 0))
end
function builds.cvetorog(k)
	local mane = { rgb(255, 120, 170), rgb(255, 200, 90), rgb(130, 220, 140), rgb(120, 180, 255), rgb(190, 140, 255) }
	quad(k, { color = rgb(250, 246, 255), light = WHITE, ears = "point", tail = "none", paw = GOLD, eye = 0.5 })
	k.g("head")
	for i = 0, 3 do
		k.egg(0, 2.95 + i * 0.28, -0.85 - i * 0.05, 0.38 - i * 0.08, 0.36, 0.38 - i * 0.08, if i % 2 == 0 then GOLD else rgb(255, 240, 180), nil, M.Neon)
	end
	for i = 0, 5 do
		k.egg(0, 2.85 - i * 0.3, 0.05 + i * 0.12, 0.5, 0.52, 0.55, mane[i % 5 + 1])
	end
	flower(k, 0.6, 2.7, -0.9, 0.55, rgb(255, 120, 170))
	flower(k, -0.6, 2.7, -0.9, 0.55, rgb(120, 180, 255))
	k.g("tail")
	for i = 0, 5 do
		k.egg((i % 3 - 1) * 0.24, 1.5 - (i // 3) * 0.5, 1.5 + (i // 3) * 0.3, 0.34, 0.9, 0.4, mane[i % 5 + 1], turn(0.5, 0, 0))
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 2 do
			k.egg(s * (1.1 + i * 0.36), 1.9 + i * 0.26, 0.5, 1, 0.16, 0.7, mane[i + 1]:Lerp(WHITE, 0.5), turn(0, s * -0.3, s * (0.4 + i * 0.2)))
		end
	end)
end
function builds.koroleva(k)
	bug(k, { color = rgb(255, 200, 60), face = rgb(255, 214, 90), wing = rgb(220, 244, 255), wingMaterial = M.Glass, wingSee = 0.35, eye = 0.5 })
	for i = 0, 2 do
		k.egg(0, 1.05, 0.05 + i * 0.5, 1.64 - math.abs(i - 1) * 0.16, 1.4 - math.abs(i - 1) * 0.12, 0.24, INK)
	end
	k.g("head")
	crown(k, 2.2, -0.7, 0.9)
	k.g("body")
	k.egg(0, 1.35, -0.1, 1.4, 0.45, 0.6, rgb(255, 250, 240))
	return true
end

-- «Abyss 8»
function builds.bul(k)
	fish(k, { color = rgb(255, 150, 60), light = rgb(255, 230, 190), fin = rgb(255, 196, 80) })
	for i = 0, 1 do
		k.egg(0, 1.5, -0.2 + i * 0.7, 1.34 - i * 0.12, 1.53 - i * 0.14, 0.2, WHITE)
	end
	return true
end
function builds.klac(k)
	local red = rgb(236, 84, 66)
	k.egg(0, 0.9, 0.1, 2.3, 1.25, 1.6, red)
	k.egg(0, 0.72, -0.1, 1.9, 0.8, 1.45, rgb(255, 190, 150))
	k.both(function(s) k.egg(s * 0.4, 1.7, -0.4, 0.16, 0.7, 0.16, red) end)
	k.eyes(0.4, 2.1, -0.5, 0.5)
	k.cheeks(0.66, 0.95, -0.72)
	k.egg(0, 0.92, -0.76, 0.3, 0.14, 0.1, INK)
	for i, z in { -0.1, 0.35, 0.8 } do
		k.g(if i == 2 then "legB" else "legA")
		k.both(function(s) k.egg(s * 1.2, 0.35, z, 0.75, 0.2, 0.2, red, turn(0, 0, s * -0.6)) end)
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.3, 1.15, -0.6, 0.6, 0.3, 0.3, red, turn(0, s * 0.5, s * 0.5))
		k.egg(s * 1.55, 1.75, -0.85, 0.85, 0.95, 0.55, red)
		k.egg(s * 1.5, 2.05, -1, 0.26, 0.6, 0.6, rgb(255, 214, 190))
	end)
	k.g("body")
end
function builds.zvezdochka(k)
	local c = rgb(255, 170, 90)
	k.egg(0, 1.55, 0, 1.5, 1.5, 0.95, c)
	for i = 0, 4 do
		local a = i * pi * 2 / 5
		k.g(if i == 1 then "wingL" elseif i == 4 then "wingR" else "body")
		k.egg(-math.sin(a) * 0.9, 1.55 + math.cos(a) * 0.9, 0, 0.85, 1.45, 0.75, c, turn(0, 0, a))
		k.egg(-math.sin(a) * 1.1, 1.55 + math.cos(a) * 1.1, -0.34, 0.24, 0.24, 0.16, rgb(255, 230, 170))
	end
	k.g("body")
	k.eyes(0.32, 1.72, -0.44, 0.46)
	k.cheeks(0.52, 1.38, -0.42)
	k.egg(0, 1.36, -0.5, 0.28, 0.16, 0.1, INK)
end
function builds.kasya(k)
	local c = rgb(255, 140, 130)
	for i = 0, 4 do
		local a = i * 0.5
		k.g(if i > 2 then "tail" else "body")
		k.egg(0, 1.5 - (1 - math.cos(a)) * 0.9, 0.1 + math.sin(a) * 1.25, 1.15 - i * 0.14, 1.1 - i * 0.13, 0.75, if i % 2 == 0 then c else rgb(255, 180, 160))
	end
	k.egg(0, 0.72, 1.55, 1, 0.16, 0.6, rgb(255, 100, 110))
	k.g("legA")
	for i = 0, 2 do
		k.both(function(s) k.egg(s * 0.35, 0.65, -0.1 + i * 0.35, 0.12, 0.7, 0.12, c) end)
	end
	k.g("head")
	k.egg(0, 1.85, -0.5, 1.2, 1.2, 1.15, c)
	k.eyes(0.36, 1.98, -0.96, 0.46)
	k.cheeks(0.5, 1.66, -0.94)
	k.both(function(s)
		k.egg(s * 0.35, 2.7, -0.75, 0.08, 1.2, 0.08, rgb(255, 100, 110), turn(0.2, 0, s * -0.5))
	end)
	k.egg(0, 2.42, -0.6, 0.5, 0.36, 0.8, rgb(255, 100, 110))
end
function builds.konyok(k)
	local c = rgb(255, 196, 84)
	k.egg(0, 1.55, 0.1, 1.05, 1.7, 1.05, c)
	k.egg(0, 1.5, -0.12, 0.8, 1.35, 0.85, rgb(255, 236, 180))
	k.g("tail")
	for i = 0, 5 do
		local a = i * 0.75
		k.egg(0, 0.75 - math.sin(a) * 0.32, 0.25 + (1 - math.cos(a)) * 0.35, 0.5 - i * 0.05, 0.5 - i * 0.05, 0.5 - i * 0.05, c)
	end
	k.g("head")
	k.egg(0, 2.55, -0.2, 1.15, 1.05, 1.15, c)
	k.egg(0, 2.4, -0.95, 0.42, 0.42, 0.85, c)
	k.egg(0, 2.4, -1.35, 0.5, 0.5, 0.2, rgb(255, 160, 70))
	k.eyes(0.44, 2.66, -0.6, 0.42)
	for i = 0, 3 do
		k.egg(0, 3.1 - i * 0.32, 0.12 + i * 0.16, 0.2, 0.45, 0.36, rgb(255, 120, 90))
	end
	k.g("wingL")
	k.egg(0, 1.65, 0.75, 0.14, 0.8, 0.6, rgb(255, 120, 90))
	k.g("body")
	return true
end
function builds.fugu(k)
	blob(k, { color = rgb(255, 214, 96), y = 1.65, w = 2.3, h = 2.2, d = 2.2, nofeet = true, eye = 0.56 })
	k.egg(0, 1.3, -0.12, 1.95, 1.4, 2, WHITE)
	for i = 0, 17 do
		local a, b = i * 2.4, -0.9 + i * 0.14
		local at = V(math.cos(a) * math.cos(b), math.sin(b), math.sin(a) * math.cos(b))
		if at.Z > -0.5 or math.abs(at.Y) > 0.7 then
			k.egg(at.X * 1.15, 1.65 + at.Y * 1.1, at.Z * 1.1, 0.2, 0.2, 0.2, rgb(214, 130, 50))
		end
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.32, 1.6, 0, 0.7, 0.5, 0.14, rgb(255, 160, 70), turn(0, 0, s * 0.3))
	end)
	k.g("tail")
	k.egg(0, 1.65, 1.4, 0.16, 0.8, 0.7, rgb(255, 160, 70))
	return true
end
function builds.volna(k)
	turtle(k, rgb(110, 210, 190), rgb(50, 120, 180), rgb(130, 220, 246))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.45, 0.62, -0.4, 1.5, 0.22, 0.75, rgb(110, 210, 190), turn(0, s * 0.45, 0))
	end)
end
function builds.chernilka(k)
	local c = rgb(150, 100, 220)
	k.g("head")
	k.egg(0, 2, 0, 1.95, 1.95, 1.85, c)
	k.eyes(0.42, 1.95, -0.84, 0.54)
	k.cheeks(0.68, 1.62, -0.74)
	k.egg(0, 1.56, -0.86, 0.3, 0.18, 0.12, INK)
	k.egg(0.45, 2.65, -0.42, 0.42, 0.26, 0.42, rgb(190, 150, 250))
	k.egg(-0.35, 2.8, 0.1, 0.36, 0.24, 0.36, rgb(190, 150, 250))
	for i = 0, 7 do
		local a = i * pi / 4 + pi / 8
		k.g(if i % 2 == 0 then "legA" else "legB")
		k.egg(math.cos(a) * 0.72, 0.72, math.sin(a) * 0.72, 0.42, 0.95, 0.42, c, turn(math.sin(a) * -0.4, 0, math.cos(a) * 0.4))
		k.egg(math.cos(a) * 1.08, 0.24, math.sin(a) * 1.08, 0.46, 0.4, 0.46, rgb(190, 150, 250))
	end
end
function builds.ogonyok(k)
	fish(k, { color = rgb(46, 60, 110), light = rgb(70, 92, 150), fin = rgb(60, 200, 220), w = 1.8, h = 1.8, l = 2, eye = 0.54 })
	k.egg(0, 0.98, -0.86, 1, 0.24, 0.4, INK)
	for i = -2, 2 do
		k.egg(i * 0.19, 1.08, -1, 0.1, 0.24, 0.1, WHITE)
	end
	k.g("head")
	k.egg(0, 2.6, -0.4, 0.12, 1, 0.12, rgb(70, 92, 150), turn(0.5, 0, 0))
	k.egg(0, 3.05, -0.95, 0.12, 0.12, 0.75, rgb(70, 92, 150))
	k.egg(0, 2.85, -1.35, 0.55, 0.55, 0.55, rgb(255, 240, 130), nil, M.Neon)
	return true
end
function builds.leviafan(k)
	local c, glow = rgb(30, 130, 150), rgb(90, 255, 220)
	for i = 0, 6 do
		k.g(if i < 2 then "body" elseif i < 5 then "wave" else "tail")
		local x, y, z = math.sin(i * 1.1) * 0.55, 0.8 + math.sin(i * 1.3) * 0.32, 0.1 + i * 0.52
		local d = 1.45 - i * 0.15
		k.egg(x, y, z, d, d, 0.95, if i % 2 == 0 then c else rgb(44, 160, 170))
		k.egg(x, y - 0.1, z, d * 0.8, d * 0.9, 0.75, rgb(190, 246, 220))
		k.egg(x, y + d * 0.55, z + 0.1, 0.16, 0.55, 0.4, glow, turn(0.4, 0, 0), M.Neon)
	end
	k.g("body")
	k.egg(0, 1.4, -0.2, 1.1, 1.5, 1, c)
	k.g("head")
	k.egg(0, 2.25, -0.6, 1.6, 1.4, 1.5, c)
	k.egg(0, 1.98, -1.25, 1, 0.65, 0.75, rgb(44, 160, 170))
	k.eyes(0.46, 2.45, -1.2, 0.5)
	k.both(function(s)
		k.egg(s * 0.22, 2.12, -1.6, 0.12, 0.12, 0.1, INK)
		k.egg(s * 0.55, 3.05, -0.25, 0.2, 0.95, 0.2, glow, turn(0.5, 0, s * -0.4), M.Neon)
		k.egg(s * 1, 2.2, -0.3, 0.2, 0.7, 0.75, glow, turn(0, 0, s * -0.5), M.Neon)
		k.egg(s * 0.62, 1.7, -1.35, 0.1, 0.8, 0.1, glow, turn(0, 0, s * 0.5), M.Neon)
	end)
	crown(k, 3, -0.6, 0.7)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.15, 1.15, -0.1, 1.2, 0.16, 0.8, glow, turn(0, s * -0.4, s * -0.2), M.Neon, 0.2)
	end)
end
function builds.oblachko(k)
	fish(k, { color = rgb(120, 180, 240), light = WHITE, fin = rgb(90, 150, 220), w = 2.1, h = 1.9, l = 2.6, nofin = true, eye = 0.42 })
	k.g("head")
	for i, a in { { 0, 2.95, 0.1, 1 }, { -0.55, 2.8, 0.1, 0.75 }, { 0.55, 2.8, 0.15, 0.8 }, { 0, 2.75, -0.4, 0.7 } } do
		k.egg(a[1], a[2], a[3], a[4], a[4] * 0.8, a[4], WHITE)
	end
	return true
end

-- «Деревня»
function builds.pip(k)
	bird(k, { color = rgb(255, 222, 90), light = rgb(255, 240, 160), beak = rgb(255, 150, 50), eye = 0.42, beakLong = 0.36 })
	k.g("head")
	k.egg(0, 2.72, -0.35, 1.1, 0.5, 1.05, rgb(255, 250, 240))
	for i = 0, 5 do
		local a = i * pi / 3
		k.egg(math.cos(a) * 0.46, 2.58, -0.35 + math.sin(a) * 0.44, 0.3, 0.34, 0.3, rgb(255, 250, 240))
	end
end
function builds.hryun(k)
	quad(k, { color = rgb(255, 170, 184), light = rgb(255, 200, 208), ears = "point", inner = rgb(236, 120, 144), tail = "curl", nosnout = true, paw = rgb(190, 110, 124) })
	k.g("head")
	k.egg(0, 1.86, -1.28, 0.78, 0.6, 0.4, rgb(255, 130, 154))
	k.both(function(s) k.egg(s * 0.17, 1.88, -1.47, 0.15, 0.22, 0.08, rgb(160, 60, 84)) end)
	k.g("body")
	k.egg(0.5, 1.4, 0.7, 0.5, 0.5, 0.6, rgb(150, 104, 76))
end
function builds.kryak(k)
	bird(k, { color = rgb(250, 246, 232), light = WHITE, face = rgb(60, 150, 110), wing = rgb(170, 146, 120), wingTip = rgb(70, 110, 200), beak = rgb(255, 170, 50), beakWide = 0.7, beakLong = 0.66 })
	k.g("head")
	k.egg(0, 1.68, -0.32, 1.1, 0.24, 1.05, WHITE)
end
function builds.kudryash(k)
	quad(k, { color = rgb(70, 62, 70), light = rgb(90, 82, 90), face = rgb(70, 62, 70), ears = "floppy", tail = "none", cheek = rgb(255, 150, 170) })
	for i = 0, 13 do
		local a, b = i * 2.4, -0.3 + (i % 5) * 0.32
		k.egg(math.cos(a) * 0.68 * math.cos(b), 1.2 + math.sin(b) * 0.62, 0.42 + math.sin(a) * 0.95 * math.cos(b), 0.85, 0.8, 0.85, if i % 2 == 0 then WHITE else rgb(236, 232, 226))
	end
	k.g("head")
	for i = 0, 4 do
		k.egg((i - 2) * 0.3, 2.82 - math.abs(i - 2) * 0.1, -0.55, 0.55, 0.5, 0.75, WHITE)
	end
end
function builds.mu(k)
	quad(k, { color = WHITE, light = rgb(255, 224, 214), ears = "floppy", ear = rgb(60, 56, 64), tail = "thin", tip = INK, paw = INK, nose = rgb(214, 120, 130) })
	k.egg(0.5, 1.4, 0.5, 0.6, 0.6, 0.8, INK)
	k.egg(-0.52, 1.15, 0.9, 0.5, 0.62, 0.62, INK)
	k.egg(0, 1.38, -0.62, 0.95, 0.22, 0.62, rgb(210, 50, 60))
	k.egg(0, 1.14, -0.98, 0.42, 0.42, 0.36, GOLD, nil, M.Metal)
	k.g("head")
	k.egg(0.42, 2.25, -0.95, 0.72, 0.8, 0.5, INK)
	k.eyes(0.4, 2.17, -1.19, 0.44)
	k.both(function(s) k.egg(s * 0.48, 2.95, -0.5, 0.2, 0.5, 0.2, rgb(236, 220, 190), turn(0, 0, s * -0.4)) end)
end
function builds.dunya(k)
	quad(k, { color = rgb(238, 226, 208), light = WHITE, ears = "floppy", ear = rgb(214, 180, 144), tail = "short", paw = rgb(120, 92, 76) })
	k.g("head")
	k.both(function(s)
		k.egg(s * 0.36, 3, -0.35, 0.22, 0.75, 0.24, rgb(170, 140, 110), turn(-0.4, 0, s * -0.2))
		k.egg(s * 0.42, 3.32, -0.05, 0.18, 0.28, 0.55, rgb(170, 140, 110), turn(-0.3, 0, 0))
	end)
	k.egg(0, 1.38, -1.12, 0.3, 0.62, 0.24, WHITE)
	flower(k, 0.62, 2.62, -0.95, 0.46, rgb(255, 170, 60))
end
function builds.ga(k)
	bird(k, { color = rgb(250, 250, 250), light = WHITE, wing = rgb(224, 230, 240), beak = rgb(255, 150, 50), neck = 0.7, beakLong = 0.62, fat = 1.12 })
	k.g("head")
	k.egg(0, 2.05, -0.42, 0.72, 0.3, 0.72, rgb(70, 130, 220))
	k.egg(0.2, 1.88, -0.8, 0.3, 0.5, 0.14, rgb(70, 130, 220))
end
function builds.veterok(k)
	local c, mane = rgb(176, 112, 70), rgb(90, 56, 44)
	quad(k, { color = c, light = rgb(224, 170, 124), ears = "point", inner = rgb(224, 170, 124), tail = "none", paw = rgb(70, 50, 46) })
	k.g("head")
	k.egg(0, 2.2, -1.28, 0.24, 0.85, 0.2, WHITE)
	for i = 0, 4 do
		k.egg(0, 2.88 - i * 0.3, -0.3 + i * 0.2, 0.34, 0.5, 0.55, mane)
	end
	k.g("tail")
	for i = -1, 1 do
		k.egg(i * 0.17, 1.35, 1.5, 0.26, 1.35, 0.32, mane, turn(0.55, 0, i * 0.2))
	end
	k.g("body")
	k.egg(0, 1.55, 0.35, 1.2, 0.5, 0.95, rgb(210, 60, 60))
	k.egg(0, 1.72, 0.35, 0.8, 0.36, 0.62, GOLD)
end
function builds.uhu(k)
	bird(k, { color = rgb(196, 150, 100), light = rgb(255, 244, 226), wing = rgb(160, 112, 72), wingTip = rgb(110, 74, 52), beak = rgb(230, 170, 90), eye = 0.3, beakLong = 0.3 })
	k.g("head")
	k.both(function(s)
		k.egg(s * 0.32, 2.22, -0.82, 0.78, 0.85, 0.36, rgb(255, 246, 230))
		k.egg(s * 0.5, 2.9, -0.35, 0.26, 0.6, 0.24, rgb(160, 112, 72), turn(0, 0, s * -0.4))
	end)
	k.eyes(0.32, 2.25, -1.02, 0.56)
	k.egg(0, 2.02, -1.08, 0.24, 0.32, 0.24, rgb(230, 150, 60))
end
function builds.gorynych(k)
	local c, belly = rgb(80, 180, 90), rgb(255, 226, 140)
	k.egg(0, 1.05, 0.4, 1.9, 1.7, 2, c)
	k.egg(0, 0.95, 0.1, 1.5, 1.45, 1.65, belly)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.75, 0.32, -0.1, 0.72, 0.65, 0.95, c) end)
	for i = -1, 1 do
		k.g(if i == 0 then "head" elseif i < 0 then "headL" else "headR")
		local x, y, z = i * 1.02, if i == 0 then 2.85 else 2.35, if i == 0 then -0.5 else -0.35
		k.egg(i * 0.72, y - 0.75, z + 0.4, 0.55, 1.35, 0.6, c, turn(0.35, 0, i * -0.45))
		k.egg(x, y, z, 1.12, 1, 1.05, c)
		k.egg(x, y - 0.18, z - 0.5, 0.72, 0.5, 0.55, rgb(110, 210, 110))
		k.both(function(s)
			k.egg(x + s * 0.27, y + 0.14, z - 0.44, 0.34, 0.4, 0.2, WHITE)
			k.egg(x + s * 0.25, y + 0.12, z - 0.53, 0.2, 0.26, 0.12, INK)
			k.egg(x + s * 0.13, y - 0.08, z - 0.77, 0.09, 0.09, 0.06, INK)
			k.egg(x + s * 0.28, y + 0.55, z + 0.05, 0.16, 0.5, 0.16, GOLD, turn(-0.3, 0, s * -0.3))
		end)
	end
	k.g("head")
	crown(k, 3.45, -0.45, 0.62)
	k.g("tail")
	for i = 0, 3 do
		k.egg(0, 0.8 - i * 0.12 + (i == 3 and 0.15 or 0), 1.4 + i * 0.5, 0.95 - i * 0.2, 0.85 - i * 0.17, 0.85, c)
		k.wedge(0, 1.3 - i * 0.16, 1.3 + i * 0.5, 0.18, 0.45, 0.4, GOLD)
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 2 do
			k.egg(s * (1.35 + i * 0.36), 1.85 + i * 0.3, 0.75, 1.2, 0.14, 0.95 - i * 0.18, if i == 1 then rgb(255, 170, 70) else rgb(236, 96, 60), turn(0, s * -0.3, s * (0.4 + i * 0.2)))
		end
	end)
end

-- «Ночная кухня»
function builds.pechenka(k)
	local dough, choco = rgb(222, 162, 92), rgb(92, 54, 38)
	blob(k, { color = dough, w = 2.3, h = 2.2, d = 1.3, eyeY = 0.25, feet = rgb(196, 134, 72) })
	for _, p in { { -0.7, 1.95 }, { 0.15, 2.1 }, { 0.8, 1.75 }, { -0.9, 0.95 }, { 0.85, 0.75 }, { 0, 0.5 } } do
		k.egg(p[1], p[2], -0.5 + math.abs(p[1]) * 0.18, 0.3, 0.3, 0.24, choco)
	end
	k.egg(1.02, 2.12, 0, 0.75, 0.75, 1.1, rgb(246, 206, 146)) -- надкусили
end
function builds.lozhkin(k)
	local steel, shade = rgb(214, 222, 238), rgb(172, 184, 208)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.35, 0.16, -0.12, 0.5, 0.32, 0.7, rgb(255, 120, 90)) end)
	k.g("body")
	k.up(0, 0.95, 0, 1.5, 0.42, shade, M.Metal)
	k.egg(0, 0.95, -0.24, 0.7, 0.55, 0.2, rgb(255, 120, 90)) -- бант
	k.g("head")
	k.egg(0, 2.4, 0, 1.75, 2.05, 0.85, steel, nil, M.Metal)
	k.egg(0, 2.4, -0.22, 1.4, 1.7, 0.6, WHITE)
	k.eyes(0.36, 2.5, -0.5, 0.48)
	k.cheeks(0.52, 2.12, -0.48)
	k.egg(0, 2.08, -0.54, 0.26, 0.12, 0.08, INK)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.5, 1.25, 0, 0.7, 0.18, 0.18, shade, turn(0, 0, s * 0.5))
		k.egg(s * 0.85, 1.42, 0, 0.28, 0.28, 0.28, WHITE)
	end)
end
function builds.lukovka(k)
	local c = rgb(236, 170, 96)
	blob(k, { color = c, h = 2.05, w = 2.2, feet = rgb(200, 128, 70) })
	k.both(function(s) k.egg(s * 0.62, 1.32, 0.05, 0.42, 1.95, 1.9, rgb(214, 134, 76), turn(0, 0, s * -0.2)) end)
	k.egg(0, 2.2, 0, 0.75, 0.8, 0.75, c)
	k.g("head")
	for i = -1, 1 do
		k.egg(i * 0.25, 3, 0, 0.24, 1.3, 0.24, if i == 0 then rgb(140, 210, 100) else rgb(100, 180, 80), turn(0, 0, i * -0.4))
	end
end
function builds.solya(k)
	local glass = rgb(222, 240, 250)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.42, 0.16, -0.12, 0.55, 0.32, 0.75, rgb(110, 170, 240)) end)
	k.g("body")
	k.up(0, 1.15, 0, 1.75, 1.7, glass)
	k.up(0, 0.75, 0, 0.9, 1.74, WHITE)
	k.eyes(0.36, 1.5, -0.78, 0.46)
	k.cheeks(0.56, 1.18, -0.72)
	k.egg(0, 1.14, -0.86, 0.26, 0.12, 0.08, INK)
	k.g("head")
	k.up(0, 2.2, 0, 0.4, 1.8, rgb(186, 198, 218), M.Metal)
	k.egg(0, 2.4, 0, 1.76, 1, 1.76, rgb(200, 212, 230), nil, M.Metal)
	for i = 0, 4 do
		k.egg(math.cos(i * 1.257) * 0.4, 2.84, math.sin(i * 1.257) * 0.4, 0.17, 0.1, 0.17, INK)
	end
end
function builds.pyh(k)
	local c = rgb(110, 190, 240)
	blob(k, { color = c, w = 2.3, h = 1.95, d = 2.1, feet = rgb(70, 130, 200) })
	k.egg(0, 0.95, 0.02, 2.32, 0.5, 2.12, WHITE)
	k.g("head")
	k.egg(0, 2.2, 0, 1.3, 0.45, 1.2, rgb(70, 130, 200))
	k.egg(0, 2.55, 0, 0.42, 0.42, 0.42, rgb(255, 120, 120))
	k.g("wingR")
	k.egg(1.35, 1.5, -0.05, 1.1, 0.42, 0.42, c, turn(0, 0, 0.7)) -- носик
	k.egg(1.75, 1.95, -0.05, 0.4, 0.3, 0.44, rgb(70, 130, 200))
	k.egg(1.85, 2.5, 0, 0.5, 0.45, 0.45, WHITE, nil, nil, 0.4)
	k.egg(2.1, 2.95, 0, 0.36, 0.34, 0.34, WHITE, nil, nil, 0.55)
	k.g("wingL")
	for i = 0, 4 do -- ручка
		local a = pi / 2 + i / 4 * pi
		k.egg(-1.05 + math.cos(a) * 0.55, 1.35 + math.sin(a) * 0.6, 0, 0.34, 0.42, 0.34, rgb(70, 130, 200))
	end
end
function builds.hrustik(k)
	local red = rgb(228, 78, 84)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.62, 0.18, -0.1, 0.6, 0.36, 0.85, INK) end)
	k.g("body")
	k.box(0, 1.15, 0, 2.3, 1.5, 1.4, red)
	k.egg(0, 1.85, 0, 2.3, 0.6, 1.4, red)
	k.box(0, 0.52, 0, 2.36, 0.24, 1.46, rgb(190, 200, 218), nil, M.Metal)
	k.box(0, 2.08, 0, 1.7, 0.2, 0.62, INK)
	k.eyes(0.46, 1.42, -0.74, 0.52)
	k.cheeks(0.78, 1.05, -0.7)
	k.egg(0, 1.05, -0.74, 0.3, 0.14, 0.1, INK)
	k.box(1.25, 1.35, 0, 0.3, 0.26, 0.5, GOLD, nil, M.Metal)
	k.both(function(s) -- тосты выпрыгивают по очереди
		k.g(if s < 0 then "legB" else "head")
		k.box(s * 0.42, 2.5, 0, 0.72, 0.85, 0.3, rgb(246, 206, 140))
		k.egg(s * 0.42, 2.92, 0, 0.82, 0.42, 0.3, rgb(206, 142, 78))
	end)
end
function builds.kislinka(k)
	local c = rgb(255, 224, 70)
	blob(k, { color = c, w = 2, h = 1.95, d = 1.95, mood = nil, feet = rgb(240, 180, 40) })
	k.both(function(s) k.egg(s * 1.02, 1.25, 0, 0.6, 0.6, 0.6, rgb(250, 208, 50)) end)
	k.g("head")
	k.egg(0, 2.3, 0, 0.16, 0.5, 0.16, rgb(120, 90, 50))
	k.egg(0.42, 2.45, 0, 0.95, 0.16, 0.5, rgb(110, 200, 90), turn(0, 0, 0.35))
	k.g("tail")
	k.up(0, 1.2, 1.05, 0.2, 1.3, rgb(255, 250, 220))
	k.g("body")
	k.tube(0, 1.2, 1, 0.22, 1.35, 1.35, rgb(255, 244, 190), turn(0, pi / 2, 0)) -- долька на спине
	for i = 0, 5 do
		local a = i * pi / 3
		k.egg(math.cos(a) * 0.36, 1.2 + math.sin(a) * 0.36, 1.12, 0.36, 0.2, 0.12, rgb(255, 214, 50), turn(0, 0, a))
	end
end
function builds.glazur(k)
	local dough, pink = rgb(228, 164, 96), rgb(255, 120, 180)
	for i = 0, 13 do -- пончик стоит на ребре
		local a = i / 14 * pi * 2
		local x, y = math.cos(a) * 0.95, 1.65 + math.sin(a) * 0.95
		k.egg(x, y, 0.08, 0.9, 0.9, 0.95, dough)
		k.egg(x, y, -0.14, 0.86, 0.86, 0.8, pink)
		k.box(math.cos(a + 0.2) * 1.02, 1.65 + math.sin(a + 0.2) * 1.02, -0.55, 0.09, 0.28, 0.09, ({ rgb(110, 225, 255), rgb(255, 236, 110), WHITE, rgb(160, 255, 160) })[i % 4 + 1], turn(0, 0, i * 1.7), M.Neon)
	end
	k.eyes(0.46, 2.45, -0.56, 0.54)
	k.cheeks(0.78, 1.95, -0.56, rgb(255, 80, 120))
	k.egg(0, 0.82, -0.56, 0.34, 0.16, 0.12, INK)
	k.g("wingL") k.egg(-1.5, 1.7, 0.2, 0.9, 0.7, 0.18, WHITE, turn(0, 0.3, -0.4))
	k.g("wingR") k.egg(1.5, 1.7, 0.2, 0.9, 0.7, 0.18, WHITE, turn(0, -0.3, 0.4))
	return true
end
function builds.zhguchka(k)
	local red, dark, hot = rgb(236, 46, 44), rgb(176, 24, 34), rgb(255, 170, 40)
	k.egg(0, 1.35, 0, 1.55, 2.3, 1.5, red)
	k.egg(0, 0.6, 0.35, 1, 1.1, 1, dark)
	k.g("tail")
	k.egg(0, 0.4, 0.95, 0.6, 0.55, 1.1, dark, turn(0.4, 0, 0))
	k.egg(0, 0.7, 1.5, 0.3, 0.3, 0.7, hot, turn(0.7, 0, 0), M.Neon)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.45, 0.2, -0.3, 0.5, 0.4, 0.75, dark) end)
	k.g("head")
	k.eyes(0.36, 1.75, -0.68, 0.5, "star")
	k.both(function(s) k.box(s * 0.38, 2.12, -0.78, 0.5, 0.1, 0.1, INK, turn(0, 0, s * 0.35)) end) -- сердитые брови
	k.egg(0, 1.28, -0.76, 0.42, 0.2, 0.12, INK)
	k.egg(0, 2.5, 0, 1.15, 0.4, 1.1, rgb(70, 160, 70))
	k.egg(0.1, 2.95, 0, 0.24, 0.8, 0.24, rgb(60, 140, 60), turn(0, 0, -0.3))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.95, 1.4, 0, 0.5, 1, 0.3, hot, turn(0, 0, s * 0.6), M.Neon)
		k.egg(s * 1.15, 1.7, 0, 0.34, 0.8, 0.24, rgb(255, 236, 120), turn(0, 0, s * 0.5), M.Neon)
	end)
end
-- Тортозавр: динозаврик из бисквита, на спине ярусы крема, вишни и свечи
function builds.tortozavr(k)
	local cake, cream, pink, choco = rgb(236, 178, 112), rgb(255, 248, 236), rgb(255, 140, 185), rgb(120, 70, 48)
	k.egg(0, 1.2, 0.45, 2.1, 1.9, 2.5, cake)
	k.egg(0, 1.05, 0.15, 1.7, 1.6, 2, cream)
	k.up(0, 2.05, 0.6, 0.5, 1.75, pink)
	k.up(0, 2.42, 0.6, 0.36, 1.35, cream)
	for i = 0, 7 do -- крем стекает
		local a = i / 8 * pi * 2
		k.egg(math.cos(a) * 0.84, 1.9 - i % 2 * 0.12, 0.6 + math.sin(a) * 0.84, 0.44, 0.6, 0.44, pink)
	end
	for i = -1, 1 do -- свечи
		k.up(i * 0.4, 2.85, 0.6 + math.abs(i) * 0.12, 0.6, 0.14, ({ rgb(120, 210, 255), rgb(255, 230, 110), rgb(160, 240, 160) })[i + 2])
		k.egg(i * 0.4, 3.28, 0.6 + math.abs(i) * 0.12, 0.17, 0.32, 0.17, rgb(255, 180, 50), nil, M.Neon)
	end
	for i, z in { -0.35, 1.15 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s) k.egg(s * 0.72, 0.38, z, 0.75, 0.8, 0.85, cake) k.egg(s * 0.72, 0.14, z - 0.12, 0.8, 0.28, 0.95, choco) end)
	end
	k.g("head")
	k.egg(0, 1.9, -0.85, 0.95, 1.4, 0.95, cake, turn(-0.3, 0, 0))
	k.egg(0, 2.75, -1.1, 1.55, 1.35, 1.45, cake)
	k.egg(0, 2.42, -1.75, 1.15, 0.8, 0.9, cream)
	k.eyes(0.42, 3, -1.68, 0.5)
	k.cheeks(0.66, 2.62, -1.68)
	k.both(function(s) k.egg(s * 0.16, 2.55, -2.17, 0.1, 0.1, 0.08, choco) end)
	k.egg(0, 3.36, -1.05, 1.2, 0.4, 1.15, pink)
	k.egg(0, 3.68, -1.05, 0.5, 0.5, 0.5, rgb(230, 40, 60)) -- вишня
	crown(k, 3.5, -1.05, 1)
	k.g("tail")
	for i = 0, 3 do
		k.egg(0, 1.05 - i * 0.12, 1.75 + i * 0.48, 1.05 - i * 0.2, 0.95 - i * 0.18, 0.85, cake)
		k.egg(0, 1.5 - i * 0.2, 1.7 + i * 0.48, 0.32, 0.36, 0.32, if i % 2 == 0 then pink else cream)
	end
	k.both(function(s) -- вафельные крылья
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 2 do
			k.egg(s * (1.4 + i * 0.4), 2 + i * 0.28, 0.7, 1.25, 0.14, 1 - i * 0.2, if i == 1 then cream else rgb(240, 190, 110), turn(0, s * -0.3, s * (0.4 + i * 0.2)))
		end
	end)
end

-- «Чердак после полуночи»
function builds.pugovka(k)
	local red, dark = rgb(236, 92, 84), rgb(190, 60, 62)
	local flat = turn(0, pi / 2, 0)
	k.tube(0, 1.4, 0, 0.7, 2.4, 2.4, red, flat)
	k.tube(0, 1.4, -0.06, 0.72, 1.9, 1.9, rgb(250, 128, 116), flat)
	k.eyes(0.4, 1.68, -0.46, 0.46)
	k.cheeks(0.72, 1.3, -0.42, rgb(255, 190, 180))
	k.egg(0, 1.22, -0.46, 0.26, 0.14, 0.1, INK)
	for i = 0, 3 do -- дырочки сзади, в них нитка
		local x, y = (i % 2 - 0.5) * 0.7, 1.4 + (i // 2 - 0.5) * 0.7
		k.egg(x, y, 0.35, 0.3, 0.3, 0.12, dark)
	end
	k.box(0, 1.4, 0.4, 1, 0.12, 0.1, WHITE, turn(0, 0, pi / 4))
	k.box(0, 1.4, 0.4, 1, 0.12, 0.1, WHITE, turn(0, 0, -pi / 4))
	k.g("legA")
	k.both(function(s) k.egg(s * 0.5, 0.17, -0.12, 0.6, 0.34, 0.8, dark) end)
	k.g("tail") -- ниточка
	k.egg(0.3, 2.75, 0.1, 0.1, 0.8, 0.1, WHITE, turn(0, 0, -0.5))
end
function builds.yula(k)
	local teal, yellow, red = rgb(70, 190, 180), rgb(255, 212, 92), rgb(236, 92, 84)
	k.egg(0, 0.45, 0, 0.7, 0.9, 0.7, rgb(230, 180, 90), nil, M.Metal)
	k.egg(0, 1.25, 0, 2.5, 1.7, 2.5, teal)
	k.g("spin")
	for i = 0, 7 do -- полоска из ромбов бежит по кругу
		local a = i * pi / 4
		k.egg(math.cos(a) * 1.18, 1.08, math.sin(a) * 1.18, 0.5, 0.42, 0.5, if i % 2 == 0 then yellow else red)
	end
	k.g("head")
	k.eyes(0.4, 1.68, -0.92, 0.46)
	k.cheeks(0.7, 1.42, -0.95)
	k.egg(0, 1.42, -1.14, 0.24, 0.14, 0.1, INK)
	k.up(0, 2.2, 0, 0.3, 1.1, yellow)
	k.up(0, 2.7, 0, 0.9, 0.24, rgb(230, 180, 90), M.Metal)
	k.egg(0, 3.2, 0, 0.5, 0.5, 0.5, red)
end
function builds.motya(k)
	local wood, thread, light = rgb(222, 172, 116), rgb(150, 110, 220), rgb(186, 152, 244)
	k.up(0, 0.45, 0, 0.32, 2.1, wood)
	k.up(0, 2.25, 0, 0.32, 2.1, wood)
	k.up(0, 1.35, 0, 1.5, 1.6, thread)
	for i = 0, 3 do k.up(0, 0.78 + i * 0.38, 0, 0.12, 1.72, light) end
	k.eyes(0.38, 1.55, -0.82, 0.46)
	k.cheeks(0.62, 1.22, -0.72)
	k.egg(0, 1.2, -0.86, 0.24, 0.14, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.5, 0.17, -0.2, 0.55, 0.34, 0.8, thread) end)
	k.g("head") -- иголка с ниткой вместо антенны
	k.up(0.3, 3.05, 0, 1.4, 0.12, rgb(225, 230, 245), M.Metal)
	k.egg(0.3, 3.7, 0, 0.26, 0.36, 0.14, rgb(225, 230, 245), nil, M.Metal)
	k.g("tail")
	for i = 0, 3 do k.egg(math.sin(i * 1.4) * 0.25, 0.9 - i * 0.2, 1 + i * 0.32, 0.16, 0.16, 0.45, light) end
end
function builds.nosok(k)
	local base, stripe, heel = rgb(110, 175, 235), WHITE, rgb(255, 140, 110)
	k.egg(0, 0.62, -0.45, 1.3, 1.1, 2.1, base) -- стопа
	k.egg(0, 0.6, -1.15, 1.2, 1, 0.9, heel)
	k.egg(0, 0.65, 0.45, 1.2, 1.1, 1, heel)
	for i = 0, 4 do
		k.up(0, 1.1 + i * 0.36, 0.3, 0.37, 1.35 + i * 0.03, if i % 2 == 0 then base else stripe)
	end
	k.g("head")
	k.up(0, 2.95, 0.3, 0.42, 1.62, heel)
	k.eyes(0.36, 2.25, -0.42, 0.5)
	k.cheeks(0.52, 1.88, -0.36)
	k.egg(0, 1.85, -0.42, 0.26, 0.15, 0.1, INK)
	k.box(-0.42, 1.3, -0.46, 0.5, 0.5, 0.12, rgb(255, 214, 110), turn(0.1, 0.5, 0.3)) -- заплатка
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.85, 1.7, 0.2, 0.7, 0.26, 0.26, base, turn(0, 0, s * 0.5))
	end)
end
function builds.slonik(k)
	local c, pink = rgb(150, 172, 215), rgb(255, 170, 185)
	k.egg(0, 1.25, 0.45, 1.9, 1.75, 2.2, c)
	for i, z in { -0.2, 1.1 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s) k.up(s * 0.55, 0.4, z, 0.8, 0.62, c) k.egg(s * 0.55, 0.12, z - 0.05, 0.7, 0.26, 0.75, rgb(250, 226, 190)) end)
	end
	k.g("body")
	k.box(0.86, 1.5, 0.5, 0.2, 0.75, 0.75, rgb(255, 205, 100), turn(0.3, 0, 0.15)) -- заплатки
	k.box(-0.86, 1.3, 0.8, 0.2, 0.7, 0.7, rgb(236, 110, 100), turn(-0.4, 0, -0.1))
	k.box(0.2, 2.1, 0.7, 0.7, 0.14, 0.7, rgb(110, 195, 160), turn(0, 0.4, 0))
	k.g("head")
	k.egg(0, 2.2, -0.7, 1.7, 1.6, 1.5, c)
	k.eyes(0.42, 2.4, -1.32, 0.46)
	k.cheeks(0.66, 2.02, -1.28)
	for i = 0, 3 do k.egg(0, 1.95 - i * 0.28, -1.5 - i * 0.16, 0.48 - i * 0.05, 0.46, 0.48 - i * 0.05, c) end
	k.egg(0, 1.02, -2.12, 0.4, 0.3, 0.42, pink)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.25, 2.3, -0.45, 1.2, 1.5, 0.24, c, turn(0, s * -0.3, 0))
		k.egg(s * 1.25, 2.28, -0.57, 0.8, 1.05, 0.16, pink, turn(0, s * -0.3, 0))
	end)
	k.g("tail")
	k.egg(0, 1.4, 1.75, 0.16, 0.16, 0.8, c, turn(0.5, 0, 0))
	k.egg(0, 1.15, 2.1, 0.26, 0.26, 0.26, rgb(236, 110, 100))
end
function builds.chuh(k)
	local red, teal, brass = rgb(226, 84, 76), rgb(66, 160, 154), rgb(240, 190, 96)
	k.box(0, 0.7, 0.3, 1.6, 0.35, 3, INK)
	k.tube(0, 1.5, -0.35, 1.9, 1.5, 1.5, teal, turn(0, pi / 2, 0))
	k.tube(0, 1.5, -1.32, 0.16, 1.62, 1.62, brass, turn(0, pi / 2, 0), M.Metal)
	k.box(0, 1.85, 1.15, 1.7, 2.1, 1.3, red)
	k.both(function(s) k.box(s * 0.82, 2.2, 1.15, 0.12, 0.7, 0.75, rgb(255, 230, 150), nil, M.Neon) end)
	k.eyes(0.36, 1.72, -1.42, 0.46)
	k.cheeks(0.54, 1.38, -1.42)
	k.egg(0, 1.3, -1.44, 0.28, 0.14, 0.1, INK)
	k.wedge(0, 0.45, -1.55, 1.5, 0.5, 0.6, brass)
	for i, z in { -0.75, 0.2, 1.25 } do
		k.g(if i == 2 then "legB" else "legA")
		k.both(function(s) k.tube(s * 0.85, 0.42, z, 0.24, 0.84, 0.84, red) k.tube(s * 0.92, 0.42, z, 0.24, 0.32, 0.32, brass) end)
	end
	k.g("head")
	k.box(0, 3, 1.15, 2, 0.22, 1.6, teal)
	k.up(0, 2.55, -0.75, 0.8, 0.42, INK)
	k.up(0, 3, -0.75, 0.24, 0.72, brass, M.Metal)
	k.g("tail")
	k.egg(0.15, 3.5, -0.7, 0.6, 0.5, 0.5, WHITE, nil, nil, 0.25)
	k.egg(0.45, 4, -0.55, 0.42, 0.38, 0.38, WHITE, nil, nil, 0.4)
end
function builds.nochka(k)
	local c, wing, moon = rgb(98, 88, 160), rgb(142, 124, 214), rgb(255, 236, 150)
	k.egg(0, 1.3, 0, 1.5, 1.7, 1.4, c)
	k.egg(0, 1.12, -0.25, 1.1, 1.2, 1.1, rgb(196, 182, 240))
	k.egg(0, 1.05, -0.78, 0.4, 0.42, 0.14, moon, nil, M.Neon) -- луна на пузике
	k.g("legA")
	k.both(function(s) k.egg(s * 0.32, 0.3, -0.1, 0.36, 0.3, 0.5, wing) end)
	k.g("head")
	k.egg(0, 2.25, -0.2, 1.6, 1.4, 1.4, c)
	k.eyes(0.4, 2.36, -0.8, 0.54)
	k.cheeks(0.62, 1.98, -0.76)
	k.egg(0, 2.06, -0.9, 0.2, 0.14, 0.12, rgb(255, 150, 170))
	k.both(function(s)
		k.egg(s * 0.16, 1.86, -0.86, 0.12, 0.2, 0.08, WHITE)
		k.egg(s * 0.62, 3.05, -0.1, 0.65, 1.15, 0.26, c, turn(0, 0, s * -0.3))
		k.egg(s * 0.62, 3, -0.2, 0.38, 0.8, 0.18, rgb(255, 170, 200), turn(0, 0, s * -0.3))
	end)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 2 do -- перепонки
			k.egg(s * (1.15 + i * 0.55), 1.75 - i * 0.05, 0.25, 1, 1.35 - i * 0.28, 0.14, wing, turn(0, 0, s * (0.25 - i * 0.3)))
		end
		k.egg(s * 1.5, 2.3, 0.2, 2, 0.18, 0.18, c, turn(0, 0, s * 0.12))
	end)
	return true
end
function builds.din(k)
	local rose, cream, brass = rgb(214, 96, 128), rgb(255, 240, 214), rgb(244, 196, 100)
	k.box(0, 1.05, 0, 2.4, 1.3, 1.7, rose)
	k.box(0, 0.5, 0, 2.6, 0.24, 1.9, brass, nil, M.Metal)
	k.box(0, 1.66, 0, 2.5, 0.16, 1.8, brass, nil, M.Metal)
	k.eyes(0.48, 1.25, -0.88, 0.5)
	k.cheeks(0.84, 0.92, -0.86)
	k.egg(0, 0.94, -0.88, 0.28, 0.15, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.75, 0.2, -0.3, 0.55, 0.4, 0.7, brass) end)
	k.g("body")
	k.box(0, 2.6, 0.95, 2.4, 1.75, 0.2, rose, turn(-0.2, 0, 0)) -- откинутая крышка с зеркальцем
	k.egg(0, 2.6, 0.82, 1.7, 1.3, 0.12, rgb(196, 232, 255), turn(-0.2, 0, 0))
	k.g("wingR") -- ручка завода
	k.tube(1.45, 1.1, 0, 0.5, 0.18, 0.18, brass, nil, M.Metal)
	k.egg(1.7, 1.4, 0, 0.2, 0.7, 0.2, brass, nil, M.Metal)
	k.egg(1.75, 1.78, 0, 0.34, 0.34, 0.34, cream)
	k.g("spin") -- на крышке кружится звезда с нотами
	k.up(0, 1.95, 0, 0.5, 0.12, brass, M.Metal)
	for j = 0, 2 do k.box(0, 2.6, 0, 1.05, 0.28, 0.24, rgb(255, 226, 120), turn(0, 0, j * pi / 3), M.Neon) end
	for i = 0, 2 do
		local a = i * pi * 2 / 3
		local x, z = math.cos(a) * 0.95, math.sin(a) * 0.95
		k.egg(x, 2.2 + i * 0.25, z, 0.32, 0.26, 0.26, rgb(150, 225, 255), nil, M.Neon)
		k.box(x + 0.13, 2.5 + i * 0.25, z, 0.07, 0.6, 0.07, rgb(150, 225, 255), nil, M.Neon)
	end
end
function builds.igogosha(k)
	local c, mane, teal, brass = rgb(248, 236, 214), rgb(236, 92, 84), rgb(64, 160, 152), rgb(244, 196, 100)
	k.both(function(s) -- полозья
		for i = -3, 3 do
			k.egg(s * 0.68, 0.16 + (i / 3) ^ 2 * 0.42, 0.3 + i * 0.5, 0.26, 0.26, 0.72, teal, turn(-i * 0.16, 0, 0))
		end
		for _, z in { -0.35, 0.95 } do k.up(s * 0.58, 0.7, z, 1, 0.36, c) end
	end)
	k.box(0, 0.35, -0.6, 1.4, 0.16, 0.3, brass)
	k.box(0, 0.35, 1.2, 1.4, 0.16, 0.3, brass)
	k.egg(0, 1.5, 0.3, 1.45, 1.35, 2.3, c)
	k.egg(0, 2, 0.35, 1.2, 0.5, 1.1, mane) -- седло
	k.up(0, 1.55, 0.35, 0.16, 1.5, brass)
	for _, p in { { -0.62, 1.7, -0.2 }, { 0.64, 1.4, 0.9 }, { 0.6, 1.8, -0.3 } } do k.egg(p[1], p[2], p[3], 0.3, 0.34, 0.34, rgb(240, 190, 150)) end
	k.g("head")
	k.egg(0, 2.2, -0.7, 0.85, 1.5, 0.95, c, turn(-0.35, 0, 0))
	k.egg(0, 2.85, -1.05, 1.25, 1.15, 1.35, c)
	k.egg(0, 2.55, -1.65, 0.9, 0.7, 0.8, rgb(255, 214, 190))
	k.eyes(0.4, 3.02, -1.55, 0.46)
	k.cheeks(0.56, 2.66, -1.6)
	k.both(function(s)
		k.egg(s * 0.18, 2.6, -2.02, 0.1, 0.12, 0.08, INK)
		k.egg(s * 0.36, 3.55, -0.85, 0.3, 0.6, 0.24, c, turn(0, 0, s * -0.2))
	end)
	for i = 0, 4 do k.egg(0, 3.45 - i * 0.36, -0.6 + i * 0.16, 0.42, 0.62, 0.55, if i % 2 == 0 then mane else brass) end
	k.egg(0, 3.45, -1.2, 0.5, 0.4, 0.6, mane)
	k.g("tail")
	k.egg(0, 1.7, 1.6, 0.42, 0.42, 0.8, mane, turn(0.4, 0, 0))
	k.egg(0, 1.3, 1.95, 0.5, 0.95, 0.5, brass, turn(-0.3, 0, 0))
end
-- Грифон Полночь: лоскутные крылья со звёздами, на груди часы без минуты двенадцать, на хвосте серп луны
function builds.grifon(k)
	local night, deep, brass, cream = rgb(92, 96, 190), rgb(58, 60, 134), rgb(248, 200, 104), rgb(255, 244, 218)
	k.egg(0, 1.35, 0.5, 1.8, 1.6, 2.4, night)
	k.egg(0, 1.5, -0.35, 1.7, 1.75, 1.3, cream)
	local flat = turn(0, pi / 2, 0)
	k.tube(0, 1.4, -0.98, 0.16, 1.15, 1.15, brass, flat, M.Metal) -- часы на груди
	k.tube(0, 1.4, -1.04, 0.16, 0.92, 0.92, rgb(255, 252, 238), flat)
	k.box(0, 1.56, -1.14, 0.08, 0.36, 0.06, deep)
	k.box(-0.05, 1.52, -1.15, 0.08, 0.28, 0.06, rgb(236, 92, 84), turn(0, 0, 0.25))
	for i, z in { -0.15, 1.25 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.62, 0.5, z, 0.95, 0.5, if i == 1 then brass else night)
			k.egg(s * 0.62, 0.16, z - 0.14, 0.7, 0.32, 0.95, if i == 1 then brass else deep)
		end)
	end
	k.g("head")
	k.egg(0, 2.75, -0.7, 1.65, 1.5, 1.5, cream)
	k.egg(0, 2.55, -1.5, 0.55, 0.45, 0.75, brass)
	k.egg(0, 2.38, -1.8, 0.34, 0.45, 0.3, brass)
	k.eyes(0.44, 2.92, -1.3, 0.52)
	k.cheeks(0.68, 2.55, -1.26)
	k.both(function(s)
		k.egg(s * 0.58, 3.55, -0.5, 0.36, 0.95, 0.3, night, turn(0, 0, s * -0.35)) -- ушки-перья
		k.egg(s * 0.62, 2.35, -0.55, 0.5, 0.9, 0.7, cream, turn(0, 0, s * 0.3))
	end)
	crown(k, 3.5, -0.75, 0.95)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.5, 2.5, 0.55, 2.1, 0.36, 0.5, brass, turn(0, 0, s * 0.55))
		for i = 0, 4 do -- перья-лоскутки
			local c = ({ deep, rgb(120, 170, 235), rgb(170, 130, 225), rgb(80, 170, 170), rgb(240, 150, 150) })[i + 1]
			k.egg(s * (0.95 + i * 0.42), 1.95 + i * 0.3, 0.7, 0.56, 1.7 + i * 0.12, 0.2, c, turn(0, 0, s * (0.15 + i * 0.13)))
			if i > 0 then k.egg(s * (0.98 + i * 0.42), 1.75 + i * 0.3, 0.57, 0.18, 0.18, 0.08, rgb(255, 244, 180), nil, M.Neon) end
		end
	end)
	k.g("tail")
	k.egg(0, 1.55, 1.8, 0.3, 0.3, 1.2, night, turn(0.5, 0, 0))
	k.egg(0, 2.1, 2.35, 0.28, 0.9, 0.28, night)
	for j = -3, 3 do -- серп
		local d = 0.44 - math.abs(j) * 0.08
		k.egg(math.cos(j * 0.45) * -0.62 + 0.35, 3.05 + math.sin(j * 0.45) * 0.68, 2.35, d, d + 0.1, 0.22, rgb(255, 240, 170), nil, M.Neon)
	end
end
-- «Ледяной порт»
function builds.snezhik(k)
	blob(k, { color = rgb(244, 249, 255), feet = rgb(196, 216, 240), y = 1.2 })
	k.egg(0, 1.1, -1.02, 0.24, 0.24, 0.7, rgb(255, 150, 60)) -- морковка
	k.g("head")
	k.both(function(s) -- наушники
		k.egg(s * 1.05, 1.5, 0, 0.5, 0.85, 0.85, rgb(226, 84, 84))
	end)
	for i = 0, 8 do
		local a = i * pi / 8
		k.egg(math.cos(a) * 1.05, 1.5 + math.sin(a) * 0.95, 0, 0.26, 0.26, 0.26, rgb(255, 206, 90))
	end
end
function builds.pingvi(k)
	bird(k, { color = rgb(52, 72, 124), light = WHITE, beak = rgb(255, 156, 60), beakLong = 0.36, eye = 0.42 })
	k.up(0, 1.68, -0.1, 0.3, 1.3, rgb(222, 80, 80)) -- шарфик
	k.box(0.4, 1.3, -0.86, 0.32, 0.8, 0.12, rgb(222, 80, 80), turn(0, 0, 0.15))
	k.g("head")
	k.egg(0, 2.78, -0.35, 1.3, 0.75, 1.2, rgb(222, 80, 80))
	k.egg(0, 3.2, -0.35, 0.42, 0.42, 0.42, WHITE)
end
function builds.seledka(k)
	fish(k, { color = rgb(120, 176, 226), light = rgb(228, 240, 252), fin = rgb(84, 134, 200), w = 1.1, h = 1.3, l = 2.6 })
	for i = 0, 5 do k.egg((i % 2 * 2 - 1) * 0.5, 1.6 - i % 3 * 0.18, -0.2 + i * 0.22, 0.14, 0.2, 0.2, rgb(210, 245, 255), nil, M.Neon) end
	k.tube(0, 1.5, -0.62, 0.3, 1.4, 1.4, rgb(255, 200, 84), turn(0, pi / 2, 0)) -- вязаный воротник
	return true
end
function builds.varezhka(k)
	local c, cuff = rgb(226, 88, 96), rgb(250, 244, 232)
	k.egg(0, 1.55, 0, 1.9, 2.3, 1.4, c)
	k.up(0, 0.55, 0, 0.6, 1.7, cuff)
	k.g("wingR")
	k.egg(1.05, 1.5, 0, 0.75, 1.3, 0.8, c, turn(0, 0, -0.5))
	k.g("body")
	for i = -2, 2 do k.egg(i * 0.36, 2.15 + (i % 2) * 0.2, -0.58 + math.abs(i) * 0.07, 0.24, 0.24, 0.16, cuff) end
	k.eyes(0.4, 1.6, -0.66, 0.46)
	k.cheeks(0.66, 1.28, -0.6)
	k.egg(0, 1.25, -0.7, 0.26, 0.14, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.42, 0.18, -0.15, 0.55, 0.36, 0.75, c) end)
end
function builds.vyuzhka(k)
	quad(k, { color = rgb(240, 246, 255), light = WHITE, ears = "point", inner = rgb(170, 214, 250), tail = "fluffy", tip = rgb(150, 210, 250), paw = rgb(170, 200, 235), cheek = rgb(180, 210, 255) })
	k.g("head")
	k.both(function(s) k.egg(s * 0.85, 1.9, -0.45, 0.5, 0.8, 0.6, WHITE, turn(0, 0, s * 0.5)) end)
	for j = 0, 2 do k.box(0, 2.62, -1.16, 0.5, 0.09, 0.08, rgb(120, 215, 255), turn(0, 0, j * pi / 3), M.Neon) end
end
function builds.belek(k)
	local c = rgb(250, 251, 255)
	k.egg(0, 0.95, 0.6, 1.9, 1.5, 2.9, c)
	k.g("head")
	k.egg(0, 1.75, -0.6, 1.9, 1.65, 1.6, c)
	k.eyes(0.46, 1.9, -1.24, 0.6)
	k.egg(0, 1.55, -1.38, 0.34, 0.24, 0.2, INK)
	k.both(function(s) k.egg(s * 0.24, 1.38, -1.3, 0.5, 0.34, 0.36, rgb(232, 238, 248)) end)
	k.cheeks(0.8, 1.46, -1.18)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.1, 0.6, -0.1, 0.95, 0.3, 0.7, rgb(226, 234, 246), turn(0, s * 0.4, s * -0.2))
	end)
	k.g("tail")
	k.both(function(s) k.egg(s * 0.4, 0.75, 2.2, 0.5, 0.26, 1, rgb(226, 234, 246), turn(0, s * 0.5, 0)) end)
end
function builds.buek(k)
	local red = rgb(228, 84, 76)
	k.egg(0, 0.95, 0, 2.3, 1.7, 2.3, red)
	k.egg(0, 0.98, 0, 2.36, 0.45, 2.36, WHITE)
	k.up(0, 1.95, 0, 1.1, 1.3, WHITE)
	k.up(0, 2, 0, 0.35, 1.34, red)
	k.eyes(0.42, 1.38, -0.94, 0.48)
	k.cheeks(0.74, 1.08, -1.04)
	k.egg(0, 1, -1.18, 0.28, 0.16, 0.1, INK)
	k.g("spin")
	k.up(0, 2.75, 0, 0.6, 0.55, rgb(255, 226, 130), M.Neon)
	k.egg(0, 2.75, 0, 1.7, 0.16, 0.16, rgb(255, 240, 180), nil, M.Neon)
	k.g("head")
	k.egg(0, 3.15, 0, 0.9, 0.4, 0.9, red)
	k.g("wingR")
	k.egg(1.35, 1, -0.1, 0.55, 0.3, 0.45, WHITE)
	k.g("wingL")
	k.egg(-1.35, 1, -0.1, 0.55, 0.3, 0.45, WHITE)
	return true
end
-- Нарвал Дзынь: рог светится по виткам, на спине кристаллы
function builds.narval(k)
	fish(k, { color = rgb(96, 124, 206), light = rgb(222, 232, 252), fin = rgb(70, 92, 172), w = 1.75, h = 1.75, l = 2.7, eye = 0.5, nofin = true })
	for i = 0, 5 do
		local d = 0.4 - i * 0.055
		k.egg(0, 2.05 + i * 0.2, -1.45 - i * 0.26, d, d, 0.42, if i % 2 == 0 then rgb(150, 245, 255) else rgb(255, 232, 150), turn(0.65, 0, 0), M.Neon)
	end
	for i, z in { -0.25, 0.35, 0.9 } do
		k.box(0, 2.42 - i * 0.12, z, 0.4, 0.95 - i * 0.12, 0.4, ({ rgb(170, 240, 255), rgb(200, 180, 255), rgb(160, 255, 225) })[i], turn(0.25, pi / 4, 0), M.Neon)
	end
	for _, p in { { -0.7, 1.95, 0.3 }, { 0.72, 1.9, -0.1 }, { 0.65, 1.8, 0.7 } } do k.egg(p[1], p[2], p[3], 0.3, 0.3, 0.4, rgb(140, 166, 236)) end
	return true
end
-- Мамонтёнок Мороз: лохматая чёлка, ледяные бивни, попона со снежинкой
function builds.mamont(k)
	local fur, dark, ice = rgb(158, 106, 82), rgb(122, 78, 64), rgb(180, 238, 255)
	k.egg(0, 1.5, 0.5, 2.3, 2, 2.6, fur)
	k.egg(0, 1.9, 0.6, 2.36, 1.1, 1.5, rgb(70, 130, 206)) -- попона
	k.both(function(s)
		for j = 0, 2 do k.box(s * 1.18, 1.95, 0.6, 0.08, 0.7, 0.1, WHITE, turn(j * pi / 3, 0, 0), M.Neon) end
	end)
	for i, z in { -0.2, 1.2 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.65, 0.5, z, 1, 0.75, dark)
			k.egg(s * 0.65, 0.15, z - 0.2, 0.7, 0.3, 0.5, rgb(240, 220, 200))
		end)
	end
	k.g("head")
	k.egg(0, 2.4, -0.9, 1.9, 1.8, 1.6, fur)
	for i = -2, 2 do k.egg(i * 0.3, 3.1 - math.abs(i) * 0.12, -1.3, 0.42, 0.9, 0.5, if i % 2 == 0 then dark else rgb(184, 128, 98), turn(0.3, 0, i * 0.2)) end
	k.eyes(0.48, 2.5, -1.6, 0.46)
	k.cheeks(0.74, 2.12, -1.5)
	for i = 0, 4 do -- хобот вверх
		k.egg(0, 2.05 - math.sin(i * 0.8) * 0.5, -1.75 - i * 0.24, 0.55 - i * 0.05, 0.5, 0.5, if i % 2 == 0 then fur else rgb(172, 118, 92))
	end
	k.both(function(s)
		k.egg(s * 0.5, 1.7, -1.85, 0.24, 0.26, 0.9, ice, turn(0.2, s * -0.2, 0), M.Neon)
		k.egg(s * 0.62, 1.85, -2.35, 0.2, 0.6, 0.24, ice, turn(-0.4, 0, 0), M.Neon)
		k.egg(s * 1.1, 2.5, -0.7, 0.3, 1.2, 1, dark, turn(0, s * 0.35, s * 0.15))
	end)
	k.g("tail")
	k.egg(0, 1.5, 1.95, 0.2, 0.8, 0.2, dark, turn(0.5, 0, 0))
	k.egg(0, 1.1, 2.15, 0.36, 0.4, 0.36, WHITE)
end
-- Олень Аврора: рога из светящихся кристаллов, грива и хвост переливаются, как северное сияние
function builds.avrora(k)
	local c, light = rgb(226, 238, 255), WHITE
	local glow = { rgb(100, 245, 195), rgb(95, 205, 250), rgb(200, 140, 250) }
	k.egg(0, 1.5, 0.45, 1.5, 1.45, 2.4, c)
	k.egg(0, 1.4, -0.35, 1.25, 1.35, 1.1, light)
	for i = 0, 2 do -- попона из трёх лент сияния
		k.egg(0, 1.7, 0.1 + i * 0.5, 1.62 - i * 0.04, 1.3, 0.32, glow[i + 1], nil, M.Neon)
	end
	for i, z in { -0.25, 1.15 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.45, 0.6, z, 1, 0.34, c)
			k.egg(s * 0.45, 0.18, z - 0.05, 0.46, 0.36, 0.56, rgb(96, 130, 210))
			k.egg(s * 0.45, 0.5, z, 0.42, 0.18, 0.42, glow[i], nil, M.Neon)
		end)
	end
	k.g("head")
	k.egg(0, 2.3, -0.7, 0.8, 1.6, 0.9, c, turn(-0.4, 0, 0))
	k.egg(0, 3, -1.1, 1.3, 1.2, 1.35, c)
	k.egg(0, 2.73, -1.7, 0.75, 0.6, 0.7, light)
	k.egg(0, 2.87, -2.02, 0.3, 0.24, 0.2, rgb(90, 220, 240), nil, M.Neon)
	k.eyes(0.42, 3.15, -1.6, 0.48)
	k.cheeks(0.6, 2.75, -1.6)
	for i = 0, 4 do -- грива
		k.egg(0, 3.35 - i * 0.38, -0.55 + i * 0.13, 0.4, 0.62, 0.56, glow[i % 3 + 1], nil, M.Neon)
	end
	k.both(function(s)
		k.egg(s * 0.85, 3.3, -0.85, 0.85, 0.36, 0.26, c, turn(0, 0, s * 0.35))
		-- Рога: ствол и три отростка, на концах огоньки
		local ice = rgb(170, 240, 255)
		k.egg(s * 0.5, 3.7, -0.85, 0.22, 1.2, 0.22, ice, turn(0, 0, s * -0.4), M.Neon)
		k.egg(s * 0.95, 4.45, -0.8, 0.2, 1.1, 0.2, ice, turn(0, 0, s * -0.3), M.Neon)
		k.egg(s * 1.15, 3.95, -0.85, 0.18, 0.95, 0.18, ice, turn(0, 0, s * -1.1), M.Neon)
		k.egg(s * 0.55, 4.45, -0.8, 0.16, 0.75, 0.16, ice, turn(0, 0, s * 0.35), M.Neon)
		for i, p in { { 1.12, 5 }, { 1.62, 4.18 }, { 0.4, 4.85 } } do
			k.egg(s * p[1], p[2], -0.82, 0.32, 0.32, 0.32, glow[i], nil, M.Neon)
		end
	end)
	k.g("tail")
	for i = 0, 3 do
		k.egg(0, 1.6 + i * 0.18, 1.65 + i * 0.32, 0.62 - i * 0.06, 0.6, 0.66, glow[i % 3 + 1], turn(0.4, 0, 0), M.Neon)
	end
end

-- «Остров Вулкан»
function builds.ugolek(k)
	local coal, hot = rgb(66, 56, 70), rgb(255, 128, 40)
	blob(k, { color = coal, feet = hot, y = 1.2 })
	for i, p in { { -0.75, 0.75, 0.3 }, { 0.8, 1.7, -0.4 }, { 0.2, 2.1, 0.8 }, { -0.4, 1.95, -0.9 } } do
		k.box(p[1], p[2], -0.55, 0.14, 0.7, 0.9, if i % 2 == 0 then rgb(255, 196, 80) else hot, turn(0, 0, p[3]), M.Neon)
	end
	k.g("head")
	for i = -1, 1 do k.egg(i * 0.42, 2.55 - math.abs(i) * 0.2, 0, 0.5, 1 - math.abs(i) * 0.3, 0.5, if i == 0 then rgb(255, 210, 90) else hot, turn(0, 0, i * -0.3), M.Neon) end
end
function builds.kokosik(k)
	blob(k, { color = rgb(134, 92, 64), feet = rgb(100, 66, 46), material = M.Wood })
	k.egg(0, 1.1, -0.3, 1.75, 1.6, 1.65, rgb(255, 250, 238))
	k.eyes(0.42, 1.45, -1.02, 0.5)
	k.cheeks(0.66, 1.1, -1.02)
	k.g("head")
	for i = 0, 2 do k.egg(math.cos(i * 2.1) * 0.35, 2.55, math.sin(i * 2.1) * 0.35, 1, 0.16, 0.45, rgb(90, 172, 92), turn(0, -i * 2.1, 0.35)) end
	k.box(0.7, 2.7, 0, 0.12, 1.2, 0.12, rgb(255, 110, 120), turn(0, 0, -0.35)) -- трубочка
end
function builds.ananas(k)
	blob(k, { color = rgb(250, 190, 66), feet = rgb(214, 146, 46), h = 2.4, y = 1.35, w = 1.9, d = 1.8 })
	for i = 0, 11 do
		local a = i * pi / 3 + (i // 6) * 0.5
		if math.sin(a) > -0.5 then k.egg(math.cos(a) * 0.88, 0.85 + i // 6 * 0.95, math.sin(a) * 0.84, 0.3, 0.3, 0.3, rgb(222, 150, 44)) end
	end
	k.g("head")
	for i = 0, 6 do k.egg(math.cos(i * 0.9) * 0.3, 2.95 + (i % 2) * 0.2, math.sin(i * 0.9) * 0.3, 0.36, 1.2, 0.2, if i % 2 == 0 then rgb(80, 164, 90) else rgb(116, 196, 104), turn(math.sin(i * 0.9) * 0.5, 0, -math.cos(i * 0.9) * 0.5)) end
	k.both(function(s) k.tube(s * 0.42, 1.62, -0.98, 0.1, 0.6, 0.6, rgb(60, 56, 80), turn(0, pi / 2, 0)) end) -- тёмные очки
	k.box(0, 1.68, -0.98, 0.5, 0.1, 0.1, rgb(60, 56, 80))
end
function builds.gekkon(k)
	quad(k, { color = rgb(112, 208, 120), light = rgb(240, 246, 190), ears = "none", tail = "curl", paw = rgb(255, 150, 90), nose = rgb(66, 140, 84), eye = 0.62 })
	for i = 0, 3 do k.egg((i % 2 - 0.5) * 0.8, 1.6, 0 + i * 0.35, 0.4, 0.3, 0.4, rgb(255, 160, 80)) end
	k.g("head")
	k.both(function(s) k.egg(s * 0.45, 2.7, -0.6, 0.5, 0.36, 0.5, rgb(112, 208, 120)) end)
end
function builds.tukan(k)
	bird(k, { color = rgb(48, 44, 62), light = rgb(255, 250, 236), wing = rgb(66, 60, 84), beak = rgb(255, 170, 50), beakWide = 0.56, beakLong = 1.5, tail = rgb(226, 78, 70) })
	k.g("head")
	k.egg(0, 1.98, -1.75, 0.5, 0.34, 0.6, rgb(230, 84, 66))
	k.egg(0, 2.2, -1.2, 0.5, 0.2, 1.1, rgb(120, 206, 120))
	k.both(function(s) k.egg(s * 0.36, 2.28, -0.86, 0.62, 0.66, 0.16, rgb(90, 190, 230)) end)
	k.eyes(0.36, 2.28, -0.98, 0.42)
end
function builds.fakelok(k)
	local wood, hot = rgb(160, 110, 72), rgb(255, 120, 40)
	k.up(0, 0.75, 0, 1.3, 0.75, wood, M.Wood)
	k.up(0, 1.45, 0, 0.35, 1.25, rgb(214, 170, 92))
	k.egg(0, 2.3, 0, 1.75, 1.9, 1.6, hot, nil, M.Neon)
	k.egg(0, 2.1, -0.25, 1.25, 1.3, 1.2, rgb(255, 196, 80), nil, M.Neon)
	k.eyes(0.36, 2.25, -0.82, 0.44)
	k.egg(0, 1.9, -0.9, 0.24, 0.14, 0.1, INK)
	k.g("head")
	for i = -1, 1 do k.egg(i * 0.42, 3.35 - math.abs(i) * 0.3, 0, 0.55, 1.2 - math.abs(i) * 0.3, 0.55, if i == 0 then rgb(255, 214, 100) else hot, turn(0, 0, i * -0.3), M.Neon) end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.6, 0.95, 0, 0.7, 0.24, 0.3, wood)
	end)
	k.g("body")
	return true
end
function builds.lemur(k)
	quad(k, { color = rgb(168, 164, 182), light = rgb(250, 246, 240), ears = "round", inner = WHITE, tail = "none", eye = 0.56, face = rgb(196, 192, 206), nose = INK, cheek = rgb(255, 170, 120) })
	k.g("head")
	k.both(function(s) k.egg(s * 0.4, 2.15, -1.08, 0.78, 0.74, 0.3, rgb(80, 74, 96)) end)
	k.eyes(0.4, 2.17, -1.22, 0.54)
	k.g("tail")
	for i = 0, 7 do k.egg(0, 1.3 + i * 0.34, 1.35 + math.sin(i * 0.55) * 0.75, 0.5, 0.42, 0.5, if i % 2 == 0 then rgb(70, 64, 86) else WHITE) end
end
-- Кот Магмур: чёрный камень, внутри светится лава
function builds.magmur(k)
	local rock, hot, sun = rgb(62, 52, 68), rgb(255, 116, 36), rgb(255, 200, 80)
	quad(k, { color = rock, light = rgb(88, 74, 92), ears = "point", inner = hot, tail = "fluffy", tailColor = hot, tip = sun, paw = hot, nose = hot, cheek = hot })
	for i = 0, 2 do k.box(0, 1.5, -0.05 + i * 0.5, 1.3, 0.5, 0.12, if i % 2 == 0 then hot else sun, turn(0, 0.2 - i * 0.2, 0), M.Neon) end
	k.g("head")
	for i = -1, 1 do k.egg(i * 0.28, 2.72 - math.abs(i) * 0.06, -0.72, 0.13, 0.42, 0.55, if i == 0 then sun else hot, nil, M.Neon) end
	k.both(function(s) for i = 0, 1 do k.box(s * 1.05, 1.86 - i * 0.2, -1.12, 0.75, 0.06, 0.06, sun, turn(0, s * 0.25, s * (0.12 - i * 0.24)), M.Neon) end end)
	k.g("tail")
	k.egg(0, 2.7, 2.1, 0.42, 0.8, 0.42, sun, nil, M.Neon)
end
-- Трицератопс Топа: воротник-цветок, три рога, пятнышки
function builds.topa(k)
	local c, dark, horn = rgb(104, 190, 176), rgb(64, 140, 140), rgb(255, 248, 226)
	k.egg(0, 1.35, 0.55, 2.2, 1.8, 2.7, c)
	k.egg(0, 1.15, 0.2, 1.8, 1.4, 2.1, rgb(226, 244, 214))
	for i, z in { -0.2, 1.3 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.66, 0.5, z, 1, 0.72, c)
			k.egg(s * 0.66, 0.15, z - 0.2, 0.76, 0.3, 0.6, horn)
		end)
	end
	k.g("body")
	for i, p in { { -0.8, 1.9, 0.4 }, { 0.75, 2, 0.8 }, { 0, 2.25, 1.1 }, { -0.5, 2, 1.4 } } do k.egg(p[1], p[2], p[3], 0.55, 0.3, 0.55, if i % 2 == 0 then rgb(255, 170, 90) else dark) end
	k.g("head")
	for i = 0, 6 do -- воротник
		local a = -0.25 + i * (pi + 0.5) / 6
		k.egg(math.cos(a) * 1.15, 2.35 + math.sin(a) * 1.15, -0.45, 1, 1, 0.4, if i % 2 == 0 then rgb(255, 160, 86) else rgb(255, 206, 110))
		k.egg(math.cos(a) * 1.6, 2.35 + math.sin(a) * 1.6, -0.45, 0.32, 0.32, 0.3, horn)
	end
	k.egg(0, 2.25, -0.95, 1.8, 1.6, 1.6, c)
	k.egg(0, 1.9, -1.65, 1.1, 0.85, 0.9, c)
	k.egg(0, 1.75, -2.02, 0.6, 0.5, 0.4, rgb(255, 206, 110))
	k.eyes(0.48, 2.42, -1.56, 0.48)
	k.cheeks(0.7, 2.02, -1.6)
	k.both(function(s) k.egg(s * 0.45, 3.1, -1.5, 0.3, 1.15, 0.3, horn, turn(-0.7, 0, s * -0.15)) end)
	k.egg(0, 2.4, -2, 0.26, 0.65, 0.26, horn, turn(-0.5, 0, 0))
	k.g("tail")
	k.egg(0, 1.2, 2.1, 0.8, 0.7, 1.4, c, turn(0.2, 0, 0))
	k.egg(0, 1, 2.8, 0.4, 0.36, 0.9, dark, turn(0.2, 0, 0))
end
-- Тирекс Вулкаша: на спине цепочка маленьких вулканов, в пасти огонёк, корона
function builds.vulkasha(k)
	local c, belly, rock, hot, sun = rgb(214, 74, 62), rgb(255, 214, 140), rgb(92, 72, 88), rgb(255, 124, 36), rgb(255, 206, 86)
	k.egg(0, 1.65, 0.35, 1.9, 2.1, 2.3, c)
	k.egg(0, 1.55, -0.2, 1.45, 1.8, 1.7, belly)
	for i, z in { 0.1, 0.45 } do
		k.g(if i == 1 then "legA" else "legB")
		local s = if i == 1 then -1 else 1
		k.egg(s * 0.75, 0.85, 0.4, 0.85, 1.4, 1.1, c)
		k.egg(s * 0.75, 0.2, z - 0.2, 0.8, 0.4, 1.2, c)
		for j = -1, 1 do k.egg(s * 0.75 + j * 0.24, 0.14, z - 0.78, 0.2, 0.2, 0.3, WHITE) end
	end
	k.g("body")
	for i, p in { { 2.75, 0.55, 1 }, { 2.35, 1.15, 0.85 }, { 1.75, 1.6, 0.65 } } do -- вулканы на спине
		local d = p[3]
		k.egg(0, p[1], p[2], d, d * 1.3, d, rock, turn(0.3 + i * 0.15, 0, 0))
		k.egg(0, p[1] + d * 0.55, p[2] + d * 0.24, d * 0.5, d * 0.4, d * 0.5, if i % 2 == 0 then sun else hot, nil, M.Neon)
	end
	k.g("head")
	k.egg(0, 3.2, -0.75, 1.9, 1.6, 1.8, c)
	k.egg(0, 2.98, -1.65, 1.6, 1, 1.4, c)
	k.egg(0, 2.55, -1.4, 1.3, 0.55, 1.4, belly) -- челюсть
	k.egg(0, 2.72, -1.8, 1.15, 0.3, 0.9, hot, nil, M.Neon)
	k.both(function(s)
		for i = 0, 2 do k.egg(s * (0.62 - i * 0.2), 2.66, -1.8 - i * 0.2, 0.17, 0.32, 0.17, WHITE) end
		k.egg(s * 0.32, 3.4, -2.22, 0.2, 0.16, 0.16, rock)
		k.egg(s * 0.62, 3.95, -1.05, 0.7, 0.26, 0.6, rgb(170, 48, 52), turn(0, 0, s * -0.3)) -- брови
	end)
	k.eyes(0.56, 3.5, -1.45, 0.52)
	k.cheeks(0.82, 3.02, -1.75, sun)
	crown(k, 4.05, -0.55, 0.95)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR") -- смешные короткие лапки
		k.egg(s * 0.85, 2, -0.75, 0.32, 0.36, 0.8, c, turn(0.3, 0, 0))
		k.egg(s * 0.85, 1.92, -1.15, 0.3, 0.28, 0.3, belly)
	end)
	k.g("tail")
	for i = 0, 3 do
		k.egg(0, 1.25 + i * 0.12, 1.6 + i * 0.55, 1.15 - i * 0.25, 1 - i * 0.2, 1, c)
		k.egg(0, 1.8 + i * 0.02, 1.6 + i * 0.55, 0.3, 0.5 - i * 0.06, 0.36, if i % 2 == 0 then hot else sun, nil, M.Neon)
	end
end

-- «Птичий аэропорт»
function builds.chemod(k)
	local c, trim = rgb(232, 96, 84), rgb(252, 240, 214)
	k.box(0, 1.35, 0, 2.3, 1.9, 1.3, c)
	k.both(function(s)
		k.box(s * 0.85, 1.35, 0, 0.26, 1.96, 1.36, trim)
		k.egg(s * 0.7, 0.2, 0, 0.5, 0.4, 1.1, rgb(60, 66, 90))
	end)
	k.eyes(0.36, 1.65, -0.7, 0.5)
	k.cheeks(0.5, 1.2, -0.68)
	k.egg(0, 1.2, -0.68, 0.3, 0.16, 0.1, INK)
	k.g("head")
	k.box(0, 2.6, 0, 0.9, 0.2, 0.3, rgb(170, 110, 70))
	k.both(function(s) k.box(s * 0.4, 2.42, 0, 0.18, 0.35, 0.3, rgb(170, 110, 70)) end)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.35, 1.4, 0.1, 0.4, 0.9, 0.7, WHITE, turn(0.2, 0, s * 0.5))
	end)
end
function builds.podushka(k)
	local c = rgb(150, 170, 240)
	k.egg(0, 1.2, 0, 2.7, 1.9, 1.5, c)
	k.both(function(s) for _, v in { -1, 1 } do k.egg(s * 1.15, 1.2 + v * 0.65, 0, 0.7, 0.6, 0.5, rgb(190, 204, 252)) end end)
	k.eyes(0.42, 1.4, -0.68, 0.48, "sleepy")
	k.cheeks(0.7, 1.08, -0.66)
	k.egg(0, 1.05, -0.74, 0.24, 0.2, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.5, 0.18, -0.1, 0.6, 0.36, 0.7, rgb(190, 204, 252)) end)
	k.g("head") -- ночной колпак
	k.egg(0.1, 2.2, 0, 1.2, 0.7, 1, rgb(110, 120, 210))
	k.egg(0.7, 2.5, 0.1, 0.9, 0.5, 0.6, rgb(110, 120, 210), turn(0, 0, -0.5))
	k.egg(1.2, 2.2, 0.1, 0.42, 0.42, 0.42, WHITE)
end
function builds.konus(k)
	local c = rgb(255, 136, 56)
	k.box(0, 0.35, 0, 2.3, 0.35, 2.3, c)
	for i = 0, 4 do k.up(0, 0.75 + i * 0.46, 0, 0.5, 1.75 - i * 0.32, if i == 1 or i == 3 then WHITE else c) end
	k.eyes(0.3, 1.35, -0.72, 0.46)
	k.egg(0, 0.98, -0.86, 0.24, 0.14, 0.1, INK)
	k.g("head")
	k.egg(0, 3.05, 0, 0.45, 0.45, 0.45, rgb(255, 220, 90), nil, M.Neon)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 0.95, 1.2, -0.1, 0.8, 0.26, 0.3, c, turn(0, 0, s * 0.4))
	end)
end
function builds.biletik(k)
	k.box(0, 1.5, 0, 2.6, 1.5, 0.3, rgb(255, 250, 236))
	k.box(0, 2.08, 0, 2.64, 0.36, 0.34, rgb(84, 156, 232))
	k.box(0.95, 1.36, 0, 0.1, 1, 0.34, rgb(190, 200, 216))
	k.egg(0.95 - 1.9, 2.08, -0.18, 0.3, 0.16, 0.08, WHITE)
	k.eyes(0.36, 1.6, -0.2, 0.46)
	k.cheeks(0.62, 1.24, -0.18)
	k.egg(0, 1.2, -0.2, 0.26, 0.14, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.5, 0.35, -0.1, 0.36, 0.7, 0.5, rgb(255, 154, 72)) end)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.65, 1.6, 0, 0.9, 0.5, 0.2, WHITE, turn(0, 0, s * 0.4))
	end)
end
function builds.vertolet(k)
	local c = rgb(110, 206, 178)
	k.egg(0, 1.7, 0, 1.9, 1.8, 2.2, c)
	k.egg(0, 1.85, -0.45, 1.6, 1.4, 1.5, rgb(190, 236, 255))
	k.eyes(0.38, 1.95, -1.1, 0.46)
	k.cheeks(0.56, 1.55, -1.1)
	k.egg(0, 1.5, -1.17, 0.26, 0.14, 0.1, INK)
	k.both(function(s)
		k.tube(s * 0.7, 0.45, 0, 0.2, 0.2, 0.2, rgb(90, 100, 130))
		k.box(s * 0.7, 0.4, 0, 0.18, 0.16, 2, rgb(90, 100, 130))
		k.box(s * 0.6, 0.75, 0, 0.14, 0.6, 0.14, rgb(90, 100, 130), turn(0, 0, s * 0.2))
	end)
	k.g("tail")
	k.egg(0, 1.8, 1.7, 0.45, 0.45, 1.8, c)
	k.egg(0, 2.2, 2.4, 0.2, 1.1, 0.5, rgb(255, 154, 72))
	k.g("head")
	k.up(0, 2.8, 0, 0.5, 0.2, rgb(90, 100, 130))
	k.box(0, 3.08, 0, 4, 0.1, 0.4, rgb(255, 208, 84))
	k.box(0, 3.1, 0, 0.4, 0.1, 4, rgb(255, 208, 84))
	k.egg(0, 3.14, 0, 0.45, 0.3, 0.45, rgb(232, 88, 80))
	return true
end
function builds.radarchik(k)
	local c = rgb(140, 124, 214)
	k.up(0, 0.75, 0, 1.2, 1.9, c)
	k.up(0, 0.2, 0, 0.4, 2.3, rgb(100, 88, 170))
	k.eyes(0.36, 0.95, -0.92, 0.48)
	k.egg(0, 0.62, -0.96, 0.26, 0.14, 0.1, INK)
	k.g("head")
	k.up(0, 1.6, 0, 0.6, 0.3, rgb(180, 190, 210))
	k.egg(0, 2.5, 0, 2.3, 2.1, 0.7, rgb(240, 244, 252), turn(-0.35, 0, 0))
	k.egg(0, 2.55, -0.2, 1.8, 1.6, 0.5, rgb(130, 220, 250), turn(-0.35, 0, 0))
	k.box(0, 2.75, -0.7, 0.12, 0.12, 0.9, rgb(180, 190, 210), turn(-0.35, 0, 0))
	k.egg(0, 2.92, -1.15, 0.36, 0.36, 0.36, rgb(255, 100, 100), nil, M.Neon)
end
function builds.chaika(k)
	bird(k, { color = WHITE, light = rgb(252, 252, 255), wing = rgb(160, 176, 204), wingTip = rgb(70, 78, 104), beak = rgb(255, 176, 66), beakLong = 0.7, tail = WHITE })
	k.g("head") -- стащила бутерброд
	k.box(0, 1.98, -1.55, 1.3, 0.14, 0.6, rgb(240, 200, 140))
	k.box(0, 1.88, -1.55, 1.2, 0.1, 0.56, rgb(255, 120, 100))
	k.box(0, 1.78, -1.55, 1.3, 0.14, 0.6, rgb(240, 200, 140))
	k.egg(0, 2.86, -0.35, 0.9, 0.4, 0.9, rgb(84, 156, 232)) -- бескозырка
	k.up(0, 2.72, -0.35, 0.16, 1.05, WHITE)
end
-- Самолётик Ас: жёлтый кукурузник с очками и шарфом
function builds.samolet(k)
	local c, red = rgb(255, 204, 76), rgb(232, 88, 80)
	k.egg(0, 1.7, 0.1, 1.7, 1.7, 2.6, c)
	k.egg(0, 1.5, 0, 1.4, 1.3, 2.2, rgb(255, 244, 214))
	k.eyes(0.4, 1.98, -0.92, 0.5)
	k.cheeks(0.6, 1.5, -1)
	k.egg(0, 1.52, -1.1, 0.36, 0.18, 0.1, INK)
	k.tube(0, 1.08, -1.2, 0.5, 0.45, 0.45, red, turn(0, pi / 2, 0))
	k.box(0, 1.08, -1.42, 2, 0.22, 0.1, rgb(150, 100, 66), turn(0, 0, 0.16))
	k.up(0, 2.38, 0.35, 0.36, 1, rgb(150, 100, 66)) -- шлем и очки
	k.egg(0, 2.55, 0.35, 1, 0.6, 1, rgb(150, 100, 66))
	k.both(function(s)
		k.tube(s * 0.24, 2.6, -0.14, 0.12, 0.42, 0.42, rgb(170, 230, 255), turn(0, pi / 2, 0))
		k.up(s * 0.55, 0.4, -0.2, 0.7, 0.14, rgb(90, 100, 130))
		k.tube(s * 0.6, 0.25, -0.2, 0.22, 0.5, 0.5, rgb(60, 66, 90))
	end)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.6, 1.4, 0, 2.3, 0.22, 1, red)
		k.egg(s * 1.5, 2.5, 0, 2, 0.2, 0.9, red)
		k.up(s * 1.7, 1.95, 0, 1, 0.12, rgb(150, 100, 66))
		k.egg(s * 2.1, 1.44, 0, 0.5, 0.24, 0.5, WHITE)
	end)
	k.g("tail")
	k.egg(0, 1.9, 1.6, 0.6, 0.6, 1, c)
	k.egg(0, 2.5, 1.9, 0.2, 1.1, 0.7, red)
	k.egg(0, 1.95, 1.9, 1.7, 0.18, 0.6, red)
	return true
end
-- Тучка Грозик: сердитая, но добрая, с молниями-ножками и сестрёнкой-радугой
function builds.grozik(k)
	local c, dark = rgb(122, 138, 190), rgb(94, 108, 162)
	for _, p in { { 0, 1.9, 0, 2, 1.8 }, { -0.95, 1.6, 0.1, 1.4, 1.2 }, { 0.95, 1.6, 0.1, 1.4, 1.2 }, { -0.5, 2.5, 0.15, 1.3, 1.2 }, { 0.55, 2.4, 0.15, 1.2, 1.1 }, { 0, 1.3, 0.1, 2.3, 1 } } do
		k.egg(p[1], p[2], p[3], p[4], p[5], 1.5, if p[2] < 1.4 then dark else c)
	end
	k.eyes(0.42, 1.95, -0.74, 0.52)
	k.cheeks(0.72, 1.56, -0.74, rgb(255, 170, 200))
	k.egg(0, 1.5, -0.84, 0.3, 0.18, 0.1, INK)
	k.both(function(s) k.egg(s * 0.44, 2.36, -0.78, 0.55, 0.16, 0.16, dark, turn(0, 0, s * 0.35)) end)
	k.g("legA")
	k.both(function(s)
		k.box(s * 0.5, 0.72, 0, 0.24, 0.6, 0.2, rgb(255, 220, 80), turn(0, 0, 0.45), M.Neon)
		k.box(s * 0.44, 0.3, 0, 0.24, 0.6, 0.2, rgb(255, 220, 80), turn(0, 0, -0.45), M.Neon)
	end)
	k.g("head") -- маленькая радуга на макушке
	for i, col in { rgb(255, 110, 110), rgb(255, 210, 90), rgb(110, 200, 255) } do
		for j = 0, 6 do
			local a = j * pi / 6
			k.egg(math.cos(a) * (0.95 - i * 0.17), 2.9 + math.sin(a) * (0.95 - i * 0.17), 0.1, 0.26, 0.26, 0.24, col)
		end
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.7, 1.6, 0, 0.7, 0.5, 0.6, c)
	end)
	return true
end
-- Орёл Турбин: крылья из перьев и металла, на каждом турбина с огнём, очки пилота и корона
function builds.turbin(k)
	local c, dark, gold, fire = rgb(70, 116, 206), rgb(42, 66, 140), rgb(255, 206, 84), rgb(110, 220, 255)
	k.egg(0, 1.5, 0.2, 1.8, 2, 2.1, c)
	k.egg(0, 1.4, -0.2, 1.35, 1.6, 1.6, WHITE)
	k.box(0, 1.75, -0.98, 0.8, 0.5, 0.12, gold, turn(-0.15, 0, 0)) -- нагрудный знак с крыльями
	k.both(function(s) k.egg(s * 0.62, 1.82, -0.92, 0.7, 0.24, 0.14, gold, turn(0, 0, s * 0.3)) end)
	k.g("legA")
	k.both(function(s)
		k.egg(s * 0.45, 0.6, 0.1, 0.65, 0.8, 0.8, WHITE)
		for j = -1, 1 do k.egg(s * 0.45 + j * 0.2, 0.12, -0.25, 0.2, 0.22, 0.6, gold) end
	end)
	k.g("head")
	k.egg(0, 2.75, -0.35, 1.7, 1.6, 1.6, WHITE)
	k.both(function(s) for i = 0, 2 do k.egg(s * (0.72 + i * 0.06), 2.5 - i * 0.3, 0.05, 0.4, 0.75, 0.5, WHITE, turn(0, 0, s * 0.4)) end end) -- грива
	k.eyes(0.42, 2.85, -1.02, 0.46)
	k.cheeks(0.64, 2.48, -1)
	k.both(function(s) k.egg(s * 0.44, 3.2, -1.02, 0.66, 0.18, 0.3, dark, turn(0, 0, s * 0.35)) end)
	k.egg(0, 2.6, -1.35, 0.55, 0.42, 0.8, gold)
	k.egg(0, 2.42, -1.68, 0.36, 0.42, 0.3, rgb(240, 160, 56))
	k.up(0, 3.38, -0.35, 0.22, 1.4, dark)
	k.both(function(s)
		k.tube(s * 0.36, 3.46, -1.02, 0.2, 0.55, 0.55, gold, turn(0, pi / 2, 0))
		k.tube(s * 0.36, 3.46, -1.1, 0.12, 0.38, 0.38, fire, turn(0, pi / 2, 0), M.Neon)
	end)
	crown(k, 3.66, -0.2, 0.9)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.5, 1.95, 0.25, 1.9, 0.4, 1.2, c, turn(0, 0, s * 0.3))
		for i = 0, 3 do k.egg(s * (1.8 + i * 0.42), 2.3 + i * 0.22, 0.45 + i * 0.05, 0.5, 0.2, 1.9 - i * 0.2, if i % 2 == 0 then dark else rgb(110, 170, 240), turn(0, s * -0.25, s * 0.4)) end
		k.tube(s * 1.75, 1.6, 0.1, 1.5, 0.75, 0.75, rgb(214, 222, 238), turn(0, pi / 2, 0), M.Metal) -- турбина
		k.tube(s * 1.75, 1.6, -0.68, 0.12, 0.85, 0.85, gold, turn(0, pi / 2, 0))
		k.tube(s * 1.75, 1.6, -0.72, 0.12, 0.6, 0.6, dark, turn(0, pi / 2, 0))
		k.egg(s * 1.75, 1.6, 1.2, 0.55, 0.55, 1.2, fire, nil, M.Neon)
		k.egg(s * 1.75, 1.6, 1.05, 0.34, 0.34, 0.8, WHITE, nil, M.Neon)
	end)
	k.g("tail")
	for i = -2, 2 do k.egg(i * 0.3, 1.2, 1.5, 0.42, 0.18, 1.5, if i % 2 == 0 then WHITE else c, turn(0.3, i * 0.24, 0)) end
	return true
end

-- «Луна-парк на Луне»
function builds.gelik(k)
	local c = rgb(255, 104, 128)
	k.egg(0, 2.1, 0, 2.1, 2.5, 2, c)
	k.egg(-0.5, 2.8, -0.72, 0.4, 0.6, 0.2, rgb(255, 210, 220), turn(0, 0, -0.4))
	k.egg(0, 0.82, 0, 0.5, 0.36, 0.5, rgb(226, 74, 102))
	k.eyes(0.42, 2.25, -0.94, 0.52)
	k.cheeks(0.68, 1.88, -0.88, rgb(255, 170, 180))
	k.egg(0, 1.78, -1, 0.3, 0.2, 0.1, INK)
	k.g("tail")
	for i = 0, 3 do k.egg(math.sin(i * 1.4) * 0.16, 0.6 - i * 0.17, 0, 0.12, 0.26, 0.12, WHITE) end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.15, 1.9, 0, 0.6, 0.3, 0.3, c, turn(0, 0, s * 0.5))
	end)
	return true
end
function builds.popkorinka(k)
	local c, butter = rgb(255, 250, 236), rgb(255, 214, 110)
	k.egg(0, 1.25, 0, 1.8, 1.7, 1.6, c)
	for i, p in { { -0.75, 1.9, 0.9 }, { 0.75, 1.85, 0.95 }, { 0, 2.3, 1.1 }, { -0.95, 1.05, 0.8 }, { 0.95, 1.05, 0.8 } } do k.egg(p[1], p[2], 0.1, p[3], p[3], p[3], if i % 2 == 0 then butter else c) end
	k.eyes(0.36, 1.45, -0.76, 0.48)
	k.cheeks(0.58, 1.12, -0.76)
	k.egg(0, 1.05, -0.82, 0.26, 0.18, 0.1, INK)
	k.g("legA")
	k.both(function(s) k.egg(s * 0.42, 0.2, -0.1, 0.55, 0.4, 0.7, butter) end)
	k.g("head") -- бумажный колпачок в полоску
	for i = 0, 2 do k.up(0.1, 2.85 + i * 0.3, 0, 0.32, 0.95 - i * 0.28, if i % 2 == 0 then rgb(236, 84, 100) else WHITE) end
end
function builds.kraterok(k)
	local c, dark = rgb(184, 176, 214), rgb(142, 132, 180)
	blob(k, { color = c, feet = dark, eye = 0.54 })
	for _, p in { { -0.72, 1.85, -0.45, 0.5 }, { 0.8, 1.7, -0.3, 0.42 }, { 0.62, 0.7, -0.62, 0.38 }, { -0.8, 0.85, -0.45, 0.34 } } do k.egg(p[1], p[2], p[3], p[4], p[4], 0.4, dark) end
	k.g("head") -- флажок на макушке
	k.up(0.2, 2.7, 0, 1.1, 0.1, WHITE)
	k.box(0.55, 3.05, 0, 0.7, 0.42, 0.08, rgb(255, 146, 196))
end
function builds.fyusha(k)
	local red = rgb(240, 92, 110)
	k.egg(0, 1.7, 0, 1.6, 2.6, 1.6, WHITE)
	k.egg(0, 2.75, 0, 1.15, 1, 1.15, red)
	k.eyes(0.34, 1.95, -0.72, 0.48)
	k.cheeks(0.52, 1.6, -0.7)
	k.egg(0, 1.52, -0.8, 0.26, 0.16, 0.1, INK)
	k.up(0, 1.05, 0, 0.26, 1.5, rgb(96, 150, 240))
	for i = 0, 2 do local a = i * 2.094 + 0.5 k.egg(math.cos(a) * 0.8, 0.75, math.sin(a) * 0.8, 0.5, 1.1, 0.5, red, turn(0, 0, -math.cos(a) * 0.4)) end
	k.g("tail")
	k.egg(0, 0.2, 0, 0.6, 0.9, 0.6, rgb(255, 170, 60), nil, M.Neon)
	k.egg(0, 0.3, 0, 0.35, 0.6, 0.35, rgb(255, 240, 170), nil, M.Neon)
	return true
end
function builds.lunohodik(k)
	local c, dark = rgb(236, 238, 248), rgb(92, 100, 146)
	k.egg(0, 1.3, 0.1, 2, 1.3, 2.3, c)
	k.box(0, 2, 0.6, 2.3, 0.12, 1.3, rgb(96, 150, 240), turn(0.2, 0, 0))
	for i = -1, 1 do
		k.g(if i == 0 then "legB" else "legA")
		k.both(function(s)
			k.tube(s * 1.02, 0.45, i * 0.75, 0.36, 0.9, 0.9, dark)
			k.tube(s * 1.22, 0.45, i * 0.75, 0.06, 0.45, 0.45, rgb(255, 160, 84))
		end)
	end
	k.g("head")
	k.up(0, 2.1, -0.6, 0.6, 0.22, dark)
	k.egg(0, 2.65, -0.7, 1.7, 1, 0.9, c)
	k.eyes(0.4, 2.7, -1.12, 0.52)
	k.cheeks(0.66, 2.38, -1.06)
	k.egg(0, 2.34, -1.14, 0.26, 0.14, 0.1, INK)
	k.both(function(s) k.egg(s * 0.6, 3.25, -0.6, 0.12, 0.6, 0.12, dark, turn(0, 0, s * -0.3)) k.egg(s * 0.7, 3.55, -0.6, 0.26, 0.26, 0.26, rgb(110, 224, 196), nil, M.Neon) end)
end
function builds.mesyac(k)
	local c = rgb(255, 232, 150)
	for i = -4, 4 do -- серпик
		local a = i * 0.42
		local d = 1.35 - math.abs(i) * 0.22
		k.egg(0.75 - math.cos(a) * 1.25, 1.9 + math.sin(a) * 1.35, 0, d, d, 0.95 - math.abs(i) * 0.1, c)
	end
	k.eyes(0.3, 2.1, -0.52, 0.42, "sleepy")
	k.cheeks(0.5, 1.75, -0.5)
	k.egg(-0.3, 1.62, -0.55, 0.22, 0.16, 0.1, INK)
	k.g("head") -- ночной колпак
	k.egg(0.35, 3.35, 0, 0.9, 0.7, 0.8, rgb(120, 88, 200), turn(0, 0, -0.5))
	k.egg(1, 3.3, 0, 0.7, 0.4, 0.5, rgb(120, 88, 200), turn(0, 0, -0.9))
	k.egg(1.3, 2.9, 0, 0.36, 0.36, 0.36, WHITE)
	k.g("tail") -- звёздочка на ниточке
	k.box(0.6, 1.75, 0, 0.05, 0.8, 0.05, WHITE)
	for i = 0, 2 do k.box(0.6, 1.25, 0, 0.55, 0.16, 0.14, rgb(150, 230, 255), turn(0, 0, i * pi / 3), M.Neon) end
	return true
end
function builds.marsik(k)
	local c = rgb(126, 214, 120)
	blob(k, { color = c, feet = rgb(96, 180, 96), eyeY = 0.1, eye = 0.46 })
	k.egg(0, 2, -0.82, 0.52, 0.6, 0.3, WHITE) -- третий глаз
	k.egg(0, 1.98, -0.94, 0.32, 0.4, 0.16, INK)
	k.egg(-0.07, 2.1, -1.02, 0.12, 0.12, 0.06, WHITE, nil, M.Neon)
	k.g("head")
	for i = -1, 1 do
		k.egg(i * 0.5, 2.6, 0, 0.12, 0.85, 0.12, c, turn(0, 0, i * -0.35))
		k.egg(i * 0.66, 3.05, 0, 0.32, 0.32, 0.32, ({ rgb(255, 146, 196), rgb(255, 212, 92), rgb(110, 200, 255) })[i + 2], nil, M.Neon)
	end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.15, 1.1, -0.1, 0.7, 0.3, 0.3, c, turn(0, 0, s * 0.3))
	end)
end
-- Кот Космонавт: рыжий, в скафандре со стеклянным шлемом и ранцем
function builds.astrokot(k)
	local fur, suit, blue = rgb(255, 164, 84), rgb(240, 244, 252), rgb(96, 150, 240)
	quad(k, { color = suit, face = fur, light = rgb(255, 238, 214), ears = "none", tail = "thin", tip = fur, paw = blue, nose = PINK })
	k.box(0, 1.55, 0.95, 1.2, 1.2, 0.7, blue)
	k.both(function(s) k.egg(s * 0.35, 0.95, 1.4, 0.36, 0.6, 0.36, rgb(255, 180, 70), nil, M.Neon) end)
	k.box(0, 1.35, -0.95, 0.6, 0.35, 0.12, rgb(240, 92, 110))
	k.g("head")
	k.both(function(s)
		k.egg(s * 0.52, 2.78, -0.5, 0.48, 0.8, 0.28, fur, turn(0, 0, s * -0.28))
		k.egg(s * 0.52, 2.74, -0.6, 0.26, 0.5, 0.2, PINK, turn(0, 0, s * -0.28))
		k.egg(s * 1.08, 2.1, -0.5, 0.3, 0.6, 0.6, blue)
	end)
	k.up(0, 1.32, -0.45, 0.24, 1.7, blue)
	k.egg(0, 2.25, -0.55, 2.5, 2.35, 2.2, rgb(190, 232, 255), nil, M.Glass, 0.75)
	k.egg(-0.62, 2.85, -1.32, 0.45, 0.6, 0.12, WHITE, turn(0, 0, -0.5), M.Glass, 0.35)
end
-- Панда Сатурна: круглая планета-панда, вокруг живота кольцо
function builds.saturna(k)
	local dark = rgb(58, 52, 92)
	k.egg(0, 1.45, 0, 2.2, 2.1, 2, WHITE)
	for i = 0, 15 do local a = i * pi / 8 k.egg(math.cos(a) * 1.75, 1.25 + math.cos(a) * 0.2, math.sin(a) * 1.6, 0.72, 0.16, 0.6, if i % 2 == 0 then rgb(255, 212, 110) else rgb(255, 150, 190), turn(0, -a, 0)) end
	k.g("legA")
	k.both(function(s) k.egg(s * 0.6, 0.3, -0.2, 0.8, 0.6, 0.9, dark) end)
	k.g("head")
	k.egg(0, 2.85, -0.2, 2, 1.7, 1.7, WHITE)
	k.both(function(s)
		k.egg(s * 0.8, 3.6, -0.1, 0.7, 0.7, 0.4, dark)
		k.egg(s * 0.44, 2.95, -0.92, 0.7, 0.8, 0.3, dark, turn(0, 0, s * -0.35))
	end)
	k.eyes(0.42, 2.98, -1.06, 0.44)
	k.cheeks(0.7, 2.55, -0.94)
	k.egg(0, 2.62, -1.08, 0.3, 0.2, 0.16, INK)
	for i = 0, 1 do k.box(0.65, 3.7, -0.4, 0.5, 0.14, 0.14, rgb(255, 230, 140), turn(0, 0, i * pi / 2 + 0.4), M.Neon) end
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 1.05, 1.9, -0.3, 0.6, 1, 0.6, dark, turn(0, 0, s * 0.6))
	end)
end
-- Слон Галактион: ночное небо со звёздами на шкуре, цилиндр, золотая попона, хобот держит планету
function builds.galaktion(k)
	local c, deep, gold, star = rgb(92, 84, 190), rgb(66, 56, 150), rgb(255, 206, 84), rgb(255, 240, 170)
	k.egg(0, 1.85, 0.5, 2.5, 2.2, 2.9, c)
	for i, z in { -0.35, 1.3 } do
		k.g(if i == 1 then "legA" else "legB")
		k.both(function(s)
			k.up(s * 0.72, 0.6, z, 1.2, 0.85, c)
			k.up(s * 0.72, 0.14, z, 0.28, 0.95, gold)
		end)
	end
	k.g("body")
	k.egg(0, 2.5, 0.6, 2.3, 1.2, 1.7, rgb(226, 70, 104)) -- попона
	k.both(function(s)
		k.egg(s * 1.02, 1.95, 0.6, 0.7, 1.4, 1.6, rgb(226, 70, 104))
		for j = -1, 1 do k.egg(s * 1.28, 1.35, 0.6 + j * 0.5, 0.24, 0.3, 0.3, gold) end
	end)
	for i, p in { { -0.8, 1.2, -0.65 }, { 0.85, 1.3, -0.6 }, { 0.2, 1, -0.85 }, { -0.6, 1.3, 1.75 }, { 0.6, 1.8, 1.8 } } do k.egg(p[1], p[2], p[3], 0.2, 0.2, 0.2, if i % 2 == 0 then star else WHITE, nil, M.Neon) end
	k.g("head")
	k.egg(0, 3, -0.95, 2, 1.9, 1.8, c)
	k.eyes(0.52, 3.2, -1.72, 0.5)
	k.cheeks(0.78, 2.8, -1.66)
	for i, p in { { -0.4, 3.75, -1.45 }, { 0.45, 3.65, -1.55 }, { 0, 3.5, -1.78 } } do k.egg(p[1], p[2], p[3], 0.18, 0.18, 0.14, if i == 3 then star else WHITE, nil, M.Neon) end
	for i = 0, 6 do -- хобот загибается вверх
		local a = i * 0.42
		k.egg(0, 2.65 - math.sin(a) * 0.85, -1.85 - (1 - math.cos(a)) * 0.75, 0.62 - i * 0.04, 0.6 - i * 0.03, 0.62 - i * 0.04, if i % 2 == 0 then c else deep)
	end
	k.egg(0, 2.75, -3.35, 0.95, 0.95, 0.95, rgb(255, 170, 90)) -- планета на хоботе
	k.egg(0, 2.75, -3.35, 1.6, 0.12, 1.3, rgb(255, 232, 160), turn(0.3, 0, 0.3))
	k.both(function(s) k.egg(s * 0.5, 2.35, -1.75, 0.2, 0.75, 0.2, WHITE, turn(0.6, 0, s * 0.2)) end)
	k.up(0, 4, -0.85, 0.16, 1.7, INK) -- цилиндр
	k.up(0, 4.45, -0.85, 0.85, 1.1, INK)
	k.up(0, 4.2, -0.85, 0.22, 1.16, gold)
	crown(k, 4.95, -0.85, 0.8)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR") -- уши-крылья
		k.egg(s * 1.5, 3.05, -0.6, 1.7, 1.9, 0.3, c, turn(0, s * 0.35, s * -0.15))
		k.egg(s * 1.5, 3, -0.74, 1.15, 1.35, 0.24, rgb(255, 150, 200), turn(0, s * 0.35, s * -0.15))
		k.egg(s * 1.55, 3.3, -0.9, 0.2, 0.2, 0.14, star, nil, M.Neon)
	end)
	k.g("tail")
	k.egg(0, 1.9, 2.1, 0.2, 0.9, 0.24, c, turn(0.5, 0, 0))
	for i = 0, 1 do k.box(0, 1.45, 2.4, 0.5, 0.16, 0.16, star, turn(0, 0, i * pi / 2), M.Neon) end
end

function builds.smetankin(k)
	quad(k, { color = WHITE, light = rgb(255, 246, 226), ears = "point", tail = "fluffy", tailColor = WHITE, tip = rgb(255, 226, 170), nose = PINK, mood = "sleepy" })
	k.egg(0, 0.98, -0.95, 0.85, 0.75, 0.75, rgb(190, 110, 70))
	k.egg(0, 1.25, -0.95, 0.8, 0.3, 0.7, rgb(255, 252, 240))
	k.g("head")
	k.egg(0, 1.72, -1.2, 0.85, 0.2, 0.3, rgb(255, 252, 240))
	k.up(0, 2.82, -0.5, 0.16, 1.5, rgb(236, 200, 110))
	k.up(0, 3.05, -0.5, 0.5, 0.95, rgb(236, 200, 110))
	k.up(0, 2.94, -0.5, 0.16, 1, rgb(210, 60, 60))
end

-- Точки, вокруг которых качаются части
local PIVOTS = {
	head = V(0, 1.6, -0.2), headL = V(-0.5, 1.4, 0), headR = V(0.5, 1.4, 0), tail = V(0, 1.2, 1.1),
	wingL = V(-0.65, 1.4, 0.2), wingR = V(0.65, 1.4, 0.2), legA = V(0, 0.75, -0.1), legB = V(0, 0.75, 0.9),
	spin = V(0, 1.5, 0), spin2 = V(0, 1.35, 0.55), wave = V(0, 0.8, 1),
}

-- Собирает модель из деталей функцией build(kit).
function PetModel.make(name: string, build: (any) -> any, scale: number?): Body
	local model = Instance.new("Model")
	model.Name = name
	local pieces: { Piece } = {}
	local floats = build(kit(pieces, model)) == true
	local size = scale or 1
	if size ~= 1 then
		for _, piece in pieces do
			piece.part.Size = piece.size * size
		end
	end
	return { model = model, pieces = pieces, scale = size, pivots = PIVOTS, floats = floats, shown = 1 }
end

-- shadow: чёрный силуэт для питомца, которого ещё нет.
function PetModel.new(id: string, scale: number?, shadow: boolean?): Body
	local build = builds[id]
	assert(build, "нет модели питомца: " .. id)
	local body = PetModel.make(id, build, scale)
	if shadow then
		PetModel.shade(body, true)
	end
	PetModel.pose(body, CFrame.identity, 0, 0)
	return body
end

-- Тёмный силуэт или обычные цвета.
function PetModel.shade(body: Body, dark: boolean)
	for _, piece in body.pieces do
		local p = piece.part
		if dark and not piece.look then
			piece.look = { p.Color, p.Material }
			p.Color, p.Material = rgb(30, 33, 54), M.SmoothPlastic
		elseif not dark and piece.look then
			p.Color, p.Material = piece.look[1], piece.look[2]
			piece.look = nil
		end
	end
end

function PetModel.has(id: string): boolean
	return builds[id] ~= nil
end

-- Закрыть или открыть глаза: сплющиваем их в щёлочки, лишних деталей не нужно.
function PetModel.shut(body: Body, closed: boolean)
	if (body.shut or false) == closed then
		return
	end
	body.shut = closed
	for _, piece in body.pieces do
		if piece.eye then
			local size = piece.size * body.scale * body.shown
			piece.part.Size = if closed then size * Vector3.new(1.1, 0.14, 1) else size
			if closed then
				piece.tone = piece.part.Color
				piece.part.Color = INK
			elseif piece.tone then
				piece.part.Color = piece.tone
			end
		end
	end
end

-- Ставит все детали. groups: поворот каждой группы вокруг её точки из pivots.
function PetModel.place(body: Body, at: CFrame, groups: { [string]: CFrame }, grow: number?)
	local size = math.max(grow or 1, 0.02)
	if size ~= body.shown then
		PetModel.shut(body, false)
		body.shown = size
		for _, piece in body.pieces do
			piece.part.Size = piece.size * body.scale * size
		end
	end
	local k = body.scale * size
	local parts, frames = table.create(#body.pieces), table.create(#body.pieces)
	for i, piece in body.pieces do
		local pivot, rest = body.pivots[piece.group], piece.rest
		if pivot and groups[piece.group] then
			rest = move(pivot) * groups[piece.group] * move(-pivot) * rest
		end
		parts[i] = piece.part
		frames[i] = at * (rest - rest.Position + rest.Position * k)
	end
	if body.model:IsDescendantOf(workspace) then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	else -- в окошках интерфейса
		for i, p in parts do
			p.CFrame = frames[i]
		end
	end
end

-- Питомец в движении. t: время, run: 0 стоит, 1 бежит, 2 очень рад. grow: рост от 0 до 1, меняется только в сценах.
function PetModel.pose(body: Body, at: CFrame, t: number, run: number, grow: number?)
	local pace = 5 + run * 5
	local flap = math.sin(t * (pace + 4)) * (0.12 + run * 0.3)
	local step = math.sin(t * pace * 1.6) * run * 0.45
	local hover = if body.floats then 0.25 + math.sin(t * 2.4) * 0.18 else 0
	PetModel.place(body, at * move(0, hover * body.scale * math.max(grow or 1, 0.02), 0), {
		head = turn(math.sin(t * 2.1) * 0.05 + run * 0.04, math.sin(t * 1.3) * 0.12, math.sin(t * 1.7) * 0.05),
		headL = turn(math.sin(t * 2.6) * 0.1, math.sin(t * 1.9) * 0.15, 0),
		headR = turn(math.sin(t * 2.3 + 1) * 0.1, math.sin(t * 2.2 + 2) * 0.15, 0),
		tail = turn(0, math.sin(t * pace * 1.3) * (0.22 + run * 0.2), 0),
		wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap),
		legA = turn(step, 0, 0), legB = turn(-step, 0, 0),
		spin = turn(0, t * 1.6, 0), spin2 = turn(math.sin(t * 2) * 0.1, 0, 0), wave = move(0, math.sin(t * pace) * 0.12, 0),
	}, grow)
end

PetModel.crown = crown
PetModel.flower = flower

return PetModel
