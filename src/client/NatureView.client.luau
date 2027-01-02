-- Живая природа (klarik9107): вместо шаров и цилиндров настоящие деревья, кусты, изгороди, камни и трава. Формы в src/shared/Flora.luau,
-- где что растёт и как дует ветер, решает src/shared/Grove.luau, сетки делает MeshForge. Прежние детали не удаляем: убираем и возвращаем при смене карты.
-- Нет EditableMesh или слабый телефон: остаются прежние деревья. Ничего твёрдого.
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Flora = require(Shared:WaitForChild("Flora"))
local Grove = require(Shared:WaitForChild("Grove"))
local Ground = require(Shared:WaitForChild("Ground"))
local Waters = require(Shared:WaitForChild("Waters"))
local Pace = require(Shared:WaitForChild("Pace"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local Forge = require(script.Parent:WaitForChild("MeshForge"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local phone = UserInput.TouchEnabled and not UserInput.MouseEnabled
local ROOTS = { garden = "Garden", aul = "Aul", iceport = "IcePort", volcano = "Volcano", airport = "Airport", village = "VillageScenery" }

type Bit = { part: BasePart, key: string, rest: CFrame, arm: Vector3?, beat: number, soft: number }
type Green = { p: Grove.Plant, sets: { [number]: { Bit } }, now: number, hidden: boolean, boxed: boolean, size: number, base: CFrame, still: boolean, ban: { [number]: number }, left: number }
local folder = Instance.new("Folder")
folder.Name = "NatureView"
local greens: { Green } = {}
local parked: { { part: BasePart, parent: Instance } } = {}
local shrunk: { { part: BasePart, size: Vector3, color: Color3 } } = {}
local tufts: { Grove.Tuft } = {}
type Patch = { part: BasePart, key: string, at: CFrame, x: number, z: number, high: number }
local laid: { [string]: Patch } = {}
local free: { [string]: { BasePart } } = {}
type Drop = { part: BasePart, mid: Vector3, t: number, n: number, x: number, z: number, y: number, high: number, live: boolean }
local drops: { Drop } = {}
local id, ticket, clock, ticks, wait = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false
local lastAt = V(9999, 0, 9999)
local waiting = false -- трава ещё не вся готова

-- Цвет живой листвы: ядовито-зелёный и бирюзовый уводим к травяному, розовые и жёлтые кроны остаются.
local function natural(r: number, g: number, b: number): Color3
	local h, s, v = Color3.new(r, g, b):ToHSV()
	if h > 0.2 and h < 0.48 then
		h, s, v = 0.232 + (h - 0.3) * 0.22, math.clamp(s * 0.9, 0.35, 0.68), math.clamp(v * 0.95 + 0.06, 0.42, 0.78)
	end
	return Color3.fromHSV(h, s, v)
end

-- Образцы сеток ----------------------------------------------------------------------------
local function bark(p: MeshPart)
	p.Material, p.Name = M.Wood, "Bark"
end
local function foliage(p: MeshPart)
	p.Name, p.DoubleSided = "Leaves", true;
	(p :: any).Reflectance = 0
end
local function low(p: MeshPart)
	p.Name, p.CastShadow = "Grass", false
end
local function ice(p: MeshPart)
	p.Name, p.Material = "Stone", M.Glacier
end
local function stone(p: MeshPart)
	p.Name, p.Material = "Stone", M.Slate
end
local trees: { [string]: any } = {} -- посчитанное дерево живёт, пока из него не сделают все сетки
local function treeOf(species: string, seed: number, lod: number, rest: () -> ()): any
	local key = `{species}{seed}_{lod}`
	local t = trees[key]
	if not t then
		t = Flora.tree(species, seed, lod, rest)
		trees[key] = t
	end
	return t
end
local WHORLS = { spruce = true, snowy = true }

-- Делает детали растения нужной подробности. false: сетка ещё не готова.
local function grow(g: Green, lod: number): boolean
	if g.sets[lod] then
		return true
	end
	local p = g.p
	local color = natural(p.r, p.g, p.b)
	local set: { Bit } = {}
	local ready = true
	local rich = lod == 1
	local function add(key: string, make: any, dress: any, scale: Vector3, at: CFrame, tint: Color3?, arm: Vector3?, beat: number?, soft: number?)
		local part, mid = Forge.take(key, make, dress, false, rich, if dress == bark then 0.62 elseif dress == stone then 0.75 else 1)
		if not part or not mid then
			ready = false
			if Forge.failed(key) then
				g.ban[lod] = clock
			end
			return
		end
		part.Size *= scale
		if tint then
			part.Color = tint
		end
		table.insert(set, { part = part, key = key, rest = at * move(mid * scale), arm = arm, beat = beat or 0, soft = soft or 1 })
	end
	if p.kind == "tree" then
		local k = Flora.kinds[p.species]
		local tall = p.high / k.high
		local wide = math.clamp(p.wide / 2 / k.wide, tall * 0.72, tall * 1.45)
		local scale = V(wide, tall, wide)
		local yaw = turn(0, p.yaw, 0)
		local name, seed = p.species, (p.seed - 1) % 2 + 1
		local green = if k.snow then Color3.new(1, 1, 1) else color
		add(`{name}{seed}_{lod}w`, function(rest) return treeOf(name, seed, lod, rest).wood end, bark, scale, yaw, nil)
		if lod == 3 then
			if k.leaves >= 100 then
				add(`{name}{seed}_3l`, function(rest) return treeOf(name, seed, 3, rest).leaf end, foliage, scale, yaw, green)
			end
		elseif ready then
			local t = trees[`{name}{seed}_{lod}`]
			local even = (wide + tall) / 2
			for n, s in t.spots do
				local shape = s.shape
				local at, size, key, make
				if WHORLS[name] then
					size = V(s.size * wide, s.size * even, s.size * wide)
					key, make = `{name}{shape}_{lod}s`, function() return Flora.whorl(name, shape, lod) end
				else
					size = V(1, 1, 1) * s.size * even
					key, make = `{name}{shape}_{lod}s`, function(rest) return Flora.spray(name, shape, lod, rest) end
				end
				at = V(s.x * wide, s.y * tall, s.z * wide)
				local tone = math.min(s.tone, 1.15)
				add(key, make, foliage, size, yaw * move(at) * turn(0, s.yaw, 0) * turn(0, 0, s.pitch), Color3.new(math.min(green.R * tone, 1), math.min(green.G * tone, 1), math.min(green.B * tone, 1)), yaw * at, n * 1.7, if WHORLS[name] then 0.35 else 1)
				if not ready then break end
			end
		end
	elseif p.kind == "bush" then
		local scale = V(p.wide / 2 * 1.12, p.high / 1.7 * 1.06, p.deep / 2 * 1.12)
		local seed = p.seed
		add(`bush{seed}_{lod}`, function(rest) return Flora.bush(seed, lod, 0, rest).leaf end, foliage, scale, turn(0, p.yaw, 0), color)
		if lod < 3 then
			add(`stem{seed}_{lod}`, function(rest) return Flora.bush(seed, lod, 0, rest).wood end, bark, scale, turn(0, p.yaw, 0), nil)
		end
	elseif p.kind == "hedge" then
		local seed = p.seed
		add(`hedge{seed}_{lod}`, function() return Flora.hedge(seed, lod, 3, 2.6, 3.1) end, foliage, V(p.wide / 3, p.high / 2.6, p.deep / 3.1), turn(0, p.yaw, 0), color)
	elseif p.kind == "rock" then
		local seed = p.seed + (if p.wide > 5 then 3 else 0)
		local moss = if id == "volcano" or id == "iceport" then 0 else 0.55
		add(`rock{seed}_{lod}{moss}{if p.high > 9 and id == "iceport" then "ice" else ""}`, function(rest) return Flora.rock(seed, lod, moss, rest) end, if p.high > 9 and id == "iceport" then ice else stone, V(p.wide, p.high, p.deep) * 0.54, turn(0, p.yaw, 0), Color3.new(p.r, p.g, p.b))
	elseif p.kind == "lily" then
		add("lily", Flora.lily, low, V(1, 1, 1) * 1.5, turn(0, p.yaw, 0), color)
	elseif p.kind == "pad" then
		add("pad", Flora.pad, low, V(1, 1, 1) * 2.3, turn(0, p.yaw, 0), color)
	else
		add("blossom", function() local m = Flora.mesh() Flora.blossom(m, 0, 0, 0, 0.5, Flora.dice(1), 1, 1, 1) return m end, low, V(1, 1.3, 1) * p.wide * 1.5, turn(0.25, p.x * 3, 0.2), color)
	end
	if not ready then
		for _, b in set do
			b.part:Destroy()
		end
		return false
	end
	for _, b in set do
		b.part.CFrame = g.base * b.rest
		if lod == 3 and p.kind ~= "tree" then b.part.CastShadow = false end
	end
	g.sets[lod] = set
	return true
end

local function show(g: Green, lod: number)
	if g.now == lod or not grow(g, lod) then
		return
	end
	if g.now > 0 then
		for _, b in g.sets[g.now] do b.part.Parent = nil end
	end
	g.now = lod
	for _, b in g.sets[lod] do b.part.Parent = folder end
	if not g.hidden then -- новое готово: убираем прежние шары
		g.hidden = true
		for _, ref in g.p.hide do
			if ref.Parent then
				table.insert(parked, { part = ref, parent = ref.Parent })
				ref.Parent = nil
			end
		end
		if g.p.kind == "hedge" then
			local box = (g.p :: any).box :: BasePart?
			if box and box.Parent then -- внутри изгороди темно
				table.insert(shrunk, { part = box, size = box.Size, color = box.Color })
				box.Size *= V(0.86, 0.94, 1)
				box.Color = natural(box.Color.R, box.Color.G, box.Color.B):Lerp(Color3.new(0.05, 0.1, 0.03), 0.45)
			end
		end
	end
end

local function clear()
	ticket += 1
	for _, g in greens do
		for _, set in g.sets do
			for _, b in set do b.part:Destroy() end
		end
	end
	for _, p in laid do p.part:Destroy() end
	for _, list in free do
		for _, p in list do p:Destroy() end
	end
	for _, f in drops do
		f.live = false
		f.part.Parent = nil
	end
	table.clear(greens) table.clear(laid) table.clear(free) table.clear(tufts)
	for _, k in parked do
		pcall(function() k.part.Parent = k.parent end)
	end
	for _, k in shrunk do
		k.part.Size, k.part.Color = k.size, k.color
	end
	table.clear(parked) table.clear(shrunk) table.clear(trees)
	Forge.sweep()
	lastAt = V(9999, 0, 9999)
end

-- Осмотр карты -------------------------------------------------------------------------------
local since = 0
local function rest()
	if os.clock() - since > 0.003 then
		task.wait()
		since = os.clock()
	end
end
local GREENS = { Grass = true, LeafyGrass = true }
local STONES = { Slate = true, Rock = true, Basalt = true, Limestone = true, Sandstone = true }
local function build()
	clear()
	local mine = ticket
	local name = ROOTS[id]
	if not name then
		return
	end
	local root, count = nil, -1
	repeat -- ждём, пока карта достроится
		task.wait(0.6)
		if mine ~= ticket then return end
		root = workspace:FindFirstChild(name) or world:FindFirstChild(name)
		local now = if root then #root:GetDescendants() else 0
		local same = now == count and now > 20
		count = now
	until same
	since = os.clock()
	local items: { Grove.Item } = {}
	local boxes: { [any]: Grove.Item } = {}
	local field = Grove.field(Level.size / 2 + 46)
	for _, d in (root :: Instance):GetDescendants() do
		if not d:IsA("BasePart") or d.Transparency > 0.5 or d:IsA("Terrain") then
			continue
		end
		rest()
		local p, s, cf = d.Position, d.Size, d.CFrame
		local mesh = d:FindFirstChildOfClass("SpecialMesh")
		local round = mesh ~= nil and mesh.MeshType == Enum.MeshType.Sphere or d:IsA("Part") and d.Shape == Enum.PartType.Ball
		local tube = d:IsA("Part") and d.Shape == Enum.PartType.Cylinder
		local upright = tube and math.abs(cf.RightVector.Y) > 0.95
		local w, h, l, yaw = s.X, s.Y, s.Z, math.atan2(-cf.RightVector.Z, cf.RightVector.X)
		if upright then
			w, h, yaw = s.Y, s.X, 0
		elseif math.abs(cf.UpVector.Y) < 0.9 and not round then -- лежит на боку: берём высоту по миру
			h = math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
		end
		local material = d.Material.Name
		local hue, sat = d.Color:ToHSV()
		local green = hue > 0.19 and hue < (if id == "iceport" then 0.48 else 0.46) and sat > 0.2
		local snow = id == "iceport" and round and math.abs(s.Y - 2.6) < 0.01 and sat < 0.25
		if not round then
			Grove.lay(field, p.X, p.Z, w, l, yaw, upright, p.Y - h / 2, p.Y + h / 2, material == "Grass" or material == "LeafyGrass" and green)
		end
		local berg = id == "iceport" and round and s.Y > 9 and s.Y < 20 and math.abs(p.X) + math.abs(p.Z) > 140 -- айсберги в море за забором
		if d.ClassName ~= "Part" or math.max(s.X, s.Y, s.Z) > 24 then
			continue
		end
		local wood = (upright or d.Shape == Enum.PartType.Block and cf.UpVector.Y > 0.95 and s.X == s.Z) and (material == "Wood" or hue < 0.13 and sat > 0.25)
		local i: Grove.Item = { x = p.X, y = p.Y, z = p.Z, w = w, h = h, d = l, yaw = yaw, shape = if round then "round" elseif upright then "pole" else "box",
			leafy = GREENS[material] == true and (id ~= "village" or green) or round and (snow or green and (id == "airport" or id == "volcano" or id == "iceport")), rock = STONES[material] == true or berg, wood = wood,
			r = d.Color.R, g = d.Color.G, b = d.Color.B, name = d.Name, ref = d }
		table.insert(items, i)
	end
	if mine ~= ticket then return end
	local plants = Grove.sort(id, items)
	for _, i in items do
		if i.shape == "box" then boxes[`{i.x}_{i.z}_{i.y}`] = i end
	end
	for _, p in plants do
		if p.kind == "hedge" then
			local i = boxes[`{p.x}_{p.z}_{p.y}`]
			if i then (p :: any).box = i.ref end
		end
		table.insert(greens, { p = p, sets = {}, now = 0, hidden = false, boxed = false, size = math.max(p.high, p.wide), base = move(p.x, p.y, p.z), ban = {}, left = 0, still = p.kind == "rock" or p.kind == "hedge" or p.kind == "blossom" or p.kind == "lily" or p.kind == "pad" })
	end
	local tier = Config.tier(phone, false)
	if tier.grass > 0 then
		local gaps = Ground.field(rest)
		if mine ~= ticket then return end
		tufts = Grove.meadow(field, id, function(x, z)
			if math.abs(x) > gaps.half or math.abs(z) > gaps.half then return -20 end
			return Ground.gap(gaps, x, z)
		end, math.noise, rest)
		if mine ~= ticket then
			table.clear(tufts)
			return
		end
		for _, reed in Grove.reeds(id, Waters.of(id)) do
			table.insert(tufts, reed)
		end
	end
	lastAt = V(9999, 0, 9999)
end

-- Трава: ближайшие участки вокруг камеры, остальные ждут в запасе ------------------------------
local function patchOf(t: Grove.Tuft, far: boolean): (string, any, string)
	local lod = if far then 2 else 1
	return `{t.kind}{t.seed}_{lod}`, function() return Flora.grass(t.kind, t.seed, Grove.PATCH * 1.15, lod) end, t.kind
end
local EXTRA = { function() return Flora.flowers(1, 1, 8, 3) end, function() return Flora.flowers(2, 2, 8, 3) end, function() return Flora.flowers(3, 3, 8, 3) end }
local RARE = { function() return Flora.fern(1, 1) end, function() return Flora.fern(2, 1) end, function() return Flora.mushroom(2) end, function() return Flora.stump(1, false) end, function() return Flora.stump(2, true) end }
local function lay(at: Vector3, eye: Vector3, tier: any)
	local reach = tier.meadow * Config.Distance
	local near = {}
	for n, t in tufts do
		local d = (t.x - at.X) ^ 2 + (t.z - at.Z) ^ 2
		if d < reach * reach then
			table.insert(near, { n = n, d = d })
		end
	end
	table.sort(near, function(a, b) return a.d < b.d end)
	local want: { [string]: boolean } = {}
	local fresh = {}
	for k = 1, math.min(#near, math.floor(tier.grass * Config.Density)) do
		local n = near[k].n
		local t = tufts[n]
		local far = t.kind == "reed" or (V(t.x, t.y, t.z) - eye).Magnitude > 78
		local key, make = patchOf(t, far)
		local high = t.high * (if t.size < 0.7 then 0.75 else 1)
		table.insert(fresh, { tag = `{n}:{key}`, key = key, make = make, t = t, scale = V(t.size, high, t.size), color = Color3.new(1, 1, 1):Lerp(Color3.new(0.86, 0.94, 0.7), math.clamp(0.5 + t.tint, 0, 1)), dress = low })
		if t.bloom > 0 and t.bloom < 4 then
			table.insert(fresh, { tag = `{n}:b`, key = `flowers{t.bloom}`, make = EXTRA[t.bloom], t = t, scale = V(1, 1, 1), color = Color3.new(1, 1, 1), dress = low })
		elseif t.bloom == 4 then
			local r = t.seed + (if t.tint > 0 then 2 else 0)
			table.insert(fresh, { tag = `{n}:r`, key = `rare{r}`, make = RARE[r], t = t, scale = V(1, 1, 1) * (if r > 3 then 0.8 else 1.1), color = Color3.new(1, 1, 1), dress = if r > 3 then bark else low })
		end
	end
	for _, f in fresh do want[f.tag] = true end
	for tag, p in laid do
		if not want[tag] then
			laid[tag] = nil
			p.part.Parent = nil
			free[p.key] = free[p.key] or {}
			table.insert(free[p.key], p.part)
		end
	end
	waiting = false
	for _, f in fresh do
		if laid[f.tag] then continue end
		local spare = free[f.key]
		local part = if spare then table.remove(spare) else nil
		local mid: Vector3? = nil
		if part then
			mid = part:GetAttribute("Mid") :: Vector3
		else
			local new, centre = Forge.take(f.key, f.make, f.dress)
			if not new or not centre then
				waiting = waiting or not Forge.failed(f.key)
				continue
			end
			part, mid = new, centre;
			(part :: BasePart):SetAttribute("Mid", mid);
			(part :: BasePart):SetAttribute("Full", (part :: BasePart).Size)
		end
		local b, t = part :: BasePart, f.t
		b.Size = (b:GetAttribute("Full") :: Vector3) * f.scale
		b.Color = f.color
		local cf = move(t.x, t.y, t.z) * turn(0, t.yaw, 0) * move((mid :: Vector3) * f.scale)
		b.CFrame = cf
		b.Parent = folder
		laid[f.tag] = { part = b, key = f.key, at = move(-t.x, -t.y, -t.z) * cf, x = t.x, z = t.z, high = t.y }
	end
end

-- Кадр ------------------------------------------------------------------------------------------
local function look(g: Green, eye: Vector3, tier: any)
	local p = g.p
	local d = math.sqrt((p.x - eye.X) ^ 2 + (p.y + p.high * 0.5 - eye.Y) ^ 2 + (p.z - eye.Z) ^ 2)
	local near, mid = tier.near * Config.Distance, tier.mid * Config.Distance
	if p.kind ~= "tree" then
		near, mid = near * 0.6, mid * 0.6
	end
	local slack = if g.now == 1 then 1.12 else 1
	local slack2 = if g.now == 2 then 1.1 else 1
	local lod = if d < near * slack then 1 elseif d < mid * slack2 then 2 else 3
	if weak then
		lod = math.min(lod + 1, 3)
	end
	if g.now == 1 then
		g.left = clock
	elseif g.sets[1] and lod ~= 1 and clock - g.left > 12 then -- давно не рядом: подробная форма освобождает место
		for _, b in g.sets[1] do
			b.part:Destroy()
		end
		g.sets[1] = nil
	end
	while g.ban[lod] and clock - g.ban[lod] < 10 and lod < 3 do -- память под сетки кончилась: берём проще
		lod += 1
	end
	show(g, lod)
end

-- Листопад: изредка с ближнего дерева срывается лист, его уносит ветром. Листьев немного, одни и те же по кругу.
local nextDrop, dropped = 2, 0
local SHED = { oak = true, maple = true, birch = true, apple = true, willow = true, young = true }
local function shed(eye: Vector3)
	local g: Green? = nil
	for _ = 1, if #greens > 0 then 40 else 0 do -- ищем дерево рядом с камерой
		dropped += 1
		local q = greens[dropped * 7919 % #greens + 1]
		if SHED[q.p.species] and q.now > 0 and (V(q.p.x, q.p.y, q.p.z) - eye).Magnitude < 95 then
			g = q
			break
		end
	end
	if not g then
		return
	end
	local d: Drop? = nil
	for _, have in drops do
		if not have.live then d = have end
	end
	if not d then
		if #drops >= 14 then return end
		local part, mid = Forge.take("fallen", function() return Flora.bit("leaf", 1) end, low, true)
		if not part or not mid then return end
		part.Size *= 0.62
		part.Name = "Fallen"
		d = { part = part, mid = mid * 0.62, t = 0, n = #drops, x = 0, z = 0, y = 0, high = 0, live = false }
		table.insert(drops, d :: Drop)
	end
	local a, p, f = dropped * 2.4, g.p, d :: Drop
	f.x, f.z, f.y, f.high = p.x + math.cos(a) * p.wide * 0.34, p.z + math.sin(a) * p.wide * 0.34, p.y, p.high * 0.62
	f.t, f.live = 0, true
	f.part.Color = natural(p.r, p.g, p.b):Lerp(Color3.fromRGB(214, 150, 60), 0.35 + dropped % 4 * 0.18)
	f.part.Parent = folder
end

local parts, frames = {}, {}
RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.clamp(dt, 0, 0.1)
	clock += dt
	ticks += 1
	local tier = Config.tier(phone, false)
	if tier.near == 0 or not Config.Nature or Forge.off then
		if #greens > 0 then clear() end
		return
	end
	if id ~= Level.id then
		id = Level.id
		task.spawn(build)
	end
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	local cam = workspace.CurrentCamera.CFrame
	local eye = cam.Position
	wait -= dt
	if wait <= 0 then
		wait = 0.2
		for _, g in greens do look(g, eye, tier) end
		local at = eye
		if cam.LookVector.Y < -0.1 then
			at += cam.LookVector * (at.Y / -cam.LookVector.Y)
		end
		if #tufts > 0 and ((at - lastAt).Magnitude > 6 or waiting) and math.abs(at.X) < 400 and math.abs(at.Z) < 400 then
			lastAt = at
			if weak then
				lay(at, eye, { meadow = tier.meadow * 0.6, grass = tier.grass // 3 })
			else
				lay(at, eye, tier)
			end
		end
	end
	if weak or Config.Wind <= 0 then
		return
	end
	-- Ветер: наклоняем у земли, дольки листвы ещё и сами по себе.
	local wx, wz, calm = Grove.wind(clock)
	local axis = V(wz, 0, -wx)
	table.clear(parts) table.clear(frames)
	local moved = 0
	for n, g in greens do
		if g.still or g.now == 0 or g.now == 3 or moved >= tier.sway * 2 then continue end
		local p = g.p
		if not Eye.due(ticks + n, p.x, p.y + p.high / 2, p.z, g.size) then continue end
		moved += #g.sets[g.now]
		local push = Grove.gust(clock, p.x, p.z, wx, wz, calm) * Config.Wind
		local stiff = if p.kind == "bush" then 0.05 elseif p.species == "palm" then 0.05 else 0.022
		local lean = push * stiff + math.sin(clock * 1.9 + n) * stiff * 0.12 * calm
		local base = g.base * CFrame.fromAxisAngle(axis, lean)
		for _, b in g.sets[g.now] do
			local cf = base
			local arm = b.arm
			if arm then -- ветка качается у своего основания, каждая в свой такт
				local own = math.sin(clock * (1.2 + b.beat % 0.7) + b.beat * 2 + n) * 0.5 + math.sin(clock * 3.1 + b.beat + n * 2) * 0.22
				cf = base * move(arm) * CFrame.fromAxisAngle(axis, (own * 0.75 + 0.35) * push * 0.13 * b.soft) * turn(0, own * push * 0.06 * b.soft, 0) * move(-arm)
			end
			table.insert(parts, b.part)
			table.insert(frames, cf * b.rest)
		end
	end
	nextDrop -= dt * (0.3 + calm)
	if nextDrop <= 0 then
		nextDrop = 0.5
		shed(eye)
	end
	for _, f in drops do
		if not f.live then continue end
		f.t += dt
		local away, y, roll, yaw = Grove.fall(f.t, f.n, f.high, calm)
		if f.t > f.high / 1.7 + 3 then
			f.live = false
			f.part.Parent = nil
			continue
		end
		table.insert(parts, f.part)
		table.insert(frames, move(f.x + wx * away, f.y + y, f.z + wz * away) * turn(0, yaw, 0) * turn(roll, 0, roll * 0.5) * move(f.mid))
	end
	local k = 0
	for _, t in laid do
		k += 1
		if (k + ticks) % 4 == 0 and Eye.sees(t.x, t.high + 0.5, t.z, 4) then
			local push = Grove.gust(clock, t.x, t.z, wx, wz, calm) * Config.Wind
			table.insert(parts, t.part)
			table.insert(frames, move(t.x, t.high, t.z) * CFrame.fromAxisAngle(axis, push * 0.05 + math.sin(clock * 4 + t.x) * 0.008 * calm) * t.at)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
