-- Своё выступление у каждого персонажа в сцене: выход, танец, звуки по смыслу и цвета салюта.
-- Двигаем детали по именам из Characters/README.md: Head, Arm_L, Arm_R и груз в руках.
-- Персонажа с другими именами деталей танцует целиком, поэтому новая модель не сломается.
-- У персонажей остальных карт: GardenDances.luau, MoscowDances.luau, AbyssDances.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Gait = require(Shared:WaitForChild("Gait"))

local Dances = {}

local PI = math.pi
local START = 1 -- на этой секунде персонаж уже на месте и начинается танец

export type Pose = {
	root: CFrame,
	head: CFrame?,
	armL: CFrame?,
	armR: CFrame?,
	prop: CFrame?, -- груз, который держат двумя руками
	lid: CFrame?,
	peek: CFrame?,
	cable: CFrame?,
	wingL: CFrame?,
	wingR: CFrame?,
	legL: CFrame?, -- ноги. Не заданы: шагают сами, когда персонаж идёт
	legR: CFrame?,
	extra: CFrame?, -- голубь, руль, спутник: крутится вокруг своей середины
	shake: number?, -- насколько трясётся камера
}
export type Show = {
	beat: number, -- секунд на долю
	sounds: { { any } }, -- секунда сцены, имя звука из SoundFx, громкость, скорость
	colors: { Color3 },
	groups: { [string]: string }?, -- если деталь этого персонажа двигается не так, как в GROUPS
	dance: (t: number, b: number) -> Pose, -- t: секунды сцены, b: доли от начала танца
}

local move, turn = CFrame.new, CFrame.Angles

-- Плавно от 0 до 1 между a и b.
local function ramp(t: number, a: number, b: number): number
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
-- От 0 к 1 и обратно, для прыжков и взмахов.
local function bump(t: number, a: number, b: number): number
	return math.sin(math.clamp((t - a) / (b - a), 0, 1) * PI)
end
-- Подскок на каждую долю.
local function hop(b: number): number
	return math.abs(math.sin(b * PI))
end
local function arrive(t: number): number
	return 1 - (1 - math.clamp(t / 0.9, 0, 1)) ^ 3
end
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local shows: { [string]: Show } = {}

-- Бип-3: вбегает вприпрыжку, поднимает лампочки над головой и крутится в прыжке.
shows.bip3 = {
	beat = 0.42,
	sounds = { { 1.5, "chimes", 0.16, 1 }, { 3.3, "chimes", 0.16, 1.15 } },
	colors = { rgb(255, 214, 70), rgb(255, 150, 40), rgb(70, 230, 210) },
	dance = function(t, b)
		local e, live = arrive(t), ramp(t, 0.9, 1.2)
		local sway = math.sin(b * PI)
		local spin = ramp(t, 3.3, 4.1)
		local lift = math.max(bump(t, 1.6, 2.9), bump(t, 3.2, 5.4)) * 1.15 + math.sin(t * 24) * 0.03
		local up = turn(lift, 0, 0)
		return {
			root = move(15 * (1 - e) + sway * 0.8 * live, hop(if t < 1 then t * 4 else b) * 0.7 + bump(t, 3.3, 4.1) * 3.2, 0)
				* turn(0, (1 - e) * PI / 2 + spin * PI * 2, sway * 0.14 * live),
			head = turn(0.12 * hop(b), 0, -sway * 0.22),
			armL = up,
			armR = up,
			prop = up,
		}
	end,
}

