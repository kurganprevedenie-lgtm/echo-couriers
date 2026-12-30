-- Вид карты «Птичий аэропорт»: две полосы с огнями, самолёты-птицы, багажные ленты, поворотные круги, башня-скворечник. Всё из простых деталей.
-- Только внешний вид: стены, ленты и самолёты в src/shared/Airport.luau, поэтому картинка и езда совпадают.
-- Работает, только когда выбрана карта "airport". Карта меняется на ходу: Main ставит миру атрибут Level.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Map = require(Shared:WaitForChild("Airport"))
local Level = require(Shared:WaitForChild("Level")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local M = Enum.Material
local rgb, V, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local UP = turn(0, 0, pi / 2)
local GRASS, APRON, TARMAC, LINE = rgb(134, 196, 122), rgb(166, 178, 196), rgb(84, 94, 118), rgb(250, 250, 255)
local BELT, STEEL, WOOD = rgb(62, 68, 92), rgb(150, 164, 190), rgb(176, 124, 80)
local WHITE, RED, YELLOW, BLUE = rgb(252, 250, 246), rgb(232, 88, 80), rgb(255, 208, 84), rgb(84, 156, 232)
local MINT, PINK, ORANGE, INK = rgb(110, 206, 178), rgb(255, 150, 180), rgb(255, 154, 72), rgb(46, 50, 72)
local GLASS = rgb(150, 220, 250)

-- Ясное утро.
MapLight.add("airport", {
	ClockTime = 9.6,
	Brightness = 2.5,
	Ambient = rgb(150, 156, 172),
	OutdoorAmbient = rgb(158, 164, 180),
})

local field = Instance.new("Folder")
field.Name = "Airport"
local count = 0

local function add(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, see: number?): Part
	local p = Instance.new("Part")
	if shape == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	else
		p.Shape = (Enum.PartType :: any)[shape]
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, place, color, material or M.SmoothPlastic, see or 0
	p.CastShadow = size.Y > 1 and size.Magnitude > 5 and material ~= M.Neon
	p.Parent = field
	count += 1
	if count % 400 == 0 then
		task.wait() -- строим частями, чтобы игра не замирала
	end
	return p
end
local function box(x, y, z, w, h, d, color, material: Enum.Material?, yaw: number?): Part
	return add("Block", at(x, y, z) * turn(0, yaw or 0, 0), V(w, h, d), color, material)
end
local function up(x, y0, z, h, d, color, material: Enum.Material?): Part
	return add("Cylinder", at(x, y0 + h / 2, z) * UP, V(h, d, d), color, material)
end
local function egg(x, y, z, w, h, d, color, material: Enum.Material?, r: CFrame?): Part
	return add("Egg", at(x, y, z) * (r or CFrame.identity), V(w, h, d), color, material)
end

local function tree(x: number, z: number, k: number)
	up(x, 0, z, 4 * k, 1.2 * k, WOOD)
	egg(x, 6 * k, z, 6 * k, 6 * k, 6 * k, rgb(98, 176, 104))
	egg(x + 1.4 * k, 4.6 * k, z + 1.4 * k, 4 * k, 3.6 * k, 4 * k, rgb(126, 200, 116))
end

-- Земля: трава, бетон, полосы с разметкой ----------------------------------------
local lamps: { { part: Part, run: number, x: number, red: boolean } } = {}
local function ground()
	box(0, -1.6, 0, 1100, 1, 1100, GRASS, M.Grass)
	box(0, -0.5, 0, 388, 1, 388, APRON)
	for i, run in Map.runways do
		box(0, 0.03, run.z, 386, 0.06, run.d, TARMAC)
		for _, s in { -1, 1 } do
			box(0, 0.05, run.z + s * (run.d / 2 - 0.6), 386, 0.06, 0.6, LINE)
			for j = 0, 5 do -- «зебра» у ворот
				box(-run.way * 176, 0.06, run.z + s * (1.6 + j * 1.8), 14, 0.06, 1, LINE)
			end
		end
		for j = -8, 8 do
			box(j * 21 + 4, 0.06, run.z, 10, 0.06, 0.8, LINE)
		end
		for _, x in { -60, 0 } do -- стрелки, куда разбегается самолёт
			for _, s in { -1, 1 } do
				box((x + 30) * run.way, 0.07, run.z + s * 2, 7, 0.06, 1.2, YELLOW, nil, s * run.way * 0.6)
			end
		end
		for j = -12, 12 do -- огни по краям
			for _, s in { -1, 1 } do
				local x = j * 15
				up(x, 0, run.z + s * (run.d / 2 + 0.9), 0.5, 1.5, STEEL)
				table.insert(lamps, { part = egg(x, 0.7, run.z + s * (run.d / 2 + 0.9), 1.2, 1, 1.2, MINT, M.Neon), run = i, x = x, red = false })
			end
		end
	end
	for _, z in { 62, -84, -135, 180 } do -- дорожки для машин
		for j = -8, 8 do
			box(j * 21, 0.04, z, 7, 0.05, 0.7, rgb(222, 228, 238))
		end
	end
	-- Забор с флажками. У начала каждой полосы ворота ангара
	for i = -16, 16 do
		for _, s in { -1, 1 } do
			up(i * 12, 0, s * 193, 3.4, 0.8, WHITE)
			egg(i * 12, 3.6, s * 193, 1.1, 1.1, 1.1, ({ RED, YELLOW, BLUE })[i % 3 + 1])
			local z = i * 12
			local gate = false
			for _, run in Map.runways do
				gate = gate or math.abs(z - run.z) < 15
			end
			if not gate then
				up(s * 193, 0, z, 3.4, 0.8, WHITE)
				egg(s * 193, 3.6, z, 1.1, 1.1, 1.1, ({ RED, YELLOW, BLUE })[i % 3 + 1])
			end
		end
	end
	for _, s in { -1, 1 } do
		box(0, 2.2, s * 193, 386, 0.5, 0.5, BLUE)
		box(s * 193, 2.2, 0, 0.5, 0.5, 386, BLUE)
	end
	for _, run in Map.runways do
		local x = -run.way * 193
		for k = -3, 3 do -- арка-радуга над воротами
			for j, c in { RED, YELLOW, MINT } do
				local a = pi / 2 + k * 0.42
				egg(x, math.sin(a) * (15 - j * 1.6), run.z + math.cos(a) * (15 - j * 1.6), 3, 3.4, 6.8 - j * 0.6, c, nil, turn(pi / 2 - a, 0, 0))
			end
		end
	end
end

-- Ленты: тёмное полотно, жёлтые бортики, бегущие стрелки и чемоданы. ----------------
type Mark = { part: Part, go: (number) -> CFrame, shift: number }
local marks: { Mark } = {}
local cases: { { parts: { Part }, rest: { CFrame }, go: (number) -> CFrame, shift: number } } = {}
local function chevrons(long: number, go: (number) -> CFrame, step: number)
	for i = 0, math.floor(long / step) - 1 do
		for _, s in { -1, 1 } do
			local p = add("Block", at(0, -9, 0), V(0.8, 0.05, 4), rgb(255, 214, 110))
			table.insert(marks, { part = p, shift = i * step, go = function(far) return go(far) * at(0, 0, s * 1.3) * turn(0, s * -0.65, 0) end })
		end
	end
end
local function suitcase(go: (number) -> CFrame, shift: number, color: Color3)
	local parts = { add("Block", at(0, -9, 0), V(2.6, 1.5, 1.2), color), add("Block", at(0, -9, 0), V(2.7, 0.3, 1.25), WHITE), add("Block", at(0, -9, 0), V(0.9, 0.3, 0.3), INK) }
	table.insert(cases, { parts = parts, rest = { at(0, 0.9, 0), at(0, 0.9, 0), at(0, 1.8, 0) }, go = go, shift = shift })
end
local function belts()
	for i, b in Map.belts do
		box(b.x, 0.08 + i * 0.002, b.z, b.w, 0.1, b.d, BELT)
		local along = b.vx ~= 0
		local long = if along then b.w else b.d
		for _, s in { -1, 1 } do
			if along then box(b.x, 0.16, b.z + s * (b.d / 2 - 0.4), b.w, 0.16, 0.8, YELLOW) else box(b.x + s * (b.w / 2 - 0.4), 0.16, b.z, 0.8, 0.16, b.d, YELLOW) end
		end
		local yaw = if along then (if b.vx > 0 then 0 else pi) else (if b.vz > 0 then -pi / 2 else pi / 2)
		local go = function(far: number): CFrame
			return at(b.x, 0.16, b.z) * turn(0, yaw, 0) * at(far % long - long / 2, 0, 0)
		end
		chevrons(long, go, if along then 14 else 11.3)
	end
	-- Кольцо вокруг башни
	local r = Map.ring
	local mid = (r.inner + r.outer) / 2
	for _, s in { -1, 1 } do
		box(r.x, 0.09, r.z + s * mid, r.outer * 2, 0.1, r.outer - r.inner, BELT)
		box(r.x + s * mid, 0.09, r.z, r.outer - r.inner, 0.1, r.inner * 2, BELT)
		box(r.x, 0.16, r.z + s * (r.outer - 0.4), r.outer * 2, 0.16, 0.8, YELLOW)
		box(r.x + s * (r.outer - 0.4), 0.16, r.z, 0.8, 0.16, r.outer * 2 - 1.6, YELLOW)
	end
	local loop = mid * 8
	local function round(far: number, side: number): CFrame
		local k = far % loop
		local edge, rest = k // (mid * 2), k % (mid * 2) - mid
		-- север вправо, восток вниз, юг влево, запад вверх
		return at(r.x, 0.17, r.z) * turn(0, -edge * pi / 2, 0) * at(rest, 0, -mid + side)
	end
	chevrons(loop, function(far) return round(far, 0) end, 12)
	for i = 0, 5 do -- чемоданы прижаты к башне, на дорогу не вылезают
		suitcase(function(far)
			local k = far % ((r.inner + 1) * 8)
			local edge, rest = k // ((r.inner + 1) * 2), k % ((r.inner + 1) * 2) - r.inner - 1
			return at(r.x, 0.1, r.z) * turn(0, -edge * pi / 2, 0) * at(rest, 0, -r.inner - 1)
		end, i * 18.6, ({ RED, BLUE, MINT, PINK, ORANGE, YELLOW })[i + 1])
	end
end

-- Поворотные круги: полосатые диски, крутятся вместе с машиной.
local discs: { { parts: { Part }, rest: { CFrame }, x: number, z: number, spin: number } } = {}
local function turntables()
	for i, d in Map.turntables do
		up(d.x, 0.02, d.z, 0.1, d.r * 2 + 1.6, YELLOW)
		up(d.x, 0.03, d.z, 0.14, d.r * 2, if i == 1 then rgb(108, 126, 176) else rgb(96, 150, 156))
		local parts, rest = {}, {}
		local function piece(p: Part, place: CFrame)
			table.insert(parts, p)
			table.insert(rest, place)
		end
		for j = 0, 5 do
			local place = turn(0, j * pi / 3, 0) * at(0, 0.21, -d.r * 0.56)
			piece(add("Block", at(0, -9, 0), V(2.2, 0.05, d.r * 0.72), if j % 2 == 0 then WHITE else rgb(255, 214, 110)), place)
		end
		for j = 0, 2 do -- стрелки по краю: куда крутит
			for k = 0, 1 do
				local a = j * pi * 2 / 3 + pi / 6
				local place = turn(0, a, 0) * at(0, 0.22, -d.r * 0.8) * turn(0, (if d.spin > 0 then pi else 0), 0) * at(0, 0, (k * 2 - 1) * 0.9) * turn(0, (k * 2 - 1) * 0.65, 0)
				piece(add("Block", at(0, -9, 0), V(2.8, 0.05, 0.8), ORANGE), place)
			end
		end
		piece(up(d.x, 0.1, d.z, 0.14, 4, ORANGE), at(0, 0.2, 0) * UP)
		discs[i] = { parts = parts, rest = rest, x = d.x, z = d.z, spin = d.spin }
	end
end

-- Башня: огромный скворечник с птичьим лицом, видно отовсюду --------------------------
local beacon: { Part } = {}
local function tower()
	local x, z = 0, -10
	up(x, 0, z, 3, 25, rgb(236, 240, 248))
	up(x, 3, z, 1, 25.6, BLUE)
	up(x, 4, z, 15, 12, WHITE)
	for i = 0, 2 do
		up(x, 6 + i * 4.4, z, 1.4, 12.3, if i % 2 == 0 then RED else YELLOW)
	end
	up(x, 19, z, 1.4, 21, BLUE)
	up(x, 20.4, z, 6, 18, GLASS, M.Glass)
	for i = 0, 11 do
		local a = i * pi / 6
		box(x + math.cos(a) * 9, 23.4, z + math.sin(a) * 9, 0.7, 6, 0.7, WHITE)
	end
	up(x, 26.4, z, 1.4, 22, RED)
	egg(x, 28, z, 20, 9, 20, RED)
	-- Лицо смотрит на игрока: глаза на стекле, клюв
	for _, s in { -1, 1 } do
		egg(x + s * 3.8, 23.8, z + 8.6, 5, 5.6, 2, WHITE)
		egg(x + s * 3.5, 23.6, z + 9.5, 2.7, 3.4, 1, INK)
		egg(x + s * 3.1, 24.6, z + 10, 1, 1, 0.5, WHITE, M.Neon)
		add("Egg", at(x + s * 12.5, 21, z) * turn(0, 0, s * -0.5), V(8, 2, 9), YELLOW) -- крылья-балконы
	end
	add("Egg", at(x, 21.4, z + 11) * turn(0.2, 0, 0), V(4, 2.4, 6), ORANGE)
	up(x, 31.5, z, 5, 0.7, STEEL)
	for i = 1, 2 do
		beacon[i] = egg(x, 37, z, 3 - i * 0.6, 3 - i * 0.6, 3 - i * 0.6, if i == 1 then RED else YELLOW, M.Neon)
	end
	beacon[2].Size = V(9, 0.7, 1.4)
end

-- Дома по порядку стен, фасады к камере (+Z) -----------------------------------------
local function wallOf(i: number)
	local w = Map.walls[5 + i]
	return w.x, w.z, w.w, w.d
end
-- Стена, крыша, окна и дверь: дальше у каждого дома на крыше своё.
local function house(i: number, h: number, wall: Color3, roof: Color3, lit: Color3?): (number, number, number, number)
	local x, z, w, d = wallOf(i)
	box(x, h / 2, z, w, h, d, wall)
	box(x, h + 0.4, z, w + 1, 0.8, d + 1, roof)
	box(x, 0.5, z, w + 0.6, 1, d + 0.6, roof:Lerp(Color3.new(), 0.15))
	local n = w // 9
	for k = 0, n - 1 do
		box(x + (k - (n - 1) / 2) * 9, h * 0.55, z + d / 2 + 0.1, 5.4, h * 0.42, 0.3, lit or GLASS, M.Neon)
	end
	return x, z, w, d
end
local function plane(x, y, z, k, yaw, body: Color3, wing: Color3) -- маленький самолёт-птичка на стоянке
	local base = at(x, y, z) * turn(0, yaw, 0)
	add("Egg", base, V(4.4, 4.2, 12) * k, body)
	add("Egg", base * at(0, 0.2 * k, 1 * k), V(17, 0.8, 4) * k, wing)
	add("Egg", base * at(0, 0.4 * k, 5.4 * k), V(7, 0.6, 2) * k, wing)
	add("Egg", base * at(0, 2 * k, 5.6 * k), V(0.7, 3.4, 2.4) * k, wing)
	add("Egg", base * at(0, -0.2 * k, -6.4 * k), V(1.8, 1.4, 2.6) * k, ORANGE)
	for _, s in { -1, 1 } do
		add("Egg", base * at(s * 1.3 * k, 1 * k, -4.6 * k), V(1.4, 1.6, 0.9) * k, WHITE)
		add("Egg", base * at(s * 1.3 * k, 1 * k, -5 * k), V(0.8, 1, 0.5) * k, INK)
	end
end
local function houses()
	-- Ангар: круглая крыша, изнутри выглядывает самолёт
	local x, z, w, d = house(1, 6, rgb(226, 234, 246), BLUE)
	add("Cylinder", at(x, 6.4, z), V(w - 2, 24, 24), rgb(120, 186, 240))
	for i = -2, 2 do add("Cylinder", at(x + i * 10, 6.4, z), V(1, 24.8, 24.8), WHITE) end
	box(x, 3.2, z + d / 2 + 0.2, 26, 6.2, 0.4, INK)
	plane(x, 3.6, z + d / 2 - 3, 0.62, pi, YELLOW, RED)
	-- Мастерская Киви: гаечный ключ и шестерёнки
	x, z, w, d = house(2, 7, rgb(255, 224, 176), ORANGE)
	add("Block", at(x, 11, z) * turn(0, 0, 0.5), V(20, 2.4, 2.4), STEEL, M.Metal)
	for _, s in { -1, 1 } do
		for i = 0, 5 do
			local a = i * pi / 3
			egg(x + s * 15 + math.cos(a) * 3.6, 11 + math.sin(a) * 3.6, z, 2.6, 2.6, 2.4, if s < 0 then YELLOW else MINT)
		end
		add("Cylinder", at(x + s * 15, 11, z) * turn(0, pi / 2, 0), V(2, 7, 7), if s < 0 then YELLOW else MINT)
	end
	-- Гостиница: ряд скворечников
	x, z, w, d = house(3, 5, rgb(255, 214, 220), PINK, YELLOW)
	for i = -1, 1 do
		local c = ({ RED, MINT, BLUE })[i + 2]
		box(x + i * 15, 9.6, z, 9, 8, 10, WHITE)
		for _, s in { -1, 1 } do add("Block", at(x + i * 15 + s * 2.9, 15, z) * turn(0, 0, s * -0.7), V(8, 1.2, 12), c) end
		add("Cylinder", at(x + i * 15, 10.4, z + 5.1) * turn(0, pi / 2, 0), V(0.4, 4.4, 4.4), INK)
		add("Cylinder", at(x + i * 15, 7.4, z + 6.2) * turn(0, pi / 2, 0), V(2.6, 0.7, 0.7), WOOD)
	end
	-- Кафе «Зёрнышко»: чашка с паром и бублик
	x, z, w, d = house(4, 5.4, rgb(255, 240, 214), MINT)
	up(x - 9, 6, z, 7, 11, WHITE)
	up(x - 9, 12.6, z, 0.6, 9.6, rgb(130, 84, 56))
	for i = 0, 4 do egg(x - 2.6, 9.4 + math.cos(i * pi / 4) * 2.6, z, 1.6, 1.6, 1.6, WHITE) end
	for i = 0, 11 do egg(x + 11 + math.cos(i * pi / 6) * 4.4, 10.6 + math.sin(i * pi / 6) * 4.4, z, 3.6, 3.6, 3.6, if i % 2 == 0 then rgb(222, 160, 92) else rgb(236, 178, 108)) end
	for i = -2, 2 do add("Block", at(x + i * 9, 4.6, z + d / 2 + 1.2) * turn(0.4, 0, 0), V(9, 0.4, 3.4), if i % 2 == 0 then RED else WHITE) end
	-- Багаж: гора чемоданов
	x, z, w, d = house(5, 5, rgb(214, 226, 240), RED)
	for i, p in { { -16, 0, 10, 7 }, { -5, -2, 11, 9 }, { 7, 1, 10, 6 }, { 18, -1, 9, 8 }, { -10, 0, 8, 5, 8 }, { 1, 0, 9, 5, 9 }, { 12, 0, 8, 5, 6.6 } } do
		local y = 5.8 + (p[5] or 0) + p[4] / 2
		local c = ({ BLUE, YELLOW, PINK, MINT, RED, ORANGE })[i % 6 + 1]
		box(x + p[1], y, z + p[2], p[3], p[4], 7, c)
		box(x + p[1], y, z + p[2], p[3] + 0.2, 0.9, 7.2, WHITE)
		box(x + p[1], y + p[4] / 2 + 0.5, z + p[2], 3, 0.8, 0.8, INK)
	end
	-- Зал ожидания: большие часы и ряд кресел
	x, z, w, d = house(6, 7, rgb(236, 240, 250), BLUE)
	add("Cylinder", at(x, 13, z + 2) * turn(0, pi / 2, 0), V(2, 12, 12), YELLOW)
	add("Cylinder", at(x, 13, z + 3.1) * turn(0, pi / 2, 0), V(0.4, 10, 10), WHITE)
	add("Block", at(x, 14.8, z + 3.5), V(0.8, 4, 0.3), INK)
	add("Block", at(x + 1.4, 13, z + 3.5), V(3, 0.8, 0.3), INK)
	for i = -2, 2 do if i ~= 0 then egg(x + i * 10, 9.2, z + 2, 6, 4, 6, if i % 2 == 0 then RED else MINT) end end
	-- Магазин: подарки и воздушный змей
	x, z, w, d = house(7, 6, rgb(255, 232, 196), YELLOW, PINK)
	for i, c in { RED, BLUE, MINT } do
		local gx, s = x - 27 + i * 11, 8 - i % 2 * 2
		box(gx, 6.8 + s / 2, z, s, s, s, c)
		box(gx, 6.8 + s / 2, z, 1.2, s + 0.2, s + 0.2, WHITE)
		for _, k in { -1, 1 } do egg(gx + k * 1.4, 7.6 + s, z, 2.8, 1.6, 1.4, WHITE) end
	end
	add("Block", at(x + 17, 15, z) * turn(0, 0, pi / 4), V(8, 8, 0.5), PINK)
	add("Block", at(x + 17, 15, z + 0.3) * turn(0, 0, pi / 4), V(4, 4, 0.5), YELLOW)
	for i = 1, 3 do egg(x + 17 - i * 1.4, 10 - i * 0.9, z, 1.4, 0.9, 0.6, if i % 2 == 0 then BLUE else RED) end
	-- Пожарные: красные ворота, машина с лестницей на крыше
	x, z, w, d = house(8, 6, rgb(250, 214, 204), RED, WHITE)
	box(x, 9.4, z, 20, 4.4, 8, RED)
	box(x + 12, 9, z, 6, 5.4, 8, RED)
	box(x + 13, 10.4, z + 4.1, 3.4, 2, 0.2, GLASS)
	add("Block", at(x - 2, 13.4, z) * turn(0, 0, 0.16), V(24, 0.6, 3), YELLOW)
	for _, k in { -7, 2, 11 } do add("Cylinder", at(x + k, 7.6, z + 4) * turn(0, pi / 2, 0), V(1.2, 3.6, 3.6), INK) end
	egg(x + 12, 12.4, z, 2, 1.4, 2, BLUE, M.Neon)
	-- Парковка: разноцветные машинки на крыше
	x, z, w, d = house(9, 4.4, rgb(206, 216, 232), rgb(110, 130, 170))
	for i = -2, 2 do
		local c = ({ RED, YELLOW, MINT, BLUE, PINK })[i + 3]
		box(x + i * 11, 6.6, z, 6, 2.2, 11, c)
		egg(x + i * 11, 8.2, z + 0.6, 5.2, 3.6, 7, c)
		egg(x + i * 11, 8.3, z + 2.4, 4.4, 2.4, 4.6, GLASS)
	end
	-- Главный вход: огромные крылья и звезда
	x, z, w, d = house(10, 8, WHITE, BLUE, rgb(255, 232, 160))
	for _, s in { -1, 1 } do
		for i = 0, 4 do
			add("Egg", at(x + s * (6 + i * 4.4), 12 + i * 1.5, z + 2) * turn(0, 0, s * (0.2 + i * 0.14)), V(13 - i, 3.6, 3), if i % 2 == 0 then YELLOW else ORANGE)
		end
	end
	for i = 0, 4 do add("Egg", at(x, 14, z + 3) * turn(0, 0, i * pi * 2 / 5) * at(0, 2.6, 0), V(2.8, 6, 2), RED) end
	-- Автобусы: длинный двухэтажный
	x, z, w, d = house(11, 4.6, rgb(222, 240, 226), MINT)
	box(x, 9.4, z, 38, 8, 10, YELLOW)
	box(x, 9.2, z, 38.2, 0.8, 10.2, WHITE)
	for i = -3, 3 do
		box(x + i * 5, 11.4, z + 5.1, 3.6, 2.4, 0.2, GLASS)
		box(x + i * 5, 7.6, z + 5.1, 3.6, 2, 0.2, GLASS)
	end
	-- Топливо: три бочки-ягоды
	x, z, w, d = house(12, 4.4, rgb(228, 232, 240), rgb(130, 146, 184))
	for i = -1, 1 do
		local c = ({ RED, BLUE, rgb(176, 120, 220) })[i + 2]
		up(x + i * 18, 5, z, 9, 14, WHITE)
		up(x + i * 18, 8, z, 3, 14.3, c)
		egg(x + i * 18, 14, z, 13.6, 5, 13.6, c)
		egg(x + i * 18 + 1.6, 16.8, z, 5, 1.2, 2.6, rgb(98, 176, 104))
	end
	-- Школа полётов: гнездо с птенцами в очках
	x, z, w, d = house(13, 6, rgb(255, 236, 190), rgb(120, 180, 120))
	for i = 0, 15 do
		local a = i * pi / 8
		add("Egg", at(x + math.cos(a) * 12, 8, z + math.sin(a) * 8) * turn(0, -a + 0.3, 0.2), V(2.4, 3, 7), if i % 2 == 0 then WOOD else rgb(204, 156, 104))
	end
	for i = -1, 1 do
		egg(x + i * 6.6, 11, z, 6, 7, 6, ({ YELLOW, rgb(255, 230, 150), ORANGE })[i + 2])
		egg(x + i * 6.6, 11.2, z + 3.2, 1.6, 1.2, 2, RED)
		for _, s in { -1, 1 } do
			egg(x + i * 6.6 + s * 1.3, 12.6, z + 2.4, 1.8, 1.8, 1, WHITE)
			egg(x + i * 6.6 + s * 1.3, 12.6, z + 2.9, 0.9, 1.1, 0.5, INK)
		end
	end
	-- Музей: старинный самолёт-этажерка
	x, z, w, d = house(14, 6.4, rgb(240, 222, 204), rgb(170, 110, 90))
	add("Egg", at(x, 11, z), V(22, 5, 5), rgb(190, 130, 84))
	for _, y in { 9.6, 14.6 } do box(x + 4, y, z, 5, 0.6, 24, if y < 10 then RED else YELLOW) end
	for _, s in { -1, 1 } do up(x + 4, 9.6, z + s * 9, 5, 0.5, WOOD) end
	box(x - 10, 12.6, z, 3, 4, 0.5, RED)
	box(x + 11.4, 11, z, 0.4, 9, 1.2, WOOD)
	-- Радар: тарелка-подсолнух
	x, z, w, d = house(15, 5.4, rgb(226, 232, 248), rgb(120, 110, 190))
	up(x, 6, z, 7, 3, STEEL)
	for i = 0, 11 do
		add("Egg", at(x, 16, z) * turn(-0.5, 0, 0) * turn(0, 0, i * pi / 6) * at(0, 7, 0), V(3.6, 6, 1.4), YELLOW)
	end
	add("Egg", at(x, 16, z) * turn(-0.5, 0, 0), V(11, 11, 3), rgb(150, 98, 62))
	add("Egg", at(x, 16, z) * turn(-0.5, 0, 0) * at(0, 0, 2.6), V(2, 2, 5), ORANGE)
	-- Склад посылок
	x, z, w, d = house(16, 5, rgb(232, 214, 190), WOOD)
	for i = -3, 3 do
		local s = 6 + i % 2 * 2
		box(x + i * 9, 5.8 + s / 2, z, 7, s, 8, rgb(222, 174, 116))
		box(x + i * 9, 5.8 + s / 2, z, 1.4, s + 0.2, 8.2, ({ RED, BLUE, MINT })[i % 3 + 1])
	end
	-- Сад на крыше
	x, z, w, d = house(17, 5, rgb(224, 244, 224), rgb(108, 180, 112))
	for i = -2, 2 do
		egg(x + i * 11, 8.4, z, 8, 6, 9, if i % 2 == 0 then rgb(98, 176, 104) else rgb(126, 200, 116))
		for k = 0, 2 do egg(x + i * 11 + (k - 1) * 2.4, 11, z + 2 + k % 2, 1.6, 1.6, 1.6, ({ PINK, YELLOW, RED })[(i + k) % 3 + 1]) end
	end
	-- Воздушные шары
	x, z, w, d = house(18, 5, rgb(214, 238, 250), rgb(110, 170, 226))
	for i = -1, 1 do
		local c, y = ({ RED, YELLOW, MINT })[i + 2], 17 + math.abs(i) * -2
		egg(x + i * 21, y, z, 13, 15, 13, c)
		egg(x + i * 21, y, z, 5, 15.2, 13.3, WHITE)
		box(x + i * 21, 7.6, z, 4.4, 3.4, 4.4, WOOD)
		for _, s in { -1, 1 } do box(x + i * 21 + s * 2, 9.6, z, 0.3, 3, 0.3, WOOD) end
	end
end

local function details()
	for i = 1, 40 do -- деревья за забором
		local a = i / 40 * pi * 2
		local x, z = math.cos(a), math.sin(a)
		local k = (206 + i % 3 * 7) / math.max(math.abs(x), math.abs(z))
		local free = true
		for _, run in Map.runways do free = free and math.abs(z * k - run.z) > 24 end
		if free then tree(x * k, z * k, 1.3 + i % 4 * 0.25) end
	end
	for i, p in { { -205, -120 }, { 205, 96 }, { -205, 100 }, { 205, -120 } } do -- полосатые «колдуны»: показывают ветер
		up(p[1], 0, p[2], 14, 0.8, WHITE)
		for j = 0, 4 do
			add("Cylinder", at(p[1] + 1.6 + j * 2, 13.4 - j * 0.3, p[2]), V(2.1, 3.4 - j * 0.4, 3.4 - j * 0.4), if j % 2 == 0 then ORANGE else WHITE)
		end
	end
	for i, p in { { -330, -330, 90 }, { 300, -350, 120 }, { 360, 40, 80 }, { -360, 120, 100 } } do -- холмы
		egg(p[1], -4, p[2], p[3] * 1.6, 40, p[3], if i % 2 == 0 then rgb(112, 180, 112) else rgb(128, 192, 120))
	end
end

-- Большие самолёты-птицы: гусь и пеликан. Лицо доброе, шарф развевается. ------------------
type Flyer = { parts: { Part }, rest: { CFrame }, wings: { number }, up: boolean }
local flyers: { Flyer } = {}
local function flyer(i: number, body: Color3, wing: Color3, scarf: Color3)
	local f: Flyer = { parts = {}, rest = {}, wings = {}, up = false }
	local function p(shape: string, place: CFrame, size: Vector3, color: Color3, side: number?, material: Enum.Material?)
		table.insert(f.parts, add(shape, at(0, -60, 0), size, color, material))
		table.insert(f.rest, place)
		f.wings[#f.parts] = side or 0
	end
	-- Смотрит в сторону +X
	p("Egg", at(0, 5, 0), V(27, 8.4, 9), body)
	p("Egg", at(1, 3.8, 0), V(23, 6.6, 8), WHITE)
	p("Egg", at(11, 7, 0), V(8.4, 8, 8), body)
	p("Egg", at(16.4, 6, 0), V(6, 2.2, 3.6), ORANGE)
	p("Cylinder", at(7.4, 5.6, 0), V(1.8, 8.8, 8.8), scarf)
	p("Egg", at(3.6, 9, -3) * turn(0, 0.3, -0.2), V(8, 1, 2), scarf)
	p("Egg", at(-12.6, 8.6, 0) * turn(0, 0, 0.5), V(3, 7.6, 1), wing)
	p("Egg", at(-13, 6, 0), V(4.4, 0.9, 11), wing)
	for k = -2, 2 do p("Egg", at(k * 3.2 - 1, 6.4, 4.2), V(1.8, 1.8, 0.8), GLASS, nil, M.Neon) end
	for _, s in { -1, 1 } do
		p("Egg", at(13.6, 8.4, s * 2.3), V(2.4, 3.2, 2.4), WHITE)
		p("Egg", at(14.5, 8.4, s * 2.5), V(1.1, 1.9, 1.5), INK)
		p("Egg", at(-1, 6, s * 11), V(8, 1.2, 17), wing, s)
		p("Egg", at(-2.4, 6.3, s * 17), V(5, 1, 9), scarf, s)
		p("Cylinder", at(1.4, 4.6, s * 9), V(6, 2.8, 2.8), YELLOW, s)
		p("Egg", at(4.6, 4.6, s * 9), V(1, 5.6, 0.8), INK, s)
		p("Cylinder", at(-2, 1, s * 2.6) * turn(0, pi / 2, 0), V(1, 2, 2), INK)
	end
	flyers[i] = f
end

-- Кадр: ленты, круги, огни, самолёты. Далёкое не двигаем: телефону легче.
local clock = 0
local built, ready, moving = false, false, nil
local placed = false -- все ли уже встали на свои места: в первый кадр расставляем и дальние
local function step(dt: number)
	if not ready then
		return
	end
	clock += dt
	local t = Level.clock or 0
	local cam = workspace.CurrentCamera.CFrame
	local look = cam.LookVector
	local far = if look.Y < -0.1 then cam.Position - look * (cam.Position.Y / look.Y) else cam.Position
	local reach = 70 + cam.Position.Y * 0.8
	local function near(p: Vector3): boolean
		return not placed or math.abs(p.X - far.X) < reach and math.abs(p.Z - far.Z) < reach
	end
	local run = t * Map.ring.speed
	for _, m in marks do
		local place = m.go(run + m.shift)
		if near(place.Position) then
			m.part.CFrame = place
		end
	end
	for _, c in cases do
		local place = c.go(run + c.shift)
		if near(place.Position) then
			for j, p in c.parts do
				p.CFrame = place * c.rest[j]
			end
		end
	end
	for _, d in discs do
		if near(V(d.x, 0, d.z)) then
			local base = at(d.x, 0, d.z) * turn(0, t * d.spin, 0)
			for j, p in d.parts do
				p.CFrame = base * d.rest[j]
			end
		end
	end
	for _, l in lamps do
		local red = Map.warning(l.run, l.x, t)
		if red ~= l.red then
			l.red = red
			l.part.Color = if red then rgb(255, 70, 60) else MINT
			l.part.Size = if red then V(2, 1.8, 2) else V(1.2, 1, 1.2)
		end
	end
	for i, f in flyers do
		local x, y = Map.plane(i, t)
		local run2 = Map.runways[i]
		if x and y < 130 then
			f.up = true
			local tilt = math.clamp(y * 0.02, 0, 0.35)
			local base = at(x, y, run2.z) * turn(0, if run2.way > 0 then 0 else pi, 0) * turn(0, 0, tilt)
			local flap = math.sin(clock * (if y > 0.5 then 7 else 11)) * (if y > 0.5 then 0.3 else 0.1)
			for j, p in f.parts do
				local s = f.wings[j]
				p.CFrame = if s == 0 then base * f.rest[j] else base * at(0, 6, s * 3) * turn(-s * flap, 0, 0) * at(0, -6, -s * 3) * f.rest[j]
			end
		elseif f.up then
			f.up = false
			for _, p in f.parts do
				p.CFrame = at(0, -60, 0)
			end
		end
	end
	placed = true
	beacon[2].CFrame = at(0, 37, -10) * turn(0, clock * 2, 0)
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local function refresh()
	local here = Level.id == "airport"
	field.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(function()
			ground()
			belts()
			turntables()
			tower()
			flyer(1, rgb(120, 190, 240), BLUE, RED)
			flyer(2, rgb(255, 196, 120), ORANGE, MINT)
			houses()
			details()
			ready = true
		end)
	end
	if here and not moving then
		moving = RunService.RenderStepped:Connect(step)
	elseif not here and moving then
		(moving :: any):Disconnect()
		moving = nil
	end
end

-- Коробки стен и старый пол не видны: вместо них дома и бетон.
local function hide(child: Instance)
	if Level.id == "airport" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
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
