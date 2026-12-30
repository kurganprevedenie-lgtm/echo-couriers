-- Жизнь в меню (klarik9107): небо по часам игрока, погода последней карты, созвездие-грузовик из звёзд за карты, прохожие у дороги,
-- витрина своего питомца, живые карточки уровней и облака, которые расступаются при старте.
-- Меню строит UiMenu.luau, дорогу MenuScene.luau, здесь только добавка в готовое окно. Числа: src/shared/MenuShow.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Gait = require(Shared:WaitForChild("Gait"))
local Garage = require(Shared:WaitForChild("Garage"))
local GarageShow = require(Shared:WaitForChild("GarageShow"))
local Holiday = require(Shared:WaitForChild("Holiday"))
local Level = require(Shared:WaitForChild("Level")) :: any
local MapSky = require(Shared:WaitForChild("MapSky"))
local MenuShow = require(Shared:WaitForChild("MenuShow"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets"))
local Riders = require(Shared:WaitForChild("Riders"))
local Twist = require(Shared:WaitForChild("Twist"))
local Client = script.Parent
local Cutscene = require(Client:WaitForChild("Cutscene"))
local Dances = require(Client:WaitForChild("Dances"))
local HolidayModels = require(Client:WaitForChild("HolidayModels"))
local PetData = require(Client:WaitForChild("PetData"))
local calm = require(Client:WaitForChild("ChaseCalm"))

local gui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local GOLD, WHITE, DIM = rgb(255, 214, 96), rgb(255, 255, 255), rgb(120, 134, 176)

local function tone(c: { number }): Color3
	return rgb(math.floor(c[1]), math.floor(c[2]), math.floor(c[3]))
end

local function frame(parent: Instance, name: string, color: Color3, z: number, round: boolean?): Frame
	local f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = name, color, 0, z
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	if round then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = f
	end
	f.Parent = parent
	return f
end

local function window(parent: Instance, name: string, fov: number, eye: Vector3, look: Vector3): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency = name, 1
	view.Ambient, view.LightColor, view.LightDirection = rgb(182, 184, 205), rgb(255, 248, 232), V(-0.4, -1, 0.8)
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.CFrame = fov, CFrame.lookAt(eye, look)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = parent
	return view
end

local function piece(parent: Instance, size: Vector3, color: Color3, shape: string?, neon: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.Color = true, size, color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if shape == "egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif shape == "tube" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Parent = parent
	return p
end

type Walker = { model: Model, pose: (number) -> any, x: number, side: number, phase: number, hello: number }
type Card = { drops: { Part }, car: { Part }, sky: MapSky.Sky?, view: ViewportFrame, button: GuiObject }
type Scene = {
	gui: ScreenGui, space: Frame, t: number, key: string, stars: { { f: Frame, see: number } }, drops: { Frame }, fall: string,
	sign: Frame?, lights: { Frame }, lit: { boolean }, side: ViewportFrame?, walker: Walker?, rest: number, order: number,
	shelf: ViewportFrame?, pet: PetModel.Body?, glad: number, plate: Part?, gold: boolean, cards: { Card }, road: boolean, size: Vector2,
}
local scene: Scene? = nil

-- Последняя пройденная карта: её погода и её жители.
local function lastMap(): string
	local cups, maps = {}, PetData.view and PetData.view.maps
	for i, id in Level.ids do
		cups[i] = if maps and maps[id] then maps[id].stars or 0 else 0
	end
	return GarageShow.last(Level.ids, cups)
end

local function paintSky(s: Scene)
	local now = os.date("*t") :: any
	local look = MenuShow.sky(now.hour + now.min / 60)
	local tint = s.space:FindFirstChildWhichIsA("UIGradient")
	if tint then
		tint.Color = ColorSequence.new(tone(look.top), tone(look.bottom))
	end
	local planet = s.space:FindFirstChild("Horizon")
	local ground = if planet then planet:FindFirstChildWhichIsA("UIGradient") else nil
	if ground then
		ground.Color = ColorSequence.new(tone(look.planet), rgb(17, 34, 71))
	end
	for _, star in s.stars do
		star.f.BackgroundTransparency = 1 - (1 - star.see) * look.stars
		for _, ray in star.f:GetChildren() do
			if ray:IsA("Frame") then
				ray.BackgroundTransparency = 1 - look.stars
			end
		end
	end
end

-- Созвездие: горят звёзды пройденных карт, три звезды на карте: большая и золотая.
local function buildSign(s: Scene, box: MenuShow.Box)
	local maps = PetData.view and PetData.view.maps
	local sign = frame(s.space, "Constellation", WHITE, 3)
	sign.BackgroundTransparency, sign.AnchorPoint = 1, Vector2.zero
	sign.Position, sign.Size = UDim2.fromOffset(box.x, box.y), UDim2.fromOffset(box.w, box.h)
	s.sign = sign
	local spots, count = {}, #Level.ids
	for i, id in Level.ids do
		local x, y = MenuShow.star(i)
		local best = maps and maps[id]
		spots[i] = { x = x * box.w, y = y * box.h, won = if best then math.max(best.stars or 1, 1) else 0 }
	end
	for i, a in spots do
		local b = spots[i % count + 1]
		local dx, dy = b.x - a.x, b.y - a.y
		local both = a.won > 0 and b.won > 0
		local line = frame(sign, "Line", if both then rgb(150, 226, 255) else DIM, 3)
		line.Position, line.Size = UDim2.fromOffset((a.x + b.x) / 2, (a.y + b.y) / 2), UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), if both then 2 else 1)
		line.Rotation = math.deg(math.atan2(dy, dx))
		line.BackgroundTransparency = if both then 0.35 else 0.78
	end
	for i, a in spots do
		local big = if a.won == 0 then 5 else 6 + a.won * 3
		local dot = frame(sign, "Star" .. i, if a.won == 3 then GOLD elseif a.won > 0 then WHITE else DIM, 4, true)
		dot.Position, dot.Size = UDim2.fromOffset(a.x, a.y), UDim2.fromOffset(big, big)
		if a.won > 0 then
			for r = 0, 1 do
				local ray = frame(dot, "Ray", dot.BackgroundColor3, 4)
				ray.Position, ray.Size, ray.BackgroundTransparency = UDim2.fromScale(0.5, 0.5), if r == 0 then UDim2.new(2.2, 0, 0, 2) else UDim2.new(0, 2, 2.2, 0), 0.3
			end
		end
		s.lights[i], s.lit[i] = dot, a.won > 0
	end
end

-- Витрина: свой питомец на подставке. Коснулся: прыгает от радости. Всё собрано: золотая подставка и корона.
local function buildShelf(s: Scene, box: MenuShow.Box)
	local card = if PetData.view then Garage.card(PetData.view) else nil
	local id = card and card.pets[1]
	if not id or not PetModel.has(id) then
		return
	end
	local view = window(s.space, "Showcase", 32, V(0, 4.6, -13), V(0, 1.9, 0))
	view.Position, view.Size, view.ZIndex = UDim2.fromOffset(box.x, box.y), UDim2.fromOffset(box.w, box.h), 3
	for i, color in { if s.gold then GOLD else rgb(70, 92, 160), if s.gold then rgb(255, 240, 180) else rgb(110, 215, 255) } do
		local p = piece(view, V(0.5, 5.4 - i * 0.5, 5.4 - i * 0.5), color, "tube", i == 2)
		p.CFrame = move(0, -0.5 + i * 0.12, 0) * turn(0, 0, pi / 2)
	end
	local pet = PetModel.new(id, 1.15)
	pet.model.Parent = view
	s.pet, s.shelf = pet, view
	if s.gold and Pets.byId[id].rarity ~= "legendary" then -- у легендарных корона уже есть
		local crown = PetModel.make("Crown", function(k)
			PetModel.crown(k, 0, 0, 1.2)
		end)
		PetModel.place(crown, move(0, 4.7, 0), {})
		crown.model.Parent = view
	end
	view.Active = true
	view.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			s.glad = 1.6
		end
	end)
