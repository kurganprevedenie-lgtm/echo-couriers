-- Вид бустов и помех: маленькие модели из деталей, их покачивание и надпись над роботом. Файл графики (klarik9107).
local setText = require(script.Parent:WaitForChild("SetText"))
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Items"))
local ItemsFx = require(script.Parent:WaitForChild("ItemsFx"))

local ItemsView = {}

local rgb = Color3.fromRGB
local UP = CFrame.Angles(0, 0, math.pi / 2) -- цилиндр стоймя
local folder = Instance.new("Folder")
folder.Name = "Items"

local shown: { { item: Items.Item, model: Model, base: CFrame, beam: { Part } } } = {}
local label: TextLabel? = nil

local function part(model: Model, shape: string, size: Vector3, at: CFrame, color: Color3, glow: boolean?, alpha: number?)
	local p = Instance.new("Part")
	p.Shape = (Enum.PartType :: any)[shape]
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Transparency = alpha or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CastShadow = false -- предмет крутится, тень пришлось бы считать каждый кадр. Место на земле показывает кольцо
	p.Parent = model
end

local function ring(model: Model, color: Color3)
	if color.G > 0.5 then -- буст: ровный круг
		part(model, "Cylinder", Vector3.new(0.12, 4.4, 4.4), CFrame.new(0, 0.1, 0) * UP, color, true, 0.55)
		return
	end
	-- Помеха: звезда с зубцами. Видно и тому, кто не различает красный и зелёный.
	for n = 0, 1 do
		part(model, "Block", Vector3.new(3.7, 0.1, 3.7), CFrame.new(0, 0.1 + n * 0.01, 0) * CFrame.Angles(0, n * math.pi / 4, 0), color, true, 0.5)
	end
end

local BUILD: { [string]: (Model) -> () } = {}

-- Ракетный баллон с пламенем.
function BUILD.turbo(m)
	ring(m, rgb(80, 255, 140))
	local tilt = CFrame.new(0, 2.2, 0) * CFrame.Angles(math.rad(25), 0, 0)
	part(m, "Cylinder", Vector3.new(1.9, 1.3, 1.3), tilt * UP, rgb(255, 130, 40))
	part(m, "Ball", Vector3.new(1.3, 1.3, 1.3), tilt * CFrame.new(0, 0.95, 0), rgb(245, 245, 250))
	part(m, "Cylinder", Vector3.new(0.25, 1.4, 1.4), tilt * CFrame.new(0, 0.2, 0) * UP, rgb(60, 70, 95))
	for _, side in { -1, 1 } do
		part(m, "Block", Vector3.new(0.5, 0.9, 0.2), tilt * CFrame.new(side * 0.8, -0.8, 0), rgb(220, 60, 60))
	end
	part(m, "Ball", Vector3.new(0.9, 0.9, 0.9), tilt * CFrame.new(0, -1.3, 0), rgb(255, 210, 60), true)
	part(m, "Ball", Vector3.new(0.5, 0.5, 0.5), tilt * CFrame.new(0, -1.85, 0), rgb(255, 110, 40), true)
end

