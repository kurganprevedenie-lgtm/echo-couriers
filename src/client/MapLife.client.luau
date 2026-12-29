-- Живые мелочи карт: корабли, рыбы, бабочки, куры, снег. Только украшение: не твёрдое, на дорогу не ложится.
-- Карту собираем один раз при первом заходе. Двигаем только то, что рядом с камерой: телефону легче.
-- Новой карте: своя функция в LIFE. Сами карты делают City, Moscow, Garden, Abyss, Village, Kitchen и Attic.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local PetModel = require(Shared:WaitForChild("PetModel"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local M = Enum.Material
local V, rgb, move, turn = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
local pi = math.pi
local NEAR = 90 -- дальше от середины экрана мелочи замирают
local SMOKE, SPARKLE = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"

-- at: где сейчас, near = nil: двигать всегда
type Thing = { at: Vector3, near: number?, step: (self: Thing, t: number, dt: number, car: Vector3, focus: Vector3) -> () }
type Life = { folder: Folder, things: { Thing } }

local folder: Folder
local things: { Thing }
local random: Random

local function part(shape: Enum.PartType, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?, alpha: number?): Part
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame, p.Color = shape, size, at, color
	p.Material, p.Transparency = material or M.SmoothPlastic, alpha or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = folder
	return p
end
local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?, alpha: number?): Part
	return part(Enum.PartType.Block, size, at, color, material, alpha)
end
local function emitter(at: Vector3, texture: string, props: { [string]: any }): ParticleEmitter
	local spot = part(Enum.PartType.Block, Vector3.one, CFrame.new(at), Color3.new(), nil, 1)
	local e = Instance.new("ParticleEmitter") :: any
	e.Texture = texture
	for name, value in props do
		e[name] = value
	end
	e.Parent = spot
	return e
end
local function creature(scale: number, pivots: { [string]: Vector3 }, build: (k: any) -> ()): PetModel.Body
	local body = PetModel.make("Life", build, scale)
	body.pivots = pivots
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	body.model.Parent = folder
	return body
end
local function add(at: Vector3, near: number?, step: any): Thing
	local thing = { at = at, near = near, step = step }
	table.insert(things, thing)
	return thing
end
-- Свободное место внутри карты.
local function free(radius: number): (number, number)
	local half = Level.size / 2 - 8
	for _ = 1, 60 do
		local x, z = random:NextNumber(-half, half), random:NextNumber(-half, half)
		if not Level.blocked(x, z, radius) then
			return x, z
		end
	end
	return 0, 0
end
local function facing(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

-- Летает восьмёркой вокруг своего места: бабочки, пчёлы, мотыльки.
local WINGS = { wingL = V(-0.1, 0, 0), wingR = V(0.1, 0, 0) }
local function flutter(home: Vector3, body: PetModel.Body, wide: number, pace: number, flap: number)
	local shift = random:NextNumber(0, 20)
	add(home, NEAR, function(_, t: number)
		local a = t * pace + shift
		local x, z = math.sin(a) * wide, math.sin(a * 2) * wide * 0.5
		local dx, dz = math.cos(a), math.cos(a * 2)
		local wing = math.sin(t * flap + shift) * 1.1
		PetModel.place(body, move(home + V(x, math.sin(a * 3) * 0.8, z)) * turn(0, facing(dx, dz), 0), { wingL = turn(0, 0, -wing), wingR = turn(0, 0, wing) })
	end)
end
local function butterfly(home: Vector3, color: Color3)
	flutter(home, creature(1, WINGS, function(k)
		k.egg(0, 0, 0, 0.22, 0.22, 1.1, rgb(60, 45, 60))
		k.both(function(s)
			k.g(if s < 0 then "wingL" else "wingR")
			k.egg(s * 0.62, 0, -0.25, 1.1, 0.08, 1, color)
			k.egg(s * 0.5, 0, 0.42, 0.75, 0.08, 0.7, color:Lerp(Color3.new(1, 1, 1), 0.45))
		end)
	end), random:NextNumber(3, 6), random:NextNumber(0.5, 0.9), 13)
end

local LIFE: { [string]: () -> () } = {}

function LIFE.dock()
	-- Планета с кольцом под станцией и корабли вокруг.
	local home = V(-175, -95, -190)
	part(Enum.PartType.Ball, V(150, 150, 150), move(home), rgb(95, 120, 215))
	part(Enum.PartType.Ball, V(150.6, 150.6, 150.6), move(home + V(3, 4, 3)), rgb(130, 215, 235), M.SmoothPlastic, 0.72)
	local tilt = move(home) * turn(0.35, 0, 0.3)
	part(Enum.PartType.Cylinder, V(0.6, 260, 260), tilt * turn(0, 0, pi / 2), rgb(255, 205, 140), M.SmoothPlastic, 0.55)
	part(Enum.PartType.Cylinder, V(0.8, 215, 215), tilt * turn(0, 0, pi / 2), rgb(255, 160, 150), M.SmoothPlastic, 0.5)
	for i = 1, 3 do
		local color = ({ rgb(255, 154, 53), rgb(110, 205, 255), rgb(255, 120, 170) })[i]
		local ship = creature(2.1, {}, function(k)
			k.egg(0, 0, 0, 2, 1.5, 5, rgb(236, 240, 250))
			k.egg(0, 0.5, -1.1, 1.2, 1, 1.8, rgb(90, 220, 255), nil, M.Neon)
			k.both(function(s)
				k.box(s * 1.7, -0.1, 1, 2.4, 0.2, 1.4, color, turn(0, s * -0.4, 0))
				k.egg(s * 0.6, 0, 2.5, 0.6, 0.6, 0.9, rgb(255, 210, 110), nil, M.Neon)
			end)
			k.box(0, 0.9, 1.7, 0.25, 1.3, 1.2, color)
		end)
		local far, height, pace = 128 + i * 14, -6 + i * 7, (if i == 2 then -1 else 1) * (0.1 + i * 0.02)
		add(V(0, 0, 0), nil, function(_, t: number)
			local a = t * pace + i * 2.1
			PetModel.place(ship, move(math.cos(a) * far, height + math.sin(t + i) * 1.5, math.sin(a) * far) * turn(0, facing(-math.sin(a) * pace, math.cos(a) * pace), pace * -1.6), {})
		end)
	end
	-- Конвейер с посылками за северной стеной.
	local edge = Level.size / 2 + 9
	box(V(190, 1.4, 7), move(0, 2, -edge), rgb(48, 58, 92))
	box(V(190, 0.5, 0.6), move(0, 2.9, -edge + 3.4), rgb(255, 154, 53), M.Neon)
	box(V(190, 0.5, 0.6), move(0, 2.9, -edge - 3.4), rgb(255, 154, 53), M.Neon)
	local loads = {}
	for i = 1, 11 do
		local size = 3 + i % 3 * 0.7
		loads[i] = { box(V(size, size * 0.8, size), move(0, 0, 0), ({ rgb(222, 165, 105), rgb(120, 190, 255), rgb(255, 185, 90), rgb(150, 225, 175) })[i % 4 + 1]), box(V(0.7, size * 0.8 + 0.1, size + 0.1), move(0, 0, 0), rgb(255, 246, 220)) }
	end
	add(V(0, 0, 0), nil, function(_, t: number)
		for i, load in loads do
			local x = (t * 7 + i * 17) % 187 - 93.5
			for _, p in load do
				p.CFrame = move(x, 2.7 + load[1].Size.Y / 2, -edge)
			end
		end
	end)
	-- Роботы-грузчики ходят вдоль боковых стен снаружи.
	for i = 1, 4 do
		local side = if i % 2 == 0 then 1 else -1
		local bot = creature(1.3, { legA = V(-0.6, 1, 0), legB = V(0.6, 1, 0) }, function(k)
			local c = ({ rgb(255, 206, 78), rgb(110, 205, 255), rgb(150, 230, 160), rgb(255, 150, 120) })[i]
			k.box(0, 2, 0, 2.2, 1.8, 1.6, c)
			k.egg(0, 3.5, 0, 1.9, 1.5, 1.6, rgb(240, 244, 252))
			k.eyes(0.42, 3.6, -0.72, 0.5, "robot")
			k.box(0, 2.3, -1.7, 2, 1.5, 1.5, rgb(214, 160, 100))
			k.g("legA") k.box(-0.6, 0.55, 0, 0.6, 1.1, 0.8, rgb(60, 70, 100))
			k.g("legB") k.box(0.6, 0.55, 0, 0.6, 1.1, 0.8, rgb(60, 70, 100))
		end)
		local z0, x = if i < 3 then -45 else 45, side * (Level.size / 2 + 7)
		box(V(7, 1, 74), move(x, -0.5, z0), rgb(48, 58, 92)) -- мостик под ногами
		add(V(x, 0, z0), NEAR + 30, function(self: Thing, t: number)
			local a = t * 0.22 + i
			local z = z0 + math.sin(a) * 30
			local step = math.sin(t * 7) * 0.5
			self.at = V(x, 0, z)
			PetModel.place(bot, move(x, math.abs(math.sin(t * 7)) * 0.15, z) * turn(0, facing(0, math.cos(a)), 0), { legA = turn(step, 0, 0), legB = turn(-step, 0, 0) })
		end)
	end
	-- Дроны-почтальоны летают над крышами.
	for i = 1, 5 do
		local x, z = random:NextNumber(-70, 70), random:NextNumber(-70, 70)
		local color = ({ rgb(255, 206, 78), rgb(255, 130, 160), rgb(130, 235, 200) })[i % 3 + 1]
		local drone = creature(1, { spin = V(0, 0, 0) }, function(k)
			k.egg(0, 0, 0, 1.6, 1, 1.6, color)
			k.egg(0, 0, -0.7, 0.7, 0.5, 0.4, rgb(110, 250, 255), nil, M.Neon)
			k.box(0, -1.1, 0, 1, 0.8, 1, rgb(214, 160, 100))
			for _, side in { V(1, 0, 1), V(-1, 0, 1), V(1, 0, -1), V(-1, 0, -1) } do
				k.up(side.X * 1.1, 0.35, side.Z * 1.1, 0.08, 1.2, rgb(225, 235, 250))
			end
		end)
		add(V(x, 0, z), NEAR + 20, function(self: Thing, t: number)
			local a = t * 0.3 + i * 2
			local at = V(x + math.cos(a) * 18, 13 + math.sin(t * 1.5 + i) * 0.6, z + math.sin(a) * 18)
			self.at = at
			PetModel.place(drone, move(at) * turn(0, facing(-math.sin(a), math.cos(a)), 0) * turn(-0.12, 0, 0), {})
		end)
	end
	-- Пар из люков и мигающие лампы по углам.
	for i, corner in { V(1, 0, 1), V(-1, 0, 1), V(1, 0, -1), V(-1, 0, -1) } do
		local spot = corner * (Level.size / 2 + 4)
		emitter(spot + V(0, 1, 0), SMOKE, { Rate = 3, Lifetime = NumberRange.new(1.5, 2.6), Speed = NumberRange.new(4, 7), Size = NumberSequence.new(1.5, 6), Transparency = NumberSequence.new(0.6, 1), Color = ColorSequence.new(rgb(215, 230, 255)) })
		box(V(1, 9, 1), move(spot + V(0, 4.5, 0)), rgb(60, 72, 110))
		local lamp = part(Enum.PartType.Ball, V(2.4, 2.4, 2.4), move(spot + V(0, 9.6, 0)), rgb(255, 120, 90), M.Neon)
		add(spot, nil, function(_, t: number)
			lamp.Transparency = 0.35 + 0.35 * math.sin(t * 2 + i * 1.6) -- мягко, без вспышек
		end)
	end
end

function LIFE.moscow()
	-- Снег идёт там, куда смотрит камера.
	local cloud = part(Enum.PartType.Block, V(110, 1, 90), move(0, 40, 0), Color3.new(), nil, 1)
	local snow = Instance.new("ParticleEmitter")
	snow.Texture = SPARKLE
	snow.Color = ColorSequence.new(rgb(255, 255, 255))
	snow.Size = NumberSequence.new(0.45)
	snow.Transparency = NumberSequence.new(0.25, 0.6)
	snow.Lifetime, snow.Speed, snow.Rate = NumberRange.new(4, 6), NumberRange.new(6, 9), 42
	snow.EmissionDirection = Enum.NormalId.Bottom
	snow.SpreadAngle = Vector2.new(14, 14)
	snow.Parent = cloud
	add(V(0, 0, 0), nil, function(_, _t, _dt, _car, focus: Vector3)
		cloud.CFrame = move(focus.X, 36, focus.Z)
	end)
	-- Голуби стайкой облетают город, над ним плывут воздушные шары.
	for i = 1, 7 do
		local bird = creature(1.2, WINGS, function(k)
			k.egg(0, 0, 0, 0.7, 0.6, 1.5, rgb(235, 240, 250))
			k.egg(0, 0.25, -0.75, 0.5, 0.5, 0.5, rgb(200, 210, 230))
			k.both(function(s)
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 0.9, 0.1, 0, 1.6, 0.12, 0.8, rgb(215, 222, 240))
			end)
		end)
		add(V(0, 0, 0), nil, function(_, t: number)
			local a = t * 0.16 - i * 0.07
			local far = 70 + i % 3 * 5
			local wing = math.sin(t * 9 + i) * 0.7
			PetModel.place(bird, move(math.cos(a) * far, 21 + math.sin(t + i), math.sin(a * 2) * 48) * turn(0, facing(-math.sin(a) * far, math.cos(a * 2) * 96), 0), { wingL = turn(0, 0, -wing), wingR = turn(0, 0, wing) })
		end)
	end
	for i, color in { rgb(255, 110, 120), rgb(255, 205, 90), rgb(120, 190, 255) } do
		local ball = creature(1.5, {}, function(k)
			k.egg(0, 6.4, 0, 6, 6.8, 6, color)
			for j = 0, 2 do k.egg(0, 6.4, 0, 1.3, 6.95, 6.12, rgb(255, 250, 240), turn(0, j * pi / 3, 0)) end
			k.box(0, 1.2, 0, 1.7, 1.3, 1.7, rgb(170, 115, 70))
			k.both(function(s) k.box(s * 0.75, 2.6, 0, 0.08, 2, 0.08, rgb(90, 70, 60)) end)
		end)
		local z0 = if i == 2 then 116 else -112
		add(V(0, 0, 0), nil, function(_, t: number)
			local x = (t * 2.2 + i * 95) % 290 - 145
			PetModel.place(ball, move(x, 12 + i * 3 + math.sin(t * 0.7 + i) * 1.5, z0 + i * 3) * turn(0, t * 0.1, 0), {})
		end)
	end
end

function LIFE.garden()
	local colors = { rgb(255, 160, 60), rgb(120, 190, 255), rgb(255, 130, 185), rgb(255, 225, 90) }
	for i = 1, 14 do
		local x, z = free(2)
		butterfly(V(x, random:NextNumber(2.5, 5), z), colors[i % #colors + 1])
	end
	for _ = 1, 5 do -- пчёлы
		local x, z = free(2)
		flutter(V(x, 3.5, z), creature(0.8, WINGS, function(k)
			k.egg(0, 0, 0, 0.9, 0.9, 1.3, rgb(255, 205, 60))
			k.egg(0, 0, 0.12, 0.94, 0.94, 0.3, rgb(50, 40, 50))
			k.egg(0, 0.05, -0.6, 0.6, 0.6, 0.5, rgb(50, 40, 50))
			k.both(function(s)
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 0.55, 0.5, 0, 0.9, 0.08, 0.6, rgb(235, 248, 255))
			end)
		end), 4, 1.3, 40)
	end
	-- Пух одуванчиков плывёт по ветру.
	local wind = part(Enum.PartType.Block, V(110, 1, 90), move(0, 6, 0), Color3.new(), nil, 1)
	local fluff = Instance.new("ParticleEmitter")
	fluff.Texture, fluff.Color = SPARKLE, ColorSequence.new(rgb(255, 255, 245), rgb(255, 215, 235))
	fluff.Size, fluff.Transparency = NumberSequence.new(0.4), NumberSequence.new(0.3, 1)
	fluff.Lifetime, fluff.Speed, fluff.Rate = NumberRange.new(4, 7), NumberRange.new(1, 2), 9
	fluff.Acceleration = V(1.2, 0.2, 0.3)
	fluff.Parent = wind
	add(V(0, 0, 0), nil, function(_, _t, _dt, _car, focus: Vector3)
		wind.CFrame = move(focus.X, 6, focus.Z)
	end)
end

function LIFE.abyss()
	-- Кит проплывает рядом со станцией.
	local whale = creature(6, { tail = V(0, 0, 3) }, function(k)
		local c, belly = rgb(52, 92, 145), rgb(150, 190, 215)
		k.egg(0, 0, 0, 3.6, 3, 8, c)
		k.egg(0, -0.6, -0.5, 3.2, 2.3, 6.6, belly)
		k.both(function(s)
			k.egg(s * 1.5, 0.1, -2.6, 0.35, 0.4, 0.4, rgb(20, 26, 40))
			k.egg(s * 2.3, -0.7, -0.8, 2.4, 0.3, 1.2, c, turn(0, s * -0.5, s * -0.3))
		end)
		k.g("tail")
		k.egg(0, 0.1, 4.2, 1.3, 1.1, 3, c)
		k.both(function(s) k.egg(s * 1.1, 0.2, 5.8, 2.4, 0.3, 1.2, c, turn(0, s * 0.5, 0)) end)
	end)
	add(V(0, 0, 0), nil, function(_, t: number)
		local a = t * 0.045
		PetModel.place(whale, move(math.cos(a) * 165, 4 + math.sin(t * 0.3) * 3, math.sin(a) * 150) * turn(0, facing(-math.sin(a) * 165, math.cos(a) * 150), 0), { tail = turn(math.sin(t * 0.9) * 0.25, 0, 0) })
	end)
	-- Медузы пульсируют над дорогой, выше машин.
	for i = 1, 8 do
		local x, z = free(1)
		local color = ({ rgb(255, 150, 215), rgb(140, 220, 255), rgb(190, 165, 255) })[i % 3 + 1]
		local jelly = creature(1.4, { arms = V(0, 0, 0) }, function(k)
			k.egg(0, 0.2, 0, 2.6, 1.9, 2.6, color).Transparency = 0.35
			k.egg(0, 0.1, 0, 1.4, 1, 1.4, Color3.new(1, 1, 1), nil, M.Neon)
			k.g("arms")
			for j = 0, 4 do
				local a = j / 5 * pi * 2
				k.egg(math.cos(a) * 0.7, -1.5, math.sin(a) * 0.7, 0.28, 2.6, 0.28, color)
			end
		end)
		add(V(x, 0, z), NEAR, function(_, t: number)
			local beat = math.sin(t * 1.7 + i)
			PetModel.place(jelly, move(x + math.sin(t * 0.3 + i) * 4, 13 + beat * 0.9, z) * turn(math.sin(t * 0.5 + i) * 0.15, 0, 0), { arms = move(0, beat * -0.35, 0) })
		end)
	end
	-- Стайки рыбок расступаются перед машиной.
	for school = 1, 4 do
		local hx, hz = free(4)
		local color = ({ rgb(255, 170, 70), rgb(255, 225, 100), rgb(120, 235, 215), rgb(255, 130, 150) })[school]
		local center, away = V(hx, 4, hz), V(0, 0, 0)
		local fish = {}
		for i = 1, 6 do
			fish[i] = creature(0.9, { tail = V(0, 0, 0.6) }, function(k)
				k.egg(0, 0, 0, 0.55, 0.95, 1.6, color)
				k.egg(0, 0.05, -0.62, 0.6, 0.3, 0.3, rgb(25, 30, 45))
				k.g("tail")
				k.egg(0, 0, 1, 0.16, 1, 0.7, color:Lerp(Color3.new(1, 1, 1), 0.4))
			end)
		end
		add(center, NEAR, function(self: Thing, t: number, dt: number, car: Vector3)
			local a = t * 0.35 + school
			local place = center + V(math.cos(a) * 9, 0, math.sin(a) * 9)
			local gap = (place + away - car) * V(1, 0, 1)
			local scare = if gap.Magnitude < 13 then gap / math.max(gap.Magnitude, 0.1) * (13 - gap.Magnitude) * 1.6 else V(0, 0, 0)
			away += (scare - away * 0.6) * math.min(dt * 3, 1)
			self.at = place + away
			for i, body in fish do
				local b = i * 2.4
				local spread = 1 + away.Magnitude * 0.12
				local at = self.at + V(math.cos(b) * 2.2 * spread, math.sin(t * 1.4 + i) * 0.5 + i % 3 * 0.8, math.sin(b) * 2.2 * spread)
				PetModel.place(body, move(at) * turn(0, facing(-math.sin(a) + away.X * 0.2, math.cos(a) + away.Z * 0.2), 0), { tail = turn(0, math.sin(t * 12 + i) * 0.5, 0) })
			end
		end)
	end
	for _ = 1, 7 do
		local x, z = free(2)
		emitter(V(x, 0.5, z), SPARKLE, { Rate = 4, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(4, 7), Size = NumberSequence.new(0.35, 0.9), Transparency = NumberSequence.new(0.3, 1), Color = ColorSequence.new(rgb(200, 245, 255)), SpreadAngle = Vector2.new(8, 8) })
	end
end

function LIFE.village()
	-- Куры разбегаются от машины, потом возвращаются.
	for i = 1, 9 do
		local x, z = free(3)
		if math.abs(x) < 24 then -- посередине река
			x += if x < 0 then -26 else 26
			if Level.blocked(x, z, 2) then
				continue
			end
		end
		local home, place, yaw, run = V(x, 0, z), V(x, 0, z), i * 1.3, 0
		local white = i % 3 ~= 0
		local hen = creature(0.85, { head = V(0, 1.6, -0.6), wingL = V(-0.6, 1.3, 0), wingR = V(0.6, 1.3, 0) }, function(k)
			local c = if white then rgb(255, 250, 240) else rgb(205, 125, 70)
			k.egg(0, 1.2, 0, 1.3, 1.3, 1.8, c)
			k.egg(0, 1.8, 0.95, 0.4, 1.1, 0.7, c, turn(0.5, 0, 0))
			k.both(function(s)
				k.up(s * 0.3, 0.3, 0, 0.6, 0.12, rgb(255, 175, 60))
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 0.68, 1.25, 0.1, 0.25, 0.8, 1.1, c:Lerp(rgb(150, 110, 80), 0.25))
				k.g("body")
			end)
			k.g("head")
			k.egg(0, 2.05, -0.8, 0.75, 0.8, 0.75, c)
			k.egg(0, 2.5, -0.75, 0.2, 0.4, 0.5, rgb(230, 60, 60))
			k.egg(0, 2, -1.25, 0.25, 0.2, 0.4, rgb(255, 175, 60))
			k.both(function(s) k.egg(s * 0.3, 2.15, -1.05, 0.14, 0.18, 0.1, rgb(30, 32, 46)) end)
		end)
		add(home, NEAR, function(self: Thing, t: number, dt: number, car: Vector3)
			local gap = (place - car) * V(1, 0, 1)
			local go = V(0, 0, 0)
			if gap.Magnitude < 12 then
				go = gap / math.max(gap.Magnitude, 0.1) * 19
			elseif (home - place).Magnitude > 2 then
				go = (home - place).Unit * 4
			end
			local after = place + go * dt
			if go.Magnitude > 0 and math.abs(after.X) > 18 and not Level.blocked(after.X, after.Z, 1) then
				place = after
			end
			run += (math.min(go.Magnitude / 12, 1) - run) * math.min(dt * 9, 1)
			if go.Magnitude > 1 then
				yaw += ((facing(go.X, go.Z) - yaw + pi) % (2 * pi) - pi) * math.min(dt * 10, 1)
			end
			self.at = place
			local peck = if run < 0.2 then math.max(math.sin(t * 2 + i * 2), 0) * -0.9 else 0
			local wing = math.sin(t * 28) * run
			PetModel.place(hen, move(place + V(0, 0.25 + math.abs(math.sin(t * 14)) * 0.5 * run, 0)) * turn(0, yaw, 0), { head = turn(peck, 0, 0), wingL = turn(0, 0, -math.abs(wing)), wingR = turn(0, 0, math.abs(wing)) })
		end)
	end
	for i = 1, 5 do
		local x, z = free(2)
		butterfly(V(x, 3.4, z), if i % 2 == 0 then rgb(255, 250, 235) else rgb(255, 200, 80))
	end
	-- Светлячки
	for _ = 1, 6 do
		local x, z = free(2)
		emitter(V(x, 2, z), SPARKLE, { Rate = 1.5, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.6, 1.6), Size = NumberSequence.new(0.5, 0), Color = ColorSequence.new(rgb(255, 235, 120)), LightEmission = 1, SpreadAngle = Vector2.new(180, 180) })
	end
