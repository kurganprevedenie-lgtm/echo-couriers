-- Погода на картах (klarik9107): дождь с кругами на лужах, снег, листопад, искорки, падающие звёзды и радуга. Ничего твёрдого.
-- Какая и когда, решает src/shared/MapSky.luau. Капли живут в коробке вокруг места, куда смотрит камера, поэтому деталей мало.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapSky = require(Shared:WaitForChild("MapSky"))
local Wrap = require(Shared:WaitForChild("ChaseSky")).wrap
local Pace = require(Shared:WaitForChild("Pace"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local M = Enum.Material
local V, move, turn, sin = Vector3.new, CFrame.new, CFrame.Angles, math.sin
local WIDE, DEEP, HIGH = MapSky.WIDE, MapSky.DEEP, MapSky.HIGH
local BOW = { { 255, 96, 96 }, { 255, 178, 84 }, { 255, 236, 110 }, { 120, 226, 140 }, { 110, 180, 255 }, { 186, 130, 245 } }
local BENDS = 12 -- из скольких кусков дуга радуги

type Drop = { part: Part, x: number, y: number, z: number, seed: number }
local folder = Instance.new("Folder")
folder.Name = "MapWeather"
local drops: { Drop } = {}
local rings: { { part: Part, born: number } } = {}
local bow: { Part } = {}
local bowSeen = 0 -- насколько радуга проявилась
local sky: MapSky.Sky? = nil
local power, target = 0, 0 -- погода начинается и кончается плавно
local clock, check, nextRing, ring = 0, 0, 0, 0
local flash = Instance.new("ColorCorrectionEffect") -- зарница
flash.Name, flash.Enabled = "MapFlash", false
flash.Parent = game:GetService("Lighting")
local pace, weak, odd = Pace.new(), false, false

local function part(size: Vector3, color: { number }, alpha: number, material: Enum.Material, egg: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, Color3.fromRGB(color[1], color[2], color[3]), alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	return p
end

local function wipe()
	for _, d in drops do
		d.part:Destroy()
	end
	for _, r in rings do
		r.part:Destroy()
	end
	table.clear(drops)
	table.clear(rings)
end

local function begin(new: MapSky.Sky)
	wipe()
	sky = new
	for n = 1, new.drops do
		local c = new.color[n % #new.color + 1]
		local p = if new.fall == "rain" then part(V(0.14, 3.8, 0.14), c, 0.5, M.Neon)
			elseif new.fall == "snow" then part(Vector3.one * (0.5 + n % 3 * 0.2), c, 0.1, M.Neon, true)
			elseif new.fall == "leaf" then part(V(1.3, 0.1, 0.75), c, 0, M.SmoothPlastic, true)
			elseif new.fall == "star" then part(V(0.35, 0.35, 11), c, 0.15, M.Neon)
			else part(Vector3.one * (0.22 + n % 3 * 0.08), c, 0.15, M.Neon, true)
		drops[n] = { part = p, x = (n * 0.618 % 1) * 2 * WIDE, y = (n * 0.355 % 1) * HIGH, z = (n * 0.674 % 1) * 2 * DEEP, seed = n * 1.7 }
	end
	if new.fall == "rain" then
		for n = 1, 10 do
			rings[n] = { part = part(V(1, 0.05, 1), { 214, 236, 255 }, 1, M.Neon, true), born = -9 }
			rings[n].part.Parent = folder
		end
	end
end

-- Радуга стоит за северным краем карты: её видно перед стартом и на параде.
local function buildBow()
	local radius = Level.size * 0.36
	local base = move(0, -6, -Level.size * 0.5 - 14)
	for band, color in BOW do
		local r = radius - band * 2.6
		for n = 1, BENDS do
			local a = math.pi * (n - 0.5) / BENDS
			local p = part(V(r * math.pi / BENDS * 1.04, 2.6, 0.4), color, 1, M.Neon)
			p.CFrame = base * move(math.cos(a) * r, math.sin(a) * r, 0) * turn(0, 0, a + math.pi / 2)
			p.Parent = folder
			table.insert(bow, p)
		end
	end
end
local function dropBow()
	for _, p in bow do
		p:Destroy()
	end
	table.clear(bow)
	bowSeen = 0
end

local function scan()
	local count = 0
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:GetAttribute("Echo") then
			count += 1
		end
	end
	local part = math.clamp(count / math.max(#Level.routes - 1, 1), 0, 1)
	local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	folder.Parent = if hide then nil else workspace
	local now = if hide then nil else MapSky.at(Level.id, part)
	target = if now and now == sky then 1 else 0
	if now and now ~= sky and power < 0.02 then
		begin(now)
		target = 1
	elseif not now and power < 0.02 and sky then
		wipe()
		sky = nil
	end
	MapLight.gloom(if now then now.gloom else 0)
	local rainbow = not hide and MapSky.rainbow(Level.id, part)
	if rainbow and #bow == 0 then
		buildBow()
	elseif not rainbow and #bow > 0 then
		dropBow()
	end
	-- Жители раскрывают зонтики: Strollers.client.luau.
	local rain = now ~= nil and now.fall == "rain"
	if (world:GetAttribute("Rain") == true) ~= rain then
		world:SetAttribute("Rain", rain)
	end
	-- Из-под колёс летят брызги или снег (CarLook.luau), у жителей на головах сугробы.
	local fall = if now and (now.fall == "rain" or now.fall == "snow") then now.fall else nil
	if world:GetAttribute("Fall") ~= fall then
		world:SetAttribute("Fall", fall)
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	wipe()
	dropBow()
	sky, power, target, check = nil, 0, 0, 0.5
end)

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.5
		scan()
	end
	power += math.clamp(target - power, -dt * 0.6, dt * 0.6)
	if #bow > 0 and bowSeen < 1 then
		bowSeen = math.min(bowSeen + dt * 0.3, 1)
		for _, p in bow do
			p.Transparency = 1 - 0.38 * bowSeen
		end
	end
	local s = sky
	local light = if s and s.storm and folder.Parent and target == 1 and not calm() then MapSky.flash(clock) else 0
	if light > 0 or flash.Enabled then
		flash.Enabled = light > 0
		flash.Brightness = light * 0.1
	end
	if not s or not folder.Parent then
		return
	end
	odd = not odd
	if weak and odd then
		return
	end
	local step = if weak then dt * 2 else dt
	local wind = s.wind * MapSky.gust(clock)
	local eye = workspace.CurrentCamera.CFrame
	local look, focus = eye.LookVector, eye.Position
	if look.Y < -0.1 then
		focus += look * math.min(focus.Y / -look.Y, 400)
	end
	-- Сцены стоят далеко от карты, там погоды нет.
	local away = math.abs(focus.X) > 300 or math.abs(focus.Z) > 300
	local count = if away then 0 else math.floor(#drops * power * (if weak then 0.4 else 1) * (if calm() then 0.5 else 1) + 0.5)
	for n, d in drops do
		if n > count then
			d.part.Parent = nil
			continue
		end
		d.y = (d.y - s.speed * step) % HIGH
		d.x += wind * step
		if s.fall == "star" then
			-- Звезда пролетает под картой, снаружи: на дорогу не ложится.
			local t = (clock * 0.22 + d.seed) % 3
			d.part.Parent = if t < 1 then folder else nil
			if t < 1 then
				local side = if n % 2 == 0 then 1 else -1
				local x = side * (Level.size * 0.62 + n * 9) + s.wind * t
				d.part.CFrame = CFrame.lookAt(V(x, 20 - s.speed * t, -Level.size * 0.4 + n * 21), V(x + s.wind, 20 - s.speed * (t + 1), -Level.size * 0.4 + n * 21))
				d.part.Transparency = 1 - sin(t * math.pi) * 0.85
			end
			continue
		end
		d.part.Parent = folder
		local x, z = Wrap(d.x, focus.X, WIDE), Wrap(d.z, focus.Z, DEEP)
		if s.fall == "rain" then
			d.part.CFrame = move(x, d.y + 1.3, z) * turn(0, 0, wind / s.speed)
		elseif s.fall == "leaf" then
			d.part.CFrame = move(x + sin(clock * 1.3 + d.seed) * 1.6, d.y, z) * turn(sin(clock * 2 + d.seed), clock + d.seed, 0.5)
		else
			d.part.CFrame = move(x + sin(clock + d.seed) * 0.9, d.y, z + sin(clock * 0.7 + d.seed * 2) * 0.7)
			if s.fall == "glint" then -- искорка то ярче, то слабее
				d.part.Transparency = 0.45 + sin(clock * 2.2 + d.seed) * 0.35
			end
		end
	end
	if #rings > 0 and count > 0 and clock > nextRing then
		nextRing = clock + 0.09
		ring = ring % #rings + 1
		rings[ring].born = clock
		local a = ring * 2.4 + math.floor(clock * 3)
		local r = 6 + (ring * 7 + math.floor(clock * 5)) % 26
		rings[ring].part.CFrame = move(focus.X + math.cos(a) * r, 0.2, focus.Z + sin(a) * r)
	end
	for _, r in rings do
		local k = math.min((clock - r.born) / 0.7, 1)
		r.part.Size = V(0.5 + k * 2.4, 0.05, 0.5 + k * 2.4)
		r.part.Transparency = 0.5 + 0.5 * k
	end
end)
