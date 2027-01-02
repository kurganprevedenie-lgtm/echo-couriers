-- «Чистая езда» на вид (klarik9107): без ударов вокруг машины собираются значки карты, от удара они раскатываются.
-- Числа src/shared/Streak.luau, модели StreakModels.luau. Только у своей машины, у эхо и соперников их нет. На езду не влияет.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local StreakModels = require(script.Parent:WaitForChild("StreakModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local NEON, PLAIN = Enum.Material.Neon, Enum.Material.SmoothPlastic

local folder = Instance.new("Folder")
folder.Name = "Streak"
type Token = { body: PetModel.Body, i: number, slot: number, age: number, at: Vector3 }
type Lost = { body: PetModel.Body, i: number, age: number, from: Vector3, yaw: number }
local tokens: { Token } = {}
local lost: { Lost } = {}
local id, clock, look, dark, echoes = "", 0, 0, 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local links: { RBXScriptConnection } = {}
local last, far, spin = Vector3.zero, 0, 0
local trickAt, cheerAt, waveAt = -10, -10, -10
local crashed = false

local function bit(name: string, shape: Enum.PartType, size: Vector3): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Material, p.Color = name, shape, size, NEON, Color3.fromRGB(255, 226, 120)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
local stars = {}
for i = 1, Streak.STARS do
	stars[i] = bit("StreakStar", Enum.PartType.Block, V(0.34, 0.34, 0.34))
end
local wave = bit("StreakWave", Enum.PartType.Cylinder, V(0.06, 3, 3))

local function clear()
	for _, t in tokens do
		t.body.model:Destroy()
	end
	for _, l in lost do
		l.body.model:Destroy()
	end
	table.clear(tokens)
	table.clear(lost)
	far, crashed = 0, false
	wave.Parent = nil
end

local function shine(body: PetModel.Body)
	for _, piece in body.pieces do
		if piece.group == "glow" then
			piece.part.Material = if dark > 0.4 then NEON else PLAIN
		end
	end
end

local function add(at: Vector3)
	local i = #tokens + 1
	local c = Streak.colors[id][i]
	local build = StreakModels[id]
	local body = PetModel.make("StreakToken", function(k)
		build(k, Color3.fromRGB(c[1], c[2], c[3]))
	end, 1.25)
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	shine(body)
	body.model.Parent = folder
	table.insert(tokens, { body = body, i = i, slot = Streak.slot(i, i), age = 0, at = at })
	waveAt = clock
	wave.Color = Color3.fromRGB(c[1], c[2], c[3])
end

-- Удар: всё, что набрал, раскатывается в стороны.
local function drop(at: Vector3)
	for _, t in tokens do
		local away = t.at - at
		table.insert(lost, { body = t.body, i = t.i, age = 0, from = V(t.at.X, 0, t.at.Z), yaw = math.atan2(away.Z, away.X) })
	end
	table.clear(tokens)
	far = 0
end

local function search()
	local found: BasePart? = nil
	local count = 0
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") then
			if c:GetAttribute("Echo") then
				count += 1
			else
				found = c
			end
		end
	end
	if found ~= me then
		for _, link in links do
			link:Disconnect()
		end
		table.clear(links)
		me = found
		if found then
			local root = found
			last = root.Position
			table.insert(links, root:GetAttributeChangedSignal("Crashes"):Connect(function()
				crashed = crashed or (root:GetAttribute("Crashes") or 0) :: number > 0
			end))
			table.insert(links, root:GetAttributeChangedSignal("Tricks"):Connect(function()
				if (root:GetAttribute("Tricks") or 0) :: number > 0 then
					trickAt = clock
				end
			end))
			table.insert(links, root:GetAttributeChangedSignal("Empty"):Connect(function()
				if root:GetAttribute("Empty") then
					cheerAt = clock
				end
			end))
		end
	end
	if count < echoes then
		clear() -- эхо стало меньше: началась новая смена
	end
	echoes = count
	local now = Daylight.dark(id, count / math.max(#Level.routes - 1, 1))
	if (now > 0.4) ~= (dark > 0.4) then
		dark = now
		for _, t in tokens do
			shine(t.body)
		end
	end
	dark = now
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		if folder.Parent then
			clear()
			folder.Parent = nil
		end
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		id, echoes = Level.id, 0
		clear()
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local soft = calm()
	for n = #lost, 1, -1 do
		local l = lost[n]
		l.age += dt
		if l.age > Streak.FALL then
			l.body.model:Destroy()
			table.remove(lost, n)
		else
			local out, y, size, roll = Streak.fall(l.i, l.age)
			local at = l.from + V(math.cos(l.yaw) * out, y, math.sin(l.yaw) * out)
			PetModel.place(l.body, move(at) * turn(0, -l.yaw, 0) * turn(0, 0, if soft then 0 else -roll), {}, size)
		end
	end
	local root = me
	if not root or not root.Parent then
		for _, t in tokens do
			t.body.model.Parent = nil
		end
		for _, s in stars do
			s.Parent = nil
		end
		wave.Parent = nil
		return
	end
	local p = root.Position
	local ground = V(p.X, 0, p.Z)
	local step = (ground - V(last.X, 0, last.Z)).Magnitude
	local jumped = step > Streak.JUMP
	last = p
	if crashed then
		crashed = false
		drop(ground)
	elseif not jumped then
		far += step
	end
	local want = Streak.level(far, weak)
	if #tokens < want then
		add(ground + V(0, 0.4, 0))
	end
	while weak and #tokens > Streak.WEAK do
		(table.remove(tokens) :: Token).body.model:Destroy()
	end
	spin = (spin + Streak.pace(clock - trickAt, soft) * dt) % 1
	local lift = math.max(p.Y - 1.5, 0) -- машина подпрыгнула на гейзере или летит над кратером
	for _, t in tokens do
		t.age += dt
		t.slot = Streak.ease(t.slot, Streak.slot(t.i, #tokens), dt, 3)
		local size, out = Streak.pop(t.age)
		local x, y, z = Streak.orbit(t.slot, spin, t.i, clock, soft)
		local goal = ground + V(x * out, (y + Streak.cheer(t.i, clock - cheerAt, soft)) * math.min(out, 1) + lift, z * out)
		-- На скорости значки чуть отстают и догоняют: у каждого своя прыть.
		t.at = if jumped then goal else t.at:Lerp(goal, 1 - math.exp(-(15 - t.i) * dt))
		t.body.model.Parent = folder
		PetModel.place(t.body, move(t.at) * turn(0, math.sin(clock * 1.6 + t.i) * 0.5, 0) * turn(-0.5, 0, 0), {}, size)
	end
	local ring = #tokens == #Streak.AT and not weak
	for i, s in stars do
		s.Parent = if ring then folder else nil
		if ring then
			local a = (i / Streak.STARS - spin * 1.5) * math.pi * 2
			local up = 0.45 + (if soft then 0 else math.sin(clock * 3 + i * 1.6) * 0.15)
			s.CFrame = move(ground + V(math.cos(a) * 4.7, up + lift, math.sin(a) * 4.7)) * turn(math.pi / 4, clock + i, 0)
		end
	end
	local age = clock - waveAt
	if age < Streak.WAVE and not soft and not weak then
		local wide, pale = Streak.wave(age)
		wave.Size, wave.Transparency = V(0.06, wide, wide), pale
		wave.CFrame = move(ground + V(0, 0.34, 0)) * turn(0, 0, math.pi / 2)
		wave.Parent = folder
	else
		wave.Parent = nil
	end
end)
