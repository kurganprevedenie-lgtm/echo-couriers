-- Кружок с секундами и предметы на дороге красиво (klarik9107): украшение по теме карты, стрелки часов, луч, полёт секунд
-- в батарейку над машиной, блеск бустов, знаки вокруг помех, след буста. Правила src/shared/CellShow.luau. Подбор не меняет.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CellShow = require(Shared:WaitForChild("CellShow"))
local Items = require(Shared:WaitForChild("Items"))
local Pace = require(Shared:WaitForChild("Pace"))
local ItemsFx = require(script.Parent:WaitForChild("ItemsFx"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local screen = Players.LocalPlayer:WaitForChild("PlayerGui")
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local AROUND, TICKS, SECONDS, MARKS = 8, 12, 10, 14
local WHITE = rgb(255, 250, 236)

local folder = Instance.new("Folder")
folder.Name = "CellView"
folder.Parent = workspace

local function part(size: Vector3, color: Color3, alpha: number, material: Enum.Material, egg: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.Parent = folder
	return p
end

type Piece = { part: Part, size: Vector3, a: number, r: number, y: number, yaw: number, order: number }
local cell: Model? = nil
local at, age, id = Vector3.zero, 0, ""
local pieces: { Piece } = {}
local settled = false
local hand: Part? = nil
local beam: Part? = nil
local driver: BasePart? = nil
local flight: { age: number, parts: { Part }, battery: { Part }, from: Vector3 }? = nil
type Extra = { model: Model, good: boolean, x: number, z: number, parts: { Part }, color: Color3 }
local extras: { Extra } = {}
local marks: { { part: Part, age: number } } = {}
local markAt, markLeft, markColor, markFrom = 1, 0, WHITE, Vector3.zero
local clock, check = 0, 0
local fill: GuiObject? = nil
local low = false
local pace, weak = Pace.new(), false

local function color(c: { number }): Color3
	return rgb(c[1], c[2], c[3])
end

local function drop()
	for _, p in pieces do
		p.part:Destroy()
	end
	table.clear(pieces)
	if hand then
		hand:Destroy()
	end
	if beam then
		beam:Destroy()
	end
	hand, beam, cell = nil, nil, nil
end

local function dress(model: Model)
	drop()
	local disk = model:FindFirstChildWhichIsA("BasePart")
	if not disk then
		return
	end
	cell, at, age = model, Vector3.new(disk.Position.X, 0, disk.Position.Z), 0
	settled = false
	id = world:GetAttribute("Level") or "dock"
	local style = CellShow.styles[id] or CellShow.styles.dock
	local size = V(style.size[1], style.size[2], style.size[3])
	local count = AROUND + TICKS
	for i = 1, AROUND do
		local a = i / AROUND * pi * 2
		local look = color(style.colors[i % 2 + 1])
		for n = 0, if style.shape == "star" then 2 else 0 do -- звезда из трёх полосок
			local p = part(size, look, 0, if i % 2 == 0 then NEON else SMOOTH, style.shape == "egg")
			table.insert(pieces, { part = p, size = size, a = a, r = 4.9, y = 0.42 + n * 0.01, yaw = style.tilt + n * pi / 3, order = i })
		end
	end
	for i = 1, TICKS do -- деления часов
		local long = i % 3 == 0
		local tick = V(if long then 0.26 else 0.16, 0.08, if long then 0.8 else 0.5)
		table.insert(pieces, { part = part(tick, WHITE, 0, NEON), size = tick, a = i / TICKS * pi * 2, r = 3.85, y = 0.43, yaw = 0, order = AROUND + i })
	end
	for _, piece in pieces do
		piece.order /= count
	end
	hand = part(V(0.3, 0.1, 1.5), rgb(255, 206, 78), 0, NEON) -- бегущая стрелка
	beam = part(V(3, 30, 3), disk.Color, 0.8, NEON, true)
end

-- Подобрали: десять секунд летят в батарейку над машиной.
local function collect()
	if flight then
		for _, list in { flight.parts, flight.battery } do
			for _, p in list do
				p:Destroy()
			end
		end
	end
	local parts, battery = {}, {}
	for i = 1, if weak then 5 else SECONDS do
		parts[i] = part(V(0.7, 0.7, 0.7), if i % 2 == 0 then WHITE else rgb(120, 255, 190), 0, NEON, true)
	end
	battery[1] = part(V(3.2, 1.5, 0.9), rgb(38, 36, 62), 0.15, SMOOTH)
	battery[2] = part(V(0.3, 0.8, 0.6), rgb(38, 36, 62), 0.15, SMOOTH)
	battery[3] = part(V(0.1, 1.1, 1), rgb(72, 237, 171), 0, NEON)
	flight = { age = 0, parts = parts, battery = battery, from = at }
end

world.ChildAdded:Connect(function(child)
	if child.Name == "Cell" and child:IsA("Model") then
		dress(child)
	end
end)
world.ChildRemoved:Connect(function(child)
	if child == cell then
		local near = driver and ((driver :: BasePart).Position - at).Magnitude < 9
		drop()
		if near and world:GetAttribute("Menu") ~= true then
			collect()
		end
	end
end)

-- Раз в полсекунды: какие предметы лежат на дороге, где машина и сколько заряда.
local function scan()
	driver = nil
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") and not child:GetAttribute("Echo") and not child:GetAttribute("UserId") then
			driver = child
		elseif child.Name == "Cell" and child ~= cell and child:IsA("Model") then
			dress(child)
		end
	end
	local items = world:FindFirstChild("Items")
	local known = {}
	for i = #extras, 1, -1 do
		local e = extras[i]
		if e.model.Parent == nil or e.model.Parent ~= items then
			for _, p in e.parts do
				p:Destroy()
			end
			table.remove(extras, i)
		else
			known[e.model] = true
		end
	end
	for _, model in if items then items:GetChildren() else {} do
		local kind = Items.KINDS[model.Name]
		if kind and not known[model] and model:IsA("Model") then
			local spot = model:GetPivot().Position
			local parts = {}
			local look = ItemsFx.COLORS[model.Name] or WHITE
			for n = 1, if kind.good then 3 else 4 do
				parts[n] = if kind.good
					then part(V(0.3, 0.3, 0.3), if n == 1 then WHITE else look:Lerp(WHITE, 0.5), 0, NEON)
					else part(V(0.34, 1.5, 0.34), if n % 2 == 0 then rgb(255, 214, 70) else rgb(255, 92, 72), 1, NEON)
			end
			table.insert(extras, { model = model, good = kind.good, x = spot.X, z = spot.Z, parts = parts, color = look })
		end
	end
	-- Заряд показывает батарея на экране: берём долю с её полоски.
	if not fill or not fill:IsDescendantOf(screen) then
		local pocket = screen:FindFirstChild("BatteryPocket", true)
		fill = if pocket then pocket:FindFirstChild("Fill", true) :: any else nil
	end
	low = fill ~= nil and (fill :: GuiObject).Size.X.Scale <= CellShow.LOW and (fill :: GuiObject).Size.X.Scale > 0
end

local function moveCell(dt: number, car: Vector3?)
	age += dt
	local gap = if car then ((car - at) * V(1, 0, 1)).Magnitude else 100
	local quiet = calm()
	local beat = CellShow.beat(low, quiet, clock)
	local done = age > CellShow.BUILD
	if not settled or gap < 130 and (not weak or low) then -- собрался: далёкий и на слабом телефоне стоит спокойно
		settled = done
		local slow = if quiet or weak then 0 else clock * 0.35
		for _, p in pieces do
			local k = CellShow.build(p.order * 20, 20, age)
			local a = p.a + (if p.r > 4 then slow else 0) + (1 - k) * 3
			local r = p.r * beat + (1 - k) * 6
			p.part.CFrame = move(at.X + sin(a) * r, p.y + (1 - k) * 7, at.Z + cos(a) * r) * turn(0, a + p.yaw, 0)
			p.part.Size = p.size * math.max(k * beat, 0.05)
		end
	end
	if hand then
		local a = -clock * (if low then 3 else 1) - (1 - math.min(age / CellShow.BUILD, 1)) * 12
		hand.CFrame = move(at.X + sin(a) * 3.1, 0.52, at.Z + cos(a) * 3.1) * turn(0, a, 0)
	end
	if beam then
		local wide = (2.2 + math.clamp(gap / 60, 0, 1) * 1.6) * beat
		beam.Size = V(wide, 34, wide)
		beam.CFrame = move(at.X, 15, at.Z)
		beam.Transparency = CellShow.beam(gap)
	end
end

local function moveFlight(dt: number, car: Vector3)
	local f = flight :: any
	f.age += dt
	local arrived = 0
	local goal = car + V(0, 6, 0)
	for i, p in f.parts do
		local k, up = CellShow.fly(i, f.age)
		local a = i / #f.parts * pi * 2
		local start = f.from + V(sin(a) * 3.4, 0.8, cos(a) * 3.4)
		p.CFrame = move(start:Lerp(goal, k) + V(0, up, 0))
		p.Transparency = if k >= 1 then 1 else 0
		arrived += if k >= 1 then 1 else 0
	end
	local full = arrived / #f.parts
	local fade = math.clamp((f.age - 1.7) / 0.4, 0, 1)
	local tilt = move(goal) * turn(-0.75, 0, 0) -- лицом к камере
	f.battery[1].CFrame, f.battery[2].CFrame = tilt, tilt * move(1.7, 0, 0)
	f.battery[3].Size = V(math.max(2.8 * full, 0.05), 1.1, 1)
	f.battery[3].CFrame = tilt * move(-1.4 + 1.4 * full, 0, 0)
	f.battery[1].Transparency, f.battery[2].Transparency, f.battery[3].Transparency = 0.15 + fade * 0.85, 0.15 + fade * 0.85, fade
	if fade >= 1 then
		for _, list in { f.parts, f.battery } do
			for _, p in list do
				p:Destroy()
			end
		end
		flight = nil
	end
end

local function moveExtras(car: Vector3?)
	for n, e in extras do
		local gap = if car then math.sqrt((car.X - e.x) ^ 2 + (car.Z - e.z) ^ 2) else 100
		if e.model.Parent == nil then
			if e.good and gap < 8 and e.parts[1].Transparency < 1 then
				markLeft, markColor = Items.KINDS[e.model.Name].time, e.color
			end
			for _, p in e.parts do
				p.Transparency = 1
			end
		elseif gap > 90 then
			continue
		elseif e.good then -- искры блеска кружат вокруг буста
			for i, p in e.parts do
				local a = clock * 2.4 + i * pi * 2 / 3
				local size = 0.18 + math.abs(sin(clock * 3 + i * 2 + n)) * 0.26
				p.Size = V(size, size, size)
				p.CFrame = move(e.x + cos(a) * 1.9, 2.3 + sin(clock * 1.7 + i * 2) * 1.1, e.z + sin(a) * 1.9) * turn(0.8, a, 0.8)
			end
		else -- знаки вокруг помехи поднимаются заранее
			local up = CellShow.warn(gap)
			local jump = if calm() or weak then 0 else math.abs(sin(clock * 5)) * 0.4
			for i, p in e.parts do
				local a = i * pi / 2 + pi / 4
				p.Transparency = if up > 0 then 0.15 else 1
				p.CFrame = move(e.x + cos(a) * 3, -0.8 + up * 1.9 + jump * up, e.z + sin(a) * 3) * turn(0, -a, 0) * turn(0, 0, 0.35)
			end
		end
	end
end

local function moveMarks(dt: number, car: Vector3?)
	if car and markLeft > 0 then
		markLeft -= dt
		if (car - markFrom).Magnitude > CellShow.MARK and car.Y < 4 and not weak then
			markFrom = car
			local m = marks[markAt]
			if not m then
				m = { part = part(V(1.5, 0.05, 1.5), markColor, 1, NEON, true), age = 9 }
				marks[markAt] = m
			end
			m.age = 0
			m.part.Color = markColor
			m.part.CFrame = move(car.X, 0.33 + markAt * 0.001, car.Z)
			markAt = markAt % MARKS + 1
		end
	end
	for _, m in marks do
		if m.age < 1.6 then
			m.age += dt
			local k = math.min(m.age / 1.6, 1)
			m.part.Transparency = 0.45 + k * 0.55
			m.part.Size = V(1.5 + k * 1.6, 0.05, 1.5 + k * 1.6)
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	folder.Parent = if hide then nil else workspace
	if hide then
		return
	end
	local car = if driver and driver.Parent == world then driver.Position else nil
	moveExtras(car)
	check -= dt
	if check <= 0 then
		check = 0.5
		scan()
	end
	if cell then
		moveCell(dt, car)
	end
	if flight then
		moveFlight(dt, car or at)
	end
	moveMarks(dt, car)
end)