-- Тётя Гайка: выезжает юлой, машет половником и делает пируэт.
shows.gaika = {
	beat = 0.5,
	sounds = { { 1.1, "spoonA", 0.2, 1 }, { 2, "spoonB", 0.2, 1 }, { 3.1, "pan", 0.14, 1 }, { 4.5, "spoonA", 0.2, 1.1 } },
	colors = { rgb(255, 80, 70), rgb(255, 240, 210), rgb(255, 160, 60) },
	dance = function(t, b)
		local e, live = arrive(t), ramp(t, 0.9, 1.2)
		local sway = math.sin(b * PI)
		local twirl = ramp(t, 3, 4.2)
		local wide = bump(t, 2.9, 4.3)
		local bow = bump(t, 4.7, 5.8)
		return {
			root = move(-15 * (1 - e) + sway * 0.9 * live, hop(b) * 0.25 * live + wide * 0.8, 0)
				* turn(-bow * 0.4, -(1 - e) * PI * 6 + twirl * PI * 6, sway * 0.16 * live),
			head = turn(0, sway * 0.25, -sway * 0.15),
			armL = turn(0.5 * live + 0.35 * sway, 0, -wide * 1.1),
			armR = turn(0.9 * live + math.sin(b * PI * 2) * 0.35, math.cos(b * PI * 2) * 0.35 * live, wide * 1.1),
		}
	end,
}

-- Модуль Квант: крадётся с коробкой, крышка подпрыгивает, и он пугается того, кто внутри.
shows.kvant = {
	beat = 0.46,
	sounds = { { 1, "purr", 0.22, 1.25 }, { 2.7, "purr", 0.22, 1.3 }, { 4.3, "purr", 0.18, 1.25 } },
	colors = { rgb(190, 90, 255), rgb(255, 110, 210), rgb(110, 150, 255) },
	dance = function(t, b)
		local e = ramp(t, 0, 1)
		local tremble = bump(t, 1, 1.9) * math.sin(t * 60)
		local scare = bump(t, 1.9, 2.5)
		local back = ramp(t, 1.9, 2.3) * (1 - ramp(t, 3, 3.6))
		local open = ramp(t, 1.85, 2)
		local flap = open * (0.2 + 0.25 * hop(b))
		local party = ramp(t, 3.2, 3.6)
		local hold = turn(tremble * 0.05 + party * 0.35 * hop(b), 0, 0) * move(tremble * 0.08, 0, 0)
		return {
			root = move(13 * (1 - e) + party * math.sin(b * PI) * 0.8, math.abs(math.sin(t * 9)) * 0.35 * (1 - e) + scare * 1.8 + party * hop(b) * 0.6, back * 2.2)
				* turn(back * 0.18, (1 - e) * PI / 2, party * math.sin(b * PI) * 0.12),
			head = turn(-0.3 * ramp(t, 1, 1.4) * (1 - open), back * math.sin(t * 22) * 0.3, 0),
			armL = hold,
			armR = hold,
			prop = hold,
			lid = turn(flap + scare * 0.5, 0, 0),
			peek = move(0, open * (0.35 + 0.15 * hop(b)), 0),
		}
	end,
}

-- Полкило: падает с неба, трижды выжимает болт, как штангу, и валится отдыхать.
shows.polkilo = {
	beat = 0.55,
	sounds = { { 0.6, "thud", 0.3, 0.5 }, { 1.3, "ratchet", 0.14, 1 }, { 2.2, "ratchet", 0.14, 1.05 }, { 3.1, "ratchet", 0.14, 0.9 }, { 4.8, "thud", 0.25, 0.6 } },
	colors = { rgb(190, 255, 70), rgb(255, 230, 90), rgb(120, 200, 255) },
	dance = function(t, b)
		local fall = math.clamp(t / 0.6, 0, 1)
		local lift = math.max(bump(t, 1.2, 2), bump(t, 2.1, 2.9), bump(t, 3, 4.1) * 1.15)
		local tired = ramp(t, 4.3, 4.8)
		local wobble = math.sin(t * 13) * 0.07 * lift
		local up = turn(lift * 1.25 + tired * 0.15 * math.sin(t * 3), 0, 0)
		return {
			root = move(wobble * 4, 17 * (1 - fall * fall) + bump(t, 0.6, 0.9) * 0.8 + tired * 0.9, -tired * 2) * turn(tired * 1.4, tired * 0.35, wobble),
			head = turn(-0.25 * lift + tired * 0.2, 0, math.sin(t * 13) * 0.1 * lift),
			armL = up,
			armR = up,
			prop = up,
			shake = (1 - ramp(t, 0.6, 1)) * (if t >= 0.6 then 1 else 0) + bump(t, 4.7, 5) * 0.5,
		}
	end,
}

