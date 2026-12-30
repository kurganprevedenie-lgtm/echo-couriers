-- Жители гуляют по карте (klarik9107): ходят в стороне от дорог, стоят, машут машине и подпрыгивают, если она пронеслась рядом.
-- Гуляют те, кому посылку ещё не привезли. Только картинка, не твёрдые. Кто и где, решает src/shared/Strolls.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Riders = require(Shared:WaitForChild("Riders"))
local Strolls = require(Shared:WaitForChild("Strolls"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local Gait = require(Shared:WaitForChild("Gait"))
local Pace = require(Shared:WaitForChild("Pace"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local goal = world:WaitForChild("Goal") :: BasePart
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local HEIGHT = 4.4 -- как у получателя у двери
local SEEN = 62 -- дальше от камеры не двигаем: телефону легче

type Person = { id: string, home: number, walker: Strolls.Walker, model: Model, face: FaceRig.Rig, pose: (t: number) -> any, lamp: PointLight, hello: number }
local people: { Person } = {}
local homes: { Strolls.Home } = {}
local map = "" -- для какой карты посчитаны места
local folder = Instance.new("Folder")
folder.Name = "Strollers"

local pace, weak, odd = Pace.new(), false, false
local clock, check = 0, 0
local driver: BasePart? = nil
local last = Vector3.zero -- где машина была в прошлый раз

local function random(): number
	return math.random()
end

-- Поза прямо сейчас: шаг, взмах рукой, испуганный прыжок, спокойное дыхание.
local function posture(p: Person, t: number): any
	local w = p.walker
	local at = move(w.x, 0.1, w.z) * turn(0, w.yaw, 0)
	if w.mode == "scare" then
		local up = sin((1 - w.jump) * math.pi)
		return {
			root = at * move(0, up * 1.7, 0) * turn(0, 0, sin(t * 26) * 0.05), head = turn(-0.2, 0, 0),
			armL = turn(2.3 * up, 0, 0), armR = turn(2.3 * up, 0, 0), wingL = turn(0, 0, up), wingR = turn(0, 0, -up),
		}
	end
	local g = Gait.pose(w.phase, w.power, false)
	local calm = 1 - w.power
	local breath = sin(t * 2 + w.seed) * calm
	local wave = p.hello
	local flap = sin(t * 9) * 0.35 * wave
	return {
		root = at * move(0, g.bob + math.abs(breath) * 0.05, 0) * turn(0, 0, g.roll * 0.6),
		head = turn(g.nod - 0.1 * wave, sin(t * 0.8 + w.seed * 2) * 0.35 * calm * (1 - wave), breath * 0.04),
		armL = turn(g.armL + breath * 0.05, 0, 0),
		armR = turn(g.armR * (1 - wave) + 2.6 * wave, 0, flap),
		wingL = turn(0, 0, sin(t * 5) * 0.12 + flap), wingR = turn(0, 0, -sin(t * 5) * 0.12 - flap),
	}
end

local function leave(i: number)
	people[i].model:Destroy()
	table.remove(people, i)
end
local function clear()
	for i = #people, 1, -1 do
		leave(i)
	end
end

local function arrive(id: string, home: number)
	local size = Riders.get(id).size
	local model = Cutscene.actor(id, home, HEIGHT * size, HEIGHT * size)
	local lamp = Instance.new("PointLight") -- вечером у каждого свой фонарик
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = Color3.fromRGB(255, 214, 150), 10, 0, false
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery, d.CanTouch, d.CastShadow = false, false, false
			if d.Name == "Head" and not lamp.Parent then
				lamp.Parent = d
			end
		end
	end
	local walker = Strolls.new(homes[home], home, 1 / math.max(size, 0.5) ^ 0.4)
	local face = FaceRig.new(model)
	local person: Person
	local show: any = { beat = 1, sounds = {}, colors = {}, groups = Dances.get(id).groups, dance = function(t: number)
		return posture(person, t)
	end }
	person = { id = id, home = home, walker = walker, model = model, face = face, pose = Dances.rig(model, show, CFrame.identity), lamp = lamp, hello = 0 }
	person.pose(clock)
	model.Parent = folder
	table.insert(people, person)
end

local function trip(): number
	for i, route in Level.routes do
		if math.abs(goal.Position.X - route.gx) < 0.1 and math.abs(goal.Position.Z - route.gz) < 0.1 then
			return i
		end
	end
	return 1
end

local function scan()
	driver = nil
	local race = false
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:IsA("BasePart") then
			if not child:GetAttribute("Echo") then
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
		homes = Strolls.homes(Strolls.COUNT)
	end
	local now = trip()
	local who = Strolls.who(now, if weak then 2 else math.min(#homes, Strolls.COUNT))
	local taken = {}
	for i = #people, 1, -1 do
		if table.find(who, people[i].id) then
			taken[people[i].home] = true
		else
			leave(i) -- его очередь: ждёт уже у двери
		end
	end
	local dark = Daylight.dark(map, (now - 1) / #Level.routes)
	for _, p in people do
		p.lamp.Brightness = if weak or dark < 0.5 then 0 else dark * 1.1
	end
	for _, id in who do
		local here = false
		for _, p in people do
			here = here or p.id == id
		end
		if not here then
			for home = 1, #homes do
				if not taken[home] then
					arrive(id, home)
					return -- по одному за раз, чтобы игра не дёргалась
				end
			end
		end
	end
end

world:GetAttributeChangedSignal("Level"):Connect(function()
	clear()
	check = 1
end)

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	check -= dt
	if check <= 0 then
		check = 0.35
		scan()
	end
	if not folder.Parent then
		return
	end
	odd = not odd
	if weak and odd then
		return
	end
	local step = if weak then dt * 2 else dt
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * (focus.Y / -eye.LookVector.Y)
	end
	local car: Strolls.Car? = nil
	if driver and driver.Parent then
		local at = driver.Position
		car = { x = at.X, z = at.Z, speed = (at - last).Magnitude / math.max(step, 1e-3) }
		last = at
	end
	for _, p in people do
		local w = p.walker
		Strolls.step(w, step, car, random)
		local near = (w.x - focus.X) ^ 2 + (w.z - focus.Z) ^ 2 < SEEN * SEEN
		if near or focus.Y > 90 then
			p.hello += ((if w.mode == "wave" then 1 else 0) - p.hello) * (1 - math.exp(-7 * step))
			p.pose(clock)
			FaceRig.update(p.face, clock + w.seed, 1, if w.mode == "scare" then 1 else 0)
		end
	end
end)
