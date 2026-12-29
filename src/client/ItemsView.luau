-- Вид бустов и помех: маленькие модели из деталей, их покачивание и надпись над роботом. Файл графики (klarik9107).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Items"))

local ItemsView = {}

local rgb = Color3.fromRGB
local UP = CFrame.Angles(0, 0, math.pi / 2) -- цилиндр стоймя
local folder = Instance.new("Folder")
folder.Name = "Items"

local shown: { { item: Items.Item, model: Model, base: CFrame } } = {}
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
	p.CastShadow = not glow
	p.Parent = model
end

local function ring(model: Model, color: Color3)
	part(model, "Cylinder", Vector3.new(0.12, 4.4, 4.4), CFrame.new(0, 0.1, 0) * UP, color, true, 0.55)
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

-- Расставляет предметы новой поездки.
function ItemsView.show(world: Instance, list: { Items.Item })
	folder:ClearAllChildren()
	folder.Parent = world
	table.clear(shown)
	for _, item in list do
		local model = Instance.new("Model")
		model.Name = item.kind
		BUILD[item.kind](model)
		local origin = Instance.new("Part") -- невидимая опора в точке на полу
		origin.Anchored, origin.CanCollide, origin.CanQuery, origin.Transparency = true, false, false, 1
		origin.Size = Vector3.one
		origin.Parent = model
		model.PrimaryPart = origin
		local base = CFrame.new(item.x, 0, item.z)
		model:PivotTo(base)
		model.Parent = folder
		table.insert(shown, { item = item, model = model, base = base })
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
	current.Text = text
	current.TextColor3 = color
end

-- Каждый кадр: бусты крутятся и покачиваются, над роботом видно, что сейчас действует.
function ItemsView.update(robot: BasePart, effects: Items.Effects, clock: number)
	for _, entry in shown do
		if entry.item.taken then
			entry.model.Parent = nil
		elseif Items.KINDS[entry.item.kind].good then
			local t = os.clock()
			entry.model:PivotTo(entry.base * CFrame.new(0, 0.35 * math.sin(t * 3), 0) * CFrame.Angles(0, t * 1.6, 0))
		end
	end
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
