-- Живность карт в новом облике (klarik9107). Куры, чайки, голуби, журавли, рыбы, киты, дельфины и бабочки живут в MapLife, коровы и куры фермы
-- в VillageScenery. Те файлы не трогаем: находим фигурку по размерам деталей, прячем и каждый кадр ставим на её место сетку из Fauna.
-- Летают, бегают и клюют они ровно как раньше: мы повторяем движение их деталей. Нет сеток: остаются прежние фигурки.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local PetModel = require(Shared:WaitForChild("PetModel"))
local Beasts = require(script.Parent:WaitForChild("Beasts"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, sin, pi = Vector3.new, CFrame.new, CFrame.Angles, math.sin, math.pi

local folder = Instance.new("Folder")
folder.Name = "CloakView"
-- k: масштаб фигурки в MapLife. parts: у какой группы какая деталь ведёт (её размер и место в фигурке до масштаба).
-- size: во сколько раз наша сетка больше их единицы. shift, yaw: как она сидит в фигурке.
type Look = { map: string, k: number, kind: (Color3) -> number, name: string, size: number, shift: Vector3, yaw: number, parts: { [string]: { Vector3 } }, tint: boolean?, body: string? }
local function one(n: number): (Color3) -> number
	return function() return n end
end
local LOOKS: { Look } = {
	{ map = "village", k = 0.85, name = "hen", kind = function(c) return if c.G > 0.8 then 2 else 1 end, size = 1.72, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(1.3, 1.3, 1.8), V(0, 1.2, 0) }, head = { V(0.75, 0.8, 0.75), V(0, 2.05, -0.8) }, wingL = { V(0.25, 0.8, 1.1), V(-0.68, 1.25, 0.1) }, wingR = { V(0.25, 0.8, 1.1), V(0.68, 1.25, 0.1) } } },
	{ map = "moscow", k = 1.2, name = "flyer", kind = one(1), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(0.7, 0.6, 1.5), V(0, 0, 0) }, wingL = { V(1.6, 0.12, 0.8), V(-0.9, 0.1, 0) }, wingR = { V(1.6, 0.12, 0.8), V(0.9, 0.1, 0) } } },
	{ map = "iceport", k = 1.2, name = "flyer", kind = one(2), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(0.7, 0.6, 1.6), V(0, 0, 0) }, wingL = { V(1.8, 0.12, 0.7), V(-1, 0.1, 0) }, wingR = { V(1.8, 0.12, 0.7), V(1, 0.1, 0) } } },
	{ map = "volcano", k = 1.2, name = "flyer", kind = one(3), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(0.8, 0.7, 1.6), V(0, 0, 0) }, wingL = { V(1.7, 0.12, 0.9), V(-0.95, 0.1, 0) }, wingR = { V(1.7, 0.12, 0.9), V(0.95, 0.1, 0) } } },
	{ map = "airport", k = 1.5, name = "flyer", kind = one(4), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(0.7, 0.6, 1.9), V(0, 0, 0) }, wingL = { V(2.2, 0.12, 0.9), V(-1.2, 0.1, 0) }, wingR = { V(2.2, 0.12, 0.9), V(1.2, 0.1, 0) } } },
	{ map = "abyss", k = 0.9, name = "fish", kind = one(1), size = 0.8, shift = V(0, 0, 0.1), yaw = pi / 2, tint = true, parts = { body = { V(0.55, 0.95, 1.6), V(0, 0, 0) }, tail = { V(0.16, 1, 0.7), V(0, 0, 1) } } },
	{ map = "abyss", k = 6, name = "whale", kind = one(1), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(3.6, 3, 8), V(0, 0, 0) }, tail = { V(1.3, 1.1, 3), V(0, 0.1, 4.2) } } },
	{ map = "volcano", k = 2.2, name = "whale", kind = one(2), size = 1, shift = V(0, 0, 0), yaw = 0, parts = { body = { V(1.1, 1.1, 3.4), V(0, 0, 0) } } },
	{ map = "", k = 1, name = "butterfly", kind = one(1), size = 1, shift = V(0, 0, 0), yaw = 0, tint = true, parts = { body = { V(0.22, 0.22, 1.1), V(0, 0, 0) }, wingL = { V(1.1, 0.08, 1), V(-0.62, 0, -0.25) }, wingR = { V(1.1, 0.08, 1), V(0.62, 0, -0.25) } } },
}
type Cloak = { model: Instance, body: any, lead: { [string]: { part: BasePart, off: CFrame } }, k: number, seat: CFrame, ready: boolean, n: number }
type Farm = { body: any, at: Vector3, yaw: number, name: string, n: number, old: { BasePart } }
local cloaks: { Cloak } = {}
local farm: { Farm } = {}
local known: { [Instance]: boolean } = {}
local hidden: { BasePart } = {}
local id, wait, ticks, clock = "", 1, 0, 0

