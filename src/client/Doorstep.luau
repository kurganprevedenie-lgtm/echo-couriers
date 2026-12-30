-- У точки доставки: дверь по теме карты и получатель. Он ждёт у двери, выходит навстречу машине и машет, ловит посылку и радуется, летит конфетти.
-- Только картинка, не твёрдое. Места выбирает src/shared/Doorstep.luau. Дверь и получатель строятся один раз на поездку.
-- Вечером у двери горит тёплый фонарь.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Gait = require(Shared:WaitForChild("Gait"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local Riders = require(Shared:WaitForChild("Riders"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local DoorModel = require(Shared:WaitForChild("DoorModel"))
local Places = require(Shared:WaitForChild("Doorstep"))
local Porch = require(Shared:WaitForChild("Porch"))
local PorchView = require(script.Parent:WaitForChild("PorchView"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))

local Doorstep = {}

local M = Enum.Material
local rgb, turn, move = Color3.fromRGB, CFrame.Angles, CFrame.new
local pi = math.pi
local HEIGHT, WIDTH = 4.4, 4.4 -- рост получателя: чуть меньше водителя, чтобы не путать
local MEET, WALK = 34, 1.1 -- с какого расстояния идёт навстречу и сколько секунд
local FLY = 0.55 -- сколько секунд летит посылка

-- Конфетти без звука: что летит, цвета, размер, падает или всплывает
local CONFETTI = {
	dock = { { rgb(90, 220, 255), rgb(255, 154, 53), rgb(120, 255, 190) }, 0.55, -20 }, -- гайки и искры
	moscow = { { rgb(255, 255, 255), rgb(190, 225, 255), rgb(255, 120, 130) }, 0.6, -9 }, -- снежинки
	garden = { { rgb(255, 150, 195), rgb(255, 235, 130), rgb(150, 225, 120) }, 0.6, -8 }, -- лепестки
	abyss = { { rgb(170, 240, 255), rgb(255, 180, 170), rgb(120, 250, 220) }, 0.6, 7 }, -- пузыри
	village = { { rgb(255, 205, 70), rgb(240, 120, 80), rgb(150, 210, 90) }, 0.6, -14 }, -- зёрна и листья
	kitchen = { { rgb(255, 130, 175), rgb(110, 205, 255), rgb(255, 215, 90) }, 0.5, -16 }, -- посыпка
	attic = { { rgb(230, 90, 85), rgb(85, 175, 165), rgb(255, 210, 110) }, 0.6, -11 }, -- пуговицы и лоскутки
	mine = { { rgb(180, 120, 245), rgb(90, 225, 165), rgb(255, 110, 130) }, 0.55, -18 }, -- осколки самоцветов
	aul = { { rgb(255, 160, 70), rgb(250, 226, 110), rgb(206, 120, 190) }, 0.6, -9 }, -- лепестки и абрикосы
	iceport = { { rgb(255, 255, 255), rgb(150, 220, 250), rgb(255, 200, 90) }, 0.6, -9 }, -- снежинки и флажки
	volcano = { { rgb(255, 130, 60), rgb(255, 215, 90), rgb(120, 205, 120) }, 0.6, -10 }, -- лепестки и искры
	airport = { { rgb(255, 255, 255), rgb(110, 185, 245), rgb(255, 160, 80) }, 0.6, -9 }, -- перья и билетики
	lunapark = { { rgb(255, 212, 92), rgb(255, 146, 196), rgb(110, 224, 196) }, 0.6, -5 }, -- праздничное, падает медленно
}

local folder = Instance.new("Folder")
folder.Name = "Doorstep"

type Scene = { key: string, door: any, doorAt: CFrame, actor: Model, animate: (t: number) -> any, at: Vector3, tall: number, pops: number, lamp: PointLight, start: Vector3, out: number, yaw: number, face: FaceRig.Rig, joy: number, bored: number }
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
	local s = scene
	if s and s.out > 0 and s.out < 1 then -- идёт навстречу: ноги шагают сами (Dances.rig)
		local g = Gait.pose(s.out * 13, 1, false)
		return {
			root = move(0, g.bob, 0) * turn(0, 0, g.roll * 0.6), head = turn(g.nod, 0, 0),
			armL = turn(g.armL, 0, 0), armR = turn(g.armR, 0, 0),
		}
	end
	local k = t * 1.9
	if mode == "happy" and since > FLY then
		local j = Porch.joys[if s then s.joy else 1](since - FLY) -- радость по характеру
		local flap = 0.35 + math.sin(since * 12) * 0.35
		return {
			root = move(0, j.up, 0) * turn(j.lean, j.spin, j.side), head = turn(-0.15, 0, 0),
			armL = turn(j.arms, 0, j.wave), armR = turn(j.arms, 0, -j.wave), wingL = turn(0, 0, flap), wingR = turn(0, 0, -flap),
		}
	end
	if s and s.bored > Porch.BORED then -- заждался: ходит туда-сюда и поглядывает на дорогу
		local x, face, step = Porch.pace(s.bored)
		local g = Gait.pose(s.bored * 9, step, false)
		return {
			root = move(x, g.bob, 0) * turn(0, -face, g.roll * 0.6), head = turn(0, face * 0.7, 0),
			armL = turn(g.armL, 0, 0), armR = turn(if step < 0.4 then 2.4 else g.armR, 0, 0),
		}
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
	PorchView.hide()
end

-- Новая поездка. Та же поездка заново: дверь и получатель остаются на месте.
function Doorstep.show(parent: Instance, index: number)
	mode, since = "wait", 0
	if scene then
		scene.bored = 0
		PetModel.place(scene.door, scene.doorAt, {})
	end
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
	local door = DoorModel.new(Level.id)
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
	local face = FaceRig.new(actor)
	-- Сначала стоит у самой двери: на шаг перед ней.
	local start = Vector3.new(spot.doorX - math.sin(spot.doorYaw) * 1.3, 0.3, spot.doorZ - math.cos(spot.doorYaw) * 1.3)
	local bulb = Instance.new("Part")
	bulb.Name, bulb.Transparency, bulb.Size = "Lamp", 1, Vector3.one * 0.2
	bulb.Anchored, bulb.CanCollide, bulb.CanQuery, bulb.CanTouch, bulb.CastShadow = true, false, false, false, false
	bulb.Position = start + Vector3.new(0, 6, 0)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Shadows = rgb(255, 206, 140), 16, false
	lamp.Brightness = 0.4 + 1.6 * Daylight.dark(Level.id, (index - 1) / #Level.routes)
	lamp.Parent = bulb
	bulb.Parent = folder
	scene = {
		lamp = lamp, start = start, out = 0, yaw = spot.yaw,
		key = key, door = door, doorAt = move(spot.doorX, 0.05, spot.doorZ) * turn(0, spot.doorYaw, 0),
		actor = actor, at = Vector3.new(spot.x, 0.3, spot.z), tall = box.Y, pops = 0, face = face, joy = Porch.style(route.id), bored = 0,
		animate = Dances.rig(actor, { beat = 1, sounds = {}, colors = {}, groups = groups, dance = function(t, b)
			local pose = dance(t, b)
			local me = scene
			if me then
				local k = me.out * me.out * (3 - 2 * me.out)
				local at = me.start:Lerp(me.at, k)
				-- Идёт лицом туда, куда идёт, а в конце поворачивается к машине.
				local way = me.at - me.start
				local along = math.atan2(-way.X, -way.Z)
				local bend = (along - me.yaw + pi) % (2 * pi) - pi
				local face = me.yaw + bend * math.clamp(math.min(me.out * 6, (1 - me.out) * 4), 0, 1)
				pose.root = move(at.X, at.Y, at.Z) * turn(0, face, 0) * pose.root
			end
			return pose
		end }, CFrame.identity),
	}
	local s = scene :: Scene
	PetModel.place(door, s.doorAt, {})
	PorchView.show(folder, Level.id, index, route.name, spot)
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
		PetModel.place(s.door, s.doorAt, { door = turn(0, Porch.open(since - FLY) * 1.6, 0) })
	end
	seen += dt
	if s.out < 1 and (mode == "happy" or (focus - s.at).Magnitude < MEET) then
		s.out = math.min(s.out + dt / WALK * (if mode == "happy" then 3 else 1), 1) -- посылка уже летит: бегом
	end
	if mode == "happy" or (focus - s.at).Magnitude < 75 then
		if mode == "wait" and s.out >= 1 then
			s.bored += dt
		end
		s.animate(seen)
		PorchView.update(dt, if mode == "happy" then from else focus, if mode == "happy" then since - FLY else -1)
		FaceRig.update(s.face, seen, 1, if mode == "happy" and since > FLY then math.abs(math.sin(since * 9)) else 0) -- моргает, а поймал: смеётся
	end
end

return Doorstep
