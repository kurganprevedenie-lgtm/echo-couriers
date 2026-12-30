-- Мокрая дорога и вечер вокруг машины (klarik9107): лужи с брызгами и мотыльки в свете фар. Ничего твёрдого, езду не меняет.
-- Где лужи и сколько сохнут, решает src/shared/Puddles.luau. Дождь начинает MapWeather.client.luau (атрибут мира Rain).
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Puddles = require(Shared:WaitForChild("Puddles"))
local Pace = require(Shared:WaitForChild("Pace"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, sin = Vector3.new, CFrame.new, CFrame.Angles, math.sin
local FLOOR = 0.24
local MOTHS = { garden = true, village = true, aul = true } -- где вечером есть кому лететь на свет
local DROPS, FALL = 12, 34

type Pool = { at: Puddles.Puddle, part: Part, shine: Part, busy: boolean }
local folder = Instance.new("Folder")
folder.Name = "MapWet"
local pools: { Pool } = {}
local drops: { { part: Part, at: Vector3, go: Vector3, live: boolean } } = {}
local moths: { { part: Part, at: Vector3 } } = {}
local wet, drawn, clock, check, nextDrop = 0, -1, 0, 0, 1
local driver: BasePart? = nil
local last = Vector3.zero
local pace, weak = Pace.new(), false

local function egg(size: Vector3, color: Color3, alpha: number, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function wipe()
	for _, p in pools do
		p.part:Destroy()
		p.shine:Destroy()
	end
	table.clear(pools)
	wet, drawn = 0, -1
end

local function pour()
	for i, at in Puddles.places(if weak then 7 else Puddles.COUNT) do
		local part = egg(V(1, 0.05, 1), Color3.fromRGB(92, 140, 190), 0.5, Enum.Material.SmoothPlastic)
		local shine = egg(V(1, 0.05, 1), Color3.fromRGB(226, 242, 255), 0.45, Enum.Material.Neon) -- отблеск неба
		part.CFrame = move(at.x, FLOOR + i * 0.002, at.z) * turn(0, at.yaw, 0)
		shine.CFrame = part.CFrame * move(-at.wide * 0.18, 0.02, -at.deep * 0.16)
		part.Parent, shine.Parent = folder, folder
		pools[i] = { at = at, part = part, shine = shine, busy = false }
	end
end

-- Лужи растут и сохнут по чуть-чуть: размер меняем ступеньками, не каждый кадр.
local function draw()
	local size = math.floor(wet * 40 + 0.5) / 40
	if size == drawn then
		return
	end
	drawn = size
	for _, p in pools do
		p.part.Size = V(p.at.wide * size, 0.05, p.at.deep * size)
		p.shine.Size = V(p.at.wide * 0.34 * size, 0.05, p.at.deep * 0.16 * size)
	end
end

local function splash(p: Pool, car: Vector3, speed: number)
	for n = 1, if weak then 5 else 9 do
		local d = drops[nextDrop]
		if not d then
			d = { part = egg(Vector3.one * (0.35 + n % 3 * 0.12), Color3.fromRGB(196, 228, 255), 0.2, Enum.Material.Neon), at = car, go = Vector3.zero, live = false }
			drops[nextDrop] = d
		end
		nextDrop = nextDrop % DROPS + 1
		local a = n * 2.4 + p.at.yaw
		local push = 5 + math.min(speed, 40) * 0.12
		d.at, d.go, d.live = V(car.X, FLOOR, car.Z), V(math.cos(a) * push, 8 + n % 3 * 2.5, sin(a) * push), true
		d.part.Parent = folder
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	wipe()
	check = 0.5
end)

local function scan()
	driver = nil
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") and not child:GetAttribute("Echo") then
			driver = child
		end
	end
	local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	folder.Parent = if hide then nil else workspace
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.4
		scan()
	end
	local rain = world:GetAttribute("Rain") == true
	wet = Puddles.step(wet, rain, dt)
	if rain and #pools == 0 then
		pour()
	elseif wet == 0 and #pools > 0 then
		wipe()
	end
	if #pools > 0 then
		draw()
	end
	if not folder.Parent then
		return
	end
	for _, d in drops do
		if d.live then
			d.go -= V(0, FALL * dt, 0)
			d.at += d.go * dt
			d.live = d.at.Y > 0
			d.part.CFrame = move(d.at)
			if not d.live then
				d.part.Parent = nil
			end
		end
	end
	local car = if driver and driver.Parent then driver.Position else nil
	if car then
		local speed = (car - last).Magnitude / math.max(dt, 1e-3)
		last = car
		local low = car.Y < 4 and car.Y > 0 -- над лужей не летит
		for _, p in pools do
			local now = low and Puddles.inside(p.at, car.X, car.Z, wet)
			if now and not p.busy and speed > 6 then
				splash(p, car, speed)
			end
			p.busy = now
		end
	end
	-- Мотыльки догоняют свет фар и кружат в нём.
	local night = car ~= nil and not weak and not rain and MOTHS[world:GetAttribute("Level")] == true and MapLight.dark() > 0.5
	if night and #moths == 0 then
		for n = 1, 5 do
			moths[n] = { part = egg(V(0.5, 0.12, 0.34), Color3.fromRGB(255, 244, 206), 0, Enum.Material.Neon), at = car :: Vector3 }
		end
	end
	for n, m in moths do
		m.part.Parent = if night then folder else nil
		if night and driver then
			local a = clock * (1.6 + n * 0.23) + n * 2.1
			local want = driver.CFrame * V(math.cos(a) * 2.6, 0.6 + sin(a * 1.7) * 0.8, -7 + sin(a) * 2.2)
			m.at = if (m.at - want).Magnitude > 40 then want else m.at:Lerp(want, 1 - math.exp(-(2.5 + n * 0.4) * dt))
			m.part.CFrame = move(m.at) * turn(0, -a, sin(clock * 34 + n) * 0.8)
		end
	end
end)