end

local function buildDrops(s: Scene, weak: boolean)
	local sky = (MapSky.maps[lastMap()] or {})[1]
	s.fall = if sky then sky.fall else "star"
	local count = if s.fall == "star" then 4 elseif weak then 8 else MenuShow.DROPS
	for i = 1, count + (if s.gold then 10 else 0) do
		local gold = i > count -- праздничное конфетти, когда собрано всё
		local c = if gold or not sky then nil else sky.color[i % #sky.color + 1]
		local f = frame(s.space, "Drop", if c then tone(c) else if i % 2 == 0 then GOLD else rgb(255, 140, 190), 2, s.fall == "snow" and not gold)
		f.BackgroundTransparency = if gold then 0 else 0.25
		f.Size = if gold then UDim2.fromOffset(7, 11) elseif s.fall == "rain" then UDim2.fromOffset(2, 20) elseif s.fall == "star" then UDim2.fromOffset(46, 2) elseif s.fall == "leaf" then UDim2.fromOffset(12, 7) else UDim2.fromOffset(4 + i % 3 * 2, 4 + i % 3 * 2)
		f.Rotation = if s.fall == "rain" then 6 elseif s.fall == "star" then 40 else 0
		s.drops[i] = f
	end
end

local function clear(s: Scene)
	for _, name in { "Constellation", "Showcase", "Sidewalk" } do
		local old = s.space:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	for _, f in s.drops do
		f:Destroy()
	end
	table.clear(s.drops)
	table.clear(s.lights)
	table.clear(s.lit)
	s.sign, s.shelf, s.pet, s.side, s.walker, s.rest = nil, nil, nil, nil, nil, 0.8
end

-- Прохожий идёт вдоль дороги, посередине останавливается и машет.
local function nextWalker(s: Scene)
	local side = s.side
	if not side then
		return
	end
	local ids = {}
	local maps = PetData.view and PetData.view.maps
	for i, map in Level.ids do
		if i == 1 or maps and maps[map] then
			for _, who in Level.peopleOf(map) do
				table.insert(ids, who.id)
			end
		end
	end
	s.order += 7 -- шаг подобран так, чтобы карты чередовались
	local id = ids[s.order % #ids + 1]
	local tall = 4.4 * Riders.get(id).size
	local model = Cutscene.actor(id, 1, tall, tall)
	local w: Walker = { model = model, pose = nil :: any, x = 0, side = if s.order % 2 == 0 then 1 else -1, phase = 0, hello = 0 }
	local show: any = { beat = 1, sounds = {}, colors = {}, groups = Dances.get(id).groups, dance = function(t: number)
		local g = Gait.pose(w.phase, 1 - w.hello, false)
		return {
			root = move(w.x, 0.1 + g.bob, 7) * turn(0, w.side * -pi / 2 * (1 - w.hello), g.roll * 0.6), head = turn(g.nod, 0, 0), -- машет лицом к нам
			armL = turn(g.armL, 0, 0), armR = turn(g.armR * (1 - w.hello) + 2.6 * w.hello, 0, sin(t * 9) * 0.35 * w.hello),
			wingL = turn(0, 0, sin(t * 5) * 0.12), wingR = turn(0, 0, -sin(t * 5) * 0.12),
		}
	end }
	w.pose = Dances.rig(model, show, CFrame.identity)
	model.Parent = side
	s.walker = w
end

local function moveWalker(s: Scene, dt: number)
	local w = s.walker
	if not w then
		s.rest -= dt
		if s.rest <= 0 then
			nextWalker(s)
			local walker = s.walker
			if walker then
				walker.x = -walker.side * (24 + s.size.X / math.max(s.size.Y, 1) * 4)
			end
		end
		return
	end
	local near = math.abs(w.x) < 13 and math.abs(w.x) > 10.5 and w.x * w.side < 0 -- останавливается сбоку: середину закрывает сумка
	w.hello = math.clamp(w.hello + (if near and w.phase >= 0 then dt * 2 else -dt * 2), 0, 1)
	local speed = MenuShow.WALK * (if near then 0.28 else 1)
	w.x += w.side * speed * dt
	w.phase += speed * dt * 1.5
	w.pose(s.t)
	if w.x * w.side > 24 + s.size.X / math.max(s.size.Y, 1) * 4 then
		w.model:Destroy()
		s.walker, s.rest = nil, 2.5
	end
end

-- Карточки уровней: погода карты и крошечная машинка вокруг питомца.
local function findCards(s: Scene, page: Instance)
	local count = 0
	while page:FindFirstChild("Level" .. count + 1) do
		count += 1
	end
	local today = Twist.pick(math.floor(workspace:GetServerTimeNow() / 86400), Level.ids)
	for i = 1, count do
		local button = page:FindFirstChild("Level" .. i) :: GuiObject
		local view = button:FindFirstChildWhichIsA("ViewportFrame")
		if view and not s.cards[i] then
			local extra = count - #Level.ids -- «Смена дня» стоит первой
			local id = if i <= extra then today else Level.ids[i - extra]
			local sky = (MapSky.maps[id] or {})[1]
			local card: Card = { drops = {}, car = {}, sky = sky, view = view, button = button }
			for j = 1, 7 do
				local c = if sky then sky.color[j % #sky.color + 1] else { 255, 255, 255 }
				local fall = if sky then sky.fall else "snow"
				card.drops[j] = piece(view, if fall == "rain" then V(0.05, 0.6, 0.05) elseif fall == "leaf" then V(0.3, 0.18, 0.05) elseif fall == "star" then V(0.9, 0.06, 0.06) else V(0.16, 0.16, 0.16), tone(c), if fall == "snow" then "egg" else nil, true)
			end
			local look = GarageShow.maps[id]
			local color = if look then tone(look.flag) else GOLD
			card.car = { piece(view, V(0.8, 0.4, 1.3), color), piece(view, V(0.62, 0.42, 0.6), WHITE), piece(view, V(0.9, 0.34, 0.34), rgb(40, 44, 66), "tube"), piece(view, V(0.9, 0.34, 0.34), rgb(40, 44, 66), "tube") }
			s.cards[i] = card
			return -- по одной за кадр
		end
	end
end

local function moveCards(s: Scene, weak: boolean)
	for i, card in s.cards do
		if weak and (i + math.floor(s.t * 30)) % 3 ~= 0 then
			continue
		end
		local sky = card.sky
		for j, p in card.drops do
			local x, y = GarageShow.drop(j, s.t + i, if sky then sky.speed else 5, if sky then sky.wind else 1)
			p.CFrame = move(x * 9, 3 + y * 6.4, 0.5 + j % 3) * turn(0, 0, if sky and sky.fall == "leaf" then s.t + j elseif sky and sky.fall == "star" then 0.7 else 0)
		end
		local a = s.t * 0.9 + i
		local at = move(cos(a) * 3.6 - 0.4, 0.45, sin(a) * 2.4 + 0.4)
		at *= turn(0, math.atan2(sin(a) * 3.6, -cos(a) * 2.4), 0)
		card.car[1].CFrame = at
		card.car[2].CFrame = at * move(0, 0.4, 0.12)
		card.car[3].CFrame = at * move(0, -0.2, -0.4)
		card.car[4].CFrame = at * move(0, -0.2, 0.4)
	end
end

-- Облака расступаются: меню закрылось, под ним уже карта.
local fly: { gui: ScreenGui, t: number, clouds: { { f: Frame, x: number, y: number } }, back: Frame }? = nil
local function takeOff()
	local layer = Instance.new("ScreenGui")
	layer.Name, layer.DisplayOrder, layer.ResetOnSpawn = "MenuClouds", 99, false
	layer.ScreenInsets, layer.ZIndexBehavior = Enum.ScreenInsets.None, Enum.ZIndexBehavior.Sibling
	local back = frame(layer, "Mist", rgb(214, 236, 250), 1)
	back.Position, back.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	local clouds = {}
	for i = 1, 14 do
		local a = i / 14 * pi * 2
		local far = 0.18 + i % 3 * 0.13
		local f = frame(layer, "Cloud", if i % 2 == 0 then WHITE else rgb(232, 244, 252), 2 + i % 3, true)
		f.SizeConstraint = Enum.SizeConstraint.RelativeXX
		f.Size = UDim2.fromScale(0.3 + i % 4 * 0.05, 0.3 + i % 4 * 0.05)
		clouds[i] = { f = f, x = cos(a) * far, y = sin(a) * far }
	end
	layer.Parent = gui
	fly = { gui = layer, t = 0, clouds = clouds, back = back }
end

local function moveClouds(dt: number)
	local f = fly
	if not f then
		return
	end
	f.t += math.min(dt, 0.05) -- карта ещё строится: длинный кадр не съедает переход
	local out, see = MenuShow.cloud(f.t, calm())
	for _, c in f.clouds do
		c.f.Position = UDim2.fromScale(0.5 + c.x * (1 + out * 3.4), 0.5 + c.y * (1 + out * 3.4))
		c.f.BackgroundTransparency = see
	end
	f.back.BackgroundTransparency = math.min(see * 1.6, 1)
	if f.t >= MenuShow.FLY then
		f.gui:Destroy()
		fly = nil
	end
end

local pace = Pace.new()
RunService.RenderStepped:Connect(function(dt)
	local weak = Pace.feed(pace, dt)
	moveClouds(dt)
	local menu = gui:FindFirstChild("CourierMenu")
	if not menu then
		if scene then
			local road = scene.road
			scene = nil
			if road then
				takeOff()
			end
		end
		return
	end
	local space = menu:FindFirstChild("Space")
	if not space or not space:FindFirstChild("Road") then
		return -- меню ещё ждёт сохранение или новичок сразу едет
	end
	local s = scene
	if not s then
		local stars = {}
		for _, f in space:GetChildren() do
			if f.Name == "Star" then
				table.insert(stars, { f = f, see = f.BackgroundTransparency })
			end
		end
		s = { gui = menu, space = space, t = 0, key = "", stars = stars, drops = {}, fall = "", sign = nil, lights = {}, lit = {}, side = nil, walker = nil, rest = 0, order = math.random(0, 40), shelf = nil, pet = nil, glad = 0, plate = nil, gold = false, cards = {}, road = true, size = Vector2.zero } :: Scene
		scene = s
		paintSky(s)
	end
	dt = math.min(dt, 0.1)
	s.t += dt
	-- Размер экрана или звёзды поменялись: добавка собирается заново.
	local size, view = menu.AbsoluteSize, PetData.view
	local card = if view then Garage.card(view) else nil
	local key = `{size.X}x{size.Y}:{if card then card.stars else -1}:{if card then card.pets[1] or "" else ""}`
	if key ~= s.key then
		s.key, s.size = key, size
		clear(s)
		s.gold = MenuShow.full(Level.ids, view and view.maps)
		local left, right = MenuShow.boxes(size.X, size.Y)
		if left then
			buildSign(s, left)
		end
		if right then
			buildShelf(s, right)
		end
		buildDrops(s, weak)
		local side = window(space, "Sidewalk", 30, V(0, 10.6, -40), V(0, 7.6, 0)) -- та же камера, что у дороги
		side.Size, side.ZIndex = UDim2.fromScale(1, 1), 0
		piece(side, V(120, 0.8, 5), rgb(74, 92, 146)).CFrame = move(0, -0.4, 7)
		s.side = side
		local fest = Holiday.of(workspace:GetServerTimeNow(), workspace:GetAttribute("Holiday"))
		if fest then -- у дороги стоит праздник
			local wide = 10.7 * size.X / math.max(size.Y, 1)
			for i, x in { 0.86, 0.68, -0.86, -0.68 } do
				local set = HolidayModels.wall[fest]
				local body = PetModel.make("Holiday", set[(i - 1) % #set + 1], 1.5)
				PetModel.place(body, move(x * wide, 0, 9.5), {})
				body.model.Parent = side
			end
		end
	end
	local page = menu:FindFirstChild("LevelPage")
	if page and page.Visible then
		findCards(s, page)
		moveCards(s, weak)
		return -- фон закрыт карточками, его не двигаем
	end
	for i, f in s.drops do
		local gold = s.gold and i > #s.drops - 10
		local x, y = MenuShow.drop(i, s.t, if gold then "leaf" else s.fall)
		f.Position = UDim2.fromScale(x, y)
		if gold or s.fall == "leaf" then
			f.Rotation = s.t * 60 + i * 40
		end
	end
	for i, dot in s.lights do -- звёзды дышат по очереди
		if s.lit[i] and not calm() then
			dot.BackgroundTransparency = 0.25 + 0.25 * sin(s.t * 1.8 + i * 0.7)
		end
	end
	if not weak then
		moveWalker(s, dt)
	end
	if s.pet then
		s.glad = math.max(s.glad - dt, 0)
		local up = if s.glad > 0 then math.abs(sin(s.t * 9)) * 1.1 else 0
		PetModel.pose(s.pet, move(0, 0, 0) * move(0, up, 0) * turn(0, sin(s.t * 0.5) * 0.7, 0), s.t, if s.glad > 0 then 1.7 else 0.3)
	end
end)
