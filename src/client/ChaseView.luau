-- Вид режима «Облава»: четыре района, склад и дроны. Файл графики (klarik9107).
-- Только картинка: стены и правила лежат в src/shared/Chase.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))

local rgb = Color3.fromRGB
local M = Enum.Material
local UP = CFrame.Angles(0, 0, math.pi / 2) -- цилиндр стоя
local CELL, SIZE = Chase.CELL, Chase.SIZE
local CREAM, GOLD, INK = rgb(255, 241, 202), rgb(255, 206, 78), rgb(23, 30, 50)

local ChaseView = {}

local function new(parent: Instance, shape: Enum.PartType, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	-- Мелочь, свет и плоские детали тени не дают: телефону легче, а разницы не видно.
	local flat = math.min(size.X, size.Y, size.Z) <= 1 -- разметка, полоски и доски на крышах
	p.CastShadow = p.Material ~= M.Neon and math.max(size.X, size.Y, size.Z) > 5 and not flat
	p.Parent = parent
	return p
end
local function box(parent: Instance, size: Vector3, x: number, y: number, z: number, color: Color3, material: Enum.Material?): Part
	return new(parent, Enum.PartType.Block, size, CFrame.new(x, y, z), color, material)
end
local function can(parent: Instance, width: number, height: number, x: number, y: number, z: number, color: Color3, material: Enum.Material?): Part
	return new(parent, Enum.PartType.Cylinder, Vector3.new(height, width, width), CFrame.new(x, y, z) * UP, color, material)
end
local function ball(parent: Instance, width: number, x: number, y: number, z: number, color: Color3, material: Enum.Material?): Part
	return new(parent, Enum.PartType.Ball, Vector3.one * width, CFrame.new(x, y, z), color, material)
end

-- Районы: порт, рынок, завод, парк. Порядок как в Chase.district.
-- roof ставит украшение на крышу одной клетки. Высоко не строим, чтобы не закрывать дорогу.
type District = { name: string, floor: Color3, material: Enum.Material, line: Color3, height: number, walls: { Color3 }, wall: Enum.Material, roof: (Instance, number, number, number, number) -> () }
ChaseView.districts = {
	{
		name = "Порт", floor = rgb(50, 78, 100), material = M.Concrete, line = rgb(96, 190, 214), height = 6,
		walls = { rgb(206, 98, 66), rgb(48, 124, 152), rgb(214, 160, 62), rgb(60, 92, 142) }, wall = M.SmoothPlastic,
		roof = function(world, x, y, z, kind) -- контейнеры, бочки, катушка каната
			if kind <= 2 then
				for _, s in { -5, 0, 5 } do
					box(world, Vector3.new(1.2, 0.6, 14), x + s, y + 0.3, z, rgb(30, 44, 64))
				end
			elseif kind == 3 then
				can(world, 5, 2.4, x - 3, y + 1.2, z - 2, rgb(226, 232, 236))
				can(world, 5.1, 0.6, x - 3, y + 1.4, z - 2, rgb(206, 70, 62))
				can(world, 4, 1.8, x + 4, y + 0.9, z + 3, rgb(150, 104, 66), M.Wood)
			else
				box(world, Vector3.new(11, 2.2, 6), x, y + 1.1, z, rgb(84, 150, 126))
				box(world, Vector3.new(0.6, 2.3, 6.1), x + 2, y + 1.1, z, CREAM)
			end
		end,
	},
	{
		name = "Рынок", floor = rgb(92, 62, 62), material = M.Cobblestone, line = rgb(255, 176, 90), height = 5,
		walls = { rgb(156, 86, 74), rgb(126, 74, 104), rgb(168, 112, 74) }, wall = M.Brick,
		roof = function(world, x, y, z, kind) -- полосатые навесы и фонарики
			if kind <= 3 then
				local bright = ({ rgb(226, 84, 74), rgb(70, 160, 150), rgb(236, 150, 60) })[kind]
				for n = 0, 4 do
					box(world, Vector3.new(3, 0.8, 14.6), x - 6 + n * 3, y + 0.6, z, if n % 2 == 0 then bright else CREAM, M.Fabric)
				end
			else
				box(world, Vector3.new(6, 1.6, 6), x - 2, y + 0.8, z, rgb(150, 104, 66), M.Wood)
				for n = 0, 2 do
					ball(world, 2.4, x - 4 + n * 2, y + 2.2, z + (n % 2) * 2 - 1, ({ rgb(236, 96, 74), rgb(255, 190, 70), rgb(130, 190, 90) })[n + 1])
				end
			end
		end,
	},
	{
		name = "Завод", floor = rgb(72, 70, 86), material = M.DiamondPlate, line = rgb(255, 200, 60), height = 7,
		walls = { rgb(92, 96, 116), rgb(110, 88, 82), rgb(76, 82, 104) }, wall = M.Metal,
		roof = function(world, x, y, z, kind) -- трубы, вентиляторы, полосатый край
			if kind == 1 then
				can(world, 6, 3, x, y + 1.5, z, rgb(132, 78, 70))
				can(world, 4.4, 0.3, x, y + 3.1, z, rgb(255, 128, 50), M.Neon).Name = "Pipe" -- имена для ChaseCity: дым, вращение, качание
			elseif kind == 2 then
				can(world, 9, 0.8, x, y + 0.4, z, rgb(44, 46, 58), M.Metal)
				box(world, Vector3.new(8, 0.3, 1.4), x, y + 0.9, z, rgb(170, 176, 192), M.Metal).Name = "Fan"
				box(world, Vector3.new(1.4, 0.3, 8), x, y + 0.9, z, rgb(170, 176, 192), M.Metal).Name = "Fan"
			else
				for n = 0, 3 do
					box(world, Vector3.new(4, 0.3, 2), x - 6 + n * 4, y + 0.15, z + 6.8, if n % 2 == 0 then GOLD else INK)
				end
			end
		end,
	},
	{
		name = "Парк", floor = rgb(120, 112, 84), material = M.Ground, line = rgb(150, 230, 130), height = 5,
		walls = { rgb(62, 128, 78), rgb(78, 146, 84), rgb(52, 112, 80) }, wall = M.Grass,
		roof = function(world, x, y, z, kind) -- круглые деревья и цветы
			if kind <= 2 then
				ball(world, 9, x, y + 1.5, z, rgb(96, 170, 92), M.Grass).Name = "Tree"
				ball(world, 6, x + 4, y + 1, z + 3, rgb(122, 190, 100), M.Grass).Name = "Tree"
			elseif kind == 3 then
				for n = 0, 4 do
					ball(world, 1.8, x - 5 + n * 2.6, y + 0.4, z + (n * 3) % 8 - 4, ({ rgb(255, 150, 180), rgb(255, 224, 120), CREAM })[n % 3 + 1])
				end
			end
		end,
	},
} :: { District }

-- quarter: папка квартала, куда встаёт украшение крыши. Далёкие кварталы ChaseCity убирает.
function ChaseView.city(world: Instance, quarter: (number, number) -> Instance)
	for n, district in ChaseView.districts do
		local sx, sz = if n % 2 == 1 then -1 else 1, if n <= 2 then -1 else 1
		-- Граница районов идёт по краю средней улицы, как в Chase.district.
		local wide, deep = (SIZE - sx * CELL) / 2, (SIZE - sz * CELL) / 2
		box(world, Vector3.new(wide, 1, deep), sx * (SIZE - wide) / 2, -0.5, sz * (SIZE - deep) / 2, district.floor, district.material)
	end
	for _, run in Chase.runs() do
		local first, last, j, n = run[1], run[2], run[3], run[4]
		local district = ChaseView.districts[n]
		local x1, z = Chase.world(first, j)
		local x2 = Chase.world(last, j)
		local height = district.height
		local wall = box(world, Vector3.new(x2 - x1 + CELL, height, CELL), (x1 + x2) / 2, height / 2, z, district.walls[(first * 7 + j * 5) % #district.walls + 1], district.wall)
		wall.CastShadow = true
		-- Светлая кромка внизу: сразу видно, где кончается дорога.
		box(world, Vector3.new(x2 - x1 + CELL + 0.4, 0.4, CELL + 0.4), (x1 + x2) / 2, 0.2, z, district.line:Lerp(district.floor, 0.35))
		for i = first, last do
			local x = Chase.world(i, j)
			district.roof(quarter(x, z), x, height, z, (i * 31 + j * 17 + i * j) % 4 + 1)
		end
	end
end

local function parcel(parent: Instance, size: number): Model
	local model = Instance.new("Model")
	local body = box(model, Vector3.new(2.2, 1.8, 2.2) * size, 0, 0, 0, rgb(215, 160, 95), M.Wood)
	box(model, Vector3.new(2.3, 1.9, 0.45) * size, 0, 0, 0, rgb(255, 225, 120))
	model.PrimaryPart = body
	model.Parent = parent
	return model
end

-- Склад в середине карты. Возвращает функцию: сколько посылок уже сдано.
function ChaseView.depot(world: Instance, total: number): (number) -> ()
	local wide = CELL * 3
	box(world, Vector3.new(wide, 0.2, wide), 0, 0.1, 0, rgb(70, 76, 104))
	for _, s in { -1, 1 } do
		for n = -4, 4 do -- жёлтая разметка пунктиром: это не забор, въезжать можно
			box(world, Vector3.new(3, 0.15, 1), n * 5, 0.2, s * (wide / 2 - 1), GOLD)
			box(world, Vector3.new(1, 0.15, 3), s * (wide / 2 - 1), 0.2, n * 5, GOLD)
		end
	end
	can(world, 15, 0.12, 0, 0.24, 0, GOLD)
	can(world, 13, 0.14, 0, 0.25, 0, rgb(70, 76, 104))
	local spots: { CFrame } = {}
	for _, corner in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local x, z = corner[1] * 18, corner[2] * 18
		box(world, Vector3.new(7.5, 0.7, 7.5), x, 0.4, z, rgb(128, 86, 58), M.Wood)
		can(world, 0.8, 9, x + corner[1] * 3.6, 4.5, z + corner[2] * 3.6, INK)
		ball(world, 2, x + corner[1] * 3.6, 9.4, z + corner[2] * 3.6, GOLD, M.Neon)
	end
	for n = 0, total - 1 do -- по очереди на все четыре поддона, снизу вверх
		local corner, place = n % 4, n // 4
		local x = (if corner % 2 == 0 then -18 else 18) + (if place % 2 == 0 then -1.7 else 1.7)
		local z = (if corner < 2 then -18 else 18) + (if place // 2 % 2 == 0 then -1.7 else 1.7)
		table.insert(spots, CFrame.new(x, 2.1 + place // 4 * 2.6, z) * CFrame.Angles(0, (n * 37 % 9 - 4) * 0.04, 0))
	end
	local boxes: { Model } = {}
	for n, spot in spots do
		boxes[n] = parcel(world, 1.4)
		boxes[n]:PivotTo(spot)
		boxes[n].Parent = nil
	end

	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.fromScale(16, 4)
	sign.StudsOffsetWorldSpace = Vector3.new(0, 3, CELL * 1.2) -- снизу экрана, чтобы надписи её не закрывали
	sign.MaxDistance = 260
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3, label.BackgroundTransparency = INK, 0.1
	label.TextColor3 = GOLD
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = "СКЛАД"
	label.Parent = sign
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.25, 0)
	corner.Parent = label
	local post = box(world, Vector3.one * 0.2, 0, 0.2, 0, GOLD)
	post.Transparency = 1
	sign.Adornee = post
	sign.Parent = post

	return function(count: number)
		for n, model in boxes do
			model.Parent = if n <= count then world else nil
		end
	end
end

-- Стрелка у робота: показывает, где склад.
-- Вторая стрелка, поменьше, ведёт к ближайшей посылке и красится в её цвет.
function ChaseView.arrow(world: Instance, size: number, away: number): (boolean, number, number, number, number, Color3?) -> ()
	local model = Instance.new("Model")
	local stem = box(model, Vector3.new(0.9, 0.3, 2.6) * size, 0, 0, 0.6 * size, GOLD, M.Neon)
	for _, s in { -1, 1 } do
		new(model, Enum.PartType.Block, Vector3.new(0.9, 0.3, 2.6) * size, CFrame.new(s * 0.75 * size, 0, -0.7 * size) * CFrame.Angles(0, s * 0.8, 0), GOLD, M.Neon)
	end
	stem.PivotOffset = stem.CFrame:Inverse()
	model.PrimaryPart = stem
	local painted: Color3 = GOLD
	return function(visible: boolean, x: number, z: number, tx: number, tz: number, color: Color3?)
		visible = visible and (tx - x) ^ 2 + (tz - z) ^ 2 > (away + 3) ^ 2 -- вплотную стрелка уже не нужна
		model.Parent = if visible then world else nil
		if visible then
			if color and color ~= painted then
				painted = color
				for _, p in model:GetChildren() do
					(p :: Part).Color = color
				end
			end
			local side = CFrame.lookAt(Vector3.new(x, 0.8, z), Vector3.new(tx, 0.8, tz))
			model:PivotTo(side * CFrame.new(0, 0, -away))
		end
	end
end

-- Дроны: у каждого вида свой силуэт. Нос смотрит в -Z.
local shapes: { [string]: (any, Color3) -> () } = {
	-- Гончая: низкая и острая, с двумя огнями сзади.
	hound = function(add, color)
		add("Block", Vector3.new(2.4, 0.9, 4.4), CFrame.new(0, 1.3, 0), INK)
		add("Block", Vector3.new(1.8, 0.7, 3.4), CFrame.new(0, 2, 0.3), color)
		add("Block", Vector3.new(1.75, 0.8, 1.75), CFrame.new(0, 1.35, -2.1) * CFrame.Angles(0, math.pi / 4, 0), color)
		for _, s in { -1, 1 } do
			add("Block", Vector3.new(0.3, 1.5, 1.7), CFrame.new(s * 1.2, 2.5, 1.3) * CFrame.Angles(0.5, 0, -s * 0.35), color)
			add("Cylinder", Vector3.new(0.7, 1.3, 1.3), CFrame.new(s * 1.5, 0.8, 1.2), rgb(40, 44, 60))
			add("Cylinder", Vector3.new(0.7, 1.3, 1.3), CFrame.new(s * 1.5, 0.8, -1.2), rgb(40, 44, 60))
			add("Block", Vector3.new(0.6, 0.4, 0.3), CFrame.new(s * 0.7, 1.5, 2.25), color, true)
			add("Block", Vector3.new(0.75, 0.28, 0.3), CFrame.new(s * 0.55, 2.1, -1.45) * CFrame.Angles(0, 0, s * 0.35), CREAM, true)
		end
	end,
	-- Засадник: высокий, с тарелкой и длинной антенной.
	ambush = function(add, color)
		add("Cylinder", Vector3.new(0.7, 3.4, 3.4), CFrame.new(0, 0.9, 0) * UP, INK)
		add("Cylinder", Vector3.new(2.6, 2.2, 2.2), CFrame.new(0, 2.4, 0) * UP, color)
		add("Cylinder", Vector3.new(0.3, 2.7, 2.7), CFrame.new(0, 1.5, 0) * UP, color, true)
		add("Ball", Vector3.one * 1.5, CFrame.new(0, 3, -0.7), CREAM, true)
		add("Ball", Vector3.one * 0.7, CFrame.new(0, 3, -1.25), INK)
		add("Cylinder", Vector3.new(0.4, 3.4, 3.4), CFrame.new(0, 4.6, 0.5) * CFrame.Angles(0.7, 0, 0) * UP, rgb(220, 224, 236))
		add("Cylinder", Vector3.new(0.45, 1.2, 1.2), CFrame.new(0, 4.75, 0.35) * CFrame.Angles(0.7, 0, 0) * UP, color, true)
		add("Cylinder", Vector3.new(3.4, 0.2, 0.2), CFrame.new(1, 4.6, 0.8) * UP, rgb(200, 205, 220))
		add("Ball", Vector3.one * 0.6, CFrame.new(1, 6.4, 0.8), color, true)
	end,
	-- Сторож: круглый, в фуражке, светит фонарём под ноги.
	guard = function(add, color)
		add("Cylinder", Vector3.new(0.8, 3.6, 3.6), CFrame.new(0, 0.9, 0) * UP, INK)
		add("Ball", Vector3.one * 3.4, CFrame.new(0, 2.5, 0), color)
		add("Cylinder", Vector3.new(0.4, 3.7, 3.7), CFrame.new(0, 2.2, 0) * UP, INK)
		add("Cylinder", Vector3.new(0.9, 2.6, 2.6), CFrame.new(0, 4.2, 0) * UP, rgb(44, 62, 104))
		add("Block", Vector3.new(2.4, 0.25, 1.3), CFrame.new(0, 3.85, -1.3), INK)
		for _, s in { -1, 1 } do
			add("Ball", Vector3.one * 0.8, CFrame.new(s * 0.65, 3, -1.35), CREAM, true)
			add("Ball", Vector3.one * 0.4, CFrame.new(s * 0.65, 3, -1.7), INK)
		end
		add("Cylinder", Vector3.new(1.4, 0.8, 0.8), CFrame.new(1.8, 2, -1.2) * CFrame.Angles(0, math.pi / 2, 0), GOLD, true)
		add("Cylinder", Vector3.new(0.1, 8, 8), CFrame.new(0, 0.3, -7) * UP, rgb(255, 240, 170), true).Transparency = 0.75
	end,
	-- Тяжёлый: бульдозер с отвалом и трубами.
	heavy = function(add, color)
		add("Block", Vector3.new(3, 1.8, 3.6), CFrame.new(0, 1.8, 0.3), color)
		add("Block", Vector3.new(2, 1.3, 1.6), CFrame.new(0, 3.2, 0.9), INK)
		add("Block", Vector3.new(1.7, 0.6, 0.2), CFrame.new(0, 3.3, 0.05), rgb(255, 80, 60), true)
		add("Block", Vector3.new(4.6, 1.8, 0.5), CFrame.new(0, 1.2, -2.1) * CFrame.Angles(0.2, 0, 0), rgb(170, 176, 192))
		for n = 0, 3 do
			add("Block", Vector3.new(0.6, 1.82, 0.52), CFrame.new(-1.65 + n * 1.1, 1.2, -2.12) * CFrame.Angles(0.2, 0, 0), GOLD)
		end
		for _, s in { -1, 1 } do
			add("Block", Vector3.new(0.9, 1.4, 4), CFrame.new(s * 1.8, 0.75, 0.3), rgb(36, 38, 50))
			add("Cylinder", Vector3.new(1.6, 0.6, 0.6), CFrame.new(s * 1.1, 3.4, 1.9) * UP, rgb(120, 126, 146))
		end
	end,
}

-- Нюхач: длинный нос на колёсиках, уши-радары.
shapes.sniffer = function(add, color)
	add("Block", Vector3.new(2.2, 1.5, 3), CFrame.new(0, 1.7, 0.6), color)
	add("Block", Vector3.new(2.3, 0.4, 3.1), CFrame.new(0, 1.2, 0.6), INK)
	add("Cylinder", Vector3.new(2, 1.1, 1.1), CFrame.new(0, 1.3, -1.8) * CFrame.Angles(0, math.pi / 2, 0), color)
	add("Ball", Vector3.one * 1.2, CFrame.new(0, 1.3, -2.8), INK)
	for _, s in { -1, 1 } do
		add("Ball", Vector3.one * 0.8, CFrame.new(s * 0.6, 2.4, -0.8), CREAM, true)
		add("Ball", Vector3.one * 0.36, CFrame.new(s * 0.6, 2.45, -1.14), INK)
		add("Cylinder", Vector3.new(0.3, 1.5, 1.5), CFrame.new(s * 1.3, 2.9, 0.9) * CFrame.Angles(0, 0, s * 0.5), rgb(220, 224, 236))
		add("Cylinder", Vector3.new(0.6, 1.2, 1.2), CFrame.new(s * 1.3, 0.6, 1.5), rgb(40, 44, 60))
		add("Cylinder", Vector3.new(0.6, 1.2, 1.2), CFrame.new(s * 1.3, 0.6, -0.2), rgb(40, 44, 60))
	end
end
-- Липучка: бак со слизью и капающая труба.
shapes.sticky = function(add, color)
	add("Block", Vector3.new(3, 0.9, 3.6), CFrame.new(0, 0.9, 0), INK)
	add("Ball", Vector3.one * 2.9, CFrame.new(0, 2.5, 0.2), color).Transparency = 0.25
	add("Ball", Vector3.one * 1.7, CFrame.new(0, 2.2, 0.2), color, true)
	add("Cylinder", Vector3.new(0.4, 1.7, 1.7), CFrame.new(0, 3.9, 0.2) * UP, rgb(220, 224, 236))
	add("Cylinder", Vector3.new(1.5, 0.8, 0.8), CFrame.new(0, 1.2, 2.2) * CFrame.Angles(0, math.pi / 2, 0.4), rgb(120, 126, 146))
	for _, s in { -1, 1 } do
		add("Ball", Vector3.one * 0.7, CFrame.new(s * 0.6, 3, -1.05), CREAM, true)
		add("Ball", Vector3.one * 0.34, CFrame.new(s * 0.6, 3, -1.36), INK)
		add("Cylinder", Vector3.new(0.6, 1.3, 1.3), CFrame.new(s * 1.6, 0.65, 0), rgb(40, 44, 60))
	end
end
-- Летун: четыре винта и прожектор вниз.
shapes.flyer = function(add, color)
	add("Ball", Vector3.one * 2.2, CFrame.new(0, 2, 0), color)
	add("Cylinder", Vector3.new(0.35, 2.4, 2.4), CFrame.new(0, 2, 0) * UP, INK)
	add("Ball", Vector3.one * 1, CFrame.new(0, 1.9, -0.8), CREAM, true)
	add("Ball", Vector3.one * 0.45, CFrame.new(0, 1.85, -1.2), INK)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			add("Block", Vector3.new(0.3, 0.25, 2.4), CFrame.new(x, 2.4, z) * CFrame.Angles(0, x * z * math.pi / 4, 0), INK)
			add("Cylinder", Vector3.new(0.12, 2, 2), CFrame.new(x * 1.7, 2.7, z * 1.7) * UP, rgb(220, 236, 255)).Transparency = 0.5
			add("Ball", Vector3.one * 0.4, CFrame.new(x * 1.7, 2.75, z * 1.7), color, true)
		end
	end
end
-- Командир: броневик с мигалкой и звездой.
shapes.boss = function(add, color)
	add("Block", Vector3.new(3.2, 1.5, 4.4), CFrame.new(0, 1.6, 0), INK)
	add("Block", Vector3.new(2.6, 1.2, 2.4), CFrame.new(0, 2.9, 0.4), color)
	add("Block", Vector3.new(2.2, 0.5, 0.2), CFrame.new(0, 3, -0.85), rgb(255, 90, 80), true)
	add("Block", Vector3.new(3.4, 0.35, 4.6), CFrame.new(0, 1.3, 0), GOLD)
	add("Block", Vector3.new(3, 0.9, 0.6), CFrame.new(0, 1, -2.3) * CFrame.Angles(0.35, 0, 0), rgb(170, 176, 192))
	for n = 0, 2 do -- звезда на крыше
		add("Block", Vector3.new(1.1, 0.16, 1.1), CFrame.new(0, 3.6, 0.6) * CFrame.Angles(0, n * math.pi / 6, 0), GOLD, true)
	end
	for _, s in { -1, 1 } do
		add("Ball", Vector3.one * 0.7, CFrame.new(s * 0.9, 3.8, -0.4), if s < 0 then rgb(255, 60, 60) else rgb(70, 130, 255), true)
		for _, z in { -1.4, 0, 1.4 } do
			add("Cylinder", Vector3.new(0.7, 1.3, 1.3), CFrame.new(s * 1.7, 0.65, z), rgb(40, 44, 60))
		end
		add("Cylinder", Vector3.new(2.4, 0.18, 0.18), CFrame.new(s * 1.1, 4.4, 1.5) * UP, rgb(200, 205, 220))
	end
end

-- Цвета видов: у модели и на мини-карте.
ChaseView.DRONES = {
	hound = rgb(255, 70, 70), ambush = rgb(255, 120, 220), guard = rgb(186, 240, 84), heavy = rgb(255, 165, 50),
	sniffer = rgb(150, 120, 255), sticky = rgb(90, 220, 120), flyer = rgb(90, 200, 255), boss = rgb(200, 40, 60),
} :: { [string]: Color3 }

function ChaseView.drone(id: string, size: number): Model
	local color = ChaseView.DRONES[id]
	local model = Instance.new("Model")
	model.Name = id
	local function add(shape: string, s: Vector3, at: CFrame, c: Color3, glow: boolean?): Part
		return new(model, (Enum.PartType :: any)[shape], s * size, CFrame.new(at.Position * size) * at.Rotation, c, if glow then M.Neon else M.SmoothPlastic)
	end
	shapes[id](add, color)
	local body = model:GetChildren()[1] :: Part
	body.PivotOffset = body.CFrame:Inverse()
	model.PrimaryPart = body
	return model
end

return ChaseView
