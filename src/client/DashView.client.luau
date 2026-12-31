-- Рывок на вид (klarik9107): трюк машины, волна по земле, огонь сзади, цветные копии позади и клубы пыли при приземлении.
-- Числа src/shared/DashShow.luau. Машину, водителя и прокачку поворачивает CarLook.setStunt. Стая зверей в HerdView.client.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMotion = require(Shared:WaitForChild("CarMotion"))
local DashShow = require(Shared:WaitForChild("DashShow"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local pi = math.pi
local NEON, PLAIN = Enum.Material.Neon, Enum.Material.SmoothPlastic
local FLOOR = move(0, -1.5, 0) -- пол под серединой машины
local REAR, MIDDLE = move(0, 0.4, 1.9), move(0, 1.5, 0) -- вокруг чего встаёт на дыбы и крутится
local JUMP = 10 -- дальше за кадр: машину переставили

local folder = Instance.new("Folder")
folder.Name = "DashFx"
local function piece(name: string, material: Enum.Material, round: boolean): Part
	local p = Instance.new("Part")
	p.Name, p.Material, p.Size = name, material, V(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if round then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	return p
end
type Ghost = { body: Part, top: Part, age: number, at: CFrame }
local ring: { Part }, dust: { Part }, ghosts: { Ghost }, fire: { Part } = {}, {}, {}, {}
for i = 1, DashShow.RING do
	ring[i] = piece("DashRing", NEON, false)
end
for i = 1, DashShow.DUST do
	dust[i] = piece("DashDust", PLAIN, true)
end
for i = 1, DashShow.GHOSTS do
	ghosts[i] = { body = piece("DashGhost", NEON, false), top = piece("DashGhost", NEON, false), age = math.huge, at = CFrame.identity }
end
-- Два факела, в каждом три слоя: оранжевый, жёлтый, белый.
local HEAT = { rgb(255, 104, 40), rgb(255, 206, 64), rgb(255, 250, 220) }
for i = 1, 6 do
	fire[i] = piece("DashFire", NEON, true)
	fire[i].Color = HEAT[(i - 1) % 3 + 1]
end

local id, look, clock = "", 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local dashing, count, kind = false, 0, "wheelie"
local age, fell, wait, nextGhost = math.huge, math.huge, 0, 1
local start, landed, last = Vector3.zero, Vector3.zero, Vector3.zero
local crashes = 0

local function stop()
	if me then
		CarLook.setStunt(me, CFrame.identity)
	end
	age, fell = math.huge, math.huge
	for _, list in { ring, dust, fire } do
		for _, p in list do
			p.Parent = nil
		end
	end
	for _, g in ghosts do
		g.age, g.body.Parent, g.top.Parent = math.huge, nil, nil
	end
end

local function paint()
	stop()
	id = Level.id
	local function color(i: number): Color3
		local c = Streak.colors[id][(i - 1) % 5 + 1]
		return rgb(c[1], c[2], c[3])
	end
	for i, p in ring do
		p.Color = color(i)
	end
	for i, g in ghosts do
		g.body.Color, g.top.Color = color(i), color(i):Lerp(rgb(255, 255, 255), 0.4)
	end
	for i, p in dust do
		p.Color = color(i):Lerp(rgb(236, 232, 240), 0.75)
	end
end

local function search()
	local found: BasePart? = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") and not c:GetAttribute("UserId") then
			found = c
		end
	end
	if found ~= me then
		stop()
		if found then
			last, crashes = found.Position, found:GetAttribute("Crashes") or 0
		end
	end
	me = found
end

-- Куда повернуть машину относительно пола под ней.
local function stunt(soft: boolean): CFrame
	local y, pitch, roll = DashShow.pose(kind, age, soft)
	local pivot = if kind == "wheelie" then REAR else MIDDLE
	return move(0, y, 0) * pivot * turn(pitch, 0, roll) * pivot:Inverse()
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			stop()
			folder.Parent = nil
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		paint()
	end
	look -= dt
	if look <= 0 or (me and me.Parent ~= world) then
		look = 0.35
		search()
	end
	local root = me
	if not root then
		return
	end
	local at = root.Position
	local hits = root:GetAttribute("Crashes") or 0
	-- Удар или новая поездка: трюк сразу заканчивается, машина стоит ровно.
	if hits > crashes or (at - last).Magnitude > JUMP then
		stop()
	end
	crashes, last = hits, at
	local soft = calm()
	local fast = CarMotion.dashing(CarLook.motion(root, 0))
	local ground = root.CFrame * FLOOR
	if fast and not dashing and age > DashShow.LONG then
		count += 1
		kind = DashShow.which(count, soft, at.Y > 2.2)
		age, wait, start = 0, 0, V(at.X, 0, at.Z)
	end
	dashing = fast
	if age > DashShow.LONG + DashShow.PUFF + DashShow.FADE and age < math.huge then
		stop()
	end
	if age < math.huge then
		local before = age
		age += dt
		CarLook.setStunt(root, if age < DashShow.LONG then stunt(soft) else CFrame.identity)
		if before < DashShow.LONG and age >= DashShow.LONG and DashShow.lands(kind) then
			fell, landed = 0, V(at.X, 0, at.Z)
		end
		-- Копии остаются там, где машина только что была, в той же позе.
		wait -= dt
		if age < 0.4 and wait <= 0 and not weak and not soft then
			wait = DashShow.STEP
			local g = ghosts[nextGhost]
			nextGhost = nextGhost % #ghosts + 1
			g.age, g.at = 0, ground * CarLook.stunt(root)
		end
	end
	local far, thick = DashShow.ring(age)
	for i, p in ring do
		if thick > 0.03 and not (weak and i % 2 == 0) then
			local a = i / #ring * pi * 2
			p.Size = V(far * 0.42, 0.25 + 0.5 * thick, 0.7 * thick)
			p.CFrame = move(start) * turn(0, a, 0) * move(0, 0.45, far)
			p.Parent = folder
		else
			p.Parent = nil
		end
	end
	for _, g in ghosts do
		g.age += dt
		local size = DashShow.ghost(g.age)
		if size > 0.05 then
			g.body.Size, g.body.CFrame = V(2.5, 0.9, 4) * size, g.at * move(0, 1.1, 0)
			g.top.Size, g.top.CFrame = V(1.9, 0.9, 1.9) * size, g.at * move(0, 1.1 + 0.85 * size, 0.4 * size)
			g.body.Parent, g.top.Parent = folder, folder
		else
			g.body.Parent, g.top.Parent = nil, nil
		end
	end
	local long = DashShow.fire(age, clock, soft)
	local tail = ground * CarLook.stunt(root)
	for i, p in fire do
		if long > 0.05 then
			local layer = (i - 1) % 3 -- внутренний слой короче и тоньше
			local size = 1 - layer * 0.28
			local reach = 4.6 * long * size
			p.Size = V(1.25 * size, 1.25 * size, reach)
			p.CFrame = tail * move((if i <= 3 then -1 else 1) * 0.75, 1 + layer * 0.12, 2.1 + reach / 2)
			p.Parent = folder
		else
			p.Parent = nil
		end
	end
	fell += dt
	local out, y, size = DashShow.puff(fell)
	for i, p in dust do
		if size > 0.05 and not weak then
			local a = i / #dust * pi * 2
			p.Size = V(size, size * 0.8, size) * 1.7
			p.CFrame = move(landed) * move(math.cos(a) * out, y, math.sin(a) * out)
			p.Parent = folder
		else
			p.Parent = nil
		end
	end
end)
