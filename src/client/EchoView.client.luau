-- Эхо красиво и понятно (klarik9107): шлейф и флажок с номером поездки, поклон при встрече, мягкая обводка рядом,
-- рябь от удара, искры на старте, звёздочки и светлый круг у двери. Правила в src/shared/EchoShow.luau. Езду не меняет.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local EchoShow = require(Shared:WaitForChild("EchoShow"))
local Pace = require(Shared:WaitForChild("Pace"))
local CarLook = require(script.Parent:WaitForChild("CarLook"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, sin, cos, pi = Vector3.new, CFrame.new, CFrame.Angles, math.sin, math.cos, math.pi
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local FAR = 80 -- дальше от машины эхо не украшаем
local STARS, WAVES = 18, 3

type Echo = { root: BasePart, meet: EchoShow.Meet, trail: Trail, flag: Part, pole: Part, joy: ParticleEmitter?, floor: Part?, home: boolean, color: Color3, index: number }
local echoes: { Echo } = {} -- по порядку поездок
local driver: BasePart? = nil
local folder = Instance.new("Folder")
folder.Name = "EchoView"
folder.Parent = workspace
local stars: { { part: Part, at: Vector3, go: Vector3, age: number } } = {}
local starAt = 1
local waves: { Part } = {}
local wave: { echo: Echo, age: number }? = nil
local crashes, clock = 0, 0
local pace, weak = Pace.new(), false

local edge = Instance.new("Highlight") -- одна на всех: достаётся ближайшему эху
edge.Name, edge.FillTransparency, edge.OutlineTransparency = "EchoEdge", 1, 1
edge.DepthMode, edge.Enabled = Enum.HighlightDepthMode.Occluded, false
edge.Parent = folder

local function part(size: Vector3, color: Color3, alpha: number, material: Enum.Material, egg: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.Parent = folder
	return p
end

local function dress(root: BasePart)
	local index = #echoes + 1
	local c = EchoShow.color(index)
	local color = Color3.fromRGB(c[1], c[2], c[3])
	local ends = {}
	for i, s in { -1, 1 } do
		local a = Instance.new("Attachment")
		a.Name, a.Position = "EchoTail", V(s * 0.9, -0.9, 2)
		a.Parent = root
		ends[i] = a
	end
	local trail = Instance.new("Trail")
	trail.Name = "EchoTrail"
	trail.Attachment0, trail.Attachment1 = ends[1], ends[2]
	trail.Color, trail.Transparency = ColorSequence.new(color), NumberSequence.new(0.55, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Lifetime, trail.MinLength, trail.FaceCamera, trail.LightEmission = 0.7, 0.3, false, 0.4
	trail.Parent = root
	-- Флажок смотрит на камеру, а не поворачивается с машиной: номер читается всегда.
	local pole = part(V(0.14, 2.4, 0.14), Color3.fromRGB(250, 251, 255), 0, SMOOTH)
	local flag = part(V(1.9, 1.3, 0.1), color, 0, SMOOTH)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextScaled, label.TextColor3 = Enum.Font.GothamBlack, true, Color3.fromRGB(38, 36, 62)
	label.Text = tostring(index)
	label.Parent = gui
	gui.Parent = flag
	table.insert(echoes, { root = root, meet = EchoShow.new(), trail = trail, flag = flag, pole = pole, joy = root:FindFirstChild("Joy", true) :: any, floor = nil, home = false, color = color, index = index })
end
local function added(child: Instance)
	if child.Name ~= "Robot" or not child:IsA("BasePart") then
		return
	end
	if child:GetAttribute("Echo") then
		dress(child)
	elseif not child:GetAttribute("UserId") then
		driver, crashes = child, child:GetAttribute("Crashes") or 0
	end
end
local function strip(echo: Echo)
	echo.flag:Destroy()
	echo.pole:Destroy()
	if echo.floor then
		echo.floor:Destroy()
	end
end
world.ChildAdded:Connect(added)
world.ChildRemoved:Connect(function(child)
	if child == driver then
		driver = nil
	end
	for i, echo in echoes do
		if echo.root == child then
			strip(echo)
			table.remove(echoes, i)
			break
		end
	end
end)
for _, child in world:GetChildren() do
	added(child)
end

-- Звёздочки фонтанчиком: на старте и у двери.
local function sparkle(at: Vector3, color: Color3, count: number)
	for n = 1, count do
		local s = stars[starAt]
		if not s then
			s = { part = part(V(0.5, 0.5, 0.5), color, 0, NEON), at = at, go = Vector3.zero, age = 9 }
			stars[starAt] = s
		end
		starAt = starAt % STARS + 1
		local a = n / count * pi * 2
		s.part.Color = if n % 2 == 0 then color else Color3.fromRGB(255, 244, 200)
		s.at, s.go, s.age = at, V(cos(a) * 5, 9 + n % 3 * 2, sin(a) * 5), 0
	end
end

local function flags(echo: Echo, show: boolean)
	local at = echo.root.Position
	if not show then
		if echo.flag.Transparency < 1 then
			echo.flag.Transparency, echo.pole.Transparency = 1, 1
			(echo.flag:FindFirstChildOfClass("SurfaceGui") :: SurfaceGui).Enabled = false
		end
		return
	end
	if echo.flag.Transparency > 0.5 then
		echo.flag.Transparency, echo.pole.Transparency = 0.1, 0.1
		(echo.flag:FindFirstChildOfClass("SurfaceGui") :: SurfaceGui).Enabled = true
	end
	local back = echo.root.CFrame * V(1.5, 0, 2.1) -- флажок стоит в углу багажника
	local wind = sin(clock * 5 + echo.index) * 0.12
	echo.pole.CFrame = move(back.X, at.Y + 1.6, back.Z)
	echo.flag.CFrame = move(back.X + 1, at.Y + 2.5, back.Z) * turn(-0.75, wind, 0)
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	local car = if driver and driver.Parent == world then driver.Position else nil
	local best: Echo?, gapBest = nil, EchoShow.GLOW
	for _, echo in echoes do
		local at = echo.root.Position
		local gap = if car then (at - car).Magnitude else 1e4
		local fresh = EchoShow.step(echo.meet, at.X, at.Z, gap, dt)
		CarLook.setBow(echo.root, EchoShow.pitch(echo.meet))
		local near = not hide and gap < FAR
		if fresh then
			echo.trail:Clear()
			echo.home = false
			if near then
				sparkle(at - V(0, 1, 0), echo.color, if weak then 4 else 8)
			end
		end
		echo.trail.Enabled = near and not weak
		flags(echo, near)
		-- Доехало: Main включает искры Joy. Звёздочки один раз, светлый круг горит, пока стоит.
		echo.joy = echo.joy or echo.root:FindFirstChild("Joy", true) :: any
		local home = echo.joy ~= nil and (echo.joy :: ParticleEmitter).Enabled
		if home and not echo.home and near and not fresh then
			sparkle(at, echo.color, if weak then 4 else 9)
		end
		echo.home = home
		local floor = echo.floor
		if home and near and not floor then
			floor = part(V(6, 0.06, 6), echo.color, 0.7, NEON, true)
			echo.floor = floor
		end
		if floor then
			local beat = if calm() or weak then 0 else sin(clock * 6 + echo.index)
			floor.Transparency = if home and near then 0.72 + beat * 0.08 else 1
			floor.Size = V(6.4 + beat * 0.5, 0.06, 6.4 + beat * 0.5)
			floor.CFrame = move(at.X, 0.26 + echo.index * 0.002, at.Z)
		end
		if gap < gapBest then
			best, gapBest = echo, gap
		end
	end
	-- Обводка у ближайшего эха.
	if best and not hide and not weak then
		local body = best.root:FindFirstChild("Costume") or best.root
		if edge.Adornee ~= body then
			edge.Adornee, edge.OutlineColor = body, best.color
		end
		local want = EchoShow.edge(gapBest)
		if math.abs(edge.OutlineTransparency - want) > 0.03 then
			edge.OutlineTransparency = want
		end
		edge.Enabled = true
	else
		edge.Enabled = false
	end
	-- Удар об эхо: по голограмме бежит рябь.
	if driver then
		local now = driver:GetAttribute("Crashes") or 0
		if now > crashes and best and gapBest < 9 and not hide then
			wave = { echo = best, age = 0 }
		end
		crashes = now
	end
	local w = wave
	if w then
		w.age += dt
		local at = w.echo.root.Position
		for i = 1, WAVES do
			local p = waves[i]
			if not p then
				p = part(V(1, 1, 1), w.echo.color, 1, NEON, true)
				waves[i] = p
			end
			local k = math.clamp(w.age * 1.7 - (i - 1) * 0.22, 0, 1)
			p.Color = w.echo.color
			p.Size = V(3 + k * 5, 0.1, 3 + k * 5)
			p.CFrame = move(at.X, at.Y - 1 + k * 3.4, at.Z)
			p.Transparency = if k == 0 or k == 1 then 1 else (if calm() then 0.75 else 0.55) + k * 0.3
		end
		if w.age > 1 then
			for _, p in waves do
				p.Transparency = 1
			end
			wave = nil
		end
	end
	for _, s in stars do
		if s.age < 1 then
			s.age += dt * 1.15
			s.go -= V(0, 18 * dt, 0)
			s.at += s.go * dt
			local size = 0.7 * math.max(1 - s.age, 0.02)
			s.part.Size = V(size, size, size)
			s.part.CFrame = move(s.at) * turn(clock * 4, clock * 3, 0.8)
			s.part.Transparency = if s.age >= 1 then 1 else 0
		end
	end
end)
