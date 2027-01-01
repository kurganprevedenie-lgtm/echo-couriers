-- Живая дорога на вид (klarik9107): цветная дорожка за машиной и огромные предметы карты по бокам. На рывке всё выше, от удара разом прячется.
-- Числа src/shared/RoadMagic.luau, предметы те же, что в StreakModels.luau, только в четыре раза больше.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMotion = require(Shared:WaitForChild("CarMotion"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local RoadMagic = require(Shared:WaitForChild("RoadMagic"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
local StreakModels = require(script.Parent:WaitForChild("StreakModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local SCALE = 4.2
local LOOK = turn(-0.6, 0, 0) -- лицом к камере: она смотрит сверху с юга

local folder = Instance.new("Folder")
folder.Name = "RoadMagic"
type Pad = { part: Part, age: number, at: CFrame, dash: boolean, size: Vector3 }
type Sprout = { body: PetModel.Body, age: number, x: number, z: number }
local pads: { Pad } = {}
local sprouts: { Sprout } = {}
local colors: { Color3 } = {}
local id, look, row, stem, count, bloom = "", 0, 0, 0, 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local last, crashes = Vector3.zero, 0

for i = 1, RoadMagic.ROWS * 2 do
	local p = Instance.new("Part")
	p.Name, p.Material = "RoadPad", Enum.Material.Neon
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	pads[i] = { part = p, age = math.huge, at = CFrame.identity, dash = false, size = Vector3.one }
end

local function hide()
	for _, p in pads do
		p.age, p.part.Parent = math.huge, nil
	end
	for _, s in sprouts do
		s.age, s.body.model.Parent = math.huge, nil
	end
end

local function build()
	hide()
	for _, s in sprouts do
		s.body.model:Destroy()
	end
	table.clear(sprouts)
	id = Level.id
	for i, c in Streak.colors[id] do
		colors[i] = Color3.fromRGB(c[1], c[2], c[3])
	end
	local kind = RoadMagic.tile[id]
	for _, p in pads do
		p.part.Shape = if kind == "disc" then Enum.PartType.Cylinder else Enum.PartType.Block
		p.size = if kind == "disc" then V(0.14, 2.5, 2.5) elseif kind == "gem" then V(2, 0.14, 2) else V(1.5, 0.14, 2.9)
	end
	for i = 1, RoadMagic.SPROUTS do
		local color = colors[(i - 1) % 5 + 1]
		local body = PetModel.make("RoadSprout", function(k)
			StreakModels[id](k, color)
		end, SCALE)
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		table.insert(sprouts, { body = body, age = math.huge, x = 0, z = 0 })
	end
end

local function search()
	local found: BasePart? = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") then
			found = c
		end
	end
	if found ~= me then
		hide() -- не переносим огни прошлой поездки под нового робота
		row, stem = 0, 0
		if found then
			last, crashes = found.Position, found:GetAttribute("Crashes") or 0
		end
	end
	me = found
end

-- Новый ряд плиток за машиной: левая и правая.
local function lay(at: Vector3, yaw: number, dash: boolean)
	local kind = RoadMagic.tile[id]
	for _, s in { -1, 1 } do
		count = count % #pads + 1
		local p = pads[count]
		p.age, p.dash = 0, dash
		p.part.Color = colors[(count + 1) // 2 % 5 + 1]
		local spot = move(at.X, 0.4, at.Z) * turn(0, yaw, 0) * move(s * RoadMagic.SIDE * (if dash then 1.5 else 1), 0, RoadMagic.BACK)
		p.at = spot * (if kind == "disc" then turn(0, 0, math.pi / 2) elseif kind == "gem" then turn(0, math.pi / 4, 0) else turn(0, -s * 0.5, 0))
	end
end

local function grow(at: Vector3, yaw: number)
	bloom += 1
	local s = sprouts[bloom % #sprouts + 1]
	local spot = move(at.X, 0, at.Z) * turn(0, yaw, 0) * move((if bloom % 2 == 0 then 1 else -1) * RoadMagic.AWAY, 0, RoadMagic.BACK)
	if Level.blocked(spot.X, spot.Z, 2.2) then
		return -- там стена
	end
	s.age, s.x, s.z = 0, spot.X, spot.Z
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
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
	local soft = calm()
	local root = me
	if not root or not root.Parent or root:GetAttribute("Empty") then
		hide() -- доставка завершена: след исчезает сразу
		row, stem = 0, 0
		return
	end
	if root and root.Parent then
		local p = root.Position
		local step = V(p.X - last.X, 0, p.Z - last.Z).Magnitude
		last = p
		local hits = root:GetAttribute("Crashes") or 0
		if hits > crashes then -- удар: всё разом прячется
			for _, pad in pads do
				pad.age = math.max(pad.age, RoadMagic.LIFE - 0.3)
			end
			for _, s in sprouts do
				s.age = math.max(s.age, RoadMagic.STAY - 0.35)
			end
		end
		crashes = hits
		if step < RoadMagic.JUMP and p.Y < 2.2 and not root:GetAttribute("Empty") then -- в полёте над кратером дороги под колёсами нет
			row += step
			stem += step
			local yaw = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z)
			if row >= RoadMagic.STEP * (if weak then 2 else 1) then
				row = 0
				lay(p, yaw, CarMotion.dashing(CarLook.motion(root, 0)))
			end
			if stem >= RoadMagic.EVERY and not weak then
				stem = 0
				grow(p, yaw)
			end
		end
	end
	for _, pad in pads do
		if pad.age < RoadMagic.LIFE then
			pad.age += dt
			local size, y = RoadMagic.pad(pad.age, pad.dash, soft)
			if size > 0.02 then
				pad.part.Size = pad.size * size * 0.8
				pad.part.CFrame = pad.at + V(0, y, 0)
				pad.part.Transparency = 0.35 + 0.45 * math.clamp(pad.age / RoadMagic.LIFE, 0, 1)
				pad.part.Parent = folder
			else
				pad.part.Parent = nil
			end
		end
	end
	for i, s in sprouts do
		if s.age < RoadMagic.STAY then
			s.age += dt
			local size, spin = RoadMagic.sprout(s.age, soft)
			if size > 0.03 then
				PetModel.place(s.body, move(s.x, 2.8 * size, s.z) * turn(0, spin, 0) * LOOK * turn(0, 0, if soft then 0 else math.sin(s.age * 5 + i) * 0.14), {}, size)
				s.body.model.Parent = folder
			else
				s.body.model.Parent = nil
			end
		end
	end
end)
