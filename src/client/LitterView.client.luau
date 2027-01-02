-- Мелочи у стен (klarik9107): травинки, камешки, листья, веточки. Где и какие, решает src/shared/Ground.luau: место всегда одно и то же.
-- Деталей постоянное число: когда камера отъехала, дальние переставляем вперёд. Ничего твёрдого, посреди дороги ничего нет.
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Ground = require(Shared:WaitForChild("Ground"))
local Pace = require(Shared:WaitForChild("Pace"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local STEP = 9 -- на сколько studs камера отъедет, прежде чем переставим
local AWAY = move(0, -500, 0)
local phone = UserInput.TouchEnabled and not UserInput.MouseEnabled

local folder = Instance.new("Folder")
folder.Name = "LitterView"
local parts: { Part } = {}
local bits: { Ground.Bit } = {}
local id, wait, ticket = "", 0, 0
local last = V(9999, 0, 9999)
local pace = Pace.new()

local function blank(): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = AWAY
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	p.Parent = folder
	return p
end

local function put(n: number, b: Ground.Bit, size: Vector3, cf: CFrame, material: Enum.Material)
	local p = parts[n]
	p.Size, p.Material, p.Color = size, material, Color3.fromRGB(b.r, b.g, b.b)
	p.CFrame = move(b.x, 0.18, b.z) * turn(0, b.yaw, 0) * cf
end

local function lay(at: Vector3, reach: number)
	local near = {}
	for _, b in bits do
		local d = (b.x - at.X) ^ 2 + (b.z - at.Z) ^ 2
		if d < reach * reach then
			table.insert(near, { b = b, d = d })
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	local n = 0
	for _, item in near do
		local b, s = item.b, item.b.size
		local need = if b.kind == "tuft" then 3 else 1
		if n + need > #parts then
			break
		end
		if b.kind == "tuft" then
			for k = 1, 3 do
				put(n + k, b, V(0.16, 1.5 * s * (0.75 + k * 0.12), 0.34), turn(0, k * 2.1, 0) * turn(0.42, 0, 0) * move(0, 0.5 * s, 0), M.SmoothPlastic)
			end
		elseif b.kind == "stone" then
			put(n + 1, b, V(0.95, 0.6, 0.75) * s, move(0, 0.1, 0) * turn(0.2, 0, 0.15), M.Concrete)
		elseif b.kind == "leaf" then
			put(n + 1, b, V(0.85, 0.08, 0.5) * s, move(0, 0.1, 0) * turn(0.18, 0, 0.1), M.SmoothPlastic)
		elseif b.kind == "twig" then
			put(n + 1, b, V(1.9, 0.16, 0.16) * s, move(0, 0.08, 0) * turn(0, 0, 0.05), M.Wood)
		else
			put(n + 1, b, V(1.7, 0.7, 1.3) * s, CFrame.identity, M.Snow)
		end
		n += need
	end
	for i = n + 1, #parts do
		if parts[i].CFrame ~= AWAY then
			parts[i].CFrame = AWAY
		end
	end
end

local function build(count: number)
	ticket += 1
	local mine = ticket
	table.clear(bits)
	if count == 0 or not Ground.maps[id] then
		return
	end
	task.wait(1.5)
	local since = os.clock()
	local field = Ground.field(function()
		if os.clock() - since > 0.003 then
			task.wait()
			since = os.clock()
		end
	end)
	if mine ~= ticket then
		return
	end
	bits = Ground.litter(field)
	while #parts < count do
		table.insert(parts, blank())
	end
	last = V(9999, 0, 9999)
end

RunService.RenderStepped:Connect(function(dt)
	local weak = Pace.feed(pace, dt)
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 0.12
	if weak or world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	local tier = Config.tier(phone, false)
	if id ~= Level.id then
		id = Level.id
		task.spawn(build, tier.litter)
	end
	if #bits == 0 then
		return
	end
	local cam = workspace.CurrentCamera.CFrame
	local at = cam.Position
	if cam.LookVector.Y < -0.1 then
		at += cam.LookVector * (at.Y / -cam.LookVector.Y)
	end
	if (at - last).Magnitude > STEP and math.abs(at.X) < 300 and math.abs(at.Z) < 300 then
		last = at
		lay(at, tier.reach * Config.Distance)
	end
end)