end

-- По периметру карты друг за другом.
local function around(bodies: { any }, edge: number, height: number, pace: number, gap: number, rock: number)
	add(V(0, 0, 0), nil, function(_, t: number)
		for i, body in bodies do
			local way = (t * pace - i * gap) % (edge * 8)
			local side, along = way // (edge * 2), way % (edge * 2) - edge
			local at = if side == 0 then V(along, height, -edge) elseif side == 1 then V(edge, height, along) elseif side == 2 then V(-along, height, edge) else V(-edge, height, -along)
			local yaw = ({ -pi / 2, pi, pi / 2, 0 })[side + 1]
			PetModel.place(body, move(at) * turn(0, yaw, math.sin(t * 16 + i) * rock), {})
		end
	end)
end

function LIFE.kitchen()
	-- Мотыльки у стола и муравьи с крошками по краю.
	for i = 1, 6 do
		local x, z = free(1)
		butterfly(V(x, 9 + i % 3, z), if i % 2 == 0 then rgb(255, 235, 200) else rgb(225, 205, 255))
	end
	local edge = Level.size / 2 - 1.2
	local ants = {}
	for i = 1, 10 do
		ants[i] = creature(0.7, {}, function(k)
			local c = rgb(110, 60, 50)
			k.egg(0, 0.6, 0.8, 0.9, 0.8, 1.1, c)
			k.egg(0, 0.6, 0, 0.6, 0.6, 0.7, c)
			k.egg(0, 0.7, -0.8, 0.85, 0.8, 0.8, c)
			k.both(function(s) for j = -1, 1 do k.box(s * 0.7, 0.35, j * 0.4, 0.9, 0.1, 0.1, c, turn(0, 0, s * -0.5)) end end)
			if i % 2 == 0 then
				k.box(0, 1.5, 0.1, 0.9, 0.7, 0.9, rgb(255, 250, 240)) -- сахар
			end
		end)
	end
	around(ants, edge, 0.2, 3, 4, 0.08)
	for i, at in { V(20, 8, 6), V(24, 8, 20) } do -- пар над чашками
		emitter(at, SMOKE, { Rate = 4, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(2, 3 + i * 0.3), Size = NumberSequence.new(1, 3.5), Transparency = NumberSequence.new(0.7, 1), Color = ColorSequence.new(rgb(255, 250, 240)) })
	end
