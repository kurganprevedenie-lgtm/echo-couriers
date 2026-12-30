-- Крыльцо у точки доставки (klarik9107): ступени и столбики по теме карты, окно с соседом, питомец, коврик со стрелкой,
-- почтовый ящик с флажком и табличка с именем. Правила src/shared/Porch.luau, зовёт Doorstep.luau. Ничего твёрдого.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pets = require(Shared:WaitForChild("Pets")) :: any
local Porch = require(Shared:WaitForChild("Porch"))
local Holiday = require(Shared:WaitForChild("Holiday"))
local HolidayModels = require(script.Parent:WaitForChild("HolidayModels"))

local PorchView = {}

local rgb, turn, move, pi = Color3.fromRGB, CFrame.Angles, CFrame.new, math.pi
local NEON = Enum.Material.Neon

-- step: ступени, trim: рамы и столбики, light: огоньки, walk: форма ступеней, top: что на столбиках
type Look = { step: Color3, trim: Color3, light: Color3, walk: string, top: string }
local LOOKS: { [string]: Look } = {
	dock = { step = rgb(96, 114, 158), trim = rgb(255, 154, 53), light = rgb(110, 230, 255), walk = "slab", top = "lamp" },
	moscow = { step = rgb(206, 190, 170), trim = rgb(120, 60, 60), light = rgb(255, 222, 140), walk = "slab", top = "snow" },
	garden = { step = rgb(214, 208, 192), trim = rgb(110, 170, 90), light = rgb(255, 150, 195), walk = "round", top = "flower" },
	abyss = { step = rgb(84, 142, 160), trim = rgb(255, 140, 130), light = rgb(130, 250, 230), walk = "round", top = "pearl" },
	village = { step = rgb(170, 120, 78), trim = rgb(245, 235, 215), light = rgb(255, 205, 70), walk = "plank", top = "flower" },
	kitchen = { step = rgb(250, 226, 180), trim = rgb(230, 90, 110), light = rgb(255, 250, 245), walk = "round", top = "candy" },
	attic = { step = rgb(120, 78, 66), trim = rgb(85, 160, 150), light = rgb(255, 205, 100), walk = "plank", top = "spool" },
	mine = { step = rgb(96, 88, 112), trim = rgb(150, 100, 70), light = rgb(190, 130, 255), walk = "slab", top = "gem" },
	aul = { step = rgb(204, 182, 148), trim = rgb(176, 72, 60), light = rgb(255, 190, 90), walk = "slab", top = "jug" },
	iceport = { step = rgb(206, 228, 246), trim = rgb(66, 130, 170), light = rgb(255, 218, 140), walk = "round", top = "snow" },
	volcano = { step = rgb(196, 158, 92), trim = rgb(62, 176, 170), light = rgb(255, 150, 50), walk = "plank", top = "lamp" },
	airport = { step = rgb(214, 222, 236), trim = rgb(84, 156, 232), light = rgb(255, 170, 80), walk = "slab", top = "lamp" },
	lunapark = { step = rgb(120, 88, 200), trim = rgb(240, 92, 110), light = rgb(255, 236, 150), walk = "round", top = "candy" },
}
PorchView.LOOKS = LOOKS

type Yard = {
	still: PetModel.Body, peek: PetModel.Body, flag: PetModel.Body, pet: PetModel.Body,
	at: CFrame, side: number, petAt: Vector3, petYaw: number, head: number, yaw: number, petOut: number, awake: number,
}
local yard: Yard? = nil

local function top(k: any, kind: string, x: number, z: number, o: Look)
	if kind == "lamp" then
		k.box(x, 2.9, z, 0.6, 0.7, 0.6, o.light, nil, NEON)
		k.wedge(x, 3.4, z, 0.8, 0.3, 0.8, o.trim)
	elseif kind == "snow" then
		k.egg(x, 2.9, z, 0.62, 0.62, 0.62, o.light, nil, NEON)
		k.egg(x, 3.2, z, 0.85, 0.4, 0.85, rgb(250, 252, 255))
	elseif kind == "flower" then
		for i = 0, 4 do
			local a = i * pi * 0.4
			k.egg(x + math.cos(a) * 0.36, 2.9, z + math.sin(a) * 0.36, 0.5, 0.3, 0.5, o.light)
		end
		k.egg(x, 3, z, 0.42, 0.4, 0.42, rgb(255, 236, 130))
	elseif kind == "pearl" then
		k.egg(x, 2.75, z, 1.1, 0.4, 1.1, o.trim)
		k.egg(x, 3.05, z, 0.7, 0.7, 0.7, o.light, nil, NEON)
	elseif kind == "candy" then
		k.egg(x, 3, z, 0.95, 0.95, 0.4, o.trim)
		k.egg(x, 3, z, 0.6, 0.6, 0.48, o.light)
	elseif kind == "spool" then
		k.up(x, 2.65, z, 0.16, 0.9, o.step)
		k.up(x, 3, z, 0.6, 0.62, o.light)
		k.up(x, 3.35, z, 0.16, 0.9, o.step)
	elseif kind == "gem" then
		k.box(x, 3, z, 0.55, 0.9, 0.55, o.light, turn(0.5, 0.6, 0.5), NEON)
	else -- кувшин
		k.egg(x, 2.95, z, 0.85, 0.9, 0.85, o.trim)
		k.up(x, 3.45, z, 0.4, 0.4, o.light)
	end