-- Прозрачный пузырь с крестом.
function BUILD.shield(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Ball", Vector3.new(2.6, 2.6, 2.6), CFrame.new(0, 2.2, 0), rgb(90, 190, 255), false, 0.55)
	part(m, "Block", Vector3.new(0.45, 1.6, 0.45), CFrame.new(0, 2.2, 0), rgb(235, 250, 255), true)
	part(m, "Block", Vector3.new(1.2, 0.45, 0.45), CFrame.new(0, 2.4, 0), rgb(235, 250, 255), true)
end

-- Маленький призрак.
function BUILD.phantom(m)
	ring(m, rgb(80, 255, 140))
	local white = rgb(225, 235, 255)
	part(m, "Ball", Vector3.new(1.8, 1.8, 1.8), CFrame.new(0, 2.7, 0), white, false, 0.15)
	part(m, "Cylinder", Vector3.new(1.1, 1.8, 1.8), CFrame.new(0, 2.1, 0) * UP, white, false, 0.15)
	for _, side in { -0.55, 0, 0.55 } do
		part(m, "Ball", Vector3.new(0.6, 0.6, 0.6), CFrame.new(side, 1.45, 0), white, false, 0.15)
	end
	for _, side in { -0.35, 0.35 } do
		part(m, "Ball", Vector3.new(0.35, 0.35, 0.35), CFrame.new(side, 2.8, 0.82), rgb(40, 60, 120))
	end
end

-- Чёрная лужа и опрокинутая бочка.
function BUILD.oil(m)
	ring(m, rgb(255, 80, 70))
	local black = rgb(22, 20, 30)
	for _, blot in { { 0, 0, 3.6 }, { 1.4, 0.9, 1.9 }, { -1.3, -0.8, 2.1 }, { -0.9, 1.3, 1.3 } } do
		part(m, "Cylinder", Vector3.new(0.2, blot[3], blot[3]), CFrame.new(blot[1], 0.2, blot[2]) * UP, black)
	end
	local barrel = CFrame.new(-0.4, 0.95, -0.3) * CFrame.Angles(0, math.rad(35), 0)
	part(m, "Cylinder", Vector3.new(1.9, 1.4, 1.4), barrel, rgb(190, 50, 45))
	part(m, "Cylinder", Vector3.new(0.2, 1.5, 1.5), barrel * CFrame.new(0.4, 0, 0), rgb(240, 200, 60))
	part(m, "Cylinder", Vector3.new(0.1, 0.8, 0.8), barrel * CFrame.new(1, 0, 0), black)
end

-- Зелёные пузыри слизи.
function BUILD.slime(m)
	ring(m, rgb(255, 80, 70))
	local green = rgb(120, 215, 60)
	part(m, "Cylinder", Vector3.new(0.3, 3.8, 3.8), CFrame.new(0, 0.25, 0) * UP, green, false, 0.15)
	for _, blob in { { 0, 0.5, 0, 1.9 }, { 1.1, 0.4, 0.5, 1.1 }, { -1, 0.35, -0.7, 1.2 }, { -0.5, 0.3, 1.1, 0.8 } } do
		part(m, "Ball", Vector3.new(blob[4], blob[4], blob[4]), CFrame.new(blob[1], blob[2], blob[3]), green, false, 0.15)
	end
	for _, side in { -0.35, 0.35 } do
		part(m, "Ball", Vector3.new(0.45, 0.45, 0.45), CFrame.new(side, 1.35, 0.55), rgb(250, 255, 240))
		part(m, "Ball", Vector3.new(0.2, 0.2, 0.2), CFrame.new(side, 1.37, 0.78), rgb(30, 40, 20))
	end
end

-- Антенна-глушилка.
function BUILD.glitch(m)
	ring(m, rgb(255, 80, 70))
	local dark = rgb(55, 55, 75)
	part(m, "Block", Vector3.new(1.6, 0.6, 1.6), CFrame.new(0, 0.45, 0), dark)
	part(m, "Cylinder", Vector3.new(2.6, 0.35, 0.35), CFrame.new(0, 2, 0) * UP, rgb(160, 165, 185))
	for i, y in { 1.5, 2.2, 2.9 } do
		part(m, "Cylinder", Vector3.new(0.18, 2.1 - i * 0.4, 2.1 - i * 0.4), CFrame.new(0, y, 0) * UP, rgb(200, 80, 255), true, 0.2)
	end
	part(m, "Ball", Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, 3.6, 0), rgb(255, 70, 90), true)
end

-- Предметы режима «Облава».
function BUILD.freeze(m)
	ring(m, rgb(80, 255, 140))
	for i, tilt in { 0, 40, -40 } do
		local at = CFrame.new((i - 2) * 0.7, 2, 0) * CFrame.Angles(0, 0, math.rad(tilt))
		part(m, "Block", Vector3.new(0.6, 2.6, 0.6), at, rgb(150, 230, 255), true, 0.2)
	end
end

function BUILD.jammer(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Ball", Vector3.new(1.8, 1.8, 1.8), CFrame.new(0, 2.3, 0), rgb(190, 90, 255), true)
	part(m, "Cylinder", Vector3.new(0.2, 3.2, 3.2), CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.rad(60)), rgb(255, 220, 90), true, 0.3)
end

function BUILD.magnet(m)
	ring(m, rgb(80, 255, 140))
	for _, side in { -0.8, 0.8 } do
		part(m, "Block", Vector3.new(0.7, 1.8, 0.7), CFrame.new(side, 2.4, 0), rgb(220, 60, 60))
		part(m, "Block", Vector3.new(0.7, 0.6, 0.7), CFrame.new(side, 3.6, 0), rgb(235, 238, 245))
	end
	part(m, "Block", Vector3.new(2.3, 0.7, 0.7), CFrame.new(0, 1.4, 0), rgb(220, 60, 60))
