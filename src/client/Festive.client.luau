-- Праздник у дома (klarik9107): куда привезли посылку, там до конца смены стоит украшение, между домами гирлянды.
-- Ничего твёрдого. Места и гирлянды считает src/shared/Festive.luau, украшения карт в FestiveModels.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Festive = require(Shared:WaitForChild("Festive"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local FestiveModels = require(script.Parent:WaitForChild("FestiveModels"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local SEEN = 70 -- дальше от камеры не качаем
local COLORS = { Color3.fromRGB(255, 214, 120), Color3.fromRGB(255, 140, 130), Color3.fromRGB(130, 220, 255), Color3.fromRGB(160, 240, 150) }

type House = { spot: Festive.Spot, body: PetModel.Body, age: number, push: number, still: boolean, flare: boolean }
type Lamp = { at: Festive.Bulb, part: Part, lit: number }
local folder = Instance.new("Folder")
folder.Name = "Festive"
local spots: { Festive.Spot }, bulbs: { Festive.Bulb } = {}, {}
local houses: { House } = {}
local lamps: { Lamp } = {}
local map, done, clock, check, turnOf = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false
local driver: BasePart? = nil
local parade = false

local function clear()
	for _, h in houses do
		h.body.model:Destroy()
	end
	for _, l in lamps do
		l.part:Destroy()
	end
	table.clear(houses)
	table.clear(lamps)
	done = 0
end

local function put(h: House, grow: number, sway: number)
	local s = h.spot
	PetModel.place(h.body, move(s.x, 0.1, s.z) * turn(0, s.yaw, 0), { sway = turn(sway, 0, sway * 0.7), spin = turn(0, clock * 1.4, 0) }, math.max(grow, 0.02))
end

-- trip: сколько посылок уже довезли.
local function decorate(trip: number)
	for _, s in spots do
		if s.trip > done and s.trip <= trip then
			local tone = Festive.tone(Level.routes[s.trip].id)
			local body = FestiveModels.new(map, Color3.fromRGB(tone[1], tone[2], tone[3]))
			local h = { spot = s, body = body, age = 0, push = 0, still = false, flare = false }
			put(h, 0, 0)
			body.model.Parent = folder
			table.insert(houses, h)
		end
	end
	for _, b in bulbs do
		if b.trip > done and b.trip <= trip and (not weak or b.order % 2 == 0) then
			local p = Instance.new("Part")
			p.Name, p.Size, p.Color, p.Material = "Bulb", Vector3.new(0.5, 0.62, 0.5), COLORS[b.order % #COLORS + 1], Enum.Material.Neon
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Transparency = 1
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
			p.CFrame = move(b.x, b.y, b.z)
			p.Parent = folder
			table.insert(lamps, { at = b, part = p, lit = 1 })
		end
	end
	done = trip
end

local function scan()
	driver = nil
	local race, count = false, 0
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") then
			if child:GetAttribute("Echo") then
				count += 1
			else
				driver = child
			end
			race = race or child:GetAttribute("UserId") ~= nil
		end
	end
	local hide = race or world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	folder.Parent = if hide then nil else workspace
	if hide then
		return
	end
	if map ~= Level.id then
		clear()
		map = Level.id
		spots = Festive.spots(Level)
		bulbs = Festive.bulbs(spots, Level.size)
	end
	if count < done then
		clear() -- новая смена
	end
	if count > done then
		decorate(count)
	end
	-- Дверь следующей доставки рядом: украшение на это время прячем, чтобы не закрывало получателя.
	local door = world:FindFirstChild("Doorstep")
	local lamp = door and door:FindFirstChild("Lamp")
	parade = door == nil and count >= #Level.routes - 1
	for _, h in houses do
		local free = not (lamp and lamp:IsA("BasePart")) or ((lamp :: BasePart).Position - Vector3.new(h.spot.x, (lamp :: BasePart).Position.Y, h.spot.z)).Magnitude > 4
		h.body.model.Parent = if free then folder else nil
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	clear()
	map, check = "", 0.6
end)

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.4
		scan()
	end
	if not folder.Parent or #houses == 0 then
		return
	end
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * (focus.Y / -eye.LookVector.Y)
	end
	local car = if driver and driver.Parent then driver.Position else nil
	local quiet = calm()
	for _, h in houses do
		h.age += dt
		local near = math.abs(h.spot.x - focus.X) < SEEN and math.abs(h.spot.z - focus.Z) < SEEN
		if car and (car.X - h.spot.x) ^ 2 + (car.Z - h.spot.z) ^ 2 < 90 then
			h.push = 1 -- машина рядом: ветерок
		end
		h.push = math.max(h.push - dt * 0.7, 0)
		if h.age < 1 then
			put(h, Festive.grow(h.age), 0)
		elseif parade and not quiet then
			put(h, 1 + math.abs(sin(clock * 6 + h.spot.trip)) * 0.12, sin(clock * 6 + h.spot.trip) * 0.2)
			h.still = false
		elseif near and not weak then
			put(h, 1, sin(clock * 1.6 + h.spot.trip) * 0.05 + sin(clock * 11) * 0.22 * h.push)
			h.still = false
		elseif not h.still then
			put(h, 1, 0)
			h.still = true
		end
	end
	-- Лампочки: по очереди, несколько за кадр. Вечером по гирлянде бежит мягкая волна.
	local dark = MapLight.dark()
	for _ = 1, math.min(#lamps, 12) do
		turnOf = turnOf % #lamps + 1
		local l = lamps[turnOf]
		local wave = if quiet or weak then 0.5 else 0.5 + 0.5 * sin(clock * (if parade then 5 else 1.8) - l.at.order * 0.9 - l.at.trip)
		local want = if parade then 0.35 * (1 - wave) else (1 - dark) * 0.35 + (1 - wave) * 0.4 * dark
		want = math.floor(want * 10 + 0.5) / 10
		if want ~= l.lit then
			l.lit = want
			l.part.Transparency = want
		end
	end
end)