end

local function build(o: Look, s: number): PetModel.Body
	return PetModel.make("Porch", function(k)
		-- Ступени
		if o.walk == "round" then
			k.up(0, 0.05, -1.5, 0.3, 5.4, o.step)
			k.up(0, -0.02, -1.7, 0.26, 6.6, o.step:Lerp(o.trim, 0.25))
		elseif o.walk == "plank" then
			for i = 0, 4 do
				k.box(0, 0.08, -0.6 - i * 0.62, 4.8 - i % 2 * 0.3, 0.26, 0.54, o.step:Lerp(rgb(0, 0, 0), i % 2 * 0.1))
			end
		else
			k.box(0, 0.08, -1.4, 4.9, 0.28, 2.4, o.step)
			k.box(0, 0, -2.6, 5.7, 0.2, 1, o.step:Lerp(o.trim, 0.25))
		end
		-- Столбики с украшением
		k.both(function(side)
			k.up(side * 2.6, 1.35, -2.4, 2.5, 0.3, o.trim)
			top(k, o.top, side * 2.6, -2.4, o)
		end)
		-- Стрелка на коврике: сюда нести
		k.box(0, 0.43, -2, 0.36, 0.06, 1, o.light, nil, NEON)
		k.both(function(side) k.box(side * 0.32, 0.43, -1.5, 0.34, 0.06, 0.95, o.light, turn(0, side * 0.75, 0), NEON) end)
		-- Стенка с окном
		local x = s * 4
		k.box(x, 2.1, 0.2, 3.2, 4.2, 0.4, o.step)
		k.box(x, 4.35, 0.05, 3.7, 0.4, 0.9, o.trim)
		k.box(x, 2.6, -0.02, 2.1, 1.9, 0.12, rgb(255, 222, 150), nil, NEON)
		k.box(x, 1.55, -0.3, 2.6, 0.24, 0.7, o.trim)
		k.both(function(side) k.box(x + side * 1.4, 2.6, -0.1, 0.6, 2, 0.2, o.trim) end)
		k.both(function(side) k.egg(x + side * 0.7, 1.85, -0.45, 0.6, 0.5, 0.5, if side > 0 then o.light else o.trim) end)
		-- Почтовый ящик
		k.up(s * 4.6, 1.1, -2.4, 2.2, 0.24, o.step)
		k.box(s * 4.6, 2.3, -2.4, 0.95, 0.75, 1.3, o.trim)
		k.tube(s * 4.6, 2.66, -2.4, 0.95, 0.75, 1.3, o.trim, nil)
		k.box(s * 4.6, 2.35, -3.07, 0.6, 0.12, 0.06, rgb(40, 44, 66))
	end)
end

function PorchView.hide()
	yard = nil -- детали лежат в папке Doorstep и уходят вместе с ней
end

