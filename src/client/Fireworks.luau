-- Салют и конфетти в сцене с персонажем. Только картинка и звук.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local Fireworks = {}

local FLY = 0.5 -- сколько секунд ракета летит вверх
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local CONFETTI = 36
-- Когда взлетает, в стороне от середины, на какой высоте взрывается. В конце залп.
local ROCKETS = {
	{ 0.6, -9, 12 }, { 0.8, 9, 13 }, { 1.5, -14, 11 }, { 2.1, 12, 12 }, { 2.7, -7, 14 }, { 3.3, 14, 11 }, { 3.8, -12, 13 },
	{ 4.4, -15, 12 }, { 4.5, 6, 14 }, { 4.65, 15, 12 }, { 4.8, -6, 14 }, { 4.95, 10, 13 },
}

local function emitter(parent: Instance, color: Color3, size: number, speed: NumberRange, life: NumberRange): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = SPARK
	e.Color = ColorSequence.new(Color3.new(1, 1, 1):Lerp(color, 0.6), color)
	e.Size = NumberSequence.new(size, 0)
	e.Speed = speed
	e.Lifetime = life
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 1
	e.Enabled = false
	e.Parent = parent
	return e
end

local function burst(folder: Folder, position: Vector3, colors: { Color3 }, index: number)
	local core = Instance.new("Part")
	core.Name = "Burst"
	core.Anchored = true
	core.CanCollide = false
	core.Transparency = 1
	core.Size = Vector3.one * 0.2
	core.Position = position
	core.Parent = folder
	local color = colors[index % #colors + 1]
	local shell = emitter(core, color, 1.5, NumberRange.new(15, 18), NumberRange.new(0.9, 1.5))
	shell.Drag = 2.5
	shell.Acceleration = Vector3.new(0, -5, 0)
	local heart = emitter(core, colors[(index + 1) % #colors + 1], 1.1, NumberRange.new(4, 9), NumberRange.new(0.6, 1.1))
	heart.Drag = 2
	shell:Emit(75)
	heart:Emit(30)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 45
	light.Brightness = 6
	light.Parent = core
	return light
end

-- Новый салют для сцены. Функция update(t) вызывается каждый кадр, папку удаляет сцена.
function Fireworks.new(parent: Instance, center: Vector3, colors: { Color3 }): (t: number) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Fireworks"
	folder.Parent = parent
	local flying: { { part: Part, trail: ParticleEmitter, from: Vector3, to: Vector3, start: number, index: number } } = {}
	local lights: { { light: PointLight, start: number } } = {}
	local nextRocket = 1
	local confetti = nil
	local random = Random.new()

	local function popConfetti()
		local pieces = {}
		for i = 1, CONFETTI do
			local side = if i % 2 == 0 then 1 else -1
			local p = Instance.new("Part")
			p.Name = "Confetti"
			p.Anchored = true
			p.CanCollide = false
			p.CastShadow = false
			p.Size = Vector3.new(0.35, 0.05, 0.22)
			p.Material = Enum.Material.SmoothPlastic
			p.Color = colors[i % #colors + 1]
			p.Parent = folder
			table.insert(pieces, {
				part = p,
				from = center + Vector3.new(side * 8, 1, -2),
				speed = Vector3.new(-side * random:NextNumber(3, 14), random:NextNumber(12, 21), random:NextNumber(-3, 5)),
				phase = random:NextNumber(0, 6),
			})
		end
		SoundFx.confetti()
		return pieces
	end

	return function(t: number)
		while ROCKETS[nextRocket] and t >= ROCKETS[nextRocket][1] and t < Config.SceneTime do
			local r = ROCKETS[nextRocket]
			local p = Instance.new("Part")
			p.Name = "Rocket"
			p.Anchored = true
			p.CanCollide = false
			p.Material = Enum.Material.Neon
			p.Shape = Enum.PartType.Ball
			p.Size = Vector3.one * 0.5
			p.Color = colors[nextRocket % #colors + 1]
			local to = center + Vector3.new(r[2], r[3], 9)
			local from = Vector3.new(to.X * 0.8, center.Y, to.Z)
			p.Position = from
			p.Parent = folder
			local trail = emitter(p, Color3.fromRGB(255, 200, 110), 0.8, NumberRange.new(1, 3), NumberRange.new(0.2, 0.4))
			trail.Rate = 90
			trail.Enabled = true
			table.insert(flying, { part = p, trail = trail, from = from, to = to, start = t, index = nextRocket })
			SoundFx.rocket()
			nextRocket += 1
		end
		for i = #flying, 1, -1 do
			local f = flying[i]
			local k = math.min((t - f.start) / FLY, 1)
			f.part.Position = f.from:Lerp(f.to, 1 - (1 - k) ^ 2)
			if k >= 1 then
				table.insert(lights, { light = burst(folder, f.to, colors, f.index), start = t })
				SoundFx.firework(f.index % 3 == 0)
				f.part:Destroy()
				table.remove(flying, i)
			end
		end
		for _, l in lights do
			l.light.Brightness = 6 * math.max(1 - (t - l.start) / 0.5, 0)
		end

		if t >= 1 then
			confetti = confetti or popConfetti()
			local age = t - 1
			-- Сначала вылетает быстро, потом медленно опускается.
			local gone = (1 - math.exp(-2.2 * age)) / 2.2
			for _, c in confetti :: any do
				local at = c.from + c.speed * gone + Vector3.new(math.sin(age * 3 + c.phase) * 0.5, -1.7 * age, 0)
				c.part.CFrame = CFrame.new(at.X, math.max(at.Y, center.Y + 0.05), at.Z) * CFrame.Angles(age * 5 + c.phase, c.phase, age * 4)
			end
		end
	end
end

return Fireworks
