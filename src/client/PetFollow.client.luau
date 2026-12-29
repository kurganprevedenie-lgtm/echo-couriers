-- Питомцы бегут рядом с машиной, за машиной тянется купленный след. Только картинка: на езду и удары не влияет.
-- Кто надет, сервер пишет в атрибуты игрока Pets и Trail, поэтому в гонке видны и чужие питомцы.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local Shop = require(Shared:WaitForChild("Shop"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local SIZE = 1.15
local SPOTS = { Vector3.new(4.4, -1.5, 2.6), Vector3.new(-4.4, -1.5, 2.6) } -- справа и слева чуть позади

type Pet = { body: any, shade: Part, position: Vector3, yaw: number, run: number }
type Crew = { root: BasePart, owner: Player, pets: { Pet }, pieces: { Instance }, links: { RBXScriptConnection } }
local crews: { [BasePart]: Crew } = {}

local function dress(crew: Crew)
	for _, pet in crew.pets do
		pet.body.model:Destroy()
		pet.shade:Destroy()
	end
	table.clear(crew.pets)
	for i, id in string.split(crew.owner:GetAttribute("TryPets") or crew.owner:GetAttribute("Pets") or "", ",") do
		if SPOTS[i] and PetModel.has(id) then
			local body = PetModel.new(id, SIZE)
			for _, piece in body.pieces do
				piece.part.CastShadow = false
			end
			body.model.Parent = world
			local shade = CarLook.shade(world, 2.6)
			table.insert(crew.pets, { shade = shade, body = body, position = crew.root.CFrame * SPOTS[i], yaw = 0, run = 0 })
		end
	end
end

local function paint(crew: Crew)
	for _, piece in crew.pieces do
		piece:Destroy()
	end
	table.clear(crew.pieces)
	local colors = Shop.trails[crew.owner:GetAttribute("TryTrail") or crew.owner:GetAttribute("Trail") or ""]
	if not colors then
		return
	end
	local ends = {}
	for i, x in { -1.6, 1.6 } do
		local a = Instance.new("Attachment")
		a.Position = Vector3.new(x, -1.2, 1.8)
		a.Parent = crew.root
		ends[i] = a
	end
	local points = {}
	for i, c in colors do
		points[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), Color3.fromRGB(c[1], c[2], c[3]))
	end
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = ends[1], ends[2]
	trail.Color = ColorSequence.new(points)
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Lifetime, trail.LightEmission, trail.MinLength = 0.9, 0.6, 0.2
	trail.Parent = crew.root
	crew.pieces = { ends[1], ends[2], trail }
end

local function remove(root: Instance)
	local crew = crews[root :: BasePart]
	if not crew then
		return
	end
	crews[root :: BasePart] = nil
	for _, link in crew.links do
		link:Disconnect()
	end
	for _, pet in crew.pets do
		pet.body.model:Destroy()
		pet.shade:Destroy()
	end
	for _, piece in crew.pieces do
		piece:Destroy()
	end
end

local function add(root: Instance)
	if root.Name ~= "Robot" or not root:IsA("BasePart") or root:GetAttribute("Echo") then
		return
	end
	local id = root:GetAttribute("UserId")
	local owner = if id then Players:GetPlayerByUserId(id) else Players.LocalPlayer
	if not owner then
		return
	end
	local crew: Crew = { root = root, owner = owner, pets = {}, pieces = {}, links = {} }
	crews[root] = crew
	crew.links = {
		owner:GetAttributeChangedSignal("Pets"):Connect(function() dress(crew) end),
		owner:GetAttributeChangedSignal("TryPets"):Connect(function() dress(crew) end), -- примерка, видна только себе
		owner:GetAttributeChangedSignal("TryTrail"):Connect(function() paint(crew) end),
		owner:GetAttributeChangedSignal("Trail"):Connect(function() paint(crew) end),
	}
	dress(crew)
	paint(crew)
end
world.ChildAdded:Connect(add)
-- Соперники в гонке лежат прямо в workspace и подписаны номером игрока.
workspace.ChildAdded:Connect(function(child)
	if child:GetAttribute("UserId") then
		add(child)
	end
end)
workspace.ChildRemoved:Connect(remove)
world.ChildRemoved:Connect(remove) -- взорвалась или убрана: питомцы прячутся вместе с машиной
for _, child in world:GetChildren() do
	add(child)
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	for _, crew in crews do
		local frame = crew.root.CFrame
		for i, pet in crew.pets do
			local wanted = frame * SPOTS[i]
			local gap = wanted - pet.position
			if gap.Magnitude > 30 then -- новая поездка: сразу на место
				pet.position, gap = wanted, Vector3.zero
			end
			local step = gap * (1 - math.exp(-7 * dt))
			pet.position += step
			local speed = step.Magnitude / math.max(dt, 1e-3)
			pet.run += (math.min(speed / 12, 2) - pet.run) * math.min(dt * 8, 1)
			-- На ходу смотрит, куда бежит, стоя смотрит туда же, куда машина.
			local look = if speed > 3 then math.atan2(-gap.X, -gap.Z) else math.atan2(-frame.LookVector.X, -frame.LookVector.Z)
			pet.yaw += ((look - pet.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(dt * 9, 1)
			local hop = math.abs(math.sin(now * 9 + i)) * 0.7 * math.min(pet.run, 1)
			pet.shade.CFrame = CFrame.new(pet.position.X, 0.3, pet.position.Z) * CFrame.Angles(0, 0, math.pi / 2) -- тень остаётся на полу
			PetModel.pose(pet.body, CFrame.new(pet.position + Vector3.new(0, hop, 0)) * CFrame.Angles(0, pet.yaw, 0), now + i, pet.run)
		end
	end
end)
