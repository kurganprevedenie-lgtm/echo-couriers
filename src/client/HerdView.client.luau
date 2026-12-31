-- Неоновая стая на вид (klarik9107): рывок, и по бокам машины бегут четыре светящихся зверя карты, из-под лап летят искры.
-- Кто и как бежит, решает src/shared/Herd.luau. Не твёрдые, на езду не влияют.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMotion = require(Shared:WaitForChild("CarMotion"))
local Herd = require(Shared:WaitForChild("Herd"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local WHITE = rgb(255, 255, 255)
local folder = Instance.new("Folder")
folder.Name = "Herd"

local herd: { PetModel.Body } = {}
local sparks: { Part } = {}
for i = 1, Herd.SPARKS do
	local p = Instance.new("Part")
	p.Name, p.Material, p.Size = "HerdSpark", Enum.Material.Neon, V(0.5, 0.5, 0.5)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	sparks[i] = p
end
local id, look, clock, age = "", 0, 0, math.huge
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local dashing = false
local yaw = 0

local function hide()
	age = math.huge
	for _, b in herd do
		b.model.Parent = nil
	end
	for _, p in sparks do
		p.Parent = nil
	end
end

local function cast(): { string }
	if Herd.guests[id] then
		return Herd.guests[id]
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

local function build()
	hide()
	for _, b in herd do
		b.model:Destroy()
	end
	table.clear(herd)
	id = Level.id
	for i, name in Herd.who(cast()) do
		local c = Streak.colors[id][(i - 1) % 5 + 1]
		local tone = rgb(c[1], c[2], c[3])
		local body = PetModel.new(name, Herd.SIZE)
		body.model.Name = "HerdBeast"
		for _, p in body.pieces do
			p.part.CastShadow = false
			if not p.eye then
				-- Весь зверь одного цвета, а тёмное и светлое чуть отличаются: видно лапы и мордочку.
				local own = p.part.Color
				local light = (own.R + own.G + own.B) / 3
				p.part.Material = Enum.Material.Neon
				p.part.Color = tone:Lerp(if light > 0.5 then WHITE else rgb(20, 16, 50), math.abs(light - 0.5) * 0.7)
			end
		end
		herd[i] = body
	end
	for i, p in sparks do
		local c = Streak.colors[id][i % 5 + 1]
		p.Color = rgb(c[1], c[2], c[3])
	end
end

local function search()
	me = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") and not c:GetAttribute("UserId") then
			me = c
		end
	end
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
		build()
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local root = me
	if not root or not root.Parent then
		hide()
		return
	end
	local fast = CarMotion.dashing(CarLook.motion(root, 0))
	local ahead = root.CFrame.LookVector
	local now = math.atan2(-ahead.X, -ahead.Z)
	if fast and not dashing and age > Herd.LONG then
		age, yaw = 0, now
	end
	dashing = fast
	if age > Herd.LONG then
		if age < math.huge then
			hide()
		end
		return
	end
	age += dt
	-- Машина повернула, стая поворачивает следом, а не мгновенно.
	yaw += ((now - yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-6 * dt))
	local soft = calm()
	local base = move(root.Position.X, 0.3, root.Position.Z) * turn(0, yaw, 0)
	for i, b in herd do
		local x, back, hop, grow = Herd.pose(i, age, soft)
		if x and grow > 0.03 and not (weak and i > 2) then
			b.model.Parent = folder
			PetModel.pose(b, base * move(x, hop, back) * turn(if soft then 0 else 0.12 - hop * 0.16, 0, 0), clock + i, 2, grow)
		else
			b.model.Parent = nil
		end
	end
	for i, p in sparks do
		local x, back, y, size = Herd.spark(i, age)
		if size > 0.05 and not weak and not soft then
			p.Size, p.CFrame = V(size, size, size), base * move(x, y, back) * turn(clock * 8, i, 0)
			p.Parent = folder
		else
			p.Parent = nil
		end
	end
end)
