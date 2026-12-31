-- Жизнь в комнате сундука (klarik9107): лампы зажигаются по очереди, туман, пылинки по теме карты, монетки прыгают вместе с сундуком,
-- глаза в щели, лучи по редкости, сияние на полу, небо у легендарного и полка с уже найденными питомцами.
-- Саму комнату, сундук и камеру ведёт PetRoom.luau, здесь только добавка. Числа: src/shared/RoomShow.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local ChestModel = require(Shared:WaitForChild("ChestModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets"))
local RoomShow = require(Shared:WaitForChild("RoomShow"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local PetRoom = require(script.Parent:WaitForChild("PetRoom"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local M = Enum.Material
local BASE = move(0, 900, 0) -- там же стоит комната PetRoom
local HIDE = move(0, 820, 0)
local FLOOR = -1.1
local SHELF_Y, SHELF_Z = 6.6, 22
local WHITE = rgb(255, 255, 255)
local MOTES, LAMPS, FOGS, COINS, BEAMS, BANDS, STEPS, STREAKS = 26, 7, 6, 9, 6, 3, 9, 5

local folder = Instance.new("Folder")
folder.Name = "RoomLife"

type Bit = { p: Part, at: CFrame }
local function part(shape: string, size: Vector3, color: Color3, material: Enum.Material?, see: number?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if shape == "egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif shape == "tube" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, HIDE, color, material or M.SmoothPlastic, see or 0
	p.Parent = folder
	return p
end
local function many(n: number, make: (number) -> Part): { Part }
	local list = table.create(n)
	for i = 1, n do
		list[i] = make(i)
	end
	return list
end

-- Детали строим при первом открытии комнаты: пока игрок едет, они не нужны.
local built = false
local motes: { Part }, bulbs: { Part }, fog: { Part }, coins: { Part }, beams: { Part }, pools: { Part }, bands: { Part }, streaks: { Part }, eyes: { Part }
local function build()
	built = true
	motes = many(MOTES, function() return part("egg", V(0.2, 0.2, 0.2), WHITE, M.Neon, 0.2) end)
	for i = 1, LAMPS do -- провода ламп стоят на месте
		local x = (i - (LAMPS + 1) / 2) * 5.6
		part("tube", V(9, 0.12, 0.12), rgb(40, 44, 78)).CFrame = BASE * move(x, 17.4, 19 - math.abs(x) * 0.25) * turn(0, 0, pi / 2)
	end
	bulbs = many(LAMPS, function(i)
		local x = (i - (LAMPS + 1) / 2) * 5.6
		local p = part("egg", V(1, 1.2, 1), WHITE, M.Neon)
		p.CFrame = BASE * move(x, 12.6, 19 - math.abs(x) * 0.25)
		return p
	end)
	fog = many(FOGS, function(i) return part("egg", V(13 + i % 3 * 4, 1.8, 6), WHITE, M.SmoothPlastic, 0.8) end)
	coins = many(COINS, function(i) return part("tube", V(0.14, 0.62, 0.62), if i % 3 == 0 then rgb(224, 150, 50) else rgb(255, 210, 90), M.Metal) end)
	beams = many(BEAMS, function() return part("tube", V(1, 1, 1), WHITE, M.Neon, 1) end)
	pools = many(3, function() return part("tube", V(0.05, 1, 1), WHITE, M.Neon, 1) end)
	bands = many(BANDS * STEPS, function() return part("box", V(1, 1, 0.2), WHITE, M.Neon, 1) end)
	streaks = many(STREAKS, function() return part("box", V(0.18, 0.18, 5), WHITE, M.Neon, 1) end)
	eyes = many(4, function(i) return part("egg", if i <= 2 then V(0.62, 0.62, 0.2) else V(0.28, 0.34, 0.2), if i <= 2 then rgb(255, 244, 170) else rgb(40, 36, 60), if i <= 2 then M.Neon else nil) end)
	for i, p in { part("box", V(28, 0.45, 2.6), rgb(196, 140, 86), M.WoodPlanks), part("box", V(28, 0.14, 0.12), rgb(255, 224, 140), M.Neon) } do
		p.CFrame = BASE * move(0, SHELF_Y - 0.24 - (i - 1) * 0.3, SHELF_Z - (i - 1) * 1.28)
	end
	for s = -1, 1, 2 do
		part("box", V(0.5, SHELF_Y - FLOOR, 0.5), rgb(150, 104, 66), M.WoodPlanks).CFrame = BASE * move(s * 13, (SHELF_Y + FLOOR) / 2 - 0.3, SHELF_Z)
	end
end

-- Полка находок -----------------------------------------------------------------
local shelf: { { body: PetModel.Body, at: CFrame, found: boolean } } = {}
local shelfKey = ""
local waiting: { any } = {}
local function fill(chest: string, weak: boolean)
	local have = PetData.view and PetData.view.pets or {}
	local pets = {}
	for _, c in Pets.chests do
		if c.id == chest then
			pets = c.pets
		end
	end
	local list = RoomShow.shelf(pets, have, if weak then 5 else RoomShow.SHELF)
	local key = chest
	for _, one in list do
		key ..= "," .. one.id .. tostring(one.found)
	end
	if key == shelfKey then
		return
	end
	shelfKey, waiting = key, list
	for _, old in shelf do
		old.body.model:Destroy()
	end
	table.clear(shelf)
end

local pace, weak = Pace.new(), false
local stage: Instance? = nil
local camera: Camera? = nil
local wasView = RoomShow.FOV
local clock, opened, showing, landed = 0, 0, 0, 0
local chestId, chest, chestBox = "", nil :: Instance?, nil :: BasePart?
local pet: Pets.Pet? = nil
local act: Instance? = nil
local parts, frames = {}, {}

local function put(p: Part, at: CFrame)
	table.insert(parts, p)
	table.insert(frames, BASE * at)
end

local function close()
	stage, chest, chestBox, pet = nil, nil, nil, nil
	folder.Parent = nil
	if camera then
		camera.FieldOfView = wasView
		camera = nil
	end
end

local function open(room: Instance)
	if not built then
		build()
	end
	stage, opened, showing, landed = room, 0, 0, 0
	folder.Parent = workspace
	camera = workspace.CurrentCamera
	wasView = if camera then camera.FieldOfView else RoomShow.FOV
end

-- Что сейчас в комнате: какой сундук и вышел ли питомец.
local function look(room: Instance)
	if not chest or chest.Parent ~= room then
		chest, chestBox = nil, nil
		for _, child in room:GetChildren() do
			if child:IsA("Model") and ChestModel.glow[child.Name] then
				chest, chestId = child, child.Name
				chestBox = child:FindFirstChildWhichIsA("BasePart")
			end
		end
	end
	local now = room:FindFirstChild("Show")
	if now ~= act then -- у каждого выхода своя папка
		act, pet, showing, landed = now, nil, 0, 0
	end
	if now and not pet then
		for _, child in room:GetChildren() do
			if child:IsA("Model") and Pets.byId[child.Name] then
				pet = Pets.byId[child.Name]
			end
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	local room = workspace:FindFirstChild("PetRoom")
	if room ~= stage then
		if stage then
			close()
		end
		if room then
			open(room)
		end
	end
	if not room then
		return
	end
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	opened += dt
	look(room)
	local still = calm()
	if camera then
		camera.FieldOfView = RoomShow.view(opened, still)
	end
	local air = RoomShow.air[chestId]
	if not air then
		return
	end
	table.clear(parts)
	table.clear(frames)
	local tone = rgb(air.color[1], air.color[2], air.color[3])
	local glow = ChestModel.glow[chestId] or tone
	if pet then
		showing += dt
		landed = if PetRoom.done then landed + dt else 0
		local light = room:FindFirstChildWhichIsA("PointLight", true)
		glow = if light then light.Color else PetRoom.COLORS[pet.rarity]
	end

	-- Лампы, туман и пылинки
	for i, p in bulbs do
		local k = if still then math.min(opened, 1) else RoomShow.lamp(i, opened)
		p.Color = rgb(60, 62, 92):Lerp(tone:Lerp(rgb(255, 240, 205), 0.5), k)
	end
	for i, p in fog do
		p.Transparency = if weak then 1 else 0.84 + 0.05 * sin(clock * 0.5 + i)
		p.Color = tone:Lerp(WHITE, 0.4)
		if not weak then
			put(p, move((i - 3.5) * 7 + sin(clock * 0.17 + i * 2) * 4, FLOOR + 0.3, 14 + i % 2 * 5))
		end
	end
	for i, p in motes do
		if weak and i > MOTES / 2 then
			p.Transparency = 1
			continue
		end
		local x, y, z, size = RoomShow.mote(i, clock, air.fall)
		p.Transparency = if air.mote == "bubble" then 0.55 else 0.15
		p.Color = tone
		local s = size * (if air.mote == "bubble" then 0.5 + i % 3 * 0.15 elseif air.mote == "dust" then 0.14 else 0.26)
		p.Size = if air.mote == "petal" then V(s * 1.7, 0.08, s * 1.1) elseif air.mote == "star" then V(s * 1.5, s * 1.5, 0.08) else V(s, s, s)
		put(p, move(x, y, z) * turn(clock + i, i, clock * 0.7))
	end

	-- Нетерпение: монетки прыгают вместе с сундуком, из щели выглядывают глаза
	local hop, openLid = 0, false
	if chestBox and not pet then
		local lift = (BASE:Inverse() * chestBox.Position).Y - 1.1
		hop = if lift < 0.7 then math.max(lift, 0) else 0 -- выше только пока сундук падает
		openLid = hop > 0.12
	elseif pet and landed == 0 then
		hop = 0.3 + 0.3 * math.abs(sin(clock * 16))
	end
	for i, p in coins do
		local a = pi * (0.1 + i / COINS * 1.8) - pi / 2
		local up, tilt = RoomShow.jump(i, hop, clock)
		put(p, move(cos(a) * (3.7 + i % 2 * 0.6), 0.1 + up, sin(a) * 2.9 - 0.3) * turn(tilt, i, pi / 2 + tilt * 0.5))
	end
	local side, awake = RoomShow.peek(clock)
	for i, p in eyes do
		local show = openLid and awake and chestBox ~= nil
		p.Transparency = if show then 0 else 1
		if show and chestBox then
			local s = if i % 2 == 0 then 1 else -1
			table.insert(parts, p)
			table.insert(frames, chestBox.CFrame * move(s * 0.75 + (if i > 2 then side * 0.14 else 0), 1.28, if i > 2 then -1.66 else -1.56))
		end
	end

	-- Сияние на полу: мягкие круги, у выхода питомца ярче
	local power = if pet then math.min(showing / 2, 1) else 0.35 + 0.2 * sin(clock * 1.6)
	for i, p in pools do
		p.Color = glow
		p.Transparency = 1 - power * (0.2 - i * 0.045)
		local d = 14 + i * 5 + sin(clock * 1.2 + i) * 0.8
		p.Size = V(0.04, d, d)
		put(p, move(0, FLOOR + 0.12 - i * 0.02, 0) * turn(0, 0, pi / 2))
	end

	-- Прожекторы: чем реже питомец, тем их больше
	local count = if pet and landed > 0 then RoomShow.beams[pet.rarity] else 0
	if weak then
		count = math.min(count, 2)
	end
	for i, p in beams do
		local k = math.clamp((landed - i * 0.12) * 3, 0, 1)
		p.Transparency = if i > count then 1 else 1 - k * 0.16
		if i <= count then
			p.Color = glow:Lerp(WHITE, 0.35)
			local a = (i - (count + 1) / 2) * 0.62
			local from = V(sin(a) * 15, 16, 7 + cos(a) * 4)
			local to = V(sin(clock * 0.8 + i * 1.3) * (if still then 0 else 0.9), 0.4, 0.8)
			p.Size = V((from - to).Magnitude, 2.2, 2.2)
			put(p, CFrame.lookAt((from + to) / 2, to) * turn(0, pi / 2, 0))
		end
	end

	-- Легендарный: сияние лентами и падающие звёзды
	local legend = pet ~= nil and pet.rarity == "legendary"
	local sky = if legend then RoomShow.sky(showing, if landed > 0 then landed else nil) else 0
	local speed = if still then 0.25 else 0.8
	for i, p in bands do
		local band, step = (i - 1) // STEPS, (i - 1) % STEPS
		local on = sky > 0.02 and not (weak and band > 0)
		p.Transparency = if on then 1 - sky * (0.5 - band * 0.1) else 1
		if on then
			p.Color = glow:Lerp(if band == 1 then rgb(120, 255, 214) else rgb(255, 150, 240), band * 0.35)
			local a = (step - (STEPS - 1) / 2) * 0.2
			local wave = sin(clock * speed + step * 0.7 + band * 2)
			p.Size = V(6.6, 4.5 + wave * 1.4, 0.2)
			put(p, turn(0, a, 0) * move(0, 13 + band * 3.4 + wave * 1.3, 30 - band * 1.5) * turn(0, wave * 0.14, wave * 0.06))
		end
	end
	for i, p in streaks do
		local k = (clock * 0.55 + i * 0.37) % 1.6
		local on = sky > 0.5 and k < 1 and not still
		p.Transparency = if on then 0.1 + k * 0.7 else 1
		if on then
			p.Color = glow:Lerp(WHITE, 0.6)
			local from = V(-20 + i * 9, 22, 27)
			put(p, CFrame.lookAt(from + V(-12, -13, 0) * k, from + V(-24, -26, 0)))
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	-- Полка: модели по одной за кадр, найденные по очереди подпрыгивают
	if not pet then
		fill(chestId, weak)
		local one = table.remove(waiting, 1)
		if one then
			local body = PetModel.new(one.id, 0.62, not one.found)
			local at = BASE * move(one.x, SHELF_Y, SHELF_Z - 0.1)
			body.model.Parent = folder
			PetModel.pose(body, at, 0, 0)
			table.insert(shelf, { body = body, at = at, found = one.found })
		end
	end
	local turnOf = math.floor(clock / 1.4) % math.max(#shelf, 1) + 1
	for i, one in shelf do
		if one.found and (i == turnOf or pet and landed > 0 and landed < 2) then
			local k = clock / 1.4 % 1
			PetModel.pose(one.body, one.at * move(0, math.abs(sin(k * pi * 2)) * 0.7, 0), clock + i, 1)
		elseif one.found and i == (turnOf - 2) % #shelf + 1 then
			PetModel.pose(one.body, one.at, clock + i, 0) -- прошлый прыгун встал на место
		end
	end
end)