-- Шпуля: влетает волчком, кабель крутится вокруг, потом кружится голова.
shows.shpulya = {
	beat = 0.36,
	sounds = { { 0.3, "reel", 0.16, 1 }, { 3.2, "reel", 0.16, 1.1 } },
	colors = { rgb(255, 120, 60), rgb(90, 220, 255), rgb(255, 210, 90) },
	dance = function(t, b)
		local e = arrive(t)
		local spin = ramp(t, 0, 2) * PI * 8 - ramp(t, 3.2, 4.4) * PI * 6
		local dizzy = bump(t, 1.9, 3.3) + bump(t, 4.3, 6.4)
		local out = bump(t, 1, 2) + bump(t, 3.2, 4.4)
		return {
			root = move(-15 * (1 - e) + math.sin(t * 4) * dizzy, hop(b) * 0.4 + bump(t, 3.2, 4.4) * 1.6, math.cos(t * 4) * dizzy * 0.8)
				* turn(math.cos(t * 5) * dizzy * 0.16, spin, math.sin(t * 5) * dizzy * 0.2),
			head = turn(math.sin(t * 5) * dizzy * 0.25, 0, math.cos(t * 5) * dizzy * 0.3),
			armL = turn(0.3 * hop(b), 0, -out * 1.2),
			armR = turn(0.3 * hop(b), 0, out * 1.2),
			cable = move(0, math.sin(t * 6) * 0.25, 0) * turn(0, -spin * 1.6 - b * 0.8, 0),
		}
	end,
}

-- Фотон Петрович: важно выплывает, кланяется, а потом внезапно скользит лунной походкой.
shows.foton = {
	beat = 0.6,
	sounds = { { 1.2, "newspaper", 0.22, 1 }, { 2.4, "pages", 0.2, 1 }, { 4.9, "newspaper", 0.22, 1.1 } },
	colors = { rgb(120, 170, 255), rgb(255, 255, 255), rgb(255, 205, 110) },
	dance = function(t, b)
		local e = ramp(t, 0, 1)
		local bow = bump(t, 1.1, 2)
		local side = ramp(t, 2.1, 2.4) * (1 - ramp(t, 4.1, 4.4))
		local slide = ramp(t, 2.3, 3.2) - 2 * ramp(t, 3.2, 4.2) + ramp(t, 4.2, 4.6)
		local spin = ramp(t, 4.3, 5)
		local wave = ramp(t, 4.8, 5.1)
		return {
			root = move(14 * (1 - e) + slide * 4, math.sin(t * 5) * 0.08 + bump(t, 4.3, 5) * 0.7, 0)
				* turn(-bow * 0.5 - side * 0.08, (1 - e) * PI / 2 + side * PI / 2 + spin * PI * 4, 0),
			head = turn(-bow * 0.2 - side * hop(b) * 0.18, 0, side * 0.1),
			armL = turn(0, 0, -bow * 0.35),
			armR = turn(bow * 0.4 + wave * (1.1 + math.sin(t * 14) * 0.25), 0, wave * 0.4),
		}
	end,
}

