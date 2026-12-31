-- Праздник последней поездки на вид (klarik9107): пятна, прожекторы, шары, конфетти и подарки едут вместе с машиной.
-- Где что летит, решает src/shared/LastTrip.luau, из подарков выпрыгивают предметы из StreakModels.luau. Не твёрдое.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local LastTrip = require(Shared:WaitForChild("LastTrip"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local StreakModels = require(script.Parent:WaitForChild("StreakModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local pi, sin = math.pi, math.sin
local GOLD, WHITE = rgb(255, 210, 84), rgb(255, 255, 255)
local LOOK = turn(-0.6, 0, 0) -- лицом к камере

local folder = Instance.new("Folder")
folder.Name = "LastTrip"
type Flyer = { body: PetModel.Body, n: number, x: number, z: number, free: boolean }
local spots: { Part }, beams: { Part }, papers: { Part } = {}, {}, {}
local balloons: { Flyer }, gifts: { Flyer }, toys: { PetModel.Body } = {}, {}, {}
local id, look, clock, show, on = "", 0, 0, 0, false
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local center = Vector3.zero

local function piece(name: string, shape: Enum.PartType, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Material, p.Size = name, shape, material, V(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
for i = 1, LastTrip.SPOTS do
	spots[i] = piece("PartySpot", Enum.PartType.Cylinder, Enum.Material.Neon)
	spots[i].Transparency = 0.55
end
for i = 1, LastTrip.BEAMS do
	beams[i] = piece("PartyBeam", Enum.PartType.Cylinder, Enum.Material.Neon)
	beams[i].Transparency = 0.78
end
for i = 1, LastTrip.PAPERS do
	papers[i] = piece("PartyPaper", Enum.PartType.Block, Enum.Material.SmoothPlastic)
	papers[i].Size = V(1.1, 0.08, 0.7)
end

local function balloon(k: any, c: Color3)
	k.egg(0, 2.4, 0, 4.4, 5.2, 4.4, c)
	k.egg(-0.9, 3.6, 1.3, 1, 1.5, 0.8, c:Lerp(WHITE, 0.6))
	k.egg(0, -0.4, 0, 0.9, 0.7, 0.9, c)
	k.up(0, -2.8, 0, 4.4, 0.14, WHITE)
end
local function gift(k: any, c: Color3)
	k.box(0, 1.2, 0, 3, 2.4, 3, c)
	k.box(0, 1.2, 0, 3.08, 2.42, 0.7, GOLD)
	k.g("lid") k.box(0, 2.6, 0, 3.4, 0.6, 3.4, c:Lerp(WHITE, 0.3))
	k.egg(0, 3.2, 0, 1.6, 0.8, 1, GOLD)
	k.g("chute") k.egg(0, 8, 0, 6.4, 3, 6.4, c:Lerp(WHITE, 0.45))
	k.both(function(s) k.box(s * 1.5, 5.2, 0, 0.14, 5.2, 0.14, WHITE, turn(0, 0, -s * 0.34)) end)
end

local function hide()
	show = 0
	for _, list in { spots, beams, papers } do
		for _, p in list do
			p.Parent = nil
		end
	end
	for _, list in { balloons, gifts } do
		for _, f in list do
			f.body.model.Parent, f.n = nil, -1
		end
	end
	for _, b in toys do
		b.model.Parent = nil
	end
	folder.Parent = nil
end

local function make(name: string, build: (any) -> (), scale: number): PetModel.Body
	local body = PetModel.make(name, build, scale)
	for _, p in body.pieces do
		p.part.CastShadow = false
	end
	return body
end

-- Собираем один раз на карту, в предпоследней поездке, чтобы праздник начался без рывка.
local function build()
	hide()
	for _, list in { balloons, gifts } do
		for _, f in list do
			f.body.model:Destroy()
		end
		table.clear(list)
	end
	for _, b in toys do
		b.model:Destroy()
	end
	table.clear(toys)
	id = Level.id
	local function color(i: number): Color3
		local c = Streak.colors[id][(i - 1) % 5 + 1]
		return rgb(c[1], c[2], c[3])
	end
	for i, p in spots do
		p.Color = color(i)
	end
	for i, p in beams do
		p.Color = color(i):Lerp(WHITE, 0.35)
	end
	for i, p in papers do
		p.Color = if i % 6 == 0 then GOLD else color(i)
	end
	for i = 1, LastTrip.BALLOONS do
		balloons[i] = { body = make("PartyBalloon", function(k) balloon(k, color(i)) end, 1), n = -1, x = 0, z = 0, free = false }
	end
	for i = 1, LastTrip.GIFTS do
		gifts[i] = { body = make("PartyGift", function(k) gift(k, color(i + 1)) end, 1), n = -1, x = 0, z = 0, free = false }
		gifts[i].body.pivots = { lid = V(0, 2.6, -1.5), chute = V(0, 5, 0) } -- своя таблица: общая у всех питомцев
		toys[i] = make("PartyToy", function(k) StreakModels[id](k, color(i + 2)) end, 3)
	end
end

local function search()
	local found: BasePart? = nil
	local count = 0
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			if c:GetAttribute("Echo") then
				count += 1
			elseif not c:GetAttribute("UserId") then
				found = c
			end
		end
	end
	me = found
	on = found ~= nil and LastTrip.on(count, #Level.routes)
	if found and id ~= Level.id and LastTrip.on(count + 1, #Level.routes) then
		build()
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	look -= dt
	local shut = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	if look <= 0 and not shut then
		look = 0.35
		search()
	end
	local root = me
	if shut or not on or not root or id ~= Level.id then
		if folder.Parent then
			hide()
		end
		return
	end
	local soft = calm()
	clock += dt
	local at = V(root.Position.X, 0, root.Position.Z)
	center = if folder.Parent then center:Lerp(at, 1 - math.exp(-5 * dt)) else at
	folder.Parent = workspace
	show = math.min(show + dt / 1.2, 1)
	for i, p in spots do
		local x, z, size = LastTrip.spot(i, clock, show, soft)
		-- Каждое чуть выше соседа: пятна не мигают там, где легли друг на друга.
		p.Size = V(0.06, size, size)
		p.CFrame = move(center.X + x, 0.42 + i * 0.012, center.Z + z) * turn(0, 0, pi / 2)
		p.Parent = if weak and i % 2 == 0 then nil else folder
	end
	for i, p in beams do
		local x, z, roll, pitch = LastTrip.beam(i, clock, soft)
		p.Size = V(46 * show, 2.6, 2.6)
		p.CFrame = move(center.X + x, 0, center.Z + z) * turn(pitch, 0, roll) * move(0, 23 * show, 0) * turn(0, 0, pi / 2)
		p.Parent = if weak then nil else folder
	end
	for i, p in papers do
		local x, y, z = LastTrip.paper(i, clock, soft)
		local spin = if soft then 0 else clock * 3 + i
		p.CFrame = move(center.X + x, y, center.Z + z) * turn(spin, i, spin * 0.7)
		p.Parent = if weak and i % 2 == 0 then nil else folder
	end
	for i, f in balloons do
		local n, age = LastTrip.balloon(i, clock)
		if n ~= f.n then -- новый взлёт: место запоминаем, шар за машиной не едет
			local x, z = LastTrip.place(i, n)
			f.n, f.x, f.z = n, center.X + x, center.Z + z
		end
		local y, size = LastTrip.rise(age)
		if size > 0.03 and not (weak and i % 2 == 0) then
			PetModel.place(f.body, move(f.x + (if soft then 0 else sin(clock + i)), y, f.z) * turn(0, 0, if soft then 0 else sin(clock * 1.6 + i) * 0.12), {}, size)
			f.body.model.Parent = folder
		else
			f.body.model.Parent = nil
		end
	end
	for i, f in gifts do
		local n, y, open, size = LastTrip.gift(i, clock)
		if n ~= f.n then
			local x, z = LastTrip.place(i + 3, n)
			f.n, f.x, f.z = n, center.X + x * 0.6, center.Z + z * 0.6
			f.free = not Level.blocked(f.x, f.z, 2)
		end
		local toy = toys[i]
		if size > 0.03 and f.free and not weak then
			local swing = if soft or open > 0 then 0 else sin(clock * 2 + i) * 0.16
			PetModel.place(f.body, move(f.x, y + 0.4, f.z) * turn(0, i * 0.7, swing), {
				lid = move(0, open * 3, -open * 2.4) * turn(-open * 1.4, 0, 0),
				chute = move(0, -open * 60, 0), -- парашют прячем под землёй
			}, size)
			f.body.model.Parent = folder
			local hop = if soft then 0 else math.abs(sin(clock * 5)) * 0.8
			if open > 0.1 then
				PetModel.place(toy, move(f.x, 1.4 + open * 3.4 + hop, f.z) * LOOK, {}, open * size)
				toy.model.Parent = folder
			else
				toy.model.Parent = nil
			end
		else
			f.body.model.Parent, toy.model.Parent = nil, nil
		end
	end
end)
