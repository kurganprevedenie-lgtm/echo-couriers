-- Всё, что видно вокруг машины: тень, пыль, следы шин, полосы рывка, искры, свечение под эхом, фары и стоп-сигналы.
-- Только картинка. Как машина наклоняется, считает CarMotion.luau, двигает детали SkinFollow.client.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMotion = require(Shared:WaitForChild("CarMotion"))

local CarLook = {}
local rgb = Color3.fromRGB
local SHADE = rgb(12, 14, 26)
local GROUND = -1.2 -- чуть выше дорог всех карт: центр робота на 1.5 studs над полом
local SMOKE, SPARKLE = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"

-- Что летит из-под колёс: картинка, цвет, размер, как быстро поднимается, сколько в секунду
local DUST = {
	dock = { SPARKLE, rgb(120, 220, 255), 0.5, 2, 8 }, -- искорки станции
	moscow = { SMOKE, rgb(245, 250, 255), 1.5, 2, 16 }, -- снег
	garden = { SPARKLE, rgb(255, 160, 205), 0.7, 3, 10 }, -- лепестки
	abyss = { SPARKLE, rgb(170, 235, 255), 0.7, 7, 12 }, -- пузырьки
	village = { SMOKE, rgb(205, 165, 115), 1.7, 2, 16 }, -- пыль дороги
	kitchen = { SMOKE, rgb(255, 246, 225), 1.2, 2, 12 }, -- мука
	attic = { SMOKE, rgb(222, 208, 228), 1.4, 2, 12 }, -- пушистая чердачная пыль
	mine = { SPARKLE, rgb(200, 160, 255), 0.6, 3, 9 }, -- блёстки кристаллов
	aul = { SMOKE, rgb(226, 208, 176), 1.5, 2, 13 }, -- пыль горной дороги
	iceport = { SMOKE, rgb(238, 246, 255), 1.4, 3, 16 }, -- снежная пыль
	volcano = { SMOKE, rgb(240, 214, 160), 1.5, 2, 14 }, -- песок
	airport = { SMOKE, rgb(236, 242, 250), 1.2, 2, 12 }, -- лёгкая дымка
	lunapark = { SMOKE, rgb(222, 214, 246), 1.5, 4, 14 }, -- лунная пыль висит дольше
}
-- Непогода: брызги или снег вместо обычной пыли и какого цвета след от колёс
local WEATHER = {
	rain = { SPARKLE, rgb(205, 232, 255), 0.8, 7, 20, rgb(70, 92, 120) },
	snow = { SMOKE, rgb(248, 251, 255), 1.9, 4, 24, rgb(138, 160, 200) },
}
local TIRE = { moscow = rgb(120, 145, 185), kitchen = rgb(120, 85, 60), village = rgb(95, 65, 45), attic = rgb(78, 58, 74), mine = rgb(70, 68, 96), aul = rgb(150, 128, 98), iceport = rgb(96, 130, 180), volcano = rgb(150, 112, 78), airport = rgb(96, 106, 130), lunapark = rgb(112, 102, 156) }

type Lamps = { head: SpotLight, cone: Beam, tail: PointLight, trace: Beam }
export type Look = { shade: Weld, up: number, tilted: boolean, dust: ParticleEmitter, sparks: ParticleEmitter, skids: { Trail }, tracks: { Trail }, rolling: boolean, dashes: { Trail }, pieces: { Instance }, map: string, run: number, skid: boolean, dash: boolean, hurt: boolean, lamps: Lamps, lit: number, stop: boolean }
local motions: { [BasePart]: CarMotion.Motion } = setmetatable({}, { __mode = "k" }) :: any

-- Плоский круг на полу: тень или свечение.
local function disc(size: number, color: Color3, material: Enum.Material, transparency: number): Part
	local p = Instance.new("Part")
	p.Name = "Disc"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.04, size, size)
	p.Color, p.Material, p.Transparency = color, material, transparency
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
	return p
end

-- Круг едет вместе с роботом. Лежит в отдельной папке: Costume.client.luau прячет детали, лежащие прямо в роботе.
local function under(root: BasePart, p: Part): Folder
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, p
	weld.C0 = CFrame.new(0, GROUND, 0) * CFrame.Angles(0, 0, math.pi / 2)
	weld.Parent = p
	local folder = Instance.new("Folder")
	folder.Name = "Ground"
	p.Parent = folder
	folder.Parent = root
	return folder
