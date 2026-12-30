-- Вид карты «Остров Вулкан»: песок, джунгли, вулкан, лавовые реки с бродами, мосты и гейзеры. Всё из простых деталей.
-- Только внешний вид: стены, лава и гейзеры в src/shared/Volcano.luau, поэтому картинка и езда совпадают.
-- Работает, только когда выбрана карта "volcano". Карта меняется на ходу: Main ставит миру атрибут Level.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Map = require(Shared:WaitForChild("Volcano"))
local Level = require(Shared:WaitForChild("Level")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local M = Enum.Material
local rgb, V, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local UP = turn(0, 0, pi / 2)
local SAND, GRASS, PATH, ROCK = rgb(232, 206, 150), rgb(98, 166, 92), rgb(196, 160, 116), rgb(92, 80, 92)
local BASALT, LAVA, GLOW = rgb(64, 56, 70), rgb(255, 104, 34), rgb(255, 188, 70)
local WOOD, STRAW, LEAF, WHITE = rgb(154, 104, 68), rgb(232, 190, 104), rgb(70, 150, 84), rgb(255, 250, 238)
local RED, TEAL, YELLOW, PINK, VIOLET = rgb(226, 80, 70), rgb(56, 172, 168), rgb(255, 206, 84), rgb(255, 130, 170), rgb(142, 104, 196)
local random = Random.new(6)

-- Тёплый закат в тропиках.
MapLight.add("volcano", {
	ClockTime = 17.3,
	Brightness = 2.4,
	Ambient = rgb(158, 138, 140),
	OutdoorAmbient = rgb(168, 146, 144),
})

local island = Instance.new("Folder")
island.Name = "Volcano"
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
	p.Parent = island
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
local function palm(x: number, z: number, h: number, lean: number)
	for i = 0, 3 do
		up(x + lean * i * i * 0.18, i * h / 4, z, h / 4 + 0.3, 1.5 - i * 0.2, if i % 2 == 0 then WOOD else rgb(172, 122, 82))
	end
	local tx = x + lean * 1.9
	for i = 0, 6 do
		local a = i * pi * 2 / 7
		add("Egg", at(tx, h, z) * turn(0, a, 0) * turn(-0.35, 0, 0) * at(0, 0.2, -3.2), V(1.8, 0.4, 7), if i % 2 == 0 then LEAF else rgb(98, 178, 92))
	end
	for i = -1, 1 do
		egg(tx + i * 0.7, h - 0.6, z + 0.6, 1, 1, 1, rgb(120, 78, 52))
	end
end
local function bush(x: number, z: number, k: number, flower: Color3?)
	egg(x, 1 * k, z, 3.6 * k, 2.6 * k, 3.2 * k, LEAF)
	egg(x + 1.1 * k, 0.7 * k, z + 0.5 * k, 2.6 * k, 2 * k, 2.4 * k, rgb(98, 178, 92))
	if flower then
		for i = 0, 2 do
			egg(x + math.cos(i * 2.1) * k, 2 * k, z + math.sin(i * 2.1) * k + 0.3, 0.8, 0.5, 0.8, flower)
		end
	end
end

-- Земля -------------------------------------------------------------------------
local function ground()
	box(0, -1.6, 0, 900, 1, 900, rgb(52, 158, 184)) -- море
	add("Cylinder", at(0, -1.1, 0) * UP, V(0.6, 452, 452), rgb(120, 214, 214)) -- мелководье
	-- Остров четвертями: между ними лежат лавовые реки
	for _, s in { -1, 1 } do
		box(0, -0.5, -86, 312, 1, 134, SAND, M.Sand)
		box(s * 82.5, -0.5, 77.5, 147, 1, 157, SAND, M.Sand)
		box(s * 82.5, 0.02, 74, 122, 0.06, 122, GRASS, M.Grass)
	end
	box(0, 0.02, -84, 272, 0.06, 104, GRASS, M.Grass)
	-- Дорожки
	local function road(x, z, w, d, i)
		box(x, 0.05 + i * 0.006, z, w, 0.06, d, PATH, M.Sand)
	end
	for i, s in { -1, 1 } do
		road(s * 137, 0, 13, 296, i)
		road(0, s * 137, 296, 13, i + 2)
		road(s * 80, 73, 126, 11, i + 4)
		road(s * 24, 78, 11, 130, i + 6)
		road(s * 54, 12, 16, 26, i + 8)
		road(s * 54, -52, 16, 66, i + 10)
		road(s * 68, 104, 9, 62, i + 12)
	end
	road(0, -78, 262, 11, 15)
	road(0, -46, 118, 12, 16)
	for i = -12, 12 do -- белая пена прибоя и ограда из бамбука
		for _, s in { -1, 1 } do
			egg(i * 13, -0.8, s * 160, 16, 1, 7, WHITE)
			egg(s * 160, -0.8, i * 13, 7, 1, 16, WHITE)
			if math.abs(i) < 12 and not (s == 1 and i == 0) then
				up(i * 13, 0, s * 152, 3.4, 1.2, STRAW)
				egg(i * 13, 3.5, s * 152, 1.5, 0.8, 1.5, RED)
			end
			if math.abs(i) < 12 and i ~= -1 then
				up(s * 152, 0, i * 13, 3.4, 1.2, STRAW)
				egg(s * 152, 3.5, i * 13, 1.5, 0.8, 1.5, RED)
			end
		end
	end
	for _, s in { -1, 1 } do
		box(0, 2.2, s * 152, 304, 0.5, 0.5, rgb(206, 160, 84))
		box(s * 152, 2.2, 0, 0.5, 0.5, 304, rgb(206, 160, 84))
	end
end

-- Реки: дно, лава, берега из базальта. Броды и мосты ----------------------------------
type Ford = { lava: Part, base: CFrame, marks: { Part }, lit: boolean }
local fords: { Ford } = {}
local function rivers()
	box(0, -1.2, 84, 18, 0.6, 144, BASALT, M.Basalt)
	box(0, -1.25, -10, 308, 0.6, 18, BASALT, M.Basalt)
	for i, w in Map.walls do
		if i >= 6 and i <= 14 then
			local along = w.w > 18 or w.z == -10 -- река течёт вдоль X
			box(w.x, 0.1, w.z, w.w, 0.6, w.d, LAVA, M.Neon)
			-- Светлые струи и тёмные корочки на лаве
			local long = if along then w.w else w.d
			for j = 1, math.floor(long / 7) do
				local a = -long / 2 + j * 7 - 2
				local b = random:NextNumber(-5, 5)
				local x, z = w.x + (if along then a else b), w.z + (if along then b else a)
				egg(x, 0.42, z, if along then 5 else 1.4, 0.16, if along then 1.4 else 5, GLOW, M.Neon)
				egg(x + 2, 0.44, z + 2, 2.6, 0.3, 2.2, BASALT)
			end
			for _, s in { -1, 1 } do -- берег
				for j = 0, math.floor(long / 4) do
					local a = -long / 2 + 1 + j * 4
					local r = 1.6 + (j * 7 % 3) * 0.35
					if a < long / 2 then
						egg(w.x + (if along then a else s * (w.w / 2 - 0.6)), 0.5, w.z + (if along then s * (w.d / 2 - 0.6) else a), r * 1.5, r, r * 1.5, if j % 3 == 0 then ROCK else BASALT)
					end
				end
			end
		end
	end
	-- Броды: плоские камни на дне, лава поднимается между ними и накрывает их
	for i, f in Map.fords do
		box(f.x, -0.25, f.z, f.w, 0.5, f.d, rgb(112, 98, 104), M.Slate)
		for a = -1, 1 do
			for b = -1, 1 do
				local r = 4.6 + (a + b) % 2 * 0.8
				egg(f.x + a * f.w * 0.31, 0.02, f.z + b * f.d * 0.31, r, 0.3, r * 0.9, rgb(146, 130, 132), M.Slate)
			end
		end
		local base = at(f.x, 0.1, f.z)
		local lava = add("Block", base * at(0, -1.2, 0), V(f.w - 0.2, 0.62, f.d - 0.2), LAVA, M.Neon)
		local marks = {}
		for _, s in { -1, 1 } do
			for k = -2, 2 do -- камни-огни вдоль берега
				local x, z = f.x, f.z
				if f.push == "x" then x, z = f.x + s * (f.w / 2 + 1.3), f.z + k * f.d * 0.24 else x, z = f.x + k * f.w * 0.24, f.z + s * (f.d / 2 + 1.3) end
				table.insert(marks, egg(x, 0.2, z, 1.6, 0.5, 1.6, rgb(120, 92, 84)))
			end
			for k = -1, 1, 2 do -- факелы по углам
				local x = if f.push == "x" then f.x + s * (f.w / 2 + 1.2) else f.x + k * (f.w / 2 + 0.8)
				local z = if f.push == "x" then f.z + k * (f.d / 2 + 0.8) else f.z + s * (f.d / 2 + 1.2)
				up(x, 0, z, 4, 0.8, WOOD)
				table.insert(marks, egg(x, 4.8, z, 1.5, 2, 1.5, rgb(120, 92, 84)))
			end
		end
		fords[i] = { lava = lava, base = base, marks = marks, lit = false }
	end
	-- Каменные мосты: плиты и перила
	for _, b in { { 0, 120, true }, { -120, -10, false }, { 120, -10, false } } do
		local x, z, acrossX = b[1] :: number, b[2] :: number, b[3]
		for i = -4, 4 do
			local c = if i % 2 == 0 then rgb(186, 170, 160) else rgb(166, 150, 144)
			if acrossX then
				box(x + i * 2.2, 0.12, z, 2.1, 0.3, 20, c, M.Slate)
			else
				box(x, 0.12, z + i * 2.2, 20, 0.3, 2.1, c, M.Slate)
			end
		end
		for _, s in { -1, 1 } do
			for i = -2, 2 do
				local px, pz = if acrossX then x + i * 4.6 else x + s * 10.4, if acrossX then z + s * 10.4 else z + i * 4.6
				up(px, 0, pz, 2, 1.7, ROCK, M.Slate)
				if i % 2 == 0 then
					egg(px, 2.5, pz, 1.2, 1.2, 1.2, YELLOW, M.Neon)
				end
			end
		end
	end
end

-- Вулкан: ступенчатая гора, кратер с лавой, потёки, сонное лицо ----------------------------
local plume: { Part } = {}
local function mountain()
	local z0 = -10
	for i = 0, 7 do
		local d = 44 - i * 4
		up(0, i * 4, z0, 4.2, d, ({ rgb(106, 88, 92), rgb(92, 76, 84), rgb(116, 94, 92) })[i % 3 + 1], M.Slate)
	end
	for i = 0, 17 do -- валуны у подножия, в пределах стены
		local a = i * pi / 9
		local k = 20 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		egg(math.cos(a) * k, 1.2, z0 + math.sin(a) * k, 5, 4 + i % 3, 5, if i % 2 == 0 then ROCK else rgb(112, 96, 100), M.Slate)
	end
	up(0, 32, z0, 1.2, 17, BASALT)
	up(0, 32.6, z0, 0.9, 13.6, LAVA, M.Neon)
	up(0, 33.2, z0, 0.5, 8, GLOW, M.Neon)
	for i, a in { 0.35, 1.3, 2.75, 3.9, 5.3 } do -- потёки по склону
		for j = 0, 6 - i % 3 do
			local r = (44 - (7 - j) * 4) / 2 + 0.1
			egg(math.cos(a) * r, 30 - j * 4, z0 + math.sin(a) * r, 3.4 - j * 0.2, 5.2, 3.4 - j * 0.2, if j % 2 == 0 then LAVA else rgb(255, 136, 48), M.Neon)
		end
	end
	for _, s in { -1, 1 } do -- добрый великан спит: брови, закрытые глаза, улыбка
		add("Egg", at(s * 5.4, 15.6, z0 + 14.4) * turn(0, s * 0.35, s * -0.12), V(4.6, 1, 1.4), rgb(48, 40, 52))
		add("Egg", at(s * 5.6, 18.6, z0 + 12.9) * turn(0, s * 0.35, s * 0.22), V(5.4, 1.3, 1.8), rgb(128, 106, 104))
		egg(s * 9.4, 11.4, z0 + 15, 4, 2.2, 1.6, rgb(255, 150, 120))
		egg(s * 1.8, 10.8, z0 + 17.4, 3, 0.9, 1.2, rgb(48, 40, 52), nil, turn(0, 0, s * 0.35))
	end
	egg(0, 13.6, z0 + 16.8, 3.6, 3, 3, rgb(128, 106, 104))
	for i = 1, 5 do -- дымок
		plume[i] = egg(0, 36, z0, 6, 5, 6, rgb(232, 220, 226), nil)
		plume[i].Transparency, plume[i].CastShadow = 0.35, false
	end
end

-- Дома по порядку стен. Вывески и фасады смотрят на камеру (к +Z) ----------------------
local function wallOf(i: number)
	local w = Map.walls[14 + i]
	return w.x, w.z, w.w, w.d
end
local function straw(x, y, z, w, d, color: Color3?) -- соломенная крыша ступеньками
	for i = 0, 3 do
		box(x, y + i * 1.1, z, w + 1.6 - i * w * 0.2, 1.2, d + 1.6 - i * d * 0.2, if i % 2 == 0 then (color or STRAW) else (color or STRAW):Lerp(Color3.new(), 0.12))
	end
end
local function posts(x, z, w, d, h, n)
	for i = 0, n do
		up(x - w / 2 + 1 + i * (w - 2) / n, 0, z + d / 2 - 0.8, h, 0.9, WOOD)
	end
end
local function houses()
	-- Обсерватория профессора: купол и телескоп
	local x, z, w, d = wallOf(1)
	box(x, 2.6, z, w, 5.2, d, rgb(236, 222, 200))
	box(x, 5.4, z, w + 0.8, 0.6, d + 0.8, TEAL)
	egg(x - 8, 5.6, z, 19, 15, 19, rgb(240, 244, 250))
	add("Cylinder", at(x - 5.5, 12, z + 5) * turn(0, pi / 2, 0) * turn(0, 0, 0.7), V(11, 3, 3), VIOLET)
	box(x - 8, 9.5, z + 7.6, 3.4, 7, 3, rgb(60, 60, 96))
	for i = 0, 2 do
		box(x + 6 + i * 5, 2.8, z + d / 2 + 0.1, 3, 2.6, 0.3, YELLOW, M.Neon)
	end
	-- Кузница: наковальня на крыше
	x, z, w, d = wallOf(2)
	box(x, 3, z, w, 6, d, rgb(118, 96, 100), M.Slate)
	straw(x, 6.4, z, w, d, rgb(196, 86, 66))
	box(x, 11.8, z + 2, 9, 2.6, 4, rgb(74, 80, 100))
	box(x, 10.2, z + 2, 4, 1.6, 3, rgb(74, 80, 100))
	egg(x + 5.4, 12.2, z + 2, 5, 1.6, 2.4, rgb(74, 80, 100))
	box(x - 8, 2, z + d / 2 + 0.1, 6, 4, 0.4, LAVA, M.Neon)
	-- Каменные идолы: три большие головы
	x, z, w, d = wallOf(3)
	box(x, 0.8, z, w, 1.6, d, rgb(172, 156, 140), M.Slate)
	for i = -1, 1 do
		local h = if i == 0 then 13 else 10
		local hx = x + i * 11.5
		box(hx, 1.4 + h / 2, z, 7.4, h, 7, if i == 0 then rgb(150, 138, 134) else rgb(168, 154, 144), M.Slate)
		box(hx, 1.4 + h * 0.72, z + 3.7, 7.8, 1.4, 1.6, rgb(120, 108, 108), M.Slate)
		box(hx, 1.4 + h * 0.5, z + 4.2, 1.8, h * 0.34, 2, rgb(184, 170, 158), M.Slate)
		box(hx, 1.4 + h * 0.2, z + 3.7, 4.4, 0.9, 0.8, rgb(84, 74, 80))
		for _, s in { -1, 1 } do
			egg(hx + s * 2, 1.4 + h * 0.58, z + 3.6, 1.7, 1.2, 0.8, if i == 0 then YELLOW else TEAL, M.Neon)
		end
		egg(hx, 1.6 + h, z, 7, 2.2, 6.6, LEAF)
	end
	-- Теплица бабочек: стекло и огромные цветы
	x, z, w, d = wallOf(4)
	box(x, 1, z, w, 2, d, WHITE)
	box(x, 5, z, w - 1, 6, d - 1, rgb(170, 232, 226), M.Glass, nil).Transparency = 0.45
	for i = 0, 4 do
		box(x - w / 2 + 1 + i * (w - 2) / 4, 5, z, 0.7, 6.4, d - 0.4, WHITE)
	end
	for i = -1, 1 do
		up(x + i * 11, 2, z, 7, 0.9, LEAF)
		for j = 0, 5 do
			local a = j * pi / 3
			egg(x + i * 11 + math.cos(a) * 2.6, 9.4, z + math.sin(a) * 2.6, 3, 0.8, 3, ({ PINK, YELLOW, VIOLET })[i + 2])
		end
		egg(x + i * 11, 9.7, z, 2.4, 1.2, 2.4, rgb(255, 170, 70))
	end
	-- Музей: скелет динозавра на крыше
	x, z, w, d = wallOf(5)
	box(x, 3.2, z, w, 6.4, d, rgb(240, 196, 130))
	box(x, 6.7, z, w + 1, 0.8, d + 1, rgb(196, 126, 78))
	posts(x, z + 0.6, w, d, 6.4, 6)
	for i = 0, 8 do
		egg(x - 12 + i * 2.7, 9 + math.sin(i * 0.4) * 1.4, z, 1.9, 1.9, 1.9, WHITE)
		if i > 1 and i < 7 then
			egg(x - 12 + i * 2.7, 8.4, z, 0.7, 4.6, 5.4, WHITE)
		end
	end
	egg(x + 14, 11.4, z, 6, 4, 4, WHITE)
	egg(x + 15, 12, z + 1.7, 1.4, 1.4, 1, BASALT)
	-- Горячие источники: три бирюзовые чаши
	x, z, w, d = wallOf(6)
	box(x, 0.7, z, w, 1.4, d, rgb(198, 178, 164), M.Slate)
	for i, p in { { -12, 0, 17 }, { 6, -5, 14 }, { 13, 6, 12 } } do
		up(x + p[1], 1.2, z + p[2], 1.4 + i * 0.4, p[3], rgb(226, 206, 188), M.Slate)
		up(x + p[1], 1.3, z + p[2], 1.5 + i * 0.4, p[3] - 2.4, rgb(104, 220, 214))
		egg(x + p[1] + 1.5, 3.1 + i * 0.4, z + p[2] + 1, 1.3, 1.1, 1.6, YELLOW) -- уточки
		egg(x + p[1] + 1.5, 4 + i * 0.4, z + p[2] + 1.6, 0.9, 0.9, 0.9, YELLOW)
	end
	-- Рынок фруктов: ананас на крыше
	x, z, w, d = wallOf(7)
	box(x, 2.4, z - 2, w, 4.8, d - 4, rgb(250, 226, 180))
	straw(x, 5, z - 2, w, d - 4, rgb(102, 176, 98))
	for i = 0, 6 do
		add("Block", at(x - w / 2 + 2.5 + i * 4.8, 4.4, z + d / 2 - 2) * turn(0.35, 0, 0), V(4.8, 0.4, 5), if i % 2 == 0 then YELLOW else WHITE)
	end
	for i = -3, 3 do
		egg(x + i * 4.2, 1.6, z + d / 2 - 1.6, 2.2, 2.2, 2.2, ({ RED, rgb(255, 160, 60), LEAF, PINK })[i % 4 + 1])
	end
	egg(x, 12.4, z - 2, 6.4, 8, 6.4, rgb(250, 186, 70))
	for i = 0, 5 do
		egg(x + math.cos(i * pi / 3) * 1.4, 17.4, z - 2 + math.sin(i * pi / 3) * 1.4, 1.3, 5, 1.3, LEAF, nil, turn(math.sin(i * pi / 3) * 0.4, 0, -math.cos(i * pi / 3) * 0.4))
	end
	-- Хижины
	x, z, w, d = wallOf(8)
	for i = -1, 1 do
		box(x + i * 12, 2.6, z, 11, 5.2, d - 2, ({ rgb(240, 160, 110), rgb(120, 196, 190), rgb(246, 206, 120) })[i + 2])
		straw(x + i * 12, 5.4, z, 11, d - 2)
		box(x + i * 12, 1.8, z + d / 2 - 0.8, 2.6, 3.6, 0.4, WOOD)
	end
	-- Кафе-ракушка
	x, z, w, d = wallOf(9)
	box(x, 1.6, z, w, 3.2, d, rgb(250, 232, 210))
	for i = -4, 4 do
		egg(x + i * 4, 6.2 - math.abs(i) * 0.5, z - 2, 5.4, 12 - math.abs(i) * 1.4, d - 8, if i % 2 == 0 then rgb(255, 176, 160) else rgb(255, 214, 196), nil, turn(0, 0, i * -0.09))
	end
	for i = -1, 1 do
		up(x + i * 13, 3.2, z + d / 2 - 3, 4, 0.4, WOOD)
		egg(x + i * 13, 7.4, z + d / 2 - 3, 6.4, 1.8, 6.4, if i == 0 then TEAL else RED)
	end
	-- Лодочная: лодки с парусами
	x, z, w, d = wallOf(10)
	box(x, 0.6, z, w, 1.2, d, WOOD, M.WoodPlanks)
	for i = -1, 1 do
		local c = ({ RED, YELLOW, TEAL })[i + 2]
		egg(x + i * 10.5, 2.6, z, 6, 3.6, 19, c)
		egg(x + i * 10.5, 3.6, z, 4.6, 2.4, 16, WOOD)
		up(x + i * 10.5, 3, z, 11, 0.6, rgb(236, 214, 176))
		add("Block", at(x + i * 10.5 + 2.2, 9, z) * turn(0, 0, 0.08), V(4, 7, 0.3), WHITE)
		egg(x + i * 10.5 + 2.2, 9, z + 0.3, 1.8, 1.8, 0.3, c)
	end
	-- Большая пальма-маяк на южном мысу
	x, z, w, d = wallOf(11)
	box(x, 1.4, z, w, 2.8, d, rgb(226, 196, 140), M.Sand)
	egg(x, 2.6, z, w - 4, 4, d - 4, GRASS)
	palm(x - 9, z, 12, -1.4)
	palm(x + 8, z - 2, 15, 1.6)
	up(x, 4, z + 2, 6, 5, WHITE)
	up(x, 10, z + 2, 4, 3.8, RED)
	up(x, 14, z + 2, 2.4, 2.6, YELLOW, M.Neon)
	egg(x, 17, z + 2, 4.4, 2, 4.4, RED)
end

-- Гейзеры: каменная чаша на дороге плоская, по ней едут. Струя и круг меняются по расписанию.
local spouts: { { ring: Part, jets: { Part }, x: number, z: number } } = {}
local function geysers()
	for i, g in Map.geysers do
		up(g.x, 0.1, g.z, 0.1, 11, rgb(214, 196, 180), M.Slate)
		up(g.x, 0.1, g.z, 0.16, 9.4, rgb(96, 206, 214))
		local ring = up(g.x, 0.1, g.z, 0.22, 5, WHITE)
		for j = 0, 7 do
			local a = j * pi / 4 + 0.2
			egg(g.x + math.cos(a) * 5.4, 0.2, g.z + math.sin(a) * 5.4, 1.9, 0.6, 1.5, rgb(176, 156, 146), M.Slate)
		end
		local jets = {}
		for j = 1, 5 do
			jets[j] = egg(g.x, -8, g.z, 2, 2, 2, if j % 2 == 0 then WHITE else rgb(176, 238, 244))
			jets[j].Transparency, jets[j].CastShadow = 0.45, false
		end
		spouts[i] = { ring = ring, jets = jets, x = g.x, z = g.z }
	end
end

local function details()
	-- Пальмы на берегу и кусты у домов: на дорогу не заходят
	for i = 1, 34 do
		local a = i / 34 * pi * 2
		local x, z = math.cos(a), math.sin(a)
		local k = (161 + i % 3 * 5) / math.max(math.abs(x), math.abs(z))
		palm(x * k, z * k, 12 + i % 4 * 2, if i % 2 == 0 then 1.5 else -1.5)
	end
	for i, w in Map.walls do
		if i > 14 then
			for k, s in { -1, 1 } do
				bush(w.x + s * (w.w / 2 - 1), w.z - w.d / 2 + 0.8, 0.8, ({ PINK, YELLOW, RED })[(i + k) % 3 + 1])
			end
		end
	end
	-- Островки вдали
	for i, p in { { -260, -200, 60 }, { 250, -230, 80 }, { 270, 120, 50 }, { -270, 90, 64 } } do
		egg(p[1], -2, p[2], p[3], 14, p[3] * 0.7, SAND)
		egg(p[1], 2, p[2], p[3] * 0.7, 22, p[3] * 0.5, if i % 2 == 0 then LEAF else GRASS)
	end
end

-- Кадр: лава в бродах, огни, гейзеры, дымок.
local clock = 0
local built, ready, moving = false, false, nil
local function step(dt: number)
	if not ready then
		return
	end
	clock += dt
	local t = Level.clock or 0
	for i, f in fords do
		local k = Map.lava(i, t)
		f.lava.CFrame = f.base * at(0, -1.2 + k * 1.24 + (if k > 0.9 then math.sin(clock * 2 + i) * 0.03 else 0), 0)
		local lit = Map.warning(i, t) and (k > 0.5 or clock * 4 % 1 < 0.55)
		if lit ~= f.lit then
			f.lit = lit
			for _, p in f.marks do
				p.Color = if lit then rgb(255, 176, 50) else rgb(120, 92, 84)
				p.Material = if lit then M.Neon else M.SmoothPlastic
			end
		end
	end
	for i, g in spouts do
		local k = Map.spout(i, t)
		-- Перед струёй круг бурлит: видно, где подбросит
		local p = (t + Map.geysers[i].shift) % Map.SPOUT.period
		local soon = math.clamp((p - Map.SPOUT.quiet + 1.2) / 1.2, 0, 1)
		local d = 3 + soon * 4.5 + math.sin(clock * 14) * 0.5 * soon
		g.ring.Size = V(0.22, d, d)
		for j, jet in g.jets do
			local y = k * (j * 2.3 - 1) + math.sin(clock * 9 + j * 2) * 0.3 * k
			local r = (3.6 - j * 0.3 + (if j == 5 then 2.2 else 0)) * math.max(k, 0.05)
			jet.Size = V(r, 3 * math.max(k, 0.05), r)
			jet.CFrame = at(g.x, if k > 0.03 then y else -8 - j, g.z)
		end
	end
	for i, p in plume do
		local k = (clock * 0.09 + i / 5) % 1
		local r = 5 + k * 11
		p.Size = V(r, r * 0.8, r)
		p.CFrame = at(k * 13 + math.sin(clock * 0.4 + i) * 2, 35 + k * 26, -10 - k * 9)
		p.Transparency = 0.4 + k * 0.6
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local function refresh()
	local here = Level.id == "volcano"
	island.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(function()
			ground()
			rivers()
			geysers()
			mountain()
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

-- Коробки стен и старый пол не видны: вместо них дома и песок.
local function hide(child: Instance)
	if Level.id == "volcano" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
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
