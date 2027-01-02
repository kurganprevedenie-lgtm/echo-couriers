-- Мелочи у стен (klarik9107): травинки, камешки, листья, веточки. Где и какие, решает src/shared/Ground.luau: место всегда одно и то же.
-- Деталей постоянное число: когда камера отъехала, дальние переставляем вперёд. Ничего твёрдого, посреди дороги ничего нет.
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Ground = require(Shared:WaitForChild("Ground"))
local Pace = require(Shared:WaitForChild("Pace"))
local Flora = require(Shared:WaitForChild("Flora"))
local Forge = require(script.Parent:WaitForChild("MeshForge"))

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

-- Настоящие травинки, листья, камешки и веточки: когда сетки готовы, бруски больше не нужны.
local KITS: { [string]: { M: Enum.Material, size: number, make: (number) -> any } } = {
	tuft = { M = M.SmoothPlastic, size = 1, make = function(n) return Flora.bit("tuft", n) end },
	leaf = { M = M.SmoothPlastic, size = 1, make = function(n) return Flora.bit("leaf", n) end },
	twig = { M = M.Wood, size = 1, make = function(n) return Flora.bit("twig", n) end },
	stone = { M = M.Slate, size = 0.46, make = function(n) return Flora.rock(n + 20, 3, 0, nil) end },
	snow = { M = M.Snow, size = 0.8, make = function(n) return Flora.rock(n + 30, 3, 0, nil) end },
}
local real: { [string]: { { part: BasePart, mid: Vector3, full: Vector3 } } } = {}
local function ready(): boolean
	if Forge.off or not Config.Nature then
		return false
	end
	local all = true
	for name, kit in KITS do
		for n = 1, 2 do
			local key = `{name}{n}`
			if real[key] then continue end
			local part, mid = Forge.take(`litter_{key}`, function() return kit.make(n) end, function(p: MeshPart)
				p.Name, p.Material, p.CastShadow = "Litter", kit.M, false
			end, true, false, 0.6)
			if part and mid then
				real[key] = { { part = part, mid = mid, full = part.Size } }
			else
				all = false
			end
		end
	end
	return all
end
local function scatter(near: { { b: Ground.Bit, d: number } }, count: number)
	for _, p in parts do p:Destroy() end
	table.clear(parts)
	local used: { [string]: number } = {}
	for i = 1, math.min(#near, count) do
		local b = near[i].b
		local name = if KITS[b.kind] then b.kind else "snow"
		local key = `{name}{i % 2 + 1}`
		local pool = real[key]
		local n = (used[key] or 0) + 1
		used[key] = n
		if not pool[n] then
			local copy = pool[1].part:Clone()
			pool[n] = { part = copy, mid = pool[1].mid, full = pool[1].full }
		end
		local item = pool[n]
		local k = KITS[name].size * b.size
		item.part.Size, item.part.Color = item.full * k, Color3.fromRGB(b.r, b.g, b.b)
		item.part.CFrame = move(b.x, if name == "stone" or name == "snow" then 0.1 else 0.16, b.z) * turn(0, b.yaw, 0) * move(item.mid * k)
		item.part.Parent = folder
	end
	for key, pool in real do
		for n = (used[key] or 0) + 1, #pool do pool[n].part.Parent = nil end
	end
end

-- В «Ауле» за стенкой пропасть: мелочь лежит только там, где под ней есть земля. Каждое место проверяем один раз.
local solid: { [Ground.Bit]: boolean } = {}
local function stands(b: Ground.Bit): boolean
	if id ~= "aul" then
		return true
	end
	if solid[b] == nil then
		solid[b] = workspace:Raycast(V(b.x, 2, b.z), V(0, -3.5, 0)) ~= nil
	end
	return solid[b]
end

local function lay(at: Vector3, reach: number, count: number)
	local near = {}
	for _, b in bits do
		local d = (b.x - at.X) ^ 2 + (b.z - at.Z) ^ 2
		if d < reach * reach and stands(b) then
			table.insert(near, { b = b, d = d })
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	if ready() then
		scatter(near, count)
		return
	elseif not Forge.off and Config.Nature then
		last = V(9999, 0, 9999) -- сетки ещё делаются: скоро заглянем снова
	end
	while #parts < count do
		table.insert(parts, blank())
	end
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
	table.clear(solid)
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
		lay(at, tier.reach * Config.Distance, tier.litter)
	end
end)