end

function LIFE.attic()
	-- Заводные мышки бегут по плинтусу: первая удирает с сыром, остальные догоняют.
	local mice = {}
	for i = 1, 4 do
		mice[i] = creature(1.1, {}, function(k)
			local c = ({ rgb(150, 150, 175), rgb(205, 160, 130), rgb(120, 135, 165), rgb(225, 205, 190) })[i]
			k.egg(0, 0.7, 0.2, 1.2, 1.2, 2, c)
			k.egg(0, 0.75, -0.9, 0.8, 0.8, 1, c)
			k.egg(0, 0.7, -1.4, 0.2, 0.2, 0.2, rgb(255, 130, 150))
			k.both(function(s)
				k.egg(s * 0.42, 1.35, -0.6, 0.6, 0.6, 0.16, c)
				k.egg(s * 0.24, 0.95, -1.28, 0.16, 0.18, 0.12, rgb(35, 32, 45))
			end)
			k.egg(0, 0.6, 1.8, 0.14, 0.14, 1.6, rgb(255, 150, 160))
			if i == 1 then
				k.wedge(0, 1.75, 0.2, 0.9, 0.8, 1.2, rgb(255, 205, 80))
			else -- ключик на спине
				k.box(0, 1.5, 0.3, 0.12, 0.5, 0.12, rgb(230, 180, 90))
				k.box(0, 1.85, 0.3, 0.14, 0.4, 0.8, rgb(230, 180, 90))
			end
		end)
	end
	around(mice, Level.size / 2 - 0.67, 5.76, 9, 7, 0.06)
	-- Бумажные самолётики кружат под крышей.
	for i = 1, 3 do
		local color = ({ rgb(255, 250, 235), rgb(255, 205, 150), rgb(175, 215, 255) })[i]
		local plane = creature(1.3, {}, function(k)
			k.both(function(s) k.box(s * 0.6, 0.1, 0, 1.1, 0.06, 2, color, turn(0, s * -0.35, s * 0.18)) end)
			k.box(0, -0.15, 0, 0.08, 0.5, 2.2, color:Lerp(Color3.new(), 0.12))
		end)
		local far, pace = 38 + i * 13, (if i == 2 then -1 else 1) * 0.22
		add(V(0, 0, 0), nil, function(_, t: number)
			local a = t * pace + i * 2.1
			PetModel.place(plane, move(math.cos(a) * far, 13 + i + math.sin(t * 0.8 + i) * 1.6, math.sin(a) * far) * turn(0, facing(-math.sin(a) * pace, math.cos(a) * pace), 0) * turn(0, 0, if pace > 0 then -0.3 else 0.3), {})
		end)
	end
	for i = 1, 5 do -- ночные мотыльки
		local x, z = free(1)
		butterfly(V(x, 9 + i % 3, z), if i % 2 == 0 then rgb(230, 220, 255) else rgb(255, 228, 180))
	end
	for _ = 1, 6 do -- пылинки в лунном свете
		local x, z = free(2)
		emitter(V(x, 5, z), SPARKLE, { Rate = 2, Lifetime = NumberRange.new(4, 6), Speed = NumberRange.new(0.3, 0.9), Size = NumberSequence.new(0.35, 0), Color = ColorSequence.new(rgb(215, 220, 255)), LightEmission = 1, SpreadAngle = Vector2.new(180, 180) })
	end