end

function BUILD.radar(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Cylinder", Vector3.new(1.6, 0.4, 0.4), CFrame.new(0, 1.2, 0) * UP, rgb(160, 165, 185))
	part(m, "Cylinder", Vector3.new(0.3, 2.6, 2.6), CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.rad(50)), rgb(210, 220, 235))
	part(m, "Ball", Vector3.new(0.6, 0.6, 0.6), CFrame.new(-0.8, 3.1, 0), rgb(80, 255, 140), true)
end

function BUILD.wave(m)
	ring(m, rgb(80, 255, 140))
	for i, size in { 3.2, 2.2, 1.2 } do
		part(m, "Cylinder", Vector3.new(0.25, size, size), CFrame.new(0, 0.8 + i * 0.6, 0) * UP, rgb(90, 220, 255), true, 0.35)
	end
end

function BUILD.life(m)
	ring(m, rgb(80, 255, 140))
	local red = rgb(255, 70, 110)
	for _, side in { -0.5, 0.5 } do
		part(m, "Ball", Vector3.new(1.3, 1.3, 1.3), CFrame.new(side, 2.7, 0), red, true)
	end
	part(m, "Block", Vector3.new(1.25, 1.25, 0.9), CFrame.new(0, 2.15, 0) * CFrame.Angles(0, 0, math.rad(45)), red, true)
end

function BUILD.fog(m)
	ring(m, rgb(255, 80, 70))
	for _, puff in { { 0, 1.8, 2.2 }, { 1.1, 1.4, 1.5 }, { -1.1, 1.5, 1.6 }, { 0.2, 2.7, 1.3 } } do
		part(m, "Ball", Vector3.new(puff[3], puff[3], puff[3]), CFrame.new(puff[1], puff[2], 0), rgb(95, 90, 110), false, 0.15)
	end
end

function BUILD.alarm(m)
	ring(m, rgb(255, 80, 70))
	part(m, "Cylinder", Vector3.new(0.6, 2, 2), CFrame.new(0, 0.6, 0) * UP, rgb(55, 55, 75))
	part(m, "Cylinder", Vector3.new(1.2, 1.4, 1.4), CFrame.new(0, 1.5, 0) * UP, rgb(255, 50, 50), true)
	part(m, "Ball", Vector3.new(1.4, 1.4, 1.4), CFrame.new(0, 2.1, 0), rgb(255, 50, 50), true)
end

function BUILD.anchor(m)
	ring(m, rgb(255, 80, 70))
	local iron = rgb(80, 85, 105)
	part(m, "Block", Vector3.new(0.45, 2.6, 0.45), CFrame.new(0, 1.9, 0), iron)
	part(m, "Block", Vector3.new(1.6, 0.4, 0.4), CFrame.new(0, 2.7, 0), iron)
	part(m, "Block", Vector3.new(2.4, 0.45, 0.45), CFrame.new(0, 0.7, 0), iron)
	for _, side in { -1.2, 1.2 } do
		part(m, "Block", Vector3.new(0.45, 0.9, 0.45), CFrame.new(side, 1.1, 0), iron)
	end
	part(m, "Ball", Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, 3.4, 0), iron)
end

