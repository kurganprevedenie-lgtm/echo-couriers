-- Вид карты «Чердак после полуночи»: игрушки на полу, комната вокруг, балерина на шкатулке и игрушечный поезд.
-- Только внешний вид: стены и маршруты в src/shared/Attic.luau.
-- Поезд вежливый: ждёт у переезда, пока рядом едут роботы, и никого не сбивает. Дорогу он не перекрывает.
-- Работает, только когда выбрана карта "attic". Карта меняется на ходу: Main ставит миру атрибут Level.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapEase = require(Shared:WaitForChild("MapEase"))
local Data = require(Shared:WaitForChild("AtticData")) :: any
local Room = require(Shared:WaitForChild("AtticRoom")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local ROAD = Color3.fromRGB(124, 102, 115)
local BATCH = 700 -- столько деталей за кадр, чтобы игра не замирала

MapLight.add("attic", {
	ClockTime = 0,
	Brightness = 2.3,
	Ambient = Color3.fromRGB(174, 148, 156),
	OutdoorAmbient = Color3.fromRGB(146, 136, 166),
})

local station = Instance.new("Folder")
station.Name = "Attic"

local count = 0
-- shape "Egg": вытянутый шар. Деталь-шар в Roblox всегда круглая, поэтому это блок со сферой внутри.
local function make(shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material, alpha: number): Part
	local p = Instance.new("Part")
	if shape == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	else
		p.Shape = (Enum.PartType :: any)[shape]
	end
	p.Size = size
	p.CFrame = place
	p.Color = color
	p.Material = material
	p.Transparency = alpha
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = MapEase.cast(size, place, material == Enum.Material.Neon, alpha)
	p.Parent = station
	count += 1
	if count % BATCH == 0 then
		task.wait()
	end
	return p
end
local function fromRow(row): Part
	local shape, size, place, color, material, alpha = table.unpack(row)
	return make(shape, Vector3.new(table.unpack(size)), CFrame.new(table.unpack(place)), Color3.fromRGB(table.unpack(color)), (Enum.Material :: any)[material], alpha)
end

-- Всё, что движется, переставляем одним вызовом за кадр.
type Moving = { part: BasePart, rest: CFrame }
local cars: { { Moving } } = {}
local dancer: { Moving } = {}
local TOP = CFrame.new(-65, 0, -65) -- вокруг этой оси крутится балерина

-- Железная дорога
local LOOP = Data.loopLength
local GAP = 8.55 -- между вагонами
local TAIL = GAP * 2 + 4 -- от середины паровоза до конца поезда
local STOP, CLEAR = 15, TAIL + 9 -- где ждёт до переезда и когда переезд снова свободен
local CRUISE, RUSH = 14, 50 -- по кругу едет медленно, через переезд быстро
local distance, speed = 150, CRUISE

local function sample(at: number): Vector3
	at %= LOOP
	for i, span in Data.spans do
		if at < span[1] + span[2] or i == #Data.spans then
			local p, q = Data.track[i], Data.track[i % #Data.track + 1]
			local k = math.clamp((at - span[1]) / span[2], 0, 1)
			return Vector3.new(p[1] + (q[1] - p[1]) * k, 0.18, p[2] + (q[2] - p[2]) * k)
		end
	end
	error("у железной дороги нет путей")
end

-- Шлагбаумы: опущены, только пока поезд проезжает.
type Gate = { crossing: number, side: number, origin: CFrame, tilt: number, arm: { Moving }, lamp: Part }
local gates: { Gate } = {}
local RED, CREAM = Color3.fromRGB(173, 60, 53), Color3.fromRGB(235, 211, 166)
local LAMP_ON, LAMP_OFF = Color3.fromRGB(255, 105, 57), Color3.fromRGB(118, 52, 43)

local function buildTrain()
	for i, rows in Data.cars do
		cars[i] = {}
		for _, row in rows do
			local p = fromRow(row)
			table.insert(cars[i], { part = p, rest = p.CFrame })
		end
	end
	for index, crossing in Data.crossings do
		for _, side in { -1, 1 } do
			local origin = CFrame.new(side * 7.2, 2.62, crossing[1] + side * 5)
			local arm: { Moving } = {}
			for i = 1, 10 do
				local rest = CFrame.new(-side * (i - 0.5) * 1.44, 0, 0)
				local p = make("Block", Vector3.new(1.44, 0.37, 0.44), origin * rest, if i % 2 == 0 then CREAM else RED, Enum.Material.SmoothPlastic, 0)
				table.insert(arm, { part = p, rest = rest })
			end
			local lamp = make("Ball", Vector3.one * 0.6, origin * CFrame.new(0, 1.32, 0), LAMP_OFF, Enum.Material.SmoothPlastic, 0)
			table.insert(gates, { crossing = index, side = side, origin = origin, tilt = 0, arm = arm, lamp = lamp }) -- собран опущенным, сразу поднимется
		end
	end
end

local function build()
	local lift = 0
	for _, road in Data.roads do
		for i, p in road do
			lift += 0.0004
			make("Cylinder", Vector3.new(0.05, 8.8, 8.8), CFrame.new(p[1], 0.15 + lift, p[2]) * CFrame.Angles(0, 0, math.pi / 2), ROAD, Enum.Material.SmoothPlastic, 0)
			local after = road[i + 1]
			if after then
				local from, to = Vector3.new(p[1], 0.125 + lift, p[2]), Vector3.new(after[1], 0.125 + lift, after[2])
				make("Block", Vector3.new(8.8, 0.05, (to - from).Magnitude + 0.3), CFrame.lookAt((from + to) / 2, to), ROAD, Enum.Material.SmoothPlastic, 0)
			end
		end
	end
	for _, row in Data.parts do
		fromRow(row)
	end
	for _, row in Data.dancer do
		local p = fromRow(row)
		table.insert(dancer, { part = p, rest = TOP:ToObjectSpace(p.CFrame) })
	end
	for _, d in Room do
		local place = CFrame.new(d[2], d[3], d[4]) * CFrame.Angles(math.rad(d[12]), math.rad(d[13]), math.rad(d[14]))
		make(d[1], Vector3.new(d[5], d[6], d[7]), place, Color3.fromRGB(d[8], d[9], d[10]), (Enum.Material :: any)[d[11]], 0)
	end
	buildTrain()
end

-- Где роботы и куда едут. Стоячий робот мешает, только если он прямо у переезда.
local seen: { [BasePart]: Vector3 } = {}
local speeds: { [BasePart]: Vector3 } = {}
local function watch(dt: number)
	local now: { [BasePart]: Vector3 } = {}
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") then
			now[child] = child.Position
			speeds[child] = if seen[child] then (child.Position - seen[child]) / dt else Vector3.zero
		end
	end
	for part in speeds do
		if not now[part] then
			speeds[part] = nil
		end
	end
	seen = now
end
local function free(crossing: number): boolean
	local center = Vector3.new(0, 0, Data.crossings[crossing][1])
	for part, at in seen do
		local away = (center - at) * Vector3.new(1, 0, 1)
		local far, velocity = away.Magnitude, speeds[part] or Vector3.zero
		local fast = velocity.Magnitude
		if far < 17 then
			return false
		end
		if fast > 1 and far < 17 + fast * 1.5 and (far < 32 or velocity:Dot(away) > 0) then
			return false
		end
	end
	return true
end

local clock, look = 0, 0
local LOOK = 0.1 -- как часто поезд смотрит по сторонам
local function step(dt: number)
	clock += dt
	look += dt
	if look >= LOOK then
		watch(look)
		look = 0
	end

	-- Ближайший переезд впереди и тот, на котором поезд сейчас.
	local ahead, busy = math.huge, 0
	local nextOne = 1
	for index, crossing in Data.crossings do
		local before = (crossing[2] - distance) % LOOP
		if before < ahead then
			ahead, nextOne = before, index
		end
		if before < STOP - 0.5 or LOOP - before < CLEAR then
			busy = index
		end
	end
	local target = CRUISE
	if busy > 0 then
		target = RUSH
	elseif ahead < STOP + 12 then
		-- Подъезжает и ждёт. Свободно: сразу разгоняется.
		target = if ahead <= STOP + 3 and free(nextOne) then RUSH else math.clamp((ahead - STOP) * 2, 0, CRUISE)
	end
	speed += (target - speed) * (1 - math.exp(-(if target > speed then 9 else 6) * dt))
	local go = speed * dt
	if busy == 0 and target < RUSH then
		go = math.min(go, math.max(ahead - STOP, 0)) -- на переезд без разрешения не выезжает
	end
	distance = (distance + go) % LOOP

	local parts, frames = {}, {}
	local function put(list: { Moving }, place: CFrame)
		for _, m in list do
			table.insert(parts, m.part)
			table.insert(frames, place * m.rest)
		end
	end
	for i, car in cars do
		local at = distance - (i - 1) * GAP
		local center = sample(at)
		put(car, CFrame.lookAt(center, center + sample(at + 1.45) - sample(at - 1.45)))
	end
	put(dancer, TOP * CFrame.Angles(0, clock * 0.9, 0))
	local blink = math.floor(clock * 5) % 2 == 0
	for _, gate in gates do
		local closed = busy == gate.crossing
		local tilt = gate.tilt + ((if closed then 0 else 1) - gate.tilt) * (1 - math.exp(-12 * dt))
		if math.abs(tilt - gate.tilt) > 1e-4 then
			gate.tilt = tilt
			put(gate.arm, gate.origin * CFrame.Angles(0, 0, -gate.side * tilt * math.pi / 2))
		end
		local on = closed and blink
		gate.lamp.Color = if on then LAMP_ON else LAMP_OFF
		gate.lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built, ready = false, false
local function refresh()
	local here = Level.id == "attic"
	station.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(function()
			build()
			ready = true
		end)
	end
end
RunService.Heartbeat:Connect(function(dt)
	if ready and station.Parent then
		step(math.min(dt, 0.1))
	end
end)

-- Чердак на месте: коробки стен и старый пол не видны.
local function hide(child: Instance)
	if Level.id == "attic" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end