-- Бабуля Резистор: обнимает кактус, подлетает до потолка и пускается в пляс.
shows.rezistor = {
	beat = 0.4,
	sounds = { { 1.75, "spring", 0.2, 1 }, { 3.2, "spring", 0.1, 0.8 }, { 4.4, "spring", 0.1, 0.9 } },
	colors = { rgb(90, 255, 140), rgb(255, 120, 170), rgb(255, 235, 120) },
	dance = function(t, b)
		local e = arrive(t)
		local hug = ramp(t, 1, 1.5) * (1 - ramp(t, 1.7, 1.8))
		local ouch = bump(t, 1.75, 2.8)
		local party = ramp(t, 2.9, 3.2)
		local kick = math.sin(b * PI)
		local hold = move(0, 0, hug * 0.5) * turn(ouch * 1.1 + party * hop(b) * 0.4, 0, 0)
		return {
			root = move(-14 * (1 - e) + party * kick * 1.4, math.abs(math.sin(t * 11)) * 0.3 * (1 - e) + ouch * 4.2 + party * hop(b) * 1.1, 0)
				* turn(-hug * 0.15, -(1 - e) * PI / 2 + party * math.sin(b * PI / 2) * 0.7, ouch * math.sin(t * 38) * 0.14 + party * kick * 0.16),
			head = turn(-hug * 0.35, ouch * math.sin(t * 45) * 0.35, party * kick * 0.25),
			armL = hold,
			armR = hold,
			prop = hold,
			shake = bump(t, 2.8, 3.1) * 0.6,
		}
	end,
}

-- Стажёр Ноль: проскакивает мимо, возвращается, листает инструкцию и делает сальто назад.
shows.nol = {
	beat = 0.38,
	sounds = { { 1.6, "page", 0.25, 1 }, { 1.95, "page", 0.25, 1.1 }, { 2.3, "page", 0.25, 1 }, { 3.6, "beep", 0.1, 1 } },
	colors = { rgb(90, 200, 255), rgb(255, 110, 90), rgb(130, 255, 200) },
	dance = function(t, b)
		local x = if t < 0.6 then 15 - 21 * ramp(t, 0, 0.6) else -6 * (1 - ramp(t, 0.75, 1.3))
		local yaw = if t < 0.65 then PI / 2 else PI / 2 - PI * ramp(t, 0.65, 0.85) + PI / 2 * ramp(t, 1.2, 1.5)
		local read = bump(t, 1.5, 2.6)
		local flip = ramp(t, 2.7, 3.5)
		local party = ramp(t, 3.7, 4)
		local hold = turn(read * 0.45 + party * hop(b) * 1.1, 0, 0)
		local y = math.abs(math.sin(t * 12)) * 0.4 * (1 - ramp(t, 1.1, 1.3)) + bump(t, 2.7, 3.5) * 4.5 + party * hop(b) * 0.9
		return {
			root = move(x, y, 0) * turn(0, yaw, party * math.sin(b * PI) * 0.15) * move(0, 3, 0) * turn(flip * PI * 2, 0, 0) * move(0, -3, 0),
			head = turn(-read * (0.25 + math.sin(t * 16) * 0.12), 0, party * math.sin(b * PI) * 0.2),
			armL = hold,
			armR = hold,
			prop = hold,
			shake = bump(t, 3.5, 3.8) * 0.6,
		}
	end,
}

-- Кто угодно без своего танца: выход, прыжки и оборот.
local common: Show = {
	beat = 0.45,
	sounds = { { 1, "spoonB", 0.15, 1 } },
	colors = { rgb(255, 210, 80), rgb(90, 220, 255), rgb(255, 110, 170) },
	dance = function(t, b)
		local e = arrive(t)
		return {
			root = move(15 * (1 - e), hop(b) * 0.7, 0) * turn(0, (1 - e) * PI / 2 + ramp(t, 3, 4) * PI * 2, math.sin(b * PI) * 0.12),
		}
	end,
}

local GROUPS = {
	Head = "head", Eye_Neon = "head", Arm_L = "armL", Arm_R = "armR",
	Paper = "armR", -- газету Фотон Петрович держит правой рукой
	Bulbs_Neon = "prop", Carrier = "prop", Crate = "prop", Bolt = "prop", Cactus = "prop", Manual = "prop",
	Lid = "lid", Peek_Neon = "peek", Cable = "cable",
	-- «Москва»
	Bag = "armR", Broom = "armR", Coffee = "armR", Baton = "armR", Case = "armL", Lamp_Case = "armL", Books = "prop",
	Pigeon = "extra", Wheel = "extra", Satellite = "extra",
	-- «Abyss 8»
	Pearl = "extra",
	-- «Садовый квартал»
	Wing_L = "wingL", Wing_R = "wingR",
	-- «Ледяной порт»
	Hold_L = "armL", Hold_R = "armR", Toy = "extra",
}

