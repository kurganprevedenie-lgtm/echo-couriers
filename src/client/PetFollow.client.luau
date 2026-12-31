-- Питомцы бегут рядом с машиной, за машиной тянется купленный след. Только картинка: на езду и удары не влияет.
-- Кто надет, сервер пишет в атрибуты игрока Pets и Trail, поэтому в гонке видны и чужие питомцы.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local Shop = require(Shared:WaitForChild("Shop"))
local Level = require(Shared:WaitForChild("Level")) :: any
local PetTrip = require(Shared:WaitForChild("PetTrip"))
local Decor = require(Shared:WaitForChild("Decor"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local Pace = require(Shared:WaitForChild("Pace"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local SIZE = 1.15
local SPOTS = { Vector3.new(4.4, -1.5, 2.6), Vector3.new(-4.4, -1.5, 2.6) } -- справа и слева чуть позади

type Pet = { body: any, shade: Part, position: Vector3, yaw: number, run: number, still: number, blink: number, snore: BillboardGui?, trip: PetTrip.State, printAt: Vector3?, size: number }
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
			table.insert(crew.pets, { shade = shade, body = body, position = crew.root.CFrame * SPOTS[i], yaw = 0, run = 0, still = 0, blink = i * 1.7, trip = PetTrip.new(), printAt = nil, size = 1 })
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

local lastRoot, speedOf = {} :: { [BasePart]: Vector3 }, {} :: { [BasePart]: number }
local function remove(root: Instance)
	local crew = crews[root :: BasePart]
	if not crew then
		return
	end
	crews[root :: BasePart] = nil
	lastRoot[root :: BasePart], speedOf[root :: BasePart] = nil, nil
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

-- Что вокруг своей машины: раз в полсекунды, чужих питомцев в гонке это не касается ------------------------
local around = { at = 0, dark = 0, house = nil :: Vector3?, friend = nil :: Vector3?, lamp = nil :: Vector3?, card = nil :: Vector3? }
local pace, weak = Pace.new(), false
local function nearest(list: { Vector3 }, from: Vector3, most: number): Vector3?
	local best, found = most, nil
	for _, p in list do
		local d = math.sqrt((p.X - from.X) ^ 2 + (p.Z - from.Z) ^ 2)
		if d < best then
			best, found = d, p
		end
	end
	return found
end
local function middles(name: string, kind: string?): { Vector3 }
	local list = {}
	local folder = workspace:FindFirstChild(name)
	for _, m in if folder then folder:GetChildren() else {} do
		local p = if m:IsA("Model") and (not kind or m.Name == kind) then m:FindFirstChildWhichIsA("BasePart", true) else nil
		if p then
			table.insert(list, p.Position)
		end
	end
	return list
end
local function lookAround(from: Vector3)
	local echoes, cards = 0, {}
	for _, child in world:GetChildren() do
		if child:GetAttribute("Echo") then
			echoes += 1
		elseif child.Name == "Postcard" then
			local p = child:FindFirstChildWhichIsA("BasePart", true)
			if p then
				table.insert(cards, p.Position)
			end
		end
	end
	around.dark = Daylight.dark(Level.id, echoes / math.max(#Level.routes - 1, 1))
	around.card = nearest(cards, from, PetTrip.CARD)
	around.house = nearest(middles("Festive"), from, PetTrip.HOUSE + 8)
	around.friend = nearest(middles("Strollers"), from, PetTrip.FRIEND)
	local lamps = {}
	local known = Decor.known[Level.id]
	for _, s in if known then known.walls else {} do -- у будок светятся окошки
		if s.nook then
			local x, z = s.x - math.sin(s.yaw) * 3, s.z - math.cos(s.yaw) * 3
			if not Level.blocked(x, z, 1) then
				table.insert(lamps, Vector3.new(x, 0, z))
			end
		end
	end
	around.lamp = nearest(lamps, from, PetTrip.LAMP)
end
local function far(p: Vector3?, from: Vector3): number
	return if p then math.sqrt((p.X - from.X) ^ 2 + (p.Z - from.Z) ^ 2) else 1e3
end

-- Капли и следы на снегу: одни и те же детали по кругу.
local bits = Instance.new("Folder")
bits.Name = "PetBits"
bits.Parent = workspace
type Bit = { part: Part, born: number, from: Vector3, go: Vector3 }
local drops: { Bit }, prints: { Bit } = {}, {}
local dropAt, printNo = 0, 0
local function bit(list: { Bit }, most: number, n: number, size: Vector3, color: Color3): Bit
	local b = list[n % most + 1]
	if not b then
		local p = Instance.new("Part")
		p.Shape = if size.X == size.Y then Enum.PartType.Ball else Enum.PartType.Cylinder
		p.Size, p.Color, p.Material = size, color, Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = bits
		b = { part = p, born = 0, from = Vector3.zero, go = Vector3.zero }
		list[n % most + 1] = b
	end
	return b
end
local function moveBits(now: number)
	for _, b in drops do
		local age = now - b.born
		b.part.Transparency = math.clamp(age * 2 - 0.2, 0, 1)
		if age < 0.7 then
			b.part.CFrame = CFrame.new(b.from + b.go * age - Vector3.new(0, age * age * 14, 0))
		end
	end
	for _, b in prints do
		b.part.Transparency = math.clamp((now - b.born) / 7, 0.25, 1)
	end
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	weak = Pace.feed(pace, dt)
	moveBits(now)
	local rain, snow = world:GetAttribute("Rain") == true, world:GetAttribute("Fall") == "snow"
	for _, crew in crews do
		local frame = crew.root.CFrame
		local happy = crew.root:GetAttribute("Empty") == true
		local scared = now - crew.scaredAt
		local own = crew.owner == Players.LocalPlayer
		local went = if lastRoot[crew.root] then (frame.Position - lastRoot[crew.root]).Magnitude / math.max(dt, 1e-3) else 0
		lastRoot[crew.root] = frame.Position
		local quick = (speedOf[crew.root] or 0) + (math.min(went, 60) - (speedOf[crew.root] or 0)) * math.min(dt * 8, 1)
		speedOf[crew.root] = quick
		if own and #crew.pets > 0 and now > around.at then
			around.at = now + 0.5
			lookAround(frame.Position)
		end
		for i, pet in crew.pets do
			local kind = "run"
			if own then
				kind = PetTrip.step(pet.trip, { rain = rain, snow = snow, dark = around.dark, speed = quick, house = far(around.house, frame.Position), friend = far(around.friend, frame.Position), lamp = far(around.lamp, frame.Position), card = far(around.card, frame.Position), i = i }, dt)
			end
			if happy or scared < SCARE then
				kind = "run"
			end
			local wanted = frame * SPOTS[i]
			local face: Vector3? = nil -- на кого смотрит, пока стоит
			if kind == "hide" or kind == "moth" then
				local x, ahead = PetTrip.spot(kind, i, now)
				wanted = frame * Vector3.new(x, SPOTS[i].Y, -ahead)
			elseif kind == "hint" then
				face = around.card
			elseif kind == "play" and around.friend then
				face = around.friend
				local gapTo = around.friend - frame.Position
				local flat = Vector3.new(gapTo.X, 0, gapTo.Z)
				wanted = Vector3.new(around.friend.X, wanted.Y, around.friend.Z) - flat.Unit * 3
			elseif kind == "lamp" and around.lamp then
				wanted = Vector3.new(around.lamp.X + (i - 1.5) * 2.2, wanted.Y, around.lamp.Z)
			end
			if kind ~= "run" and kind ~= "hide" and Level.blocked(wanted.X, wanted.Z, 0.9) then
				wanted = frame * SPOTS[i]
			end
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
			if face and speed <= 3 then
				look = math.atan2(-(face.X - pet.position.X), -(face.Z - pet.position.Z))
			end
			pet.yaw += ((look - pet.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(dt * 9, 1)
			pet.still = if speed > 1.5 or happy or scared < SCARE or kind == "play" or kind == "moth" or kind == "cheer" then 0 else pet.still + dt
			local asleep = pet.still > SLEEP
			local up, turned = 0, 0
			if happy then -- посылку отдали: прыгает и кружится
				up, turned = math.abs(math.sin(now * 8 + i)) * 1.8, now * 6
			elseif scared < SCARE then -- удар: подскочил и дрожит
				up, turned = math.sin(scared / SCARE * math.pi) * 2.4, math.sin(now * 50) * 0.18
			elseif kind == "shake" then -- отряхивается, капли летят
				turned = math.sin(now * 42) * 0.3
				if not weak and now > dropAt then
					dropAt = now + 0.05
					printNo += 1
					local b = bit(drops, 12, printNo, Vector3.new(0.28, 0.28, 0.28), Color3.fromRGB(170, 220, 250))
					local w = printNo * 2.4
					b.born, b.from, b.go = now, pet.position + Vector3.new(0, 1.4, 0), Vector3.new(math.cos(w) * 5, 4.5, math.sin(w) * 5)
				end
			elseif kind == "cheer" then -- рядом дом, куда уже привезли посылку
				up, turned = math.abs(math.sin(now * 9 + i)) * 1.5, math.sin(now * 5 + i) * 0.7
			elseif kind == "moth" then
				up = math.max(math.sin(now * 5 + i * 2), 0) * 1.7
			elseif kind == "play" then
				up, turned = math.abs(math.sin(now * 6)) * 0.9, math.sin(now * 3) * 0.35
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
			if snow and not weak and own and not pet.body.floats and (not pet.printAt or (pet.position - pet.printAt).Magnitude > 1.7) then
				pet.printAt = pet.position
				printNo += 1
				local b = bit(prints, 26, printNo, Vector3.new(0.06, 0.55, 0.7), Color3.fromRGB(150, 172, 208))
				local side = if printNo % 2 == 0 then 0.35 else -0.35
				b.born = now
				b.part.CFrame = CFrame.new(pet.position.X, 0.24, pet.position.Z) * CFrame.Angles(0, pet.yaw, 0) * CFrame.new(side, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			pet.size += ((if kind == "hide" then 0.62 else 1) - pet.size) * math.min(dt * 8, 1) -- под машиной сжимается в комок
			if math.abs(pet.size - 1) < 0.01 then
				pet.size = 1
			end
			PetModel.shut(pet.body, asleep or (scared >= SCARE and (now + pet.blink) % 3.7 < 0.12))
			snore(pet, asleep)
			pet.shade.CFrame = CFrame.new(pet.position.X, 0.3, pet.position.Z) * CFrame.Angles(0, 0, math.pi / 2) -- тень остаётся на полу
			PetModel.pose(pet.body, CFrame.new(pet.position + Vector3.new(0, up, 0)) * CFrame.Angles(0, pet.yaw + turned, 0), if asleep then now * 0.25 else now + i, if happy then 2 else pet.run, pet.size)
		end
	end
end)
