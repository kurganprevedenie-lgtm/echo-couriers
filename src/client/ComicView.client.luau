-- Комиксы на вид (klarik9107): звезда со словом при ударе, рывке и трюке, разлетаются предметы карты, на рывке полоски скорости.
-- Слова и движение src/shared/Comics.luau, предметы из StreakModels.luau. Только у своей машины, не твёрдое.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMotion = require(Shared:WaitForChild("CarMotion"))
local Comics = require(Shared:WaitForChild("Comics"))
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
local StreakModels = require(script.Parent:WaitForChild("StreakModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local pi = math.pi
local FACE = turn(-1.02, 0, 0) -- лицом к игровой камере: 46 вверх и 28 на юг
local INK, YELLOW, WHITE = rgb(34, 28, 62), rgb(255, 222, 74), rgb(255, 255, 255)
local LAYERS = { 1, 0.86, 0.62 } -- тёмный край, цвет, жёлтая середина

local folder = Instance.new("Folder")
folder.Name = "Comics"

local function piece(name: string, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Color, p.Material, p.Size = name, color, material, V(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

type Star = { parts: { Part }, plate: Part, label: TextLabel, kind: string, age: number, at: Vector3, scale: number }
local stars: { Star } = {}
for i = 1, Comics.STARS do
	local parts = {}
	for layer = 1, 3 do
		for _ = 1, 3 do -- три квадрата друг на друге: двенадцать лучей
			table.insert(parts, piece("ComicStar", if layer == 1 then INK elseif layer == 3 then YELLOW else WHITE, if layer == 1 then Enum.Material.SmoothPlastic else Enum.Material.Neon))
		end
	end
	local plate = piece("ComicWord", WHITE, Enum.Material.SmoothPlastic)
	plate.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.CanvasSize = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(420, 180)
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextScaled, label.TextColor3, label.Text = Enum.Font.GothamBlack, true, WHITE, ""
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = INK, 12
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = plate
	stars[i] = { parts = parts, plate = plate, label = label, kind = "hit", age = math.huge, at = Vector3.zero, scale = 1 }
end
local lines: { Part } = {}
for i = 1, Comics.LINES do
	lines[i] = piece("ComicLine", WHITE, Enum.Material.Neon)
end

local things: { PetModel.Body } = {}
local id, look, clock, turnOf = "", 0, 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local crashes, tricks, level = 0, 0, 0
local trickAt, dashAt, dashing = -math.huge, -math.huge, false
local thrown, big, from = math.huge, false, Vector3.zero

local function hide()
	for _, s in stars do
		s.age, s.plate.Parent = math.huge, nil
		for _, p in s.parts do
			p.Parent = nil
		end
	end
	for _, b in things do
		b.model.Parent = nil
	end
	for _, p in lines do
		p.Parent = nil
	end
	thrown = math.huge
end

local function build()
	hide()
	for _, b in things do
		b.model:Destroy()
	end
	table.clear(things)
	id = Level.id
	for i = 1, Comics.THINGS do
		local c = Streak.colors[id][(i - 1) % 5 + 1]
		local body = PetModel.make("ComicThing", function(k)
			StreakModels[id](k, rgb(c[1], c[2], c[3]))
		end, 2.2)
		for _, p in body.pieces do
			p.part.CastShadow = false
		end
		things[i] = body
	end
end

local function say(kind: string, word: string, at: Vector3, scale: number)
	turnOf = turnOf % #stars + 1
	local s = stars[turnOf]
	s.kind, s.age, s.at, s.scale = kind, 0, at, scale
	s.label.Text = word
	local c = Comics.kinds[kind].color
	for i = 4, 6 do
		s.parts[i].Color = rgb(c[1], c[2], c[3])
	end
end

local function search()
	local found: BasePart? = nil
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") and not c:GetAttribute("UserId") then
			found = c
		end
	end
	if found and found ~= me then
		crashes, tricks = found:GetAttribute("Crashes") or 0, found:GetAttribute("Tricks") or 0
	end
	me = found
end

local function watch(root: BasePart)
	local p = root.Position
	local hits = root:GetAttribute("Crashes") or 0
	if hits > crashes then
		local kind, word = Comics.hit(id, hits, Config.MaxCrashes)
		big = kind == "boom"
		-- Рядом с машиной, а не на ней: дорога впереди видна.
		say(kind, word, V(p.X + (if hits % 2 == 0 then -7.5 else 7.5) * (if big then 0 else 1), 7, p.Z - (if big then 9 else 4)), 1)
		thrown, from = 0, V(p.X, 0, p.Z)
	end
	crashes = hits
	local count = root:GetAttribute("Tricks") or 0
	if count > tricks then
		level = if clock - trickAt < Comics.SERIES then level + 1 else 1
		trickAt = clock
		say("trick", Comics.trick(level), V(p.X - 8, 7, p.Z - 4), 1 + math.min(level - 1, 4) * 0.12)
	end
	tricks = count
	local fast = CarMotion.dashing(CarLook.motion(root, 0))
	if fast and not dashing and clock - dashAt > Comics.REST then
		dashAt = clock
		local back = root.CFrame * V(0, 0, 9)
		say("dash", Comics.dash, V(back.X, 5, back.Z), 1)
	end
	dashing = fast
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			hide()
			folder.Parent = nil
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		build()
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local soft = calm()
	local root = me
	if root and root.Parent then
		watch(root)
	else
		dashing = false
	end
	for _, s in stars do
		if s.age < math.huge then
			s.age += dt
			local size, tilt = Comics.pose(s.kind, s.age, soft)
			if size and size > 0.03 then
				local wide = Comics.kinds[s.kind].size * s.scale * size
				local at = move(s.at) * FACE * turn(0, 0, tilt)
				for i, p in s.parts do
					local layer = (i - 1) // 3 + 1
					local side = wide * LAYERS[layer] * 0.74
					p.Size = V(side, side, 0.2)
					-- Каждый слой чуть ближе к камере: плоскости не мигают.
					p.CFrame = at * move(0, 0, layer * 0.5 + (i % 3) * 0.06) * turn(0, 0, i % 3 * pi / 6 + layer * 0.09 + (if soft then 0 else s.age * 0.5))
					p.Parent = folder
				end
				s.plate.Size, s.plate.CFrame = V(wide * 0.98, wide * 0.42, 0.1), at * move(0, 0, 2.1)
				s.plate.Parent = folder
			else
				s.age, s.plate.Parent = math.huge, nil
				for _, p in s.parts do
					p.Parent = nil
				end
			end
		end
	end
	if thrown < math.huge then
		thrown += dt
		for i, b in things do
			local x, y, z, size = Comics.thing(i, thrown, big)
			-- От простого удара летит половина, от взрыва все.
			if x and size > 0.03 and (big or i % 2 == 0) and not weak then
				local spin = if soft then 0 else thrown * 6
				PetModel.place(b, move(from.X + x, y, from.Z + z) * FACE * turn(0, 0, spin + i), {}, size)
				b.model.Parent = folder
			else
				b.model.Parent = nil
			end
		end
		if thrown > Comics.THROW then
			thrown = math.huge
		end
	end
	for i, p in lines do
		local on = dashing and root and not weak and not soft
		local x, y, back, long = Comics.line(i, clock)
		if on and root and long > 0.1 then
			p.Size = V(0.16, 0.16, 5 * long)
			p.CFrame = root.CFrame * move(x, y - 1.5, back)
			p.Parent = folder
		else
			p.Parent = nil
		end
	end
end)
