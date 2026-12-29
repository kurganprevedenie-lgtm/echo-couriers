-- Точка доставки: столб света, волны по полу, крутящееся кольцо и парящая посылка.
-- И длинная зелёная стрелка от машины к ней. Только картинка: на езду не влияет.
export type Look = { Color: Color3, Material: Enum.Material }

local Checkpoint = {}

local MINT, SKY = Color3.fromRGB(80, 255, 170), Color3.fromRGB(110, 215, 255)
local DASHES = 12

local model = Instance.new("Model")
model.Name = "Checkpoint"

local function part(size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = size
	p.Color = color
	p.Material = material
	p.Parent = model
	return p
end

-- Столб света: внизу яркий, кверху тает.
local base = part(Vector3.new(26, 0.05, 26), MINT, Enum.Material.SmoothPlastic)
base.Transparency = 1
local bottom = Instance.new("Attachment")
bottom.Parent = base
local top = Instance.new("Attachment")
top.Position = Vector3.new(0, 20, 0)
top.Parent = base
for _, width in { 8, 4 } do
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = bottom, top
	beam.Width0, beam.Width1 = width, width * 1.25
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Color = ColorSequence.new(MINT, SKY)
	beam.Transparency = NumberSequence.new(0.6, 1)
	beam.Parent = base
end

-- Волны расходятся по полу, как круги на воде.
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Top
gui.CanvasSize = Vector2.new(520, 520)
gui.LightInfluence = 0
gui.Parent = base
local waves: { { frame: Frame, line: UIStroke } } = {}
for i = 1, 3 do
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundTransparency = 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	local line = Instance.new("UIStroke")
	line.Color = MINT
	line.Parent = frame
	frame.Parent = gui
	waves[i] = { frame = frame, line = line }
end

local dashes: { Part } = {}
for i = 1, DASHES do
	dashes[i] = part(Vector3.new(1.5, 0.15, 0.35), if i % 2 == 0 then MINT else SKY, Enum.Material.Neon)
end

-- Посылка с лентой.
local box = part(Vector3.new(2.6, 2.2, 2.6), Color3.fromRGB(255, 176, 84), Enum.Material.SmoothPlastic)
local ribbons = {
	part(Vector3.new(0.6, 2.3, 2.7), Color3.fromRGB(255, 245, 215), Enum.Material.SmoothPlastic),
	part(Vector3.new(2.7, 2.3, 0.6), Color3.fromRGB(255, 245, 215), Enum.Material.SmoothPlastic),
}

local sparks = Instance.new("ParticleEmitter")
sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
sparks.Color = ColorSequence.new(MINT, SKY)
sparks.LightEmission = 1
sparks.Size = NumberSequence.new(0.7, 0)
sparks.Lifetime = NumberRange.new(1.2, 2)
sparks.Speed = NumberRange.new(4, 8)
sparks.Rate = 12
sparks.EmissionDirection = Enum.NormalId.Top
local source = part(Vector3.new(7, 0.1, 7), MINT, Enum.Material.SmoothPlastic)
source.Transparency = 1
sparks.Parent = source

-- Стрелка: полоса и плоский наконечник из двух клиньев.
local GREEN = Color3.fromRGB(70, 235, 105)
local SHAFT, HEAD, WING = 1.5, 4.2, 2.3 -- ширина полосы, длина наконечника и половина его ширины
local ARROW_Y = 8 -- выше стен (6 studs), чтобы не прятаться за домами
local arrow = Instance.new("Folder")
arrow.Name = "Guide"
local shaft = part(Vector3.one, GREEN, Enum.Material.Neon)
shaft.Parent = arrow
local function wing(): WedgePart
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.CanCollide = false
	w.CanQuery = false
	w.CastShadow = false
	w.Size = Vector3.new(0.2, WING, HEAD)
	w.Color = GREEN
	w.Material = Enum.Material.Neon
	w.Parent = arrow
	return w
end
local leftWing, rightWing = wing(), wing()
-- Тёмный контур под стрелкой: видно и на зелёной траве, и тем, кто не различает зелёный и красный.
local EDGE = 0.55
local shaftEdge = shaft:Clone()
shaftEdge.Parent = arrow
local leftEdge, rightEdge = wing(), wing()
for _, p in { shaftEdge, leftEdge, rightEdge } do
	p.Color, p.Material, p.Transparency = Color3.fromRGB(12, 36, 40), Enum.Material.SmoothPlastic, 0.25
end
local reach = 0 -- длина стрелки сейчас, меняется плавно
local lastTime = os.clock()

local spot = Vector3.zero
local aimYaw: number? = nil -- куда смотрит стрелка, поворачивается плавно
local MINT_GLOW = Color3.fromRGB(150, 255, 190)

-- Посылку отдали: висящая коробка больше не нужна.
function Checkpoint.delivered()
	box.Parent = nil
	for _, ribbon in ribbons do
		ribbon.Parent = nil
	end
end

function Checkpoint.show(parent: Instance, x: number, z: number)
	box.Parent = model
	for _, ribbon in ribbons do
		ribbon.Parent = model
	end
	spot = Vector3.new(x, 0, z)
	base.Position = spot + Vector3.new(0, 0.5, 0)
	source.Position = base.Position
	model.Parent = parent
end

-- from: где машина. guide: показывать ли стрелку. longest: длиннее стрелка не бывает, чтобы наконечник не уходил за экран.
function Checkpoint.update(from: Vector3, guide: boolean, longest: number)
	local t = os.clock()
	local dt = t - lastTime
	lastTime = t
	for i, wave in waves do
		local k = (t * 0.45 + i / #waves) % 1
		wave.frame.Size = UDim2.fromScale(0.25 + k * 0.7, 0.25 + k * 0.7)
		wave.line.Thickness = 9 * (1 - k) + 1
		wave.line.Transparency = 0.15 + 0.85 * k
	end
	for i, dash in dashes do
		dash.CFrame = CFrame.new(spot + Vector3.new(0, 0.8 + 0.4 * math.sin(t * 2), 0))
			* CFrame.Angles(0, t * 0.9 + i * 2 * math.pi / DASHES, 0)
			* CFrame.new(0, 0, 5.4)
	end
	local place = CFrame.new(spot + Vector3.new(0, 4.5 + 0.6 * math.sin(t * 2.4), 0)) * CFrame.Angles(0.25, t * 1.4, 0)
	box.CFrame = place
	for _, ribbon in ribbons do
		ribbon.CFrame = place
	end

	-- Рядом с целью стрелка не нужна: там уже видно столб света.
	local way = Vector3.new(spot.X - from.X, 0, spot.Z - from.Z)
	local distance = way.Magnitude
	arrow.Parent = if guide and distance > 16 then model.Parent else nil
	if not arrow.Parent then
		aimYaw = nil
		return
	end
	local want = math.min(distance - 7, longest)
	reach += (want - reach) * (1 - math.exp(-6 * dt))
	reach = math.clamp(reach, 5, distance - 7)
	-- Смотрит на цель, начинается перед машиной и чуть мерцает.
	local start = Vector3.new(from.X, ARROW_Y, from.Z)
	local wanted = math.atan2(-way.X, -way.Z)
	local yaw = aimYaw or wanted
	yaw += ((wanted - yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-14 * dt))
	aimYaw = yaw
	local aim = CFrame.new(start) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -3.5)
	local glow = 0.5 + 0.5 * math.sin(t * 3) -- мягко светлеет и гаснет
	local clear = 0.38 - 0.14 * glow
	local color = GREEN:Lerp(MINT_GLOW, glow * 0.7)
	shaft.Color, leftWing.Color, rightWing.Color = color, color, color
	-- Издалека, когда видна вся карта, стрелка толще.
	local zoom = math.clamp((workspace.CurrentCamera.CFrame.Position - from).Magnitude / 75, 1, 3)
	local head, wide = math.min(HEAD * zoom, reach * 0.6), WING * zoom
	local body = reach - head
	shaft.Size = Vector3.new(SHAFT * zoom, 0.2, math.max(body, 0.1))
	leftWing.Size = Vector3.new(0.2, wide, head)
	rightWing.Size = leftWing.Size
	shaft.CFrame = aim * CFrame.new(0, 0, -body / 2)
	shaft.Transparency = clear
	local neck = aim * CFrame.new(0, 0, -body)
	local right, up, back = neck.RightVector, neck.UpVector, -neck.LookVector
	local middle = neck.Position - back * head / 2
	rightWing.CFrame = CFrame.fromMatrix(middle + right * wide / 2, -up, right, back)
	leftWing.CFrame = CFrame.fromMatrix(middle - right * wide / 2, up, -right, back)
	rightWing.Transparency = clear
	leftWing.Transparency = clear
	-- Контур чуть больше и чуть ниже.
	local rim = EDGE * zoom
	local under = -up * 0.14
	shaftEdge.Size = Vector3.new(shaft.Size.X + rim * 2, 0.1, shaft.Size.Z + rim)
	shaftEdge.CFrame = shaft.CFrame * CFrame.new(0, -0.14, rim / 2)
	leftEdge.Size = Vector3.new(0.1, wide + rim * 1.9, head + rim * 2.6)
	rightEdge.Size = leftEdge.Size
	local shifted = middle + under - back * rim * 0.45
	rightEdge.CFrame = CFrame.fromMatrix(shifted + right * leftEdge.Size.Y / 2, -up, right, back)
	leftEdge.CFrame = CFrame.fromMatrix(shifted - right * leftEdge.Size.Y / 2, up, -right, back)
end

return Checkpoint