end

-- Тень питомца: двигает её PetFollow.client.luau.
function CarLook.shade(parent: Instance, size: number): Part
	local p = disc(size, SHADE, Enum.Material.SmoothPlastic, 0.66)
	p.Anchored = true
	p.Parent = parent
	return p
end

-- Под эхом такая же тень, как под своей машиной.
function CarLook.echo(root: BasePart)
	under(root, disc(5.8, SHADE, Enum.Material.SmoothPlastic, 0.62))
end

-- Мягкая полоса света на полу. Ось X крепления смотрит вперёд, ось Y вбок: по ней идёт ширина полосы.
local function glow(a: Attachment, b: Attachment, wide0: number, wide1: number, color: Color3): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Width0, beam.Width1, beam.Segments = wide0, wide1, 1
	beam.FaceCamera, beam.LightEmission, beam.LightInfluence = false, 1, 0
	beam.Color = ColorSequence.new(color)
	beam.Transparency = NumberSequence.new(1)
	beam.Enabled = false
	return beam
end

-- Вечером у эхо тоже горят фары, слабее своих: издалека видно, кто едет навстречу. Только рисунок на дороге.
local echoLamps: { [BasePart]: { beam: Beam, lit: number } } = setmetatable({}, { __mode = "k" }) :: any
function CarLook.echoLights(root: BasePart, dark: number)
	local lamp = echoLamps[root]
	if not lamp then
		local flat = CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.pi / 2, 0, 0)
		local ends = {}
		for i, z in { -1.8, -11 } do
			local a = Instance.new("Attachment")
			a.CFrame = CFrame.new(0, GROUND + 0.05, z) * flat
			a.Parent = root
			ends[i] = a
		end
		local beam = glow(ends[1], ends[2], 2.4, 6.5, rgb(255, 214, 150))
		beam.Parent = root
		lamp = { beam = beam, lit = 0 }
		echoLamps[root] = lamp
	end
	local lit = if dark < 0.3 then 0 else math.floor(dark * 10 + 0.5) / 10
	if lit ~= lamp.lit then
		lamp.lit = lit
		lamp.beam.Enabled = lit > 0
		lamp.beam.Transparency = NumberSequence.new(1 - 0.3 * lit, 1)
	end
end

