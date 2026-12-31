-- Гонка красиво (klarik9107): ворота по теме карты, трибуны, флажки поворотов, лента на финише, ветер при обгоне,
-- столбик света над далёким соперником, стрелки к нему, пьедестал и конфетти. Места и числа в src/shared/RaceShow.luau.
-- Слушает ту же новость сервера, что и Race.luau, самой гонкой не управляет.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local RaceShow = require(Shared:WaitForChild("RaceShow"))
local Show = require(Shared:WaitForChild("ChaseShow"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local Confetti = require(script.Parent:WaitForChild("Confetti")) :: any
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local fan = require(script.Parent:WaitForChild("FanModel"))

local me = Players.LocalPlayer.UserId
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local event = game:GetService("ReplicatedStorage"):WaitForChild("RaceNet"):WaitForChild("Event") :: RemoteEvent
local M = Enum.Material
local rgb, V, move, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, GOLD = rgb(250, 252, 255), rgb(26, 32, 52), rgb(255, 206, 78)
local ARMS = { arms = V(0, 1.7, 0) }
local FAR = 75

local folder = Instance.new("Folder")
folder.Name = "RaceLife"
folder.Parent = workspace

local view: any = nil
local round, built = 0, "" -- в какой гонке едем, для какой карты собрано
local clock, pace, weak = 0, Pace.new(), false

local function part(shape: string, size: Vector3, color: Color3, alpha: number, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = (Enum.PartType :: any)[shape]
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material or M.Neon
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
local function tone(c: { number }): Color3
	return rgb(c[1], c[2], c[3])
end

local TOPS: { [string]: (any, Color3, Color3) -> () } = {
	gear = function(k, a, b)
		for n = 0, 3 do k.box(0, 0, 0, 3.4, 0.8, 0.6, a, turn(0, 0, n * math.pi / 4)) end
		k.egg(0, 0, 0, 2.2, 2.2, 0.9, a) k.egg(0, 0, 0, 1.1, 1.1, 1.1, b, nil, M.Neon)
	end,
	star = function(k, _, b)
		for n = 0, 2 do k.box(0, 0, 0, 3.3, 0.9, 0.5, b, turn(0, 0, n * math.pi / 3), M.Neon) end
	end,
	flower = function(k, _, b)
		for n = 0, 5 do local t = n * math.pi / 3 k.egg(math.cos(t) * 1.1, math.sin(t) * 1.1, 0, 1.4, 1.4, 0.6, b) end
		k.egg(0, 0, 0, 1.2, 1.2, 0.9, GOLD)
	end,
	bubble = function(k, a, b)
		k.egg(0, 0.2, 0, 2.2, 2.2, 1.4, b) k.both(function(s) k.egg(s * 1.6, -0.3, 0, 1.3, 1.3, 1, a) k.egg(s * 0.5, 0.7, -0.6, 0.4, 0.4, 0.3, WHITE) end)
	end,
	gem = function(k, _, b)
		k.box(0, 0, 0, 1.7, 1.7, 0.9, b, turn(0, 0, math.pi / 4), M.Neon) k.both(function(s) k.box(s * 1.8, -0.4, 0, 0.9, 0.9, 0.6, b, turn(0, 0, math.pi / 4)) end)
	end,
}

-- Ворота: столбы, шахматная лента и украшение карты.
local gate: PetModel.Body? = nil
local function buildGate()
	local look, g = RaceShow.maps[Level.id] or RaceShow.maps.dock, RaceShow.gate()
	local a, b = tone(look.a), tone(look.b)
	local body = PetModel.make("RaceGate", function(k)
		k.both(function(s)
			for n = 0, 4 do k.up(s * g.wide, 0.8 + n * 1.5, 0, 1.5, 1, if n % 2 == 0 then a else WHITE) end
			k.egg(s * g.wide, 8, 0, 1.4, 1.4, 1.4, b, nil, M.Neon) k.up(s * g.wide, 0.2, 0, 0.4, 2, INK)
		end)
		local cells = math.floor(g.wide * 2 / 1.1)
		for n = 0, cells - 1 do
			for row = 0, 1 do
				k.box(-g.wide + (n + 0.5) * g.wide * 2 / cells, 7.6 + row * 0.9, 0, g.wide * 2 / cells, 0.9, 0.4, if (n + row) % 2 == 0 then INK else WHITE)
			end
		end
		k.box(0, 7, 0, g.wide * 2, 0.3, 0.6, a) k.box(0, 9.1, 0, g.wide * 2, 0.3, 0.6, a)
		k.g("top")
		TOPS[look.top](k, a, b)
	end)
	body.pivots = { top = V(0, 0, 0) }
	body.model.Parent = folder
	PetModel.place(body, move(g.x, 0, g.z) * turn(0, g.yaw, 0), { top = move(0, 10.6, 0) })
	gate = body
	return g
end

-- Лента: две половинки, после первого финиша разлетаются.
local halves: { Part } = {}
local posts: { Part } = {}
local tapeAt: RaceShow.Place? = nil
local torn = -1
local function buildTape()
	local look = RaceShow.maps[Level.id] or RaceShow.maps.dock
	tapeAt = RaceShow.tape()
	torn = -1
	for n = 1, 8 do -- по четыре куска с каждой стороны: рваная лента вьётся
		halves[n] = part("Block", V(1, 0.8, 0.12), if n % 2 == 0 then tone(look.a) else WHITE, 0, M.SmoothPlastic)
		halves[n].Parent = folder
	end
	for n = 1, 2 do
		posts[n] = part("Cylinder", V(4, 0.4, 0.4), INK, 0, M.SmoothPlastic)
		posts[n].Parent = folder
	end
end
local function moveTape()
	local at = tapeAt
	if not at then
		return
	end
	local base = move(at.x, 0, at.z) * turn(0, at.yaw, 0)
	local long = at.wide / 4
	for n, p in posts do
		p.CFrame = base * move(if n == 1 then -at.wide else at.wide, 2, 0) * turn(0, 0, math.pi / 2)
	end
	local age = if torn >= 0 then clock - torn else 0
	for n, p in halves do
		local s, i = if n <= 4 then -1 else 1, (n - 1) % 4 -- i: 0 у столба
		p.Size = V(long, 0.8, 0.12)
		if torn < 0 then
			p.CFrame = base * move(s * (at.wide - (i + 0.5) * long), 2.6 - 0.12 * math.sin((i + 0.5) / 4 * math.pi / 2) * 2, 0.14 * math.sin(clock * 3 + n))
		else -- половинка повисла на столбе и полощется
			local k = math.min(age * 2.4, 1)
			local wave = math.sin(age * 9 + i * 1.1) * 0.5 * math.exp(-age * 0.5) + 0.12 * math.sin(clock * 2 + i)
			local drop = i + 0.5
			p.CFrame = base * move(s * at.wide, 3 - drop * long * 0.8 * k, 0) * turn(0, 0, s * (1 - k) * -0.2)
				* move(-s * drop * long * (1 - k) - s * 0.3, 0, -drop * long * 0.5 * k + wave) * turn(k * 0.9, 0, 0) * turn(0, 0, k * math.pi / 2)
			p.Transparency = math.clamp((age - 6) / 2, 0, 1)
		end
	end
end

-- Трибуны: зритель на тумбе.
local crowd: { { body: PetModel.Body, box: Part, at: RaceShow.Turn } } = {}
local flags: { PetModel.Body } = {}
local flagTrip = 0

-- Соперники.
type Rival = { root: BasePart, color: Color3, was: number, beam: Part, ring: Part, arrow: Part, tip: Part }
local rivals: { Rival } = {}
local driver: BasePart? = nil
local streaks: { { part: Part, age: number, side: number, up: number } } = {}
for n = 1, 10 do
	streaks[n] = { part = part("Block", V(0.16, 0.16, 5), WHITE, 0.3), age = 9, side = 0, up = 0 }
end

local function addRival(root: Instance)
	if root.Name ~= "Robot" or not root:IsA("BasePart") or not root:GetAttribute("UserId") then
		return
	end
	local label = root:FindFirstChildWhichIsA("TextLabel", true)
	local color = if label then label.TextColor3 else GOLD
	table.insert(rivals, {
		root = root, color = color, was = 0,
		beam = part("Cylinder", V(26, 1.6, 1.6), color, 0.7), ring = part("Cylinder", V(0.08, 7, 7), color, 0.55),
		arrow = part("Block", V(0.7, 0.2, 2.2), color, 0), tip = part("Block", V(1.3, 0.21, 1.3), color, 0),
	})
end
workspace.ChildAdded:Connect(function(child)
	task.defer(addRival, child) -- подпись и цвет Race.luau ставит до того, как робот появится; ждём на всякий случай
end)

local function dropRival(r: Rival)
	for _, p in { r.beam, r.ring, r.arrow, r.tip } do
		p:Destroy()
	end
end

-- Пьедестал: облако над дорогой чуть севернее машины, так его видно с камеры и он ни во что не врастает.
type Podium = { at: Vector3, age: number, steps: { Part }, stars: { any }, papers: { Part }, count: number }
local podium: Podium? = nil
local stage: Folder? = nil
local function hidePodium()
	podium = nil
	if stage then
		stage:Destroy()
		stage = nil
	end
end
local function showPodium(results: { any })
	hidePodium()
	local home = driver
	if not home or #results == 0 then
		return
	end
	local f = Instance.new("Folder")
	f.Name = "Podium"
	local p: Podium = { at = V(home.Position.X, 9, home.Position.Z - 15), age = 0, steps = {}, stars = {}, papers = {}, count = math.min(#results, 4) }
	for n = 1, 9 do
		local puff = part("Ball", Vector3.one * (5 + n % 3 * 1.4), rgb(236, 244, 255), 0.05, M.SmoothPlastic)
		puff.CFrame = move(p.at + V((n - 5) * 2.4 + 1, -2.6 + n % 2 * 0.6, n % 3 - 1))
		puff.Parent = f
	end
	local people = Level.peopleOf(Level.id)
	for place = 1, p.count do
		local step = part("Block", V(4.2, RaceShow.STEPS[place][2], 4), ({ GOLD, rgb(206, 216, 232), rgb(224, 150, 96), rgb(120, 170, 230) })[place], 0, M.SmoothPlastic)
		step.Parent = f
		p.steps[place] = step
		local who = people[(place * 3 + round) % #people + 1].id
		local model = Cutscene.actor(who, place, 4.6, 4.2)
		local spot = { y = 0, joy = 0 }
		local pose = Dances.rig(model, { beat = 1, sounds = {}, colors = {}, groups = Dances.get(who).groups, dance = function(t: number)
			local hop = if calm() then 0 else math.abs(math.sin(t * (6 - place * 0.6))) * spot.joy
			local arm = (if place == 1 then 2.6 else 1.9 - place * 0.3) * math.min(spot.joy * 2, 1)
			return {
				root = move(p.at + V(RaceShow.STEPS[place][1], spot.y + hop * 0.8, 0)) * turn(0, math.pi, 0), -- лицом к камере
				head = turn(0.12 * math.sin(t * 3 + place), 0, 0), armL = turn(arm, 0, -0.3 * math.sin(t * 7)), armR = turn(arm, 0, 0.3 * math.sin(t * 7)),
			}
		end } :: any, CFrame.identity)
		model.Parent = f
		p.stars[place] = { spot = spot, pose = pose, model = model }
		local gui = Instance.new("BillboardGui")
		gui.Size, gui.StudsOffsetWorldSpace, gui.MaxDistance = UDim2.fromScale(6, 1.3), V(0, -step.Size.Y / 2, 2.6), 160
		local label = Instance.new("TextLabel")
		label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		label.Font, label.TextScaled, label.TextColor3, label.TextStrokeTransparency = Enum.Font.GothamBlack, true, WHITE, 0.2
		label.Text = `{place}. {results[place].name}`
		label.Parent = gui
		gui.Parent = step
	end
	local colors = (Confetti[Level.id] or Confetti.dock)[1]
	local won = results[1].id == me
	for n = 1, if weak then 14 elseif won then 48 else 26 do -- победителю щедрее
		local paper = part("Block", V(0.5, 0.08, 0.75), if won and n % 4 == 0 then GOLD else colors[n % #colors + 1], 0, M.SmoothPlastic)
		paper.Parent = f
		p.papers[n] = paper
	end
	f.Parent = folder
	stage, podium = f, p
end

local function clear()
	if gate then
		gate.model:Destroy()
		gate = nil
	end
	for _, list in { halves, posts } do
		for _, p in list do
			p:Destroy()
		end
		table.clear(list)
	end
	for _, c in crowd do
		c.body.model:Destroy()
		c.box:Destroy()
	end
	for _, b in flags do
		b.model:Destroy()
	end
	table.clear(crowd)
	table.clear(flags)
	tapeAt, flagTrip, torn, built = nil, 0, -1, ""
end

local gateAt: RaceShow.Place? = nil
local function build()
	clear()
	built = Level.id
	gateAt = buildGate()
	buildTape()
	local look = RaceShow.maps[Level.id] or RaceShow.maps.dock
	for n, at in RaceShow.stands() do
		if weak and n % 2 == 0 then
			continue
		end
		local body = PetModel.make("RaceFan", fan(n * 5 + round), 0.95)
		body.pivots = ARMS
		PetModel.place(body, move(at.x, 0.9, at.z) * turn(0, at.yaw, 0), { arms = move(0, -1, 0) })
		body.model.Parent = folder
		local box = part("Cylinder", V(0.9, 2.6, 2.6), if n % 2 == 0 then tone(look.a) else tone(look.b), 0, M.SmoothPlastic)
		box.CFrame = move(at.x, 0.45, at.z) * turn(0, 0, math.pi / 2)
		box.Parent = folder
		table.insert(crowd, { body = body, box = box, at = at })
	end
end

local function showFlags(trip: number)
	flagTrip = trip
	for _, b in flags do
		b.model:Destroy()
	end
	table.clear(flags)
	if not Level.routes[trip] then
		return
	end
	local look = RaceShow.maps[Level.id] or RaceShow.maps.dock
	for n, at in RaceShow.turns(trip) do
		-- Стрелка-уголок на шесте показывает, куда поворачивать.
		local body = PetModel.make("TurnFlag", function(k)
			k.up(0, 1.1, 0, 2.2, 0.2, INK) k.egg(0, 2.3, 0, 0.45, 0.45, 0.45, tone(look.b), nil, M.Neon)
			for q = 0, 1 do
				k.both(function(s) k.box(s * 0.45, 1.5, -0.3 - q * 0.75, 1.15, 0.2, 0.36, if q == 0 then tone(look.a) else tone(look.b), turn(0, s * -0.75, 0), M.Neon) end)
			end
		end, 1.15)
		PetModel.place(body, move(at.x, 0, at.z) * turn(0, at.yaw, 0), {})
		body.model.Parent = folder
		flags[n] = body
	end
end

local function mine(list: { any }): any
	for _, r in list do
		if r.id == me then
			return r
		end
	end
	return nil
end

event.OnClientEvent:Connect(function(new)
	if not script.Parent then
		return -- старая копия после выхода из «Облавы»
	end
	view = new
	local my = mine(new.racers)
	if new.phase == "countdown" and my and round ~= new.round then
		round = new.round
		hidePodium()
	elseif round == new.round and round > 0 and new.phase == "idle" and new.results and mine(new.results) then
		if not podium then
			showPodium(new.results)
		end
		round = 0
	end
end)

local function findDriver(): BasePart?
	if driver and driver.Parent then
		return driver
	end
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") then
			return c
		end
	end
	return nil
end

local link: RBXScriptConnection
link = RunService.RenderStepped:Connect(function(dt)
	if not script.Parent then
		link:Disconnect()
		return
	end
	weak = Pace.feed(pace, dt)
	local step = math.min(dt, 0.1)
	clock += step
	driver = findDriver()
	local my = if view and round > 0 then mine(view.racers) else nil
	local racing = my ~= nil and not my.out and view.map == Level.id
	if racing and built ~= Level.id then
		build()
	elseif not racing and built ~= "" and round == 0 then
		clear()
	end
	local quiet = calm()
	local at = if driver then driver.Position else V(0, 0, 0)

	if racing and built ~= "" then
		local g, body = gateAt, gate
		if g and body and math.abs(g.x - at.X) < FAR and math.abs(g.z - at.Z) < FAR then
			PetModel.place(body, move(g.x, 0, g.z) * turn(0, g.yaw, 0), { top = move(0, 10.6 + 0.15 * math.sin(clock * 2), 0) * turn(0, if quiet then 0 else math.sin(clock * 1.5) * 0.5, 0) })
		end
		for _, r in view.racers do
			if r.time and torn < 0 then
				torn = clock
			end
		end
		moveTape()
		if my.done + 1 ~= flagTrip then
			showFlags(my.done + 1)
		end
		local waiting = view.startAt - workspace:GetServerTimeNow() > -2
		for n, c in crowd do
			local x, z = c.at.x, c.at.z
			if math.abs(x - at.X) < FAR and math.abs(z - at.Z) < FAR then
				local close = (x - at.X) ^ 2 + (z - at.Z) ^ 2 < 45 * 45
				local y, arm = Show.fan(if waiting or torn >= 0 then "party" elseif close then "cheer" else "idle", clock, n, quiet)
				local yaw = if close then math.atan2(-(at.X - x), -(at.Z - z)) else c.at.yaw
				PetModel.place(c.body, move(x, 0.9 + y, z) * turn(0, yaw, 0), { arms = move(0, -1.1 + arm * 1.5, 0) })
			end
		end
	end

	-- Соперники: столбик света издалека, стрелка у машины, если камера его не видит, ветер при обгоне.
	for i = #rivals, 1, -1 do
		local r = rivals[i]
		if not r.root.Parent then
			dropRival(r)
			table.remove(rivals, i)
			continue
		end
		local dx, dz = r.root.Position.X - at.X, r.root.Position.Z - at.Z
		local far = math.sqrt(dx * dx + dz * dz)
		local out = racing and RaceShow.outside(dx, dz)
		r.beam.Parent = if racing and far > 16 and not out then folder else nil
		r.ring.Parent = r.beam.Parent
		if r.beam.Parent then
			r.beam.Transparency = 0.86 - 0.2 * math.clamp((far - 16) / 20, 0, 1)
			r.beam.CFrame = move(r.root.Position.X, 14, r.root.Position.Z) * turn(0, 0, math.pi / 2)
			r.ring.CFrame = move(r.root.Position.X, 0.18, r.root.Position.Z) * turn(0, 0, math.pi / 2)
		end
		r.arrow.Parent, r.tip.Parent = if out then folder else nil, if out then folder else nil
		if out then
			local base = CFrame.lookAt(V(at.X, 3.4, at.Z), V(at.X + dx, 3.4, at.Z + dz)) * move(0, 0, -7.5 - (if quiet then 0 else 0.4 * math.sin(clock * 5)))
			r.arrow.CFrame, r.tip.CFrame = base * move(0, 0, 0.9), base * move(0, 0, -0.5) * turn(0, math.pi / 4, 0)
		end
		if racing and driver then
			local ahead = driver.CFrame.LookVector
			local yaw = math.atan2(-ahead.X, -ahead.Z)
			local passed, now = RaceShow.pass(r.was, dx, dz, yaw)
			r.was = now
			if passed == 1 then -- обогнал: ветер по бокам машины
				for n, s in streaks do
					s.age, s.side, s.up = -n * 0.02, (if n % 2 == 0 then 1 else -1) * (1.9 + n % 3 * 0.5), 0.6 + n % 4 * 0.55
					s.part.Color = if n % 3 == 0 then r.color else WHITE
				end
			end
		end
	end
	for _, s in streaks do
		if s.age < 0.45 then
			s.age += step
			s.part.Parent = if driver and s.age > 0 then folder else nil
			if driver then
				local k = math.clamp(s.age / 0.45, 0, 1)
				s.part.CFrame = move(at.X, 0, at.Z) * driver.CFrame.Rotation * move(s.side, s.up, -4 + k * 11)
				s.part.Transparency = (if quiet then 0.6 else 0.25) + k * 0.4
			end
		else
			s.part.Parent = nil
		end
	end

	local p = podium
	if p then
		p.age += step
		-- Поехал дальше: пьедестал убираем.
		if p.age > 25 or view and view.phase ~= "idle" and mine(view.racers) or p.age > 3 and (at.X - p.at.X) ^ 2 + (at.Z - p.at.Z - 15) ^ 2 > 100 then
			hidePodium()
			return
		end
		for place, part in p.steps do
			local tall, k = RaceShow.STEPS[place][2], RaceShow.rise(place, p.age)
			part.CFrame = move(p.at + V(RaceShow.STEPS[place][1], -tall / 2 + tall * k, 0))
			local star = p.stars[place]
			star.spot.y = tall * k
			star.spot.joy = math.clamp(p.age - (4 - place) * 0.5 - RaceShow.RISE, 0, 1) * (if place == 1 then 1 else 0.5)
			star.pose(p.age)
		end
		for n, paper in p.papers do
			local x, y, z = RaceShow.paper(n, if quiet then p.age * 0.5 else p.age)
			paper.Transparency = if p.age < 2.2 then 1 else 0
			paper.CFrame = move(p.at + V(x, y - 2, z)) * turn(p.age * 3 + n, n, p.age * 2)
		end
	end
end)
