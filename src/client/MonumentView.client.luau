-- Памятники доставок на вид (klarik9107): посылка доставлена, рядом растёт постамент, с неба падает золотая фигура карты, летят монеты.
-- Места и движение src/shared/Monuments.luau, фигуры из StreakModels.luau. Не твёрдые, стоят у обочин, рисуются только рядом с машиной.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Decor = require(Shared:WaitForChild("Decor"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Monuments = require(Shared:WaitForChild("Monuments"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))
local StreakModels = require(script.Parent:WaitForChild("StreakModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn, rgb = CFrame.new, CFrame.Angles, Color3.fromRGB
local GOLD, DEEP, STONE, WHITE = rgb(255, 204, 72), rgb(224, 150, 44), rgb(238, 232, 222), rgb(255, 250, 226)
local SCALE, HIGH = 4, 4.4 -- размер фигуры и высота её середины
local LOOK = turn(-0.5, 0, 0) -- чуть лицом к камере

local folder = Instance.new("Folder")
folder.Name = "Monuments"
type Statue = { spot: Monuments.Spot, base: PetModel.Body, top: PetModel.Body, age: number, hit: boolean, shown: boolean }
local statues: { [number]: Statue } = {}
local coins: { Part } = {}
for i = 1, Monuments.COINS do
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Color, p.Material = "GoldCoin", Enum.PartType.Cylinder, Vector3.new(0.2, 1, 1), GOLD, Enum.Material.Neon
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	coins[i] = p
end

local id, look, clock, run = "", 0, 0, 0
local spots: { [number]: Monuments.Spot }? = nil
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local done = -1 -- сколько доставок уже с памятниками. -1: ещё не смотрели
local fresh: Statue? = nil

local function make(name: string, build: (any) -> (), scale: number): PetModel.Body
	local body = PetModel.make(name, build, scale)
	for _, p in body.pieces do
		p.part.CastShadow = false
	end
	return body
end

local function clear()
	for _, s in statues do
		s.base.model:Destroy()
		s.top.model:Destroy()
	end
	table.clear(statues)
	for _, p in coins do
		p.Parent = nil
	end
	fresh, done = nil, -1
end

local function add(route: number, new: boolean)
	local spot = spots and spots[route]
	if not spot or statues[route] then
		return
	end
	local c = Streak.colors[id][(route - 1) % 5 + 1]
	local tone = rgb(c[1], c[2], c[3])
	local base = make("MonumentBase", function(k)
		k.up(0, 0.5, 0, 0.5, 4.2, STONE)
		k.up(0, 0.98, 0, 0.5, 3.3, tone)
		k.up(0, 1.5, 0, 0.6, 2.4, STONE)
		k.up(0, 1.26, 0, 0.16, 3.5, GOLD, Enum.Material.Neon)
	end, 1)
	local top = make("MonumentTop", function(k)
		StreakModels[id](k, GOLD)
	end, SCALE)
	for i, p in top.pieces do
		-- Всё золотое, но выпуклости светлее, а тёмное темнее: фигуру видно.
		local own = p.part.Color
		local light = (own.R + own.G + own.B) / 3
		p.part.Color = if light > 0.85 then WHITE elseif light < 0.35 then DEEP else GOLD:Lerp(DEEP, i % 3 * 0.22)
	end
	local s = { spot = spot, base = base, top = top, age = if new then 0 else 99, hit = not new, shown = false }
	statues[route] = s
	if new then
		fresh = s
	end
end

local function build()
	clear()
	spots = nil
	run += 1
	local mine = run
	id = Level.id
	while not Decor.known[id] do -- места мелочей считает DecorView
		task.wait(0.2)
		if mine ~= run or Level.id ~= id then
			return
		end
	end
	spots = Monuments.spots(Decor.known[id])
end

local function search()
	local found: BasePart? = nil
	local count = 0
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			if c:GetAttribute("Echo") then
				count += 1
			elseif not c:GetAttribute("UserId") then
				found = c
			end
		end
	end
	me = found
	if not found or not spots then
		return
	end
	if found:GetAttribute("Empty") then
		count += 1
	end
	count = math.min(count, #Level.routes)
	if done > count then -- новая смена
		clear()
	end
	for route = 1, count do
		add(route, done >= 0 and route == count and count == done + 1)
	end
	done = count
end

local function hide(s: Statue)
	if s.shown then
		s.shown = false
		s.base.model.Parent, s.top.model.Parent = nil, nil
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			for _, s in statues do
				hide(s)
			end
			folder.Parent = nil
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		id = Level.id
		task.spawn(build)
	end
	look -= dt
	if look <= 0 then
		look = 0.25
		search()
	end
	local root = me
	if not root or not root.Parent then
		return
	end
	local at = root.Position
	local soft = calm()
	local party = done >= #Level.routes
	for route, s in statues do
		s.age += dt
		local gap = (s.spot.x - at.X) ^ 2 + (s.spot.z - at.Z) ^ 2
		if gap > (if weak then 36 else Monuments.SEE) ^ 2 then
			hide(s)
			continue
		end
		local base, y, squash = Monuments.pose(s.age, soft)
		if not s.shown and base > 0 then
			s.shown = true
			s.base.model.Parent = folder
		end
		if not s.shown then
			continue
		end
		if s.age < 4 or s.base.shown < 1 then -- постамент стоит: двигаем, только пока растёт
			PetModel.place(s.base, move(s.spot.x, -1.6 * (1 - base), s.spot.z), {}, math.max(base, 0.05))
		end
		if squash > 0.03 then
			if party and s.age > 3 then
				y += Monuments.dance(route, clock, soft)
			end
			local spin = if soft then 0 else math.sin(clock * 1.3 + route) * 0.5
			PetModel.place(s.top, move(s.spot.x, HIGH + y + (squash - 1) * 1.6, s.spot.z) * LOOK * turn(0, spin, 0), {}, squash)
			s.top.model.Parent = folder
		end
		if not s.hit and s.age > Monuments.WAIT + Monuments.RISE + Monuments.FALL then
			s.hit = true
			SoundFx.bump()
			SoundFx.pickup()
		end
	end
	local new = fresh
	if new then
		for i, p in coins do
			local x, y, z, size = Monuments.coin(i, new.age)
			if size > 0.05 and y > 0.3 and new.shown and not soft and not (weak and i % 2 == 0) then
				p.Size = Vector3.new(0.2, 1.1 * size, 1.1 * size)
				p.CFrame = move(new.spot.x + x, y, new.spot.z + z) * turn(clock * 9 + i, i, 0)
				p.Parent = folder
			else
				p.Parent = nil
			end
		end
		if new.age > 5 then
			fresh = nil
		end
	end
end)