end

local lives: { [string]: Life } = {}
local current: Life? = nil

local function refresh()
	if current then
		current.folder.Parent = nil
		current = nil
	end
	local id = Level.id
	local build = LIFE[id]
	if not build then
		return
	end
	local life = lives[id]
	if not life then
		folder, things, random = Instance.new("Folder"), {}, Random.new(11)
		folder.Name = "MapLife"
		build()
		life = { folder = folder, things = things }
		lives[id] = life
	end
	life.folder.Parent = workspace
	current = life
end
world:GetAttributeChangedSignal("Level"):Connect(refresh)
refresh()

local clock = 0
RunService.RenderStepped:Connect(function(dt)
	local life = current
	if not life then
		return
	end
	dt = math.min(dt, 0.1)
	clock += dt
	-- Точка на полу, куда смотрит камера. В сценах камера далеко, и карта замирает.
	local eye = workspace.CurrentCamera.CFrame
	local look = eye.LookVector
	local focus = eye.Position
	if look.Y < -0.1 then
		focus += look * math.min(eye.Position.Y / -look.Y, 400)
	end
	if math.abs(focus.X) > 300 or math.abs(focus.Z) > 300 then
		return
	end
	local robot = world:FindFirstChild("Robot")
	local car = if robot and robot:IsA("BasePart") then robot.Position else V(0, 500, 0)
	for _, thing in life.things do
		local near = thing.near
		if not near or ((thing.at - focus) * V(1, 0, 1)).Magnitude < near or clock < 0.5 then
			thing:step(clock, dt, car, focus)
		end
	end
end)
