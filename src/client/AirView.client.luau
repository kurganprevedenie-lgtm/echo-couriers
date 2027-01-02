-- Воздух карт (klarik9107): пыльца, пепел, планктон, дымка и брызги прибоя. Частицы считает видеокарта (ParticleEmitter).
-- Что где летает, решает src/shared/Motes.luau. Источник один на слой и ездит за камерой, поэтому карта любого размера стоит одинаково.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Motes = require(Shared:WaitForChild("Motes"))
local Waters = require(Shared:WaitForChild("Waters"))
local Pace = require(Shared:WaitForChild("Pace"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local LOOK = { spark = "rbxasset://textures/particles/sparkles_main.dds", smoke = "rbxasset://textures/particles/smoke_main.dds" }
local WIDE, DEEP = 110, 84 -- чуть больше того, что видит камера
local folder = Instance.new("Folder")
folder.Name = "AirView"
type Layer = { part: Part, emitter: ParticleEmitter, mote: Motes.Mote }
local layers: { Layer } = {}
local spray: Layer? = nil
local id, check = "", 0
local pace = Pace.new()

local function layer(mote: Motes.Mote, size: Vector3): Layer
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Air", size, 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture = LOOK[mote.look]
	local a, b = mote.color[1], mote.color[2]
	e.Color = ColorSequence.new(Color3.fromRGB(a[1], a[2], a[3]), Color3.fromRGB(b[1], b[2], b[3]))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, mote.size * 0.4), NumberSequenceKeypoint.new(0.4, mote.size), NumberSequenceKeypoint.new(1, mote.size * 0.5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, mote.see), NumberSequenceKeypoint.new(0.75, mote.see), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Speed = NumberRange.new(mote.life * 0.7, mote.life), NumberRange.new(mote.speed * 0.4, mote.speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-20, 20)
	e.Acceleration = Vector3.new(mote.wind * 0.3, mote.rise, mote.wind * 0.12)
	e.LightEmission, e.LightInfluence = mote.glow, 1 - mote.glow
	e.Rate = mote.rate
	e.Parent = part
	part.Parent = folder
	return { part = part, emitter = e, mote = mote }
end

-- Брызги у берега: вылетают вверх и падают обратно.
local SPRAY: Motes.Mote = { look = "smoke", rate = 16, life = 1.1, size = 1.7, speed = 7, rise = -12, wind = 0, glow = 0.3, see = 0.55, low = 0, high = 1, color = { { 255, 255, 255 }, { 214, 240, 255 } } }

local function build()
	folder:ClearAllChildren()
	table.clear(layers)
	spray = nil
	id = Level.id
	for _, mote in Motes.maps[id] or {} do
		table.insert(layers, layer(mote, Vector3.new(WIDE, mote.high - mote.low, DEEP)))
	end
	if Waters.sea[id] then
		local s = layer(SPRAY, Vector3.new(60, 0.4, 5))
		s.emitter.SpreadAngle = Vector2.new(24, 24)
		spray = s
	end
end

RunService.RenderStepped:Connect(function(dt)
	local weak = Pace.feed(pace, dt)
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	if id ~= Level.id then
		build()
	end
	folder.Parent = workspace
	check -= dt
	if check > 0 then
		return
	end
	check = 0.15
	local cam = workspace.CurrentCamera.CFrame
	local at = cam.Position
	if cam.LookVector.Y < -0.1 then
		at += cam.LookVector * (at.Y / -cam.LookVector.Y)
	end
	if math.abs(at.X) > 300 or math.abs(at.Z) > 300 then
		return -- сцена с персонажем
	end
	local quiet = calm()
	for _, l in layers do
		l.part.CFrame = CFrame.new(at.X, (l.mote.low + l.mote.high) / 2, at.Z - 8)
		l.emitter.Rate = Motes.rate(l.mote, weak, quiet)
	end
	local s, sea = spray, Waters.sea[id]
	if s and sea then
		local edge = Level.size / 2 + sea.shore
		local gx, gz = edge - math.abs(at.X), edge - math.abs(at.Z)
		local side = gx < gz
		s.part.CFrame = if side then CFrame.new(math.sign(at.X) * edge, sea.y, at.Z) * CFrame.Angles(0, math.pi / 2, 0) else CFrame.new(at.X, sea.y, math.sign(at.Z) * edge)
		s.emitter.Rate = if math.min(gx, gz) < 70 then Motes.rate(s.mote, weak, quiet) else 0
	end
end)
