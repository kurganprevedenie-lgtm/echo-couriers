-- У точки доставки: дверь по теме карты и получатель. Он ждёт и машет, ловит посылку и радуется, летит конфетти.
-- Только картинка, не твёрдое. Места выбирает src/shared/Doorstep.luau. Дверь и получатель строятся один раз на поездку.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Riders = require(Shared:WaitForChild("Riders"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Places = require(Shared:WaitForChild("Doorstep"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))

local Doorstep = {}

local M = Enum.Material
local rgb, turn, move = Color3.fromRGB, CFrame.Angles, CFrame.new
local pi = math.pi
local HEIGHT, WIDTH = 4.4, 4.4 -- рост получателя: чуть меньше водителя, чтобы не путать
local HINGE = Vector3.new(-1.25, 0, -0.3) -- петли двери
local FLY = 0.55 -- сколько секунд летит посылка

-- Двери. Лицо в -Z, порог на y = 0. Группа door открывается, когда посылку поймали.
local function basic(k, o)
	k.box(0, 2.35, 0.1, 3.7, 4.7, 0.5, o.frame)
	k.box(0, 2.05, -0.12, 2.7, 4.1, 0.3, o.inside or rgb(255, 226, 150), nil, M.Neon)
	k.g("door")
	k.box(0, 2.05, -0.32, 2.6, 4, 0.26, o.door)
	k.egg(0.9, 2, -0.52, 0.32, 0.32, 0.32, o.knob or rgb(255, 210, 90))
	k.g("body")
	k.box(0, 0.35, -1.9, 3, 0.1, 1.7, o.mat) -- коврик
end
local DOORS = {}
function DOORS.dock(k)
	basic(k, { frame = rgb(110, 130, 175), door = rgb(235, 240, 250), mat = rgb(255, 154, 53), inside = rgb(120, 230, 255) })
	k.both(function(s) k.box(s * 1.95, 2.35, -0.1, 0.22, 4.7, 0.5, rgb(90, 220, 255), nil, M.Neon) end)
	k.box(0, 4.95, -0.4, 4.2, 0.5, 1.2, rgb(255, 154, 53))
	k.g("door")
	k.tube(0, 2.9, -0.44, 0.14, 1.2, 1.2, rgb(60, 80, 130), turn(0, pi / 2, 0))
	k.tube(0, 2.9, -0.48, 0.14, 0.9, 0.9, rgb(120, 225, 255), turn(0, pi / 2, 0), M.Neon)
	k.box(0, 1, -0.47, 2.6, 0.3, 0.06, rgb(255, 154, 53))
end
function DOORS.moscow(k)
	basic(k, { frame = rgb(232, 214, 180), door = rgb(45, 120, 105), mat = rgb(190, 60, 70) })
	k.box(0, 5, -0.6, 4.6, 0.35, 1.9, rgb(120, 60, 60))
	k.egg(0, 5.25, -0.6, 4.7, 0.75, 2, rgb(250, 252, 255)) -- снег на козырьке
	k.egg(-2.3, 0.4, -0.8, 1.5, 0.9, 1.3, rgb(250, 252, 255))
	k.egg(2.3, 0.3, -0.6, 1.1, 0.7, 1, rgb(250, 252, 255))
	k.egg(1.55, 4.1, -0.7, 0.55, 0.7, 0.55, rgb(255, 225, 140), nil, M.Neon)
	k.g("door")
	for _, y in { 1.1, 2.9 } do k.box(0, y, -0.47, 1.7, 1.2, 0.08, rgb(65, 150, 130)) end
end
function DOORS.garden(k)
	local wood = rgb(150, 100, 60)
	k.tube(0, 2.3, 0.15, 0.6, 5, 5, wood, turn(0, pi / 2, 0)) -- круглая дверь
	k.tube(0, 2.3, -0.08, 0.3, 4.1, 4.1, rgb(255, 226, 150), turn(0, pi / 2, 0), M.Neon)
	k.g("door")
	k.tube(0, 2.3, -0.3, 0.26, 4, 4, rgb(105, 185, 90), turn(0, pi / 2, 0))
	k.egg(1.2, 2.2, -0.5, 0.35, 0.35, 0.35, rgb(255, 210, 90))
	k.g("body")
	for i = 0, 6 do -- цветы по кругу
		local a = pi * i / 6
		k.egg(math.cos(a) * 2.5, 2.3 + math.sin(a) * 2.5, -0.2, 0.85, 0.85, 0.5, ({ rgb(255, 130, 175), rgb(255, 225, 110), rgb(255, 255, 255) })[i % 3 + 1])
	end
	k.box(0, 0.35, -1.9, 3, 0.1, 1.7, rgb(200, 160, 100))
end
function DOORS.abyss(k)
	local shell = rgb(255, 175, 165)
	basic(k, { frame = rgb(60, 110, 140), door = rgb(250, 205, 180), mat = rgb(110, 220, 210), inside = rgb(130, 250, 230), knob = rgb(255, 255, 255) })
	for i = -2, 2 do -- ракушка сверху
		k.egg(i * 0.85, 5.2 - math.abs(i) * 0.3, -0.1, 1, 1.9, 0.8, if i % 2 == 0 then shell else rgb(255, 215, 200), turn(0, 0, i * -0.35))
	end
	k.both(function(s)
		k.egg(s * 2.2, 1, -0.3, 0.5, 2, 0.5, rgb(70, 210, 160), turn(0, 0, s * -0.15))
		k.egg(s * 2.5, 0.4, -0.7, 0.9, 0.7, 0.8, rgb(255, 120, 140))
	end)
end
function DOORS.village(k)
	basic(k, { frame = rgb(245, 235, 215), door = rgb(90, 140, 200), mat = rgb(200, 90, 70) })
	k.box(-1.2, 5.2, -0.4, 3.2, 0.35, 1.9, rgb(185, 75, 55), turn(0, 0, 0.5)) -- крыша
	k.box(1.2, 5.2, -0.4, 3.2, 0.35, 1.9, rgb(205, 90, 65), turn(0, 0, -0.5))
	k.up(2.4, 0.5, -0.8, 0.9, 1, rgb(200, 110, 70)) -- горшок с цветком
	k.egg(2.4, 1.5, -0.8, 0.9, 0.9, 0.9, rgb(255, 205, 70))
	k.egg(2.4, 1.5, -1.2, 0.4, 0.4, 0.2, rgb(120, 75, 45))
	k.g("door")
	for x = -1, 1 do k.box(x * 0.8, 2.05, -0.47, 0.1, 3.8, 0.06, rgb(65, 110, 165)) end
end
function DOORS.kitchen(k)
	basic(k, { frame = rgb(200, 130, 75), door = rgb(235, 175, 105), mat = rgb(255, 245, 225), knob = rgb(230, 60, 80) }) -- печенье с глазурью
	for i = -3, 3 do k.egg(i * 0.62, 4.85 - (i % 2) * 0.12, -0.25, 0.8, 0.9, 0.75, rgb(255, 250, 245)) end
	k.both(function(s) k.egg(s * 1.85, 2.4, -0.15, 0.4, 0.4, 0.4, if s < 0 then rgb(110, 205, 255) else rgb(255, 130, 175)) k.egg(s * 1.85, 1.1, -0.15, 0.4, 0.4, 0.4, rgb(255, 210, 90)) end)
	k.g("door")
	for _, d in { { -0.6, 3 }, { 0.5, 1.2 }, { -0.4, 0.8 }, { 0.6, 3.3 } } do k.egg(d[1], d[2], -0.46, 0.45, 0.45, 0.16, rgb(95, 55, 35)) end
end

-- Конфетти без звука: что летит, цвета, размер, падает или всплывает
local CONFETTI = {
	dock = { { rgb(90, 220, 255), rgb(255, 154, 53), rgb(120, 255, 190) }, 0.55, -20 }, -- гайки и искры
	moscow = { { rgb(255, 255, 255), rgb(190, 225, 255), rgb(255, 120, 130) }, 0.6, -9 }, -- снежинки
	garden = { { rgb(255, 150, 195), rgb(255, 235, 130), rgb(150, 225, 120) }, 0.6, -8 }, -- лепестки
	abyss = { { rgb(170, 240, 255), rgb(255, 180, 170), rgb(120, 250, 220) }, 0.6, 7 }, -- пузыри
	village = { { rgb(255, 205, 70), rgb(240, 120, 80), rgb(150, 210, 90) }, 0.6, -14 }, -- зёрна и листья
	kitchen = { { rgb(255, 130, 175), rgb(110, 205, 255), rgb(255, 215, 90) }, 0.5, -16 }, -- посыпка
}

local folder = Instance.new("Folder")
folder.Name = "Doorstep"

type Scene = { key: string, door: any, doorAt: CFrame, actor: Model, animate: (t: number) -> any, at: Vector3, tall: number, pops: number }
local scene: Scene? = nil
local mode, since = "wait", 0 -- wait: ждёт, happy: посылка летит и поймана
local from = Vector3.zero
local parcel: { Part } = {}
local seen = 0

for i, look in { { Vector3.new(1.8, 1.5, 1.4), rgb(214, 160, 100) }, { Vector3.new(0.35, 1.54, 1.44), rgb(90, 220, 200) } } do
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = "Parcel", look[1], look[2], M.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	parcel[i] = p
end

-- Ждёт: переступает, крутит головой и машет рукой. Поймал: прыгает, руки вверх.
local function dance(t: number, _b: number): any
	local k = t * 1.9
	if mode == "happy" and since > FLY then
		local up = math.abs(math.sin((since - FLY) * 9))
		return { root = move(0, up * 1.1, 0) * turn(0, math.sin((since - FLY) * 5) * 0.35, 0), head = turn(-0.15, 0, 0), armL = turn(2.5, 0, 0), armR = turn(2.5, 0, 0), wingL = turn(0, 0, up * 0.7), wingR = turn(0, 0, -up * 0.7) }
	end
	local wave = math.sin(t * 9) * 0.35
	return {
		root = move(0, math.abs(math.sin(k * 1.6)) * 0.22, 0) * turn(0, math.sin(k) * 0.1, math.sin(k * 1.6) * 0.05),
		head = turn(0, math.sin(k * 0.7) * 0.2, math.sin(k) * 0.06),
		armR = turn(2.6, 0, wave), wingL = turn(0, 0, wave), wingR = turn(0, 0, -wave),
	}
end

function Doorstep.hide()
	folder:ClearAllChildren()
	folder.Parent = nil
	scene = nil
end

-- Новая поездка. Та же поездка заново: дверь и получатель остаются на месте.
function Doorstep.show(parent: Instance, index: number)
	mode, since = "wait", 0
	for _, p in parcel do
		p.Parent = nil
	end
	local key = `{Level.id} {index}`
	if scene and scene.key == key then
		folder.Parent = parent
		return
	end
	Doorstep.hide()
	local route = Level.routes[index]
	local spot = Places.find(Level, index)
	local door = PetModel.make("Door", DOORS[Level.id] or DOORS.dock)
	door.pivots = { door = HINGE }
	for _, piece in door.pieces do
		piece.part.CastShadow = false
	end
	door.model.Parent = folder
	local size = Riders.get(route.id).size
	local actor = Cutscene.actor(route.id, index, HEIGHT * size, WIDTH * size)
	for _, p in actor:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanQuery, p.CanTouch, p.CastShadow = false, false, false
		end
	end
	actor.Parent = folder
	local _, box = actor:GetBoundingBox()
	-- Площадка чуть выше пола, поэтому и ноги, и порог выше.
	local groups = Dances.get(route.id).groups
	scene = {
		key = key, door = door, doorAt = move(spot.doorX, 0.05, spot.doorZ) * turn(0, spot.doorYaw, 0),
		actor = actor, at = Vector3.new(spot.x, 0.3, spot.z), tall = box.Y, pops = 0,
		animate = Dances.rig(actor, { beat = 1, sounds = {}, colors = {}, groups = groups, dance = dance }, move(spot.x, 0.3, spot.z) * turn(0, spot.yaw, 0)),
	}
	local s = scene :: Scene
	PetModel.place(door, s.doorAt, {})
	s.animate(0)
	folder.Parent = parent
end

-- Посылка полетела. car: где машина.
function Doorstep.deliver(car: Vector3)
	if scene then
		mode, since, from = "happy", 0, car + Vector3.new(0, 3, 0)
		scene.pops = 0
		for _, p in parcel do
			p.Parent = folder
		end
	end
end

local function confetti(s: Scene)
	local look = CONFETTI[Level.id] or CONFETTI.dock
	for _, color in look[1] do
		local spot = Instance.new("Part")
		spot.Name = "Confetti"
		spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch, spot.Transparency = true, false, false, false, 1
		spot.Size, spot.Position = Vector3.one * 0.2, s.at + Vector3.new(0, s.tall, 0)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(color)
		e.Size = NumberSequence.new(look[2], look[2] * 0.5)
		e.Lifetime, e.Speed = NumberRange.new(0.8, 1.5), NumberRange.new(9, 17)
		e.SpreadAngle, e.Acceleration = Vector2.new(60, 60), Vector3.new(0, look[3], 0)
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-200, 200)
		e.Enabled = false
		e.Parent = spot
		spot.Parent = folder
		e:Emit(14)
		task.delay(1.6, spot.Destroy, spot)
	end
end

-- focus: куда смотрит камера. Далеко от неё получатель стоит спокойно: телефону легче.
function Doorstep.update(dt: number, focus: Vector3, cheering: boolean)
	local s = scene
	if not s or not folder.Parent then
		return
	end
	if mode == "happy" and cheering then
		since += dt
		local k = math.min(since / FLY, 1)
		local hands = s.at + Vector3.new(0, s.tall + 0.9 + (if k == 1 then math.abs(math.sin((since - FLY) * 9)) * 1.1 else 0), 0)
		local place = from:Lerp(hands, k) + Vector3.new(0, math.sin(k * pi) * 4, 0)
		for _, p in parcel do
			p.CFrame = CFrame.new(place) * turn(0, k * 7, 0) * turn(k * pi * 2, 0, 0)
		end
		if k == 1 and s.pops == 0 then
			s.pops = 1
			confetti(s)
		end
		PetModel.place(s.door, s.doorAt, { door = turn(0, math.clamp((since - FLY) * 5, 0, 1) * 1.6, 0) })
	end
	seen += dt
	if mode == "happy" or (focus - s.at).Magnitude < 75 then
		s.animate(seen)
	end
end

Doorstep.DOORS = DOORS
return Doorstep
