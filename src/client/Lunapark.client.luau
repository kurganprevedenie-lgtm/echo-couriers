-- Вид карты «Луна-парк на Луне»: колесо обозрения с лунным лицом, поезд по кольцу, батуты в кратерах, каток, аттракционы. Всё из простых деталей.
-- Только внешний вид: стены, кратеры и поезд в src/shared/Lunapark.luau, поэтому картинка и езда совпадают.
-- Работает, только когда выбрана карта "lunapark". Карта меняется на ходу: Main ставит миру атрибут Level.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Map = require(Shared:WaitForChild("Lunapark"))
local Level = require(Shared:WaitForChild("Level")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local M = Enum.Material
local rgb, V, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local UP = turn(0, 0, pi / 2)
local MOON, PATH, HILL, BELT = rgb(150, 142, 180), rgb(192, 182, 212), rgb(134, 126, 168), rgb(62, 58, 96)
local WHITE, RED, YELLOW, BLUE = rgb(252, 248, 255), rgb(240, 92, 110), rgb(255, 212, 92), rgb(96, 150, 240)
local MINT, PINK, ORANGE, VIOLET, INK = rgb(110, 224, 196), rgb(255, 146, 196), rgb(255, 160, 84), rgb(140, 104, 220), rgb(44, 40, 70)
local BULB, NIGHT, GLASS = rgb(255, 232, 160), rgb(52, 44, 104), rgb(160, 220, 255)
local RAINBOW = { RED, YELLOW, MINT, BLUE, PINK, ORANGE }

-- Вечный праздничный вечер: светло от огней.
MapLight.add("lunapark", {
	ClockTime = 18.4,
	Brightness = 1.9,
	Ambient = rgb(150, 138, 186),
	OutdoorAmbient = rgb(156, 144, 192),
})

local park = Instance.new("Folder")
park.Name = "Lunapark"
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
	p.Parent = park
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


local function bulbs(x0, x1, y, z, n) -- гирлянда лампочек
	for i = 0, n do
		local k = i / n
		egg(x0 + (x1 - x0) * k, y - math.sin(k * pi) * 0.9, z, 0.9, 0.9, 0.9, if i % 2 == 0 then BULB else PINK, M.Neon)
	end
end

-- Земля: лунная пыль, дорожки, край парка с флажками, Земля в небе --------------------
local function ground()
	box(0, -1.6, 0, 1200, 1, 1200, HILL)
	box(0, -0.5, 0, 408, 1, 408, MOON)
	local function road(x, z, w, d, i)
		box(x, 0.03 + i * 0.006, z, w, 0.06, d, PATH)
	end
	for i, s in { -1, 1 } do
		road(0, s * 188, 390, 14, i)
		road(0, s * 126, 390, 14, i + 2)
		road(s * 188, 0, 14, 390, i + 4)
		road(s * 104, 0, 12, 262, i + 6)
		road(0, s * 74, 214, 10, i + 8)
	end
	box(0, 0.1, 0, 136, 0.06, 112, rgb(206, 190, 222)) -- площадь у колеса
	for i = 0, 15 do -- звёздный узор на площади
		local a = i * pi / 8
		add("Block", at(math.cos(a) * 38, 0.15, math.sin(a) * 34) * turn(0, -a, 0), V(5, 0.04, 1.6), if i % 2 == 0 then YELLOW else PINK)
	end
	local random, pits = Random.new(12), {} :: { { number } }
	for i = 1, 70 do -- маленькие ямки: плоские, не путаются с батутами
		local x, z = random:NextNumber(-196, 196), random:NextNumber(-196, 196)
		if not Level.blocked(x, z, 4) and not Level.floating(x, z) and Level.terrainAt(x, z) == "normal" and Level.carry(x, z) == 0 and math.abs(x) + math.abs(z) > 130 then
			local r = random:NextNumber(1.4, 3.4)
			local alone = true -- две ямки друг на друге мерцали бы
			for _, pit in pits do
				alone = alone and (pit[1] - x) ^ 2 + (pit[2] - z) ^ 2 > (pit[3] + r) ^ 2
			end
			if alone then
				table.insert(pits, { x, z, r })
				up(x, 0.02 + i * 0.0006, z, 0.09, r, HILL)
			end
		end
	end
	for i = -16, 16 do
		for _, s in { -1, 1 } do
			local c = RAINBOW[(i + 18) % 6 + 1]
			up(i * 12.6, 0, s * 203, 4, 0.8, WHITE)
			egg(i * 12.6, 4.4, s * 203, 1.6, 1.6, 1.6, c, M.Neon)
			up(s * 203, 0, i * 12.6, 4, 0.8, WHITE)
			egg(s * 203, 4.4, i * 12.6, 1.6, 1.6, 1.6, c, M.Neon)
		end
	end
	for _, s in { -1, 1 } do
		box(0, 2.6, s * 203, 406, 0.5, 0.5, VIOLET)
		box(s * 203, 2.6, 0, 0.5, 0.5, 406, VIOLET)
	end
	for i = 1, 34 do -- большие кратеры за оградой
		local a = i / 34 * pi * 2
		local k = (240 + i * 7 % 5 * 24) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z, r = math.cos(a) * k, math.sin(a) * k, 16 + i * 5 % 4 * 9
		up(x, -1.4, z, 1.6 + i % 3 * 0.3, r, rgb(156, 148, 190))
		up(x, -1.4, z, 1.75 + i % 3 * 0.3, r * 0.76, rgb(108, 100, 144))
		up(x + r * 0.06, -1.4, z + r * 0.06, 1.85 + i % 3 * 0.3, r * 0.5, rgb(96, 88, 132))
	end
	-- Земля над горизонтом
	egg(-150, 46, -400, 110, 110, 110, rgb(84, 160, 232))
	for i, p in { { -170, 66, 40, 26 }, { -130, 40, 34, 40 }, { -176, 26, 26, 20 }, { -126, 74, 22, 14 } } do
		egg(p[1], p[2], -352, p[3], p[4], 12, if i % 2 == 0 then rgb(120, 204, 130) else rgb(146, 214, 130))
	end
	egg(-150, 98, -372, 50, 12, 30, WHITE)
	for i = 1, 50 do
		egg(random:NextNumber(-460, 460), random:NextNumber(24, 190), -430, 2.4, 2.4, 1, if i % 3 == 0 then BULB else WHITE, M.Neon)
	end
end

-- Батуты в кратерах: тёмное полотно со звёздами, по краю мягкие цветные подушки ------------
local function craters()
	for i, c in Map.craters do
		up(c.x, 0.04, c.z, 0.12, c.r * 2 + 3, rgb(118, 108, 156))
		up(c.x, 0.05, c.z, 0.16, c.r * 2 - 2, NIGHT)
		up(c.x, 0.06, c.z, 0.18, c.r * 1.25, rgb(74, 60, 142))
		up(c.x, 0.07, c.z, 0.2, c.r * 0.55, rgb(104, 84, 186))
		local n = if c.r > 18 then 18 else 14
		for j = 0, n - 1 do
			local a = j / n * pi * 2
			local long = c.r * 2 * pi / n * 0.92
			add("Egg", at(c.x + math.cos(a) * c.r, 0.08, c.z + math.sin(a) * c.r) * turn(0, -a, 0), V(3, 0.5, long), if j % 2 == 0 then PINK else YELLOW)
		end
		for j = 0, 5 do -- звёздочки на полотне
			local a, r = j * pi / 3 + i, c.r * (if j % 2 == 0 then 0.72 else 0.42)
			for k = 0, 1 do add("Block", at(c.x + math.cos(a) * r, 0.24 + k * 0.01, c.z + math.sin(a) * r) * turn(0, k * pi / 2 + 0.4, 0), V(1.8, 0.05, 0.45), BULB, M.Neon) end
		end
		for j = 0, 3 do -- стрелки «сюда»
			local a = j * pi / 2
			for _, s in { -1, 1 } do
				add("Block", at(c.x, 0.27, c.z) * turn(0, a, 0) * at(s * 0.95, 0, c.r * 0.86) * turn(0, s * -0.7, 0), V(2.6, 0.05, 0.7), WHITE, M.Neon)
			end
		end
	end
end

-- Каток, дорожки, карусели ---------------------------------------------------------------
type Mark = { part: Part, go: (number) -> CFrame, shift: number }
local marks: { Mark } = {}
local discs: { { parts: { Part }, rest: { CFrame }, x: number, z: number, spin: number } } = {}
local function floors()
	local r = Map.rink
	box(r.x, 0.09, r.z, r.w, 0.08, r.d, rgb(178, 230, 250), M.Ice)
	for i = 0, 9 do -- следы коньков
		add("Egg", at(r.x - 48 + i * 10.6, 0.14, r.z + math.sin(i * 2.3) * 14) * turn(0, i * 1.1, 0), V(9, 0.03, 0.35), WHITE)
	end
	for i = -5, 5 do
		for _, s in { -1, 1 } do egg(r.x + i * 11, 0.3, r.z + s * (r.d / 2 + 0.4), 3, 0.9, 1.6, if i % 2 == 0 then WHITE else rgb(214, 240, 255)) end
	end
	for i, b in Map.belts do
		box(b.x, 0.1 + i * 0.002, b.z, b.w, 0.1, b.d, BELT)
		for _, s in { -1, 1 } do box(b.x, 0.17, b.z + s * (b.d / 2 - 0.4), b.w, 0.16, 0.8, MINT) end
		local yaw = if b.vx > 0 then 0 else pi
		for j = 0, math.floor(b.w / 11) - 1 do
			for _, s in { -1, 1 } do
				local p = add("Block", at(0, -9, 0), V(0.8, 0.05, 4), rgb(150, 240, 214))
				table.insert(marks, { part = p, shift = j * 11, go = function(far)
					return at(b.x, 0.17, b.z) * turn(0, yaw, 0) * at(far % b.w - b.w / 2, 0, s * 1.3) * turn(0, s * -0.65, 0)
				end })
			end
		end
	end
	for i, d in Map.turntables do -- карусель: плоский диск, посередине цветок
		up(d.x, 0.02, d.z, 0.1, d.r * 2 + 1.6, PINK)
		up(d.x, 0.03, d.z, 0.14, d.r * 2, rgb(94, 78, 170))
		local parts, rest = {}, {}
		for j = 0, 7 do
			table.insert(parts, add("Egg", at(0, -9, 0), V(3.6, 0.1, d.r * 0.8), RAINBOW[j % 4 + 1]))
			table.insert(rest, turn(0, j * pi / 4, 0) * at(0, 0.2, -d.r * 0.52))
		end
		table.insert(parts, add("Cylinder", at(0, -9, 0), V(0.14, 5, 5), WHITE))
		table.insert(rest, at(0, 0.22, 0) * UP)
		discs[i] = { parts = parts, rest = rest, x = d.x, z = d.z, spin = d.spin }
	end
end

-- Рельсы, переезды с огнями и поезд -----------------------------------------------------
local lamps: { { part: Part, x: number, z: number, red: boolean } } = {}
local cars: { { parts: { Part }, rest: { CFrame } } } = {}
local function railway()
	local T = Map.TRAIN
	for _, s in { -1, 1 } do
		for _, o in { -1.6, 1.6 } do
			box(0, 0.2, s * T.z + o, T.x * 2 + 3, 0.12, 0.4, rgb(226, 220, 244))
			box(s * T.x + o, 0.21, 0, 0.4, 0.12, T.z * 2 - 3, rgb(226, 220, 244))
		end
	end
	local loop = (T.x + T.z) * 4
	for i = 0, math.floor(loop / 5) - 1 do
		local x, z, way = Map.rail(i * 5)
		box(x, 0.155, z, if way % 2 == 1 then 1.4 else 5, 0.06, if way % 2 == 1 then 5 else 1.4, rgb(120, 92, 150))
	end
	for i = 0, 25 do
		local x, z, way = Map.rail(i * loop / 26 + 8)
		for _, s in { -1, 1 } do
			local px, pz = if way % 2 == 1 then x else x + s * 4.4, if way % 2 == 1 then z + s * 4.4 else z
			table.insert(lamps, { part = egg(px, 0.5, pz, 1, 0.9, 1, MINT, M.Neon), x = x, z = z, red = false })
		end
	end
	for i = 1, T.cars do
		local c = { parts = {}, rest = {} }
		local function p(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?)
			table.insert(c.parts, add(shape, at(0, -60 - i * 3, 0), size, color, material))
			table.insert(c.rest, place)
		end
		-- Смотрит в сторону +X
		local color = ({ RED, BLUE, YELLOW })[i]
		p("Block", at(0, 1.6, 0), V(9, 1.6, 5), color)
		p("Block", at(0, 0.9, 0), V(9.4, 0.5, 5.4), INK)
		for _, s in { -1, 1 } do
			for _, x in { -2.8, 2.8 } do p("Cylinder", at(x, 0.9, s * 2.7) * turn(0, pi / 2, 0), V(0.5, 1.8, 1.8), WHITE) end
		end
		if i == 1 then
			p("Cylinder", at(1.6, 3.4, 0), V(6, 4, 4), color)
			p("Egg", at(4.6, 3.4, 0), V(2.4, 4.2, 4.2), WHITE) -- лицо-луна
			for _, s in { -1, 1 } do p("Egg", at(5.6, 4, s * 0.9), V(0.6, 1.1, 0.8), INK) end
			p("Egg", at(5.7, 2.8, 0), V(0.5, 0.4, 1.4), RED)
			p("Cylinder", at(2.6, 6, 0) * UP, V(2.4, 1.3, 1.3), YELLOW)
			p("Egg", at(2.6, 7.4, 0), V(2.2, 1.2, 2.2), YELLOW)
			p("Block", at(-2.8, 4.2, 0), V(3.2, 4, 4.6), VIOLET)
			p("Block", at(-2.8, 6.5, 0), V(4, 0.6, 5.4), YELLOW)
			p("Block", at(-2.8, 4.8, 2.4), V(2, 1.6, 0.2), BULB, M.Neon)
		else
			for _, x in { -2, 2 } do -- пассажиры-лунатики с шариками
				local body = if x < 0 then MINT else PINK
				p("Egg", at(x, 3.4, 0), V(2.2, 2.6, 2.2), body)
				p("Egg", at(x + 0.8, 3.9, 0), V(0.8, 1.2, 1.2), WHITE)
				p("Egg", at(x + 1.15, 3.9, 0), V(0.4, 0.7, 0.6), INK)
				p("Block", at(x - 0.3, 5.6, 1), V(0.12, 3, 0.12), WHITE)
				p("Egg", at(x - 0.3, 7.6, 1), V(2, 2.4, 2), if x < 0 then YELLOW else RED)
			end
		end
		cars[i] = c
	end
end

-- Колесо обозрения: в середине Луна с лицом, вокруг кабинки ---------------------------------
local WHEEL = V(0, 23, 0)
local spokes: { { part: Part, a: number, kind: string } } = {}
local function wheel()
	box(0, 1.2, 0, 40, 2.4, 24, VIOLET)
	box(0, 2.7, 0, 41, 0.7, 25, YELLOW)
	bulbs(-18, 18, 4.6, 11.8, 14)
	for _, s in { -1, 1 } do
		add("Block", at(s * 8, 12.5, -6) * turn(0, 0, s * 0.62), V(2.4, 27, 2.4), WHITE)
		egg(s * 15.4, 5.4, 8, 5, 5, 5, if s < 0 then PINK else MINT)
	end
	egg(0, WHEEL.Y, 0, 13, 13, 9, rgb(255, 240, 190))
	for _, s in { -1, 1 } do
		egg(s * 2.5, WHEEL.Y + 1.2, 4.1, 2.6, 3.2, 1.4, WHITE)
		egg(s * 2.3, WHEEL.Y + 1, 4.8, 1.4, 2, 0.8, INK)
		egg(s * 4.2, WHEEL.Y - 1.4, 3.5, 1.8, 1.1, 0.8, PINK)
		egg(s * 1.1, WHEEL.Y - 2.5, 4.1, 1.7, 0.6, 0.6, RED, nil, turn(0, 0, s * 0.35))
	end
	egg(-3.4, WHEEL.Y + 4, 2.8, 2.6, 1.8, 0.8, rgb(240, 216, 156))
	for i = 0, 7 do
		local a = i * pi / 4
		table.insert(spokes, { part = add("Block", at(0, -30, 0), V(0.8, 11, 0.8), WHITE), a = a, kind = "spoke" })
		table.insert(spokes, { part = add("Block", at(0, -30, 0), V(13, 0.8, 1.2), RAINBOW[i % 4 + 1], M.Neon), a = a, kind = "rim" })
		table.insert(spokes, { part = add("Egg", at(0, -30, 0), V(5.4, 4.4, 5), RAINBOW[(i + 2) % 6 + 1]), a = a, kind = "cabin" })
		table.insert(spokes, { part = add("Egg", at(0, -30, 0), V(5.8, 1.8, 5.4), WHITE), a = a, kind = "roof" })
	end
end

-- Аттракционы по порядку стен, фасады к камере (+Z) ---------------------------------------
local function wallOf(i: number)
	local w = Map.walls[5 + i]
	return w.x, w.z, w.w, w.d
end
local function base(i: number, h: number, wall: Color3, trim: Color3): (number, number, number, number)
	local x, z, w, d = wallOf(i)
	box(x, h / 2, z, w, h, d, wall)
	box(x, h + 0.35, z, w + 1, 0.7, d + 1, trim)
	box(x, 0.5, z, w + 0.6, 1, d + 0.6, trim:Lerp(Color3.new(), 0.2))
	bulbs(x - w / 2 + 1, x + w / 2 - 1, h - 0.3, z + d / 2 + 0.5, w // 4)
	return x, z, w, d
end
local function awning(x, y, z, w, a: Color3, b: Color3) -- полосатый навес
	local n = w // 4
	for i = 0, n - 1 do
		add("Block", at(x + (i - (n - 1) / 2) * w / n, y, z) * turn(0.45, 0, 0), V(w / n, 0.4, 5), if i % 2 == 0 then a else b)
	end
end
local function tent(x, y, z, w, h, a: Color3, b: Color3) -- круглый шатёр ступеньками
	for i = 0, 5 do
		local k = 1 - i / 6
		up(x, y + i * h / 6, z, h / 6 + 0.1, w * k * k * 0.75 + w * 0.25 * k + 0.6, if i % 2 == 0 then a else b)
	end
	up(x, y + h, z, 3, 0.5, WHITE)
	add("Block", at(x + 1.6, y + h + 2.2, z), V(3, 1.6, 0.2), YELLOW)
end
local swings: { { part: Part, x: number, y: number, z: number, r: number, a: number, pace: number, rest: CFrame } } = {} -- то, что кружится на крышах
local function ride(x, y, z, r, a, pace, part: Part, rest: CFrame?)
	table.insert(swings, { part = part, x = x, y = y, z = z, r = r, a = a, pace = pace, rest = rest or CFrame.identity })
end
local function houses()
	-- Попкорн: полосатое ведро с горой зёрен
	local x, z, w, d = base(1, 5, RED, WHITE)
	awning(x, 5, z + d / 2 + 0.6, w, RED, WHITE)
	up(x, 5.6, z, 6, 9, WHITE)
	for i = 0, 5 do local a = i * pi / 3 box(x + math.cos(a) * 4.4, 8.5, z + math.sin(a) * 4.4, 2, 6, 2, RED, nil, -a) end
	for i = 0, 11 do egg(x + math.cos(i * 2.4) * (i % 4) * 1.2, 12.4 + (3 - i % 4) * 0.9, z + math.sin(i * 2.4) * (i % 4) * 1.2, 3, 2.6, 3, if i % 3 == 0 then YELLOW else WHITE) end
	-- Сладкая вата
	x, z, w, d = base(2, 5, PINK, WHITE)
	awning(x, 5, z + d / 2 + 0.6, w, PINK, WHITE)
	up(x, 5.6, z, 7, 1.4, WHITE)
	for i = 0, 6 do egg(x + math.cos(i) * 2, 13 + i * 0.7, z + math.sin(i) * 2, 9 - i * 0.7, 5, 9 - i * 0.7, if i % 2 == 0 then rgb(255, 176, 214) else rgb(200, 190, 255)) end
	-- Кассы: огромный билет
	x, z, w, d = base(3, 5, BLUE, YELLOW)
	awning(x, 5, z + d / 2 + 0.6, w, BLUE, YELLOW)
	add("Block", at(x, 10.4, z) * turn(0, 0, 0.14), V(15, 7, 1.2), YELLOW)
	add("Block", at(x, 10.4, z + 0.7) * turn(0, 0, 0.14), V(12, 4.6, 0.2), WHITE)
	for i = 0, 2 do add("Egg", at(x, 10.4, z + 0.9) * turn(0, 0, 0.14 + i * pi / 3), V(4.4, 1.2, 0.4), RED) end
	-- Мороженое
	x, z, w, d = base(4, 5, MINT, WHITE)
	awning(x, 5, z + d / 2 + 0.6, w, MINT, WHITE)
	for i = 0, 3 do up(x, 5.6 + i * 1.7, z, 1.8, 2 + i * 1.8, if i % 2 == 0 then rgb(226, 160, 96) else rgb(240, 184, 120)) end
	egg(x, 14.4, z, 8.4, 6, 8.4, rgb(255, 176, 200))
	egg(x + 0.4, 18, z, 6.6, 5.4, 6.6, WHITE)
	egg(x, 21, z, 2, 2, 2, RED)
	-- Тир: мишени и утки
	x, z, w, d = base(5, 7, rgb(74, 62, 140), ORANGE)
	for i = -1, 1 do
		for k = 0, 2 do add("Cylinder", at(x + i * 16, 13, z + 2 + k * 0.4) * turn(0, pi / 2, 0), V(0.6, 10 - k * 3.4, 10 - k * 3.4), if k % 2 == 0 then RED else WHITE) end
	end
	for i = -1, 1, 2 do egg(x + i * 8, 9.4, z + 4, 5, 3.4, 3, YELLOW) egg(x + i * 8 + 1.8, 11.6, z + 4, 2.4, 2.4, 2.4, YELLOW) egg(x + i * 8 + 3.2, 11.4, z + 4, 1.4, 0.8, 1.2, ORANGE) end
	-- Комната смеха: огромная улыбка
	x, z, w, d = base(6, 7, YELLOW, PINK)
	egg(x, 13, z, 19, 15, 13, rgb(255, 224, 110))
	for _, s in { -1, 1 } do
		egg(x + s * 4, 15.4, z + 5.6, 4, 5, 2, WHITE)
		egg(x + s * 3.7, 15.2, z + 6.5, 2, 3, 1, INK)
		egg(x + s * 10, 13, z, 4, 5, 3, ORANGE)
	end
	egg(x, 10.6, z + 6.2, 9, 3.6, 1.6, RED)
	egg(x, 11.6, z + 6.8, 8, 1.4, 1, WHITE)
	-- Шатёр гадалки: шар на подставке
	x, z, w, d = base(7, 4, rgb(94, 66, 170), YELLOW)
	tent(x - 10, 4.7, z, 18, 12, VIOLET, rgb(110, 80, 190))
	up(x + 11, 4.7, z, 3, 8, YELLOW)
	egg(x + 11, 12.4, z, 11, 11, 11, rgb(170, 224, 255), M.Glass).Transparency = 0.25
	for i = 0, 1 do add("Block", at(x + 11, 12.4, z) * turn(0, 0, i * pi / 2), V(6, 1, 1), BULB, M.Neon) end
	-- Автодром: машинки кружат по крыше
	x, z, w, d = base(8, 5, rgb(70, 72, 130), MINT)
	box(x, 5.9, z, w - 4, 0.4, d - 4, rgb(96, 90, 150))
	for i = 0, 3 do
		local a = i * pi / 2
		ride(x, 7.2, z, 9, a, 0.7, egg(x, 7.2, z, 6, 2.6, 4, RAINBOW[i + 1]))
		ride(x, 8.6, z, 9, a, 0.7, egg(x, 8.6, z, 2.2, 2.4, 2.2, if i % 2 == 0 then MINT else WHITE))
	end
	-- Ракетная площадка: ракета смотрит в небо
	x, z, w, d = base(9, 4, rgb(196, 190, 224), RED)
	up(x, 4.7, z, 13, 8, WHITE)
	up(x, 9, z, 2, 8.3, RED)
	egg(x, 18, z, 8, 10, 8, RED)
	egg(x, 13.6, z + 3.6, 3.6, 3.6, 1.6, GLASS, M.Neon)
	for i = 0, 3 do local a = i * pi / 2 + pi / 4 add("Block", at(x + math.cos(a) * 5, 7.4, z + math.sin(a) * 5) * turn(0, -a, 0) * turn(0, 0, 0.35), V(4, 6, 0.8), YELLOW) end
	for _, s in { -1, 1 } do egg(x + s * 18, 7, z, 9, 6, 9, if s < 0 then VIOLET else BLUE) end
	-- Главный вход: арка с короной огней
	x, z, w, d = base(10, 6, VIOLET, YELLOW)
	for i = 0, 10 do
		local a = i / 10 * pi
		egg(x + math.cos(a) * 21, 7 + math.sin(a) * 11, z + 4, 5, 5, 4, RAINBOW[i % 6 + 1])
		egg(x + math.cos(a) * 15.6, 7 + math.sin(a) * 7.4, z + 5, 1.6, 1.6, 1.6, BULB, M.Neon)
	end
	add("Egg", at(x, 12, z + 4.4), V(7, 7, 2), rgb(255, 240, 190))
	add("Egg", at(x + 1.8, 13, z + 5), V(5.6, 5.6, 2.2), VIOLET)
	-- Шары
	x, z, w, d = base(11, 5, MINT, PINK)
	for i = 0, 12 do
		local px, py = (i % 5 - 2) * 6 + (i // 5) * 2.6, 12 + i // 5 * 4.4
		egg(x + px, py, z + i % 2 * 2, 5, 6, 5, RAINBOW[i % 6 + 1])
		if i < 5 then box(x + px, 8, z + i % 2 * 2, 0.2, 5, 0.2, WHITE) end
	end
	-- Ледовый домик: купол, коньки
	x, z, w, d = base(12, 5, rgb(200, 232, 250), WHITE)
	egg(x, 5.4, z, 38, 26, 34, rgb(222, 244, 255))
	for i = 0, 2 do up(x, 8 + i * 4, z, 0.5, 36.4 - i * 7.6, rgb(176, 222, 246)) end
	egg(x, 19, z, 4, 4, 4, WHITE)
	for _, s in { -1, 1 } do
		egg(x + s * 7, 6.6, z + 17.4, 5, 6, 3, if s < 0 then RED else BLUE)
		egg(x + s * 7 + 1.4, 4.2, z + 18, 7, 2.6, 3, if s < 0 then RED else BLUE)
		box(x + s * 7 + 1.4, 2.6, z + 18, 7.6, 0.5, 0.6, rgb(226, 230, 244))
	end
	-- Цирк: большой красно-белый шатёр
	x, z, w, d = base(13, 5, WHITE, RED)
	for i = -6, 6 do box(x + i * 3.8, 2.8, z + d / 2 + 0.1, 1.9, 5, 0.3, RED) end
	tent(x, 5.4, z, 42, 21, RED, WHITE)
	for i = 0, 7 do local a = i * pi / 4 egg(x + math.cos(a) * 21, 6.4, z + math.sin(a) * 20, 2, 2, 2, BULB, M.Neon) end
	-- Чашки: кружатся на крыше
	x, z, w, d = base(14, 4.4, rgb(236, 196, 226), VIOLET)
	up(x, 5, z, 0.6, 26, rgb(255, 236, 246))
	for i = 0, 4 do
		local a = i * pi * 2 / 5
		ride(x, 7.4, z, 8.8, a, 0.8, up(x, 6, z, 3.6, 6.4, RAINBOW[i + 1]), UP)
		ride(x, 9.3, z, 8.8, a, 0.8, up(x, 6, z, 0.3, 5.4, rgb(150, 96, 66)), UP)
	end
	up(x, 5.6, z, 5, 5, WHITE)
	egg(x, 11.6, z, 6, 3, 6, PINK)
	-- Замок
	x, z, w, d = base(15, 8, rgb(210, 196, 240), PINK)
	for i, p in { { -15, 14, 8 }, { 0, 20, 10 }, { 15, 14, 8 } } do
		up(x + p[1], 8.6, z, p[2] - 8, p[3], if i == 2 then WHITE else rgb(232, 220, 252))
		for k = 0, 3 do up(x + p[1], p[2] + k * 2, z, 2.1, p[3] + 1.6 - k * 2.4, if i == 2 then VIOLET else BLUE) end
		box(x + p[1], p[2] - 3.4, z + p[3] / 2, 2, 3, 0.4, BULB, M.Neon)
		egg(x + p[1], p[2] + 9, z, 1.6, 1.6, 1.6, YELLOW, M.Neon)
	end
	-- Музей Луны: луноход и флаг
	x, z, w, d = base(16, 5.4, rgb(176, 170, 214), BLUE)
	egg(x, 6.6, z, 36, 5, 20, HILL)
	box(x - 3, 12, z, 12, 3, 8, WHITE)
	for _, k in { -8, -3, 2 } do for _, s in { -1, 1 } do add("Cylinder", at(x + k, 10, z + s * 4.6) * turn(0, pi / 2, 0), V(1.4, 4, 4), INK) end end
	up(x - 5, 13.4, z, 4, 0.6, WHITE)
	add("Egg", at(x - 5, 18, z) * turn(0.5, 0, 0), V(7, 2, 7), YELLOW)
	up(x + 12, 8, z, 10, 0.5, WHITE)
	box(x + 15, 16, z, 6, 3.6, 0.3, PINK)
	-- Лабиринт зеркал
	x, z, w, d = base(17, 5, rgb(84, 74, 150), MINT)
	for i = -3, 3 do
		add("Block", at(x + i * 7, 10.4, z) * turn(0, i % 2 * 1 - 0.5, 0), V(5.4, 9.6, 0.8), RAINBOW[(i + 6) % 6 + 1])
		add("Block", at(x + i * 7, 10.4, z) * turn(0, i % 2 * 1 - 0.5, 0) * at(0, 0, 0.3), V(4.2, 8.4, 0.8), rgb(206, 238, 255), M.Glass)
	end
	-- Горка: волна из рельсов и тележка
	x, z, w, d = base(18, 4.4, rgb(120, 90, 190), ORANGE)
	for i = -8, 8 do
		local y = 11 + math.sin(i * 0.75) * 5
		egg(x + i * 3.1, y, z, 4, 1.4, 5, if i % 2 == 0 then RED else ORANGE)
		if i % 2 == 0 then box(x + i * 3.1, y / 2 + 2, z, 0.7, y - 5, 0.7, WHITE) end
	end
	egg(x + 6.2, 18.4, z, 7, 3.6, 4.6, BLUE)
	for i = 0, 1 do egg(x + 5 + i * 2.6, 20.6, z, 2.2, 2.6, 2.2, if i == 0 then MINT else PINK) end
	-- Сцена с занавесом
	x, z, w, d = base(19, 5, NIGHT, RED)
	for _, s in { -1, 1 } do for i = 0, 3 do egg(x + s * (24 - i * 3.6), 12, z, 4.6, 15, 4.6, if i % 2 == 0 then RED else rgb(206, 66, 92)) end end
	box(x, 19.4, z, 54, 2.4, 6, YELLOW)
	for i = 0, 1 do for k = 0, 2 do add("Block", at(x, 12, z) * turn(0, 0, k * pi / 3), V(11 - i * 4, 2.4 - i * 0.7 + k * 0.03, 1 + i + k * 0.04), if i == 0 then YELLOW else BULB, if i == 1 then M.Neon else nil) end end
	-- Планетарий: Сатурн
	x, z, w, d = base(20, 5, rgb(60, 56, 128), BLUE)
	egg(x, 15, z, 17, 17, 17, ORANGE)
	add("Egg", at(x, 15, z) * turn(0.3, 0, 0.25), V(32, 1.4, 26), rgb(255, 224, 150))
	for i, c in { MINT, PINK } do ride(x, 14 + i * 3, z, 17 + i * 2, i * 2.4, 0.5 + i * 0.2, egg(x, 14, z, 3.4, 3.4, 3.4, c)) end
end

-- Кадр: колесо, поезд, дорожки, карусели, огни. Далёкое не двигаем: телефону легче.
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
	local function near(x: number, z: number): boolean
		return not placed or (math.abs(x - far.X) < reach and math.abs(z - far.Z) < reach)
	end
	for _, m in marks do
		local place = m.go(t * 13 + m.shift)
		if near(place.X, place.Z) then
			m.part.CFrame = place
		end
	end
	for _, d in discs do
		if near(d.x, d.z) then
			local spot = at(d.x, 0, d.z) * turn(0, t * d.spin, 0)
			for j, p in d.parts do
				p.CFrame = spot * d.rest[j]
			end
		end
	end
	for _, l in lamps do
		local red = Map.warning(l.x, l.z, t)
		if red ~= l.red then
			l.red = red
			l.part.Color = if red then rgb(255, 70, 70) else MINT
			l.part.Size = if red then V(1.9, 1.7, 1.9) else V(1, 0.9, 1)
		end
	end
	for i, c in cars do
		local x, z, way = Map.car(i, t)
		if near(x, z) then
			local spot = at(x, 0.1 + math.abs(math.sin(clock * 9 + i)) * 0.12, z) * turn(0, -(way - 1) * pi / 2, 0)
			for j, p in c.parts do
				p.CFrame = spot * c.rest[j]
			end
		end
	end
	if near(0, 0) then
		local a0 = clock * 0.22
		for _, s in spokes do
			local a = s.a + a0
			local rest = at(WHEEL) * turn(0, 0, a)
			if s.kind == "spoke" then
				s.part.CFrame = rest * at(0, 11.6, 0)
			elseif s.kind == "rim" then
				s.part.CFrame = rest * turn(0, 0, pi / 8) * at(0, 15.8, 0)
			else -- кабинки висят ровно и чуть качаются
				local p = (rest * at(0, 17.2, 0)).Position
				s.part.CFrame = at(p.X, p.Y - (if s.kind == "roof" then -0.4 else 2.2), p.Z + 1) * turn(0, 0, math.sin(clock * 1.6 + s.a) * 0.08)
			end
		end
	end
	for _, s in swings do
		if near(s.x, s.z) then
			local a = s.a + clock * s.pace
			s.part.CFrame = at(s.x + math.cos(a) * s.r, s.y, s.z + math.sin(a) * s.r) * turn(0, -a + pi / 2, 0) * s.rest
		end
	end
	placed = true
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local function refresh()
	local here = Level.id == "lunapark"
	park.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(function()
			ground()
			craters()
			floors()
			railway()
			wheel()
			houses()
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

-- Коробки стен и старый пол не видны: вместо них аттракционы и лунная пыль.
local function hide(child: Instance)
	if Level.id == "lunapark" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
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
