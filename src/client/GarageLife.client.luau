-- Жизнь в гараже курьера (klarik9107): лампы по очереди, вымпелы и подарки за карты, окно с погодой, подъёмник, инструменты, краска, лежанки.
-- Гараж строит UiGarage.luau, здесь только добавка в его окошко. Звёзды читаем по кубкам на полке, поэтому гость видит то же самое.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Garage = require(Shared:WaitForChild("Garage"))
local GarageShow = require(Shared:WaitForChild("GarageShow"))
local Level = require(Shared:WaitForChild("Level")) :: any
local MapSky = require(Shared:WaitForChild("MapSky"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local PetData = require(script.Parent:WaitForChild("PetData"))

local gui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local M = Enum.Material
local WALL = Garage.WALL
local INK, WHITE, WOOD, STEEL = rgb(34, 40, 64), rgb(250, 250, 255), rgb(196, 140, 86), rgb(196, 206, 224)
local PAINTS = { rgb(255, 120, 150), rgb(90, 210, 255), rgb(255, 206, 80), rgb(130, 224, 120), rgb(180, 130, 255) }

local function tone(c: { number }): Color3
	return rgb(c[1], c[2], c[3])
end

type Room = {
	view: ViewportFrame, t: number, work: thread?, -- work: достраиваем по кусочку за кадр
	lamps: { Part }, drops: { Part }, sky: MapSky.Sky?, window: CFrame, flags: { { p: Part, at: CFrame } },
	lift: { p: Part, y: number }?, car: SkinModel.Car?, liftAt: CFrame, drip: Part?, puddle: Part?, sleepers: { { body: PetModel.Body, at: CFrame } }, gifts: { { parts: { Part }, at: CFrame } },
}

-- Полка и кубки, которые уже поставил UiGarage: высота полки, ширина комнаты, звёзды и места карт.
local function read(view: ViewportFrame): (number, number, { number }, { number })
	local shelf, width, pads, cups = 7.5, 30, {}, {}
	for _, p in view:GetChildren() do
		if p:IsA("Part") then
			local size = p.Size
			if math.abs(size.Z - 1.6) < 0.01 and math.abs(size.Y - 0.6) < 0.01 then
				shelf, width = p.Position.Y, size.X - 40
			elseif math.abs(size.X - 1.1) < 0.01 and math.abs(size.Z - 1.1) < 0.01 then
				table.insert(pads, { x = p.Position.X, won = size.Y > 0.3 })
			end
		end
	end
	table.sort(pads, function(a, b) return a.x > b.x end) -- слева направо, как на экране
	local places = {}
	for i, pad in pads do
		cups[i], places[i] = if pad.won then 1 else 0, pad.x
	end
	return shelf, width, cups, places
end

local function fill(r: Room)
	local view = r.view
	local function add(shape: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?, see: number?): Part
		local p = Instance.new("Part")
		p.Anchored = true
		if shape == "egg" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		elseif shape == "tube" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, at, color, material or M.SmoothPlastic, see or 0
		p.Parent = view
		return p
	end
	local UP = turn(0, 0, pi / 2)
	local shelf, width, cups, places = read(view)
	local side = width / 2 + 8 -- за краем кубков, но ещё на экране

	-- Лампы под потолком
	for i = 1, 5 do
		local x = -(i - 3) * width * 0.24
		add("tube", V(5, 0.1, 0.1), move(x, shelf + 8.2, 9) * UP, INK)
		add("tube", V(0.5, 2, 2), move(x, shelf + 5.6, 9) * UP, INK)
		r.lamps[i] = add("egg", V(1.3, 0.9, 1.3), move(x, shelf + 5.3, 9), INK, M.Neon)
	end
	coroutine.yield()

	-- Вымпелы и подарки за пройденные карты
	add("box", V(width, 0.1, 0.1), move(0, shelf + 4.5, WALL - 0.7), WHITE)
	for i, id in Level.ids do
		local look, x = GarageShow.maps[id], places[i]
		if look and x then
			local won = (cups[i] or 0) > 0
			local color = if won then tone(look.flag) else rgb(66, 78, 118)
			for j = 0, 2 do -- треугольник из трёх полосок
				local at = move(x, shelf + 4.2 - j * 0.45, WALL - 0.72)
				table.insert(r.flags, { p = add("box", V(1.5 - j * 0.48, 0.46, 0.1), at, color), at = at })
			end
			if won then -- подарок босса под полкой, на своём крючке
				local at = move(x, shelf - 1, WALL - 1.1)
				local bits = { add("box", V(0.08, 0.9, 0.08), at * move(0, 0.4, 0), WHITE) }
				if look.gift == "egg" then
					table.insert(bits, add("egg", V(1, 1.1, 1), at * move(0, -0.4, 0), color))
					table.insert(bits, add("egg", V(1.04, 0.3, 1.04), at * move(0, -0.4, 0), WHITE))
				elseif look.gift == "box" then
					table.insert(bits, add("box", V(0.95, 0.9, 0.8), at * move(0, -0.4, 0), color))
					table.insert(bits, add("box", V(0.24, 0.94, 0.84), at * move(0, -0.4, 0), WHITE))
				elseif look.gift == "star" then
					for j = 0, 2 do
						table.insert(bits, add("box", V(1.15, 0.32, 0.26), at * move(0, -0.4, 0) * turn(0, 0, j * pi / 3), color, M.Neon))
					end
				else
					for j = 0, 2 do
						table.insert(bits, add("tube", V(0.4, 1.05 - j * 0.34, 1.05 - j * 0.34), at * move(0, -0.75 + j * 0.38, 0) * UP, if j == 1 then WHITE else color))
					end
				end
				table.insert(r.gifts, { parts = bits, at = at })
			end
			if i % 3 == 0 then
				coroutine.yield()
			end
		end
	end

	-- Окно справа: небо, холмы и погода последней пройденной карты
	local map = GarageShow.last(Level.ids, cups)
	local look = GarageShow.maps[map]
	r.sky = (MapSky.maps[map] or {})[1]
	local w, h = GarageShow.WINDOW.w, GarageShow.WINDOW.h
	r.window = move(-side - 1, 6.2, WALL - 1.6)
	local dark = look.sky[1] + look.sky[2] + look.sky[3] < 330
	add("box", V(w, h, 0.2), r.window, tone(look.sky), M.Neon)
	add("egg", V(1.5, 1.5, 0.2), r.window * move(-2.6, 1.7, -0.1), if dark then rgb(236, 240, 255) else rgb(255, 236, 150), M.Neon)
	for i = 0, 2 do
		add("egg", V(4.6, 2.6 + i % 2, 0.3), r.window * move((i - 1) * 2.6, -h / 2 + 0.7, -0.12 - i * 0.02), tone(look.hill):Lerp(INK, i * 0.1))
	end
	for i = 1, GarageShow.DROPS do
		local c = if r.sky then r.sky.color[i % #r.sky.color + 1] else { 255, 255, 255 }
		local fall = if r.sky then r.sky.fall else "snow"
		r.drops[i] = add(if fall == "snow" then "egg" else "box", if fall == "rain" then V(0.07, 0.8, 0.06) elseif fall == "leaf" then V(0.42, 0.24, 0.06) else V(0.24, 0.24, 0.1), r.window, tone(c), M.Neon)
	end
	for s = -1, 1 do -- рама и подоконник с цветком
		add("box", V(0.45, h + 0.6, 0.7), r.window * move(s * w / 2, 0, -0.25), WHITE)
		add("box", V(w + 0.6, if s == 0 then 0.3 else 0.5, 0.7), r.window * move(0, s * h / 2, -0.25), WHITE)
	end
	add("box", V(w + 1.4, 0.4, 1.8), r.window * move(0, -h / 2 - 0.4, -0.6), WOOD)
	add("tube", V(0.8, 0.9, 0.9), r.window * move(2.9, -h / 2 + 0.2, -0.9) * UP, rgb(226, 120, 84))
	for i = 0, 2 do
		add("egg", V(0.7, 0.7, 0.4), r.window * move(2.5 + i * 0.4, -h / 2 + 1.1 + i % 2 * 0.4, -0.9), if i == 1 then rgb(255, 214, 90) else rgb(255, 130, 170))
	end
	coroutine.yield()

	-- Инструменты на щите слева
	local board = move(side + 1, 6.4, WALL - 1.6)
	add("box", V(10, 6.4, 0.3), board, rgb(222, 178, 120))
	for i = -1, 1, 2 do
		add("box", V(10.4, 0.3, 0.5), board * move(0, i * 3.2, 0), WOOD)
	end
	local function tool(x: number, y: number) return board * move(x, y, -0.35) end
	add("box", V(0.4, 2.2, 0.3), tool(3.6, 1) * turn(0, 0, 0.12), STEEL, M.Metal) -- гаечный ключ
	add("egg", V(1.1, 0.9, 0.34), tool(3.75, 2.15), STEEL, M.Metal)
	add("box", V(0.35, 2, 0.3), tool(1.6, 0.9), rgb(226, 92, 84)) -- молоток
	add("box", V(1.6, 0.65, 0.6), tool(1.6, 2.05), INK, M.Metal)
	add("box", V(0.45, 1.1, 0.4), tool(-0.2, 1.7), rgb(255, 196, 70)) -- отвёртка
	add("box", V(0.18, 1.3, 0.18), tool(-0.2, 0.5), STEEL, M.Metal)
	add("tube", V(0.4, 2.5, 2.5), tool(-2.9, 1.1) * turn(0, pi / 2, 0), INK) -- запасное колесо
	add("tube", V(0.5, 1.2, 1.2), tool(-2.9, 1.1) * turn(0, pi / 2, 0), rgb(255, 206, 80))
	for i = 0, 4 do -- банки краски в ряд
		add("tube", V(0.95, 0.85, 0.85), tool(3.4 - i * 1.6, -1.85) * UP, STEEL, M.Metal)
		add("tube", V(0.35, 0.88, 0.88), tool(3.4 - i * 1.6, -1.8) * UP, PAINTS[i + 1])
	end
	add("box", V(9.4, 0.25, 1.1), tool(0, -2.45), WOOD)
	coroutine.yield()

	-- Подъёмник с тележкой слева у стены
	r.liftAt = move(width / 2 + 5, 0, 9)
	for s = -1, 1, 2 do
		add("box", V(0.7, 6.4, 0.9), r.liftAt * move(s * 3.4, 3.2, 1.4), rgb(255, 176, 60))
		add("box", V(0.74, 0.5, 0.94), r.liftAt * move(s * 3.4, 5.4, 1.4), INK)
	end
	local plate = add("box", V(6.2, 0.4, 5), r.liftAt * move(0, 0.3, 0), rgb(92, 106, 156), M.Metal)
	r.lift = { p = plate, y = 0 }
	coroutine.yield()
	local car = SkinModel.new("cart", 0.9)
	SkinModel.pose(car, r.liftAt * move(0, 0.5, 0) * turn(0, 0.5, 0), 0, 0)
	car.body.model.Parent = view
	r.car = car
	coroutine.yield()

	-- Краска капает со стремянки в лужицу
	local ladder = move(width / 2 + 0.6, 0, 15.5)
	for s = -1, 1, 2 do
		add("box", V(0.25, 4.4, 0.25), ladder * move(s * 0.8, 2.1, 0) * turn(0, 0, s * 0.12), WOOD)
	end
	for i = 0, 2 do
		add("box", V(1.9 - i * 0.3, 0.2, 0.3), ladder * move(0, 0.9 + i * 1.2, 0), WOOD)
	end
	add("box", V(1.9, 0.25, 1.3), ladder * move(0, 4.3, 0), WOOD)
	add("tube", V(0.9, 1, 1), ladder * move(0, 4.85, -0.2) * UP, STEEL, M.Metal)
	r.drip = add("egg", V(0.32, 0.5, 0.32), ladder * move(-0.5, 4.2, -0.9), WHITE)
	r.puddle = add("tube", V(0.08, 0.1, 0.1), ladder * move(-0.5, 0.06, -0.9) * UP, WHITE)
	coroutine.yield()

	-- Лежанки под окном. Спят те, кто не гуляет; у гостя лежанки ждут пустые: чужой список питомцев неполный.
	local walking, mine = {}, false
	for _, child in view:GetChildren() do
		if child:IsA("Model") then
			table.insert(walking, child.Name)
		end
	end
	local data = PetData.view
	local card = if data then Garage.card(data) else nil
	if card then
		mine = #card.pets > 0
		for _, id in card.pets do
			mine = mine and table.find(walking, id) ~= nil
		end
	end
	local sleepers = if mine and data then GarageShow.sleepers(data.pets, walking) else {}
	for i = 1, 3 do
		local at = move(-width / 2 - 1.2 - (i - 1) * 3.6, 0, 9 + i % 2 * 1.6)
		local color = PAINTS[i + 1]
		add("tube", V(0.5, 3.2, 3.2), at * move(0, 0.25, 0) * UP, color)
		add("tube", V(0.56, 2.4, 2.4), at * move(0, 0.27, 0) * UP, color:Lerp(WHITE, 0.6))
		local id = sleepers[i]
		if id and PetModel.has(id) then
			coroutine.yield()
			local body = PetModel.new(id, 0.75)
			PetModel.shut(body, true)
			body.model.Parent = view
			table.insert(r.sleepers, { body = body, at = at * move(0, 0.5, 0) * turn(0, 0.5 - i * 0.4, 0) })
		else
			add("egg", V(0.9, 0.9, 0.9), at * move(0.3, 0.85, -0.2), PAINTS[(i + 2) % 5 + 1]) -- мячик ждёт хозяина
		end
	end
end

local function new(view: ViewportFrame): Room
	return { view = view, t = 0, work = nil, lamps = {}, drops = {}, sky = nil, window = CFrame.identity, flags = {}, lift = nil, car = nil, liftAt = CFrame.identity, drip = nil, puddle = nil, sleepers = {}, gifts = {} }
end

local function live(r: Room, dt: number, weak: boolean)
	r.t += dt
	local t = r.t
	for i, p in r.lamps do
		p.Color = INK:Lerp(rgb(255, 236, 176), GarageShow.lamp(i, t))
	end
	local lit = GarageShow.lamp(5, t)
	r.view.Ambient = rgb(110, 114, 150):Lerp(rgb(180, 182, 205), 0.3 + 0.7 * lit)
	local sky = r.sky
	if sky then
		local w, h = GarageShow.WINDOW.w - 0.8, GarageShow.WINDOW.h - 1
		for i, p in r.drops do
			if not weak or i % 2 == 0 then
				local x, y = GarageShow.drop(i, t, sky.speed, sky.wind)
				p.CFrame = r.window * move(x * w, y * h, -0.24) * turn(0, 0, if sky.fall == "rain" then 0.1 else t + i)
			end
		end
	end
	if r.lift then
		local y = GarageShow.lift(t)
		r.lift.p.CFrame = r.liftAt * move(0, 0.3 + y, 0)
		if r.car then
			SkinModel.pose(r.car, r.liftAt * move(0, 0.5 + y, 0) * turn(0, 0.5, 0), t, 0)
		end
	end
	if r.drip and r.puddle then
		local fall, size, dry, n = GarageShow.paint(t)
		local color = PAINTS[n % #PAINTS + 1]
		local at = r.puddle.Position
		r.drip.Color, r.drip.Transparency = color, if fall > 0 then 0 else 1
		r.drip.CFrame = move(at.X, 0.2 + fall * 4, at.Z)
		r.puddle.Color = color:Lerp(rgb(62, 78, 128), dry) -- сохнет в цвет пола
		r.puddle.Size = V(0.08, 0.1 + size * 2.1, 0.1 + size * 2.1)
	end
	for i, one in r.sleepers do
		PetModel.place(one.body, one.at * turn(0, 0, sin(t * 1.6 + i) * 0.03) * move(0, sin(t * 1.6 + i) * 0.05, 0), { head = turn(0.25, 0, 0) })
	end
	if weak then
		return
	end
	for i, f in r.flags do -- вымпелы качает сквозняком
		f.p.CFrame = f.at * turn(sin(t * 1.8 + f.at.X * 0.5) * 0.14, 0, 0)
	end
	for i, g in r.gifts do
		local swing = turn(0, 0, sin(t * 1.3 + i * 1.1) * 0.1)
		local pivot = g.at * move(0, 0.85, 0)
		for _, p in g.parts do
			local rest = p:GetAttribute("Rest")
			if not rest then
				rest = pivot:ToObjectSpace(p.CFrame)
				p:SetAttribute("Rest", rest)
			end
			p.CFrame = pivot * swing * rest
		end
	end
end

local room: Room? = nil
local panel: Instance? = nil
local pace, search = Pace.new(), 0
RunService.RenderStepped:Connect(function(dt)
	if not panel then
		search -= dt
		if search <= 0 then
			search = 1
			local found = gui:FindFirstChild("Garage", true)
			panel = if found and found:IsA("Frame") then found else nil
		end
		return
	end
	local weak = Pace.feed(pace, dt)
	if not (panel :: Frame).Visible then
		room = nil
		return
	end
	local view = panel:FindFirstChildWhichIsA("ViewportFrame", true)
	if not view then
		room = nil
	elseif not room or room.view ~= view then -- открыли гараж или перешли к соседу
		room = new(view)
		room.work = coroutine.create(fill)
	end
	local r = room
	if r then
		if r.work and r.t > 0.25 then -- сначала UiGarage ставит свои машины, мы достраиваем следом
			local ok, problem = coroutine.resume(r.work, r)
			if not ok then
				r.work = nil
				warn("GarageLife " .. tostring(problem))
			elseif coroutine.status(r.work) == "dead" then
				r.work = nil
			end
		end
		live(r, math.min(dt, 0.1), weak)
	end
end)
