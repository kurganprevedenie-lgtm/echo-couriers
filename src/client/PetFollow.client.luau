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

type Pet = { body: any, shade: Part, position: Vector3, yaw: number, run: number, still: number, blink: number, snore: BillboardGui? }
type Crew = { scaredAt: number, crashes: number, root: BasePart, owner: Player, pets: { Pet }, pieces: { Instance }, links: { RBXScriptConnection } }
local crews: { [BasePart]: Crew } = {}

local SLEEP, SCARE = 9, 0.8 -- через сколько секунд засыпает, сколько пугается
local HOPS = { kvak = true, kubik = true, matreshik = true, kaktus = true, kislinka = true, glazur = true, lukovka = true, solya = true, pip = true, kudryash = true }

-- «Z z» над спящим.
local function snore(pet: Pet, on: boolean)
	if on == (pet.snore ~= nil) then
		return
	elseif pet.snore then
		pet.snore:Destroy()
		pet.snore = nil
		return
	end
	local first = pet.body.pieces[1].part
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.StudsOffsetWorldSpace, gui.AlwaysOnTop = "Snore", UDim2.fromOffset(60, 30), Vector3.new(1.2, 3.4, 0), true
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Size = 1, UDim2.fromScale(1, 1)
	label.Font, label.TextSize, label.Text, label.TextColor3, label.TextStrokeTransparency = Enum.Font.GothamBlack, 20, "Z z", Color3.fromRGB(235, 242, 255), 0.5
	label.Parent = gui
	gui.Parent = first
	pet.snore = gui
end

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
			table.insert(crew.pets, { shade = shade, body = body, position = crew.root.CFrame * SPOTS[i], yaw = 0, run = 0, still = 0, blink = i * 1.7 })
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
	local crew: Crew = { scaredAt = -9, crashes = root:GetAttribute("Crashes") or 0, root = root, owner = owner, pets = {}, pieces = {}, links = {} }
	crews[root] = crew
	crew.links = {
		owner:GetAttributeChangedSignal("Pets"):Connect(function() dress(crew) end),
		owner:GetAttributeChangedSignal("TryPets"):Connect(function() dress(crew) end), -- примерка, видна только себе
		owner:GetAttributeChangedSignal("TryTrail"):Connect(function() paint(crew) end),
		root:GetAttributeChangedSignal("Crashes"):Connect(function()
			local crashes = root:GetAttribute("Crashes") or 0
			if crashes > crew.crashes then
				crew.scaredAt = os.clock()
			end
			crew.crashes = crashes
		end),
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
		local happy = crew.root:GetAttribute("Empty") == true
		local scared = now - crew.scaredAt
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
			pet.still = if speed > 1.5 or happy or scared < SCARE then 0 else pet.still + dt
			local asleep = pet.still > SLEEP
			local up, turned = 0, 0
			if happy then -- посылку отдали: прыгает и кружится
				up, turned = math.abs(math.sin(now * 8 + i)) * 1.8, now * 6
			elseif scared < SCARE then -- удар: подскочил и дрожит
				up, turned = math.sin(scared / SCARE * math.pi) * 2.4, math.sin(now * 50) * 0.18
			elseif pet.body.floats then -- кто летает и плавает, тот плавно качается
				up, turned = math.sin(now * 3 + i) * 0.35, math.sin(now * 2.2 + i) * 0.16 * pet.run
			elseif HOPS[pet.body.model.Name] then -- прыгуны: редкие высокие прыжки
				up = math.abs(math.sin(now * 5.5 + i)) * 1.5 * math.min(pet.run, 1)
			else
				up = math.abs(math.sin(now * 9 + i)) * 0.6 * math.min(pet.run, 1)
			end
			if asleep then -- уснул: сел пониже и дышит
				up = math.sin(now * 1.6) * 0.08 - 0.12
			end
			PetModel.shut(pet.body, asleep or (scared >= SCARE and (now + pet.blink) % 3.7 < 0.12))
			snore(pet, asleep)
			pet.shade.CFrame = CFrame.new(pet.position.X, 0.3, pet.position.Z) * CFrame.Angles(0, 0, math.pi / 2) -- тень остаётся на полу
			PetModel.pose(pet.body, CFrame.new(pet.position + Vector3.new(0, up, 0)) * CFrame.Angles(0, pet.yaw + turned, 0), if asleep then now * 0.25 else now + i, if happy then 2 else pet.run)
		end
	end
end)
