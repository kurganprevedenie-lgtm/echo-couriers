-- Живая вода и лава (klarik9107): волны у берега, круги от дождя, рыбы, уточки, отблеск машины, трещины на льду, корочка на лаве,
-- пена у ледокола, радужная пыль у водопада. Где вода, решает src/shared/Waters.luau. Ничего твёрдого, езду не меняет.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Waters = require(Shared:WaitForChild("Waters"))
local Ocean = require(Shared:WaitForChild("Ocean"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Flora = require(Shared:WaitForChild("Flora"))
local Ducks = require(Shared:WaitForChild("Ducks"))
local Forge = require(script.Parent:WaitForChild("MeshForge"))
local Beasts = require(script.Parent:WaitForChild("Beasts"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, min = math.sin, math.cos, math.pi, math.min
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local NEAR = 75
local RINGS, WAVES, CRUSTS, CRACKS, FOAM = 14, 18, 14, 14, 12

local folder = Instance.new("Folder")
folder.Name = "WaterView"
local id = ""
local bodies: { Waters.Body } = {}
local close: { Waters.Body } = {}
local clock, check, seed, nextFish, nextDrop = 0, 0, 0, 1, 0
local driver: BasePart? = nil
local last, cracked = Vector3.zero, Vector3.zero
local pace, weak = Pace.new(), false

type Ring = { part: BasePart, age: number, long: number, wide: number }
local rings: { Ring } = {}
local ringAt = 1
local waves: { Part } = {}
local glints: { Part } = {}
local crusts: { Part } = {}
local bubble: { part: Part, age: number }? = nil
local cracks: { { parts: { Part }, age: number } } = {}
local crackAt = 1
local foam: { { part: Part, age: number, at: Vector3 } } = {}
local foamAt, foamWait, shipX = 1, 0, 0
local swimmers: { { body: PetModel.Body, home: Waters.Body, n: number, x: number, z: number, yaw: number, duck: Ducks.Duck?, size: number, wake: BasePart?, drip: number } } = {}
local fish: { body: PetModel.Body, age: number, x: number, z: number, y: number, yaw: number }? = nil

local function part(egg: boolean, size: Vector3, color: Color3, alpha: number, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.Parent = folder
	return p
end
local function creature(name: string, scale: number, build: (k: any) -> ()): PetModel.Body
	local body = PetModel.make(name, build, scale)
	body.pivots = { tail = V(-1.2, 0, 0), sway = V(0, 0, 0) }
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	return body
end

-- Кольцо ряби: гребень посередине, края сходят на нет. Сетка одна на всю игру.
local function rippleMesh(): any
	local m = Flora.mesh()
	local n = 28
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		for q, r in { 0.41, 0.46, 0.5 } do
			Flora.put(m, cos(a) * r, if q == 2 then 0.02 else 0, sin(a) * r, 0, 1, 0, 1, 1, 1)
		end
	end
	for i = 0, n - 1 do
		local a, b = i * 3, (i + 1) % n * 3
		for q = 1, 2 do
			Flora.tri(m, a + q, b + q, a + q + 1)
			Flora.tri(m, b + q, b + q + 1, a + q + 1)
		end
	end
	return m
end
-- След за уткой: две расходящиеся волны, утка в начале, след уходит в -X.
local function wakeMesh(): any
	local m = Flora.mesh()
	for s = -1, 1, 2 do
		local before = nil
		for i = 0, 9 do
			local t = i / 9
			local x, z = 0.5 - t * 3, s * (0.25 + t * 1.15 + sin(t * 9) * 0.03)
			local w = 0.16 * sin(min(t * 1.2 + 0.1, 1) * pi) + 0.01
			local a = Flora.put(m, x, 0, z - w, 0, 1, 0, 1, 1, 1)
			Flora.put(m, x, 0.02, z + w, 0, 1, 0, 1, 1, 1)
			if before then
				Flora.tri(m, before, before + 1, a)
				Flora.tri(m, before + 1, a + 1, a)
			end
			before = a
		end
	end
	return m
end
local function film(key: string, make: any): BasePart?
	if not Config.Nature or Forge.off then
		return nil
	end
	local p = Forge.take(key, make, function(q)
		q.Name, q.DoubleSided, q.CastShadow, q.Material, q.Color, q.Transparency = key, true, false, SMOOTH, rgb(232, 246, 252), 1
	end, true)
	if p then
		p.Parent = folder
	end
	return p
end

-- Круг на воде: растёт и тает.
local function ring(x: number, y: number, z: number, wide: number, long: number)
	local r = rings[ringAt]
	if not r then
		r = { part = film("ripple", rippleMesh) or part(true, V(1, 0.05, 1), rgb(226, 244, 255), 1, NEON), age = 0, long = 1, wide = 1 }
		rings[ringAt] = r
	end
	ringAt = ringAt % RINGS + 1
	r.age, r.long, r.wide = 0, long, wide
	r.part.CFrame = move(x, y + 0.03 + ringAt * 0.002, z)
end

-- Высота воды: если волны настоящие (OceanView.client.luau), уточки и круги поднимаются вместе с ними.
local function level(b: Waters.Body, x: number, z: number): number
	return if b.kind == "water" and world:GetAttribute("Waves") == true then Ocean.level(id, b, x, z, os.clock()) else b.y
end

local function duck(k) -- плывёт в +X
	k.g("sway")
	k.egg(0, 0.5, 0, 2.4, 1.3, 1.5, rgb(255, 214, 90))
	k.egg(0.9, 1.5, 0, 1.1, 1.1, 1.1, rgb(255, 222, 110))
	k.egg(1.6, 1.35, 0, 0.7, 0.24, 0.5, rgb(255, 140, 60))
	k.box(-1.2, 0.9, 0, 0.7, 0.5, 0.5, rgb(255, 200, 70), turn(0, 0, 0.6))
	k.both(function(s) k.egg(1.2, 1.7, s * 0.42, 0.2, 0.26, 0.14, rgb(42, 46, 70)) k.egg(-0.1, 0.7, s * 0.7, 1.3, 0.8, 0.3, rgb(250, 196, 70)) end)
end
local function paper(k) -- бумажный кораблик
	k.g("sway")
	k.wedge(1.1, 0.5, 0, 1.2, 0.9, 1.3, rgb(250, 251, 255), turn(0, -pi / 2, 0))
	k.wedge(-1.1, 0.5, 0, 1.2, 0.9, 1.3, rgb(250, 251, 255), turn(0, pi / 2, 0))
	k.box(0, 0.4, 0, 2, 0.7, 1.2, rgb(236, 242, 255))
	k.box(0, 1.3, 0, 1.3, 1.3, 0.14, rgb(120, 190, 250), turn(0, 0, pi / 4))
	k.up(0, 2.3, 0, 0.8, 0.12, rgb(154, 106, 68))
	k.box(0.4, 2.5, 0, 0.7, 0.4, 0.08, rgb(232, 88, 80))
end
local function jumper(k)
	local c = if id == "iceport" then rgb(150, 200, 235) elseif id == "mine" then rgb(190, 130, 255) else rgb(255, 160, 90)
	k.egg(0, 0, 0, 2.2, 1.1, 0.7, c)
	k.egg(0.1, -0.2, 0, 1.7, 0.7, 0.72, c:Lerp(rgb(255, 255, 255), 0.6))
	k.egg(0, 0.55, 0, 0.9, 0.5, 0.16, c)
	k.both(function(s) k.egg(0.7, 0.12, s * 0.32, 0.26, 0.3, 0.12, rgb(42, 46, 70)) end)
	k.g("tail") k.box(-1.35, 0, 0, 0.8, 1, 0.16, c, turn(0, 0, 0.78))
end

local function wipe()
	folder:ClearAllChildren()
	for _, list in { rings, waves, glints, crusts, cracks, foam, swimmers, close } :: { any } do
		table.clear(list)
	end
	ringAt, crackAt, foamAt, foamWait, check = 1, 1, 1, 0, 0
	bubble, fish = nil, nil
end

local function build()
	wipe()
	id = Level.id
	bodies = Waters.of(id)
	if #bodies > 0 then
		for n, kind in Waters.swim[id] or {} do
			local home = bodies[(n * 7) % #bodies + 1]
			if home.w < 8 or (home.d < 8 and id ~= "village") then
				continue
			end
			local body = creature("Swimmer", if id == "garden" then 0.8 else 1.1, if kind == "duck" then duck else paper)
			body.model.Parent = folder
			local size = if id == "garden" then 0.8 else 1.1
			local bird = if kind == "duck" then Ducks.new(n, home) else nil
			table.insert(swimmers, { body = body, home = home, n = n, x = home.x, z = home.z, yaw = 0, duck = bird, size = size, drip = 0 })
			if bird then
				Beasts.dress(body, "duck", (n - 1) % 2 + 1)
				for k = 1, if n % 2 == 0 and not weak then 3 else 0 do -- утята за мамой
					local baby = creature("Swimmer", size * 0.45, duck)
					baby.model.Parent = folder
					Beasts.dress(baby, "duck", 3)
					table.insert(swimmers, { body = baby, home = home, n = n * 10 + k, x = home.x, z = home.z, yaw = 0, duck = Ducks.new(n * 10 + k, home, bird, (0.9 + k * 1.05) * size), size = size * 0.45, drip = 0 })
				end
			end
		end
	end
	if id == "aul" then -- радужная пыль у верхнего водопада
		for band = 0, 2 do
			for j = 0, 6 do
				local a = (j + 0.5) / 7 * pi
				local r = 6.4 + band * 0.7
				local p = part(false, V(0.7, r * pi / 7 * 1.05, 0.16), ({ rgb(150, 170, 255), rgb(150, 240, 170), rgb(255, 170, 140) })[band + 1], 0.7, NEON)
				p.CFrame = move(sin(-85 * 0.085) * 8 + cos(a) * r, -10.6 + sin(a) * r, -82.5) * turn(0, 0, a)
			end
		end
	end
end

local function scan()
	driver = nil
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") and not child:GetAttribute("Echo") and not child:GetAttribute("UserId") then
			driver = child
		end
	end
end

-- Волны бегут к ближайшим берегам. Стоят рядом с камерой, поэтому хватает горстки полос.
local function shore(at: Vector3)
	local sea = Waters.sea[id]
	if not sea then
		return
	end
	local edge = Level.size / 2 + sea.shore
	local sides = {}
	if edge - math.abs(at.X) < NEAR then table.insert(sides, { math.sign(at.X), 0 }) end
	if edge - math.abs(at.Z) < NEAR then table.insert(sides, { 0, math.sign(at.Z) }) end
	local count = if weak then 8 else WAVES
	for i = 1, count do
		local side = sides[i % math.max(#sides, 1) + 1]
		local p = waves[i]
		if side and not p then
			p = part(true, V(11, 0.1, 1.1), rgb(235, 250, 255), 1, NEON)
			waves[i] = p
		end
		if not p then
			continue
		end
		if not side then
			p.Transparency = 1
			continue
		end
		local alongX = side[1] == 0
		local slot = math.floor((if alongX then at.X else at.Z) / 13) + (i // math.max(#sides, 1)) - count // (2 * #sides)
		local out, see = Waters.wave(slot, clock)
		local a = math.clamp(slot * 13 + sin(slot * 2.4) * 3, -edge, edge)
		local far = edge + out
		local x, z = if alongX then a else side[1] * far, if alongX then side[2] * far else a
		local y = if world:GetAttribute("Waves") == true then math.max(sea.y, Ocean.seaLevel(id, Level.size / 2, x, z, os.clock()) + 0.05) else sea.y
		p.CFrame = move(x, y, z) * turn(0, if alongX then 0 else pi / 2, 0)
		p.Transparency = 1 - see * 0.55
	end
end

local function step(dt: number, at: Vector3)
	-- Круги тают.
	for _, r in rings do
		if r.age < r.long then
			r.age += dt
			local k = math.min(r.age / r.long, 1)
			r.part.Size = V(r.wide * (0.2 + k * 0.8), 0.05, r.wide * (0.2 + k * 0.8))
			r.part.Transparency = 0.5 + k * 0.5 + math.max(0.12 - k, 0) * 4
		end
	end
	shore(at)
	local water, lava = {}, {}
	for _, b in close do
		table.insert(if b.kind == "lava" then lava else water, b)
	end
	-- Дождь рисует круги на реке и прудах.
	if world:GetAttribute("Rain") == true and #water > 0 then
		nextDrop -= dt
		if nextDrop <= 0 then
			nextDrop = if weak then 0.4 else 0.12
			seed += 1
			local b = water[seed % #water + 1]
			local x, z = Waters.point(b, seed)
			ring(x, level(b, x, z), z, 1.8, 0.7)
		end
	end
	-- Рыба выпрыгивает и оставляет круги.
	local f = fish
	if f then
		local was = f.age
		f.age += dt / 0.9
		local up, go, nose = Waters.leap(math.min(f.age, 1))
		PetModel.place(f.body, move(f.x, f.y + up, f.z) * turn(0, f.yaw, 0) * move(go, 0, 0) * turn(0, 0, nose), { tail = turn(0, sin(clock * 24) * 0.5, 0) })
		if was == 0 or f.age >= 1 then
			local place = CFrame.new(f.x, 0, f.z) * turn(0, f.yaw, 0) * V(go, 0, 0)
			ring(place.X, f.y, place.Z, 4.4, 1.1)
		end
		if f.age >= 1 then
			f.body.model:Destroy();
			(f.body :: any).gone = true
			fish = nil
		end
	elseif #water > 0 and id ~= "aul" then
		nextFish -= dt
		if nextFish <= 0 then
			nextFish = Waters.REST * (if weak then 2 else 1)
			seed += 1
			local b = water[seed % #water + 1]
			local x, z = Waters.point(b, seed)
			local body = creature("Fish", if id == "garden" then 0.7 else 1, jumper)
			Beasts.dress(body, "fish", if id == "iceport" then 2 elseif id == "mine" then 3 else 1)
			body.model.Parent = folder
			fish = { body = body, age = 0, x = x, z = z, y = level(b, x, z), yaw = if b.w > b.d or id == "village" then seed % 2 * pi else pi / 2 + seed % 2 * pi }
		end
	end
	-- Уточки и кораблики медленно кружат и качаются.
	for _, s in swimmers do
		local b = s.home
		local d = s.duck
		if math.abs(b.x - at.X) > NEAR + b.w / 2 or math.abs(b.z - at.Z) > NEAR + b.d / 2 then
			continue
		end
		if d then
			local car = if driver and driver.Parent then driver.Position else nil
			local fear = if car then math.clamp(1 - ((car - V(d.x, car.Y, d.z)).Magnitude - 7) / 8, 0, 1) else 0
			Ducks.step(d, b, dt, fear)
			local p = Ducks.pose(d)
			local y = level(b, d.x, d.z)
			local flap = p.wing
			local shut = if p.blink then CFrame.identity else move(-0.02, -0.02, 0)
			local head = turn(0, p.headYaw, 0) * turn(p.headRoll, 0, p.headPitch)
			local real = (s.body :: any).real
			PetModel.place(s.body, move(d.x, y + (if real then -0.3 else -0.15) * s.size + p.bob * s.size, d.z) * turn(0, d.yaw, 0) * turn(p.roll, 0, p.pitch), {
				sway = CFrame.identity, head = head, tail = turn(0, p.tail, 0), legA = turn(0, 0, p.legA), legB = turn(0, 0, p.legB),
				lidL = head * shut * (if p.blink then CFrame.identity else move(0, 0, 0.05)), lidR = head * shut * (if p.blink then CFrame.identity else move(0, 0, -0.05)),
				wingL = turn(flap * 1.25, 0, 0) * turn(0, flap * 0.3, 0), wingR = turn(-flap * 1.25, 0, 0) * turn(0, -flap * 0.3, 0),
			})
			-- Рябь: чем быстрее плывёт, тем чаще круги. За хвостом расходится след.
			s.drip -= dt * (0.35 + p.ripple)
			if s.drip <= 0 then
				s.drip = if s.size < 0.6 then 2.6 else 1.5
				ring(d.x, y, d.z, (if p.ripple > 1.55 then 4.6 else 3.2) * s.size, 1.5)
			end
			if not s.wake and real then
				s.wake = film("wake", wakeMesh)
			end
			local w = s.wake
			if w then
				w.Size = V(3.02 * (0.5 + min(d.speed, 2) * 0.35), 0.03, 2.84 * 0.8) * s.size
				w.CFrame = move(d.x, y + 0.035, d.z) * turn(0, d.yaw, 0) * move(-w.Size.X * 0.34, 0, 0)
				w.Transparency = 1 - math.clamp(d.speed * 0.3, 0, 0.42)
			end
			continue
		end
		local a = clock * 0.22 + s.n * 2.3
		local wide, deep = math.min(b.w * 0.32, 9), math.min(math.max(b.d * 0.3, if id == "village" then 1.2 else 0), 9)
		local x, z = b.x + cos(a) * wide, b.z + sin(a) * deep
		local yaw = math.atan2(-cos(a) * deep, -sin(a) * wide)
		PetModel.place(s.body, move(x, level(b, x, z) - 0.15 + sin(clock * 2 + s.n) * 0.1, z) * turn(0, yaw, 0), { sway = turn(sin(clock * 1.7 + s.n) * 0.08, 0, sin(clock * 2 + s.n) * 0.06) })
	end
	-- По лаве плывёт корочка, иногда вздувается пузырь.
	if #lava > 0 then
		for n = 1, if weak then 6 else CRUSTS do
			local p = crusts[n]
			if not p then
				p = part(true, V(3, 0.24, 2.2), if n % 3 == 0 then rgb(255, 196, 80) else rgb(74, 58, 66), 0, if n % 3 == 0 then NEON else SMOOTH)
				crusts[n] = p
			end
			local x, z, size = Waters.drift(lava[n % #lava + 1], n, clock)
			p.Size = V(2 + n % 3, 0.24, 1.6 + n % 2) * math.max(size, 0.05)
			p.CFrame = move(x, 0.44, z) * turn(0, n + clock * 0.08, 0)
		end
		local b = bubble
		if not b then
			b = { part = part(true, V(1, 1, 1), rgb(255, 170, 60), 0, NEON), age = 9 }
			bubble = b
		end
		assert(b)
		b.age += dt
		if b.age > 2.6 then
			b.age = 0
			seed += 1
			local x, z = Waters.point(lava[seed % #lava + 1], seed)
			b.part.CFrame = move(x, 0.4, z)
		end
		local k = b.age / 1.4
		b.part.Size = Vector3.one * (if k < 1 then 0.4 + k * 2.4 else 0.05)
		b.part.Transparency = if k >= 1 then 1 elseif calm() then 0.35 else 0.1
		if k >= 1 and b.age - dt < 1.4 then
			ring(b.part.Position.X, 0.46, b.part.Position.Z, 4.5, 0.8)
		end
	end
	-- Пена за ледоколом.
	local wall = if id == "iceport" then Level.moving[1] else nil
	if wall and math.abs(wall.x - at.X) < NEAR + 20 and math.abs(at.Z) < NEAR then
		local speed = (wall.x - shipX) / math.max(dt, 1e-3)
		shipX = wall.x
		foamWait -= dt
		if math.abs(speed) > 1 and math.abs(speed) < 80 and foamWait <= 0 then
			foamWait = 0.09
			local fleck = foam[foamAt]
			if not fleck then
				fleck = { part = part(true, V(1, 0.2, 1), rgb(244, 250, 255), 1, SMOOTH), age = 0, at = Vector3.zero }
				foam[foamAt] = fleck
			end
			fleck.age = 0
			fleck.part.CFrame = move(wall.x + math.sign(speed) * 13, 0.3, (foamAt % 2 * 2 - 1) * (4 + foamAt % 3))
			foamAt = foamAt % FOAM + 1
		end
	end
	for _, fleck in foam do
		if fleck.age < 1.4 then
			fleck.age += dt
			local k = math.min(fleck.age / 1.4, 1)
			fleck.part.Size = V(1.4 + k * 2.6, 0.2, 1.2 + k * 2)
			fleck.part.Transparency = 0.15 + k * 0.85
		end
	end
	-- Трещины на льду тают через четыре секунды.
	for _, c in cracks do
		if c.age < 4 then
			c.age += dt
			local see = if c.age < 2 then 0.25 else 0.25 + (c.age - 2) / 2 * 0.75
			for _, p in c.parts do
				p.Transparency = math.min(see, 1)
			end
		end
	end
	local car = if driver and driver.Parent then driver.Position else nil
	if not car then
		return
	end
	local speed = (car - last).Magnitude / math.max(dt, 1e-3)
	last = car
	-- Едешь по льду: под колёсами узор из трещинок.
	if car.Y < 4 and speed > 8 and speed < 90 and (car - cracked).Magnitude > (if weak then 9 else 5) and Level.terrainAt(car.X, car.Z) == "ice" then
		cracked = car
		local c = cracks[crackAt]
		if not c then
			c = { parts = {}, age = 9 }
			for j = 1, 5 do
				c.parts[j] = part(false, V(0.14, 0.05, 1.5 + j * 5 % 3 * 0.7), rgb(240, 250, 255), 1, NEON)
			end
			cracks[crackAt] = c
		end
		c.age = 0
		for j, p in c.parts do
			p.CFrame = move(car.X, 0.27 + crackAt * 0.001, car.Z) * turn(0, j * 1.256 + crackAt * 1.7, 0) * move(0, 0, -p.Size.Z * 0.55)
		end
		crackAt = crackAt % CRACKS + 1
	end
	-- Машина едет над водой или рядом: на волнах дрожит её отблеск.
	local best: Waters.Body?, gap = nil, 9
	for _, b in water do
		local dx = math.max(math.abs(car.X - b.x) - b.w / 2, 0)
		local dz = math.max(math.abs(car.Z - b.z) - b.d / 2, 0)
		if dx + dz < gap then
			best, gap = b, dx + dz
		end
	end
	for j = 1, 3 do
		local p = glints[j]
		if best and not p then
			p = part(true, V(3, 0.06, 0.5), if j == 2 then rgb(255, 176, 90) else rgb(255, 236, 180), 1, NEON)
			glints[j] = p
		end
		if best and p then
			local x = math.clamp(car.X + sin(clock * 3 + j * 2) * 0.5, best.x - best.w / 2 + 1.5, best.x + best.w / 2 - 1.5)
			local z = math.clamp(car.Z + (j - 2) * 1.1, best.z - best.d / 2 + 0.3, best.z + best.d / 2 - 0.3)
			p.Size = V(2.6 + sin(clock * 5 + j * 1.9) * 0.9, 0.06, 0.45)
			p.CFrame = move(x, level(best, x, z) + 0.05 + j * 0.004, z)
			p.Transparency = 0.45 + gap / 9 * 0.55
		elseif p then
			p.Transparency = 1
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	if id ~= Level.id then
		build()
	end
	if #bodies == 0 and not Waters.sea[id] then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	local eye = workspace.CurrentCamera.CFrame
	local at = eye.Position
	if eye.LookVector.Y < -0.1 then
		at += eye.LookVector * (at.Y / -eye.LookVector.Y)
	end
	if math.abs(at.X) > 300 or math.abs(at.Z) > 300 then
		return -- сцена с персонажем
	end
	check -= dt
	if check <= 0 then
		check = 0.4
		scan()
		close = Waters.near(bodies, at.X, at.Z, NEAR)
	end
	step(dt, at)
end)
