-- Ветер гуляет по карте (klarik9107): вертушки и флажки отзываются на порывы, на дождь, на проехавшую машину и на эхо,
-- по карте пробегают светлые полоски ветра. Числа src/shared/Wind.luau, модели WindModels.luau. Не твёрдое, на езду не влияет.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Decor = require(Shared:WaitForChild("Decor"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Wind = require(Shared:WaitForChild("Wind"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local Copies = require(script.Parent:WaitForChild("Copies"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local WindModels = require(script.Parent:WaitForChild("WindModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local sin = math.sin
local FAR, SCALE = 95, 1.5

local folder = Instance.new("Folder")
folder.Name = "Wind"
type Toy = { body: PetModel.Body, kind: string, at: CFrame, x: number, z: number, n: number, near: boolean, push: number, speed: number, angle: number }
type Racer = { root: BasePart, last: Vector3, speed: number }
local toys: { Toy } = {}
local racers: { Racer } = {}
local id, run, clock, look, ticks = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false
local streaks: { { Part } } = {}
local gustAt, gustFor = Vector3.zero, -10 -- где и когда пролетают полоски

for n = 1, Wind.STREAKS do
	streaks[n] = {}
	for i = 1, Wind.BITS do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Material = "Gust", V(2.5, 0.12, 0.3), Enum.Material.Neon
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		streaks[n][i] = p
	end
end
local function hush()
	for _, line in streaks do
		for _, p in line do
			p.Parent = nil
		end
	end
end

local function build()
	for _, t in toys do
		t.body.model:Destroy()
	end
	table.clear(toys)
	hush()
	gustFor = -10
	run += 1
	local mine = run
	id = Level.id
	while not Decor.known[id] do -- места мелочей считает DecorView
		task.wait(0.2)
		if mine ~= run or Level.id ~= id then
			return
		end
	end
	local model, air = WindModels[id], Wind.maps[id]
	for _, s in Wind.spots(Decor.known[id]) do
		local body = Copies.new("WindToy", model.build, SCALE)
		body.pivots = model.pivots
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		-- Вертушки и подвески смотрят на камеру, флаги и стебли вытянуты по ветру.
		local yaw = if model.kind == "spin" then sin(s.n * 2.3) * 0.4 elseif model.kind == "hang" then sin(s.n * 1.7) * 0.5 else -air.angle
		local toy: Toy = { body = body, kind = model.kind, at = move(s.x, 0, s.z) * turn(0, yaw, 0), x = s.x, z = s.z, n = s.n, near = false, push = 0, speed = 0, angle = s.n }
		PetModel.place(body, toy.at, {})
		table.insert(toys, toy)
		if s.n % 2 == 0 then
			task.wait()
			if mine ~= run or Level.id ~= id then
				return
			end
		end
	end
end

-- Звенья цепочкой: каждое следующее держится за конец прошлого.
local function chain(body: PetModel.Body, names: { string }, bend: (number) -> CFrame): { [string]: CFrame }
	local groups, all = {}, CFrame.identity
	for i, name in names do
		local p = body.pivots[name]
		all = all * move(p) * bend(i) * move(-p)
		groups[name] = move(-p) * all * move(p)
	end
	return groups
end

local function pose(t: Toy, force: number, soft: boolean): { [string]: CFrame }
	local s, c = force, clock + t.n * 1.3
	if t.kind == "spin" then
		return { spin = turn(-0.55, 0, 0) * turn(0, 0, -t.angle) }
	elseif t.kind == "flag" then -- без ветра повисает, на ветру вытягивается и полощется
		local flap = (if soft then 0.16 else 0.3) * (0.35 + s)
		return chain(t.body, { "a", "b", "c" }, function(i)
			return turn(0, sin(c * (3 + s * 2) - i * 1.1) * flap, (if i == 1 then -1.05 else -0.12) * (1 - s) ^ 2)
		end)
	elseif t.kind == "sway" then
		return chain(t.body, { "a", "b" }, function(i)
			return turn(sin(c * 1.1 + i) * 0.05, 0, -(0.04 + s * 0.26) - sin(c * 1.9 - i * 0.8) * (0.05 + s * 0.06))
		end)
	elseif t.kind == "vane" then
		return { spin = turn(0, sin(c * 0.7) * 0.35 + sin(c * 2.6) * 0.22 * s, 0) }
	end
	local groups = {}
	for i, name in { "a", "b", "c" } do
		groups[name] = turn(sin(c * 1.7 + i * 1.4) * (0.04 + s * 0.2), sin(c * 0.8 + i) * 0.5, sin(c * 2.1 + i * 0.9) * (0.05 + s * 0.22) + s * 0.12)
	end
	return groups
end

local function search(at: Vector3, reach: number)
	local seen = {}
	for _, r in racers do
		seen[r.root] = r
	end
	table.clear(racers)
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			table.insert(racers, seen[c] or { root = c, last = c.Position, speed = 0 })
		end
	end
	for _, t in toys do
		t.near = math.abs(t.x - at.X) < reach and math.abs(t.z - at.Z) < reach and not (weak and t.n % 2 == 0)
		local parent = if t.near then folder else nil
		if t.body.model.Parent ~= parent then
			t.body.model.Parent = parent
		end
	end
end

-- Порыв дошёл до середины экрана: три полоски пролетают над дорогой.
local function gusts(air: Wind.Air, at: Vector3)
	local age = clock - gustFor
	if age > Wind.LIFE then
		if streaks[1][1].Parent then
			hush()
		end
		if not weak and Wind.phase(air, at.X, at.Z, clock) < 0.2 then
			gustAt, gustFor = at, clock
			local c = air.streak
			for _, line in streaks do
				for _, p in line do
					p.Color, p.Transparency, p.Parent = Color3.fromRGB(c[1], c[2], c[3]), 1, folder
				end
			end
		end
		return
	end
	local way = move(gustAt.X, 0, gustAt.Z) * turn(0, -air.angle, 0)
	local pale = if calm() then 0.18 else 0.42
	for n, line in streaks do
		for i, p in line do
			local a, side, up, see = Wind.streak(n, i - 1, age)
			local b, side2, up2 = Wind.streak(n, i - 1, age + 0.03)
			local from, to = V(a, up, side), V(b, up2, side2)
			if see > 0 and (to - from).Magnitude > 0.01 then
				p.CFrame = way * CFrame.lookAt(from, to) * turn(0, math.pi / 2, 0)
				p.Transparency = 1 - see * pale * air.power
			else
				p.Transparency = 1
			end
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
	local air = Wind.maps[id]
	local wet = world:GetAttribute("Fall") ~= nil
	local soft = calm()
	for _, r in racers do
		local p = r.root.Position
		local speed = (p - r.last).Magnitude / math.max(dt, 0.001)
		r.speed = if speed > 200 then 0 else r.speed + (speed - r.speed) * 0.3 -- скачок: машину переставили на старт
		r.last = p
	end
	gusts(air, at)
	for _, t in toys do
		if not t.near then
			continue
		end
		local wake = 0
		for _, r in racers do
			local p = r.last
			if math.abs(p.X - t.x) < Wind.WAKE and math.abs(p.Z - t.z) < Wind.WAKE then
				wake = math.max(wake, Wind.wake(math.sqrt((p.X - t.x) ^ 2 + (p.Z - t.z) ^ 2), r.speed, Config.Speed))
			end
		end
		t.push += math.clamp(wake - t.push, -0.8 * dt, 4 * dt) -- налетает плавно, иначе флажок дёргается
		local force = math.max(Wind.at(air, t.x, t.z, clock, wet), t.push)
		t.speed = Wind.spin(t.speed, force * (if soft then 0.5 else 1), dt)
		t.angle = (t.angle + t.speed * dt) % (math.pi * 2)
		if Eye.due(ticks + t.n, t.x, 2, t.z, 4, if t.push > 0.05 then 1 else 2) then
			PetModel.place(t.body, t.at, pose(t, force, soft))
		end
	end
end)
