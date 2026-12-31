-- Парад и фото красиво (klarik9107): дорожка за твоей машиной, лепестки от жителей, оркестр у финиша, шары над колонной,
-- новые рамки и позы, задник по погоде и вечерние лампы. Числа в src/shared/ParadeShow.luau.
-- Парадом управляют Main и UiPhoto.luau, здесь только смотрим, открыты ли их окна.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local ParadeShow = require(Shared:WaitForChild("ParadeShow"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Photo = require(Shared:WaitForChild("Photo"))
local RaceShow = require(Shared:WaitForChild("RaceShow"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local Confetti = require(script.Parent:WaitForChild("Confetti")) :: any
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))

-- Новые позы и рамки кнопки листают сами. «Без рамки» остаётся последней.
for _, pose in ParadeShow.poses do
	table.insert(Photo.poses, pose)
end
for _, frame in ParadeShow.frames do
	table.insert(Photo.frames, #Photo.frames, frame :: any)
end

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local UiPhoto = require(script.Parent:WaitForChild("UiPhoto"))
local screens = Players.LocalPlayer:WaitForChild("PlayerGui")
local paradeGui = screens:WaitForChild("ParadeUi") :: ScreenGui
local photoGui = screens:WaitForChild("PhotoFrame") :: ScreenGui

local M = Enum.Material
local rgb, V, move, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, GOLD, RED = rgb(250, 252, 255), rgb(26, 32, 52), rgb(255, 206, 78), rgb(232, 76, 76)
local BOW = { rgb(255, 96, 96), rgb(255, 178, 84), rgb(255, 236, 110), rgb(120, 226, 140), rgb(110, 180, 255), rgb(186, 130, 245) }
local GAY = { rgb(255, 122, 110), rgb(255, 206, 90), rgb(120, 214, 140), rgb(104, 172, 255), rgb(196, 146, 250), rgb(255, 152, 200) }

local folder = Instance.new("Folder")
folder.Name = "ParadeLife"
local pace, weak, clock = Pace.new(), false, 0

local function part(shape: string, size: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = (Enum.PartType :: any)[shape]
	p.Size, p.Color, p.Material = size, color, material or M.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

-- Инструменты. Лицо в -Z, играет их персонаж за ними. Руки поднимает сам персонаж.
local TOOLS = {
	drum = function(k)
		k.tube(0, 0, 0, 1.3, 2.4, 2.4, RED, turn(0, math.pi / 2, 0)) k.both(function(s) k.tube(0, 0, s * 0.62, 0.16, 2.55, 2.55, WHITE, turn(0, math.pi / 2, 0)) end)
		for n = 0, 5 do local a = n * math.pi / 3 k.box(math.cos(a) * 1.22, math.sin(a) * 1.22, 0, 0.14, 0.14, 1.2, GOLD) end
	end,
	trumpet = function(k)
		k.tube(0, 0, -0.6, 2.2, 0.3, 0.3, GOLD, turn(0, math.pi / 2, 0)) k.tube(0, 0, -1.8, 0.5, 1.1, 1.1, GOLD, turn(0, math.pi / 2, 0)) k.egg(0, 0, -2.05, 0.8, 0.8, 0.2, INK)
		for n = 0, 2 do k.up(0, 0.3, -0.3 - n * 0.28, 0.4, 0.18, WHITE) end
	end,
	cymbals = function(k)
		k.both(function(s) k.tube(s * 0.5, 0, 0, 0.12, 2, 2, GOLD) k.egg(s * 0.62, 0, 0, 0.4, 0.6, 0.6, GOLD) end)
	end,
	tuba = function(k)
		k.tube(0.3, 0.2, 0, 1.6, 0.9, 0.9, GOLD, turn(0, 0, math.pi / 2)) k.tube(0.3, 1.5, 0, 0.9, 2, 2, GOLD, turn(0, 0, math.pi / 2)) k.egg(0.3, 1.95, 0, 1.6, 0.2, 1.6, INK)
		k.tube(-0.4, -0.3, 0, 0.5, 1.8, 1.8, rgb(236, 176, 60), turn(0, math.pi / 2, 0)) k.egg(-0.4, -0.3, 0, 1, 1, 0.6, INK)
	end,
}

type Tile = { part: Part, age: number, flat: CFrame }
type Player = { kind: string, pose: any, model: Model, tool: PetModel.Body, x: number, z: number, yaw: number, notes: { Part } }
type Car = { root: BasePart, last: Vector3, vx: number, vz: number, parts: { { ball: Part, rope: Part } } }
local tiles: { Tile } = {}
local tileAt = 0
local lastTile: Vector3? = nil
local petals: { { part: Part, from: Vector3, age: number, seed: number } } = {}
local throwAt, petalAt = 0, 0
local band: { Player } = {}
local cars: { Car } = {}
local scenery: { Part } = {}
local lamps: { { stand: Part, bulb: Part, spot: Part, light: PointLight } } = {}
local running, left = false, 0

local function clear()
	folder:ClearAllChildren()
	for _, list in { tiles, petals, band, cars, scenery, lamps } :: { any } do
		table.clear(list)
	end
	tileAt, petalAt, lastTile = 0, 0, nil
	folder.Parent = nil
end

local function buildBand(colors: { Color3 })
	local spots, people = RaceShow.stands(), Level.peopleOf(Level.id)
	local goal = Level.routes[#Level.routes]
	table.sort(spots, function(a, b)
		return (a.x - goal.gx) ^ 2 + (a.z - goal.gz) ^ 2 < (b.x - goal.gx) ^ 2 + (b.z - goal.gz) ^ 2
	end)
	for n = 1, math.min(#ParadeShow.BAND, #spots, if weak then 2 else 4) do
		local kind, at, who = ParadeShow.BAND[n], spots[n], people[(n * 2) % #people + 1].id
		local tall = 4.2
		local model = Cutscene.actor(who, n, tall, tall)
		local now: any = { hop = 0, arm = 0 }
		local pose = Dances.rig(model, { beat = 1, sounds = {}, colors = {}, groups = Dances.get(who).groups, dance = function(t: number)
			now.hop, now.arm = ParadeShow.play(kind, t, calm())
			return {
				root = move(at.x, 0.5 + now.hop, at.z) * turn(0, at.yaw, 0), head = turn(0.1 * math.sin(t * math.pi * 2), 0, 0),
				armL = turn(0.6 + now.arm * 0.8, 0, 0), armR = turn(0.6 + (if kind == "drum" then 1 - now.arm else now.arm) * 0.8, 0, 0),
			}
		end } :: any, CFrame.identity)
		local tool = PetModel.make("Tool", TOOLS[kind], 0.85)
		local box = part("Cylinder", V(0.5, 4, 4), colors[n % #colors + 1])
		box.CFrame = move(at.x, 0.25, at.z) * turn(0, 0, math.pi / 2)
		local notes = {}
		for q = 1, 2 do
			notes[q] = part("Ball", Vector3.one * 0.6, GAY[(n + q * 2) % #GAY + 1], M.Neon)
			notes[q].Parent = folder
		end
		model.Parent, tool.model.Parent, box.Parent = folder, folder, folder
		table.insert(band, { kind = kind, pose = pose, model = model, tool = tool, x = at.x, z = at.z, yaw = at.yaw, notes = notes })
	end
end

local function start()
	clear()
	local colors = (Confetti[Level.id] or Confetti.dock)[1]
	for n = 1, ParadeShow.TILES do
		tiles[n] = { part = part("Block", V(0.1, 0.1, 0.1), if n % 2 == 0 then colors[1] else colors[2]), age = -1, flat = CFrame.identity }
	end
	for n = 1, if weak then 16 else 48 do
		petals[n] = { part = part("Block", V(0.45, 0.06, 0.6), colors[n % #colors + 1]), from = V(0, 0, 0), age = -1, seed = n }
	end
	buildBand(colors)
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			local car: Car = { root = c, last = c.Position, vx = 0, vz = 0, parts = {} }
			for n = 1, if weak then 1 else 3 do
				local color = GAY[(#cars + n * 2) % #GAY + 1]
				local ball, rope = part("Ball", Vector3.one * 1.5, color), part("Block", V(0.06, 1, 0.06), WHITE)
				ball.Name = "Balloon"
				ball.Parent, rope.Parent = folder, folder
				car.parts[n] = { ball = ball, rope = rope }
			end
			table.insert(cars, car)
		end
	end
	folder.Parent = workspace
end

local function driverOf(): BasePart?
	for _, c in cars do
		if c.root.Parent and not c.root:GetAttribute("Echo") then
			return c.root
		end
	end
	return nil
end

-- Задник и лампы: собираем, когда впервые открыли фото.
local function buildScenery()
	local kind = ParadeShow.back(Level.id)
	local colors = (Confetti[Level.id] or Confetti.dock)[1]
	for n = 1, ParadeShow.BACK do
		local p
		if kind == "rainbow" then
			p = part("Block", V(12.5, 1.5, 0.4), BOW[(n - 1) % 6 + 1], M.Neon)
			p.Transparency = 0.35
		elseif kind == "stars" then
			p = part("Block", V(0.6, 0.6, 0.2), if n % 3 == 0 then GOLD else WHITE, M.Neon)
		elseif kind == "clouds" then
			p = part("Ball", Vector3.one * (3 + n % 4), WHITE)
			p.Transparency = 0.15
		else
			p = part("Block", if kind == "flakes" then V(0.5, 0.5, 0.1) else V(0.6, 0.12, 0.8), if kind == "flakes" then WHITE else colors[n % #colors + 1], if kind == "sparks" then M.Neon else nil)
		end
		p.Name = "Back"
		scenery[n] = p
	end
	for n = 1, 2 do -- две лампы по бокам: вечером лицо видно
		local light = Instance.new("PointLight")
		light.Range, light.Color, light.Shadows = 18, rgb(255, 232, 196), false
		local lamp = { stand = part("Cylinder", V(5, 0.3, 0.3), INK), bulb = part("Ball", Vector3.one * 1.1, rgb(255, 240, 210), M.Neon), spot = part("Cylinder", V(0.06, 9, 9), rgb(255, 232, 180), M.Neon), light = light }
		lamp.spot.Transparency = 0.82
		light.Parent = lamp.bulb
		lamps[n] = lamp
	end
end

local function showScenery(on: boolean)
	local view = UiPhoto.view
	if on and #scenery == 0 then
		buildScenery()
	end
	local parent = if on and view then folder else nil
	for _, p in scenery do
		p.Parent = parent
	end
	local dark = Daylight.dark(Level.id, 1)
	for _, l in lamps do
		for _, p in { l.stand, l.bulb, l.spot } do
			p.Parent = if dark > 0.3 then parent else nil
		end
		l.light.Brightness = dark * 1.4
	end
	if not (on and view) then
		return
	end
	-- Камера смотрит на машину: место, где её взгляд доходит до высоты водителя.
	local camera = workspace.CurrentCamera.CFrame
	local look = camera.LookVector
	local far = if look.Y < -0.05 then (Photo.FOCUS - camera.Position.Y) / look.Y else view.far
	local at = camera.Position + look * math.clamp(far, 1, 90)
	local yaw = view.turn -- от машины к камере
	local base = move(at.X, 0, at.Z) * turn(0, yaw, 0) -- -Z от камеры за машину
	local kind, quiet = ParadeShow.back(Level.id), calm()
	for n, p in scenery do
		p.Parent = if weak and n % 2 == 0 and kind ~= "rainbow" then nil else p.Parent
		local x, y, deep = ParadeShow.spot(kind, n, clock, quiet)
		local place = base * move(x, y, -deep)
		if kind == "rainbow" then
			local k = (n - 1) // 6
			p.CFrame = place * turn(0, 0, math.pi * (0.1 + 0.8 * k / 4) + math.pi / 2)
		elseif kind == "clouds" then
			p.CFrame = place
		else
			p.CFrame = place * turn(if quiet then 0 else clock * 1.2 + n, 0, clock * 0.6 + n)
		end
	end
	for n, l in lamps do
		local s = if n == 1 then -1 else 1
		local place = base * move(s * 6.5, 0, 1)
		l.stand.CFrame = place * move(0, 2.5, 0) * turn(0, 0, math.pi / 2)
		l.bulb.CFrame = place * move(0, 5.2, 0)
		l.spot.CFrame = base * move(s * 3, 0.14, 0) * turn(0, 0, math.pi / 2)
	end
end

local link: RBXScriptConnection
link = RunService.RenderStepped:Connect(function(dt)
	if not script.Parent then
		link:Disconnect()
		return
	end
	weak = Pace.feed(pace, dt)
	local photo = photoGui.Enabled
	local on = paradeGui.Enabled or photo
	if on and not running then
		start()
	end
	left = if on then 6 else left - dt -- праздник ещё немного виден на экране итогов
	running = on or running and left > 0 and #cars > 0 and cars[#cars].root.Parent ~= nil
	if not running then
		if folder.Parent then
			clear()
		end
		return
	end
	local step = if photo then 0 else math.min(dt, 0.1) -- в фоторежиме всё замерло, живёт только задник
	clock += math.min(dt, 0.1)
	local quiet = calm()

	-- Дорожка.
	local me = driverOf()
	if me and not photo then
		local at = V(me.Position.X, 0, me.Position.Z)
		local from = lastTile
		local far = if from then (at - from).Magnitude else 0
		if not from or far > 25 then
			lastTile = at
		elseif far >= ParadeShow.STEP then
			tileAt = tileAt % #tiles + 1
			local t = tiles[tileAt]
			t.age, t.flat = 0, CFrame.lookAt(from:Lerp(at, 0.5), at) * move(0, 0.07 + tileAt % 2 * 0.01, 0)
			t.part.Parent = folder
			lastTile = at
		end
	end
	for _, t in tiles do
		if t.age >= 0 and t.age < 1 then
			t.age += step
			local k = math.max(ParadeShow.tile(t.age), 0.02)
			t.part.Size, t.part.CFrame = V(4.4 * k, 0.1, (ParadeShow.STEP + 0.2) * k), t.flat
		end
	end

	-- Лепестки бросают жители, которые ближе всего к камере.
	throwAt -= step
	if throwAt <= 0 and not photo and on then
		throwAt = if weak then 0.3 else 0.12
		local crowd, eye = workspace:FindFirstChild("Strollers"), workspace.CurrentCamera.CFrame.Position
		local best, near = nil, 110 * 110
		for n, m in if crowd then crowd:GetChildren() else {} do
			local p = if m:IsA("Model") and m.Name ~= "Umbrella" and m.Name ~= "Holiday" then m:FindFirstChildWhichIsA("BasePart", true) else nil
			if p then
				local d = (p.Position.X - eye.X) ^ 2 + (p.Position.Z - eye.Z) ^ 2 + (n + petalAt) % 3 * 900 -- бросают по очереди
				if d < near then
					best, near = p, d
				end
			end
		end
		if best then
			for _ = 1, 2 do
				petalAt = petalAt % #petals + 1
				petals[petalAt].from, petals[petalAt].age = V(best.Position.X, 0, best.Position.Z), 0
			end
		end
	end
	for _, p in petals do
		if p.age >= 0 then
			p.age += step * (if quiet then 0.6 else 1)
			if p.age > ParadeShow.FALL then
				p.age, p.part.Parent = -1, nil
			else
				local x, y, z, see = ParadeShow.petal(p.seed, p.age)
				p.part.Parent, p.part.Transparency = folder, see
				p.part.CFrame = move(p.from + V(x, y, z)) * turn(p.age * 4 + p.seed, p.seed, p.age * 3)
			end
		end
	end

	for n, b in band do
		if step > 0 then
			b.pose(clock)
		end
		local hop, arm = ParadeShow.play(b.kind, clock, quiet)
		local gap = if b.kind == "cymbals" then 1 + arm * 0.8 else 1
		if step > 0 then
			PetModel.place(b.tool, move(b.x, 2.4 + hop, b.z) * turn(0, b.yaw, 0) * move(0, 0, -1.9) * turn(if b.kind == "trumpet" then 0.25 else 0, 0, 0), {}, gap)
		end
		for q, note in b.notes do
			local k = (clock * 0.5 + n * 0.23 + q * 0.5) % 1
			note.CFrame = move(b.x + math.sin(clock * 2 + n + q) * 0.8, 5 + k * 4, b.z)
			note.Transparency = k
		end
	end

	for _, c in cars do
		local at = c.root.Position
		-- Чужие шары прямо перед камерой закрыли бы снимок.
		local there = c.root.Parent ~= nil and not (photo and (workspace.CurrentCamera.CFrame.Position - at).Magnitude < 13 and c.root ~= me)
		if step > 0 then
			local jump = (at - c.last).Magnitude > 20
			local k = 1 - math.exp(-6 * step)
			c.vx += ((if jump then 0 else (at.X - c.last.X) / step) - c.vx) * k
			c.vz += ((if jump then 0 else (at.Z - c.last.Z) / step) - c.vz) * k
			c.last = at
		end
		for n, b in c.parts do
			b.ball.Parent, b.rope.Parent = if there then folder else nil, if there then folder else nil
			if there then
				local x, y, z = ParadeShow.balloon(if #c.parts == 1 then 2 else n, clock, c.vx, c.vz, quiet)
				local top, low = at + V(x, y, z), at + V(0, 2, 0)
				b.ball.CFrame = move(top)
				b.rope.Size = V(0.06, (top - low).Magnitude, 0.06)
				b.rope.CFrame = CFrame.lookAt(low:Lerp(top, 0.5), top) * turn(math.pi / 2, 0, 0)
			end
		end
	end
	if photo or #scenery > 0 then
		showScenery(photo)
	end
end)