function BUILD.portal(m)
	ring(m, rgb(255, 80, 70))
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		part(m, "Ball", Vector3.new(0.7, 0.7, 0.7), CFrame.new(math.cos(a) * 1.4, 2 + math.sin(a) * 1.6, 0), rgb(255, 120, 230), true)
	end
	part(m, "Cylinder", Vector3.new(0.15, 2.4, 2.4), CFrame.new(0, 2, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(120, 40, 200), true, 0.4)
end

function BUILD.thief(m)
	ring(m, rgb(255, 80, 70))
	part(m, "Ball", Vector3.new(2.4, 2.4, 2.4), CFrame.new(0, 1.4, 0), rgb(120, 85, 55))
	part(m, "Ball", Vector3.new(0.9, 0.9, 0.9), CFrame.new(0, 2.8, 0), rgb(120, 85, 55))
	part(m, "Block", Vector3.new(1.8, 0.4, 0.15), CFrame.new(0, 1.7, 1.18), rgb(30, 30, 40))
	for _, side in { -0.4, 0.4 } do
		part(m, "Ball", Vector3.new(0.3, 0.3, 0.3), CFrame.new(side, 1.7, 1.28), rgb(255, 230, 90), true)
	end
end

function BUILD.decoy(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Block", Vector3.new(1.9, 1.1, 2), CFrame.new(0, 1.7, 0), rgb(255, 110, 25))
	part(m, "Ball", Vector3.new(1.5, 1.5, 1.5), CFrame.new(0, 2.7, -0.2), rgb(255, 160, 90))
	part(m, "Ball", Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 3.8, -0.2), rgb(120, 255, 170), true)
	for _, side in { -0.35, 0.35 } do
		part(m, "Ball", Vector3.new(0.4, 0.4, 0.4), CFrame.new(side, 2.9, -0.85), rgb(23, 30, 50))
	end
end

function BUILD.smoke(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Cylinder", Vector3.new(1.8, 1.2, 1.2), CFrame.new(0, 1.4, 0) * UP, rgb(96, 130, 110))
	part(m, "Cylinder", Vector3.new(0.3, 1.3, 1.3), CFrame.new(0, 1.4, 0) * UP, rgb(255, 225, 120))
	part(m, "Block", Vector3.new(0.3, 0.6, 0.3), CFrame.new(0, 2.5, 0), rgb(200, 206, 220))
	for i, puff in { { 0.4, 3, 1.1 }, { -0.4, 3.5, 0.9 }, { 0.2, 4.1, 0.6 } } do
		part(m, "Ball", Vector3.one * puff[3], CFrame.new(puff[1], puff[2], i * 0.1), rgb(220, 226, 238), false, 0.25)
	end
end

function BUILD.spring(m)
	ring(m, rgb(80, 255, 140))
	for n = 0, 4 do
		part(m, "Cylinder", Vector3.new(0.22, 1.9, 1.9), CFrame.new(0, 0.7 + n * 0.5, 0) * CFrame.Angles(0, n, 0.22) * UP, if n % 2 == 0 then rgb(150, 190, 255) else rgb(230, 238, 255))
	end
	part(m, "Block", Vector3.new(2.4, 0.35, 2.4), CFrame.new(0, 3.3, 0), rgb(255, 120, 90))
end

function BUILD.watch(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Cylinder", Vector3.new(0.5, 2.6, 2.6), CFrame.new(0, 2.3, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 206, 78))
	part(m, "Cylinder", Vector3.new(0.56, 2.1, 2.1), CFrame.new(0, 2.3, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 250, 236))
	part(m, "Block", Vector3.new(0.2, 0.9, 0.7), CFrame.new(0, 2.6, 0), rgb(23, 30, 50))
	part(m, "Block", Vector3.new(0.7, 0.2, 0.7), CFrame.new(0.25, 2.3, 0), rgb(230, 70, 70))
	part(m, "Block", Vector3.new(0.5, 0.4, 0.4), CFrame.new(0, 3.8, 0), rgb(255, 206, 78))
end

function BUILD.helper(m)
	ring(m, rgb(80, 255, 140))
	part(m, "Block", Vector3.new(1.6, 1, 1.6), CFrame.new(0, 1.3, 0), rgb(110, 230, 190))
	part(m, "Ball", Vector3.new(1.3, 1.3, 1.3), CFrame.new(0, 2.3, 0), rgb(236, 250, 246))
	part(m, "Ball", Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 3.3, 0), rgb(255, 206, 78), true)
	for _, side in { -0.3, 0.3 } do
		part(m, "Ball", Vector3.new(0.36, 0.36, 0.36), CFrame.new(side, 2.4, -0.58), rgb(23, 30, 50))
	end
end

function BUILD.spikes(m)
	ring(m, rgb(255, 80, 70))
	part(m, "Block", Vector3.new(3.2, 0.3, 1.2), CFrame.new(0, 0.3, 0), rgb(70, 74, 92))
	for n = -2, 2 do
		part(m, "Block", Vector3.new(0.42, 1.1, 0.42), CFrame.new(n * 0.62, 0.8, 0) * CFrame.Angles(0.7, n, 0.6), rgb(214, 220, 232))
	end
end

function BUILD.mark(m)
	ring(m, rgb(255, 80, 70))
	part(m, "Cylinder", Vector3.new(0.2, 2.8, 2.8), CFrame.new(0, 2.2, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 90, 150), true)
	part(m, "Cylinder", Vector3.new(0.26, 1.9, 1.9), CFrame.new(0, 2.2, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 245, 250))
	part(m, "Cylinder", Vector3.new(0.32, 0.9, 0.9), CFrame.new(0, 2.2, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 90, 150), true)
end

-- Главный цвет предмета: вспышка при подборе и полоска времени.
ItemsView.COLORS = {
	turbo = rgb(255, 130, 40), shield = rgb(90, 190, 255), phantom = rgb(225, 235, 255), freeze = rgb(150, 230, 255),
	jammer = rgb(190, 90, 255), magnet = rgb(230, 70, 70), radar = rgb(80, 255, 140), wave = rgb(90, 220, 255), life = rgb(255, 70, 110),
	decoy = rgb(255, 160, 90), smoke = rgb(196, 204, 224), spring = rgb(150, 190, 255), watch = rgb(255, 206, 78), helper = rgb(110, 230, 190),
	oil = rgb(70, 66, 90), slime = rgb(120, 215, 60), glitch = rgb(200, 80, 255), fog = rgb(95, 90, 110), alarm = rgb(255, 50, 50),
	anchor = rgb(110, 116, 140), portal = rgb(255, 120, 230), thief = rgb(150, 105, 70), spikes = rgb(214, 220, 232), mark = rgb(255, 90, 150),
} :: { [string]: Color3 }

-- Модель предмета с опорой в точке на полу: ставить через PivotTo.
function ItemsView.build(kind: string): Model
	local model = Instance.new("Model")
	model.Name = kind
	BUILD[kind](model)
	local origin = Instance.new("Part")
	origin.Anchored, origin.CanCollide, origin.CanQuery, origin.Transparency = true, false, false, 1
	origin.Size = Vector3.one
	origin.Parent = model
	model.PrimaryPart = origin
	return model
end

-- Расставляет предметы новой поездки.
function ItemsView.show(world: Instance, list: { Items.Item })
	folder:ClearAllChildren()
	folder.Parent = world
	for _, entry in shown do
		for _, beam in entry.beam do
			beam:Destroy()
		end
	end
	table.clear(shown)
	ItemsFx.clear(world)
	for _, item in list do
		local model = ItemsView.build(item.kind)
		local base = CFrame.new(item.x, 0, item.z)
		model:PivotTo(base)
		model.Parent = folder
		table.insert(shown, { item = item, model = model, base = base, beam = if Items.KINDS[item.kind].good then ItemsFx.beam(item.kind, item.x, item.z) else {} })
	end
end

local function say(robot: BasePart, text: string, color: Color3)
	if not label or not label:IsDescendantOf(robot) then
		local gui = Instance.new("BillboardGui")
		gui.Name = "ItemText"
		gui.Size = UDim2.fromOffset(240, 30)
		gui.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
		gui.AlwaysOnTop = true
		gui.Parent = robot
		local made = Instance.new("TextLabel")
		made.Size = UDim2.fromScale(1, 1)
		made.BackgroundTransparency = 1
		made.Font = Enum.Font.GothamBlack
		made.TextSize = 18
		made.TextStrokeTransparency = 0.2
		made.Parent = gui
		label = made
	end
	local current = label :: TextLabel
	setText(current, text)
	current.TextColor3 = color
end

-- Каждый кадр: бусты крутятся и покачиваются, над роботом видно, что сейчас действует.
function ItemsView.update(robot: BasePart, effects: Items.Effects, clock: number)
	for _, entry in shown do
		if entry.item.taken then
			if entry.model.Parent then
				ItemsFx.pop(entry.item.kind, entry.item.x, entry.item.z)
				for _, beam in entry.beam do
					beam.Parent = nil
				end
			end
			entry.model.Parent = nil
		elseif Items.KINDS[entry.item.kind].good then
			local t = os.clock()
			entry.model:PivotTo(entry.base * CFrame.new(0, 0.35 * math.sin(t * 3), 0) * CFrame.Angles(0, t * 1.6, 0))
		end
	end
	ItemsFx.update(robot, effects, clock)
	local words, color = {}, rgb(120, 255, 160)
	for kind, info in Items.KINDS do
		if Items.active(effects, kind, clock) then
			table.insert(words, `{info.name} {math.ceil(effects[kind] - clock)}`)
			if not info.good then
				color = rgb(255, 120, 100)
			end
		end
	end
	say(robot, table.concat(words, " · "), color)
end

return ItemsView
