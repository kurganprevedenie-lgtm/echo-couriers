-- Точка доставки: столб света, волны по полу, крутящееся кольцо и парящая посылка.
-- И дорожка огоньков от машины к ней. Только картинка: на езду не влияет.
export type Look = { Color: Color3, Material: Enum.Material }

local Checkpoint = {}

local MINT, SKY = Color3.fromRGB(80, 255, 170), Color3.fromRGB(110, 215, 255)
local DASHES, DOTS = 12, 5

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

local trail = Instance.new("Folder")
trail.Name = "Guide"
local dots: { Part } = {}
for i = 1, DOTS do
	local dot = part(Vector3.one, MINT, Enum.Material.Neon)
	dot.Shape = Enum.PartType.Ball
	dot.Parent = trail
	dots[i] = dot
end

local spot = Vector3.zero

function Checkpoint.show(parent: Instance, x: number, z: number)
	spot = Vector3.new(x, 0, z)
	base.Position = spot + Vector3.new(0, 0.5, 0)
	source.Position = base.Position
	model.Parent = parent
end

-- from: где машина. guide: показывать ли дорожку огоньков.
function Checkpoint.update(from: Vector3, guide: boolean)
	local t = os.clock()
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

	-- Огоньки бегут к цели. Рядом с ней они не нужны.
	local way = Vector3.new(spot.X - from.X, 0, spot.Z - from.Z)
	local distance = way.Magnitude
	trail.Parent = if guide and distance > 12 then model.Parent else nil
	if trail.Parent then
		for i, dot in dots do
			local k = (t * 0.9 + i / DOTS) % 1
			local size = 1.3 * math.sin(k * math.pi)
			dot.Size = Vector3.one * math.max(size, 0.05)
			-- Выше стен (6 studs), чтобы не прятаться внутри домов.
			dot.Position = Vector3.new(from.X, 7.5, from.Z) + way / distance * math.min(4 + k * 13, distance)
			dot.Color = MINT:Lerp(SKY, k)
		end
	end
end

return Checkpoint
