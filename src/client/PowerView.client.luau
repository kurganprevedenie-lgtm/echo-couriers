-- Прокачка машины на вид (klarik9107): после доставок сверху прилетают неон, трубы с огнём, бампер, спойлер, плавники, турбины, крылья и золотые лучи.
-- На последней поездке железо золотое. Новая смена начинается с простой машины. Числа src/shared/CarPower.luau, модели PowerModels.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarPower = require(Shared:WaitForChild("CarPower"))
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
local PowerModels = require(script.Parent:WaitForChild("PowerModels"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local FLOOR = move(0, -1.5, 0)
local NEON = Enum.Material.Neon
local GOLD, WHITE = Color3.fromRGB(255, 204, 84), Color3.new(1, 1, 1)

local folder = Instance.new("Folder")
folder.Name = "CarPower"
type Upgrade = { body: PetModel.Body, name: string, side: string, age: number, landed: boolean }
local parts: { Upgrade } = {}
local colors: { Color3 } = {}
local id, clock, look, echoes, wait, gold = "", 0, 0, 0, 0, false
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local half, length = CarPower.HALF, CarPower.LENGTH
local last, speed, shake, crashes = Vector3.zero, 0, 0, 0
local first = true -- зашли посреди смены: ставим всё сразу, без прилёта

local function piece(name: string, shape: Enum.PartType, color: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Material, p.Color = name, shape, V(1, 1, 1), NEON, color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
local ring = piece("PowerRing", Enum.PartType.Cylinder, WHITE)
local flames: { Part } = {}
for i = 1, 4 do -- с каждой стороны рыжее пламя и белое сердце
	flames[i] = piece("PowerFire", Enum.PartType.Block, WHITE)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = flames[i]
end

local function clear()
	for _, u in parts do
		u.body.model:Destroy()
	end
	table.clear(parts)
	ring.Parent, gold, wait = nil, false, 0
	for _, f in flames do
		f.Parent = nil
	end
end

local function has(name: string): boolean
	for _, u in parts do
		if u.name == name and u.landed then
			return true
		end
	end
	return false
end

local function gild(u: Upgrade)
	if u.name == "wings" or u.name == "neon" then
		return -- крылья и неон остаются цветными, иначе всё сольётся
	end
	for i, p in u.body.pieces do
		p.part.Color = if p.part.Material == NEON then GOLD:Lerp(WHITE, 0.25) else GOLD:Lerp(WHITE, i % 3 * 0.18)
	end
end

local function add(whole: boolean)
	local info = CarPower.list[#parts + 1]
	local pivots: { [string]: Vector3 } = {}
	local body = PetModel.make("Power_" .. info.name, function(k)
		k.pivots = pivots
		PowerModels[info.name](k, colors, CarPower.wing[id])
	end, 1)
	body.pivots = pivots -- свои точки поворота, у питомцев они другие
	for _, p in body.pieces do
		p.part.CastShadow = false
	end
	local u = { body = body, name = info.name, side = info.side, age = if whole then CarPower.LONG else 0, landed = whole }
	if gold then
		gild(u)
	end
	table.insert(parts, u)
end

-- Ширина и длина того, на чём сейчас едет игрок: у дракона и ракеты кузов больше тележки.
local function measure(root: BasePart)
	local best: Model? = nil
	for _, c in world:GetChildren() do
		if c.Name == "SkinCar" and c:IsA("Model") then
			local one = c:FindFirstChildWhichIsA("BasePart")
			if one and (one.Position - root.Position).Magnitude < 7 then
				best = c
			end
		end
	end
	half, length = CarPower.HALF, CarPower.LENGTH
	if best then
		for _, p in best:GetChildren() do
			if p:IsA("BasePart") and p.Position.Y < root.Position.Y + 1.5 then
				local at = root.CFrame:PointToObjectSpace(p.Position)
				half, length = math.max(half, math.abs(at.X)), math.max(length, math.abs(at.Z))
			end
		end
	end
end

local function search()
	local found: BasePart? = nil
	local count = 0
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			if c:GetAttribute("Echo") then
				count += 1
			else
				found = c
			end
		end
	end
	if not found then
		me = nil
		return
	end
	if found ~= me then
		me, last = found, found.Position
		crashes = found:GetAttribute("Crashes") or 0
	end
	if count < echoes then
		clear() -- эхо стало меньше: новая смена
	end
	echoes = count
	measure(found)
	local want = CarPower.stage(echoes, #Level.routes, weak)
	if first and want > 0 then
		while #parts < want do
			add(true)
		end
	end
	first = false
	while #parts > want do
		(table.remove(parts) :: Upgrade).body.model:Destroy()
	end
	local final = echoes > 0 and echoes >= #Level.routes - 1
	if final and not gold then
		gold = true
		for _, u in parts do
			gild(u)
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			clear()
			folder.Parent, me, echoes, first = nil, nil, 0, true
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		clear()
		id, echoes, first = Level.id, 0, true
		for i, c in Streak.colors[id] do
			colors[i] = Color3.fromRGB(c[1], c[2], c[3])
		end
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local root = me
	if not root or not root.Parent then
		for _, u in parts do
			u.body.model.Parent = nil
		end
		for _, f in flames do
			f.Parent = nil
		end
		ring.Parent = nil
		return
	end
	wait -= dt
	if wait <= 0 and #parts < CarPower.stage(echoes, #Level.routes, weak) then
		add(false)
		wait = CarPower.LONG * 0.6 + CarPower.GAP
	end
	local soft = calm()
	local step = (root.Position - last).Magnitude
	last = root.Position
	if step < 6 then
		speed += (step / math.max(dt, 0.001) / Config.Speed - speed) * math.min(dt * 9, 1)
	end
	local hits = root:GetAttribute("Crashes") or 0
	if hits > crashes then
		shake = 0.6 -- от удара железо дребезжит
	end
	crashes = hits
	shake = math.max(shake - dt, 0)
	local rattle = if soft then 0 else shake * 0.25
	local base = root.CFrame * FLOOR * CarLook.stunt(root) * CarLook.tilt(root) * move(0, CarLook.lift(root), 0)
	local ground = root.CFrame * FLOOR
	local flap = CarPower.flap(speed, clock, soft)
	local groups = {
		wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap),
		spinL = turn(0, 0, clock * (6 + speed * 14)), spinR = turn(0, 0, -clock * (6 + speed * 14)),
		spin = turn(0, clock * (if soft then 0.3 else 0.9), 0),
	}
	ring.Parent = nil
	for i, u in parts do
		u.age += dt
		local y, yaw, size = CarPower.arrive(u.age, soft)
		if not u.landed and u.age >= CarPower.FALL then
			u.landed = true
			SoundFx.hopDown()
			SoundFx.pickup()
		end
		local wide, pale = CarPower.flash(u.age)
		if wide and not weak then
			ring.Size, ring.Transparency, ring.Color = V(0.08, wide, wide), if soft then math.max(pale, 0.6) else pale, colors[i % 5 + 1]
			ring.CFrame = ground * move(0, 0.42, 0) * turn(0, 0, math.pi / 2)
			ring.Parent = folder
		end
		local dx, dz = CarPower.shift(u.side, half, length)
		groups.wingL = move(-dx, 0, 0) * turn(0, 0, -flap)
		groups.wingR = move(dx, 0, 0) * turn(0, 0, flap)
		local jolt = move(math.sin(clock * 60 + i) * rattle, math.abs(math.sin(clock * 47 + i * 2)) * rattle, 0)
		local at = (if u.side == "low" then ground else base) * jolt * move(0, y, dz) * turn(0, yaw, 0)
		u.body.model.Parent = folder
		PetModel.place(u.body, at, groups, size)
	end
	local lit = has("pipes")
	local long = CarPower.fire(speed, clock, soft)
	local _, back = CarPower.shift("rear", half, length)
	for i, f in flames do
		f.Parent = if lit then folder else nil
		if lit then
			local s = if i <= 2 then -1 else 1
			local core = i % 2 == 0
			local l, w = long * (if core then 0.6 else 1), if core then 0.42 else 0.8
			f.Size = V(w, w, l)
			f.Color = if core then WHITE elseif gold then GOLD else colors[2]
			f.CFrame = base * move(s * 1.15, 1.05, 4.75 + back + l * 0.42)
		end
	end
end)