local kit = {
	move = move,
	turn = turn,
	ramp = ramp,
	bump = bump,
	hop = hop,
	rgb = rgb,
}
-- Для каждой карты свой список. На «Доке 7» работает shows из этого файла.
local byLevel: { [string]: { [string]: Show } } = {
	kitchen = require(script.Parent:WaitForChild("KitchenDances"))(kit),
	garden = require(script.Parent:WaitForChild("GardenDances"))(kit),
	moscow = require(script.Parent:WaitForChild("MoscowDances"))(kit),
	abyss = require(script.Parent:WaitForChild("AbyssDances"))(kit),
	village = require(script.Parent:WaitForChild("VillageDances"))(kit),
	attic = require(script.Parent:WaitForChild("AtticDances"))(kit),
	mine = require(script.Parent:WaitForChild("MineDances"))(kit),
	aul = require(script.Parent:WaitForChild("AulDances"))(kit),
	iceport = require(script.Parent:WaitForChild("PortDances"))(kit),
	volcano = require(script.Parent:WaitForChild("VolcanoDances"))(kit),
	airport = require(script.Parent:WaitForChild("AirportDances"))(kit),
	lunapark = require(script.Parent:WaitForChild("LunaDances"))(kit),
}

function Dances.get(id: string): Show
	return (byLevel[Level.id] or shows)[id] or common
end

