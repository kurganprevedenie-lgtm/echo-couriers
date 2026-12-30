-- Дым, искры и обломки. Только картинка: на езду не влияют.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Effects = {}

local function emitter(parent: Part, name: string, texture: string): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Texture = texture
	e.Enabled = false
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = parent
	return e
end

function Effects.smoke(robot: Part): ParticleEmitter
	local e = emitter(robot, "Smoke", "rbxasset://textures/particles/smoke_main.dds")
	e.Color = ColorSequence.new(Color3.fromRGB(90, 90, 95), Color3.fromRGB(190, 190, 195))
	e.Size = NumberSequence.new(1.5, 6)
	e.Transparency = NumberSequence.new(0.2, 1)
	e.Lifetime = NumberRange.new(0.8, 1.4)
	e.Speed = NumberRange.new(6, 10)
	e.SpreadAngle = Vector2.new(20, 20)
	e.Rate = 35
	return e
end

function Effects.joy(robot: Part): ParticleEmitter
	local e = emitter(robot, "Joy", "rbxasset://textures/particles/sparkles_main.dds")
	e.Color = ColorSequence.new(Color3.fromRGB(255, 225, 90), Color3.fromRGB(90, 255, 170))
	e.Size = NumberSequence.new(1.6, 0)
	e.Lifetime = NumberRange.new(0.6, 1)
	e.Speed = NumberRange.new(10, 16)
	e.SpreadAngle = Vector2.new(60, 60)
	e.Rate = 25
	return e
end

-- Смешной взрыв: пухлое облачко раздувается и тает, во все стороны летят куски. Без огня и вспышки.
local PUFF = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 236, 190), Color3.fromRGB(255, 205, 120) }
function Effects.boom(parent: Instance, position: Vector3, look: { Color: Color3, Material: Enum.Material })
	for i = 1, 11 do
		local a = i * 2.4 -- шары ложатся спиралью, ровно со всех сторон
		local far = math.sqrt(i / 11) * 3.6
		local p = Instance.new("Part")
		p.Name = "Debris"
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.one * 0.8
		p.Color, p.Material = PUFF[i % 3 + 1], Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Position = position
		p.Parent = parent
		local size = 4.6 - far * 0.55
		TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.one * size,
			Position = position + Vector3.new(math.cos(a) * far, 1 + i % 4 * 0.8, math.sin(a) * far),
		}):Play()
		TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.45), { Transparency = 1 }):Play()
		Debris:AddItem(p, 1)
	end
	Effects.burst(parent, position, look, 12)
end

-- Кружок с секундами лопнул: кольцо расходится по полу, пузырьки взлетают.
function Effects.pop(parent: Instance, position: Vector3, color: Color3)
	local out = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function piece(shape: Enum.PartType, size: Vector3, at: CFrame, alpha: number): Part
		local p = Instance.new("Part")
		p.Name, p.Shape, p.Size, p.CFrame = "Debris", shape, size, at
		p.Color, p.Material, p.Transparency = color, Enum.Material.Neon, alpha
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = parent
		Debris:AddItem(p, 0.6)
		return p
	end
	local ring = piece(Enum.PartType.Cylinder, Vector3.new(0.1, 7, 7), CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2), 0.35)
	TweenService:Create(ring, out, { Size = Vector3.new(0.1, 13, 13), Transparency = 1 }):Play()
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		local side = Vector3.new(math.cos(a), 0, math.sin(a))
		local bubble = piece(Enum.PartType.Ball, Vector3.one * (0.7 + i % 3 * 0.25), CFrame.new(position + side * 2.4), 0.1)
		bubble.Color = color:Lerp(Color3.new(1, 1, 1), i % 2 * 0.5)
		TweenService:Create(bubble, out, { Position = position + side * 5.5 + Vector3.new(0, 3 + i % 3, 0), Size = Vector3.one * 0.15, Transparency = 0.7 }):Play()
	end
end

-- Разлетающиеся куски, через пару секунд тают.
function Effects.burst(parent: Instance, position: Vector3, look: { Color: Color3, Material: Enum.Material }, count: number)
	for _ = 1, count do
		local size = 0.6 + math.random() * 1.2
		local p = Instance.new("Part")
		p.Name = "Debris"
		p.Size = Vector3.new(size, size * 0.6, size)
		p.Color = look.Color
		p.Material = look.Material
		p.CFrame = CFrame.new(position + Vector3.new(math.random() * 3 - 1.5, math.random() * 2, math.random() * 3 - 1.5))
			* CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		p.AssemblyLinearVelocity = Vector3.new(math.random(-22, 22), math.random(18, 38), math.random(-22, 22))
		p.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
		p.Parent = parent
		TweenService:Create(p, TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1.2), { Transparency = 1 }):Play()
		Debris:AddItem(p, 1.9)
	end
end

return Effects
