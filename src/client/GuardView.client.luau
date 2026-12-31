-- Регулировщики на перекрёстках (klarik9107): к перекрёстку едет эхо, и флажок поднят. Своей машине отдают честь, от её аварии
-- хватаются за голову, после доставки прыгают волной по всей карте. Числа src/shared/Guards.luau, модели GuardModels.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Decor = require(Shared:WaitForChild("Decor"))
local Guards = require(Shared:WaitForChild("Guards"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local Copies = require(script.Parent:WaitForChild("Copies"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local GuardModels = require(script.Parent:WaitForChild("GuardModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local NEON, PLAIN = Enum.Material.Neon, Enum.Material.SmoothPlastic
local FAR, SCALE = 95, 1.35

local folder = Instance.new("Folder")
folder.Name = "Guards"
type Guard = { post: Guards.Post, body: PetModel.Body, near: boolean, yaw: number, up: number, hello: number, ouch: number, busy: boolean }
type Racer = { root: BasePart, last: Vector3, vx: number, vz: number, echo: boolean }
local guards: { Guard } = {}
local racers: { Racer } = {}
local id, run, clock, look, ticks, dark = "", 0, 0, 0, 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local links: { RBXScriptConnection } = {}
local joy = { x = 0, z = 0, at = -10 }
local crash = { x = 0, z = 0, at = -10 }

local function shine(g: Guard)
	for _, piece in g.body.pieces do
		if piece.group == "flag" then
			piece.part.Material = if dark > 0.4 then NEON else PLAIN
		end
	end
end

local function pose(g: Guard, soft: boolean)
	local post = g.post
	local c = clock + post.n * 1.9
	local jump = Guards.joy(math.sqrt((post.x - joy.x) ^ 2 + (post.z - joy.z) ^ 2), clock - joy.at) * (if soft then 0.4 else 1)
	local wag = sin(c * 9) * (if soft then 0.08 else 0.3) * g.up
	local wet = if world:GetAttribute("Fall") ~= nil and c % 7 < 0.6 and not soft then sin(c * 34) * 0.12 else 0 -- отряхивается от дождя и снега
	local high = math.max(g.hello, g.ouch)
	PetModel.place(g.body, move(post.x, 0, post.z) * turn(0, g.yaw, 0), {
		body = move(0, jump + sin(c * 2.2) * 0.03, 0) * turn(0, wet, sin(c * 1.3) * 0.04),
		flag = move(0, jump, 0) * turn(0, 0, -2.2 * (1 - math.max(g.up, jump)) + wag),
		hand = move(0, jump, 0) * turn(0.5 * high, 0, 2.4 * (1 - math.max(high, jump)) - 0.7 * high),
	})
end

local function build()
	for _, g in guards do
		g.body.model:Destroy()
	end
	table.clear(guards)
	run += 1
	local mine = run
	id = Level.id
	while not Decor.known[id] do -- места мелочей считает DecorView
		task.wait(0.2)
		if mine ~= run or Level.id ~= id then
			return
		end
	end
	for _, post in Guards.spots(Decor.known[id]) do
		local body = Copies.new("Guard", GuardModels.build[id], SCALE)
		body.pivots = GuardModels.pivots :: any
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		local g: Guard = { post = post, body = body, near = false, yaw = math.atan2(post.cx - post.x, post.cz - post.z), up = 0, hello = 0, ouch = 0, busy = false }
		pose(g, true)
		shine(g)
		table.insert(guards, g)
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
	local found: BasePart? = nil
	local count = 0
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			local echo = c:GetAttribute("Echo") ~= nil and c:GetAttribute("Echo") ~= false
			table.insert(racers, seen[c] or { root = c, last = c.Position, vx = 0, vz = 0, echo = echo })
			if echo then
				count += 1
			else
				found = c
			end
		end
	end
	if found ~= me then
		for _, link in links do
			link:Disconnect()
		end
		table.clear(links)
		me = found
		if found then
			local root = found
			table.insert(links, root:GetAttributeChangedSignal("Empty"):Connect(function()
				if root:GetAttribute("Empty") then
					joy = { x = root.Position.X, z = root.Position.Z, at = clock }
				end
			end))
			table.insert(links, root:GetAttributeChangedSignal("Crashes"):Connect(function()
				if (root:GetAttribute("Crashes") or 0) :: number > 0 then
					crash = { x = root.Position.X, z = root.Position.Z, at = clock }
				end
			end))
		end
	end
	local was = dark
	dark = Daylight.dark(id, count / math.max(#Level.routes - 1, 1))
	for _, g in guards do
		if (was > 0.4) ~= (dark > 0.4) then
			shine(g)
		end
		g.near = math.abs(g.post.x - at.X) < reach and math.abs(g.post.z - at.Z) < reach and not (weak and g.post.n % 2 == 0)
		local parent = if g.near then folder else nil
		if g.body.model.Parent ~= parent then
			g.body.model.Parent = parent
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
	local mine: Vector3? = nil
	for _, r in racers do
		local p = r.root.Position
		local vx, vz = (p.X - r.last.X) / math.max(dt, 0.001), (p.Z - r.last.Z) / math.max(dt, 0.001)
		if vx * vx + vz * vz > 200 * 200 then -- переставили на старт
			vx, vz = 0, 0
		end
		-- Сглаживаем: положение эхо меняется толчками, а флажок дрожать не должен.
		r.vx += (vx - r.vx) * math.min(dt * 8, 1)
		r.vz += (vz - r.vz) * math.min(dt * 8, 1)
		r.last = p
		if not r.echo then
			mine = p
		end
	end
	local soft = calm()
	for _, g in guards do
		if not g.near then
			continue
		end
		local post = g.post
		local soon, tx, tz = math.huge, post.cx, post.cz
		for _, r in racers do
			if r.echo then
				local eta = Guards.eta(post.cx - r.last.X, post.cz - r.last.Z, r.vx, r.vz)
				if eta and eta < soon then
					soon, tx, tz = eta, r.last.X, r.last.Z
				end
			end
		end
		local danger = soon < Guards.SEE
		local gap = if mine then math.sqrt((mine.X - post.x) ^ 2 + (mine.Z - post.z) ^ 2) else 1e5
		if not danger then
			tx, tz = post.cx, post.cz
			if mine and gap < Guards.HELLO * 1.6 then
				tx, tz = mine.X, mine.Z
			end
		end
		local hurt = clock - crash.at < Guards.OUCH and (post.x - crash.x) ^ 2 + (post.z - crash.z) ^ 2 < 40 * 40
		g.up = Guards.flag(g.up, danger, dt)
		g.hello += ((if gap < Guards.HELLO and not danger then 1 else 0) - g.hello) * math.min(dt * 7, 1)
		g.ouch += ((if hurt then 1 else 0) - g.ouch) * math.min(dt * 9, 1)
		g.yaw = Guards.face(g.yaw, math.atan2(tx - post.x, tz - post.z), dt)
		g.busy = g.up > 0.01 or g.hello > 0.02 or g.ouch > 0.02 or clock - joy.at < 5
		if Eye.due(ticks + post.n, post.x, 2, post.z, 4, if g.busy then 1 else 3) then
			pose(g, soft)
		end
	end
end)