function CarLook.new(root: BasePart): Look
	local shade = under(root, disc(5.8, SHADE, Enum.Material.SmoothPlastic, 0.62))
	local pieces: { Instance } = { shade }
	local function at(x: number, y: number, z: number): Attachment
		local a = Instance.new("Attachment")
		a.Position = Vector3.new(x, y, z)
		a.Parent = root
		table.insert(pieces, a)
		return a
	end
	local function trail(a: Attachment, b: Attachment, flat: boolean, life: number): Trail
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a, b
		t.FaceCamera = not flat
		t.Lifetime, t.MinLength, t.Enabled = life, 0.3, false
		t.Parent = root
		table.insert(pieces, t)
		return t
	end
	local skids, tracks, dashes = {}, {}, {}
	for i, s in { -1, 1 } do
		local mark = trail(at(s * 1.5, GROUND + 0.03, 1.7), at(s * 2, GROUND + 0.03, 1.7), true, 1.1)
		mark.Transparency = NumberSequence.new(0.45, 1)
		skids[i] = mark
		local track = trail(at(s * 1.45, GROUND + 0.02, 1.9), at(s * 1.85, GROUND + 0.02, 1.9), true, 2.6) -- колея на мокром и на снегу
		track.Transparency = NumberSequence.new(0.55, 1)
		tracks[i] = track
		for j, y in { -0.4, 1.4 } do
			local line = trail(at(s * (2.5 + j * 0.3), y, 1), at(s * (2.5 + j * 0.3), y + 0.22, 1), false, 0.28)
			line.Color = ColorSequence.new(rgb(255, 255, 255), rgb(140, 225, 255))
			line.Transparency = NumberSequence.new(0.25, 1)
			line.LightEmission = 0.6
			table.insert(dashes, line)
		end
	end
	local function emitter(place: Attachment, texture: string): ParticleEmitter
		local e = Instance.new("ParticleEmitter")
		e.Texture = texture
		e.Rate = 0
		e.Parent = place
		return e
	end
	local dust = emitter(at(0, -1, 2.2), SMOKE)
	dust.Lifetime = NumberRange.new(0.35, 0.65)
	dust.Transparency = NumberSequence.new(0.45, 1)
	dust.SpreadAngle = Vector2.new(50, 50)
	local sparks = emitter(at(0, 0.6, -1.8), SPARKLE)
	sparks.Color = ColorSequence.new(rgb(255, 240, 150), rgb(255, 130, 60))
	sparks.Size = NumberSequence.new(0.7, 0)
	sparks.Lifetime = NumberRange.new(0.25, 0.5)
	sparks.Speed = NumberRange.new(6, 11)
	sparks.SpreadAngle = Vector2.new(70, 70)
	sparks.LightEmission = 0.8
	-- Фары: настоящий свет вперёд и видимый конус на дороге. Сзади красные огни, при торможении ярче.
	local flat = CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.pi / 2, 0, 0) -- ось X вперёд, ширина полосы вдоль пола
	local function lamp(z: number, y: number): Attachment
		local a = at(0, y, z)
		a.CFrame = CFrame.new(0, y, z) * flat
		return a
	end
	local head = Instance.new("SpotLight")
	head.Face, head.Angle, head.Range, head.Brightness, head.Shadows = Enum.NormalId.Front, 75, 40, 0, false
	head.Color = rgb(255, 238, 200)
	local nose = at(0, 1.6, -1.6)
	nose.CFrame = CFrame.new(0, 1.6, -1.6) * CFrame.Angles(-0.16, 0, 0) -- чуть вниз, на дорогу
	head.Parent = nose
	local cone = glow(lamp(-1.8, GROUND + 0.06), lamp(-17, GROUND + 0.06), 2.6, 11, head.Color)
	cone.Parent = root
	local tail = Instance.new("PointLight")
	tail.Color, tail.Range, tail.Brightness, tail.Shadows = rgb(255, 60, 50), 8, 0, false
	tail.Parent = at(0, 0.2, 3)
	local trace = glow(lamp(2.2, GROUND + 0.05), lamp(6, GROUND + 0.05), 3.4, 4.6, tail.Color)
	trace.Parent = root
	table.insert(pieces, cone)
	table.insert(pieces, trace)
	return { lamps = { head = head, cone = cone, tail = tail, trace = trace }, lit = -1, stop = false, shade = shade:FindFirstChildWhichIsA("Weld", true) :: Weld, up = 0, tilted = false, dust = dust, sparks = sparks, skids = skids, tracks = tracks, rolling = false, dashes = dashes, pieces = pieces, map = "", run = -1, skid = false, dash = false, hurt = false }
end

function CarLook.clear(look: Look)
	for _, piece in look.pieces do
		piece:Destroy()
	end
end

-- dark: насколько темно, 0..1. weak: слабый телефон, настоящий свет не включаем, остаётся рисунок на дороге.
function CarLook.lights(look: Look, motion: CarMotion.Motion, dark: number, weak: boolean)
	local lit = if dark < 0.3 then 0 else math.floor(dark * 20 + 0.5) / 20
	local stop = CarMotion.stopping(motion)
	local key = lit + (if weak then 10 else 0)
	if key == look.lit and stop == look.stop then
		return
	end
	look.lit, look.stop = key, stop
	local l = look.lamps
	l.head.Enabled = lit > 0 and not weak
	l.head.Brightness = lit * 3.4
	l.cone.Enabled = lit > 0
	l.cone.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - 0.42 * lit), NumberSequenceKeypoint.new(0.35, 1 - 0.2 * lit), NumberSequenceKeypoint.new(1, 1) })
	local red = if stop then 1 else lit * 0.35
	l.tail.Enabled = lit > 0 and not weak -- днём хватает рисунка на дороге
	l.tail.Brightness = red * 1.3
	l.trace.Enabled = red > 0
	l.trace.Transparency = NumberSequence.new(1 - 0.5 * red, 1)
end

