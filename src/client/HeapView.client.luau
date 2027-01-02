-- Кучки у обочин (klarik9107): разлетаются от машины и от эхо, лежат и сами собираются обратно. В одной на карте кто-то прячется.
-- Числа src/shared/Heaps.luau, модели HeapModels.luau. Не твёрдые, на езду и запись не влияют.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Decor = require(Shared:WaitForChild("Decor"))
local Heaps = require(Shared:WaitForChild("Heaps"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Wind = require(Shared:WaitForChild("Wind"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local Copies = require(script.Parent:WaitForChild("Copies"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local HeapModels = require(script.Parent:WaitForChild("HeapModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn = CFrame.new, CFrame.Angles
local FAR = 95

-- Каждый кусочек и горка под ними двигаются отдельно. Точка поворота у всех в середине кучки.
local PIVOTS: { [string]: Vector3 } = { mound = Vector3.zero }
for i = 1, Heaps.PIECES do
	PIVOTS["p" .. i] = Vector3.zero
end
local builds: { [string]: (any) -> () } = {}
for id, look in HeapModels do
	builds[id] = function(k)
		k.g("mound")
		k.egg(0, 0.2, 0, 2.7, 1.3, 2.7, look.mound)
		for i = 1, Heaps.PIECES do
			k.g("p" .. i)
			look.bit(k, i)
		end
	end
end

local folder = Instance.new("Folder")
folder.Name = "Heaps"
-- age: секунд после толчка, back: секунд с начала сборки. Обоих нет: кучка целая. whole и still: целая или лежачая уже нарисована, двигать нечего.
type Heap = { body: PetModel.Body, at: CFrame, x: number, z: number, n: number, near: boolean, age: number?, back: number?, throw: Heaps.Throw, whole: boolean, still: boolean }
type Racer = { root: BasePart, last: Vector3, vx: number, vz: number, speed: number }
local heaps: { Heap } = {}
local racers: { Racer } = {}
local guest: { body: PetModel.Body, home: Heap }? = nil
local id, run, clock, look, ticks = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false

local function pose(h: Heap, stir: number)
	local kind = Heaps.maps[id]
	local groups = {}
	for i = 1, Heaps.PIECES do
		local x, y, z, yaw = Heaps.rest(h.n, i)
		local roll = 0
		if h.age then
			local fx, fy, fz, fyaw, froll = Heaps.fly(kind, h.n, i, h.age, h.throw)
			local home, hop = 0, 0
			if h.back then
				home, hop = Heaps.back(i, h.back)
			end
			x, y, z = fx + (x - fx) * home, fy + (y - fy) * home + hop, fz + (z - fz) * home
			yaw, roll = fyaw + (yaw - fyaw) * home, froll
		else
			y += Heaps.stir(i, clock, stir)
		end
		groups["p" .. i] = move(x, y, z) * turn(0, -yaw, 0) * turn(roll, 0, 0)
	end
	-- Горка под кусочками прячется, пока кучка раскидана.
	local flat = 0
	if h.age then
		flat = math.clamp(h.age / 0.25, 0, 1) * (1 - math.clamp((h.back or 0) / Heaps.BACK, 0, 1))
	end
	groups.mound = move(0, -1.1 * flat, 0)
	PetModel.place(h.body, h.at, groups)
end

local function build()
	for _, h in heaps do
		h.body.model:Destroy()
	end
	table.clear(heaps)
	if guest then
		guest.body.model:Destroy()
		guest = nil
	end
	run += 1
	local mine = run
	id = Level.id
	while not Decor.known[id] do -- места мелочей считает DecorView
		task.wait(0.2)
		if mine ~= run or Level.id ~= id then
			return
		end
	end
	local spots = Heaps.spots(Decor.known[id])
	local secret = Heaps.secret(id, #spots)
	for _, s in spots do
		local body = Copies.new("Heap", builds[id], 1)
		body.pivots = PIVOTS
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		local heap: Heap = {
			body = body, at = move(s.x, 0, s.z), x = s.x, z = s.z, n = s.n, near = false, age = nil, back = nil,
			throw = { dx = 1, dz = 0, force = 1, wet = false, calm = false }, whole = true, still = false,
		}
		pose(heap, 0)
		table.insert(heaps, heap)
		if s.n == secret then
			local who = Copies.new("HeapGuest", HeapModels[id].guest, 1.25)
			for _, piece in who.pieces do
				piece.part.CastShadow = false
			end
			guest = { body = who, home = heap }
		end
		task.wait()
		if mine ~= run or Level.id ~= id then
			return
		end
	end
end

local function search(at: Vector3, reach: number)
	local seen = {}
	for _, r in racers do
		seen[r.root] = r
	end
	table.clear(racers)
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			table.insert(racers, seen[c] or { root = c, last = c.Position, vx = 0, vz = 0, speed = 0 })
		end
	end
	for _, h in heaps do
		h.near = math.abs(h.x - at.X) < reach and math.abs(h.z - at.Z) < reach and not (weak and h.n % 2 == 0)
		local parent = if h.near then folder else nil
		if h.body.model.Parent ~= parent then
			h.body.model.Parent = parent
			h.whole, h.still = false, false -- пока её не было видно, она могла разлететься или собраться
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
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
	if math.abs(at.X) > 400 or math.abs(at.Z) > 400 then
		return -- сцена с персонажем
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search(at, FAR * math.clamp(eye.Position.Y / 52, 1, 3))
	end
	for _, r in racers do
		local p = r.root.Position
		local vx, vz = (p.X - r.last.X) / math.max(dt, 0.001), (p.Z - r.last.Z) / math.max(dt, 0.001)
		local speed = math.sqrt(vx * vx + vz * vz)
		if speed > 200 then -- машину переставили на старт, это не езда
			vx, vz, speed = 0, 0, 0
		end
		r.last, r.vx, r.vz, r.speed = p, vx, vz, speed / Config.Speed
	end
	for _, h in heaps do
		local close = 1e5
		for _, r in racers do
			local dx, dz = h.x - r.last.X, h.z - r.last.Z
			if math.abs(dx) < Heaps.AWAY and math.abs(dz) < Heaps.AWAY then
				local gap = math.sqrt(dx * dx + dz * dz)
				close = math.min(close, gap)
				local force = if h.age then 0 else Heaps.hit(gap, r.speed)
				if force > 0 then
					local ax, az = Heaps.aim(dx, dz, r.vx, r.vz)
					h.throw = { dx = ax, dz = az, force = force * Heaps.room(h.x, h.z, ax, az), wet = world:GetAttribute("Fall") ~= nil, calm = calm() }
					h.age, h.back, h.whole, h.still = 0, nil, false, false
				end
			end
		end
		if h.age then
			h.age += dt
			if h.back then
				h.back += dt
				if h.back > Heaps.BACK then
					h.age, h.back = nil, nil
				end
			elseif h.age > Heaps.LIE and close > Heaps.AWAY then
				h.back = 0
			end
		end
		if not h.near then
			continue
		end
		-- Лежачие кусочки и целую кучку в штиль не трогаем совсем: телефону легче.
		if h.age and (h.back or not h.still) then
			if Eye.due(ticks + h.n, h.x, 1, h.z, 7) then
				pose(h, 0)
				h.still = h.age > 4
			end
		elseif not h.age then
			local wind = if weak or calm() then 0 else Wind.at(Wind.maps[id], h.x, h.z, clock, false)
			if wind > 0.45 or not h.whole then
				if Eye.due(ticks + h.n, h.x, 1, h.z, 3, 2) then
					pose(h, wind)
					h.whole = wind <= 0.45 -- стихло: поставили ровно и больше не трогаем
				end
			end
		end
	end
	local g = guest
	if g then
		local up, yaw = nil, 0
		if g.home.age and not g.home.back then
			up, yaw = Heaps.peek(g.home.age)
		end
		local parent = if up and g.home.near then folder else nil
		if g.body.model.Parent ~= parent then
			g.body.model.Parent = parent
		end
		if up and parent then
			PetModel.place(g.body, g.home.at * move(0, up, 0) * turn(0, yaw, 0), {})
		end
	end
end)
