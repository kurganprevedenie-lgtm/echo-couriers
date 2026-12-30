-- Живые мелочи карт: корабли, рыбы, бабочки, куры, снег. Только украшение: не твёрдое, на дорогу не ложится.
-- Карту собираем один раз при первом заходе. Двигаем только то, что рядом с камерой: телефону легче.
-- Новой карте: своя функция в LIFE. Сами карты делают City, Moscow, Garden, Abyss, Village, Kitchen, Attic, IcePort, Volcano, Airport и Lunapark.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Postcards = require(Shared:WaitForChild("Postcards"))
local MapTrim = require(script.Parent:WaitForChild("MapTrim"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local M = Enum.Material
local V, rgb, move, turn = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
local pi = math.pi
local NEAR = 90 -- дальше от середины экрана мелочи замирают
local SMOKE, SPARKLE = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"

-- at: где сейчас, near = nil: двигать всегда
type Thing = { at: Vector3, near: number?, step: (self: Thing, t: number, dt: number, car: Vector3, focus: Vector3) -> () }
type Life = { folder: Folder, things: { Thing }, placed: boolean } -- placed: все уже хоть раз встали на свои места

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

-- Место у стены, где никто не ездит: не на пути, не у старта, точки доставки и кружка.
local taken: { Vector3 } = {}
local function byWall(): (number?, number)
	local half = Level.size / 2 - 5
	for _ = 1, 200 do
		local x, z = random:NextNumber(-half, half), random:NextNumber(-half, half)
		if Level.blocked(x, z, 1.8) or not Level.blocked(x, z, 4) then
			continue
		end
		local fits = true
		for _, r in Level.routes do
			for _, p in { V(r.sx, 0, r.sz), V(r.gx, 0, r.gz), V(r.cx, 0, r.cz) } do
				fits = fits and (p - V(x, 0, z)).Magnitude > 13
			end
		end
		for _, p in taken do
			fits = fits and (p - V(x, 0, z)).Magnitude > 16
		end
		for _, p in Postcards.places[Level.id] or {} do -- жители не стоят на спрятанных открытках
			fits = fits and (p[1] - x) ^ 2 + (p[2] - z) ^ 2 > 36
		end
		if fits then
			table.insert(taken, V(x, 0, z))
			return x, z
		end
	end
	return nil, 0
end
-- Житель у стены: стоит, поглядывает и машет, а подъехала машина: подпрыгивает от радости и поворачивается к ней.
local function neighbour(scale: number, build: (k: any) -> ())
	local x, z = byWall()
	if not x then
		return
	end
	local body = creature(scale, { armL = V(-0.8, 2, 0), armR = V(0.8, 2, 0), head = V(0, 2.6, 0) }, build)
	local yaw, joy, shift = random:NextNumber(0, 6), 0, random:NextNumber(0, 9)
	add(V(x, 0, z), NEAR, function(_, t: number, dt: number, car: Vector3)
		local gap = (car - V(x, 0, z)) * V(1, 0, 1)
		local close = gap.Magnitude < 20
		joy += ((if close then 1 else 0) - joy) * math.min(dt * 6, 1)
		local want = if gap.Magnitude < 45 then facing(gap.X, gap.Z) else math.sin(t * 0.3 + shift) * 0.8 + shift
		yaw += ((want - yaw + pi) % (2 * pi) - pi) * math.min(dt * 5, 1)
		local up = math.abs(math.sin(t * 7 + shift)) * joy
		PetModel.place(body, move(x, 0.2 + up * 1.3, z) * turn(0, yaw, 0), {
			armR = turn(0, 0, joy * (2.4 + math.sin(t * 13) * 0.4)),
			armL = turn(0, 0, -joy * up * 1.2),
			head = turn(0, math.sin(t * 0.9 + shift) * 0.3 * (1 - joy), 0),
		})
	end)
end

-- Рисунки для вывесок «Дока 7»: каждый на своём складе, по ним легко узнать место. Щит стоит на краю крыши лицом к камере.
local SIGNS: { (k: any) -> () } = {
	function(k) -- планета с кольцом
		k.egg(0, 0, 0, 2.8, 2.8, 0.5, rgb(255, 170, 100))
		k.egg(-0.4, 0.4, -0.2, 1.5, 0.5, 0.3, rgb(255, 214, 150))
		k.egg(0, 0, -0.25, 4.8, 0.55, 0.2, rgb(130, 225, 255), turn(0, 0, 0.35), M.Neon)
	end,
	function(k) -- посылка с сердцем
		k.box(0, -0.2, 0, 3, 2.5, 0.4, rgb(222, 165, 105))
		k.box(0, 0.8, -0.1, 3.2, 0.6, 0.4, rgb(240, 188, 126))
		k.both(function(s) k.egg(s * 0.32, -0.25, -0.3, 0.85, 1.25, 0.25, rgb(255, 110, 140), turn(0, 0, s * 0.6), M.Neon) end)
	end,
	function(k) -- росток в горшке
		k.box(0, -1, 0, 1.6, 1.1, 0.4, rgb(255, 154, 53))
		k.box(0, 0, 0, 0.25, 1.4, 0.3, rgb(100, 200, 120))
		k.both(function(s) k.egg(s * 0.85, 0.7, -0.05, 1.7, 0.85, 0.3, rgb(130, 235, 150), turn(0, 0, s * 0.5)) end)
	end,
	function(k) -- улыбка робота
		k.box(0, 0, 0, 3.2, 2.5, 0.4, rgb(236, 240, 250))
		k.box(0, 0, -0.1, 2.7, 1.9, 0.4, rgb(36, 46, 84))
		k.both(function(s)
			k.egg(s * 0.65, 0.3, -0.3, 0.55, 0.75, 0.2, rgb(120, 245, 255), nil, M.Neon)
			k.egg(s * 0.35, -0.5, -0.3, 0.6, 0.2, 0.2, rgb(120, 245, 255), turn(0, 0, s * 0.35), M.Neon)
		end)
		k.box(0, 1.5, 0, 0.16, 0.6, 0.16, rgb(236, 240, 250))
		k.egg(0, 1.9, 0, 0.45, 0.45, 0.3, rgb(255, 154, 53), nil, M.Neon)
	end,
}
local function sign(at: Vector3, draw: (k: any) -> (), glow: Color3)
	local body = creature(1.5, {}, function(k)
		k.both(function(s) k.box(s * 3.4, -2.6, 0.5, 0.3, 2.6, 0.3, rgb(60, 72, 110)) end)
		k.box(0, 0, 0.4, 8.6, 4.8, 0.3, glow, nil, M.Neon)
		k.box(0, 0, 0.3, 8.1, 4.3, 0.3, rgb(30, 38, 76))
		draw(k)
	end)
	PetModel.place(body, move(at) * turn(0, pi, 0) * turn(0.35, 0, 0), {})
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
	-- Светящиеся линии у подножия складов и стен: дорога видна даже краем глаза.
	for i, w in Level.walls do
		local color = if i % 2 == 0 then rgb(90, 220, 255) else rgb(255, 154, 53)
		if i <= 4 then
			local inner = if w.w > w.d then V(0, 0, -math.sign(w.z) * 1.5) else V(-math.sign(w.x) * 1.5, 0, 0)
			box(if w.w > w.d then V(w.w - 8, 0.08, 0.35) else V(0.35, 0.08, w.d - 8), move(V(w.x, 0.3, w.z) + inner), color, M.Neon, 0.35)
		else
			for _, s in { -1, 1 } do
				box(V(w.w - 3, 0.08, 0.3), move(w.x, 0.3, w.z + s * (w.d / 2 + 0.7)), color, M.Neon, 0.35)
				box(V(0.3, 0.08, w.d - 3), move(w.x + s * (w.w / 2 + 0.7), 0.3, w.z), color, M.Neon, 0.35)
			end
		end
	end
	for i = 1, 4 do
		local w = Level.walls[4 + i]
		sign(V(w.x, 13.4, w.z + w.d / 2 - 2), SIGNS[i], if i % 2 == 0 then rgb(90, 220, 255) else rgb(255, 154, 53))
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
	-- Прохожие в шапках машут машине.
	for i = 1, 8 do
		neighbour(0.95, function(k)
			local coat = ({ rgb(90, 130, 215), rgb(215, 90, 100), rgb(80, 165, 140), rgb(235, 175, 80) })[i % 4 + 1]
			local hat = ({ rgb(255, 120, 110), rgb(255, 214, 110), rgb(130, 200, 255) })[i % 3 + 1]
			k.egg(0, 1.3, 0, 1.8, 2.3, 1.6, coat)
			k.both(function(s) k.egg(s * 0.42, 0.25, -0.15, 0.6, 0.5, 0.95, rgb(70, 62, 84)) end)
			k.g("head")
			k.egg(0, 2.15, 0, 1.5, 0.55, 1.5, hat) -- шарф
			k.egg(0, 2.85, 0, 1.45, 1.35, 1.35, rgb(255, 218, 188))
			k.eyes(0.32, 2.9, -0.6, 0.32)
			k.cheeks(0.48, 2.65, -0.58)
			k.egg(0, 3.35, 0.02, 1.6, 0.9, 1.5, hat)
			k.egg(0, 3.12, 0, 1.66, 0.36, 1.56, rgb(255, 255, 255))
			k.egg(0, 3.95, 0, 0.5, 0.5, 0.5, rgb(255, 255, 255))
			k.both(function(s)
				k.g(if s < 0 then "armL" else "armR")
				k.egg(s * 0.95, 1.55, 0, 0.5, 1.2, 0.5, coat)
				k.egg(s * 1, 0.95, -0.05, 0.46, 0.46, 0.46, hat)
			end)
		end)
	end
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
	-- Трамвайчик ездит по эстакаде за северным краем города: туда и обратно, на концах стоит.
	local rail = -140
	box(V(230, 0.9, 5), move(0, 11.4, rail), rgb(206, 190, 176))
	for _, s in { -1, 1 } do box(V(230, 0.25, 0.3), move(0, 11.95, rail + s * 1.3), rgb(110, 116, 134), M.Metal) end
	for i = -5, 5 do box(V(3, 18, 3.4), move(i * 21, 2, rail), rgb(190, 172, 160)) end
	local tram = creature(1, {}, function(k)
		for _, x in { -6.2, 6.2 } do
			k.box(x, 2.1, 0, 11.6, 3.4, 3.6, rgb(214, 66, 60))
			k.box(x, 2.6, 0, 11.7, 1.3, 3.7, rgb(255, 226, 150), nil, M.Neon)
			k.box(x, 3.95, 0, 11.9, 0.5, 3.9, rgb(255, 246, 228))
			for j = -1, 1 do k.box(x + j * 3.8, 2.6, 0, 0.6, 1.4, 3.8, rgb(214, 66, 60)) end
			k.box(x, 0.5, 0, 10, 0.5, 2.8, rgb(60, 60, 80))
		end
		k.box(0, 1.8, 0, 1.4, 2.4, 2.8, rgb(70, 70, 90))
		k.box(6, 4.9, 0, 0.2, 1.6, 2.4, rgb(70, 70, 90), turn(0, 0, 0.5))
	end)
	add(V(0, 0, 0), nil, function(_, t: number)
		local p = t / 24 % 2 -- 0..1 туда, 1..2 обратно
		local k = math.clamp((if p < 1 then p else 2 - p) * 1.3 - 0.15, 0, 1)
		PetModel.place(tram, move(-98 + 196 * k * k * (3 - 2 * k), 12 + math.sin(t * 9) * 0.03, rail), {})
	end)
	-- Река: льдинки плывут по течению и прячутся под мостами. По берегам фонари, между ними гирлянды.
	local river = {
		{ V(-140, 0, -36), V(-102, 0, -36) },
		{ V(-73, 0, -19), V(-66, 0, -9), V(-60, 0, 0), V(-54, 0, 9), V(-46, 0, 18), V(-36, 0, 28), V(-20, 0, 33), V(-8, 0, 36) },
		{ V(16, 0, 37), V(30, 0, 33), V(45, 0, 25), V(53, 0, 14), V(61, 0, 4), V(69, 0, -2), V(80, 0, -7) },
		{ V(98, 0, -10), V(122, 0, -12) },
	}
	local bulbs = { rgb(255, 120, 110), rgb(255, 214, 110), rgb(120, 205, 255), rgb(150, 235, 150) }
	local lights = {} -- лампочки перемигиваются по цветам
	local function garland(a: Vector3, b: Vector3, sag: number, count: number)
		for i = 1, count do
			local k = i / (count + 1)
			local spot = a:Lerp(b, k) - V(0, math.sin(k * pi) * sag, 0)
			local n = #lights + 1
			lights[n] = part(Enum.PartType.Ball, V(0.55, 0.55, 0.55), move(spot), bulbs[n % 4 + 1], M.Neon)
		end
	end
	local function lantern(at: Vector3): Vector3
		box(V(0.9, 0.5, 0.9), move(at + V(0, 0.45, 0)), rgb(74, 66, 92))
		part(Enum.PartType.Cylinder, V(5, 0.32, 0.32), move(at + V(0, 3, 0)) * turn(0, 0, pi / 2), rgb(74, 66, 92))
		part(Enum.PartType.Ball, V(1.25, 1.25, 1.25), move(at + V(0, 5.9, 0)), rgb(255, 226, 160), M.Neon)
		part(Enum.PartType.Ball, V(2.4, 2.4, 2.4), move(at + V(0, 5.9, 0)), rgb(255, 214, 140), M.Neon, 0.82) -- мягкий ореол
		return at + V(0, 5.2, 0)
	end
	for _, line in river do
		local long = 0
		for i = 2, #line do
			long += (line[i] - line[i - 1]).Magnitude
		end
		local function at(way: number): (Vector3, Vector3)
			for i = 2, #line do
				local step = line[i] - line[i - 1]
				if way <= step.Magnitude or i == #line then
					return line[i - 1] + step.Unit * way, step.Unit
				end
				way -= step.Magnitude
			end
			return line[1], V(1, 0, 0)
		end
		for i = 1, math.floor(long / 6) do
			local wide, shift = random:NextNumber(1.3, 2.4), (if i % 2 == 0 then 1 else -1) * random:NextNumber(2.9, 4) -- посередине кораблик
			local ice = part(Enum.PartType.Cylinder, V(0.5, wide, wide), move(0, -60, 0), rgb(226, 243, 255))
			local snow = part(Enum.PartType.Cylinder, V(0.16, wide * 0.72, wide * 0.72), move(0, -60, 0), rgb(255, 255, 255))
			local start, pace = i * 6, random:NextNumber(0.7, 1)
			add(V(0, 0, 0), nil, function(_, t: number)
				local way = (start + t * pace) % long
				local spot, along = at(way)
				local under = math.min(way, long - way, 2) / 2 -- у мостов уходит под воду
				local place = move(spot + V(-along.Z, 0, along.X) * shift + V(0, 0.2 - (1 - under) * 0.9 + math.sin(t * 1.4 + i) * 0.05, 0)) * turn(math.sin(t + i) * 0.04, t * 0.1 + i, pi / 2)
				ice.CFrame, snow.CFrame = place, place * move(0.3, 0, 0)
			end)
		end
		for _, side in { -1, 1 } do
			local last: Vector3? = nil
			for i = 0, math.floor(long / 13) do
				local spot, along = at(1.5 + i * (long - 3) / math.max(1, math.floor(long / 13)))
				local post = nil
				for far = 6.5, 3, -0.5 do -- ближе к берегу, но так, чтобы никто не задел
					local try = spot + V(-along.Z, 0, along.X) * far * side
					if Level.blocked(try.X, try.Z, 0.1) and not Level.blocked(try.X - along.Z * side * 2.5, try.Z + along.X * side * 2.5, 0.1) then
						post = try
						break
					end
				end
				if post then
					local top = lantern(post)
					if last and (top - last).Magnitude < 24 then
						garland(last, top, 1.3, 6)
					end
					last = top
				else
					last = nil
				end
			end
		end
	end
	-- Ёлка на площади Кремля: ярусы, шары, звезда и гирлянда по спирали.
	local tree = V(6, 0, 2)
	part(Enum.PartType.Cylinder, V(2.4, 1.3, 1.3), move(tree + V(0, 1.2, 0)) * turn(0, 0, pi / 2), rgb(120, 82, 60))
	for i = 0, 4 do
		local wide = 8.4 - i * 1.6
		part(Enum.PartType.Cylinder, V(1.1, wide, wide), move(tree + V(0, 2.8 + i * 2, 0)) * turn(0, 0, pi / 2), rgb(44, 122, 86))
		part(Enum.PartType.Cylinder, V(1, wide * 0.72, wide * 0.72), move(tree + V(0, 3.8 + i * 2, 0)) * turn(0, 0, pi / 2), rgb(58, 146, 100))
		part(Enum.PartType.Cylinder, V(0.18, wide * 0.66, wide * 0.66), move(tree + V(0, 4.35 + i * 2, 0)) * turn(0, 0, pi / 2), rgb(240, 248, 255))
	end
	for i = 0, 27 do
		local a, up = i * 0.95, i / 27
		local far = 4.35 - up * 3.3
		lights[#lights + 1] = part(Enum.PartType.Ball, V(0.7, 0.7, 0.7), move(tree + V(math.cos(a) * far, 2.9 + up * 8.6, math.sin(a) * far)), bulbs[i % 4 + 1], M.Neon)
	end
	local star = box(V(1.5, 1.5, 0.5), move(0, -60, 0), rgb(255, 214, 90), M.Neon)
	local star2 = box(V(1.5, 1.5, 0.5), move(0, -60, 0), rgb(255, 214, 90), M.Neon)
	local blink = -1
	add(V(0, 0, 0), nil, function(_, t: number)
		star.CFrame = move(tree + V(0, 13.6, 0)) * turn(0, t * 0.8, 0)
		star2.CFrame = star.CFrame * turn(0, 0, pi / 4)
		local now = math.floor(t / 0.9)
		if now ~= blink then
			blink = now
			for n, light in lights do
				light.Color = bulbs[(n + now) % 4 + 1]
			end
		end
	end)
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
	-- Гномы с лейками радуются машине.
	for i = 1, 7 do
		neighbour(0.85, function(k)
			local coat = ({ rgb(90, 150, 220), rgb(235, 120, 90), rgb(120, 180, 90) })[i % 3 + 1]
			k.egg(0, 1.2, 0, 1.9, 2.1, 1.7, coat)
			k.both(function(s) k.egg(s * 0.45, 0.2, -0.2, 0.7, 0.5, 1, rgb(110, 74, 56)) end)
			k.g("head")
			k.egg(0, 2.6, 0, 1.4, 1.2, 1.3, rgb(255, 216, 184))
			k.egg(0, 2.2, -0.45, 1.4, 1.5, 0.8, rgb(255, 255, 255))
			k.egg(0, 2.65, -0.75, 0.35, 0.32, 0.35, rgb(255, 170, 150))
			k.eyes(0.3, 2.85, -0.58, 0.28)
			for j = 0, 3 do k.egg(0, 3.2 + j * 0.45, j * 0.12, 1.6 - j * 0.4, 0.8, 1.6 - j * 0.4, rgb(226, 70, 70)) end
			k.g("armL")
			k.egg(-0.95, 1.5, -0.2, 0.5, 1.1, 0.5, coat)
			k.egg(-1.1, 0.95, -0.7, 0.9, 0.9, 0.9, rgb(70, 175, 165))
			k.egg(-1.1, 1.15, -1.35, 0.25, 0.25, 0.8, rgb(70, 175, 165), turn(0.5, 0, 0))
			k.g("armR")
			k.egg(0.95, 1.5, -0.1, 0.5, 1.1, 0.5, coat)
			k.egg(1, 0.95, -0.15, 0.4, 0.4, 0.4, rgb(255, 216, 184))
		end)
	end
	-- Фонтанчики в прудах: струя вверх, капли падают назад.
	for _, at in { V(0, 1, 49), V(83 * math.cos(math.rad(54)), 1, 83 * math.sin(math.rad(54))) } do
		for i = 1, 3 do
			local spray = emitter(at, SPARKLE, { Rate = 16, Lifetime = NumberRange.new(0.8, 1.1), Speed = NumberRange.new(9 + i * 2, 11 + i * 2), Size = NumberSequence.new(0.5, 0.2), Color = ColorSequence.new(rgb(215, 245, 255)), Acceleration = V(0, -24, 0), SpreadAngle = Vector2.new(5 + i * 5, 5 + i * 5) })
			spray.LightEmission = 0.4
		end
		part(Enum.PartType.Cylinder, V(1.4, 1.6, 1.6), move(at) * turn(0, 0, pi / 2), rgb(236, 230, 240))
	end
	-- Большие цветы за оградой качаются от ветра.
	for i = 1, 26 do
		local a = i / 26 * 2 * pi
		local far = (Level.rim or 100) + 4 + i % 3 * 1.6
		local x, z = math.cos(a) * far, math.sin(a) * far
		local flower = creature(1, { stem = V(0, 0, 0) }, function(k)
			k.g("stem")
			local h = 4 + i % 3
			k.up(0, h / 2, 0, h, 0.35, rgb(80, 150, 70))
			PetModel.flower(k, 0, h, 0, 2.8, ({ rgb(255, 130, 175), rgb(255, 214, 100), rgb(170, 150, 255), rgb(255, 160, 110) })[i % 4 + 1], turn(0.5, 0, 0))
		end)
		add(V(x, 0, z), NEAR, function(_, t: number)
			PetModel.place(flower, move(x, 0, z), { stem = turn(math.sin(t * 1.3 + x * 0.05) * 0.09, 0, math.sin(t * 1.7 + z * 0.05) * 0.14) })
		end)
	end
	-- После дождя: лужицы с бликами. Плоские, ехать не мешают.
	for i = 1, 7 do
		local x, z = free(4)
		part(Enum.PartType.Cylinder, V(0.02, 3.4 + i % 3, 3.4 + i % 3), move(x, 0.2 + i * 0.004, z) * turn(0, 0, pi / 2), rgb(170, 222, 250), M.SmoothPlastic, 0.45)
		emitter(V(x, 0.4, z), SPARKLE, { Rate = 1.6, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(0.2, 0.5), Size = NumberSequence.new(0.6, 0), Color = ColorSequence.new(rgb(255, 255, 255)), LightEmission = 0.8, SpreadAngle = Vector2.new(180, 180) })
	end
	-- Лепестки взлетают за машиной, кружатся и опускаются.
	local petals = {}
	for i = 1, 14 do
		petals[i] = { part = box(V(0.55, 0.05, 0.8), move(i * 2, -60, 0), ({ rgb(255, 170, 205), rgb(255, 230, 140), rgb(255, 255, 255) })[i % 3 + 1]), at = V(0, -60, 0), born = -9 }
	end
	local nextPetal, last = 1, V(0, 500, 0)
	add(V(0, 0, 0), nil, function(_, t: number, _dt, car: Vector3)
		local gone = ((car - last) * V(1, 0, 1)).Magnitude
		if gone > 3.4 then
			if gone < 12 then -- дальше: новая поездка, машина просто переставлена
				petals[nextPetal].at, petals[nextPetal].born = last, t
				nextPetal = nextPetal % #petals + 1
			end
			last = car
		end
		for i, p in petals do
			local age = t - p.born
			if age < 2 then
				local a = age * 3 + i * 2
				p.part.CFrame = move(p.at + V(math.cos(a) * 1.6 * age, 0.6 + math.sin(math.min(age / 2, 1) * pi) * 2.4 - 1.2, math.sin(a) * 1.6 * age)) * turn(a, a * 0.7, 0)
			elseif age < 3 then
				p.part.CFrame = move(i * 2, -60, 0)
			end
		end
	end)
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
	-- Светящиеся водоросли за оградой: качаются и мягко разгораются, когда машина рядом.
	for i = 1, 20 do
		local side, along = i % 4, (i // 4 - 2) * 38 + 12
		local edge = Level.size / 2 + 5 + i % 3 * 1.5
		local at = if side == 0 then V(along, 0, -edge) elseif side == 1 then V(edge, 0, along) elseif side == 2 then V(-along, 0, edge) else V(-edge, 0, -along)
		local color = ({ rgb(90, 255, 220), rgb(255, 130, 220), rgb(150, 170, 255) })[i % 3 + 1]
		local weed = creature(1, { low = V(0, 0, 0), high = V(0, 3, 0) }, function(k)
			k.g("low")
			for j = -1, 1 do k.egg(j * 0.9, 1.8, 0, 0.6, 3.8, 0.6, rgb(40, 130, 130), turn(0, 0, j * -0.2)) end
			k.g("high")
			for j = -1, 1 do
				k.egg(j * 1.4, 4.4, 0, 0.5, 2.8, 0.5, rgb(60, 170, 150), turn(0, 0, j * -0.25))
				k.egg(j * 1.75, 5.9, 0, 0.9, 0.9, 0.9, color, nil, M.Neon)
			end
		end)
		add(at, NEAR, function(_, t: number, _dt, car: Vector3)
			local near = math.clamp(1 - ((car - at) * V(1, 0, 1)).Magnitude / 34, 0, 1)
			local sway = math.sin(t * 1.1 + i)
			PetModel.place(weed, move(at) * turn(0, i, 0), { low = turn(0, 0, sway * 0.08), high = turn(0, 0, sway * 0.2), }, 1 + near * 0.35)
		end)
	end
	-- Лучи света сквозь воду: стоят за оградой, качаются и медленно гаснут по очереди.
	local far = Level.size / 2 + 13
	for i = 1, 10 do
		local along = (i // 2 - 2.5) * 40
		local x, z = if i % 2 == 0 then along else far * (if i % 4 == 1 then 1 else -1), if i % 2 == 0 then -far else along
		local ray = box(V(5 + i % 3 * 2, 62, 0.4), move(x, 26, z), rgb(150, 235, 245), M.Neon, 0.88)
		add(V(x, 0, z), NEAR + 40, function(_, t: number)
			ray.CFrame = move(x, 26, z) * turn(0, i, 0.3 + math.sin(t * 0.25 + i) * 0.08)
			ray.Transparency = 0.9 + math.sin(t * 0.6 + i * 1.7) * 0.05
		end)
	end
	-- Старый корабль лежит на боку за оградой, в окошках кто-то поселился.
	local wreck = creature(2.2, {}, function(k)
		local plank, dark = rgb(112, 86, 78), rgb(78, 60, 62)
		k.egg(0, 1.6, 0, 6.4, 5.4, 19, plank)
		k.box(0, 3.4, 0.6, 5.4, 0.5, 14, dark)
		for j = -2, 2 do k.box(0, 2.2, j * 3, 6.5, 0.3, 0.4, dark) end
		k.box(0, 5, 5.6, 4.6, 3, 4.4, plank)
		k.box(0, 6.7, 5.6, 5.2, 0.5, 5, dark)
		k.up(0, 7.5, -1, 9, 0.6, dark)
		k.box(0, 9.4, -1, 6.6, 0.35, 0.35, dark, turn(0, 0, 0.2))
		k.box(0.6, 7.7, -1, 4.6, 2.8, 0.12, rgb(176, 190, 186), turn(0.1, 0, 0.2))
		k.both(function(s)
			for j = -1, 1 do k.egg(s * 3.05, 2.4, j * 3.4, 0.5, 1.1, 1.1, rgb(110, 255, 220), nil, M.Neon) end
		end)
		for j = 0, 5 do k.egg(-2.6 + j * 1.1, 3.9, -5 + j * 1.7 % 5, 1.1, 0.9, 1.1, if j % 2 == 0 then rgb(255, 130, 150) else rgb(80, 200, 160)) end
	end)
	PetModel.place(wreck, move(Level.size / 2 + 27, -2, 34) * turn(0, 0.5, 0) * turn(0, 0, -0.35), {})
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
		local away = V(0, 0, 0)
		add(V(x, 0, z), NEAR, function(_, t: number, dt: number, car: Vector3)
			local beat = math.sin(t * 1.7 + i)
			-- Камера смотрит сверху и сзади, поэтому медуза закрывает дорогу на 7,5 studs дальше себя.
			-- Когда там едет машина, медуза отплывает в сторону.
			local wx = x + math.sin(t * 0.3 + i) * 4
			local gap = V(wx + away.X - car.X, 0, z - 7.5 + away.Z - car.Z)
			local scare = if gap.Magnitude < 11 then gap / math.max(gap.Magnitude, 0.1) * (11 - gap.Magnitude) * 3 else V(0, 0, 0)
			away += (scare - away * 0.5) * math.min(dt * 3, 1)
			PetModel.place(jelly, move(wx + away.X, 13 + beat * 0.9, z + away.Z) * turn(math.sin(t * 0.5 + i) * 0.15, 0, 0), { arms = move(0, beat * -0.35, 0) })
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
	-- Подсолнухи за забором поворачиваются за машиной, как за солнцем.
	for i = 1, 22 do
		local side, along = if i % 2 == 0 then 1 else -1, -92 + i * 8
		local x, z = side * (Level.size / 2 + 4 + i % 3), along
		local yaw = side * pi / 2
		local plant = creature(1, { head = V(0, 5.6, 0) }, function(k)
			k.up(0, 2.8, 0, 5.6, 0.4, rgb(90, 150, 70))
			k.egg(0.7, 2.6, 0, 1.5, 0.25, 0.8, rgb(110, 175, 80), turn(0, 0, 0.5))
			k.g("head")
			for j = 0, 9 do
				local a = j * pi / 5
				k.egg(math.cos(a) * 1.25, 5.6 + math.sin(a) * 1.25, -0.2, 1, 1, 0.35, rgb(255, 202, 60))
			end
			k.egg(0, 5.6, -0.3, 1.9, 1.9, 0.6, rgb(120, 78, 50))
			k.eyes(0.36, 5.75, -0.62, 0.36)
		end)
		add(V(x, 0, z), NEAR, function(_, t: number, dt: number, car: Vector3)
			local gap = car - V(x, 0, z)
			local want = if gap.Magnitude < 80 then facing(gap.X, gap.Z) else side * pi / 2
			yaw += ((want - yaw + pi) % (2 * pi) - pi) * math.min(dt * 2.5, 1)
			PetModel.place(plant, move(x, 0, z), { head = turn(0, yaw, 0) * turn(-0.25 + math.sin(t * 1.2 + i) * 0.05, 0, 0) })
		end)
	end
	-- Брызги из-под колёс в грязи и лужах.
	local splash = emitter(V(0, -60, 0), SMOKE, { Rate = 34, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(9, 15), Size = NumberSequence.new(0.8, 0.3), Color = ColorSequence.new(rgb(140, 100, 72), rgb(176, 140, 104)), Acceleration = V(0, -46, 0), SpreadAngle = Vector2.new(48, 48), Enabled = false })
	local was = V(0, 0, 0)
	add(V(0, 0, 0), nil, function(_, _t, dt: number, car: Vector3)
		local wet = car.Y < 100 and Level.terrainAt(car.X, car.Z) == "mud" and ((car - was) * V(1, 0, 1)).Magnitude > dt * 4
		splash.Enabled, was = wet, car
		if wet then
			(splash.Parent :: Part).CFrame = move(car.X, 0.6, car.Z)
		end
	end)
	-- Облака плывут вдали за полями. Теней на дороге нет: их легко спутать с грязью.
	for i = 1, 4 do
		local puff = creature(3, {}, function(k)
			for j = -1, 1 do k.egg(j * 2.6, if j == 0 then 0.8 else 0, 0, 4.4, 3 + (if j == 0 then 1 else 0), 3.4, rgb(255, 253, 246)) end
		end)
		add(V(0, 0, 0), nil, function(_, t: number)
			PetModel.place(puff, move((t * 1.6 + i * 84) % 340 - 170, 12 + i * 4, -150 - i * 9), {})
		end)
	end
	-- Бельё на верёвке колышется за северным забором.
	for line = 0, 1 do
		local x0, z0 = -62 + line * 92, -Level.size / 2 - 5
		for i = 0, 1 do box(V(0.5, 7, 0.5), move(x0 + i * 26, 3.5, z0), rgb(140, 96, 62), M.Wood) end
		box(V(26, 0.12, 0.12), move(x0 + 13, 6.6, z0), rgb(240, 235, 225))
		for i = 1, 6 do
			local x, wide, tall = x0 + i * 3.7, 2 + i % 3 * 0.5, 2.6 + i % 2
			local cloth = box(V(wide, tall, 0.1), move(x, 6.6 - tall / 2, z0), ({ rgb(255, 250, 240), rgb(240, 120, 120), rgb(120, 180, 235), rgb(255, 214, 120) })[i % 4 + 1])
			add(V(x, 0, z0), NEAR, function(_, t: number)
				cloth.CFrame = move(x, 6.6, z0) * turn(math.sin(t * 2 + i * 0.7) * 0.28 + 0.12, 0, math.sin(t * 1.4 + i) * 0.04) * move(0, -tall / 2, 0)
			end)
		end
	end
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
			local side = math.min(way // (edge * 2), 3) -- из-за округления на углу выходило 4
			local along = way - side * edge * 2 - edge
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

function LIFE.iceport()
	-- Снег идёт там, куда смотрит камера, лёгкий: лёд и эхо видны.
	local cloud = part(Enum.PartType.Block, V(110, 1, 90), move(0, 40, 0), Color3.new(), nil, 1)
	local snow = Instance.new("ParticleEmitter")
	snow.Texture, snow.Color = SPARKLE, ColorSequence.new(rgb(255, 255, 255))
	snow.Size, snow.Transparency = NumberSequence.new(0.4), NumberSequence.new(0.3, 0.7)
	snow.Lifetime, snow.Speed, snow.Rate = NumberRange.new(4, 6), NumberRange.new(6, 9), 26
	snow.EmissionDirection, snow.SpreadAngle = Enum.NormalId.Bottom, Vector2.new(20, 20)
	snow.Parent = cloud
	add(V(0, 0, 0), nil, function(_, _t, _dt, _car, focus: Vector3)
		cloud.CFrame = move(focus.X, 36, focus.Z)
	end)
	-- Пингвины в шарфах стоят у стен и радуются машине.
	local function penguin(scarf: Color3): (any) -> ()
		return function(k)
			k.both(function(s) k.egg(s * 0.4, 0.15, -0.2, 0.6, 0.3, 0.9, rgb(255, 156, 60)) end)
			k.egg(0, 1.4, 0, 1.7, 2.4, 1.6, rgb(48, 66, 116))
			k.egg(0, 1.3, -0.25, 1.3, 2, 1.3, rgb(248, 251, 255))
			k.g("head")
			k.egg(0, 2.2, 0, 1.4, 0.45, 1.4, scarf)
			k.egg(0, 2.8, 0, 1.35, 1.25, 1.25, rgb(48, 66, 116))
			k.eyes(0.3, 2.9, -0.55, 0.34)
			k.egg(0, 2.65, -0.75, 0.34, 0.2, 0.42, rgb(255, 156, 60))
			k.both(function(s)
				k.g(if s < 0 then "armL" else "armR")
				k.egg(s * 0.9, 1.45, 0, 0.32, 1.4, 0.7, rgb(48, 66, 116))
			end)
		end
	end
	local scarves = { rgb(226, 84, 84), rgb(255, 204, 84), rgb(80, 180, 175), rgb(150, 120, 220) }
	for i = 1, 8 do
		neighbour(0.95, penguin(scarves[i % 4 + 1]))
	end
	-- Вдоль забора вразвалку идёт пингвинья экскурсия с флажком.
	local tour = {}
	for i = 1, 6 do
		tour[i] = creature(0.8, {}, function(k)
			penguin(scarves[i % 4 + 1])(k)
			if i == 1 then
				k.box(1, 2.6, -0.2, 0.12, 2.6, 0.12, rgb(200, 160, 110))
				k.box(1.5, 3.6, -0.2, 1, 0.7, 0.08, rgb(255, 204, 84))
			end
		end)
	end
	around(tour, Level.size / 2 - 1, 2.2, 2.6, 3, 0.12)
	-- Чайки над каналом.
	for i = 1, 5 do
		local gull = creature(1.2, WINGS, function(k)
			k.egg(0, 0, 0, 0.7, 0.6, 1.6, rgb(250, 252, 255))
			k.egg(0, 0.2, -0.85, 0.5, 0.5, 0.5, rgb(250, 252, 255))
			k.egg(0, 0.15, -1.2, 0.16, 0.16, 0.4, rgb(255, 180, 70))
			k.both(function(s)
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 1, 0.1, 0, 1.8, 0.12, 0.7, rgb(190, 204, 226))
			end)
		end)
		add(V(0, 0, 0), nil, function(_, t: number)
			local a = t * 0.2 + i * 1.3
			local wing = math.sin(t * 6 + i) * 0.5
			PetModel.place(gull, move(math.cos(a) * 92, 27 + i % 3 * 2 + math.sin(t + i), math.sin(a) * 62) * turn(0, facing(-math.sin(a) * 92, math.cos(a) * 62), 0), { wingL = turn(0, 0, -wing), wingR = turn(0, 0, wing) })
		end)
	end
	-- Кит дышит фонтанчиком в море за забором.
	local whale = creature(3, {}, function(k)
		k.egg(0, 0.4, 0, 3.6, 2.6, 6, rgb(92, 128, 196))
		k.egg(0, 0.6, 4, 3.6, 0.4, 1.6, rgb(92, 128, 196))
		k.both(function(s) k.egg(s * 1.5, 0.9, -1.8, 0.4, 0.5, 0.5, rgb(34, 38, 60)) end)
		k.egg(0, 2.4, -0.6, 0.5, 1.8, 0.5, rgb(214, 240, 255))
		k.egg(0, 3.4, -0.6, 1.8, 0.6, 1.8, rgb(214, 240, 255))
	end)
	add(V(0, 0, 0), nil, function(_, t: number)
		PetModel.place(whale, move((t * 1.6) % 340 - 170, -1.6 + math.sin(t * 0.8) * 1.2, -172) * turn(0, -pi / 2, 0), {})
	end)
	-- Пар над чашкой столовой и дым мастерской.
	for _, at in { V(-66, 13, 103), V(-80, 13, 42) } do
		emitter(at, SMOKE, { Rate = 4, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(2, 3), Size = NumberSequence.new(1, 3.5), Transparency = NumberSequence.new(0.65, 1), Color = ColorSequence.new(rgb(250, 252, 255)) })
	end
end

function LIFE.volcano()
	-- Мартышки с бананами стоят у стен и радуются машине.
	for i = 1, 9 do
		neighbour(0.9, function(k)
			local fur = ({ rgb(150, 100, 70), rgb(190, 130, 80), rgb(120, 90, 90) })[i % 3 + 1]
			local face = rgb(250, 214, 176)
			k.egg(0, 1.2, 0, 1.6, 2, 1.4, fur)
			k.egg(0, 1.15, -0.35, 1.1, 1.4, 0.9, face)
			k.both(function(s) k.egg(s * 0.4, 0.2, -0.2, 0.55, 0.4, 0.9, fur) end)
			for j = 0, 3 do k.egg(0.3 + j * 0.15, 0.8 + j * 0.4, 0.8 + math.sin(j) * 0.2, 0.26, 0.5, 0.26, fur) end
			k.g("head")
			k.egg(0, 2.75, 0, 1.6, 1.5, 1.4, fur)
			k.egg(0, 2.65, -0.4, 1.3, 1.1, 0.8, face)
			k.both(function(s) k.egg(s * 0.9, 2.8, 0, 0.5, 0.6, 0.24, face) end)
			k.eyes(0.3, 2.85, -0.75, 0.34)
			k.egg(0, 2.4, -0.82, 0.4, 0.12, 0.1, rgb(110, 60, 50))
			k.both(function(s)
				k.g(if s < 0 then "armL" else "armR")
				k.egg(s * 0.9, 1.3, -0.1, 0.4, 1.4, 0.45, fur)
				if s > 0 then
					for j = -1, 1 do k.egg(1 + j * 0.26, 0.55 + math.abs(j) * 0.12, -0.3, 0.4, 0.28, 0.28, rgb(255, 220, 70), turn(0, 0, j * 0.5)) end
				end
			end)
		end)
	end
	-- Попугаи летают над островом.
	for i = 1, 6 do
		local c = ({ rgb(230, 80, 70), rgb(80, 160, 235), rgb(110, 200, 110) })[i % 3 + 1]
		local bird = creature(1.2, WINGS, function(k)
			k.egg(0, 0, 0, 0.8, 0.7, 1.6, c)
			k.egg(0, 0.25, -0.85, 0.65, 0.65, 0.65, c)
			k.egg(0, 0.18, -1.25, 0.3, 0.3, 0.4, rgb(70, 60, 74))
			k.egg(0, 0, 1.3, 0.4, 0.14, 1.4, rgb(255, 210, 80))
			k.both(function(s)
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 0.95, 0.1, 0, 1.7, 0.12, 0.9, c:Lerp(rgb(255, 220, 90), 0.4))
			end)
		end)
		local far, pace = 60 + i * 13, (if i % 2 == 0 then -1 else 1) * 0.17
		add(V(0, 0, 0), nil, function(_, t: number)
			local a = t * pace + i * 1.1
			local wing = math.sin(t * 9 + i) * 0.6
			PetModel.place(bird, move(math.cos(a) * far, 26 + i % 3 * 3 + math.sin(t + i), math.sin(a) * far * 0.8) * turn(0, facing(-math.sin(a) * pace, math.cos(a) * pace * 0.8), 0), { wingL = turn(0, 0, -wing), wingR = turn(0, 0, wing) })
		end)
	end
	-- Дельфины прыгают в море за берегом.
	for i = 1, 4 do
		local dolphin = creature(2.2, {}, function(k)
			k.egg(0, 0, 0, 1.1, 1.1, 3.4, rgb(98, 150, 205))
			k.egg(0, -0.2, -0.2, 0.9, 0.8, 2.8, rgb(226, 240, 250))
			k.egg(0, -0.05, -1.8, 0.4, 0.36, 1, rgb(98, 150, 205))
			k.egg(0, 0.7, 0.2, 0.16, 0.7, 0.7, rgb(80, 128, 185), turn(-0.5, 0, 0))
			k.egg(0, 0, 1.9, 1.5, 0.18, 0.7, rgb(80, 128, 185))
			k.both(function(s) k.egg(s * 0.45, 0.15, -1.2, 0.14, 0.18, 0.18, rgb(30, 34, 50)) end)
		end)
		local side = if i % 2 == 0 then 1 else -1
		add(V(0, 0, 0), nil, function(_, t: number)
			local p = (t * 0.28 + i * 0.27) % 1
			local z = ((i * 97) % 240 - 120) + (p - 0.5) * 34 * side
			PetModel.place(dolphin, move(side * (196 + i * 4), math.sin(p * pi) * 13 - 6, z) * turn(0, if side > 0 then pi else 0, 0) * turn(math.cos(p * pi) * 0.9, 0, 0), {})
		end)
	end
	-- Бабочки у цветов, пар над источниками и искры над лавой.
	for i = 1, 8 do
		local x, z = free(2)
		butterfly(V(x, random:NextNumber(2.5, 5), z), ({ rgb(255, 150, 80), rgb(120, 220, 210), rgb(255, 130, 190) })[i % 3 + 1])
	end
	for _, at in { V(-100, 4, 46), V(-80, 4, 42), V(-75, 4, 52) } do
		emitter(at, SMOKE, { Rate = 4, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(2, 3), Size = NumberSequence.new(1.4, 4), Transparency = NumberSequence.new(0.65, 1), Color = ColorSequence.new(rgb(245, 252, 255)) })
	end
	for _, at in { V(-88, 1, -10), V(88, 1, -10), V(0, 1, 88), V(0, 34, -10), V(-32, 1, -10), V(32, 1, -10) } do
		emitter(at, SPARKLE, { Rate = 5, Lifetime = NumberRange.new(1.5, 2.6), Speed = NumberRange.new(4, 8), Size = NumberSequence.new(0.6, 0), Color = ColorSequence.new(rgb(255, 210, 90), rgb(255, 90, 40)), LightEmission = 1, SpreadAngle = Vector2.new(50, 50) })
	end
end

function LIFE.airport()
	-- Воробьи-пассажиры стоят у стен с чемоданами и машут платком.
	for i = 1, 10 do
		neighbour(0.9, function(k)
			local c = ({ rgb(190, 146, 108), rgb(130, 160, 210), rgb(236, 170, 120) })[i % 3 + 1]
			local bag = ({ rgb(232, 88, 80), rgb(110, 206, 178), rgb(255, 208, 84) })[i % 3 + 1]
			k.both(function(s) k.egg(s * 0.35, 0.12, -0.15, 0.4, 0.24, 0.7, rgb(255, 160, 80)) end)
			k.egg(0, 1.2, 0, 1.7, 1.9, 1.6, c)
			k.egg(0, 1.1, -0.32, 1.25, 1.5, 1.1, rgb(252, 244, 230))
			k.box(1.5, 0.6, 0.1, 0.6, 1.1, 1.4, bag)
			k.box(1.5, 0.6, 0.1, 0.64, 1.14, 0.2, rgb(252, 250, 246))
			k.g("head")
			k.egg(0, 2.55, 0, 1.6, 1.45, 1.45, c)
			k.eyes(0.36, 2.68, -0.62, 0.4)
			k.egg(0, 2.42, -0.86, 0.42, 0.3, 0.5, rgb(255, 160, 80))
			k.egg(0, 3.25, 0.05, 1.3, 0.5, 1.3, bag)
			k.egg(0, 3.1, -0.6, 1, 0.14, 0.6, bag)
			k.both(function(s)
				k.g(if s < 0 then "armL" else "armR")
				k.egg(s * 0.95, 1.4, 0, 0.35, 1.2, 0.9, c)
				if s > 0 then k.egg(1.15, 0.8, -0.35, 0.7, 0.5, 0.12, rgb(255, 255, 255)) end
			end)
		end)
	end
	-- Клин журавлей высоко над полем.
	local flock = {}
	for i = 1, 7 do
		flock[i] = creature(1.5, WINGS, function(k)
			k.egg(0, 0, 0, 0.7, 0.6, 1.9, rgb(226, 232, 244))
			k.egg(0, 0.1, -1.3, 0.3, 0.3, 1.1, rgb(226, 232, 244))
			k.egg(0, 0.12, -2, 0.34, 0.34, 0.5, rgb(232, 88, 80))
			k.egg(0, 0, 1.4, 0.2, 0.14, 1.1, rgb(80, 90, 120))
			k.both(function(s)
				k.g(if s < 0 then "wingL" else "wingR")
				k.egg(s * 1.2, 0.1, 0, 2.2, 0.12, 0.9, rgb(206, 216, 236))
				k.egg(s * 2.2, 0.1, 0.1, 0.8, 0.1, 0.7, rgb(80, 90, 120))
			end)
		end)
	end
	add(V(0, 0, 0), nil, function(_, t: number)
		local a = t * 0.12
		local base = move(math.cos(a) * 120, 34, math.sin(a) * 120) * turn(0, facing(-math.sin(a), math.cos(a)), 0)
		for i, bird in flock do
			local row, side = i // 2, if i % 2 == 0 then -1 else 1
			local wing = math.sin(t * 5 - row * 0.6) * 0.5
			PetModel.place(bird, base * move(side * row * 3.6, math.sin(t + i) * 0.4, row * 3.6), { wingL = turn(0, 0, -wing), wingR = turn(0, 0, wing) })
		end
	end)
	-- Бумажные самолётики кружат у зданий, одуванчиковый пух летит по ветру.
	for i = 1, 9 do
		local x, z = free(3)
		local c = ({ rgb(255, 255, 255), rgb(150, 210, 255), rgb(255, 214, 140) })[i % 3 + 1]
		flutter(V(x, random:NextNumber(8, 13), z), creature(1.6, WINGS, function(k)
			k.box(-0.22, 0.1, 0, 0.5, 0.06, 1.05, c, turn(0, 0.22, 0.35))
			k.box(0.22, 0.1, 0, 0.5, 0.06, 1.05, c, turn(0, -0.22, -0.35))
			k.box(0, -0.08, 0.05, 0.06, 0.34, 0.95, c:Lerp(rgb(90, 110, 160), 0.25))
		end), random:NextNumber(8, 14), random:NextNumber(0.35, 0.6), 0)
	end
	-- Пар над чашкой кафе
	emitter(V(136, 14, -10), SMOKE, { Rate = 3, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(2, 3), Size = NumberSequence.new(1.2, 3.6), Transparency = NumberSequence.new(0.7, 1), Color = ColorSequence.new(rgb(255, 255, 255)) })
end

function LIFE.lunapark()
	-- Лунатики с шариками у аттракционов: увидят машину и прыгают.
	for i = 1, 11 do
		neighbour(0.9, function(k)
			local c = ({ rgb(126, 214, 160), rgb(255, 160, 200), rgb(140, 170, 250), rgb(255, 200, 120) })[i % 4 + 1]
			local ball = ({ rgb(240, 92, 110), rgb(255, 212, 92), rgb(110, 224, 196) })[i % 3 + 1]
			k.both(function(s) k.egg(s * 0.4, 0.15, -0.1, 0.6, 0.35, 0.8, c) end)
			k.egg(0, 1.1, 0, 1.6, 1.7, 1.4, c)
			k.egg(0, 1, -0.3, 1.1, 1.2, 1, rgb(252, 248, 255))
			k.g("head")
			k.egg(0, 2.4, 0, 1.9, 1.5, 1.5, c)
			if i % 2 == 0 then
				k.egg(0, 2.5, -0.66, 0.8, 0.9, 0.4, rgb(252, 248, 255))
				k.egg(0, 2.48, -0.84, 0.44, 0.56, 0.2, rgb(40, 36, 60))
			else
				k.eyes(0.42, 2.5, -0.64, 0.44)
			end
			k.both(function(s)
				k.egg(s * 0.5, 3.3, 0, 0.12, 0.7, 0.12, c, turn(0, 0, s * -0.35))
				k.egg(s * 0.62, 3.65, 0, 0.32, 0.32, 0.32, rgb(255, 232, 150), nil, M.Neon)
				k.g(if s < 0 then "armL" else "armR")
				k.egg(s * 0.9, 1.4, 0, 0.36, 1, 0.4, c)
				if s > 0 then
					k.box(1.1, 3, 0, 0.07, 3.2, 0.07, rgb(252, 248, 255))
					k.egg(1.1, 5.2, 0, 1.5, 1.8, 1.5, ball)
				end
				k.g("head")
			end)
		end)
	end
	-- Улетевшие шарики медленно поднимаются и снова отпускаются.
	for i = 1, 9 do
		local x, z = free(3)
		local balloon = creature(1.4, {}, function(k)
			k.egg(0, 0, 0, 1.6, 1.9, 1.6, ({ rgb(240, 92, 110), rgb(255, 212, 92), rgb(96, 150, 240) })[i % 3 + 1])
			k.box(0, -1.7, 0, 0.06, 1.7, 0.06, rgb(252, 248, 255))
		end)
		add(V(x, 0, z), NEAR, function(_, t: number)
			local p = (t * 0.035 + i * 0.37) % 1
			PetModel.place(balloon, move(x + math.sin(t * 0.6 + i) * 1.6, 5 + p * 40, z + math.cos(t * 0.5 + i) * 1.2) * turn(0, 0, math.sin(t * 0.9 + i) * 0.12), {})
		end)
	end
	-- Тарелка с гостями облетает парк.
	local ship = creature(3, {}, function(k)
		k.egg(0, 0, 0, 4.4, 0.9, 4.4, rgb(200, 206, 232))
		k.egg(0, 0.45, 0, 2.2, 1.5, 2.2, rgb(170, 230, 255), nil, M.Glass, 0.3)
		k.egg(0, 0.5, 0, 0.9, 1, 0.9, rgb(126, 214, 120))
		for j = 0, 7 do k.egg(math.cos(j * pi / 4) * 1.9, -0.1, math.sin(j * pi / 4) * 1.9, 0.4, 0.4, 0.4, if j % 2 == 0 then rgb(255, 212, 92) else rgb(255, 120, 190), nil, M.Neon) end
	end)
	add(V(0, 0, 0), nil, function(_, t: number)
		local a = t * 0.16
		PetModel.place(ship, move(math.cos(a) * 232, 30 + math.sin(t * 0.7) * 2, math.sin(a) * 232) * turn(0, t * 1.5, 0) * turn(0.08, 0, 0), {})
	end)
	for _, at in { V(-44, 13, -32), V(44, 14, -32) } do
		emitter(at, SPARKLE, { Rate = 4, Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(2, 4), Size = NumberSequence.new(0.6, 0), Color = ColorSequence.new(rgb(255, 232, 160), rgb(255, 150, 200)), LightEmission = 0.8, SpreadAngle = Vector2.new(60, 60) })
	end
end

local lives: { [string]: Life } = {}
local current: Life? = nil

-- Слабый телефон: мелочи двигаются через кадр и только совсем рядом, частиц меньше.
local pace, weak, odd, late = Pace.new(), false, false, 0
local function thin(life: Life)
	for _, d in life.folder:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			local full = d:GetAttribute("Rate") or d.Rate
			d:SetAttribute("Rate", full)
			d.Rate = if weak then full * 0.35 else full
		end
	end
end

-- Карта строится по частям, поэтому прячем лишнее чуть позже смены карты.
local asked = 0
local function trim()
	asked += 1
	local mine = asked
	MapTrim.restore()
	if not weak then
		return
	end
	task.delay(3, function()
		if mine == asked and weak then
			MapTrim.trim(world)
		end
	end)
end

local function refresh()
	if weak then
		trim()
	end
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
		folder.Name, taken = "MapLife", {}
		build()
		life = { folder = folder, things = things, placed = false }
		lives[id] = life
		if weak then
			thin(life)
		end
	end
	life.folder.Parent = workspace
	current = life
end
world:GetAttributeChangedSignal("Level"):Connect(refresh)
refresh()

-- Машина игрока. Эхо тоже зовутся Robot, а после взрыва машина стоит в списке за ними, поэтому смотрим на метку.
local driver: BasePart? = nil
local function mine(): BasePart?
	if not driver or driver.Parent ~= world then
		driver = nil
		for _, child in world:GetChildren() do
			if child.Name == "Robot" and child:IsA("BasePart") and not child:GetAttribute("Echo") then
				driver = child
			end
		end
	end
	return driver
end

local clock = 0
RunService.RenderStepped:Connect(function(dt)
	local life = current
	if Pace.feed(pace, dt) ~= weak then
		weak = pace.weak
		for _, each in lives do
			thin(each)
		end
		trim()
	end
	late += dt
	odd = not odd
	if weak and odd then
		return
	end
	dt, late = late, 0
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
	local robot = mine()
	local car = if robot then robot.Position else V(0, 500, 0)
	for _, thing in life.things do
		local near = thing.near
		if not near or ((thing.at - focus) * V(1, 0, 1)).Magnitude < (if weak then near * 0.55 else near) or not life.placed then
			thing:step(clock, dt, car, focus)
		end
	end
	life.placed = true
end)
