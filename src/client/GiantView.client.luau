-- Гиганты на вид (klarik9107): после доставки над машиной перелетает огромный питомец карты с цветным хвостом, внизу бежит его тень.
-- Кто и как прыгает, решает src/shared/Giants.luau, модели из PetModel.luau. Не твёрдый, на езду не влияет.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Giants = require(Shared:WaitForChild("Giants"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CONFETTI = require(script.Parent:WaitForChild("Confetti"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local folder = Instance.new("Folder")
folder.Name = "Giants"

local function piece(name: string, shape: Enum.PartType, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Material = name, shape, V(1, 1, 1), material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
local tail: { Part }, bits: { Part }, rings: { Part } = {}, {}, {}
for i = 1, Giants.TAIL do
	tail[i] = piece("GiantTail", Enum.PartType.Ball, Enum.Material.Neon)
end
for i = 1, Giants.BITS * 2 do
	bits[i] = piece("GiantBit", Enum.PartType.Block, Enum.Material.SmoothPlastic)
end
for i = 1, 2 do
	rings[i] = piece("GiantRing", Enum.PartType.Cylinder, Enum.Material.Neon)
end
local shade = piece("GiantShade", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic)
shade.Color, shade.Transparency = Color3.new(0, 0, 0), 0.6

local body: PetModel.Body? = nil
local ready, id = "", ""
local clock, look, age, dir = 0, 0, math.huge, 1
local center = Vector3.zero
local splashed = 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local link: RBXScriptConnection? = nil

local function hide()
	age = math.huge
	if body then
		body.model.Parent = nil
	end
	for _, list in { tail, bits, rings } do
		for _, p in list do
			p.Parent = nil
		end
	end
	shade.Parent = nil
end

-- Питомцы карты от обычных к легендарному.
local function cast(): { string }
	if Giants.guests[id] then
		return Giants.guests[id]
	end
	local list = {}
	for _, rarity in Pets.RARITIES do
		for _, pet in Pets.list do
			if pet.map == id and pet.rarity == rarity then
				table.insert(list, pet.id)
			end
		end
	end
	return list
end

-- Собираем заранее, пока игрок едет: в момент доставки ничего не дёрнется.
local function prepare(trip: number)
	local who = Giants.who(cast(), trip, #Level.routes)
	local key = `{id} {who} {trip}`
	if ready == key or age < Giants.LONG + Giants.SPLASH then
		return
	end
	ready = key
	if body then
		body.model:Destroy()
	end
	local new = PetModel.new(who, Giants.size(trip, #Level.routes))
	new.model.Name = "Giant"
	local c = Giants.tint[id]
	for _, p in new.pieces do
		p.part.CastShadow = false
		if c and not p.eye then
			p.part.Color = p.part.Color:Lerp(Color3.fromRGB(c[1], c[2], c[3]), 0.68)
		end
	end
	body = new
end

local function start(at: Vector3)
	hide()
	if not body then
		return
	end
	age, splashed = 0, 0
	center, dir = V(at.X, 0, at.Z), if at.X > 0 then -1 else 1
	local colors = (CONFETTI :: any)[id][1]
	for i, p in bits do
		p.Color = colors[i % #colors + 1]
	end
	for i, p in tail do
		local t = Streak.colors[id][(i - 1) % 5 + 1]
		p.Color = Color3.fromRGB(t[1], t[2], t[3])
	end
	rings[1].Color, rings[2].Color = tail[1].Color, tail[2].Color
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
	if found then
		prepare(math.min(count + 1, #Level.routes))
	end
	if found == me then
		return
	end
	me = found
	if link then
		link:Disconnect()
		link = nil
	end
	if found then
		local root = found
		link = root:GetAttributeChangedSignal("Empty"):Connect(function()
			if root:GetAttribute("Empty") then
				start(root.Position)
			end
		end)
	end
end

local function place(p: Giants.Pose): CFrame
	return move(center) * move(p.x * dir, p.y, p.z)
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			hide()
			folder.Parent = nil
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		hide()
		id = Level.id
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local giant = body
	if age > Giants.LONG + Giants.SPLASH or not giant then
		if age < math.huge then
			hide()
		end
		return
	end
	age += dt
	local soft = calm()
	local pose = Giants.pose(age, not soft)
	if pose then
		giant.model.Parent = folder
		-- Питомец смотрит в -Z: разворачиваем по ходу прыжка и чуть лицом к камере. Крутится вокруг своей середины.
		local mid = 1.5 * giant.scale * pose.grow
		local at = place(pose) * turn(0, -dir * (math.pi / 2 + 0.45), 0) * move(0, mid, 0) * turn(pose.pitch, 0, pose.roll) * move(0, -mid, 0)
		PetModel.pose(giant, at, clock, 2, pose.grow)
		local wide = 7 + pose.y * 0.25
		shade.Size, shade.CFrame = V(0.05, wide, wide * 1.3), move(center.X + pose.x * dir, 0.4, center.Z + pose.z) * turn(0, 0, math.pi / 2)
		-- В «Деревне» тень спутают с грязью.
		shade.Parent = if pose.y > -2 and not weak and id ~= "village" then folder else nil
	else
		giant.model.Parent, shade.Parent = nil, nil
	end
	for i, p in tail do
		local back = Giants.pose(age - i * 0.06, false)
		p.Parent = if back and age <= Giants.LONG and not weak then folder else nil
		if back then
			local size = 3.8 - i * 0.36
			p.Size = V(size, size, size)
			p.CFrame = place(back) * move(0, 3.5 + math.sin(clock * 9 + i) * (if soft then 0 else 0.8), 0)
		end
	end
	local first, second = Giants.splashes()
	for n, moment in { first, second } do
		local since = age - moment
		if since >= 0 and splashed < n then
			splashed = n
			if n == 1 then
				SoundFx.hopUp()
			else
				SoundFx.bump()
			end
		end
		local spot = Giants.pose(moment, false) :: Giants.Pose
		local root = move(center.X + spot.x * dir, 0, center.Z + spot.z)
		for i = 1, Giants.BITS do
			local p = bits[(n - 1) * Giants.BITS + i]
			local x, y, z, size = Giants.bit(i, since)
			p.Parent = if x and not (weak and i % 2 == 0) then folder else nil
			if x then
				p.Size = V(size, size, size)
				p.CFrame = root * move(x, y, z) * turn(since * 6 + i, i, since * 4)
			end
		end
		local ring = rings[n]
		local k = since / Giants.SPLASH
		ring.Parent = if k >= 0 and k <= 1 and not weak then folder else nil
		if ring.Parent then
			local wide = 5 + 19 * k
			ring.Size, ring.Transparency = V(0.06, wide, wide), (if soft then 0.7 else 0.35) + (if soft then 0.3 else 0.65) * k
			ring.CFrame = root * move(0, 0.44, 0) * turn(0, 0, math.pi / 2)
		end
	end
end)
