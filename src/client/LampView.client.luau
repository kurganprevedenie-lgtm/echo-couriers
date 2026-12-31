-- Фонарики у дорог (klarik9107): вечером загораются перед машиной волной и медленно гаснут позади. Эхо зажигает их голубым,
-- у точки доставки они зелёные, после доставки по карте бежит светлая волна, от удара огни рядом притухают.
-- Числа src/shared/Lamps.luau, модели LampModels.luau. Настоящего света нет, только цвет: телефону легко.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Decor = require(Shared:WaitForChild("Decor"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local Lamps = require(Shared:WaitForChild("Lamps"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local SkyShade = require(Shared:WaitForChild("SkyShade"))
local Copies = require(script.Parent:WaitForChild("Copies"))
local LampModels = require(script.Parent:WaitForChild("LampModels"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local rgb, move, turn = Color3.fromRGB, CFrame.new, CFrame.Angles
local NEON, PLAIN = Enum.Material.Neon, Enum.Material.SmoothPlastic
local ECHO, GOAL, FAR = rgb(110, 190, 255), rgb(104, 240, 150), 95

local folder = Instance.new("Folder")
folder.Name = "Lamps"
type Pool = { wide: Part, core: Part }
type Lamp = { spot: Lamps.Spot, model: Model, glow: { BasePart }, light: number, shown: number, tint: Color3, near: boolean, pool: Pool? }
local lamps: { Lamp } = {}
local pools: { Pool } = {} -- свободные пятна света: широкий бледный круг и маленький поярче
local id, run, clock, look, dark = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local echoes: { BasePart } = {}
local goal: Vector3? = nil
local wave = { x = 0, z = 0, at = -10 }
local hit = { x = 0, z = 0, at = -10 }
local links: { RBXScriptConnection } = {}

local function disc(size: number): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Material = "LampPool", Enum.PartType.Cylinder, Vector3.new(0.06, size, size), NEON
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
for _ = 1, Lamps.POOLS do
	table.insert(pools, { wide = disc(10.5), core = disc(6) })
end
local function shine(pool: Pool, light: number, tint: Color3)
	pool.wide.Color, pool.core.Color = tint, tint
	pool.wide.Transparency, pool.core.Transparency = 1 - 0.09 * light, 1 - 0.12 * light
end

local function free(l: Lamp)
	if l.pool then
		l.pool.wide.Parent, l.pool.core.Parent = nil, nil
		table.insert(pools, l.pool)
		l.pool = nil
	end
end

local function build()
	for _, l in lamps do
		free(l)
		l.model:Destroy()
	end
	table.clear(lamps)
	run += 1
	local mine = run
	id = Level.id
	-- Места мелочей уже считает DecorView: ждём его, чтобы не считать дважды.
	while not Decor.known[id] do
		task.wait(0.2)
		if mine ~= run or Level.id ~= id then
			return
		end
	end
	for _, s in Lamps.spots(Decor.known[id]) do
		local body = Copies.new("Lamp", LampModels[id], 1.45)
		PetModel.place(body, move(s.x, 0, s.z) * turn(0, if id == "abyss" then math.pi else s.n * 1.7, 0), {})
		local glow = {}
		for _, piece in body.pieces do
			piece.part.CastShadow = false
			if piece.group == "glow" then
				table.insert(glow, piece.part)
			end
		end
		table.insert(lamps, { spot = s, model = body.model, glow = glow, light = 0, shown = -1, tint = rgb(255, 255, 255), near = false, pool = nil })
		if s.n % 3 == 0 then
			task.wait()
			if mine ~= run or Level.id ~= id then
				return
			end
		end
	end
end

-- Кто сейчас на карте. Доставку и удар узнаём по атрибутам машины, их ставит Main.
local function search(at: Vector3, reach: number)
	table.clear(echoes)
	local found: BasePart? = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			if c:GetAttribute("Echo") then
				table.insert(echoes, c)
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
					wave = { x = root.Position.X, z = root.Position.Z, at = clock }
				end
			end))
			table.insert(links, root:GetAttributeChangedSignal("Crashes"):Connect(function()
				if (root:GetAttribute("Crashes") or 0) :: number > 0 then
					hit = { x = root.Position.X, z = root.Position.Z, at = clock }
				end
			end))
		end
	end
	local point = world:FindFirstChild("Checkpoint")
	local base = point and point:FindFirstChildWhichIsA("BasePart")
	goal = if base then base.Position else nil
	dark = Daylight.dark(id, #echoes / math.max(#Level.routes - 1, 1))
	for _, l in lamps do
		l.near = math.abs(l.spot.x - at.X) < reach and math.abs(l.spot.z - at.Z) < reach and not (weak and l.spot.n % 2 == 0)
		local parent = if l.near then folder else nil
		if l.model.Parent ~= parent then
			l.model.Parent = parent
		end
		if not l.near then
			free(l)
		end
	end
end

local function paint(l: Lamp, light: number, tint: Color3)
	-- Меняем детали, только когда разница заметна глазу.
	if math.abs(light - l.shown) > 0.02 or (light > 0.05 and tint ~= l.tint) then
		l.shown, l.tint = light, tint
		for _, p in l.glow do
			p.Color = if light > 0.05 then rgb(70, 72, 92):Lerp(tint, 0.35 + light * 0.65) else rgb(150, 154, 172)
			p.Material = if light > 0.05 then NEON else PLAIN
		end
		if l.pool then
			shine(l.pool, light, tint)
		end
	end
	if light > 0.45 and not weak then
		if not l.pool and #pools > 0 then
			local p = table.remove(pools) :: Pool
			p.wide.CFrame = move(l.spot.x, 0.31, l.spot.z) * turn(0, 0, math.pi / 2)
			p.core.CFrame = p.wide.CFrame + Vector3.new(0, 0.05, 0)
			shine(p, light, tint)
			p.wide.Parent, p.core.Parent = folder, folder
			l.pool = p
		end
	elseif l.pool and (light < 0.35 or weak) then
		free(l)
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
	local evening = Lamps.power(dark)
	local soft = calm()
	local c = Lamps.color[id]
	local own = rgb(c[1], c[2], c[3])
	local px, pz, fx, fz = 1e5, 1e5, 0, -1
	if me and me.Parent then
		local p, f = me.Position, me.CFrame.LookVector
		px, pz, fx, fz = p.X, p.Z, f.X, f.Z
	end
	for _, l in lamps do
		if not l.near then
			continue
		end
		local x, z = l.spot.x, l.spot.z
		local gap = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		local ahead = ((x - px) * fx + (z - pz) * fz) / math.max(gap, 0.1)
		local power = math.max(evening, SkyShade.over(x, z)) -- под тенью облака или орла фонарик думает, что вечер
		local other = 1e5
		if power > 0 then
			for _, e in echoes do
				local p = e.Position
				other = math.min(other, (x - p.X) ^ 2 + (z - p.Z) ^ 2)
			end
			other = math.sqrt(other)
		end
		local away = if goal then math.sqrt((x - goal.X) ^ 2 + (z - goal.Z) ^ 2) else 1e5
		local want, who = Lamps.want(power, gap, ahead, other, away)
		local flash = Lamps.wave(math.sqrt((x - wave.x) ^ 2 + (z - wave.z) ^ 2), clock - wave.at) * (if soft then 0.5 else 1)
		l.light = Lamps.step(l.light, math.max(want, flash), dt)
		local shown = l.light * Lamps.hit(math.sqrt((x - hit.x) ^ 2 + (z - hit.z) ^ 2), clock - hit.at, soft)
		paint(l, shown, if flash > 0.3 then own elseif who == "goal" then GOAL elseif who == "echo" then ECHO else own)
	end
end)
