-- Вид карты «Садовый квартал»: круглый остров с садом-лабиринтом. Всё из обычных деталей Roblox.
-- Только внешний вид. Места изгороди, домов и прудов берём из src/shared/Garden.luau, поэтому стены и картинка совпадают.
-- Работает, только когда выбрана карта "garden". Карта меняется на ходу: Main ставит миру атрибут Level.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Garden = require(Shared:WaitForChild("Garden"))
local Level = require(Shared:WaitForChild("Level")) :: any
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local M = Enum.Material
local rgb = Color3.fromRGB
local GRASS, LAWN, SAND = rgb(112, 178, 92), rgb(136, 200, 104), rgb(222, 196, 150)
local COBBLE, STONE, WHITE = rgb(198, 176, 160), rgb(206, 202, 196), rgb(246, 240, 228)
local HEDGE, LEAF, WOOD = rgb(58, 134, 72), rgb(92, 172, 84), rgb(146, 102, 68)
local PINK, YELLOW, RED = rgb(244, 130, 176), rgb(255, 206, 84), rgb(222, 74, 66)
local WATER, ORANGE, VIOLET = rgb(82, 176, 218), rgb(240, 138, 52), rgb(164, 122, 220)
local PETALS = { PINK, YELLOW, WHITE, VIOLET, RED }
local UP = CFrame.Angles(0, 0, math.pi / 2)
local random = Random.new(7)

-- Солнечное утро: на остальных картах ночь, вечер и глубина.
MapLight.add("garden", {
	ClockTime = 9.5,
	GeographicLatitude = 30,
	Brightness = 2.7,
	Ambient = rgb(128, 134, 130),
	OutdoorAmbient = rgb(150, 156, 150),
	ColorShift_Top = rgb(40, 30, 8),
})

local garden = Instance.new("Folder")
garden.Name = "Garden"

local function add(class: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material): any
	local p = Instance.new(class) :: any
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CastShadow = size.Y > 1 and size.Magnitude > 2
	p.Size = size
	p.CFrame = place
	p.Color = color
	p.Material = material
	p.Parent = garden
	return p
end
local function box(place: CFrame, w: number, h: number, d: number, color: Color3, material: Enum.Material)
	return add("Part", Vector3.new(w, h, d), place, color, material)
end
-- Круглый столбик: y0 низ, y1 верх.
local function disc(x: number, z: number, r: number, y0: number, y1: number, color: Color3, material: Enum.Material)
	local p = add("Part", Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(x, (y0 + y1) / 2, z) * UP, color, material)
	p.Shape = Enum.PartType.Cylinder
	p.CastShadow = y1 - y0 > 1
	return p
end
local function ball(x: number, y: number, z: number, r: number, color: Color3, material: Enum.Material)
	-- Случайный поворот, чтобы рисунок листвы не повторялся.
	local p = add("Part", Vector3.one * r * 2, CFrame.new(x, y, z) * CFrame.Angles(0, random:NextNumber(0, 6), 0), color, material)
	p.Shape = Enum.PartType.Ball
	return p
