-- Босс до битвы и после неё (klarik9107). За три поездки до конца смены в полу появляется трещина, потом из неё смотрят глаза.
-- Побеждённый босс становится другом: маленький стоит в стороне от дорог, машет машине, радуется доставке и спит, когда никого нет.
-- Друг помнится, пока игрок не вышел из игры: место для него в сохранении есть только у сервера. Где стоять, решает shared/BossPlace.luau.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local List = require(Shared:WaitForChild("BossList")) :: any
local Rules = require(Shared:WaitForChild("BossRules"))
local Kit = require(Shared:WaitForChild("BossKit"))
local Place = require(Shared:WaitForChild("BossPlace"))
local Pace = require(Shared:WaitForChild("Pace"))
local Gifts = require(script.Parent:WaitForChild("BossGifts"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))
local Sound = require(script.Parent:WaitForChild("BossSounds"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local DecorModels = require(script.Parent:WaitForChild("DecorModels"))

local player = Players.LocalPlayer
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local M = Enum.Material
local HELLO, SEEN, NAP = 24, 95, 20 -- кого замечает, откуда его видно, через сколько секунд засыпает

local GIFT = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 } -- подарок сам не шевелится

local pace, weak, odd = Pace.new(), false, false
local clock, check = 0, 0
local driver: BasePart? = nil
local done = 0 -- сколько эхо уже на карте: столько поездок сделано
local sign: any = nil
local friend: any = nil

local function part(folder: Instance, shape: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	if shape == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif shape == "Disc" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = size, at, color, material or M.SmoothPlastic
	p.Parent = folder
	return p
end
local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end
local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function folderOf(name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = workspace
	return f
end

-- Трещина: лучи-ломаные из одной точки, под ними свет цвета босса. С каждой поездкой длиннее.
local function openSign(level: number)
	local boss = List[Level.id]
	local at = Place.sign(Rules.arena())
	local folder = folderOf("BossSign")
	local s: any = { folder = folder, x = at.x, z = at.z, level = 0, grow = 0, born = clock, cracks = {}, stones = {}, eyes = {}, look = 0, side = 0 }
	local glow = rgb(boss.a)
	for i = 1, 7 do
		local a = i * 2 * pi / 7 + sin(i * 5) * 0.25
		local x, z, reach = at.x, at.z, 0
		for j = 1, 4 do
			local long = 1.9 - j * 0.25
			local turn = a + (if (i + j) % 2 == 0 then 0.45 else -0.45)
			local nx, nz = x + sin(turn) * long, z + cos(turn) * long
			if Level.blocked(nx, nz, 0.4) then
				break
			end
			local middle = C((x + nx) / 2, 0, (z + nz) / 2) * A(0, turn, 0)
			local wide = 0.75 - j * 0.13
			table.insert(s.cracks, { reach = reach, wide = wide, long = long, at = middle, dark = part(folder, "Block", V(0.05, 0.05, 0.05), middle, Color3.fromRGB(30, 24, 44)), glow = part(folder, "Block", V(0.05, 0.05, 0.05), middle, glow, M.Neon) })
			reach += long
			x, z = nx, nz
		end
	end
	for i = 1, 8 do
		local a, d = i * pi / 4 + 0.3, 2.6 + i % 3 * 0.7
		s.stones[i] = { x = at.x + sin(a) * d, z = at.z + cos(a) * d, size = 0.4 + i % 3 * 0.15, part = part(folder, "Block", V(0.05, 0.05, 0.05), C(at.x, -5, at.z), rgb(boss.dust)) }
	end
	s.rim = part(folder, "Disc", V(0.1, 0.1, 0.1), C(at.x, -5, at.z), glow, M.Neon)
	s.hole = part(folder, "Disc", V(0.1, 0.1, 0.1), C(at.x, -5, at.z), Color3.fromRGB(24, 18, 38))
	for i = 1, 2 do
		s.eyes[i] = {
			white = part(folder, "Egg", V(0.1, 0.1, 0.1), C(at.x, -5, at.z), Color3.fromRGB(255, 226, 90), M.Neon),
			black = part(folder, "Egg", V(0.1, 0.1, 0.1), C(at.x, -5, at.z), Color3.fromRGB(28, 24, 40)),
		}
	end
	-- Вокруг трещины прорастает своё: кристаллы, ракушки, крошки, льдинки
	s.sprouts = {}
	local draw = DecorModels.edge[Level.id]
	for i = 1, if draw then 5 else 0 do
		local a = i * 2 * pi / 5 + 0.7
		local x, z = at.x + sin(a) * 4.6, at.z + cos(a) * 4.6
		if not Level.blocked(x, z, 0.8) then
			local body = PetModel.make("Sprout", function(k)
				draw(k, i)
			end, 0.85)
			body.model.Parent = folder
			table.insert(s.sprouts, { body = body, at = C(x, 0, z) * A(0, a, 0), n = i, size = -1 })
		end
	end
	sign = s
	s.level = level
end

local function closeSign()
	if sign then
		sign.folder:Destroy()
		sign = nil
	end
end

local function stepSign(s: any, dt: number, car: Vector3?)
	local quiet = calm()
	s.grow += (s.level - s.grow) * (1 - math.exp(-1.6 * dt))
	local pulse = if quiet then 0.6 else 0.6 + 0.4 * sin(clock * (1.5 + s.level))
	for _, c in s.cracks do
		local u = clamp(s.grow * 2.1 - c.reach, 0, c.long) / c.long
		local long = math.max(c.long * u, 0.05)
		local place = c.at * C(0, 0, -(c.long - long) / 2)
		c.dark.Size, c.dark.CFrame = V(math.max(c.wide * u, 0.05), 0.08, long), place + V(0, 0.06, 0)
		c.glow.Size, c.glow.CFrame = V(math.max(c.wide * u * 0.42, 0.05), 0.08, long * 0.96), place + V(0, 0.09, 0)
		c.dark.Transparency = if u < 0.02 then 1 else 0
		c.glow.Transparency = if u < 0.02 then 1 else 0.75 - pulse * 0.55
	end
	for _, q in s.sprouts do
		local size = if weak and q.n % 2 == 0 then 0 else smooth(s.grow * 1.6 - q.n * 0.6)
		if math.abs(size - q.size) > 0.004 or size > 0 and not quiet and not weak then
			q.size = size
			PetModel.place(q.body, q.at * C(0, if size <= 0 then -3 else 0, 0) * A(0, 0, sin(clock * 1.6 + q.n) * 0.06), {}, math.max(size, 0.02))
		end
	end
	-- камешки подпрыгивают, будто под полом кто-то топает
	local open = smooth(s.grow - 1)
	for i, q in s.stones do
		local show = i <= s.level * 3 - 1 and not weak
		local beat = (clock * 0.8 + i * 0.03) % 1
		local hop = if quiet or s.level < 2 or beat > 0.3 then 0 else sin(beat / 0.3 * pi) * (0.5 + i % 3 * 0.35) * open
		q.part.Transparency = if show then 0 else 1
		q.part.Size = V(1, 0.8, 1) * q.size
		q.part.CFrame = C(q.x, q.size * 0.4 + hop, q.z) * A(hop * 1.4, i, 0)
	end
	-- нора с глазами: смотрят на машину и моргают
	local big = 0.8 + clamp(s.grow - 1.6, 0, 1.4) * 0.38 -- в последней поездке нора шире, глаза крупнее и краснее
	local wide = open * 4.5 * big
	s.hole.Transparency = if open < 0.05 then 1 else 0
	s.rim.Transparency = if open < 0.05 then 1 else 0.3
	s.rim.Size, s.rim.CFrame = V(0.08, wide + 0.5, wide + 0.5), C(s.x, 0.1, s.z) * A(0, 0, pi / 2)
	s.hole.Size, s.hole.CFrame = V(0.08, wide, wide), C(s.x, 0.14, s.z) * A(0, 0, pi / 2)
	local dx, dz = 0, 1
	if car then
		dx, dz = car.X - s.x, car.Z - s.z
		local d = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
		dx, dz = dx / d, dz / d
	end
	s.look += (dx - s.look) * (1 - math.exp(-6 * dt))
	s.side += (dz - s.side) * (1 - math.exp(-6 * dt))
	local blink = if clock % 3.4 < 0.16 or clock - s.born < 0.8 then 0.12 else 1
	for i, e in s.eyes do
		local x = s.x + (if i == 1 then -0.85 else 0.85) * open * big
		e.white.Transparency = if open < 0.3 then 1 else 0
		e.black.Transparency = if open < 0.3 or blink < 1 then 1 else 0
		e.white.Color = Color3.fromRGB(255, 226, 90):Lerp(Color3.fromRGB(255, 92, 60), clamp(s.grow - 2, 0, 1))
		e.white.Size = V(1.25, 0.3, 1.6 * blink) * open * big
		e.white.CFrame = C(x + s.look * 0.2, 0.2, s.z + s.side * 0.2)
		e.black.Size = V(0.6, 0.3, 0.8) * open * big
		e.black.CFrame = C(x + s.look * 0.48, 0.28, s.z + s.side * 0.55)
	end
end

local function closeFriend()
	if friend then
		friend.folder:Destroy()
		friend = nil
	end
end

local function trimFriend(f: any)
	for _, g in f.rig.groups do
		for _, p in g.parts do
			local size = math.max(p.Size.X, p.Size.Y, p.Size.Z)
			p.LocalTransparencyModifier = if weak and size < 0.6 and p.Material ~= M.Neon then 1 else 0
			p.CastShadow = not weak and size > 2
		end
	end
end

-- Маленький друг: тот же босс без брони, рядом его подарок.
local function openFriend()
	local spot = Place.friend()
	if not spot then
		return
	end
	local folder = folderOf("BossFriend")
	local rig = Kit.get(Level.id)
	for phase = 1, 2 do
		for _, g in Kit.armor(rig, phase) do
			g.gone = true
			for _, p in g.parts do
				p:Destroy()
			end
			table.clear(g.parts)
			table.clear(g.offsets)
		end
	end
	Kit.shrink(rig, Place.SCALE)
	Kit.mood(rig, 0)
	rig.model.Parent = folder
	local gift = Gifts.get(Level.id)
	Kit.shrink(gift, 0.42)
	gift.model.Parent = folder
	friend = {
		id = Level.id, folder = folder, rig = rig, gift = gift, spot = spot, yaw = spot.yaw, party = 0, nap = 0, sleep = 0, hello = 0, saidAt = -99, placed = false,
		pose = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 },
	}
	-- Мяч: друг перекидывается им с жителями
	friend.ball = {}
	for i = 1, 2 do
		friend.ball[i] = part(folder, "Egg", if i == 1 then V(1.3, 1.3, 1.3) else V(1.36, 0.4, 1.36), C(spot.x, -5, spot.z), if i == 1 then rgb(List[Level.id].a) else Color3.fromRGB(250, 250, 255))
	end
	trimFriend(friend)
end

-- С кем играть: ближайший житель в 16 studs. Никого нет: друг подбрасывает мяч сам.
local function mate(spot: any): Vector3?
	local folder = workspace:FindFirstChild("Strollers")
	local best, found = 16, nil
	for _, m in if folder then folder:GetChildren() else {} do
		local p = if m:IsA("Model") and m.Name ~= "Umbrella" then m:FindFirstChildWhichIsA("BasePart", true) else nil
		if p then
			local d = Rules.far(p.Position.X, p.Position.Z, spot.x, spot.z)
			if d < best and d > 3 then
				best, found = d, p.Position
			end
		end
	end
	return found
end
local function playBall(f: any, dt: number)
	f.look = (f.look or 0) - dt
	if f.look <= 0 then
		f.look = 0.5
		local want = mate(f.spot)
		f.mate = if want then V(want.X, 2.4, want.Z) else nil
	end
	local show = f.sleep < 0.4 and f.hello < 0.6 and not weak
	local k = clock * 0.55 % 2
	local go = if k < 1 then k else 2 - k -- туда и обратно
	local from = (C(f.spot.x, 0, f.spot.z) * A(0, f.spot.yaw, 0) * C(-2.6, 2.6, -2)).Position
	local to = f.mate or from
	f.to = if f.to then f.to:Lerp(to, 1 - math.exp(-3 * dt)) else to
	local at = from:Lerp(f.to, go) + V(0, sin(go * pi) * (if f.mate then 4.5 else 3.5), 0)
	for i, p in f.ball do
		p.Transparency = if show then 0 else 1
		p.CFrame = C(at) * A(clock * 5, 0, clock * 3)
	end
end

local function stepFriend(f: any, dt: number, car: Vector3?, focus: Vector3)
	local spot, p = f.spot, f.pose
	if f.placed and Rules.far(focus.X, focus.Z, spot.x, spot.z) > SEEN then
		return
	end
	f.placed = true
	local d, toCar = math.huge, spot.yaw
	if car then
		d = Rules.far(car.X, car.Z, spot.x, spot.z)
		toCar = math.atan2(spot.x - car.X, spot.z - car.Z)
	end
	local near = d < HELLO
	f.nap = if near or f.party > 0 then 0 else f.nap + dt
	f.party = math.max(f.party - dt, 0)
	local function ease(from: number, to: number, speed: number): number
		return from + (to - from) * (1 - math.exp(-speed * dt))
	end
	f.sleep = ease(f.sleep, if f.nap > NAP then 1 else 0, if f.nap > NAP then 1.2 else 7)
	f.hello = ease(f.hello, if near then 1 else 0, 5)
	-- голова быстрее тела, спиной к дороге не встаёт
	local off = (toCar - spot.yaw + pi) % (2 * pi) - pi
	local want = if d < 60 then clamp(off, -1.2, 1.2) else 0
	f.yaw = ease(f.yaw, spot.yaw + want * (1 - f.sleep), 2.5)
	p.look = ease(p.look, clamp(spot.yaw + want - f.yaw, -0.7, 0.7) * (1 - f.sleep), 6)
	p.t += dt * (1 - f.sleep * 0.6)
	local dance = smooth(f.party / 0.6)
	p.happy = math.max(dance, f.hello * 0.65)
	p.jaw = if f.sleep > 0.5 then 0.12 + 0.1 * sin(clock * 1.6) else f.hello * 0.25
	p.nod = -0.42 * f.sleep
	if near and clock - f.saidAt > 14 then
		f.saidAt = clock
		SoundFx.cue("chimes", 0.16, 1.2, 1)
	end
	local move = Gifts.dance(f.id, p.t, dance)
	local breath = 1 + sin(clock * 1.6) * 0.5
	local root = C(spot.x, 0, spot.z) * A(0, f.yaw, 0)
	Kit.pose(f.rig, root * (move - move.Position * (1 - Place.SCALE)) * C(0, breath * 0.12 * f.sleep, 0), p)
	playBall(f, dt)
	-- подарок рядом и чуть парит, когда друг радуется
	Kit.pose(f.gift, C(spot.x, 0, spot.z) * A(0, spot.yaw, 0) * C(3.9, 1.7 + dance * (0.8 + 0.3 * sin(clock * 5)), -1.4) * A(0, 0.5 + dance * clock * 2, 0), GIFT)
end

local function scan()
	driver = nil
	local count, race = 0, false
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") then
			if child:GetAttribute("Echo") then
				count += 1
			else
				driver = child
			end
			race = race or child:GetAttribute("UserId") ~= nil
		end
	end
	local id = Level.id
	local known = player:GetAttribute("BossFriend_" .. id) == true
	local fight = world:FindFirstChild("BossArena") ~= nil
	local hide = fight or race or world:GetAttribute("Menu") == true

	-- друг
	if friend and (friend.id ~= id or hide or not known) then
		closeFriend()
	end
	if known and not hide and not friend then
		openFriend()
		if friend and count >= #Level.routes - 1 then
			friend.party = 9 -- только что подружились
		end
	end
	if friend and count > done then
		friend.party = 3.2 -- ещё одна доставка
	end
	done = count

	-- предвестники. С другом трещин больше нет
	local level = if known or hide or not player:GetAttribute("Bosses") or not List[id] then 0 else Place.stage(count, #Level.routes)
	if sign and (level == 0 or sign.id ~= id) then
		closeSign()
	end
	if level > 0 then
		if not sign then
			openSign(level)
			sign.id = id
			Sound.roar(List[id].roar, 0.16)
		elseif sign.level ~= level then
			sign.level, sign.born = level, clock
			Sound.roar(List[id].roar, 0.1 + level * 0.07)
		end
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	closeSign()
	closeFriend()
	done, check = 0, 1
end)

RunService.RenderStepped:Connect(function(dt)
	if Pace.feed(pace, dt) ~= weak then
		weak = pace.weak
		if friend then
			trimFriend(friend)
		end
	end
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.4
		scan()
	end
	if not sign and not friend then
		return
	end
	odd = not odd
	if weak and odd then
		return
	end
	local step = if weak then dt * 2 else dt
	local car = if driver and driver.Parent then driver.Position else nil
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * math.min(eye.Position.Y / -eye.LookVector.Y, 400)
	end
	if sign and Rules.far(focus.X, focus.Z, sign.x, sign.z) < SEEN then
		stepSign(sign, step, car)
	end
	if friend then
		stepFriend(friend, step, car, focus)
	end
end)
