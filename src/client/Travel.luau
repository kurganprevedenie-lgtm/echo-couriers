-- Переезд между уровнями: все персонажи пройденной карты садятся в транспорт этой карты и едут на следующую.
-- «Док 7»: космолёт, «Москва»: вагон метро, «Садовый квартал»: воздушные шары, «Abyss 8»: батискаф, «Деревня»: трактор с прицепом. У новых карт свой транспорт, список в vehicles.
-- Три части: посадка на старой карте, дорога, прибытие на новую. Места сцен и модели берём у Cutscene.
local setText = require(script.Parent:WaitForChild("SetText"))
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Riders = require(Shared:WaitForChild("Riders"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets"))

local TravelExtras = require(script.Parent:WaitForChild("TravelExtras"))
local TravelPlan = require(Shared:WaitForChild("TravelPlan"))
local Dances = require(script.Parent:WaitForChild("Dances"))

local Travel = {}

local LEAVE, ROAD, ARRIVE, FINISH = 3.4, 4.5, 8.4, 12.2 -- секунды: поехали, дорога, прибытие, конец
local BUMP = 6.6 -- когда на дороге встречается сонная помеха и транспорт её перепрыгивает
Travel.time = FINISH
Travel.switchAt = ARRIVE -- в этот момент экран тёмный, и Main строит новую карту

local M = Enum.Material
local rgb = Color3.fromRGB
local move, turn = CFrame.new, CFrame.Angles
local HERE, WAY, THERE = Vector3.new(0, 0, 1500), Vector3.new(0, 0, 2300), Vector3.new(0, 0, 3100)
local BACK = Vector3.new(0, 0, 11) -- декорации карты стоят за транспортом
local PARK = move(0, 0, 3) -- место транспорта

local function ramp(t: number, a: number, b: number): number
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end

local stage = Instance.new("Folder")
stage.Name = "TravelStage"

type Piece = { part: BasePart, rest: CFrame, spin: ((t: number) -> CFrame)? }
type Vehicle = { pieces: { Piece }, deck: number, far: number, leave: (k: number) -> CFrame, arrive: (k: number) -> CFrame, start: string, ride: string }

local function newPart(parent: Instance, size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

local function kitFor(pieces: { Piece }, parent: Instance)
	local kit = {}
	local function add(place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, spin): Part
		local p = newPart(parent, size, color, material or M.SmoothPlastic)
		table.insert(pieces, { part = p, rest = place, spin = spin })
		return p
	end
	kit.box = add
	function kit.egg(place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, spin)
		local p = add(place, size, color, material, spin)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	-- Цилиндр вдоль оси X
	function kit.tube(place: CFrame, length: number, d: number, color: Color3, material: Enum.Material?, spin)
		local p = add(place, Vector3.new(length, d, d), color, material, spin)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	return kit
end

local V = Vector3.new
local FACE, UP = turn(0, math.pi / 2, 0), turn(0, 0, math.pi / 2)
local WHITE, INK, GOLD, LAMP = rgb(240, 242, 248), rgb(34, 40, 60), rgb(236, 176, 76), rgb(255, 224, 150)
local vehicles: { [string]: (k: any) -> any } = {}

local function flicker(t: number): CFrame
	return move(math.sin(t * 40) * 0.5, 0, 0)
end

-- Космолёт: оранжевый нос, стеклянная кабина на всех, пламя
function vehicles.dock(k)
	local orange, steel = rgb(255, 122, 40), rgb(120, 140, 176)
	k.egg(move(0, 2, 0), V(23, 5.4, 8), WHITE)
	k.egg(move(9, 2, 0), V(7, 4, 6), orange)
	k.box(move(0, 3.3, 0), V(15, 0.4, 5.4), steel, M.DiamondPlate)
	k.tube(move(0, 2.1, 0), 13, 5.5, steel, M.Metal)
	for i = -2, 2 do
		k.tube(move(i * 2.6, 1.9, -3.2) * FACE, 1.6, 1.3, orange)
		k.tube(move(i * 2.6, 1.9, -3.4) * FACE, 1.6, 0.9, rgb(90, 220, 255), M.Neon)
	end
	for _, s in { -1, 1 } do
		k.box(move(-8, 2 + s * 2.4, 0) * turn(0, 0, s * -0.6), V(5, 0.5, 2), orange)
		k.tube(move(-11, 2, s * 1.7), 2.6, 2, steel, M.Metal)
		k.egg(move(-13.6, 2, s * 1.7), V(5, 1.6, 1.6), rgb(255, 160, 50), M.Neon, flicker)
		k.egg(move(-12.9, 2, s * 1.7), V(3, 0.9, 0.9), rgb(255, 240, 190), M.Neon, flicker)
		k.box(move(-2.6 * s, 0.1, 0), V(0.5, 1.6, 4), steel, M.Metal)
	end
	local dome = k.egg(move(0, 3.6, 0), V(18, 11, 7.4), rgb(170, 225, 255), M.Glass)
	dome.Transparency, dome.CastShadow = 0.86, false
	return { deck = 3.5, far = 20, start = "rocketShip", ride = "spaceHum",
		leave = function(a) return move(46 * a * a, 24 * a * a, 0) * turn(0, 0, 0.5 * a) end,
		arrive = function(a) return move(-46 * (1 - a), 22 * (1 - a), 0) * turn(0, 0, -0.35 * (1 - a)) end }
end

-- Вагон метро с большими окнами
function vehicles.moscow(k)
	local blue, light = rgb(44, 104, 190), rgb(214, 226, 240)
	k.box(move(0, 0.9, 0), V(21, 0.7, 6), INK, M.Metal)
	k.box(move(0, 1.7, -2.9), V(21, 1.5, 0.3), blue)
	k.box(move(0, 2.55, -2.95), V(21, 0.25, 0.34), WHITE)
	k.box(move(0, 4.6, 2.8), V(21, 7, 0.3), light)
	k.box(move(0, 8.2, 0), V(21.4, 0.7, 6.2), blue)
	k.egg(move(0, 8.5, 0), V(20, 1.6, 5.6), light)
	k.box(move(0, 7.7, -0.4), V(18, 0.14, 0.8), LAMP, M.Neon)
	for _, x in { -10.3, -3.5, 3.5, 10.3 } do
		k.box(move(x, 5, -2.9), V(0.5, 6.4, 0.3), blue)
	end
	for _, x in { -7, 0, 7 } do
		k.box(move(x, 5.6, 2.6), V(5, 2.8, 0.2), rgb(120, 160, 200), M.Glass)
		k.tube(move(x, 7, -1) , 5, 0.18, GOLD, M.Metal)
	end
	k.box(move(10.5, 4.5, 0), V(0.4, 7, 5.6), blue)
	k.box(move(10.75, 5.4, 0), V(0.2, 2.4, 4.4), rgb(140, 190, 230), M.Glass)
	for _, s in { -1, 1 } do
		k.tube(move(10.8, 2, s * 1.9), 0.3, 0.9, LAMP, M.Neon)
		for _, x in { -7.4, -5.2, 5.2, 7.4 } do
			k.tube(move(x, 0.1, s * 2.5) * FACE, 0.5, 1.5, rgb(90, 96, 112), M.Metal)
		end
	end
	return { deck = 1.25, far = 18.5, start = "subwayDoor", ride = "subway",
		leave = function(a) return move(64 * a * a, 0, 0) end,
		arrive = function(a) return move(-64 * (1 - a), 0, 0) end }
end

-- Плетёная корзина на трёх полосатых шарах
function vehicles.garden(k)
	local wicker, rim = rgb(196, 148, 92), rgb(140, 92, 58)
	k.box(move(0, 0.4, 0), V(15, 0.6, 5.6), rim, M.WoodPlanks)
	for i, y in { 0.9, 1.35, 1.8 } do
		for _, s in { -1, 1 } do
			k.box(move(0, y, s * 2.8), V(15.2 + (i % 2) * 0.2, 0.42, 0.5), if i % 2 == 0 then rim else wicker, M.Wood)
			k.box(move(s * 7.5, y, 0), V(0.5, 0.42, 5.6), if i % 2 == 0 then rim else wicker, M.Wood)
		end
	end
	for i = 0, 14 do
		k.egg(move(-7 + i, 2.1 + math.sin(i * 1.3) * 0.12, -2.95), V(0.6, 0.6, 0.5), ({ rgb(255, 130, 176), rgb(255, 214, 90), WHITE })[i % 3 + 1])
	end
	for i, x in { -7, 0, 7 } do
		local d = if i == 2 then 10 else 8
		local y = if i == 2 then 15 else 12.6
		local color = ({ rgb(236, 92, 84), rgb(255, 190, 70), rgb(120, 180, 90) })[i]
		k.egg(move(x, y, 0.5), V(d, d * 1.12, d), color)
		for s = 0, 2 do
			k.egg(move(x, y, 0.5) * turn(0, s * math.pi / 3 + 0.4, 0), V(d * 0.34, d * 1.135, d * 1.015), WHITE)
		end
		k.box(move(x, y - d * 0.62, 0.5), V(1.4, 0.8, 1.4), rim, M.Wood)
		k.egg(move(x, y - d * 0.62 + 0.7, 0.5), V(0.7, 1.4, 0.7), rgb(255, 180, 70), M.Neon, function(t) return move(0, math.sin(t * 20) * 0.15, 0) end)
		for _, s in { -1, 1 } do
			for _, z in { -2.6, 2.6 } do
				local a, b = V(math.clamp(x + s * 3.2, -7.4, 7.4), 2, z), V(x + s * 0.6, y - d * 0.62, 0.5)
				k.tube(CFrame.lookAt((a + b) / 2, b) * FACE, (b - a).Magnitude, 0.12, rim)
			end
		end
	end
	return { deck = 0.7, far = 26, start = "burner", ride = "wind",
		leave = function(a) return move(10 * a, 36 * a * a, 0) * turn(0, 0, math.sin(a * 5) * 0.05) end,
		arrive = function(a) return move(-12 * (1 - a), 32 * (1 - a), 0) * turn(0, 0, math.sin(a * 6) * 0.05 * (1 - a)) end }
end

-- Жёлтый батискаф с перископом и винтом
function vehicles.abyss(k)
	local yellow, copper = rgb(246, 196, 62), rgb(196, 116, 70)
	k.egg(move(0, 2, 0), V(22, 6, 8), yellow)
	k.box(move(0, 3.3, 0), V(15, 0.4, 5.4), copper, M.DiamondPlate)
	k.tube(move(0, 2.1, 0), 12, 5.9, yellow)
	for _, x in { -5.8, 5.8 } do
		k.tube(move(x, 2.1, 0), 0.5, 6.2, copper, M.Metal)
	end
	for i = -1, 1 do
		k.tube(move(i * 3.4, 1.9, -3.3) * FACE, 1.6, 2, copper, M.Metal)
		k.tube(move(i * 3.4, 1.9, -3.5) * FACE, 1.6, 1.5, rgb(120, 236, 232), M.Neon)
	end
	k.tube(move(10.8, 2, 0), 1.4, 2, copper, M.Metal)
	k.tube(move(11.5, 2, 0), 0.4, 1.6, LAMP, M.Neon)
	k.tube(move(-11.4, 2, 0), 2, 0.8, copper, M.Metal)
	for i = 0, 2 do
		k.box(move(-12.3, 2, 0) * turn(i * math.pi * 2 / 3, 0, 0) * move(0, 1.3, 0), V(0.3, 2.4, 0.9), GOLD, M.Metal)
	end
	k.box(move(-8, 4.6, 0) * turn(0, 0, 0.3), V(3, 2.6, 0.5), copper)
	k.tube(move(-6.9, 7.2, 0) * UP, 5, 0.5, copper, M.Metal)
	k.tube(move(-6.4, 9.6, 0), 1.6, 0.7, copper, M.Metal)
	local dome = k.egg(move(0.6, 3.6, 0), V(17, 11, 7.4), rgb(160, 240, 236), M.Glass)
	dome.Transparency, dome.CastShadow = 0.86, false
	return { deck = 3.5, far = 20, start = "thruster", ride = "underwater",
		leave = function(a) return move(26 * a, 32 * a * a, 0) * turn(0, 0, 0.35 * a) end,
		arrive = function(a) return move(-46 * (1 - a), 14 * (1 - a), 0) * turn(0, 0, -0.2 * (1 - a)) end }
end

-- Трактор тянет деревянный прицеп с сеном
function vehicles.village(k)
	local red, wood, plank = rgb(206, 66, 50), rgb(150, 98, 58), rgb(190, 136, 80)
	local function wheel(x: number, d: number)
		for _, s in { -1, 1 } do
			k.tube(move(x, d / 2 - 0.7, s * 3) * FACE, 0.9, d, INK, M.Rubber)
			k.tube(move(x, d / 2 - 0.7, s * 3.1) * FACE, 0.9, d * 0.5, GOLD, M.Metal)
		end
	end
	k.box(move(-1, 1.4, 0), V(15.4, 0.5, 5.8), wood, M.WoodPlanks)
	for _, s in { -1, 1 } do
		k.box(move(-1, 2.1, s * 2.95), V(15.6, 0.5, 0.3), plank, M.Wood)
		k.box(move(-1 + s * 7.7, 2.1, 0), V(0.3, 0.9, 5.8), plank, M.Wood)
		k.egg(move(-1 + s * 6.4, 2, 2), V(2.6, 1.6, 1.6), rgb(226, 188, 88), M.Grass)
	end
	wheel(-6, 2.4)
	wheel(3.6, 2.4)
	k.box(move(7.6, 1.2, 0), V(2.4, 0.3, 0.3), INK, M.Metal)
	k.box(move(12.6, 2.9, 0), V(5.4, 2, 2.6), red)
	k.box(move(9.6, 2.4, 0), V(2.6, 1.4, 3.6), red)
	k.box(move(9.4, 6.6, 0), V(3.4, 0.35, 4), red)
	for _, s in { -1, 1 } do
		for _, x in { 8.1, 10.8 } do
			k.box(move(x, 4.8, s * 1.7), V(0.25, 3.6, 0.25), INK, M.Metal)
		end
		k.tube(move(15.4, 3.1, s * 0.8), 0.3, 0.7, LAMP, M.Neon)
	end
	k.tube(move(13.6, 5, 0) * UP, 2.6, 0.45, INK, M.Metal)
	wheel(9.2, 4.6)
	wheel(14, 2.8)
	return { deck = 1.7, far = 22, start = "horn", ride = "wind",
		leave = function(a) return move(58 * a * a, 0, 0) end,
		arrive = function(a) return move(-58 * (1 - a), 0, 0) end }
end

-- Сковорода с ручкой, летит на струйках пара
function vehicles.kitchen(k)
	local iron, rim = rgb(52, 54, 66), rgb(110, 114, 132)
	k.tube(move(0, 2, 0) * UP, 1.6, 17, iron, M.Metal)
	k.tube(move(0, 2.9, 0) * UP, 0.4, 17.6, rim, M.Metal)
	k.box(move(-12.5, 2.4, 0), V(9, 0.8, 1.8), rgb(150, 92, 52), M.Wood)
	for _, x in { -5, 0, 5 } do
		k.egg(move(x, 0.3, 0), V(2.4, 1.2, 2.4), rgb(235, 240, 250), M.Neon, function(t) return move(0, math.sin(t * 14 + x) * 0.25, 0) end)
	end
	return { deck = 3.1, far = 22, start = "thruster", ride = "wind",
		leave = function(a) return move(24 * a, 30 * a * a, 0) * turn(0, 0, 0.25 * a) end,
		arrive = function(a) return move(-40 * (1 - a), 18 * (1 - a), 0) * turn(0, 0, -0.2 * (1 - a)) end }
end

-- Игрушечный паровоз тянет открытую платформу, а рельсы кладутся сами
function vehicles.attic(k)
	local red, teal, brass, wood = rgb(196, 74, 66), rgb(64, 140, 136), rgb(222, 172, 92), rgb(160, 108, 80)
	k.box(move(-3, 1.1, 0), V(17, 0.7, 6), wood, M.WoodPlanks)
	for _, s in { -1, 1 } do
		k.box(move(-3, 1.9, s * 2.95), V(17.2, 0.5, 0.3), red)
		for _, x in { -9, -5, -1, 3 } do
			k.tube(move(x, 0.3, s * 2.7) * FACE, 0.5, 1.9, teal)
			k.tube(move(x, 0.3, s * 2.85) * FACE, 0.5, 0.8, brass, M.Metal)
		end
		for _, x in { 8.4, 11.6, 14.4 } do
			k.tube(move(x, if x < 9 then 0.7 else 0.4, s * 2) * FACE, 0.5, if x < 9 then 2.8 else 2.1, red)
		end
		k.box(move(-3, -0.85, s * 2.4), V(70, 0.25, 0.4), rgb(150, 156, 172), M.Metal)
	end
	k.box(move(6.3, 1, 0), V(2, 0.3, 0.5), INK, M.Metal)
	k.box(move(8.6, 3.4, 0), V(3.4, 4.4, 4), teal)
	k.box(move(8.6, 5.8, 0), V(4.4, 0.5, 5), red)
	k.box(move(8.6, 4.2, -2), V(1.8, 1.6, 0.2), LAMP, M.Neon)
	k.tube(move(12.8, 2.5, 0), 5.6, 3, teal)
	for _, x in { 11.4, 14 } do k.tube(move(x, 2.5, 0), 0.4, 3.2, brass, M.Metal) end
	k.tube(move(15.8, 2.5, 0), 0.5, 1.6, LAMP, M.Neon)
	k.tube(move(14, 4.8, 0) * UP, 2.2, 0.9, INK)
	k.tube(move(14, 6, 0) * UP, 0.6, 1.5, brass, M.Metal)
	for i = 1, 3 do -- клубы пара
		k.egg(move(14.4 - i * 1.6, 6 + i * 1.3, 0), V(1, 0.9, 1) * (0.9 + i * 0.5), WHITE, M.SmoothPlastic, function(t) return move(math.sin(t * 3 + i) * 0.3, math.sin(t * 5 + i * 2) * 0.35, 0) end)
	end
	k.tube(move(5.9, 3, 0), 0.8, 0.5, brass, M.Metal) -- заводной ключ
	return { deck = 1.5, far = 22, start = "horn", ride = "wind",
		leave = function(a) return move(60 * a * a, 0, 0) end,
		arrive = function(a) return move(-60 * (1 - a), 0, 0) end }
end
-- Маленький ледокол: красный борт, жёлтая труба, перед носом крошится лёд
function vehicles.iceport(k)
	local red, white, yellow = rgb(214, 78, 72), rgb(246, 249, 255), rgb(255, 200, 84)
	k.egg(move(0, 0.6, 0), V(27, 5.4, 9), red)
	k.box(move(-2, 1.7, 0), V(21, 1.4, 7.6), red)
	k.box(move(-2, 2.5, 0), V(21.6, 0.5, 8), white)
	k.egg(move(10, 2.4, 0), V(8, 0.9, 7), white)
	k.box(move(-10.5, 5, 0), V(5, 4.6, 6), white)
	k.box(move(-10.5, 5.8, 0), V(5.2, 1.5, 6.2), rgb(120, 220, 250), M.Neon)
	k.box(move(-10.5, 7.6, 0), V(6, 0.6, 7), yellow)
	k.tube(move(-11, 9.4, 0) * UP, 3.4, 2, red)
	k.tube(move(-11, 11.2, 0) * UP, 0.7, 2.3, INK)
	for i = 1, 3 do
		k.egg(move(-11.5 - i * 1.4, 11.6 + i * 1.2, 0), V(1, 0.9, 1) * (0.8 + i * 0.5), WHITE, M.SmoothPlastic, function(t) return move(math.sin(t * 3 + i) * 0.3, math.sin(t * 5 + i * 2) * 0.35, 0) end)
	end
	for i = -1, 2 do
		k.tube(move(i * 4, 1, -4.1) * FACE, 0.6, 1.5, yellow)
		k.tube(move(i * 4, 1, -4.2) * FACE, 0.6, 1, rgb(120, 220, 250), M.Neon)
	end
	for _, s in { -1, 1 } do -- пена и льдинки у носа
		k.egg(move(12.6, -0.6, s * 2.6), V(5, 1.4, 3), WHITE, M.SmoothPlastic, function(t) return move(0, math.sin(t * 12 + s) * 0.25, 0) end)
		k.egg(move(-6, -1, s * 4.4), V(16, 0.7, 2), rgb(210, 236, 250), M.SmoothPlastic, function(t) return move(math.sin(t * 6 + s) * 0.4, 0, 0) end)
	end
	return { deck = 2.7, far = 22, start = "shipHorn", ride = "wind",
		leave = function(a) return move(52 * a * a, math.sin(a * 9) * 0.4, 0) * turn(0, 0, math.sin(a * 9) * 0.04) end,
		arrive = function(a) return move(-52 * (1 - a), math.sin(a * 9) * 0.4 * (1 - a), 0) end }
end
-- Каменный плот на лаве: два паруса из листьев, под днищем всё булькает
function vehicles.volcano(k)
	local basalt, lava, leaf, bamboo = rgb(84, 72, 86), rgb(255, 112, 40), rgb(80, 162, 88), rgb(214, 176, 96)
	k.egg(move(0, 0.2, 0), V(29, 1.4, 11), lava, M.Neon, function(t) return move(0, math.sin(t * 6) * 0.15, 0) end)
	for i = -4, 4 do
		k.tube(move(i * 2.5, 1.3, 0) * FACE, 7.4, 2.4, if i % 2 == 0 then bamboo else rgb(196, 156, 82))
	end
	for _, s in { -1, 1 } do
		k.box(move(0, 2.5, s * 2.7), V(23, 0.35, 0.5), rgb(156, 106, 70), M.Wood)
		k.tube(move(s * 11, 5.4, 1.6) * UP, 9, 0.7, rgb(156, 106, 70), M.Wood)
		for i = -2, 2 do
			k.egg(move(s * 11 - 1.6, 7 + i * 1.25, 1.5) * turn(0, 0, i * 0.2), V(5.2 - math.abs(i) * 0.7, 1.4, 0.5), if i % 2 == 0 then leaf else rgb(108, 188, 104))
		end
		k.egg(move(s * 11, 10.6, 1.6), V(1.3, 1.9, 1.3), rgb(255, 190, 70), M.Neon, flicker)
		k.egg(move(s * 13, 1, s * 1.4), V(4, 2.4, 4), basalt)
	end
	for i = -2, 2 do -- брызги лавы
		k.egg(move(i * 5, -0.2, -5), V(1, 1, 1) * (1 + i % 2 * 0.5), rgb(255, 176, 66), M.Neon, function(t) return move(0, math.max(math.sin(t * 5 + i * 2), 0) * 1.4, 0) end)
	end
	return { deck = 2.6, far = 22, start = "burner", ride = "wind",
		leave = function(a) return move(56 * a * a, math.sin(a * 8) * 0.4, 0) * turn(0, 0, math.sin(a * 8) * 0.05) end,
		arrive = function(a) return move(-56 * (1 - a), math.sin(a * 8) * 0.4 * (1 - a), 0) end }
end
-- Самолёт-пеликан: пассажиры сидят на спине под стеклом, крылья машут, из клюва торчат чемоданы
function vehicles.airport(k)
	local body, wing, beak = rgb(248, 246, 240), rgb(84, 156, 232), rgb(255, 170, 70)
	k.egg(move(0, 1.4, 0), V(27, 6, 9), body)
	k.egg(move(0, 0.4, 0), V(23, 4.6, 8.4), rgb(226, 234, 246))
	k.box(move(-1, 3.4, 0), V(18, 0.4, 5.4), rgb(170, 184, 208), M.DiamondPlate)
	k.egg(move(13, 4.6, 0), V(6, 6, 5.6), body)
	k.egg(move(18.4, 3.9, 0), V(8, 1.3, 3), beak)
	k.egg(move(17.6, 2.5, 0), V(7, 3.2, 3.2), rgb(255, 146, 60))
	k.box(move(17.6, 4.9, -0.4) * turn(0, 0.2, 0.3), V(2.4, 1.6, 1), rgb(232, 88, 80))
	k.box(move(19.6, 4.7, 0.3) * turn(0, 0.2, -0.3), V(2, 1.3, 0.9), rgb(110, 206, 178))
	k.egg(move(13.8, 5.6, -2.4), V(1.6, 2, 0.8), WHITE)
	k.egg(move(14.1, 5.5, -2.8), V(0.9, 1.3, 0.5), INK)
	k.egg(move(12.4, 7.6, 0), V(5, 1.4, 4.6), wing)
	k.tube(move(9.6, 2.6, 0), 1.2, 7, rgb(232, 88, 80))
	k.box(move(-12.4, 4.4, 0) * turn(0, 0, 0.5), V(3, 5.4, 0.6), wing)
	for i = -2, 2 do
		k.tube(move(i * 3.4 - 1, 1.4, -4.3) * FACE, 0.5, 1.6, WHITE)
		k.tube(move(i * 3.4 - 1, 1.4, -4.5) * FACE, 0.4, 1.1, LAMP, M.Neon)
	end
	for _, s in { -1, 1 } do
		k.egg(move(-1, 1, s * 6), V(7, 0.8, if s < 0 then 6 else 12), wing, nil, function(t) return turn(s * math.sin(t * 5) * 0.12, 0, 0) end)
		k.tube(move(3, 0.4, s * 7), 3.4, 2, beak)
		k.box(move(5, 0.4, s * 7), V(0.3, 4.6, 0.7), INK, nil, function(t) return turn(t * 22, 0, 0) end)
	end
	local dome = k.egg(move(-1, 3.6, 0), V(20, 11, 7), rgb(190, 232, 255), M.Glass)
	dome.Transparency, dome.CastShadow = 0.88, false
	return { deck = 3.6, far = 22, start = "thruster", ride = "wind",
		leave = function(a) return move(50 * a * a, 20 * a * a, 0) * turn(0, 0, 0.35 * a) end,
		arrive = function(a) return move(-50 * (1 - a), 18 * (1 - a), 0) * turn(0, 0, -0.25 * (1 - a)) end }
end
-- Поезд американских горок: три вагончика, впереди смеётся Луна, за последним хвост из звёзд
function vehicles.lunapark(k)
	local red, violet, moon, mint = rgb(240, 92, 110), rgb(120, 88, 200), rgb(255, 238, 180), rgb(110, 224, 196)
	for i, c in { violet, mint, red } do
		local x = (i - 2) * 9
		k.box(move(x, 1.5, 0), V(8.2, 2.4, 6.4), c)
		k.box(move(x, 2.85, 0), V(8.6, 0.4, 6.8), GOLD)
		k.box(move(x, 1.5, -3.3), V(6, 0.7, 0.2), WHITE)
		for j = -1, 1 do k.egg(move(x + j * 2.6, 2.1, -3.5), V(0.7, 0.7, 0.4), LAMP, M.Neon) end
		for _, s in { -1, 1 } do
			for _, o in { -2.6, 2.6 } do k.tube(move(x + o, 0.2, s * 2.8) * FACE, 0.6, 1.8, INK) end
		end
		if i < 3 then k.box(move(x + 4.5, 1, 0), V(1.2, 0.5, 0.8), INK) end
	end
	k.egg(move(15, 3.6, 0), V(6, 6.4, 5.6), moon)
	for _, s in { -1, 1 } do
		k.egg(move(15.6 + s * 1.2, 4.6, -2.3), V(1.6, 2.2, 1), WHITE)
		k.egg(move(15.8 + s * 1.2, 4.5, -2.8), V(0.9, 1.4, 0.6), INK)
	end
	k.egg(move(15.8, 2.5, -2.6), V(2.4, 0.7, 0.6), red)
	k.egg(move(14.6, 7, 0), V(3.4, 1.6, 3.4), red)
	k.egg(move(14.6, 8, 0), V(1, 1, 1), WHITE)
	for i = 0, 4 do
		k.egg(move(-14.6 - i * 1.7, 1.6 + math.sin(i) * 0.8, 0), V(1, 1, 1) * (1.6 - i * 0.22), if i % 2 == 0 then GOLD else rgb(255, 146, 196), M.Neon, function(t) return move(0, math.sin(t * 6 + i) * 0.5, 0) end)
	end
	for i = -6, 6 do -- кусок рельсов с огоньками
		k.box(move(i * 2.6, -0.9, 0), V(0.7, 0.3, 7.4), rgb(170, 160, 210))
	end
	for _, s in { -1, 1 } do k.box(move(0, -0.65, s * 2.8), V(34, 0.3, 0.4), WHITE) end
	return { deck = 3, far = 22, start = "ratchet", ride = "wind",
		leave = function(a) return move(52 * a * a, 12 * a * a + math.sin(a * 7) * 1.4 * a, 0) * turn(0, 0, math.sin(a * 7 + 1) * 0.2 * a) end,
		arrive = function(a) return move(-52 * (1 - a), 13 * (1 - a) ^ 2 + math.sin(a * 7) * 1.2 * (1 - a), 0) * turn(0, 0, -0.24 * (1 - a)) end }
end

-- Дорога: цвет вначале и в конце, что пролетает мимо
type Fly = { part: BasePart, at: Vector3, speed: number, rise: number }
local ROADS: { [string]: { any } } = {
	dock = { rgb(14, 18, 52), rgb(64, 60, 120), "stars" },
	moscow = { rgb(44, 42, 58), rgb(120, 180, 150), "tunnel" },
	garden = { rgb(126, 198, 240), rgb(36, 112, 156), "clouds" },
	abyss = { rgb(18, 86, 118), rgb(16, 20, 56), "bubbles" },
	village = { rgb(140, 200, 236), rgb(250, 196, 130), "fields" },
	kitchen = { rgb(48, 30, 54), rgb(190, 128, 82), "stars" },
	attic = { rgb(36, 32, 70), rgb(132, 92, 122), "stars" },
	iceport = { rgb(236, 170, 196), rgb(40, 50, 116), "sea" },
	volcano = { rgb(255, 160, 110), rgb(36, 26, 66), "lava" },
	airport = { rgb(140, 206, 250), rgb(255, 190, 150), "clouds" },
	lunapark = { rgb(98, 62, 160), rgb(26, 30, 72), "stars" },
}
local MineTravel = require(script.Parent:WaitForChild("MineTravel"))
vehicles.mine, ROADS.mine = MineTravel.vehicle, MineTravel.road
local AulTravel = require(script.Parent:WaitForChild("AulTravel"))
vehicles.aul, ROADS.aul = AulTravel.vehicle, AulTravel.road
local function buildRoad(kind: string, parent: Instance): { Fly }
	local list: { Fly } = {}
	local random = Random.new()
	local function fly(size: Vector3, at: Vector3, color: Color3, material: Enum.Material, speed: number, rise: number, round: boolean)
		local p = newPart(parent, size, color, material)
		p.CastShadow = false
		if round then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
		table.insert(list, { part = p, at = at, speed = speed, rise = rise })
		return p
	end
	if kind == "tunnel" then
		local floor = newPart(parent, V(300, 1, 60), rgb(66, 62, 78), M.Concrete)
		floor.Position = WAY + V(0, -1.2, 10)
		for i = 0, 11 do
			fly(V(1.2, 34, 1.2), V(i * 12, 15, 16), rgb(84, 78, 98), M.Concrete, 55, 0, false)
			fly(V(4, 0.7, 0.5), V(i * 12 + 6, 11, 15.6), LAMP, M.Neon, 55, 0, false)
			fly(V(1, 0.3, 12), V(i * 12 + 3, -0.6, 0), rgb(116, 84, 66), M.Wood, 55, 0, false)
		end
		return list
	end
	if kind == "fields" then
		local floor = newPart(parent, V(300, 1, 130), rgb(122, 168, 80), M.Grass)
		floor.Position = WAY + V(0, -1.2, 40)
		for i = 0, 11 do
			fly(V(0.5, 3, 0.5), V(i * 12, 0.6, 9), rgb(196, 152, 98), M.Wood, 40, 0, false)
			fly(V(12, 0.4, 0.3), V(i * 12 + 6, 1.4, 9), rgb(196, 152, 98), M.Wood, 40, 0, false)
			local h = random:NextNumber(7, 12)
			fly(V(1.2, h, 1.2), V(i * 12 + 3, h / 2 - 1, 30), rgb(112, 78, 52), M.Wood, 22, 0, false)
			fly(V(8, 8, 8), V(i * 12 + 3, h + 1, 30), rgb(92, 150, 70), M.Grass, 22, 0, true)
		end
		return list
	end
	if kind == "sea" then
		local floor = newPart(parent, V(300, 1, 130), rgb(52, 116, 166), M.SmoothPlastic)
		floor.Position = WAY + V(0, -1.6, 40)
		for i = 0, 11 do
			fly(V(9 + i % 3 * 2, 1, 5), V(i * 12, -1, 9 + i % 2 * 3), WHITE, M.SmoothPlastic, 40, 0, true) -- льдины
			local h = random:NextNumber(9, 16)
			if i % 2 == 0 then -- айсберги вдали
				fly(V(h * 1.3, h, h), V(i * 12 + 4, h * 0.25, 34), rgb(190, 226, 246), M.SmoothPlastic, 18, 0, true)
				fly(V(h * 0.8, h * 0.7, h * 0.8), V(i * 12 + 8, h * 0.2, 32), WHITE, M.SmoothPlastic, 18, 0, true)
			end
		end
		return list
	end
	if kind == "lava" then
		local floor = newPart(parent, V(300, 1, 130), rgb(232, 92, 36), M.Neon)
		floor.Position = WAY + V(0, -2, 40)
		for i = 0, 11 do
			fly(V(7 + i % 3 * 2, 1, 5), V(i * 12, -1.4, 9 + i % 2 * 4), rgb(74, 60, 74), M.Slate, 40, 0, true) -- островки базальта
			fly(V(6, 0.5, 1.6), V(i * 12 + 5, -1.4, 5), rgb(255, 196, 80), M.Neon, 40, 0, true)
			if i % 2 == 0 then
				local h = random:NextNumber(12, 22)
				fly(V(h * 1.7, h, h), V(i * 12 + 4, h * 0.2, 38), rgb(92, 74, 96), M.SmoothPlastic, 16, 0, true) -- горы
				fly(V(h * 0.5, h * 0.3, h * 0.4), V(i * 12 + 4, h * 0.62, 36), rgb(255, 150, 60), M.Neon, 16, 0, true)
			end
		end
		return list
	end
	for _ = 1, if kind == "clouds" then 26 else 60 do
		local at = V(random:NextNumber(0, 144), random:NextNumber(-20, 34), random:NextNumber(10, 44))
		if kind == "clouds" then
			local w = random:NextNumber(9, 18)
			fly(V(w, w * 0.4, w * 0.6), at, WHITE, M.SmoothPlastic, 220 / at.Z, 0, true)
			fly(V(w * 0.6, w * 0.42, w * 0.5), at + V(w * 0.3, w * 0.12, -1), WHITE, M.SmoothPlastic, 220 / at.Z, 0, true)
		elseif kind == "bubbles" then
			local d = random:NextNumber(0.5, 2)
			fly(V(d, d, d), at, rgb(150, 236, 240), M.Neon, 260 / at.Z, 5, true).Transparency = 0.45
		else
			local d = random:NextNumber(0.2, 0.6)
			fly(V(d * 5, d, d), at, rgb(220, 230, 255), M.Neon, 700 / at.Z, 0, true)
		end
	end
	if kind == "stars" then
		fly(V(20, 20, 20), V(120, 16, 46), rgb(226, 140, 90), M.SmoothPlastic, 9, 0, true)
		fly(V(32, 2, 32), V(120, 16, 46), rgb(250, 214, 160), M.SmoothPlastic, 9, 0, true)
	end
	return list
end

-- Кто спит посреди дороги: у каждой карты свой. Транспорт подпрыгивает, никто никого не задевает.
local sleepers: { [string]: (any) -> () } = {}
local function snooze(k, y: number, z: number, wide: number)
	k.eyes(wide, y, z, 0.6)
	k.egg(0, y - 0.55, z - 0.05, 0.3, 0.2, 0.1, rgb(40, 34, 50))
end
function sleepers.dock(k) -- метеорит
	k.egg(0, 1.3, 0, 3.4, 2.8, 3, rgb(120, 104, 130))
	for _, c in { { -0.9, 2.1, -1 }, { 1.1, 0.8, -1.2 }, { 0.5, 2.4, -0.5 } } do k.egg(c[1], c[2], c[3], 0.8, 0.6, 0.4, rgb(88, 74, 100)) end
	snooze(k, 1.5, -1.5, 0.5)
end
function sleepers.moscow(k) -- сугроб в шапке
	k.egg(0, 1, 0, 3.8, 2.4, 3, rgb(240, 247, 255))
	k.egg(0, 2.2, 0, 1.9, 1, 1.8, rgb(206, 66, 66))
	k.egg(0, 2.8, 0, 0.6, 0.6, 0.6, rgb(255, 255, 255))
	snooze(k, 1.3, -1.4, 0.5)
end
function sleepers.garden(k) -- облачко
	for i = -1, 1 do k.egg(i * 1.2, 1.2 + (if i == 0 then 0.5 else 0), 0, 2.4, 2.2, 2.2, rgb(255, 255, 255)) end
	snooze(k, 1.6, -1.1, 0.5)
	k.cheeks(0.95, 1.3, -1.12)
end
function sleepers.abyss(k) -- кит
	k.egg(0, 1.3, 0, 4.2, 2.6, 3, rgb(84, 130, 200))
	k.egg(0, 0.9, -0.2, 3.6, 1.7, 2.8, rgb(214, 232, 246))
	k.egg(-2.5, 1.9, 0, 1.4, 0.5, 1.8, rgb(84, 130, 200), turn(0, 0, -0.6))
	snooze(k, 1.7, -1.4, 0.7)
end
function sleepers.village(k) -- корова
	k.egg(0, 1.3, 0.2, 3.6, 2.3, 2.2, rgb(250, 248, 242))
	k.egg(-0.9, 1.8, -0.5, 1.2, 1.1, 0.8, rgb(70, 58, 62))
	k.egg(1.3, 1.9, -0.7, 1.7, 1.6, 1.5, rgb(250, 248, 242))
	k.egg(1.3, 1.4, -1.4, 1.1, 0.8, 0.6, rgb(255, 176, 184))
	k.both(function(s) k.egg(1.3 + s * 0.4, 2.1, -1.35, 0.42, 0.14, 0.14, rgb(40, 34, 50)) k.egg(1.3 + s * 0.6, 2.8, -0.6, 0.3, 0.6, 0.3, rgb(236, 214, 170)) end) -- корову ничем не разбудить
end
function sleepers.kitchen(k) -- зефирка
	k.up(0, 1.2, 0, 2.2, 3, rgb(255, 238, 240))
	k.egg(0, 2.3, 0, 3, 0.7, 3, rgb(255, 214, 226))
	snooze(k, 1.5, -1.45, 0.5)
	k.cheeks(0.9, 1.15, -1.4)
end
function sleepers.attic(k) -- мягкий мишка
	local c = rgb(206, 152, 104)
	k.egg(0, 1, 0, 2.8, 2.2, 2.2, c)
	k.egg(0, 2.4, -0.3, 2, 1.8, 1.8, c)
	k.both(function(s) k.egg(s * 0.8, 3.2, -0.2, 0.75, 0.75, 0.4, c) k.egg(s * 1.2, 0.5, -0.8, 0.9, 0.8, 1.3, c) end)
	k.egg(0, 2.05, -1.1, 0.9, 0.7, 0.5, rgb(250, 226, 186))
	snooze(k, 2.6, -1.1, 0.42)
end
function sleepers.iceport(k) -- белёк на льдине
	k.egg(0, 0.2, 0, 5, 0.8, 3.6, rgb(180, 222, 242))
	k.egg(0.5, 1.3, 0.2, 3.6, 2, 2.2, rgb(250, 252, 255))
	k.egg(2.3, 1, 0.3, 1.1, 0.4, 1.5, rgb(236, 240, 248), turn(0, 0, 0.3))
	k.egg(-0.8, 1.8, -0.5, 2, 1.8, 1.8, rgb(250, 252, 255))
	k.egg(-0.8, 1.55, -1.4, 0.36, 0.28, 0.2, rgb(40, 34, 50))
	k.both(function(s) k.egg(-0.8 + s * 0.42, 1.95, -1.36, 0.5, 0.12, 0.12, rgb(40, 34, 50)) end) -- белька ничем не разбудить
end
function sleepers.volcano(k) -- бегемот по уши в луже
	local c = rgb(150, 128, 170)
	k.egg(0, 0.1, 0, 6, 0.6, 4.4, rgb(255, 196, 80))
	k.egg(0, 0.9, 0.4, 4, 2.2, 2.8, c)
	k.egg(0, 1.5, -1, 2.6, 1.6, 1.8, c)
	k.egg(0, 1, -1.7, 2.2, 1.3, 1.2, rgb(176, 152, 190))
	k.both(function(s)
		k.egg(s * 0.9, 2.4, -0.7, 0.5, 0.6, 0.4, c)
		k.egg(s * 0.45, 1.3, -2.3, 0.3, 0.24, 0.2, rgb(90, 70, 110))
		k.egg(s * 0.62, 1.95, -1.78, 0.6, 0.14, 0.14, rgb(40, 34, 50)) -- бегемота ничем не разбудить
	end)
end
function sleepers.airport(k) -- голубь на чемодане, под головой подушка
	local c = rgb(140, 152, 184)
	k.box(0, 0.7, 0.2, 5, 1.6, 2.6, rgb(232, 88, 80))
	k.box(0, 0.7, 0.2, 5.1, 0.35, 2.7, WHITE)
	k.egg(0.4, 2.3, 0.2, 3, 1.9, 2.1, c)
	k.egg(0.8, 2.6, -0.5, 1.8, 1, 0.7, rgb(112, 124, 160))
	k.egg(2.2, 2.1, 0.3, 1.6, 0.4, 1.2, rgb(112, 124, 160))
	k.egg(-1.7, 1.9, -0.1, 1.9, 0.8, 1.8, WHITE)
	k.egg(-1.6, 2.8, -0.2, 1.7, 1.5, 1.5, rgb(104, 160, 150))
	k.egg(-2.4, 2.55, -0.9, 0.7, 0.36, 0.6, rgb(255, 170, 80))
	k.both(function(s) k.egg(-1.7 + s * 0.42, 2.95, -0.92, 0.5, 0.12, 0.12, rgb(40, 34, 50)) end)
end
function sleepers.lunapark(k) -- лунатик заснул в чашке от карусели
	local c = rgb(126, 214, 160)
	k.egg(0, 0.2, 0, 5.4, 0.5, 4.6, WHITE)
	k.egg(0, 1.2, 0, 3.6, 2.2, 3.2, rgb(255, 146, 196))
	k.egg(0, 2, 0, 3.7, 0.5, 3.3, WHITE)
	k.egg(2.1, 1.3, 0, 0.9, 1.3, 0.5, rgb(255, 146, 196))
	k.egg(-0.2, 2.9, -0.2, 2.4, 1.9, 2, c, turn(0, 0, 0.3))
	k.both(function(s)
		k.egg(-0.2 + s * 0.5, 2.95 + s * 0.12, -1.16, 0.56, 0.14, 0.12, rgb(40, 34, 50))
		k.egg(-0.5 + s * 0.55, 4, 0, 0.14, 0.9, 0.14, c, turn(0, 0, s * -0.4))
		k.egg(-0.5 + s * 0.75, 4.4, 0, 0.4, 0.4, 0.4, rgb(255, 212, 92), nil, M.Neon)
	end)
end

-- Подпись сверху и затемнение на стыках
local gui = Instance.new("ScreenGui")
gui.Name = "TravelUi"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 8
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local dark = Instance.new("Frame")
dark.Size = UDim2.fromScale(1, 1)
dark.BackgroundColor3 = Color3.new()
dark.BorderSizePixel = 0
dark.Parent = gui
local title = Instance.new("TextLabel")
title.AnchorPoint = Vector2.new(0.5, 1)
title.Position = UDim2.new(0.5, 0, 1, -28)
title.AutomaticSize = Enum.AutomaticSize.X
title.Size = UDim2.fromOffset(0, 54)
title.BackgroundColor3 = rgb(23, 30, 50)
title.TextColor3 = rgb(255, 241, 202)
title.Font = Enum.Font.GothamBlack
title.TextSize = 24
title.ZIndex = 2
title.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = title
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 26), UDim.new(0, 26)
pad.Parent = title

type Rider = { model: Model, seat: CFrame, size: number, landed: number, face: FaceRig.Rig, animate: (number) -> any, at: CFrame }
local crew: { Rider } = {}
local pieces: { Piece } = {}
local vehicle: any = nil
local flies: { Fly } = {}
local wall: Part? = nil
local lamp: Part? = nil
local road: { any } = {}
local way = Instance.new("Folder")
local toId, toName = "", ""
local guide: any = nil -- легендарный питомец новой карты показывает дорогу
local sleeper: any = nil
local said = 0 -- какие звуки части уже сыграли

-- from и to: карты, ids: персонажи старой карты.
function Travel.show(from: string, to: string, name: string, ids: { string })
	Travel.hide()
	toId, toName, said = to, name, 0
	Cutscene.build(from, stage, HERE + BACK)
	Cutscene.build(to, stage, THERE + BACK)
	local made = Instance.new("Folder")
	made.Name = "Vehicle"
	made.Parent = stage
	vehicle = vehicles[from](kitFor(pieces, made))
	road = ROADS[from]
	way = Instance.new("Folder") -- фон дороги виден только в дороге
	flies = buildRoad(road[3], way)
	local back = newPart(way, V(900, 500, 2), road[1], M.SmoothPlastic)
	back.CastShadow = false
	back.Position = WAY + V(0, 0, 70)
	wall = back
	for _, pet in Pets.list do
		if pet.map == to and pet.rarity == "legendary" then
			guide = PetModel.new(pet.id, 1.15)
			guide.model.Parent = way
		end
	end
	sleeper = PetModel.make("Sleeper", sleepers[from] or sleepers.dock, 1.7)
	sleeper.model.Parent = way
	-- Свет, чтобы лица было видно в любое время суток.
	local holder = newPart(made, Vector3.one, WHITE, M.SmoothPlastic)
	holder.Transparency = 1
	local light = Instance.new("PointLight")
	light.Range, light.Brightness = 46, 1.6
	light.Color = rgb(255, 242, 222)
	light.Parent = holder
	lamp = holder

	-- Больше восьми пассажиров: ряды длиннее, а все чуть меньше, чтобы никто не сидел друг в друге.
	local columns = math.max(math.ceil(#ids / 2), 4)
	local tight = 4 / columns
	for i, id in ids do
		local size = Riders.get(id).size
		local model = Cutscene.actor(id, i, 3.7 * size * tight, 3.7 * tight)
		local face = FaceRig.new(model)
		model.Parent = stage
		local column, second = (i - 1) % columns, i > columns
		-- Второй ряд стоит выше и сзади, между головами первого.
		local seat = move((column - (columns - 1) / 2) * 3.3 * tight + (if second then 0.8 else -0.8), vehicle.deck + (if second then 1.1 else 0), if second then 1.3 else -1.2)
		local rider: Rider = { model = model, seat = seat, size = size, landed = 0, face = face, animate = nil :: any, at = CFrame.identity }
		rider.animate = Dances.rig(model, { beat = 1, sounds = {}, colors = {}, groups = Dances.get(id).groups, dance = function(t)
			-- В дороге по очереди машут рукой, на прибытии все вместе.
			local up, wave = TravelPlan.wave(i, t)
			if t >= ARRIVE + 2.6 then
				up, wave = 2.5, math.sin(t * 10 + i) * 0.35
			elseif t < LEAVE then
				up = 0
			end
			return { root = rider.at, armR = turn(up, 0, wave), armL = turn(up * 0.15, 0, 0), wingL = turn(0, 0, wave), wingR = turn(0, 0, -wave) }
		end }, CFrame.identity)
		table.insert(crew, rider)
	end
	TravelExtras.show(stage, HERE, WAY, THERE, from, to, name)
	stage.Parent = workspace
	gui.Enabled = true
	SoundFx.ambience(from)
	Travel.update(0)
end

local function stepSound(rider: Rider, count: number)
	if count > rider.landed then
		rider.landed = count
		SoundFx.land(0.4, rider.size)
	end
end

local function say(number: number, action: () -> ())
	if said < number then
		said = number
		action()
	end
end

function Travel.update(t: number)
	if not vehicle or not wall or not lamp then
		return
	end
	local origin, place
	if t < ROAD then
		origin = HERE
		place = PARK * vehicle.leave(math.clamp((t - LEAVE) / (ROAD - LEAVE), 0, 1))
	elseif t < ARRIVE then
		origin = WAY
		local k = (t - ROAD) / (ARRIVE - ROAD)
		place = move(math.sin(t * 1.3) * 1.2 + (k - 0.5) * 4, 1.5 + math.sin(t * 2.6) * (if road[3] == "tunnel" then 0.08 else 0.6), 0) * turn(0, 0, math.sin(t * 1.9) * 0.03)
		local hop = math.sin(math.clamp((t - BUMP + 0.42) / 0.84, 0, 1) * math.pi)
		place = move(0, hop * 5.6, 0) * place * turn(0, 0, math.cos(math.clamp((t - BUMP + 0.42) / 0.84, 0, 1) * math.pi) * hop * 0.22)
		PetModel.place(sleeper, move(WAY + V((BUMP - t) * 34, -1.6, -1)) * turn(0, 0, math.sin(t * 5) * 0.03), {})
		PetModel.shut(sleeper, t < BUMP + 0.12) -- спит, а потом удивлённо смотрит вслед
		if guide then -- обгоняет, оглядывается и зовёт за собой
			local go = ramp(k, 0.04, 0.42)
			PetModel.pose(guide, move(WAY + V(-26 + 35 * go + math.sin(t * 2) * 0.8, 7 + math.sin(t * 3.1) * 0.7 + (1 - go) * 3 + hop * 2, -4)) * turn(0, -math.pi / 2 + 0.25 + 0.75 * math.sin(math.clamp((k - 0.4) * 5, 0, math.pi)), 0), t, 2)
		end
		wall.Color = (road[1] :: Color3):Lerp(road[2], ramp(k, 0.3, 1))
		for _, f in flies do
			local x = (f.at.X - f.speed * (t - ROAD)) % 144 - 72
			f.part.Position = WAY + V(x, (f.at.Y + 20 + f.rise * (t - ROAD)) % 54 - 20, f.at.Z)
		end
	else
		origin = THERE
		place = PARK * vehicle.arrive(1 - (1 - math.clamp((t - ARRIVE) / 1.3, 0, 1)) ^ 2)
	end
	way.Parent = if origin == WAY then stage else nil
	place = move(origin) * place

	local parts, frames = {}, {}
	for i, p in pieces do
		parts[i] = p.part
		frames[i] = place * (if p.spin then p.spin(t) * p.rest else p.rest)
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	for i, rider in crew do
		local side = if i % 2 == 0 then 1 else -1
		local cf
		if t < ROAD then
			local k = (t - 0.1 - (i - 1) * 0.24) / 1.5 -- бегут по очереди
			local seat = place * rider.seat
			local ahead = origin + V(rider.seat.X, 0, -4)
			if k < 0.62 then
				local walk = math.clamp(k / 0.62, 0, 1)
				local beats = walk * 4
				cf = move((origin + V(side * 24, 0, -4)):Lerp(ahead, walk)) * move(0, math.abs(math.sin(beats * math.pi)) * 1.1, 0) * turn(0, side * math.pi / 2 * (1 - ramp(walk, 0.9, 1)), 0)
				stepSound(rider, math.floor(beats))
			elseif k < 1 then
				local jump = (k - 0.62) / 0.38
				cf = move(ahead:Lerp(seat.Position, jump)) * move(0, math.sin(jump * math.pi) * 3, 0) * turn(-jump * math.pi * (if i % 3 == 0 then 2 else 0), 0, 0)
			else
				stepSound(rider, 5)
				cf = seat * move(0, math.abs(math.sin(t * 6 + i)) * 0.25, 0)
			end
		elseif t < ARRIVE then
			-- В дороге подпрыгивают и смотрят по сторонам.
			cf = place * rider.seat * move(0, math.abs(math.sin(t * 4 + i * 1.7)) * 0.3, 0) * turn(0, math.sin(t * 1.6 + i) * 0.4, math.sin(t * 4 + i) * 0.06)
		else
			local k = (t - ARRIVE - 1.25 - (i - 1) * 0.12) / 0.7
			local ground = origin + V((i - (#crew + 1) / 2) * math.min(3.1, 25 / #crew), 0, -4.4 + (i % 2) * 1.2)
			if k <= 0 then
				cf = place * rider.seat
			elseif k < 1 then
				local seat = place * rider.seat
				cf = move(seat.Position:Lerp(ground, k)) * move(0, math.sin(k * math.pi) * 3.4, 0) * turn(0, k * math.pi * 2, 0)
			else
				stepSound(rider, 6)
				local b = t * 2.2 + i * 0.5
				cf = move(ground) * move(0, math.abs(math.sin(b * math.pi)) * 0.8, 0) * turn(0, 0, math.sin(b * math.pi) * 0.12)
			end
		end
		rider.at = cf
		rider.animate(t)
		FaceRig.update(rider.face, t, i, if t >= ROAD and t < ARRIVE and math.abs(t - BUMP) < 0.45 then 1 else 0, true) -- над помехой все кричат «ух!»
	end

	if t >= LEAVE - 0.1 then
		say(1, function() SoundFx.cue(vehicle.start, 0.4, 1, 3) end)
	end
	if t >= ROAD then
		say(2, function()
			SoundFx.stopScene()
			SoundFx.cue(vehicle.ride, 0.3, 1, ARRIVE - ROAD + 0.4)
		end)
	end
	if t >= BUMP - 0.4 then
		say(2.5, function() SoundFx.cue("spring", 0.16, 0.8, 0.8) end)
	end
	if t >= ARRIVE then
		say(3, function()
			SoundFx.ambience(toId)
			SoundFx.cue("whoosh", 0.16, 0.8, 1.2)
		end)
	end
	if t >= ARRIVE + 2.6 then
		say(4, function() SoundFx.cue("applause", 0.12, 1.05, 2.2) end)
	end

	TravelExtras.update(t)
	title.Visible = t < ARRIVE -- дальше имя карты на титрах
	setText(title, if t < ARRIVE then `Едем: {toName}` else `{toName}!`)
	local cut = math.max(1 - math.abs(t - ROAD) / 0.28, 1 - math.abs(t - ARRIVE) / 0.35, 1 - t / 0.35, (t - FINISH + 0.4) / 0.4, 0)
	dark.BackgroundTransparency = 1 - math.min(cut, 1)

	-- Камера медленно плывёт, на прибытии подъезжает.
	local far = vehicle.far - (if t >= ARRIVE then ramp(t, ARRIVE + 1, FINISH) * 3 elseif t < ROAD then ramp(t, 0, LEAVE) * 2 else 0)
	local high = if vehicle.far > 25 and t < ARRIVE + 1.4 then 7.4 else 4.6
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(origin + V(math.sin(t * 0.5) * 4, high + 2.6, -far + 3), origin + V(0, high, 2))
	lamp.Position = origin + V(0, 12, -13)
end

function Travel.hide()
	if not vehicle then
		return
	end
	vehicle, wall, lamp, guide, sleeper = nil, nil, nil, nil, nil
	gui.Enabled = false
	stage.Parent = nil
	stage:ClearAllChildren()
	way:Destroy()
	TravelExtras.hide()
	table.clear(crew)
	table.clear(pieces)
	flies = {}
	SoundFx.stopScene()
end

return Travel
