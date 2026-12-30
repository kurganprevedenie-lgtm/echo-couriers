-- Комната с сундуком: здесь сундук ждёт, трясётся и открывается, а питомец выходит.
-- У каждого питомца свой выход, движение и предметы вокруг (строка в Pets.luau, расчёт в PetMoves.luau).
-- Легендарный: темнота, молнии, сундук взлетает, силуэт, а потом у каждого своя большая концовка (FINALES).
-- Камеру двигает только эта комната, пока она открыта.
local Lighting = game:GetService("Lighting") :: any
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local ChestModel = require(Shared:WaitForChild("ChestModel"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local PetMoves = require(Shared:WaitForChild("PetMoves"))
local Pets = require(Shared:WaitForChild("Pets"))
local PetSounds = require(script.Parent:WaitForChild("PetSounds"))
local PetDecor = require(script.Parent:WaitForChild("PetDecor"))
local PetFinales = require(script.Parent:WaitForChild("PetFinales"))

local rgb, V, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local CENTER = V(0, 900, 0) -- высоко над всеми картами
local BASE = at(CENTER)

local PetRoom = {}
PetRoom.COLORS = {
	common = rgb(150, 205, 235), rare = rgb(80, 150, 255), epic = rgb(190, 100, 255), legendary = rgb(255, 200, 60), shop = rgb(255, 110, 170),
}
-- У каждого легендарного свой цвет лучей, молний и комнаты.
local LEGEND = { zvezdoryk = rgb(150, 110, 255), zharptica = rgb(255, 130, 30), cvetorog = rgb(255, 130, 200), leviafan = rgb(40, 220, 230), tortozavr = rgb(255, 130, 190), grifon = rgb(150, 140, 255), avrora = rgb(90, 240, 200), vulkasha = rgb(255, 110, 50), turbin = rgb(80, 180, 255), galaktion = rgb(190, 110, 255), gorynych = rgb(255, 70, 40) }
-- Сколько секунд сундук трясётся перед открытием, и сколько предметов летает вокруг.
local WAIT = { common = 1.1, rare = 1.7, epic = 2.6, legendary = 5.4, shop = 1.1 }
local COUNT = { common = 14, rare = 18, epic = 26, legendary = 48, shop = 24 }
local ENTER = 1.3 -- сколько питомец выходит
local DARK_UNTIL = 1.7 -- сколько легендарный стоит тёмным силуэтом

local stage = Instance.new("Folder")
stage.Name = "PetRoom"

local function part(parent: Instance, shape: string, size: Vector3, frame: CFrame, color: Color3, neon: boolean?, see: number?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if shape == "tube" then
		p.Shape = Enum.PartType.Cylinder
	elseif shape == "ball" then
		p.Shape = Enum.PartType.Ball
	end
	p.Size, p.CFrame, p.Color = size, frame, color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Transparency = see or 0
	p.Parent = parent
	return p
end

-- Декорации --------------------------------------------------------------------
local UP = turn(0, 0, pi / 2)
part(stage, "tube", V(1, 90, 90), BASE * at(0, -1.6, 0) * UP, rgb(24, 26, 52))
local pedestal = part(stage, "tube", V(0.9, 11, 11), BASE * at(0, -0.65, 0) * UP, rgb(52, 58, 104))
local ring = part(stage, "tube", V(0.7, 11.8, 11.8), BASE * at(0, -0.75, 0) * UP, rgb(90, 220, 255), true)
local top = part(stage, "tube", V(0.2, 9.4, 9.4), BASE * at(0, -0.1, 0) * UP, rgb(70, 78, 136))
local walls: { Part } = {}
for i = 0, 16 do
	local a = (i / 16 - 0.5) * pi * 1.25
	table.insert(walls, part(stage, "box", V(9, 60, 1), BASE * turn(0, a, 0) * at(0, 14, 34), rgb(24, 28, 62)))
end
local stars: { { part: Part, phase: number } } = {}
for i = 1, 44 do
	local a, y = (math.random() - 0.5) * pi * 1.1, math.random() * 26 - 2
	local size = 0.15 + math.random() * 0.3
	table.insert(stars, { part = part(stage, "ball", V(size, size, size), BASE * turn(0, a, 0) * at(0, y, 31), rgb(210, 230, 255), true), phase = i })
end
-- Лучи за спиной
local rays: { Part } = {}
for i = 1, 14 do
	rays[i] = part(stage, "box", V(if i % 2 == 0 then 1.7 else 0.8, 80, 0.1), BASE, rgb(255, 255, 255), true, 1)
end
-- Свет из-под крышки: веер лучей и мягкий столб
local shafts: { Part } = {}
for i = 1, 9 do
	shafts[i] = part(stage, "box", V(if i % 2 == 0 then 0.5 else 0.85, 9, 0.12), BASE, rgb(255, 255, 255), true, 1)
end
local column = part(stage, "tube", V(12, 3.2, 3.2), BASE, rgb(255, 255, 255), true, 1)
-- Кольца ударной волны
local waves: { Part } = {}
for i = 1, 4 do
	waves[i] = part(stage, "tube", V(0.12, 1, 1), BASE * UP, rgb(255, 255, 255), true, 1)
end
local lamp = part(stage, "box", V(1, 1, 1), CFrame.lookAt(CENTER + V(0, 11, -15), CENTER + V(0, 2, 0)), rgb(255, 255, 255), false, 1)
local spot = Instance.new("SpotLight")
spot.Face, spot.Angle, spot.Range, spot.Brightness, spot.Color = Enum.NormalId.Front, 75, 40, 1.6, rgb(255, 244, 226)
spot.Parent = lamp
local core = part(stage, "ball", V(1, 1, 1), BASE * at(0, 2.5, 0), rgb(255, 255, 255), true, 1)
local glow = Instance.new("PointLight")
glow.Range, glow.Brightness = 26, 0
glow.Parent = core
local sparks = Instance.new("ParticleEmitter")
sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
sparks.Lifetime, sparks.Speed = NumberRange.new(0.7, 1.4), NumberRange.new(9, 20)
sparks.Size = NumberSequence.new(1.1, 0)
sparks.SpreadAngle = Vector2.new(180, 180)
sparks.LightEmission, sparks.Rate, sparks.Enabled = 0.8, 0, false
sparks.Parent = core
local bloom = Instance.new("BloomEffect")
bloom.Intensity, bloom.Size, bloom.Threshold = 0.3, 20, 1.8

-- Молнии: ломаная от неба до цели и две короткие ветки, видны доли секунды.
type Bolt = { parts: { Part }, born: number }
local bolts: { Bolt } = {}
for i = 1, 5 do
	local parts = {}
	for j = 1, 15 do
		parts[j] = part(stage, "box", V(0.2, 1, 0.2), BASE, rgb(225, 235, 255), true, 1)
	end
	bolts[i] = { parts = parts, born = -9 }
end
local boltNext = 1

local function segment(p: Part, from: Vector3, to: Vector3, width: number)
	p.Size = V(width, width, (to - from).Magnitude + width * 0.5)
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
end

local clock = 0
local function strike(target: Vector3, color: Color3, width: number)
	local bolt = bolts[boltNext]
	boltNext = boltNext % #bolts + 1
	bolt.born = clock
	local from = target + V(math.random() * 12 - 6, 24, 5 + math.random() * 5)
	local points = { from }
	for i = 1, 8 do
		local k = i / 9
		points[i + 1] = from:Lerp(target, k) + V(math.random() - 0.5, (math.random() - 0.5) * 0.6, math.random() - 0.5) * 4.2 * (1 - k * 0.6)
	end
	points[10] = target
	for i = 1, 9 do
		segment(bolt.parts[i], points[i], points[i + 1], width * (1.3 - i * 0.05))
	end
	for b = 0, 1 do
		local point = points[4 + b * 2]
		local side = if math.random() < 0.5 then -1 else 1
		for j = 1, 3 do
			local to = point + V(side * (1 + math.random() * 1.6), -1.4 - math.random(), math.random() - 0.5)
			segment(bolt.parts[9 + b * 3 + j], point, to, width * (0.7 - j * 0.15))
			point = to
		end
	end
	for _, p in bolt.parts do
		p.Color = color
	end
end

-- Предметы, что летают вокруг ----------------------------------------------------
local WHITE, GOLD = rgb(250, 250, 255), rgb(255, 204, 70)
local NEON = Enum.Material.Neon
local function pick(i: number, list: { Color3 }): Color3
	return list[i % #list + 1]
end
local function single(shape: string, sx: number, sy: number, sz: number, colors: { Color3 }, material: Enum.Material?)
	return function(k, i)
		k[shape](0, 0, 0, sx, sy, sz, pick(i, colors), nil, material)
	end
end
local function star(k, i, colors, material)
	for j = 0, 2 do
		k.box(0, 0, 0, 0.9, 0.24, 0.2, pick(i, colors), turn(0, 0, j * pi / 3), material)
	end
end
local PROPS: { [string]: (any, number) -> () } = {
	nut = function(k, i)
		for j = 0, 2 do
			k.box(0, 0, 0, 0.75, 0.44, 0.26, pick(i, { rgb(190, 200, 216), GOLD }), turn(0, 0, j * pi / 3), Enum.Material.Metal)
		end
		k.tube(0, 0, 0, 0.3, 0.34, 0.34, rgb(40, 44, 66), turn(0, pi / 2, 0))
	end,
	spark = single("egg", 0.24, 0.75, 0.24, { rgb(255, 230, 110), rgb(255, 140, 50), rgb(130, 240, 255) }, NEON),
	cube = single("box", 0.55, 0.55, 0.55, { rgb(96, 226, 200), rgb(130, 200, 255), rgb(255, 160, 200) }),
	star = function(k, i) star(k, i, { rgb(255, 236, 130), WHITE, rgb(190, 160, 255) }, NEON) end,
	ring = function(k, i)
		for j = 0, 7 do
			local a = j * pi / 4
			k.egg(math.cos(a) * 0.4, math.sin(a) * 0.4, 0, 0.3, 0.3, 0.16, pick(i, { rgb(120, 255, 230), rgb(180, 130, 255) }), nil, NEON)
		end
	end,
	neon = single("box", 0.18, 1, 0.18, { rgb(255, 80, 200), rgb(80, 240, 255), rgb(190, 255, 90) }, NEON),
	rock = function(k, i)
		k.box(0, 0, 0, 0.62, 0.5, 0.56, rgb(92, 78, 86), turn(0.5, i, 0.3), Enum.Material.Slate)
		k.egg(0.1, 0.24, 0, 0.36, 0.3, 0.36, rgb(255, 130, 40), nil, NEON)
	end,
	feather = function(k, i)
		k.egg(0, 0, 0, 0.36, 1.05, 0.1, pick(i, { rgb(255, 120, 40), rgb(255, 214, 80), rgb(230, 235, 246) }), turn(0, 0, 0.4))
		k.box(0.2, -0.45, 0, 0.06, 0.6, 0.06, WHITE, turn(0, 0, 0.4))
	end,
	yarn = function(k, i)
		k.egg(0, 0, 0, 0.7, 0.7, 0.7, pick(i, { rgb(230, 80, 100), rgb(90, 160, 240), rgb(255, 200, 80) }))
		k.egg(0, 0, 0, 0.74, 0.16, 0.74, WHITE, turn(0.6, 0, 0.5))
	end,
	crumb = single("egg", 0.4, 0.3, 0.4, { rgb(226, 170, 100), rgb(250, 214, 150) }),
	ticket = function(k, i)
		k.box(0, 0, 0, 0.95, 0.5, 0.06, pick(i, { rgb(255, 206, 60), rgb(90, 170, 240) }))
		k.box(0, 0.05, 0, 0.6, 0.1, 0.09, rgb(40, 44, 66))
	end,
	flower = function(k, i) PetModel.flower(k, 0, 0, 0, 0.9, pick(i, { rgb(255, 110, 160), rgb(120, 170, 255), rgb(255, 240, 250) })) end,
	acorn = function(k)
		k.egg(0, -0.1, 0, 0.5, 0.65, 0.5, rgb(196, 134, 70))
		k.egg(0, 0.2, 0, 0.6, 0.34, 0.6, rgb(120, 78, 46))
	end,
	steam = function(k)
		k.egg(0, 0, 0, 0.9, 0.75, 0.8, WHITE, nil, nil, 0.45)
		k.egg(0.35, 0.24, 0, 0.6, 0.55, 0.55, WHITE, nil, nil, 0.45)
	end,
	snow = function(k)
		for j = 0, 2 do
			k.box(0, 0, 0, 0.8, 0.12, 0.12, WHITE, turn(0, 0, j * pi / 3), NEON)
		end
	end,
	fish = function(k, i)
		local c = pick(i, { rgb(120, 200, 240), rgb(255, 160, 130), rgb(200, 214, 232) })
		k.egg(0, 0, 0, 0.95, 0.5, 0.3, c)
		k.egg(0.5, 0, 0, 0.3, 0.55, 0.16, c)
		k.egg(-0.28, 0.06, -0.14, 0.12, 0.12, 0.08, rgb(30, 32, 46))
	end,
	crystal = function(k, i)
		local c = pick(i, { rgb(150, 235, 255), rgb(150, 255, 215), rgb(215, 170, 255) })
		k.box(0, 0, 0, 0.42, 0.42, 0.42, c, turn(0.6, 0, pi / 4), NEON)
		k.box(0, 0.1, 0, 0.2, 1, 0.2, c, turn(0, pi / 4, 0), NEON)
	end,
	ember = function(k, i)
		k.egg(0, 0, 0, 0.42, 0.62, 0.42, pick(i, { rgb(255, 130, 40), rgb(255, 196, 70), rgb(255, 84, 50) }), nil, NEON)
		k.egg(0, 0.36, 0, 0.2, 0.36, 0.2, rgb(255, 224, 120), nil, NEON)
	end,
	banana = function(k)
		for j = -1, 1 do k.egg(j * 0.32, math.abs(j) * 0.16, 0, 0.48, 0.32, 0.32, rgb(255, 220, 70), turn(0, 0, j * 0.5)) end
		k.egg(0.62, 0.3, 0, 0.14, 0.2, 0.14, rgb(110, 80, 50))
	end,
	plane = function(k, i) -- бумажный самолётик
		local c = pick(i, { WHITE, rgb(140, 210, 255), rgb(255, 190, 110) })
		k.box(-0.22, 0.1, 0, 0.5, 0.06, 1.05, c, turn(0, 0.22, 0.35))
		k.box(0.22, 0.1, 0, 0.5, 0.06, 1.05, c, turn(0, -0.22, -0.35))
		k.box(0, -0.08, 0.05, 0.06, 0.34, 0.95, c:Lerp(rgb(90, 110, 160), 0.25))
	end,
	leaf = single("egg", 0.45, 0.85, 0.1, { rgb(110, 200, 90), rgb(240, 150, 50), rgb(230, 80, 60) }),
	drop = function(k)
		k.egg(0, -0.08, 0, 0.42, 0.5, 0.42, rgb(110, 200, 255), nil, Enum.Material.Glass, 0.15)
		k.egg(0, 0.22, 0, 0.2, 0.44, 0.2, rgb(170, 226, 255), nil, Enum.Material.Glass, 0.15)
	end,
	clover = function(k)
		for j = 0, 3 do
			local a = j * pi / 2 + pi / 4
			k.egg(math.cos(a) * 0.24, math.sin(a) * 0.24, 0, 0.42, 0.42, 0.12, rgb(80, 200, 100))
		end
	end,
	petal = single("egg", 0.5, 0.72, 0.12, { rgb(255, 150, 190), rgb(255, 214, 120), rgb(180, 220, 255), rgb(200, 160, 255), rgb(160, 236, 170) }),
	bubble = function(k)
		k.egg(0, 0, 0, 0.75, 0.75, 0.75, rgb(150, 236, 255), nil, Enum.Material.Glass, 0.5)
		k.egg(-0.16, 0.18, -0.26, 0.17, 0.17, 0.1, WHITE, nil, NEON)
	end,
	shell = function(k, i)
		for j = -1, 1 do
			k.egg(j * 0.2, 0, 0, 0.3, 0.7, 0.24, pick(i, { rgb(255, 180, 160), rgb(255, 240, 220) }), turn(0, 0, j * -0.4))
		end
	end,
	ink = single("egg", 0.6, 0.6, 0.6, { rgb(70, 40, 120), rgb(130, 80, 200) }),
	mud = single("egg", 0.6, 0.45, 0.6, { rgb(140, 94, 66), rgb(110, 72, 50) }),
	wool = single("egg", 0.75, 0.65, 0.65, { WHITE, rgb(255, 220, 230) }),
	milk = function(k)
		k.up(0, -0.1, 0, 0.6, 0.42, WHITE)
		k.up(0, 0.3, 0, 0.3, 0.26, WHITE)
		k.up(0, 0.48, 0, 0.1, 0.32, rgb(90, 160, 240))
	end,
	hay = single("box", 0.1, 1, 0.1, { rgb(240, 206, 100), rgb(220, 176, 70) }),
	coin = function(k)
		k.tube(0, 0, 0, 0.14, 0.75, 0.75, GOLD, turn(0, pi / 2, 0), Enum.Material.Metal)
		k.tube(0, 0, 0, 0.18, 0.46, 0.46, rgb(255, 230, 130), turn(0, pi / 2, 0), NEON)
	end,
	honey = function(k)
		k.up(0, 0, 0, 0.7, 0.55, rgb(255, 180, 40))
		k.up(0, 0.4, 0, 0.14, 0.62, rgb(255, 240, 200))
	end,
	sugar = single("box", 0.5, 0.5, 0.5, { WHITE, rgb(255, 236, 214) }),
	toast = function(k)
		k.box(0, -0.05, 0, 0.8, 0.7, 0.2, rgb(246, 206, 140))
		k.egg(0, 0.3, 0, 0.9, 0.4, 0.22, rgb(206, 142, 78))
	end,
	citrus = function(k, i)
		k.tube(0, 0, 0, 0.14, 0.85, 0.85, pick(i, { rgb(255, 214, 50), rgb(255, 160, 50), rgb(170, 220, 70) }), turn(0, pi / 2, 0))
		k.tube(0, 0, 0, 0.18, 0.62, 0.62, rgb(255, 250, 214), turn(0, pi / 2, 0))
	end,
	candy = function(k, i)
		k.egg(0, 0, 0, 0.6, 0.55, 0.55, pick(i, { rgb(255, 110, 170), rgb(120, 220, 255), rgb(255, 224, 100), rgb(160, 240, 150) }))
		k.egg(-0.42, 0, 0, 0.36, 0.42, 0.12, WHITE)
		k.egg(0.42, 0, 0, 0.36, 0.42, 0.12, WHITE)
	end,
	button = function(k, i)
		k.tube(0, 0, 0, 0.16, 0.8, 0.8, pick(i, { rgb(236, 92, 84), rgb(70, 175, 165), rgb(255, 205, 90) }), turn(0, pi / 2, 0))
		k.both(function(s) k.tube(s * 0.13, 0, 0, 0.2, 0.16, 0.16, rgb(60, 44, 60), turn(0, pi / 2, 0)) end)
	end,
	patch = function(k, i)
		k.box(0, 0, 0, 0.75, 0.75, 0.08, pick(i, { rgb(100, 150, 220), rgb(240, 140, 120), rgb(250, 215, 130), rgb(130, 200, 150) }), turn(0, 0, i * 0.7))
		k.box(0, 0, 0, 0.5, 0.08, 0.12, WHITE, turn(0, 0, i * 0.7))
		k.box(0, 0, 0, 0.08, 0.5, 0.12, WHITE, turn(0, 0, i * 0.7))
	end,
	note = function(k, i)
		local c = pick(i, { rgb(255, 214, 110), rgb(255, 150, 190), rgb(150, 220, 255) })
		k.egg(-0.14, -0.3, 0, 0.42, 0.32, 0.2, c, turn(0, 0, 0.4), NEON)
		k.box(0.05, 0.08, 0, 0.08, 0.8, 0.1, c, nil, NEON)
		k.box(0.2, 0.38, 0, 0.36, 0.14, 0.1, c, turn(0, 0, -0.5), NEON)
	end,
	moon = function(k, i) -- серпик из бусин
		for j = -2, 2 do
			local d = 0.34 - math.abs(j) * 0.07
			k.egg(math.cos(j * 0.6) * -0.4 + 0.2, math.sin(j * 0.6) * 0.42, 0, d, d + 0.06, 0.18, pick(i, { rgb(255, 240, 180), rgb(200, 215, 255) }), nil, NEON)
		end
	end,
	cloud = function(k)
		for j = -1, 1 do
			k.egg(j * 0.35, if j == 0 then 0.12 else 0, 0, 0.62, 0.55, 0.5, WHITE)
		end
	end,
}
PetRoom.PROPS = PROPS

-- Концовки легендарных: что вырастает вокруг. Возвращает функцию кадра. -------------
local FINALES: { [string]: (Instance) -> (number, CFrame) -> () } = {}
-- Звездорык: планеты ходят по кругу, падают кометы.
function FINALES.zvezdoryk(parent)
	local planets, comets = {}, {}
	for i, color in { rgb(255, 150, 90), rgb(110, 200, 255), rgb(200, 140, 255), rgb(140, 230, 150) } do
		planets[i] = part(parent, "ball", V(1, 1, 1) * (0.8 + i * 0.25), BASE, color)
	end
	for i = 1, 6 do
		comets[i] = part(parent, "box", V(0.22, 0.22, 4), BASE, WHITE, true, 0.25)
	end
	return function(t)
		for i, p in planets do
			local a, r = t * (1.5 - i * 0.2) + i * 1.6, 4.2 + i * 1.1
			p.CFrame = BASE * at(math.cos(a) * r, 3 + math.sin(a) * 1.8, math.sin(a) * r * 0.5 + 2)
		end
		for i, p in comets do
			local k = (t * 0.7 + i * 0.37) % 1
			local from = V((i * 0.618 % 1 - 0.2) * 22, 15, 9)
			local dir = V(-9, -11, -1)
			p.CFrame = CFrame.lookAt(CENTER + from + dir * k * 1.6, CENTER + from + dir * (k * 1.6 + 1))
		end
	end
end
-- Жар-птица: солнце с лучами за спиной и огненный круг на полу.
function FINALES.zharptica(parent)
	local sun = part(parent, "tube", V(0.2, 7, 7), BASE, rgb(255, 170, 40), true, 0.15)
	local beams, flames = {}, {}
	for i = 1, 16 do
		beams[i] = part(parent, "box", V(0.5, 3, 0.15), BASE, if i % 2 == 0 then rgb(255, 214, 80) else rgb(255, 90, 40), true)
		flames[i] = part(parent, "box", V(0.7, 2, 0.7), BASE, if i % 2 == 0 then rgb(255, 120, 30) else rgb(255, 220, 90), true, 0.2)
	end
	return function(t)
		local grow = math.min(t * 1.2, 1)
		sun.Size = V(0.2, 7 * grow + 0.1, 7 * grow + 0.1)
		sun.CFrame = BASE * at(0, 3.6, 5) * turn(0, pi / 2, 0)
		for i, p in beams do
			local a = i * pi / 8 + t * 0.35
			p.CFrame = BASE * at(0, 3.6, 5) * turn(0, 0, a) * at(0, (5 + math.sin(t * 4 + i) * 0.4) * grow, 0)
		end
		for i, p in flames do
			local a, h = i * pi / 8 + t * 0.2, (1.2 + math.sin(t * 9 + i * 2) * 0.7) * grow + 0.1
			p.Size = V(0.7, h, 0.7)
			p.CFrame = BASE * at(math.cos(a) * 5.2, h / 2, math.sin(a) * 5.2) * turn(0, a, 0)
		end
	end
end
-- Цветорог: радуга поднимается дугой, на концах облака.
function FINALES.cvetorog(parent)
	local colors = { rgb(255, 90, 100), rgb(255, 160, 70), rgb(255, 226, 90), rgb(110, 220, 120), rgb(90, 180, 255), rgb(170, 120, 255) }
	local arcs = {}
	for c, color in colors do
		for j = 1, 16 do
			table.insert(arcs, { part = part(parent, "box", V(1.75 - c * 0.08, 0.52, 0.3), BASE, color, true, 0.1), a = pi * (1 - (j - 0.5) / 16), r = 8.6 - c * 0.5, j = j })
		end
	end
	for _, x in { -7.2, 7.2 } do
		for j = -1, 1 do
			part(parent, "ball", V(2.6, 2.6, 2.6) * (1 - math.abs(j) * 0.25), BASE * at(x + j * 1.3, 0.4, 4), WHITE)
		end
	end
	return function(t)
		for _, arc in arcs do
			local shown = t * 20 > arc.j
			arc.part.CFrame = if shown then BASE * at(math.cos(arc.a) * arc.r, math.sin(arc.a) * arc.r * 0.95, 4.2) * turn(0, 0, arc.a + pi / 2) else BASE * at(0, -60, 0)
		end
	end
end
-- Левиафанчик: столбы воды бьют по кругу, как фонтаны.
function FINALES.leviafan(parent)
	local jets = {}
	for i = 1, 9 do
		local tube = part(parent, "tube", V(1, 1, 1), BASE, rgb(80, 210, 240), false, 0.35)
		tube.Material = Enum.Material.Glass
		jets[i] = { tube = tube, foam = part(parent, "ball", V(1.7, 1.7, 1.7), BASE, rgb(220, 255, 255), true, 0.2) }
	end
	local sea = part(parent, "tube", V(0.2, 26, 26), BASE * at(0, -0.9, 0) * UP, rgb(40, 150, 185), false, 0.45)
	return function(t)
		sea.Size = V(0.2, 24 + math.sin(t * 2), 24 + math.sin(t * 2))
		for i, jet in jets do
			local a = (i - 5) * 0.42 + pi / 2
			local h = (3 + 2.6 * math.sin(t * 2.6 - math.abs(i - 5) * 0.8)) * math.min(t, 1) + 0.6
			local x, z = math.cos(a) * 7.4, math.sin(a) * 7.4 - 1
			jet.tube.Size = V(h, 1, 1)
			jet.tube.CFrame = BASE * at(x, h / 2 - 1, z) * UP
			jet.foam.CFrame = BASE * at(x, h - 0.8, z)
		end
	end
end
-- Горыныч: три струи огня из трёх голов.
function FINALES.gorynych(parent)
	local balls = {}
	local colors = { rgb(255, 240, 140), rgb(255, 170, 50), rgb(255, 80, 30) }
	for i = 1, 36 do
		balls[i] = part(parent, "ball", V(0.6, 0.6, 0.6), BASE, WHITE, true)
	end
	return function(t, pet)
		for i, p in balls do
			local head, k = i % 3 - 1, (t * 1.4 + i / 36 * 3) % 1
			local fire = (t / 2.2) % 1 > 0.42 -- пламя идёт в такт дыханию
			local size = if fire then 0.4 + k * 1.5 else 0.05
			p.Size = V(size, size, size)
			p.Color = colors[math.min(math.floor(k * 3) + 1, 3)]
			p.Transparency = k * 0.7
			p.CFrame = pet * at(head * (1.3 + k * 3.8), (if head == 0 then 3.4 else 2.8) + k * (if head == 0 then 3.6 else 1.6), -1.4 - k * 2.2)
		end
	end
end
-- Тортозавр: за спиной вырастает торт в четыре яруса, свечи загораются по одной.
function FINALES.tortozavr(parent)
	local tiers, candles, flames, cherries = {}, {}, {}, {}
	local colors = { rgb(255, 140, 185), rgb(255, 246, 232), rgb(140, 84, 56), rgb(255, 205, 120) }
	for i = 1, 4 do
		tiers[i] = part(parent, "tube", V(1.8, 1, 1), BASE, colors[i])
		for j = 1, 6 do
			table.insert(cherries, { part = part(parent, "ball", V(0.7, 0.7, 0.7), BASE, rgb(230, 40, 60)), tier = i, a = j * pi / 3 + i })
		end
	end
	for i = 1, 7 do
		candles[i] = part(parent, "tube", V(1.3, 0.3, 0.3), BASE, pick(i, { rgb(120, 210, 255), rgb(255, 230, 110), rgb(160, 240, 160) }))
		flames[i] = part(parent, "ball", V(0.5, 0.5, 0.5), BASE, rgb(255, 190, 60), true)
	end
	return function(t)
		local tops = {}
		for i, p in tiers do
			local grow = math.clamp(t * 1.6 - (i - 1) * 0.55, 0, 1)
			local d = (11.5 - i * 2.1) * grow + 0.05
			p.Size = V(1.8, d, d)
			p.CFrame = BASE * at(0, i * 1.8 - 1.7, 8.5) * UP
			tops[i] = d
		end
		for _, c in cherries do
			local r = tops[c.tier] / 2 - 0.3
			c.part.CFrame = if r > 0.5 then BASE * at(math.cos(c.a + t * 0.3) * r, c.tier * 1.8 - 0.6, 8.5 + math.sin(c.a + t * 0.3) * r) else BASE * at(0, -60, 0)
		end
		for i, p in candles do
			local ready = t > 2 + i * 0.22
			local a = i * pi * 2 / 7
			local x, z = math.cos(a) * 1.15, 8.5 + math.sin(a) * 1.15
			p.CFrame = BASE * at(x, if t > 1.9 then 6.9 else -60, z) * UP
			local size = 0.42 + math.sin(t * 12 + i * 2) * 0.08
			flames[i].Size = V(size, size, size)
			flames[i].CFrame = BASE * at(x, if ready then 7.8 else -60, z)
		end
	end
end
-- Грифон Полночь: за спиной вырастают часы, стрелки бегут к двенадцати, цифры зажигаются по одной, и выходит луна.
function FINALES.grifon(parent)
	local face, C = V(0, 4.6, 7.5), turn(0, pi / 2, 0)
	local rim = part(parent, "tube", V(0.5, 1, 1), BASE, rgb(214, 160, 84))
	local dial = part(parent, "tube", V(0.6, 1, 1), BASE, rgb(38, 42, 96))
	local marks = {}
	for i = 1, 12 do
		marks[i] = part(parent, "box", V(0.4, if i % 3 == 0 then 1.4 else 0.8, 0.3), BASE, rgb(110, 105, 150))
	end
	local long = part(parent, "box", V(0.32, 4.4, 0.25), BASE, rgb(255, 236, 190))
	local short = part(parent, "box", V(0.46, 2.9, 0.25), BASE, rgb(255, 205, 110))
	local moon = part(parent, "ball", V(2.6, 2.6, 2.6), BASE, rgb(236, 240, 255), true)
	return function(t)
		local grow = math.min(t * 1.4, 1)
		local d = 11.5 * grow + 0.1
		rim.Size, dial.Size = V(0.5, d + 0.9, d + 0.9), V(0.6, d, d)
		rim.CFrame, dial.CFrame = BASE * at(face.X, face.Y, face.Z) * C, BASE * at(face.X, face.Y, face.Z - 0.1) * C
		local left = (1 - math.clamp((t - 0.6) / 2.4, 0, 1)) ^ 2 -- сколько осталось до полуночи
		for i, p in marks do
			local a = i * pi / 6
			p.CFrame = BASE * at(math.sin(a) * 4.8 * grow, face.Y + math.cos(a) * 4.8 * grow, face.Z - 0.5) * turn(0, 0, -a)
			local lit = t > 0.8 + i * 0.18
			p.Color = if lit then rgb(255, 224, 130) else rgb(110, 105, 150)
			p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
		local wide = if t > 0.6 then 0 else -80
		long.CFrame = BASE * at(0, face.Y + wide, face.Z - 0.7) * turn(0, 0, left * pi * 6) * at(0, 2, 0)
		short.CFrame = BASE * at(0, face.Y + wide, face.Z - 0.9) * turn(0, 0, left * pi / 2) * at(0, 1.3, 0)
		local rise = math.clamp((t - 2.6) / 1.4, 0, 1)
		moon.CFrame = BASE * at(7.5, if rise > 0 then -2 + 12 * (1 - (1 - rise) ^ 3) else -80, 8.5)
	end
end
-- Олень Аврора: за спиной из-под земли поднимается ледяной дворец, над ним полыхает северное сияние.
function FINALES.avrora(parent)
	local towers, bands = {}, {}
	for i = 1, 7 do
		local far = math.abs(i - 4)
		local h = 9.5 - far * 1.9
		local c = pick(i, { rgb(150, 222, 250), rgb(196, 240, 255), rgb(170, 200, 250) })
		towers[i] = {
			h = h, x = (i - 4) * 2.7, wait = far * 0.3,
			body = part(parent, "box", V(2.1, h, 2.1), BASE, c),
			tip = part(parent, "box", V(1.5, 1.5, 1.5), BASE, rgb(230, 250, 255), true),
			lamp = part(parent, "box", V(0.8, 1.3, 0.2), BASE, rgb(255, 222, 140), true),
		}
	end
	for i = 1, 30 do
		bands[i] = part(parent, "box", V(1.1, 4.5, 0.2), BASE, pick(i // 10 + 1, { rgb(100, 245, 190), rgb(90, 200, 250), rgb(200, 130, 250) }), true, 0.35)
	end
	return function(t)
		for _, w in towers do
			local k = math.clamp((t - 0.2 - w.wait) / 0.9, 0, 1)
			local up = 1 - (1 - k) ^ 3 + math.sin(k * pi) * 0.12
			local y = -1 + w.h * (up - 0.5)
			w.body.CFrame = BASE * at(w.x, if k > 0 then y else -80, 9) * turn(0, pi / 4, 0)
			w.tip.CFrame = BASE * at(w.x, if k > 0 then y + w.h / 2 + 0.5 else -80, 9) * turn(0.6, t * 0.5, pi / 4)
			w.lamp.CFrame = BASE * at(w.x, if t > 1.6 + w.wait * 2 then y + w.h * 0.2 else -80, 7.4)
		end
		for i, p in bands do
			local band, u = (i - 1) // 10, ((i - 1) % 10 + 0.5) / 10
			local grow = math.clamp((t - 1.2 - band * 0.35) / 1, 0, 1)
			local x = (u - 0.5) * 24
			p.CFrame = BASE * at(x, if grow > u * 0.6 then 11 + band * 1.6 + math.sin(x * 0.3 + t * 1.3 + band) * 1.5 else -80, 13 + band + math.cos(x * 0.25 + t) * 1.2) * turn(0, math.sin(x * 0.3 + t) * 0.3, 0)
		end
	end
end
-- Тирекс Вулкаша: за спиной вырастает вулкан, просыпается, открывает глаза и пускает в небо кольца дыма и салют из лавы.
function FINALES.vulkasha(parent)
	local tiers, streams, eyes, rings, bombs = {}, {}, {}, {}, {}
	for i = 1, 7 do tiers[i] = part(parent, "tube", V(1.5, 1, 1), BASE, if i == 7 then rgb(255, 130, 40) else pick(i, { rgb(98, 80, 94), rgb(114, 92, 100) }), i == 7) end
	for i = 1, 12 do streams[i] = part(parent, "ball", V(1.1, 1.1, 1.1), BASE, pick(i, { rgb(255, 120, 40), rgb(255, 186, 70) }), true) end
	for i = 1, 2 do eyes[i] = { part(parent, "ball", V(1.7, 1.7, 1.7), BASE, rgb(255, 250, 236)), part(parent, "ball", V(0.9, 0.9, 0.9), BASE, rgb(40, 32, 44)) } end
	for i = 1, 3 do
		rings[i] = {}
		for j = 1, 10 do rings[i][j] = part(parent, "ball", V(1, 1, 1), BASE, rgb(255, 214, 200), false, 0.2) end
	end
	for i = 1, 14 do bombs[i] = part(parent, "ball", V(0.7, 0.7, 0.7), BASE, pick(i, { rgb(255, 90, 40), rgb(255, 160, 50), rgb(255, 226, 110) }), true) end
	return function(t)
		local shiver = if t < 2.2 then math.sin(t * 50) * 0.06 else 0
		for i, p in tiers do
			local grow = math.clamp(t * 1.5 - (i - 1) * 0.22, 0, 1)
			local d = (13 - i * 1.55) * grow + 0.05
			p.Size = V(1.5, d, d)
			p.CFrame = BASE * at(shiver, i * 1.4 - 1.8, 9.5) * UP
		end
		for i, p in streams do -- потёки ползут вниз
			local k = (t * 0.22 + i / 12) % 1
			local a = -pi / 2 + (i % 4 - 1.5) * 0.55
			local r = 1.2 + k * 4.4
			p.CFrame = if t > 1.7 then BASE * at(math.cos(a) * r, 7.4 - k * 8.6, 9.5 + math.sin(a) * r) else BASE * at(0, -80, 0)
		end
		local open = t > 2.2
		for i, e in eyes do
			local s = i * 2 - 3
			e[1].CFrame = BASE * at(s * 1.25, if open then 4.8 else -80, 7.1)
			e[2].CFrame = BASE * at(s * 1.25 + math.sin(t * 1.6) * 0.18, if open then 4.8 else -80, 6.4)
		end
		for i, ring in rings do
			local k = ((t - 2.4) * 0.32 + i / 3) % 1
			for j, p in ring do
				local a = j * pi / 5
				local r = 1.2 + k * 3
				p.CFrame = if open then BASE * at(math.cos(a) * r, 9 + k * 8, 9.5 + math.sin(a) * r * 0.6) else BASE * at(0, -80, 0)
				p.Transparency = 0.2 + k * 0.8
			end
		end
		for i, p in bombs do
			local k = ((t - 2.4) * 0.55 + i * 0.618) % 1
			local a = i * 2.4
			p.CFrame = if open then BASE * at(math.cos(a) * k * 9, 8.6 + 22 * k * (1 - k) - k * 7, 9 - math.abs(math.sin(a)) * k * 2) else BASE * at(0, -80, 0)
		end
	end
end
-- Орёл Турбин: за спиной зажигаются две взлётные полосы, по ним одна за другой взлетают машины и рисуют в небе разноцветные петли.
function FINALES.turbin(parent)
	local lights, planes, trails, rings = {}, {}, {}, {}
	for i = 1, 20 do lights[i] = part(parent, "ball", V(0.5, 0.5, 0.5), BASE, if i % 2 == 0 then rgb(120, 240, 200) else rgb(255, 214, 110), true) end
	local colors = { rgb(255, 90, 90), rgb(255, 200, 80), rgb(90, 210, 255) }
	for i, c in colors do
		planes[i] = { part(parent, "box", V(0.7, 0.7, 2.6), BASE, WHITE), part(parent, "box", V(3.4, 0.16, 0.8), BASE, c), part(parent, "box", V(0.14, 0.9, 0.6), BASE, c), part(parent, "ball", V(0.6, 0.6, 0.6), BASE, c, true) }
		trails[i] = {}
		for j = 1, 16 do trails[i][j] = part(parent, "ball", V(0.6, 0.6, 0.6), BASE, c, true, 0.2) end
	end
	for i = 1, 8 do rings[i] = part(parent, "ball", V(3, 3, 3), BASE, WHITE, false, 0.15) end
	-- Путь: разбег по полосе, потом мёртвая петля
	local function path(t: number, i: number): Vector3
		local a = t * 2.1 - i * 0.75
		local x = (i - 2) * 4.4
		return V(x * 0.5 + math.sin(a) * 6.4 * (if i == 2 then -1 else 1), 7.4 - math.cos(a) * 4.6, 8 + i * 0.8)
	end
	return function(t)
		for i, p in lights do -- огни разбегаются от орла вдаль
			local side, far = (if i % 2 == 0 then 1 else -1), (i - 1) // 2
			local on = math.clamp(t * 3 - far * 0.35, 0, 1)
			local blink = if (t * 9 - far) % 5 < 1 then 1.7 else 1
			p.Size = V(0.5, 0.5, 0.5) * math.max(on * blink, 0.05)
			p.CFrame = BASE * at(side * (5.4 - far * 0.28), 0.1 + far * 0.12, far * 1.5 - 2)
		end
		for i, plane in planes do
			local start = 0.9 + i * 0.35
			local k = t - start
			local here, ahead = path(k, i), path(k + 0.03, i)
			local base = if k > 0 then CFrame.lookAt((BASE * at(here)).Position, (BASE * at(ahead)).Position) else BASE * at(0, -80, 0)
			plane[1].CFrame = base
			plane[2].CFrame = base * at(0, 0, 0.1)
			plane[3].CFrame = base * at(0, 0.5, 1.1)
			plane[4].CFrame = base * at(0, 0, -1.4)
			for j, p in trails[i] do
				local back = k - j * 0.085
				p.CFrame = if back > 0 then BASE * at(path(back, i)) else BASE * at(0, -80, 0)
				p.Transparency = 0.15 + j * 0.05
			end
		end
		for i, p in rings do -- пушистые облака внизу расходятся
			local a = i * pi / 4
			local r = 3 + math.clamp(t * 1.2, 0, 1) * 5
			p.CFrame = BASE * at(math.cos(a) * r, -0.7 + math.sin(t * 1.3 + i) * 0.2, 4.5 + math.sin(a) * r * 0.45)
		end
	end
end
-- Слон Галактион: за спиной раскрывается полосатый цирк, из-под купола шарят прожекторы, над ареной кружит карусель планет.
function FINALES.galaktion(parent)
	local panels, roof, flags, beams, planets, bulbs = {}, {}, {}, {}, {}, {}
	local red, cream = rgb(232, 72, 100), rgb(255, 244, 224)
	for i = 1, 13 do panels[i] = part(parent, "box", V(1.85, 8, 0.4), BASE, if i % 2 == 0 then cream else red) end
	for i = 1, 6 do roof[i] = part(parent, "tube", V(1.05, 1, 1), BASE, if i % 2 == 0 then cream else red) end
	for i = 1, 2 do flags[i] = part(parent, "box", if i == 1 then V(0.2, 2.6, 0.2) else V(2, 1.1, 0.12), BASE, if i == 1 then WHITE else GOLD) end
	for i = 1, 2 do beams[i] = part(parent, "box", V(1.1, 15, 0.2), BASE, rgb(255, 240, 180), true, 0.75) end
	local colors = { rgb(255, 150, 90), rgb(110, 210, 255), rgb(150, 230, 150), rgb(255, 150, 210), rgb(255, 226, 110) }
	for i, c in colors do planets[i] = { part(parent, "ball", V(1, 1, 1) * (1.1 + i % 3 * 0.25), BASE, c), part(parent, "tube", V(0.1, 2.5, 2.5), BASE, c:Lerp(WHITE, 0.5), false, 0.2) } end
	for i = 1, 14 do bulbs[i] = part(parent, "ball", V(0.55, 0.55, 0.55), BASE, if i % 2 == 0 then GOLD else rgb(255, 130, 200), true) end
	return function(t)
		local open = math.clamp(t * 1.1, 0, 1)
		open = open * open * (3 - 2 * open)
		for i, p in panels do -- шатёр раздвигается от середины
			local a = (i - 7) * 0.2 * open
			p.CFrame = BASE * at(math.sin(a) * 11, 3 * open - 4 * (1 - open), 1.4 + math.cos(a) * 9) * turn(0, a, 0)
		end
		for i, p in roof do
			local k = math.clamp(t * 1.6 - 0.8 - i * 0.12, 0, 1)
			local d = (23 - i * 3.6) * k + 0.05
			p.Size = V(1.05, d, d)
			p.CFrame = if k > 0 then BASE * at(0, 6.6 + i * 1, 10.6) * UP else BASE * at(0, -80, 0)
		end
		local up = t > 1.9
		flags[1].CFrame = BASE * at(0, if up then 14.4 else -80, 10.6)
		flags[2].CFrame = BASE * at(1.1, if up then 15.2 else -80, 10.6) * turn(0, math.sin(t * 6) * 0.25, 0)
		for i, p in beams do
			local side = i * 2 - 3
			p.CFrame = if t > 1.4 then BASE * at(side * 7.6, 10, 5.4) * turn(0, 0, side * -0.5 + math.sin(t * 1.5 + i * 2) * 0.3) * at(0, -7.5, 0) else BASE * at(0, -80, 0)
		end
		for i, p in planets do
			local a = t * 1.1 + i * pi * 2 / 5
			local r = 6.2 * math.clamp(t - 1.2, 0, 1)
			local spot = if t > 1.2 then BASE * at(math.cos(a) * r, 5.4 + math.sin(a * 2) * 0.7, 3 + math.sin(a) * r * 0.42) else BASE * at(0, -80, 0)
			p[1].CFrame = spot
			p[2].CFrame = spot * turn(0.35, 0, 0.3) * UP
		end
		for i, p in bulbs do -- лампочки бегут по краю арены
			local a = pi * (i - 0.5) / 14
			local on = if (math.floor(t * 8) + i) % 3 == 0 then 1.7 else 1
			p.Size = V(0.55, 0.55, 0.55) * on
			p.CFrame = BASE * at(math.cos(a) * 7.4, 0.1, 1 + math.sin(a) * 5.4)
		end
	end
end
PetRoom.FINALES = FINALES
local EPICS, MORE = PetFinales(part, BASE) -- у эпических концовки поменьше, MORE: добавки к легендарным
PetRoom.MORE = MORE
PetRoom.EPICS = EPICS

-- Состояние ----------------------------------------------------------------------
local opened = false
local saved: { [string]: any } = {}
local hazes: { Instance } = {}
local chest: any = nil
local chestId = ""
local chestT = 0
local accent = rgb(90, 220, 255)

type Show = {
	pet: Pets.Pet, body: any, t: number, wait: number, props: { any }, folder: Folder, color: Color3,
	finale: ((number, CFrame) -> ())?, epicAt: number?, more: ((number) -> ())?, nextCue: number, cues: { { any } }, dark: boolean, landed: boolean,
}
local show: Show? = nil
local shake, flash = 0, 0
local eye, focus = V(0, 6, -19), V(0, -1.4, 0)
PetRoom.flash = 0 -- белая вспышка на весь экран, рисует UiPets
PetRoom.done = false -- питомец вышел и встал на место

local BROWSE_EYE, BROWSE_FOCUS = V(0, 5, -18), V(0, -1.1, 0)
local SHOW_EYE, SHOW_FOCUS = V(0, 3.6, -11.5), V(0, 0.8, 0)

local LIGHT = { ClockTime = 0, Brightness = 2, Ambient = rgb(150, 152, 180), OutdoorAmbient = rgb(150, 152, 180), FogEnd = 100000, ExposureCompensation = 0 }

local function paint(color: Color3)
	accent = color
	ring.Color = color
	for i, p in walls do
		p.Color = rgb(24, 27, 60):Lerp(color, 0.1 + 0.08 * math.sin(i / 16 * pi))
	end
	top.Color = rgb(70, 78, 136):Lerp(color, 0.2)
	pedestal.Color = rgb(52, 58, 104):Lerp(color, 0.1)
end

-- power: от 0 до 1, box: где стоит сундук.
local function shine(power: number, box: CFrame)
	for i, p in shafts do
		p.Transparency = if power <= 0 then 1 else 1 - power * (if i % 2 == 0 then 0.55 else 0.35)
		if power > 0 then
			local long = 4 + power * 9
			p.Size = V(p.Size.X, long, 0.12)
			p.CFrame = box * at(0, 2.1, 0.2) * turn(0, 0, (i - 5) * 0.17 + math.sin(clock * 1.4 + i) * 0.05) * at(0, long / 2, 0)
		end
	end
	column.Transparency = if power <= 0 then 1 else 1 - power * 0.3
	column.CFrame = box * at(0, 8, 0) * UP
end

local function clearShow()
	if show then
		show.body.model:Destroy()
		show.folder:Destroy()
		show = nil
	end
	for _, p in rays do
		p.Transparency = 1
	end
	for _, p in waves do
		p.Transparency = 1
	end
	shine(0, CFrame.identity)
	for _, bolt in bolts do
		bolt.born = -9
	end
	glow.Brightness, spot.Brightness = 0, 1.6
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness = LIGHT.Ambient, LIGHT.OutdoorAmbient, LIGHT.Brightness
	shake, flash, PetRoom.flash, PetRoom.done = 0, 0, 0, false
end

function PetRoom.open()
	if opened then
		return
	end
	opened = true
	for name, value in LIGHT do
		saved[name] = Lighting[name]
		Lighting[name] = value
	end
	for _, child in Lighting:GetChildren() do
		if child:IsA("Atmosphere") or child:IsA("BloomEffect") then
			table.insert(hazes, child)
			child.Parent = nil
		end
	end
	bloom.Parent = Lighting
	stage.Parent = workspace
end

function PetRoom.close()
	if not opened then
		return
	end
	clearShow()
	PetSounds.stop()
	opened = false
	stage.Parent = nil
	bloom.Parent = nil
	for name, value in saved do
		Lighting[name] = value
	end
	for _, child in hazes do
		child.Parent = Lighting
	end
	table.clear(hazes)
end

local decor: Folder? = nil
local decors: { [string]: Folder } = {}
-- Поставить сундук. Новый падает сверху.
function PetRoom.chest(id: string)
	clearShow()
	if chestId ~= id or not chest then
		if chest then
			chest.model:Destroy()
		end
		chest = ChestModel.new(id)
		chest.model.Parent = stage
		chestId, chestT = id, 0
		-- Комната карты: собираем один раз, потом только меняем.
		if decor then
			decor.Parent = nil
		end
		decor = decors[id] or PetDecor.new(id, BASE)
		decors[id] = decor :: Folder
		decor.Parent = stage
		for _, p in shafts do
			p.Color = ChestModel.glow[id]:Lerp(WHITE, 0.45)
		end
		column.Color = ChestModel.glow[id]
	end
	paint(ChestModel.glow[id])
end

local function prop(kind: string, i: number, parent: Instance)
	local body = PetModel.make("Prop", function(k)
		PROPS[kind](k, i)
	end)
	body.model.Parent = parent
	return body
end

-- Начать открытие: сундук трясётся, потом выходит питомец.
function PetRoom.reveal(id: string)
	clearShow()
	local pet = Pets.byId[id]
	local rarity = pet.rarity
	local legend = rarity == "legendary"
	local wait = WAIT[rarity]
	local folder = Instance.new("Folder")
	folder.Name = "Show"
	folder.Parent = stage
	local body = PetModel.new(id, if legend then 1.45 else 1.25)
	PetModel.pose(body, BASE * at(0, -80, 0), 0, 0)
	body.model.Parent = stage
	local props = {}
	for i = 1, COUNT[rarity] do
		props[i] = prop(pet.prop, i, folder)
		PetModel.place(props[i], BASE * at(0, -80, 0), {})
	end
	local color = LEGEND[id] or PetRoom.COLORS[rarity]
	-- Что и когда случается один раз: время, что сделать.
	local cues: { { any } } = {}
	local function cue(time: number, what: () -> ())
		table.insert(cues, { time, what })
	end
	if legend then
		cue(0.05, function() PetSounds.play("thunder", 0.5, 0.8) end)
		for i, time in { 1.1, 1.9, 2.5, 3, 3.4, 3.75, 4.05, 4.3 } do
			cue(time, function()
				local near = i > 4 -- последние бьют прямо в сундук
				strike(CENTER + (if near then V(0, 4, 0) else V((i % 2 * 2 - 1) * (4 + math.random() * 3), -0.6, math.random() * 4)), color:Lerp(WHITE, 0.55), if near then 0.34 else 0.24)
				shake, flash = math.max(shake, 0.35 + i * 0.07), 0.35 + i * 0.04
				PetSounds.play("zap", 0.8, 0.9 + i * 0.05)
				if i % 3 == 1 then
					PetSounds.play("thunder", 0.9, 0.95 + i * 0.02)
				end
			end)
		end
		cue(wait + ENTER + 0.4, function() -- последняя молния: силуэт становится цветным
			for i = -1, 1 do
				strike(CENTER + V(i * 5, -0.4, 1.5), color:Lerp(WHITE, 0.5), 0.4)
			end
			shake, flash = 1.1, 1
			PetSounds.play("thunderBig")
			PetSounds.play("sparkle")
			PetSounds.voice(id)
			sparks:Emit(90)
		end)
	else
		local beats = if rarity == "epic" then 5 elseif rarity == "rare" then 3 else 2
		for i = 1, beats do
			cue(wait * i / (beats + 1), function()
				shake = 0.1 + i * 0.05
				PetSounds.thud(i / beats)
				sparks:Emit(4 * i)
			end)
		end
		cue(wait + ENTER * 0.85, function()
			PetSounds.voice(id)
		end)
	end
	cue(wait, function()
		PetSounds.play("open")
		PetSounds.play("magic", if legend then 1.3 else 0.8, if rarity == "common" then 1.2 else 1)
		shake = if legend then 1.2 elseif rarity == "epic" then 0.55 else 0.25
		flash = if legend then 1 elseif rarity == "epic" then 0.7 elseif rarity == "rare" then 0.45 else 0.25
		sparks:Emit(if legend then 120 elseif rarity == "epic" then 70 else 34)
	end)
	if rarity == "epic" or rarity == "shop" then
		cue(wait + ENTER, function() PetSounds.play("sparkle", 0.8) end)
	end
	if FINALES[id] then
		cue(wait + ENTER + 1.6, function() PetSounds.play("fanfare", 0.8) end)
	end
	table.sort(cues, function(a, b) return a[1] < b[1] end)
	sparks.Color = ColorSequence.new(color, WHITE)
	core.CFrame = BASE * at(0, 2.5, 0)
	glow.Color = color
	paint(if legend then color else ChestModel.glow[pet.map] or color)
	ring.Color = color
	for _, p in rays do
		p.Color = color
	end
	for _, p in waves do
		p.Color = color
	end
	if legend then
		PetModel.shade(body, true)
	end
	show = { pet = pet, body = body, t = 0, wait = wait, props = props, folder = folder, color = color, finale = nil, nextCue = 1, cues = cues, dark = legend, landed = false }
end

-- Пропустить ожидание: сразу стоящий питомец.
function PetRoom.skip()
	if show and not PetRoom.done then
		PetSounds.stop()
		show.t = show.wait + ENTER + (if show.dark then DARK_UNTIL else 0)
		while show.cues[show.nextCue] and show.cues[show.nextCue][1] <= show.t do
			show.nextCue += 1
		end
		PetSounds.voice(show.pet.id)
	end
end

local function ease(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function updateShow(s: Show, dt: number)
	s.t += dt
	local t, wait, legend = s.t, s.wait, s.pet.rarity == "legendary"
	while s.cues[s.nextCue] and t >= s.cues[s.nextCue][1] do
		s.cues[s.nextCue][2]()
		s.nextCue += 1
	end
	-- Сундук
	if chest then
		if t < wait then
			local k = t / wait
			local power = k * k * (if legend then 0.5 else 0.3)
			local lift = if legend then ease((t - 1) / 3.6) * 3 else math.abs(math.sin(k * pi * 3)) * k * 0.7
			local spin = if legend then ease((t - 1.5) / 4) ^ 2 * 26 else 0
			local shrink = if legend then 1 - ease((t - wait + 0.4) / 0.4) * 0.75 else 1 + math.sin(t * 22) * 0.03 * k
			ChestModel.pose(chest, BASE * at(math.sin(t * 47) * power, lift, 0) * turn(0, spin, math.sin(t * 39) * power * 0.3), k * 0.12 * math.abs(math.sin(t * 16)), shrink)
			shine(ease((k - 0.35) / 0.65) * (0.4 + 0.25 * math.abs(math.sin(t * 16))), BASE * at(0, lift, 0)) -- свет рвётся наружу всё сильнее
		else
			local k = ease((t - wait) / 0.35)
			local gone = ease((t - wait - 0.35) / 0.4)
			shine(math.min(k * 1.6, 1) * (1 - ease((t - wait - 0.2) / 0.7)), BASE * at(0, if legend then 3 else 0, 0))
			ChestModel.pose(chest, BASE * at(0, (if legend then 3 else 0) - gone * 2, gone * 3), k, 1 - gone * 0.98)
			if gone >= 1 then
				ChestModel.pose(chest, BASE * at(0, -80, 0), 0)
			end
		end
	end
	-- Темнота перед легендарным
	if legend then
		local dark = ease(t / 1) * (1 - ease((t - wait - ENTER - 0.4) / 0.6))
		Lighting.Ambient = LIGHT.Ambient:Lerp(rgb(26, 26, 50), dark)
		Lighting.OutdoorAmbient = Lighting.Ambient
		Lighting.Brightness = 2 - dark * 1.7
		spot.Brightness = 1.6 - dark * 1.4
	end
	local after = t - wait
	glow.Brightness = if after < 0 then ease(t / wait) * 3 else 0.5 + math.max(1 - after, 0) * 6 -- потом гаснет, иначе светлые питомцы белеют
	core.Transparency = 1
	-- Лучи и кольца
	local strong = if legend then 0.66 elseif s.pet.rarity == "epic" then 0.72 elseif s.pet.rarity == "common" then 0.88 else 0.76
	-- Лучи всегда выходят ровно из-за питомца, откуда бы ни смотрела камера.
	local heart = CENTER + V(0, 1.8, 0)
	local fan = CFrame.lookAt(heart + (heart - (CENTER + eye)).Unit * 9, CENTER + eye)
	for i, p in rays do
		p.Transparency = if after < 0 then 1 else 1 - (1 - strong) * ease(after / 0.5)
		p.CFrame = fan * at(0, 0, (i % 2) * 0.2) * turn(0, 0, i * 2 * pi / #rays + t * 0.25 * (if i % 2 == 0 then 1 else -0.6)) * at(0, 40, 0)
	end
	for i, p in waves do
		local k = (after - (i - 1) * 0.22) / 1.1
		local on = k > 0 and k < 1 and (legend or i <= (if s.pet.rarity == "epic" then 3 else 1))
		p.Transparency = if on then 0.2 + k * 0.8 else 1
		if on then
			p.Size = V(0.12, 2 + k * 32, 2 + k * 32)
			p.CFrame = BASE * at(0, 0.15 + i * 0.1, 0) * UP
		end
	end
	if after < 0 then
		return
	end
	-- Питомец
	local k = math.min(after / ENTER, 1)
	local x, y, z, rx, ry, rz, grow = PetMoves.enter[s.pet.enter](k)
	local run = 1.2
	local lively = after - ENTER - (if s.dark or legend then DARK_UNTIL - 1.1 else 0.1)
	if lively > 0 then
		local soft = math.min(lively * 2, 1)
		local ax, ay, az, arx, ary, arz, arun = PetMoves.act[s.pet.act](lively)
		x, y, z = ax * soft, ay * soft, az * soft
		rx, ry, rz, run, grow = arx * soft, ary * (if s.pet.act == "spin" then 1 else soft), arz * soft, arun, 1
	end
	local place = BASE * at(x, y, z) * turn(0, ry - 0.3 * (1 - math.min(k, 1)), 0) * turn(rx, 0, rz)
	PetModel.pose(s.body, place, t, run, grow)
	if s.dark and after > ENTER + 0.4 then
		s.dark = false
		PetModel.shade(s.body, false)
		local make = FINALES[s.pet.id]
		s.finale = if make then make(s.folder) else nil
		s.more = if MORE[s.pet.id] then MORE[s.pet.id](s.folder) else nil
	end
	-- Эпический встал на место: за спиной вырастает его концовка.
	if not legend and EPICS[s.pet.id] and after > ENTER + 0.2 then
		if not s.finale then
			s.finale = EPICS[s.pet.id](s.folder)
			s.epicAt = after
		end
		(s.finale :: any)(after - (s.epicAt or 0), place)
	end
	-- Предметы вокруг
	local since = after - (if legend then ENTER + 0.4 else 0.5)
	if since > 0 and not s.dark then
		local move, n, size = PetMoves.pattern[s.pet.pattern], #s.props, math.min(since * 2, 1) * (if legend then 0.95 else 0.9)
		for i, p in s.props do
			local px, py, pz, ps = move(i, n, since)
			PetModel.place(p, BASE * at(px, py, pz) * turn(since * 1.2 + i, since * 1.7 + i * 2, 0), {}, math.max(ps * size, 0.02))
		end
		if s.more then
			s.more(since)
		end
		if s.finale and legend then
			s.finale(since, place)
		end
	end
	if not s.landed and after >= ENTER + (if legend then DARK_UNTIL else 0) then
		s.landed = true
		PetRoom.done = true
	end
end

function PetRoom.update(dt: number)
	if not opened then
		return
	end
	clock += dt
	chestT += dt
	if show then
		updateShow(show, dt)
	elseif chest then
		-- Ждёт: дышит, иногда подпрыгивает и приоткрывается
		local fall = math.min(chestT / 0.45, 1)
		local beat = (chestT % 3.4) / 0.6
		local hop = if chestT > 1 and beat < 1 then math.sin(beat * pi) else 0
		ChestModel.pose(chest, BASE * at(0, (1 - fall * fall) * 9 + hop * 0.6, 0) * turn(0, math.sin(chestT * 0.8) * 0.28, math.sin(beat * pi * 3) * hop * 0.07), hop * 0.16, 1)
		shine(hop * 0.35, BASE * at(0, hop * 0.6, 0))
	end
	for _, star in stars do
		star.part.Transparency = 0.45 + 0.45 * math.sin(clock * 2 + star.phase * 1.7)
	end
	for _, bolt in bolts do
		local age = clock - bolt.born
		local see = if age < 0.07 then 0 elseif age < 0.11 then 0.8 elseif age < 0.2 then 0.1 else math.min(0.1 + (age - 0.2) * 5, 1)
		for _, p in bolt.parts do
			p.Transparency = see
		end
	end
	shake = math.max(shake - dt * 1.8, 0)
	flash = math.max(flash - dt * 2.6, 0)
	if Players.LocalPlayer:GetAttribute("Calm") then -- игрок выключил тряску и вспышки
		shake, flash = 0, 0
	end
	PetRoom.flash = flash
	local wantedEye, wantedFocus = BROWSE_EYE, BROWSE_FOCUS
	if show then
		local after = show.t - show.wait
		local close = if after < 0 then ease(show.t / show.wait) * 3 else 0
		wantedEye = SHOW_EYE + V(math.sin(show.t * 0.5) * (if after > 0 then 4 else 1), 0, close)
		wantedFocus = SHOW_FOCUS + V(0, if show.pet.rarity == "legendary" then 0.9 else 0, 0)
		if show.pet.rarity == "legendary" and after > 0 then
			wantedEye -= V(0, -0.4, 2.5)
		end
	end
	local k = 1 - math.exp(-5 * dt)
	eye = eye:Lerp(wantedEye, k)
	focus = focus:Lerp(wantedFocus, k)
	local jolt = V(math.sin(clock * 91), math.cos(clock * 77), 0) * shake * 0.5
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(CENTER + eye + jolt, CENTER + focus + jolt)
end

return PetRoom