function PorchView.show(folder: Instance, id: string, index: number, name: string, spot: any)
	local o = LOOKS[id] or LOOKS.dock
	local side = Porch.side(spot)
	local at = move(spot.doorX, 0.05, spot.doorZ) * turn(0, spot.doorYaw, 0)
	local still = build(o, side)
	local peek = PetModel.make("Neighbour", function(k) -- сосед в окне
		local skin = ({ rgb(255, 206, 160), rgb(160, 214, 255), rgb(190, 236, 150), rgb(236, 186, 255) })[index % 4 + 1]
		k.egg(0, 0, 0, 1.25, 1.2, 0.7, skin)
		k.eyes(0.28, 0.08, -0.3, 0.32)
		k.cheeks(0.42, -0.16, -0.32)
		k.egg(0, 0.5, 0, 1.3, 0.55, 0.75, o.trim)
		k.egg(0, 0.85, 0, 0.35, 0.35, 0.35, o.light)
	end)
	local flag = PetModel.make("PostFlag", function(k)
		k.box(0, 0.5, 0, 0.12, 1, 0.12, rgb(250, 251, 255))
		k.box(0, 0.85, 0.3, 0.1, 0.42, 0.6, rgb(236, 70, 70))
	end)
	local list = {} -- питомцы этой карты из сундука, без легендарных
	for _, one in Pets.list do
		if one.map == id and (one.rarity == "common" or one.rarity == "rare") then
			table.insert(list, one.id)
		end
	end
	if #list == 0 then -- у «Шахты» и «Аула» своих питомцев пока нет
		list = { "gaechka", "boltik" }
	end
	local pet = PetModel.new(list[index % #list + 1], 0.8)
	for _, body in { still, peek, flag, pet } do
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		body.model.Parent = folder
	end
	PetModel.place(still, at, {})
	local fest = Holiday.of(workspace:GetServerTimeNow(), workspace:GetAttribute("Holiday"))
	if fest then -- венок над дверью, чуть наклонён к камере
		local wreath = HolidayModels.new("wreath", fest, 0.95)
		PetModel.place(wreath, at * move(0, 5.5, -0.9) * turn(0.5, 0, 0), {})
		wreath.model.Parent = folder
	end
	-- Табличка над дверью, всегда лицом к камере: та смотрит с юга и сверху.
	local board = Instance.new("Part")
	board.Name, board.Size, board.Color, board.Material = "NamePlate", Vector3.new(5.6, 1.4, 0.16), o.trim:Lerp(rgb(30, 28, 50), 0.35), Enum.Material.SmoothPlastic
	board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow = true, false, false, false, false
	board.CFrame = move(spot.doorX, 7.4, spot.doorZ - 0.4) * turn(-0.8, 0, 0)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0
	local label = Instance.new("TextLabel")
	label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1), 1
	label.Font, label.TextScaled, label.TextColor3, label.Text = Enum.Font.GothamBlack, true, rgb(255, 250, 236), name
	label.Parent = gui
	gui.Parent = board
	board.Parent = folder
	local home = at * Vector3.new(side * 1.9, 0, -3.1)
	yard = { still = still, peek = peek, flag = flag, pet = pet, at = at, side = side, petAt = Vector3.new(home.X, 0.25, home.Z), petYaw = spot.doorYaw, head = 0, yaw = spot.doorYaw, petOut = 0, awake = index }
	PorchView.update(0, Vector3.new(1e3, 0, 1e3), -1)
end

-- car: где машина. happy: сколько секунд посылка уже в руках, меньше нуля ещё едет.
function PorchView.update(dt: number, car: Vector3, happy: number)
	local y = yard
	if not y then
		return
	end
	y.awake += dt
	local gap = ((car - y.petAt) * Vector3.new(1, 0, 1)).Magnitude
	-- Сосед выглядывает, когда машина близко, и иногда просто так.
	local want = if happy >= 0 or gap < 45 or y.awake % 9 < 2.5 then 1 else 0
	y.head += (want - y.head) * math.min(dt * 6, 1)
	local sway = math.sin(y.awake * 2.1) * 0.35
	PetModel.place(y.peek, y.at * move(y.side * 4 + sway * y.head, 1.35 + y.head * 1.05 + (if happy >= 0 then math.abs(math.sin(happy * 8)) * 0.2 else 0), -0.12) * turn(0, 0, -sway * 0.3), {}, 0.3 + y.head * 0.7)
	PetModel.place(y.flag, y.at * move(y.side * 5.15, 2.35, -2.2) * turn(pi / 2 * (1 - Porch.flag(happy)), 0, 0), {})
	-- Питомец выбегает на два шага навстречу и прыгает от радости.
	local out = Porch.greet(gap)
	local was = y.petOut
	y.petOut += (out - y.petOut) * math.min(dt * 3, 1)
	local speed = math.abs(y.petOut - was) / math.max(dt, 1e-3)
	local ahead = y.at:VectorToWorldSpace(Vector3.new(0, 0, -1.8)) * y.petOut
	local at = y.petAt + ahead
	local look = car - at
	local yaw = if gap < 60 and gap > 1 then math.atan2(-look.X, -look.Z) else y.petYaw
	local bend = (yaw - y.yaw + pi) % (2 * pi) - pi
	y.yaw += bend * math.min(dt * 6, 1)
	local jump = if happy >= 0 then math.abs(math.sin(happy * 10)) * 1.1 elseif y.petOut > 0.8 then math.abs(math.sin(y.awake * 7)) * 0.35 else 0
	PetModel.pose(y.pet, move(at.X, at.Y + jump, at.Z) * turn(0, y.yaw, 0), y.awake, math.min(speed, 1))
end

return PorchView