-- Свойства меняем только когда правда изменились: телефону легче.
function CarLook.update(look: Look, motion: CarMotion.Motion, map: string, fall: string?)
	local storm = if fall then WEATHER[fall] else nil
	local kind = storm or DUST[map] or DUST.dock
	if look.map ~= map .. (fall or "") then
		look.map = map .. (fall or "")
		look.run = -1 -- частицы теперь другие, сколько их, посчитаем заново
		if storm then
			for _, track in look.tracks do
				track.Color = ColorSequence.new(storm[6])
			end
		end
		look.dust.Texture = kind[1]
		look.dust.Color = ColorSequence.new(kind[2])
		look.dust.Size = NumberSequence.new(kind[3] * 0.4, kind[3])
		look.dust.Speed = NumberRange.new(kind[4] * 0.5, kind[4])
		for _, mark in look.skids do
			mark.Color = ColorSequence.new(TIRE[map] or rgb(24, 26, 38))
		end
	end
	-- Подлетела над кратером или гейзером: тень остаётся на полу, пыли и следов в воздухе нет.
	local root = look.shade.Part0
	local up = if root then math.max(math.floor((root.Position.Y - 1.6) * 8) / 8, 0) else 0
	local tilted = root ~= nil and root.CFrame.UpVector.Y < 0.995 -- танцует: тень всё равно лежит ровно
	if up ~= look.up or tilted or look.tilted then
		look.up, look.tilted = up, tilted
		look.shade.C0 = (if root then root.CFrame:ToObjectSpace(CFrame.new(root.Position) * CFrame.Angles(0, motion.yaw, 0)) else CFrame.identity) * CFrame.new(0, GROUND - up, 0) * CFrame.Angles(0, 0, math.pi / 2)
		if look.shade.Part1 then
			local size = 5.8 - math.min(up * 0.2, 2.6)
			look.shade.Part1.Size = Vector3.new(0.04, size, size)
		end
	end
	local skid = motion.skid and up < 0.6
	local run = if up >= 0.6 then 0 elseif skid then 2 elseif motion.speed > 12 then 1 else 0
	if run ~= look.run then
		look.run = run
		look.dust.Rate = kind[5] * run
	end
	local rolling = storm ~= nil and run > 0
	if rolling ~= look.rolling then
		look.rolling = rolling
		for _, track in look.tracks do
			track.Enabled = rolling
		end
	end
	if skid ~= look.skid then
		look.skid = skid
		for _, mark in look.skids do
			mark.Enabled = look.skid
		end
	end
	local dash = CarMotion.dashing(motion)
	if dash ~= look.dash then
		look.dash = dash
		for _, line in look.dashes do
			line.Enabled = dash
		end
	end
	local hurt = motion.crashes >= 3
	if hurt ~= look.hurt then
		look.hurt = hurt
		look.sparks.Rate = if hurt then 9 else 0
	end
end

-- Одно и то же движение нужно машине, персонажу и эффектам: считаем один раз за кадр.
function CarLook.motion(root: BasePart, dt: number): CarMotion.Motion
	local frame = root.CFrame
	local look = frame.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	local m = motions[root]
	if not m then
		m = CarMotion.new(frame.X, frame.Z, yaw)
		motions[root] = m
	end
	CarMotion.step(m, frame.X, frame.Z, yaw, dt)
	return m
end

-- Поклон эха при встрече: считает EchoView.client.luau, наклоняет персонажа Costume.client.luau.
local bows: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any
function CarLook.setBow(root: BasePart, pitch: number)
	bows[root] = pitch
end
function CarLook.bow(root: BasePart): number
	return bows[root] or 0
end

-- Кузов на пружинах: SkinFollow.client.luau считает, водитель в Costume.client.luau подпрыгивает вместе с ним.
local lifts: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any
function CarLook.setLift(root: BasePart, y: number)
	lifts[root] = y
end
function CarLook.lift(root: BasePart): number
	return lifts[root] or 0
end

-- Трюк на рывке: считает DashView.client.luau. Поворот от пола под серединой машины, крутятся и машина, и водитель, и прокачка.
local stunts: { [BasePart]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
function CarLook.setStunt(root: BasePart, turned: CFrame)
	stunts[root] = turned
end
function CarLook.stunt(root: BasePart): CFrame
	return stunts[root] or CFrame.identity
end

function CarLook.tilt(root: BasePart): CFrame
	local m = motions[root]
	return if m then CFrame.Angles(m.pitch, 0, m.roll) else CFrame.identity
end

return CarLook
