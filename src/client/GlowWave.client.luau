-- Волна света после доставки (klarik9107): по кристаллам «Шахты» и окнам «Abyss 8» от машины бежит вспышка.
-- Красит уже стоящие светящиеся детали и возвращает им цвет. Числа src/shared/GlowWave.luau.
-- Если деталь тем временем перекрасил кто-то другой (грибы, сигналы), мы её больше не трогаем.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local GlowWave = require(Shared:WaitForChild("GlowWave"))
local Pace = require(Shared:WaitForChild("Pace"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local WHITE = Color3.new(1, 1, 1)
type Spark = { part: BasePart, gap: number, own: Color3, hot: Color3, now: Color3, level: number }
local sparks: { Spark } = {}
local age, look, weak = math.huge, 0, false
local pace = Pace.new()
local me: BasePart? = nil
local link: RBXScriptConnection? = nil

-- До чего разгорается: окно до белого, самоцвет до яркого своего цвета, иначе он выцветет.
local function blaze(c: Color3, material: Enum.Material): Color3
	if material == Enum.Material.Neon then
		return WHITE
	end
	local high = math.max(c.R, c.G, c.B)
	return Color3.new(c.R / high, c.G / high, c.B / high):Lerp(WHITE, 0.3)
end

local function finish()
	for _, s in sparks do
		if s.level > 0 and s.part.Color == s.now then
			s.part.Color = s.own
		end
	end
	table.clear(sparks)
	age = math.huge
end

local function start(at: Vector3)
	finish()
	local name = GlowWave.maps[Level.id]
	local map = name and workspace:FindFirstChild(name)
	if weak or not map then
		return
	end
	local gems = GlowWave.gems[Level.id]
	for _, d in map:GetDescendants() do
		if not d:IsA("BasePart") or d.Transparency >= 0.4 then
			continue
		end
		local c, size = d.Color, d.Size
		if d.Material == Enum.Material.Neon or (gems and d.Material == Enum.Material.SmoothPlastic and GlowWave.gem(c.R, c.G, c.B, math.max(size.X, size.Y, size.Z))) then
			local p = d.Position
			local gap = math.sqrt((p.X - at.X) ^ 2 + (p.Z - at.Z) ^ 2)
			if gap < GlowWave.REACH then
				table.insert(sparks, { part = d, gap = gap, own = c, hot = blaze(c, d.Material), now = d.Color, level = 0 })
			end
		end
	end
	table.sort(sparks, function(a, b)
		return a.gap < b.gap
	end)
	for n = #sparks, GlowWave.MOST + 1, -1 do
		sparks[n] = nil
	end
	age = 0
end

local function search()
	local found: BasePart? = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") then
			found = c
		end
	end
	if found == me then
		return
	end
	me = found
	if link then
		link:Disconnect()
		link = nil
	end
	if found then
		local root = found
		link = root:GetAttributeChangedSignal("Empty"):Connect(function()
			if root:GetAttribute("Empty") then
				start(root.Position)
			end
		end)
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	if age > GlowWave.LONG then
		if #sparks > 0 then
			finish()
		end
		return
	end
	age += math.min(dt, 0.1)
	local soft = calm()
	for n = #sparks, 1, -1 do
		local s = sparks[n]
		local level = GlowWave.level(s.gap, age, soft)
		if level ~= s.level then
			if s.part.Color ~= s.now then
				table.remove(sparks, n)
				continue
			end
			s.level = level
			s.part.Color = if level > 0 then s.own:Lerp(s.hot, level) else s.own
			s.now = s.part.Color -- Roblox округляет цвет, поэтому запоминаем то, что вышло
		end
	end
end)