end
-- Приплюснутый или вытянутый шар.
local function egg(place: CFrame, size: Vector3, color: Color3, material: Enum.Material)
	local p = add("Part", size, place, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end
local function polar(a: number, r: number): (number, number)
	return math.cos(math.rad(a)) * r, math.sin(math.rad(a)) * r
end
local function flower(x: number, y: number, z: number, size: number)
	ball(x, y, z, size, PETALS[random:NextInteger(1, #PETALS)], M.SmoothPlastic)
end
local function lamp(x: number, z: number)
	disc(x, z, 0.2, 0, 5.4, rgb(66, 74, 72), M.Metal)
	ball(x, 5.8, z, 0.7, rgb(255, 226, 160), M.Neon)
end
local function tree(x: number, z: number, r: number, color: Color3)
	disc(x, z, r * 0.24, 0, r * 1.5, WOOD, M.Wood)
	ball(x, r * 2, z, r * 1.05, color, M.LeafyGrass)
	for i = 1, 3 do
		local a = i * 2.1 + random:NextNumber(-0.4, 0.4)
		ball(x + math.cos(a) * r * 0.6, r * random:NextNumber(1.5, 2), z + math.sin(a) * r * 0.6, r * 0.7, color, M.LeafyGrass)
	end
end

-- Земля: круги друг на друге, каждый следующий чуть выше
local function ground()
	disc(0, 0, 150, -7, -0.5, rgb(126, 98, 74), M.Ground) -- остров
	disc(0, 0, 150, -0.6, -0.3, GRASS, M.Grass)
	disc(0, 0, 102, -0.4, -0.02, STONE, M.Cobblestone)
	disc(0, 0, Garden.rim, -0.4, 0.01, SAND, M.Sand) -- наружная дорога
	disc(0, 0, 69, -0.4, 0.04, STONE, M.Cobblestone)
	disc(0, 0, 61, -0.4, 0.07, LAWN, M.Grass) -- средняя дорога по траве
	disc(0, 0, 37, -0.4, 0.1, STONE, M.Cobblestone)
	disc(0, 0, 29.5, -0.4, 0.13, COBBLE, M.Cobblestone) -- площадь у оранжереи
	-- Полосатый газон, как после газонокосилки
	for _, r in { 41, 49, 57 } do
		for a = 0, 354, 6 do
			local x, z = polar(a, r)
			box(CFrame.new(x, 0.05, z) * CFrame.Angles(0, -math.rad(a), 0), 3.6, 0.06, r * 0.107, GRASS, M.Grass)
		end
	end
	-- Плитка в проходах: видно, куда можно проехать
	for i, hedge in Garden.hedges do
		for k, arc in hedge.arcs do
			local after = hedge.arcs[k % #hedge.arcs + 1]
			local middle = (arc[2] + after[1] + (if after[1] < arc[2] then 360 else 0)) / 2
			if i == 2 and k == #hedge.arcs then
				middle = 90 -- дуги наружного кольца записаны не с нуля
			end
			for step = -1, 1 do
				local x, z = polar(middle, hedge.r + step * 3.4)
				box(CFrame.new(x, 0.09, z) * CFrame.Angles(0, -math.rad(middle), 0), 2.6, 0.14, 9, WHITE, M.Cobblestone)
			end
		end
	end
end

-- Стриженая изгородь: ровный бортик, поверх пышная листва с цветами
local function hedges()
	for _, hedge in Garden.hedges do
		for _, arc in hedge.arcs do
			local n = math.ceil(math.rad(arc[2] - arc[1]) * hedge.r / 2.8)
			for i = 0, n do
				local a = arc[1] + (arc[2] - arc[1]) * i / n
				local x, z = polar(a, hedge.r)
				local turn = CFrame.Angles(0, -math.rad(a), 0)
				box(CFrame.new(x, 1.3, z) * turn, hedge.t * 2 - 0.3, 2.6, 3.1, HEDGE, M.LeafyGrass)
				ball(x, 2.7, z, hedge.t * random:NextNumber(0.85, 1), if i % 3 == 0 then LEAF else HEDGE, M.LeafyGrass)
				if i % 2 == 0 then
					local fx, fz = polar(a + random:NextNumber(-1, 1), hedge.r + random:NextNumber(-1.2, 1.2))
					flower(fx, 4.3, fz, 0.36)
				elseif i % 4 == 1 then -- гроздь ягод сбоку, со стороны камеры
					for b = 0, 2 do
						ball(x + b * 0.45 - 0.45, 2.7 + b % 2 * 0.45, z + hedge.t * 0.85, 0.3, if hedge.r > 60 then RED else VIOLET, M.SmoothPlastic)
					end
				end
			end
			-- Каменные тумбы с фонарями по краям прохода
			for _, tip in arc do
				local x, z = polar(tip, hedge.r)
				disc(x, z, hedge.t, 0, 3.4, WHITE, M.Cobblestone)
				disc(x, z, hedge.t + 0.25, 3.4, 3.8, STONE, M.Concrete)
				ball(x, 4.7, z, 0.95, rgb(255, 226, 160), M.Neon)
			end
		end
	end
	-- Край карты: белый заборчик по кругу
	for a = 0, 357, 3 do
		local x, z = polar(a, Garden.rim + 0.6)
		local turn = CFrame.new(x, 0, z) * CFrame.Angles(0, -math.rad(a), 0)
		box(turn * CFrame.new(0, 1.2, 0), 0.5, 2.6, 0.9, WHITE, M.WoodPlanks)
		box(turn * CFrame.new(0, 1.7, 0), 0.3, 0.4, 5.4, WHITE, M.WoodPlanks)
		box(turn * CFrame.new(0, 0.8, 0), 0.3, 0.4, 5.4, WHITE, M.WoodPlanks)
	end
end

local build: { [string]: (x: number, z: number, t: number, a: number) -> () } = {}

-- Оранжерея: стеклянный купол, внутри деревья
function build.dome(x, z, t)
	disc(x, z, t, 0, 1.4, WHITE, M.Cobblestone)
	disc(x, z, t - 0.8, 1.4, 1.6, GRASS, M.Grass)
	for i = 1, 6 do
		local px, pz = polar(i * 60, t * 0.52)
		tree(x + px, z + pz, 2, if i % 2 == 0 then PINK else LEAF)
	end
	tree(x, z, 3.4, rgb(120, 190, 96))
	local glass = egg(CFrame.new(x, 1.5, z), Vector3.new(t * 1.88, 24, t * 1.88), rgb(190, 236, 240), M.Glass)
	glass.Transparency = 0.72
	glass.CastShadow = false
	-- Белые рёбра купола
	for i = 0, 11 do
		local turn = CFrame.new(x, 1.5, z) * CFrame.Angles(0, i * math.pi / 6, 0)
		for k = 0, 5 do
			local a, b = k * math.pi / 12, (k + 1) * math.pi / 12
			local p, q = Vector3.new(math.cos(a) * t * 0.95, math.sin(a) * 12.1, 0), Vector3.new(math.cos(b) * t * 0.95, math.sin(b) * 12.1, 0)
			box(turn * CFrame.lookAt((p + q) / 2, q), 0.32, 0.32, (q - p).Magnitude + 0.1, WHITE, M.SmoothPlastic)
		end
	end
	disc(x, z, 1.4, 13.3, 14.2, WHITE, M.SmoothPlastic)
	ball(x, 15, z, 1, ORANGE, M.Neon)
end

function build.flowers(x, z, t)
	disc(x, z, t, 0, 0.9, WHITE, M.Cobblestone)
	disc(x, z, t - 0.4, 0.9, 1, rgb(110, 78, 58), M.Ground)
	for ring = 0, 2 do
		for i = 1, math.max(ring * 6, 1) do
			local px, pz = polar(i * 360 / math.max(ring * 6, 1), ring * t * 0.38)
			flower(x + px, 1.9 - ring * 0.3, z + pz, 0.55)
		end
	end
end

-- Пруд с кувшинками и лягушкой
function build.pond(x, z, t)
	disc(x, z, t, 0, 0.7, STONE, M.Slate)
	disc(x, z, t - 1, 0.2, 0.74, WATER, M.SmoothPlastic).Reflectance = 0.15
	for i = 1, 16 do
		local px, pz = polar(i * 22.5, t - 0.5)
		ball(x + px, 0.6, z + pz, random:NextNumber(0.6, 1), rgb(176, 172, 168), M.Slate)
	end
	for i = 1, 5 do
		local px, pz = polar(i * 72 + 20, t * 0.5)
		disc(x + px, z + pz, 1.05, 0.72, 0.84, LEAF, M.SmoothPlastic)
		if i % 2 == 1 then
			egg(CFrame.new(x + px, 1.1, z + pz), Vector3.new(0.9, 0.6, 0.9), PINK, M.SmoothPlastic)
		end
	end
	egg(CFrame.new(x, 1.2, z), Vector3.new(1.8, 1.1, 2), rgb(100, 190, 80), M.SmoothPlastic)
	for _, s in { -1, 1 } do
		ball(x + s * 0.5, 1.8, z - 0.5, 0.36, WHITE, M.SmoothPlastic)
		ball(x + s * 0.5, 1.88, z - 0.74, 0.18, rgb(30, 34, 40), M.SmoothPlastic)
	end
end

local function door(x: number, z: number, t: number, y: number)
	-- Дверь смотрит вниз по карте, к камере.
	box(CFrame.new(x, y + 1.5, z + t), 2.2, 3, 0.5, WOOD, M.WoodPlanks)
	ball(x + 0.7, y + 1.5, z + t + 0.3, 0.15, YELLOW, M.Neon)
	for _, s in { -1, 1 } do
		local a = math.rad(90 + s * 42)
		local px, pz = math.cos(a) * t, math.sin(a) * t
		local pane = disc(x + px, z + pz, 0.8, y + 1.9, y + 2.3, rgb(255, 214, 130), M.Neon)
		pane.CFrame = CFrame.lookAt(Vector3.new(x + px, y + 2.2, z + pz), Vector3.new(x + px * 2, y + 2.2, z + pz * 2)) * CFrame.Angles(0, math.pi / 2, 0)
	end
end

-- Дом-гриб
function build.mushroom(x, z, t)
	disc(x, z, t * 0.72, 0, 5, WHITE, M.Plaster)
	egg(CFrame.new(x, 5, z), Vector3.new(t * 2.1, 7, t * 2.1), RED, M.SmoothPlastic)
	disc(x, z, t * 0.98, 4.4, 5, rgb(240, 214, 196), M.Plaster)
	for i = 1, 7 do
		local px, pz = polar(i * 51, t * (if i % 2 == 0 then 0.75 else 0.45))
		egg(CFrame.new(x + px, if i % 2 == 0 then 7.2 else 8.05, z + pz), Vector3.new(1.9, 0.7, 1.9), WHITE, M.SmoothPlastic)
	end
	door(x, z, t * 0.72, 0)
end

-- Дом-тыква
function build.pumpkin(x, z, t)
	for i = 0, 5 do
		egg(CFrame.new(x, 3.6, z) * CFrame.Angles(0, i * math.pi / 6, 0), Vector3.new(t * 2, 7.4, t * 0.85), if i % 2 == 0 then ORANGE else rgb(226, 118, 40), M.SmoothPlastic)
	end
	disc(x, z, 0.8, 6.8, 9, rgb(86, 132, 62), M.Wood)
	egg(CFrame.new(x + 1.8, 7.8, z) * CFrame.Angles(0, 0.4, 0.4), Vector3.new(3.4, 0.4, 2), LEAF, M.LeafyGrass)
	door(x, z, t * 0.93, 0)
end

-- Круглый домик с конусной крышей
function build.cottage(x, z, t)
	disc(x, z, t * 0.86, 0, 5, rgb(250, 232, 206), M.Plaster)
	disc(x, z, t * 0.92, 0, 0.8, STONE, M.Cobblestone)
	for i = 0, 9 do
		disc(x, z, (t + 0.4) * (1 - i / 10.5), 4.8 + i * 0.62, 5.5 + i * 0.62, if i % 2 == 0 then rgb(92, 146, 196) else rgb(76, 126, 176), M.RoofShingles)
	end
	box(CFrame.new(x + t * 0.5, 9, z - 1), 1.4, 4, 1.4, rgb(186, 96, 78), M.Brick)
	door(x, z, t * 0.86, 0)
end

-- Беседка с розовой крышей
function build.gazebo(x, z, t)
	disc(x, z, t, 0, 0.8, WHITE, M.WoodPlanks)
	for i = 1, 8 do
		local px, pz = polar(i * 45, t - 0.8)
		disc(x + px, z + pz, 0.32, 0.8, 5.6, WHITE, M.SmoothPlastic)
	end
	for i = 0, 7 do
		disc(x, z, (t + 0.3) * (1 - i / 8.5), 5.4 + i * 0.5, 6 + i * 0.5, if i % 2 == 0 then PINK else WHITE, M.SmoothPlastic)
	end
	for i = 1, 16 do -- огоньки на ниточке под крышей
		local px, pz = polar(i * 22.5, t + 0.1)
		ball(x + px, 4.7 - i % 2 * 0.55, z + pz, 0.3, if i % 3 == 0 then PINK else rgb(255, 226, 150), M.Neon)
	end
	ball(x, 9.9, z, 0.7, YELLOW, M.Neon)
	disc(x, z, 1.6, 0.8, 2.4, WOOD, M.Wood)
end

local sails: { { part: BasePart, rest: CFrame } } = {}
local hub = CFrame.new()
-- Мельница, крылья крутятся
function build.mill(x, z, t)
	for i = 0, 7 do
		disc(x, z, t * (0.9 - i * 0.055), i * 1.5, i * 1.5 + 1.6, if i % 4 == 0 then RED else WHITE, M.Plaster)
	end
	egg(CFrame.new(x, 12, z), Vector3.new(t * 1.15, 5, t * 1.15), RED, M.SmoothPlastic)
	door(x, z, t * 0.88, 0)
	hub = CFrame.new(x, 12, z + t * 0.62)
	ball(x, 12, z + t * 0.6, 0.8, YELLOW, M.SmoothPlastic)
	for i = 0, 3 do
		local arm = CFrame.Angles(0, 0, i * math.pi / 2)
		for _, d in { { CFrame.new(0, 3.6, 0.2), Vector3.new(0.4, 7.2, 0.4), WOOD }, { CFrame.new(0.9, 4.2, 0.2), Vector3.new(1.8, 5.4, 0.15), rgb(255, 246, 226) } } do
			local rest = arm * (d[1] :: CFrame)
			table.insert(sails, { part = add("Part", d[2] :: Vector3, hub * rest, d[3] :: Color3, M.SmoothPlastic), rest = rest })
		end
	end
end

local bees: { { part: BasePart, center: Vector3, phase: number } } = {}
-- Пасека: шесть полосатых ульев, над ними пчёлы
function build.hives(x, z, t)
	disc(x, z, t, 0, 0.4, LAWN, M.Grass)
	for i = 0, 5 do
		local px, pz = polar(i * 60, if i == 0 then 0 else t * 0.6)
		for k = 0, 3 do
			disc(x + px, z + pz, 1.7 - math.abs(k - 0.8) * 0.36, 0.4 + k * 0.9, 1.3 + k * 0.9, if k % 2 == 0 then YELLOW else rgb(226, 162, 60), M.SmoothPlastic)
		end
		disc(x + px, z + pz, 0.4, 0.9, 1.5, rgb(70, 48, 36), M.SmoothPlastic).CFrame = CFrame.new(x + px, 1.4, z + pz + 1.4) * CFrame.Angles(0, math.pi / 2, 0)
	end
	for i = 1, 8 do
		local body = egg(CFrame.new(x, 6, z), Vector3.new(0.5, 0.5, 0.8), if i % 2 == 0 then YELLOW else rgb(40, 36, 34), M.SmoothPlastic)
		table.insert(bees, { part = body, center = Vector3.new(x, 5.6, z), phase = i * 0.8 })
	end
end

local TREES = { LEAF, PINK, rgb(236, 176, 76), rgb(126, 190, 92) }
local treeCount = 0
function build.tree(x, z, t)
	treeCount += 1
	disc(x, z, t, 0, 0.6, STONE, M.Cobblestone)
	tree(x, z, t * 1.25, TREES[treeCount % #TREES + 1])
end

local function buildAll()
	ground()
	hedges()
	for _, thing in Garden.things do
		local x, z = polar(thing.a, thing.r)
		build[thing.kind](x, z, thing.t, thing.a)
	end
	task.wait() -- дальний вид на следующем кадре, чтобы игра не замерла
	-- За забором: рощи, грядки и облака вокруг острова
	for i = 1, 44 do
		local x, z = polar(i * 8.2 + random:NextNumber(-3, 3), random:NextNumber(110, 142))
		tree(x, z, random:NextNumber(2.6, 4.4), TREES[random:NextInteger(1, #TREES)])
	end
	for i = 0, 11 do
		local a = i * 30 + 14
		for k = -2, 2 do
			local x, z = polar(a + k * 1.6, 106)
			egg(CFrame.new(x, 0.5, z), Vector3.new(2, 1.7, 2), if i % 3 == 0 then ORANGE elseif i % 3 == 1 then LEAF else VIOLET, M.SmoothPlastic)
		end
	end
	for i = 1, 14 do
		local x, z = polar(i * 25.7, random:NextNumber(168, 230))
		for k = -1, 1 do
			local cloud = egg(CFrame.new(x + k * 12, -14 + random:NextNumber(-3, 3), z), Vector3.new(26, 11, 18), WHITE, M.SmoothPlastic)
			cloud.CastShadow = false
			cloud.Transparency = 0.1
		end
	end
	for i = 0, 9 do
		lamp(polar(i * 36 + 9, 97.5))
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built = false
local function refresh()
	local here = Level.id == "garden"
	garden.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(buildAll)
	end
end

-- Старый квадратный пол на этой карте не виден.
local function hide(child: Instance)
	if Level.id == "garden" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end

-- Мельница крутится, пчёлы кружат.
game:GetService("RunService").RenderStepped:Connect(function()
	if not garden.Parent then
		return
	end
	local t = os.clock()
	for _, s in sails do
		s.part.CFrame = hub * CFrame.Angles(0, 0, t * 0.8) * s.rest
	end
	for _, b in bees do
		local a = t * 1.5 + b.phase
		b.part.CFrame = CFrame.new(b.center + Vector3.new(math.cos(a) * 3.6, math.sin(a * 2.3), math.sin(a) * 3.6)) * CFrame.Angles(0, -a, 0)
	end
end)
