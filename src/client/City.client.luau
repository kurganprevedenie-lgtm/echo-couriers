-- Городок «Док 7»: ставит модели зданий на место складов, кладёт улицы, площадки старта и площадку доставки.
-- Файл графики (klarik9107). Только внешний вид: стены и столкновения остаются в Level.luau.
-- Если размер склада в уровне изменится, на его месте останется простая коробка.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local meshes = Shared:WaitForChild("CityMesh")
local Level = require(Shared:WaitForChild("Level"))
-- Мир появляется только после меню, ждать можно сколько угодно.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)

-- При загрузке в Roblox модели развернулись задом наперёд.
local TURN = CFrame.Angles(0, math.pi, 0)
local TILE = 12 -- сторона одной плитки дороги
local ROAD_Y = -0.05 -- дорога чуть утоплена в пол, чтобы колёса не проваливались
-- Середины улиц. Плитки лежат в точках ..., -18, -6, 6, 18, ..., поэтому числа только такие.
local STREETS_X = { -78, -18, 18, 78 } -- улицы вдоль дока
local STREETS_Z = { -66, -18, 18, 66 } -- улицы поперёк

local LOOKS = {
	Windows_Neon = { Color = Color3.fromRGB(225, 125, 50), Material = Enum.Material.Neon, Transparency = 0 },
	Light_Neon = { Color = Color3.fromRGB(225, 125, 50), Material = Enum.Material.Neon, Transparency = 0 },
	Ring_Neon = { Color = Color3.fromRGB(0, 190, 60), Material = Enum.Material.Neon, Transparency = 0 },
	Icon_Neon = { Color = Color3.fromRGB(0, 190, 60), Material = Enum.Material.Neon, Transparency = 0 },
	Core_Neon = { Color = Color3.fromRGB(40, 140, 210), Material = Enum.Material.Neon, Transparency = 0 },
	Glass = { Color = Color3.fromRGB(120, 200, 200), Material = Enum.Material.Glass, Transparency = 0.7 },
}

local city = Instance.new("Folder")
city.Name = "City"
city.Parent = workspace
-- Площадка доставки есть на любой карте, поэтому лежит отдельно от города.
local padFolder = Instance.new("Folder")
padFolder.Name = "GoalPad"
padFolder.Parent = workspace

-- place: точка на полу и поворот. Возвращает детали и их места относительно place.
local function put(name: string, place: CFrame, folder: Instance?): { [BasePart]: CFrame }
	local parts = {}
	for _, mesh in meshes:WaitForChild(name):GetChildren() do
		local p = mesh:Clone()
		local look = LOOKS[p.Name]
		if look then
			p.Color = look.Color
			p.Material = look.Material
			p.Transparency = look.Transparency
		end
		parts[p] = TURN * p.CFrame
		p.CFrame = place * parts[p]
		p.Parent = folder or city
	end
	return parts
end

-- Какое здание стоит на месте этой стены. nil, если модели такого размера нет.
local function buildingFor(wall: BasePart): string?
	local size, position = wall.Size, wall.Position
	if size.X == 42 and size.Z == 30 then
		if position.Z < 0 then
			return if position.X < 0 then "HousesA" else "HousesB"
		end
		return if position.X < 0 then "Market" else "Greenhouse"
	elseif size.X == 16 and size.Z == 16 then
		return "ControlCenter"
	end
	return nil
end

local function dress(wall: Instance)
	if Level.id ~= "dock" or wall.Parent ~= world or wall.Name ~= "Wall" or not wall:IsA("BasePart") or wall.Transparency == 1 then
		return
	end
	local name = buildingFor(wall)
	if name then
		wall.Transparency = 1
		wall.CastShadow = false
		put(name, CFrame.new(wall.Position.X, 0, wall.Position.Z))
	end
end

-- Стороны плитки по порядку поворота против часовой стрелки: -Z, -X, +Z, +X.
local SIDES = { Vector2.new(0, -1), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(1, 0) }
-- С каких сторон у модели есть выезд, пока она не повёрнута.
local PIECES = {
	RoadStraight = { true, false, true, false },
	RoadCorner = { true, false, false, true },
	RoadT = { true, true, false, true },
	RoadCross = { true, true, true, true },
	RoadEnd = { true, false, false, false },
}

-- Подбирает деталь и число поворотов на 90°, чтобы выезды смотрели на соседние плитки.
local function pieceFor(open: { boolean }): (string?, number)
	for name, exits in PIECES do
		for turn = 0, 3 do
			local fits = true
			for side = 1, 4 do
				if exits[side] ~= open[(side - 1 + turn) % 4 + 1] then
					fits = false
					break
				end
			end
			if fits then
				return name, turn
			end
		end
	end
	return nil, 0
end

local function layRoads()
	local tiles: { [string]: Vector2 } = {}
	local function key(x: number, z: number): string
		return `{x} {z}`
	end
	for _, x in STREETS_X do
		for z = STREETS_Z[1], STREETS_Z[#STREETS_Z], TILE do
			tiles[key(x, z)] = Vector2.new(x, z)
		end
	end
	for _, z in STREETS_Z do
		for x = STREETS_X[1], STREETS_X[#STREETS_X], TILE do
			tiles[key(x, z)] = Vector2.new(x, z)
		end
	end
	for _, tile in tiles do
		local open = {}
		for i, side in SIDES do
			open[i] = tiles[key(tile.X + side.X * TILE, tile.Y + side.Y * TILE)] ~= nil
		end
		local name, turn = pieceFor(open)
		if name then
			put(name, CFrame.new(tile.X, ROAD_Y, tile.Y) * CFrame.Angles(0, turn * math.pi / 2, 0))
		end
	end
end

-- Плитка под каждым местом старта. По сетке улиц, чтобы не лечь на дорогу.
local function layStarts()
	local function snap(v: number): number
		return if v == 0 then 0 else math.floor(v / TILE) * TILE + TILE / 2
	end
	for _, route in Level.routes do
		put("Plaza", CFrame.new(snap(route.sx), ROAD_Y, snap(route.sz)))
	end
end

-- Вместо зелёного квадрата. Main.client.luau двигает деталь Goal, площадка ездит за ней.
local function dressGoal(goal: BasePart)
	goal.Transparency = 1
	local function ground(): CFrame
		return CFrame.new(goal.Position.X, 0, goal.Position.Z)
	end
	local parts = put("Pad", ground(), padFolder)
	for p in parts do
		if p.Name == "Icon_Neon" then
			p.Transparency = 1 -- вместо стрелки свет и посылка из Checkpoint.luau
		end
	end
	goal:GetPropertyChangedSignal("Position"):Connect(function()
		local place = ground()
		for p, offset in parts do
			p.CFrame = place * offset
		end
	end)
end

-- «Садовый квартал» рисует Garden.client.luau, от «Дока 7» там только площадка доставки.
local function rebuild()
	city:ClearAllChildren()
	if Level.id == "dock" then
		layRoads()
		layStarts()
	end
end
rebuild()
-- Карту могут сменить после смены: Main.client.luau меняет атрибут и ставит новые стены.
world:GetAttributeChangedSignal("Level"):Connect(rebuild)
world.ChildAdded:Connect(dress)
for _, child in world:GetChildren() do
	dress(child)
end
dressGoal(world:WaitForChild("Goal"))