local function blank(scale: number): any
	local body: any = PetModel.make("Cloak", function() end, scale)
	body.model.Parent = folder
	return body
end
local function hide(p: BasePart)
	if p.Transparency < 1 then
		p:SetAttribute("Was", p.Transparency)
		p.Transparency = 1
		table.insert(hidden, p)
	end
end
local function clear()
	for _, c in cloaks do
		c.body.gone = true
		c.body.model:Destroy()
	end
	for _, f in farm do
		f.body.gone = true
		f.body.model:Destroy()
	end
	for _, p in hidden do
		p.Transparency = (p:GetAttribute("Was") :: number?) or 0
	end
	table.clear(cloaks) table.clear(farm) table.clear(known) table.clear(hidden)
end

local function wrap(model: Instance)
	for _, look in LOOKS do
		if look.map ~= "" and look.map ~= id then continue end
		local lead: { [string]: { part: BasePart, off: CFrame } } = {}
		for _, group in { "body", "head", "tail", "wingL", "wingR" } do
			local spec = look.parts[group]
			if not spec then continue end
			for _, p in model:GetChildren() do
				if p:IsA("BasePart") and (p.Size - spec[1] * look.k).Magnitude < 0.02 * look.k then
					local base = lead.body
					local side = if base then (base.part.CFrame * base.off):PointToObjectSpace(p.Position).X else 0
					if group == "body" or spec[2].X == 0 or side * spec[2].X > 0 then
						lead[group] = { part = p, off = move(-spec[2] * look.k) }
						break
					end
				end
			end
		end
		local full = true
		for group in look.parts do
			full = full and lead[group] ~= nil
		end
		if not full then continue end
		local paint = (lead.wingL or lead.body).part.Color
		local cloak: Cloak = { model = model, body = blank(look.k * look.size), lead = lead, k = look.k, seat = move(look.shift * look.k) * turn(0, look.yaw, 0), ready = false, n = #cloaks + 1 }
		table.insert(cloaks, cloak)
		Beasts.dress(cloak.body, look.name, look.kind(lead.body.part.Color), function()
			cloak.ready = true
			for _, p in model:GetChildren() do
				if p:IsA("BasePart") then hide(p) end
			end
			if look.tint then
				for _, piece in cloak.body.pieces do
					if look.name ~= "butterfly" or piece.group ~= "body" then
						piece.part.Color = paint:Lerp(Color3.new(1, 1, 1), if look.name == "fish" then 0.35 else 0)
					end
				end
			end
		end)
		return
	end
end

-- Высота рельефа под зверем: луга за картой холмистые.
local function ground(x: number, z: number): number
	local look = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = { workspace.Terrain }
	local hit = workspace:Raycast(V(x, 40, z), V(0, -60, 0), look)
	return if hit then math.max(hit.Position.Y - 0.05, 0) else 0
end

-- Ферма: неподвижные коровы и куры оживают.
local function stock(root: Instance)
	for _, p in root:GetDescendants() do
		local name = if p.Name == "Корова — туловище" then "cow" elseif p.Name == "Курица" then "hen" else nil
		if not name or known[p] or not p:IsA("BasePart") then continue end
		known[p] = true
		local old = {}
		for _, q in (p.Parent :: Instance):GetChildren() do
			local own = if name == "cow" then string.find(q.Name, "Корова", 1, true) else q.Name == "Курица" or q.Name == "Голова курицы" or q.Name == "Гребень" or q.Name == "Клюв" or q.Name == "Лапка"
			if own and q:IsA("BasePart") and (q.Position - p.Position).Magnitude < (if name == "cow" then p.Size.Z else 1.3) then
				table.insert(old, q)
			end
		end
		local n = #farm + 1
		local size = if name == "cow" then p.Size.Z / 3.1 * 0.82 else 1
		local f: Farm = { body = blank(size), at = V(p.Position.X, 0, p.Position.Z), yaw = 0, name = name, n = n, old = old }
		table.insert(farm, f)
		Beasts.dress(f.body, name, n, function()
			for _, q in old do hide(q) end
		end)
	end
end

RunService.RenderStepped:Connect(function(dt)
	clock += math.min(dt, 0.1)
	ticks += 1
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		id = Level.id
		clear()
		wait = 2
	end
	wait -= dt
	if wait <= 0 then
		wait = 1.5
		local life = workspace:FindFirstChild("MapLife")
		if life then
			for _, m in life:GetChildren() do
				if m:IsA("Model") and not known[m] then
					known[m] = true
					wrap(m)
				end
			end
		end
		local scenery = if id == "village" then world:FindFirstChild("VillageScenery") else nil
		if scenery then
			stock(scenery)
			for _, f in farm do
				f.at = V(f.at.X, ground(f.at.X, f.at.Z), f.at.Z)
			end
		end
		for i = #cloaks, 1, -1 do -- фигурку убрали: убираем и облик
			if not cloaks[i].model.Parent then
				cloaks[i].body.gone = true
				cloaks[i].body.model:Destroy()
				known[cloaks[i].model] = nil
				table.remove(cloaks, i)
			end
		end
	end
	local parts, frames = {}, {}
	for _, c in cloaks do
		local lead = c.lead.body.part
		local p = lead.Position
		if not c.ready or not Eye.due(ticks + c.n, p.X, p.Y, p.Z, 4 * c.k) then continue end
		for _, piece in c.body.pieces do
			local l = c.lead[piece.group] or c.lead.body
			table.insert(parts, piece.part)
			table.insert(frames, l.part.CFrame * l.off * c.seat * (piece.rest - piece.rest.Position + piece.rest.Position * c.body.scale))
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for _, f in farm do
		if not f.body.real or not Eye.due(ticks + f.n, f.at.X, f.at.Y + 1, f.at.Z, 4) then continue end
		local t, n = clock + f.n * 3.7, f.n
		if f.name == "cow" then -- жуёт траву, поднимает голову, обмахивается хвостом
			local graze = math.clamp(sin(t * 0.23) * 2.4 + 0.5, 0, 1)
			graze = graze * graze * (3 - 2 * graze)
			PetModel.place(f.body, move(f.at) * turn(0, n * 1.1 + sin(t * 0.05) * 0.4, 0) * turn(0, 0, sin(t * 1.3) * 0.006), {
				head = turn(-graze * 1.05 + sin(t * 4.2) * 0.025 * graze, sin(t * 0.5) * 0.35 * (1 - graze), 0), tail = turn(sin(t * 0.7) * 0.06, 0, sin(t * 2.3) * math.max(sin(t * 0.31), 0) * 0.7) })
		else
			local peck = math.max(sin(t * 0.9), 0) ^ 2 * (0.75 + math.abs(sin(t * 7)) * 0.45)
			local flap = math.max(sin(t * 0.37) - 0.94, 0) * 14 * math.abs(sin(t * 20))
			PetModel.place(f.body, move(f.at) * turn(0, n * 2.3 + sin(t * 0.19) * 1.2, 0), { head = turn(-peck * 1.25, sin(t * 1.7) ^ 3 * 0.8 * (1 - math.min(peck, 1)), 0), wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap) })
		end
	end
end)