-- Возвращает функцию, которая ставит персонажа в позу. Ноги модели стоят в model.WorldPivot.
function Dances.rig(model: Model, show: Show, stage: CFrame): (t: number) -> Pose
	local base = model.WorldPivot
	local parts = {}
	local extraAt: Vector3? = nil
	local byName: { [string]: { at: Vector3, size: Vector3 } } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local rest = base:ToObjectSpace(d.CFrame)
			table.insert(parts, { part = d, rest = rest, group = (show.groups and show.groups[d.Name]) or GROUPS[d.Name] })
			if parts[#parts].group == "extra" then
				extraAt = rest.Position
			end
			-- Голова или рука может быть из многих деталей: берём общую коробку.
			local low, high = rest.Position - d.Size / 2, rest.Position + d.Size / 2
			local known = byName[d.Name]
			if known then
				low, high = low:Min(known.at - known.size / 2), high:Max(known.at + known.size / 2)
			end
			byName[d.Name] = { at = (low + high) / 2, size = high - low }
		end
	end

	-- Ноги отдельно не названы: узнаём их по месту. Нужны обе, иначе это не ноги.
	local tall = 0
	for _, p in parts do
		tall = math.max(tall, p.rest.Y + p.part.Size.Y / 2)
	end
	local legs: { [string]: { any } } = { legL = {}, legR = {} }
	for _, p in parts do
		if not p.group and p.part.Transparency < 1 then
			local r, u, l, s = p.rest.RightVector, p.rest.UpVector, p.rest.LookVector, p.part.Size
			local half = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
			local top = p.rest.Y + (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
			local side = Gait.side(p.rest.X, half, top, tall)
			if side then
				table.insert(legs[side], { p = p, top = top })
			end
		end
	end
	local walks = #legs.legL > 0 and #legs.legR > 0

	-- Вокруг каких точек крутятся части: шея, плечи, петля крышки.
	local joint: { [string]: Vector3 } = {}
	if extraAt then
		joint.extra = extraAt
	end
	local head, left, right, lid = byName.Head, byName.Arm_L, byName.Arm_R, byName.Lid
	if head then
		joint.head = head.at - Vector3.new(0, head.size.Y * 0.45, 0)
	end
	if left and right then
		-- Плечи на одной высоте, чтобы руки и груз двигались вместе.
		local y = math.max(left.at.Y + left.size.Y * 0.4, right.at.Y + right.size.Y * 0.4)
		if math.abs(left.at.Y - right.at.Y) > 0.45 then
			-- Одна рука в модели уже поднята: плечо там, где кончается опущенная.
			local low = if left.at.Y < right.at.Y then left else right
			y = low.at.Y + low.size.Y * 0.4
		end
		local z = math.max(left.at.Z + left.size.Z * 0.35, right.at.Z + right.size.Z * 0.35)
		joint.armL = Vector3.new(left.at.X * 0.7, y, z)
		joint.armR = Vector3.new(right.at.X * 0.7, y, z)
		joint.prop = Vector3.new(0, y, z)
	end
	-- Крылья машут от спины.
	for name, wing in { wingL = byName.Wing_L or false, wingR = byName.Wing_R or false } :: { [string]: any } do
		if wing then
			joint[name] = Vector3.new(0, wing.at.Y, wing.at.Z)
		end
	end
	if lid then
		joint.lid = lid.at + Vector3.new(0, -lid.size.Y * 0.4, lid.size.Z * 0.45)
	end

	if walks then
		for side, list in legs do
			local x, z, hip = 0, 0, 0
			for _, leg in list do
				leg.p.group = side
				x, z, hip = x + leg.p.rest.X / #list, z + leg.p.rest.Z / #list, math.max(hip, leg.top)
			end
			joint[side] = Vector3.new(x, hip, z)
		end
	end

	local function around(name: string, pose: CFrame?): CFrame
		local at = joint[name]
		if not pose then
			return CFrame.identity
		end
		return if at then CFrame.new(at) * pose * CFrame.new(-at) else pose
	end

	-- Шаг считаем по тому, сколько персонаж прошёл с прошлого кадра. В прыжке и стоя ноги спокойны.
	local before: { t: number, at: Vector3 }? = nil
	local phase, power = 0, 0
	local function step(t: number, root: CFrame): (CFrame?, CFrame?)
		if not walks then
			return nil, nil
		end
		local at = root.Position
		if before and t > before.t then
			local dt = t - before.t
			local way = ((at - before.at) * Vector3.new(1, 0, 1)).Magnitude
			if way < 4 then
				phase += way * 6.4 / math.max(tall, 1)
				local want = if at.Y - stage.Y > tall * 0.3 then 0 else math.clamp(way / dt / tall, 0, 1)
				power += (want - power) * (1 - math.exp(-10 * dt))
			end
		else
			power = 0
		end
		before = { t = t, at = at }
		if power < 0.02 then
			return nil, nil
		end
		local g = Gait.pose(phase, power, true)
		return CFrame.new(0, g.liftL * tall, 0) * CFrame.Angles(g.legL, 0, 0), CFrame.new(0, g.liftR * tall, 0) * CFrame.Angles(g.legR, 0, 0)
	end

	return function(t: number): Pose
		local pose = show.dance(t, math.max(t - START, 0) / show.beat)
		local root = stage * pose.root
		local prop = around("prop", pose.prop)
		local legL, legR = pose.legL, pose.legR
		if not legL then
			legL, legR = step(t, root)
		end
		local groups = {
			head = around("head", pose.head),
			armL = around("armL", pose.armL),
			armR = around("armR", pose.armR),
			prop = prop,
			lid = prop * around("lid", pose.lid),
			peek = prop * around("peek", pose.peek),
			cable = around("cable", pose.cable),
			legL = around("legL", legL),
			legR = around("legR", legR),
			wingL = around("wingL", pose.wingL),
			wingR = around("wingR", pose.wingR),
			extra = prop * around("extra", pose.extra),
		}
		for _, p in parts do
			local group = p.group and groups[p.group]
			p.part.CFrame = if group then root * group * p.rest else root * p.rest
		end
		return pose
	end
end

Dances.start = START

return Dances
