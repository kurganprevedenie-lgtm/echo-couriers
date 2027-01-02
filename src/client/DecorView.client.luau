-- Мелочи пола, стен и окошки с жильцами (klarik9107). Места src/shared/Decor.luau, модели DecorModels.luau.
-- Ничего твёрдого. Далёкое от камеры убираем из мира: телефону легче.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Decor = require(Shared:WaitForChild("Decor"))
local Festive = require(Shared:WaitForChild("Festive"))
local Holiday = require(Shared:WaitForChild("Holiday"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Copies = require(script.Parent:WaitForChild("Copies"))
local Models = require(script.Parent:WaitForChild("DecorModels"))
local HolidayModels = require(script.Parent:WaitForChild("HolidayModels"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin = math.sin
local FAR = 95
local GLASS = { rgb(74, 84, 116), rgb(255, 222, 146) } -- окно днём и вечером

local folder = Instance.new("Folder")
folder.Name = "Decor"
type Thing = { body: PetModel.Body, x: number, z: number, minor: boolean, spin: CFrame? }
type Room = { thing: Thing, at: CFrame, n: number, who: PetModel.Body, cat: PetModel.Body?, glass: Part, screen: Part?, lit: number, party: { Part }, x: number, z: number, trip: number }
local things: { Thing } = {}
local rooms: { Room } = {}
local id, run, clock, check, dark, done = "", 0, 0, 0, 0, 0
local pace, weak, ticks = Pace.new(), false, 0

local function keep(body: PetModel.Body, x: number, z: number, minor: boolean): Thing
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	local thing: Thing = { body = body, x = x, z = z, minor = minor }
	table.insert(things, thing)
	return thing
end
local function pane(size: Vector3, color: Color3, material: Enum.Material, model: Instance): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material = size, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = model
	return p
end

local function wipe()
	for _, t in things do
		t.body.model:Destroy()
	end
	table.clear(things)
	table.clear(rooms)
end

-- Строим по кусочку за кадр: карта большая, а игра не должна дёргаться.
local function build()
	wipe()
	run += 1
	local mine = run
	id = Level.id
	local made = 0
	local function rest(): boolean
		task.wait()
		return mine == run and Level.id == id
	end
	local function pause()
		task.wait()
		if mine ~= run or Level.id ~= id then
			coroutine.yield() -- карта сменилась: эта постройка больше не проснётся
		end
	end
	local all = Decor.all(pause)
	local fest = Holiday.of(workspace:GetServerTimeNow(), workspace:GetAttribute("Holiday")) -- часть мелочей сегодня праздничная
	for kind, list in { road = all.roads, edge = all.edges } do
		local usual = (Models :: any)[kind][id]
		for _, s in list do
			local draw = if fest and kind == "edge" and Holiday.edge(s.n) then HolidayModels.edge[fest] else usual
			local body = PetModel.make("Decor", function(k)
				draw(k, s.n)
			end, if draw == usual then 1 else 1.35)
			PetModel.place(body, move(s.x, 0, s.z) * turn(0, s.yaw, 0), {})
			keep(body, s.x, s.z, true)
			made += 1
			if made % 6 == 0 and not rest() then
				return
			end
		end
	end
	local walls = all.walls
	local homes = Festive.spots(Level)
	for _, s in walls do
		local at = move(s.x, 0, s.z) * turn(0, s.yaw, 0)
		if s.nook then
			local look = Models.nook[id]
			local body = PetModel.make("Nook", function(k)
				Models.room(k, look, s.n)
			end)
			body.pivots = { L = V(-1.5, 0, 0), R = V(1.5, 0, 0) }
			PetModel.place(body, at, {})
			local thing = keep(body, s.x, s.z, false)
			local who = PetModel.make("Tenant", function(k)
				Models.tenant(k, look, s.n)
			end)
			who.model.Parent = body.model
			local glass = pane(V(2.9, 2.2, 0.06), GLASS[1], Enum.Material.SmoothPlastic, body.model)
			glass.CFrame = at * move(0, 2.9, 0.42)
			local room: Room = { thing = thing, at = at, n = s.n, who = who, cat = nil, glass = glass, screen = nil, lit = 0, party = {}, x = s.x, z = s.z, trip = 0 }
			if s.n % 4 == 0 then
				local screen = pane(V(0.7, 0.55, 0.06), rgb(110, 160, 255), Enum.Material.Neon, body.model)
				screen.CFrame = at * move(-0.9, 2.32, 0.1)
				room.screen = screen
			end
			if s.n % 2 == 1 then
				local cat = PetModel.make("WindowCat", function(k)
					Models.cat(k, ({ rgb(250, 170, 90), rgb(90, 92, 112), rgb(246, 240, 230) })[s.n // 2 % 3 + 1])
				end)
				cat.pivots = { head = V(-0.35, 0.5, 0), tail = V(0.5, 0.3, -0.1) }
				cat.model.Parent = body.model
				room.cat = cat
			end
			-- Чей это дом: ближайшая доставка. После неё в окне праздник.
			local best = 1e9
			for _, h in homes do
				local d = (h.x - s.x) ^ 2 + (h.z - s.z) ^ 2
				if d < best then
					best, room.trip = d, h.trip
				end
			end
			table.insert(rooms, room)
		else
			local special = fest ~= nil and Holiday.wall(s.n)
			local set = if special then HolidayModels.wall[fest] else Models.wall[id]
			local body = Copies.new(if special then "Holiday" else "Decor", set[(if special then s.n // 2 else s.n) % #set + 1], if special then 1.3 else 1)
			local spin: CFrame? = nil
			for _, piece in body.pieces do
				if piece.group == "spin" then
					body.pivots = { spin = V(0, 1.8, -0.6) }
					spin = at
				end
			end
			PetModel.place(body, at, {})
			keep(body, s.x, s.z, false).spin = spin
		end
		if not rest() then
			return
		end
	end
end

local function moveRoom(r: Room, dt: number)
	-- Окна загораются по одному: у каждого свой порог темноты.
	local want = if dark > 0.12 + r.n * 0.618 % 1 * 0.5 or done >= r.trip and r.trip > 0 then 1 else 0
	if r.lit ~= want then
		local step = dt * 1.6
		r.lit = if want > r.lit then math.min(r.lit + step, 1) else math.max(r.lit - step, 0)
		r.glass.Color = GLASS[1]:Lerp(GLASS[2], r.lit)
		r.glass.Material = if r.lit > 0.5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	if weak then
		return -- на слабом телефоне меняется только цвет окна
	end
	local t = clock + r.n * 3.7
	local party = done >= r.trip and r.trip > 0
	-- Жилец проходит за занавесками туда и обратно, на празднике подпрыгивает у окна.
	local walk = sin(t * 0.32)
	local x = if party then sin(t * 1.4) * 0.5 else math.clamp(walk * 3, -1, 1) * 1.05
	local up = if party then math.abs(sin(t * 6)) * 0.28 else math.abs(sin(t * 5)) * (if math.abs(walk) < 0.33 then 0.08 else 0.01)
	PetModel.place(r.who, r.at * move(x, 2.75 + up, 0.12) * turn(0, if party then 0 else math.clamp(math.cos(t * 0.32) * 4, -1, 1) * -0.5, 0), {})
	local open = if party then 0.35 else 0.1 * sin(t * 0.9)
	PetModel.place(r.thing.body, r.at, { L = move(-open * 0.4, 0, 0) * turn(0, 0, sin(t * 1.1) * 0.02), R = move(open * 0.4, 0, 0) * turn(0, 0, sin(t * 1.3) * -0.02) })
	if r.cat then
		PetModel.place(r.cat, r.at * move(-0.9, 1.9, -0.75), { head = turn(0, sin(t * 0.5) * 0.7, 0), tail = turn(0, 0, sin(t * 1.8) * 0.4) })
	end
	if r.screen then -- мягко переливается синим, без вспышек
		local k = if calm() then 0.5 else 0.5 + sin(t * 1.3) * 0.25 + sin(t * 2.9) * 0.2
		r.screen.Color = rgb(70, 110, 220):Lerp(rgb(170, 215, 255), k)
	end
	if party and not r.party[1] then
		for i = 1, 6 do
			local p = pane(V(0.3, 0.3, 0.3), ({ rgb(255, 120, 130), rgb(255, 214, 96), rgb(120, 220, 170), rgb(120, 180, 255) })[i % 4 + 1], Enum.Material.Neon, r.thing.body.model)
			p.CFrame = r.at * move((i - 3.5) * 0.55, 3.75 - (1 - ((i - 3.5) / 2.5) ^ 2) * 0.35, -0.8) * turn(0.6, i, 0.6)
			r.party[i] = p
		end
	elseif not party and r.party[1] then
		for _, p in r.party do
			p:Destroy()
		end
		table.clear(r.party)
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
	check -= dt
	if check <= 0 then
		check = 0.35
		local reach = FAR * math.clamp(eye.Position.Y / 52, 1, 3)
		done = 0
		for _, child in world:GetChildren() do
			if child.Name == "Robot" and child:GetAttribute("Echo") then
				done += 1
			end
		end
		dark = Daylight.dark(id, done / math.max(#Level.routes - 1, 1))
		for _, t in things do
			local near = math.abs(t.x - at.X) < reach and math.abs(t.z - at.Z) < reach and not (weak and t.minor and (t.x * 7 + t.z) // 1 % 2 == 0)
			local parent = if near then folder else nil
			if t.body.model.Parent ~= parent then
				t.body.model.Parent = parent
			end
		end
	end
	ticks += 1
	for n, r in rooms do -- жильцы за окном двигаются через кадр, по очереди
		if (ticks + n) % 2 == 0 and r.thing.body.model.Parent and math.abs(r.x - at.X) < 60 and math.abs(r.z - at.Z) < 60 then
			moveRoom(r, dt * 2)
		end
	end
	if not weak then
		for _, t in things do
			if t.spin and t.body.model.Parent then
				PetModel.place(t.body, t.spin, { spin = turn(0, 0, clock * 5) })
			end
		end
	end
end)
