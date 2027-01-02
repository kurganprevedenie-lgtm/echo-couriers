-- Звери и птицы (klarik9107): кошки на крышах, собаки у дороги, стайки, жуки, белки, крабы, летучие мыши и олени.
-- Кто где живёт и как пугается: src/shared/Wild.luau. Не твёрдые, на езду не влияют.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Decor = require(Shared:WaitForChild("Decor"))
local Wild = require(Shared:WaitForChild("Wild"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local DecorModels = require(script.Parent:WaitForChild("DecorModels"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local Beasts = require(script.Parent:WaitForChild("Beasts"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local NEAR = 62
local INK, WHITE = rgb(42, 40, 56), rgb(250, 250, 255)

local folder = Instance.new("Folder")
folder.Name = "Wild"
local lastAt, speed, ticks = Vector3.zero, 0, 0
local clock = 0
-- Каждую зверушку двигаем, только пока её видно.
local serial, turns = 0, setmetatable({}, { __mode = "k" }) :: any
local function place(body: PetModel.Body, at: CFrame, groups: { [string]: CFrame }, grow: number?)
	local n = turns[body]
	if not n then
		serial += 1
		turns[body] = serial
	end
	if not n or grow and math.abs(grow - body.shown) > 0.3 or Eye.due(ticks + n, at.X, at.Y, at.Z, 3 * body.scale, Eye.slow(at.X, at.Z, lastAt.X, lastAt.Z)) then
		if (body :: any).real then -- дышит: еле заметно покачивается, каждый в свой такт
			at *= turn(sin(clock * 1.9 + turns[body] * 2.3) * 0.012, 0, sin(clock * 0.9 + turns[body]) * 0.01)
		end
		PetModel.place(body, at, groups, grow)
	end
end

type Beast = { a: Wild.Animal, bodies: { PetModel.Body }, mood: Wild.Mood, at: number, run: number, look: number, grow: number }
local beasts: { Beast } = {}
local id, ticket, check, dark = "", 0, 0, 0
local pace, weak = Pace.new(), false
local driver: BasePart? = nil

-- Модели ----------------------------------------------------------------------
local FUR = { rgb(250, 170, 90), rgb(92, 94, 114), rgb(246, 238, 226) }
local MODELS: { [string]: (any, number, string) -> { [string]: Vector3 } } = {}
function MODELS.cat(k, n)
	DecorModels.cat(k, FUR[n % 3 + 1])
	return { head = V(-0.35, 0.5, 0), tail = V(0.5, 0.3, -0.1) }
end
function MODELS.dog(k, n)
	local c = ({ rgb(206, 146, 92), rgb(236, 226, 210), rgb(110, 96, 100) })[n % 3 + 1]
	k.egg(0, 1.05, 0.2, 1, 1, 1.9, c)
	k.box(0, 1.3, -0.6, 0.9, 0.22, 0.4, rgb(228, 80, 84)) -- ошейник
	for i, z in { -0.4, 0.8 } do
		k.both(function(s) k.g(if (i == 1) == (s > 0) then "legA" else "legB") k.box(s * 0.32, 0.4, z, 0.26, 0.8, 0.28, c) end)
	end
	k.g("head") k.egg(0, 1.75, -0.95, 0.95, 0.9, 0.95, c) k.egg(0, 1.6, -1.45, 0.5, 0.42, 0.6, WHITE) k.egg(0, 1.72, -1.74, 0.22, 0.18, 0.16, INK)
	k.both(function(s) k.egg(s * 0.24, 1.92, -1.36, 0.15, 0.19, 0.1, INK) k.egg(s * 0.5, 1.7, -0.85, 0.22, 0.75, 0.4, c:Lerp(INK, 0.35)) end)
	k.g("tail") k.egg(0, 1.65, 1.2, 0.24, 0.9, 0.24, c, turn(0.5, 0, 0))
	return { head = V(0, 1.4, -0.6), tail = V(0, 1.3, 1), legA = V(0, 0.8, 0), legB = V(0, 0.8, 0) }
end
local BIRDS = { dock = rgb(150, 210, 240), iceport = WHITE, volcano = rgb(90, 210, 150), village = rgb(180, 140, 104), garden = rgb(255, 196, 96), airport = rgb(120, 160, 230), lunapark = rgb(240, 160, 210) }
function MODELS.bird(k, n, map)
	local c = (BIRDS[map] or rgb(150, 154, 180)):Lerp(WHITE, n % 3 * 0.16)
	k.egg(0, 0.5, 0, 0.6, 0.6, 0.95, c) k.egg(0, 0.42, -0.1, 0.45, 0.42, 0.7, c:Lerp(WHITE, 0.5))
	k.box(0, 0.55, 0.62, 0.4, 0.1, 0.5, c:Lerp(INK, 0.3))
	k.both(function(s) k.box(s * 0.12, 0.12, 0, 0.07, 0.26, 0.07, rgb(255, 160, 80)) end)
	k.g("head") k.egg(0, 0.92, -0.32, 0.5, 0.48, 0.5, c) k.wedge(0, 0.88, -0.64, 0.16, 0.14, 0.26, rgb(255, 170, 70)) k.both(function(s) k.egg(s * 0.17, 0.98, -0.49, 0.1, 0.13, 0.08, INK) end)
	k.both(function(s) k.g(if s < 0 then "wingL" else "wingR") k.egg(s * 0.5, 0.62, 0.08, 0.75, 0.14, 0.6, c:Lerp(INK, 0.18)) end)
	return { head = V(0, 0.7, -0.2), wingL = V(-0.22, 0.62, 0), wingR = V(0.22, 0.62, 0) }
end
function MODELS.squirrel(k)
	local c = rgb(216, 122, 66)
	k.egg(0, 0.65, 0, 0.75, 1, 0.85, c) k.egg(0, 0.6, -0.2, 0.5, 0.75, 0.6, rgb(250, 226, 196))
	k.egg(0, 0.62, -0.55, 0.34, 0.36, 0.34, rgb(150, 98, 56)) k.egg(0, 0.76, -0.55, 0.38, 0.16, 0.38, rgb(110, 74, 48)) -- орех
	k.g("head") k.egg(0, 1.3, -0.15, 0.65, 0.6, 0.65, c) k.both(function(s) k.egg(s * 0.2, 1.68, -0.1, 0.18, 0.42, 0.16, c) k.egg(s * 0.18, 1.36, -0.42, 0.13, 0.16, 0.1, INK) end)
	k.g("tail") k.egg(0, 1.05, 0.7, 0.55, 1.5, 0.6, rgb(236, 150, 86), turn(-0.25, 0, 0)) k.egg(0, 1.75, 0.95, 0.5, 0.6, 0.55, rgb(250, 206, 156))
	return { head = V(0, 1, -0.1), tail = V(0, 0.45, 0.45) }
end
function MODELS.crab(k, n, map)
	local c = if map == "iceport" then rgb(110, 160, 220) elseif map == "abyss" then rgb(240, 130, 170) else rgb(238, 96, 72)
	k.egg(0, 0.45, 0, 1.3, 0.65, 0.95, c)
	k.both(function(s) k.box(s * 0.25, 0.9, -0.25, 0.09, 0.4, 0.09, c) k.egg(s * 0.25, 1.15, -0.27, 0.26, 0.28, 0.24, WHITE) k.egg(s * 0.25, 1.15, -0.38, 0.13, 0.16, 0.1, INK) end)
	k.both(function(s) for i = 0, 1 do k.g(if (i == 0) == (s > 0) then "legA" else "legB") k.box(s * 0.75, 0.25, -0.15 + i * 0.4, 0.6, 0.12, 0.13, c:Lerp(INK, 0.2), turn(0, 0, s * -0.6)) end end)
	k.both(function(s) k.g(if s < 0 then "clawL" else "clawR") k.egg(s * 0.8, 0.62, -0.55, 0.52, 0.42, 0.5, c) k.wedge(s * 0.8, 0.82, -0.8, 0.2, 0.24, 0.36, c:Lerp(WHITE, 0.3)) end)
	return { clawL = V(-0.55, 0.5, -0.3), clawR = V(0.55, 0.5, -0.3), legA = V(0, 0.4, 0), legB = V(0, 0.4, 0) }
end
function MODELS.snail(k, n)
	local c = ({ rgb(240, 150, 110), rgb(140, 190, 230), rgb(200, 150, 230), rgb(250, 206, 110) })[n % 4 + 1]
	k.egg(0, 0.2, 0, 0.55, 0.36, 1.7, rgb(236, 206, 160)) k.g("shell") k.egg(0, 0.72, 0.2, 0.8, 1.05, 1.1, c) k.tube(0, 0.72, 0.2, 0.86, 0.62, 0.62, c:Lerp(WHITE, 0.4)) k.tube(0, 0.72, 0.2, 0.9, 0.28, 0.28, c)
	k.g("head") k.egg(0, 0.45, -0.75, 0.45, 0.6, 0.45, rgb(236, 206, 160)) k.both(function(s) k.box(s * 0.13, 0.9, -0.8, 0.07, 0.42, 0.07, rgb(236, 206, 160), turn(0, 0, s * -0.2)) k.egg(s * 0.18, 1.12, -0.8, 0.18, 0.18, 0.18, INK) end)
	return { head = V(0, 0.3, -0.4), shell = V(0, 0.3, 0.2) }
end
function MODELS.beetle(k, n)
	local c = ({ rgb(70, 170, 130), rgb(110, 110, 210), rgb(190, 100, 180) })[n % 3 + 1]
	k.egg(0, 0.36, 0.1, 0.8, 0.6, 1.1, c) k.egg(0, 0.32, -0.5, 0.55, 0.45, 0.45, INK) k.wedge(0, 0.6, -0.78, 0.13, 0.4, 0.22, INK)
	k.box(0, 0.62, 0.15, 0.05, 0.14, 0.9, INK)
	k.both(function(s) for i = 0, 2 do k.g(if (i % 2 == 0) == (s > 0) then "legA" else "legB") k.box(s * 0.45, 0.14, i * 0.32 - 0.25, 0.4, 0.08, 0.08, INK, turn(0, 0, s * -0.4)) end end)
	return { legA = V(0, 0.2, 0), legB = V(0, 0.2, 0) }
end
function MODELS.ladybird(k)
	k.egg(0, 0.3, 0, 0.6, 0.4, 0.8, INK) k.egg(0, 0.34, -0.45, 0.42, 0.36, 0.34, INK)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR") k.egg(s * 0.2, 0.45, 0.08, 0.5, 0.5, 0.9, rgb(236, 66, 62))
		for i = 0, 1 do k.egg(s * 0.28, 0.66, i * 0.36 - 0.1, 0.17, 0.1, 0.17, INK) end
	end)
	return { wingL = V(-0.05, 0.4, -0.3), wingR = V(0.05, 0.4, -0.3) }
end
function MODELS.bat(k)
	local c = rgb(120, 100, 160)
	k.egg(0, 0, 0, 0.6, 0.65, 0.6, c) k.both(function(s) k.egg(s * 0.2, 0.42, 0, 0.18, 0.4, 0.12, c) k.egg(s * 0.14, 0.08, -0.28, 0.14, 0.17, 0.08, rgb(255, 224, 130), nil, Enum.Material.Neon) end)
	k.both(function(s) k.g(if s < 0 then "wingL" else "wingR") k.wedge(s * 0.75, 0.05, 0.05, 1, 0.1, 0.8, c:Lerp(INK, 0.3)) k.box(s * 1.3, 0.08, 0.05, 0.5, 0.08, 0.5, c:Lerp(INK, 0.3), turn(0, s * 0.5, 0)) end)
	return { wingL = V(-0.25, 0.05, 0), wingR = V(0.25, 0.05, 0) }
end
function MODELS.deer(k, n)
	local c = rgb(196, 136, 88)
	k.egg(0, 2.6, 0.2, 1.4, 1.4, 2.8, c) k.egg(0, 2.4, 1.5, 0.5, 0.6, 0.4, WHITE)
	for i = 0, 1 do k.both(function(s) k.box(s * 0.45, 1, i * 1.7 - 0.6, 0.26, 2.1, 0.26, c:Lerp(INK, 0.2)) end) end
	for i = 0, 2 do k.egg(0.55, 3, i * 0.6 - 0.4, 0.36, 0.2, 0.3, WHITE) end
	k.g("head") k.egg(0, 3.7, -1.25, 0.65, 2.1, 0.75, c, turn(-0.45, 0, 0)) k.egg(0, 4.6, -1.75, 0.75, 0.75, 1.2, c) k.egg(0, 4.5, -2.35, 0.26, 0.24, 0.2, INK)
	k.both(function(s) k.egg(s * 0.5, 4.95, -1.4, 0.55, 0.28, 0.2, c, turn(0, 0, s * 0.4)) k.egg(s * 0.32, 4.75, -2, 0.14, 0.18, 0.14, INK) if n % 2 == 1 then k.box(s * 0.45, 5.6, -1.4, 0.16, 1.4, 0.16, rgb(230, 206, 170), turn(0, 0, s * -0.4)) k.box(s * 0.95, 5.9, -1.4, 0.7, 0.14, 0.14, rgb(230, 206, 170), turn(0, 0, s * 0.6)) end end)
	return { head = V(0, 3, -0.9) }
end

-- Постройка по кусочку за кадр ---------------------------------------------------
local function build()
	for _, b in beasts do
		for _, body in b.bodies do
			body.model:Destroy();
			(body :: any).gone = true
		end
	end
	table.clear(beasts)
	ticket += 1
	local mine = ticket
	id = Level.id
	local name = id
	local function pause()
		task.wait()
		if mine ~= ticket or Level.id ~= name then
			coroutine.yield() -- карта сменилась: эта постройка больше не проснётся
		end
	end
	while not Decor.known[name] do -- места сначала считают мелочи карты
		pause()
	end
	for _, a in Wild.spots(Decor.known[name], pause) do
		local bodies = {}
		for i = 1, if a.kind == "bird" then 4 else 1 do
			local pivots = {}
			local body = PetModel.make("Beast", function(k)
				pivots = MODELS[a.kind](k, a.n + i - 1, name)
			end, if a.kind == "deer" then 1.15 elseif a.kind == "ladybird" or a.kind == "beetle" then 1.15 else 1)
			body.pivots = pivots
			Beasts.dress(body, a.kind, if a.kind == "bird" then ({ village = 1, iceport = 3, volcano = 4, garden = 2, airport = 2, dock = 3 })[name] or 1 elseif a.kind == "crab" then (if name == "iceport" then 2 elseif name == "abyss" then 3 else 1) else a.n + i)
			for _, piece in body.pieces do
				piece.part.CastShadow = false
			end
			table.insert(bodies, body)
		end
		table.insert(beasts, { a = a, bodies = bodies, mood = Wild.mood(), at = 0, run = 0, look = 0, grow = 1 })
		pause()
	end
end

-- Движения ----------------------------------------------------------------------
local function legs(t: number, k: number): (CFrame, CFrame)
	return turn(sin(t) * k, 0, 0), turn(-sin(t) * k, 0, 0)
end
local MOVES: { [string]: (Beast, number, number, Vector3, number) -> () } = {}
function MOVES.cat(b, t, dt, car)
	local a = b.a
	local want = 0
	if (car - V(a.x, 0, a.z)).Magnitude < 40 then -- следит глазами за машиной
		local yaw = math.atan2(-(car.X - a.x), -(car.Z - a.z)) - a.yaw - pi / 2
		want = math.clamp((yaw + pi) % (2 * pi) - pi, -1.4, 1.4)
	end
	b.look += (want - b.look) * math.min(dt * 5, 1)
	place(b.bodies[1], move(a.x, a.y, a.z) * turn(0, a.yaw, 0), { head = turn(0, b.look, 0), tail = turn(0, 0, sin(t * 1.7) * 0.4) })
end
function MOVES.dog(b, t, dt, car)
	local a = b.a
	local before = b.at
	local near
	b.at, near = Wild.chase(a, b.at, car.X, car.Z, dt)
	local went = b.at - before
	b.run += math.abs(went) * 1.6
	local busy = math.min(math.abs(went) / dt / 6, 1)
	if math.abs(went) > 0.01 then
		b.look = if went > 0 then 0 else pi
	end
	local yaw = a.yaw + b.look
	b.grow += ((yaw - b.grow + pi) % (2 * pi) - pi) * math.min(dt * 9, 1) -- поворачивается плавно
	local la, lb = legs(b.run * 2, busy * 0.8)
	place(b.bodies[1], move(a.x - sin(a.yaw) * b.at, math.abs(sin(b.run * 2)) * 0.25 * busy, a.z - cos(a.yaw) * b.at) * turn(0, b.grow, 0),
		{ legA = la, legB = lb, head = turn(if near then sin(t * 9) * 0.08 + 0.12 else 0, 0, 0), tail = turn(0, 0, sin(t * (if near then 16 else 5)) * 0.5) })
end
function MOVES.bird(b, t, _, _, fear)
	local a = b.a
	for i, body in b.bodies do
		local w = i * 1.57 + a.n
		local up = math.clamp(fear * 1.5 - i * 0.12, 0, 1)
		up = up * up * (3 - 2 * up)
		local x, z = a.x + cos(w) * 1.7, a.z + sin(w) * 1.5
		if up > 0 then -- взлетели и кружат, пока машина рядом
			local s = t * 1.5 + w
			local r = 1.7 + up * 5
			local flap = sin(t * 24 + i) * 1.1
			place(body, move(a.x + cos(w + (s - w) * up) * r, up * (8 + i * 0.7), a.z + sin(w + (s - w) * up) * r) * turn(up * 0.2, -(w + (s - w) * up) - pi, 0), { wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap) })
		else
			local peck = math.max(sin(t * 1.3 + i * 2.1), 0) ^ 4
			place(body, move(x, math.max(sin(t * 2.3 + i), 0) ^ 8 * 0.3, z) * turn(0, w * 2 + sin(t * 0.4 + i) * 0.5, 0), { head = turn(-peck * 0.9, sin(t * 0.9 + i * 1.7) ^ 3 * 0.9 * (1 - peck), 0), wingL = if (body :: any).real then turn(0, 1.28, 0) * turn(0, 0, 1.15) else turn(0, 0, 1.2), wingR = if (body :: any).real then turn(0, -1.28, 0) * turn(0, 0, -1.15) else turn(0, 0, -1.2) })
		end
	end
end
function MOVES.squirrel(b, t, dt, _, fear)
	local a = b.a
	-- Прыжками носит орехи из конца в конец, там закапывает. Испугалась: быстро в дальний конец и замерла.
	local cycle = (t * 0.16 + a.n * 0.37) % 1
	local want = if fear > 0.5 then a.reach elseif cycle < 0.3 then -a.reach + cycle / 0.3 * a.reach * 2 elseif cycle < 0.5 then a.reach elseif cycle < 0.8 then a.reach - (cycle - 0.5) / 0.3 * a.reach * 2 else -a.reach
	local step = (if fear > 0.5 then 13 else 5) * dt
	local went = math.clamp(want - b.at, -step, step)
	b.at += went
	b.run += math.abs(went) * 1.7
	local busy = math.abs(went) > 0.004
	if busy then
		b.look = if went > 0 then 0 else pi
	end
	local dig = if busy or fear > 0.5 then 0 else math.abs(sin(t * 9)) * 0.35
	place(b.bodies[1], move(a.x - sin(a.yaw) * b.at, if busy then math.abs(sin(b.run)) * 0.7 else 0, a.z - cos(a.yaw) * b.at) * turn(-dig, a.yaw + b.look, 0), { head = turn(0, if fear > 0.5 then sin(t * 5) * 0.4 else 0, 0), tail = turn(sin(t * 3) * 0.15 - fear * 0.3, 0, 0) })
end
function MOVES.crab(b, t, dt, car, fear)
	local a = b.a
	local side = if fear > 0.2 then (if -(car.X - a.x) * sin(a.yaw) - (car.Z - a.z) * cos(a.yaw) > 0 then -a.reach else a.reach) else sin(t * 0.5 + a.n * 2) * a.reach
	local step = (if fear > 0.2 then 12 else 2) * dt
	local went = math.clamp(side - b.at, -step, step)
	b.at += went
	b.run += math.abs(went) * 5
	local la, lb = turn(0, 0, sin(b.run) * 0.35), turn(0, 0, -sin(b.run) * 0.35)
	local claw = 0.25 + sin(t * 2 + a.n) * 0.2 + fear * 0.6
	place(b.bodies[1], move(a.x - sin(a.yaw) * b.at, 0, a.z - cos(a.yaw) * b.at) * turn(0, a.yaw + pi / 2, 0), { legA = la, legB = lb, clawL = turn(claw, 0, 0), clawR = turn(claw * 0.8, 0, 0) })
end
local function crawl(b: Beast, t: number, dt: number, fear: number, quick: number): (CFrame, number)
	local a = b.a
	b.run += dt * quick * (1 - fear) / math.max(a.reach, 1)
	local s = sin(b.run + a.n)
	local ahead = cos(b.run + a.n) >= 0
	b.at += ((if ahead then 0 else pi) - b.at) * math.min(dt * 4, 1)
	return move(a.x - sin(a.yaw) * s * a.reach, 0, a.z - cos(a.yaw) * s * a.reach) * turn(0, a.yaw + b.at, 0), b.run
end
function MOVES.snail(b, t, dt, _, fear)
	local at = crawl(b, t, dt, fear, 0.5)
	place(b.bodies[1], at, { head = move(0, -0.25 * fear, 0.75 * fear) * turn(0, sin(t * 0.8) * 0.3 * (1 - fear), 0), shell = move(0, -0.2 * fear, 0) * turn(0, 0, sin(t * 2) * 0.04) })
end
function MOVES.beetle(b, t, dt, _, fear)
	local at, run = crawl(b, t, dt, fear * 0.98, 2.2)
	local la, lb = turn(0, sin(run * 14) * 0.4, 0), turn(0, -sin(run * 14) * 0.4, 0)
	place(b.bodies[1], at * (if fear > 0.1 then move(0, 0.55 * fear, 0) * turn(0, 0, pi * fear) else CFrame.identity), { legA = la, legB = lb }) -- притворился: лапками вверх
end
function MOVES.ladybird(b, t, dt, _, fear)
	local at = crawl(b, t, dt, 0, 0.9)
	local up = fear * fear
	local flap = if fear > 0.05 then 0.9 + sin(t * 40) * 0.35 else 0
	place(b.bodies[1], at * move(sin(t * 3) * up, up * 4.5, 0), { wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap) })
end
function MOVES.bat(b, t, dt, _, fear)
	local want = if dark > 0.35 or id == "mine" then 1 else 0
	b.grow += math.clamp(want - b.grow, -dt, dt)
	if b.grow <= 0 and b.look == 1 then
		return -- днём спит, место уже убрано
	end
	b.look = if b.grow <= 0 then 1 else 0
	local a = b.a
	local s = t * 1.1 + a.n * 2
	local r = 4.5 + fear * 3
	local flap = sin(t * 15 + a.n) * 0.9
	place(b.bodies[1], move(a.x + cos(s) * r, a.y + sin(s * 2.3) * 0.9 + fear * 2, a.z + sin(s * 2) * r * 0.55) * turn(0, -s - pi, 0), { wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap) }, math.max(b.grow, 0.01))
end
function MOVES.deer(b, t, _, car, fear)
	local a = b.a
	local graze = math.clamp(sin(t * 0.35 + a.n * 2) * 2, 0, 1) * (1 - fear) -- щиплет траву, услышал машину: поднял голову
	local yaw = a.yaw
	place(b.bodies[1], move(a.x, a.y, a.z) * turn(0, yaw, 0), { head = turn(-graze * 1.5, fear * math.clamp(((math.atan2(-(car.X - a.x), -(car.Z - a.z)) - yaw + pi) % (2 * pi) - pi) * 0.6, -1, 1), 0) })
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.clamp(dt, 0.001, 0.1)
	clock += dt
	ticks += 1
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		task.spawn(build)
	end
	local eye = workspace.CurrentCamera.CFrame
	local at = eye.Position
	if eye.LookVector.Y < -0.1 then
		at += eye.LookVector * (at.Y / -eye.LookVector.Y)
	end
	check -= dt
	local slow = check <= 0
	if slow then
		check = 0.35
		driver = nil
		local echoes = 0
		for _, child in world:GetChildren() do
			if child.Name == "Robot" and child:IsA("BasePart") then
				if child:GetAttribute("Echo") then
					echoes += 1
				elseif not child:GetAttribute("UserId") then
					driver = child
				end
			end
		end
		dark = Daylight.dark(id, echoes / math.max(#Level.routes - 1, 1))
	end
	local car = V(1e4, 0, 1e4)
	if driver and driver.Parent then
		car = driver.Position
		speed += (math.min((car - lastAt).Magnitude / dt, 60) - speed) * math.min(dt * 8, 1)
		lastAt = car
		car = V(car.X, 0, car.Z)
	end
	for n, b in beasts do
		local a = b.a
		local near = math.abs(a.x - at.X) < NEAR and math.abs(a.z - at.Z) < NEAR and not (weak and n % 2 == 0) -- слабый телефон: зверей вдвое меньше
		for _, body in b.bodies do
			local parent = if near then folder else nil
			if body.model.Parent ~= parent then
				body.model.Parent = parent
			end
		end
		if near then
			local far = math.sqrt((car.X - a.x) ^ 2 + (car.Z - a.z) ^ 2)
			MOVES[a.kind](b, clock, dt, car, Wild.scare(b.mood, a.kind, far, speed, dt))
		end
	end
end)
