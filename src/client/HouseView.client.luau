-- Дома с глазами на вид (klarik9107): ближние к машине дома высовывают глаза над крышей, следят за ней, пугаются аварий, прыгают от радости.
-- Места и настроение src/shared/Houses.luau. Не твёрдое, стоит на крышах, дорогу не закрывает.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Houses = require(Shared:WaitForChild("Houses"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local Streak = require(Shared:WaitForChild("Streak"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local INK, WHITE = rgb(28, 26, 44), rgb(255, 255, 255)

local folder = Instance.new("Folder")
folder.Name = "HouseEyes"
type Eye = { ball: Part, iris: Part, pupil: Part, shine: Part, brow: Part }
type Face = { eyes: { Eye }, spot: number, k: number, x: number, y: number, z: number, lx: number, ly: number, lz: number }
local faces: { Face } = {}

local function piece(name: string, color: Color3, round: boolean): Part
	local p = Instance.new("Part")
	p.Name, p.Color, p.Material, p.Size = name, color, Enum.Material.SmoothPlastic, V(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if round then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	return p
end
for i = 1, Houses.POOL do
	local eyes = {}
	for n = 1, 2 do
		eyes[n] = {
			ball = piece("EyeBall", WHITE, true), iris = piece("EyeIris", INK, true), pupil = piece("EyePupil", INK, true),
			shine = piece("EyeShine", WHITE, true), brow = piece("EyeBrow", INK, false),
		}
		eyes[n].shine.Material = Enum.Material.Neon
	end
	faces[i] = { eyes = eyes, spot = 0, k = 0, x = 0, y = 0, z = 0, lx = 0, ly = 0.8, lz = 0.6 }
end

local id, look, clock = "", 0, 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local crashes, empty = 0, false
local scared, happy = math.huge, math.huge
local ball, lid = WHITE, WHITE

local function show(face: Face, on: boolean)
	for _, e in face.eyes do
		for _, p in { e.ball, e.iris, e.pupil, e.shine, e.brow } do
			p.Parent = if on then folder else nil
		end
	end
end
local function hide()
	for _, f in faces do
		f.spot, f.k = 0, 0
		show(f, false)
	end
end

local function paint()
	hide()
	id = Level.id
	local dark = Daylight.dark(id, 0) > 0.55
	-- На тёмных картах белок сам чуть светится, иначе глаз не видно.
	ball = if dark then rgb(214, 220, 240) else rgb(250, 250, 255)
	local c = Streak.colors[id]
	lid = rgb(c[1][1], c[1][2], c[1][3]):Lerp(INK, 0.35)
	for i, f in faces do
		local iris = c[(i - 1) % #c + 1]
		for _, e in f.eyes do
			e.ball.Material = if dark then Enum.Material.Neon else Enum.Material.SmoothPlastic
			e.iris.Color, e.brow.Color = rgb(iris[1], iris[2], iris[3]):Lerp(INK, 0.15), lid
		end
	end
end

-- Кому смотреть: ближние места. Кто уже смотрит, остаётся, пока машина не уедет дальше FAR.
local function choose(x: number, z: number)
	local spots = Houses.spots[id] or {}
	local taken = {}
	for _, f in faces do
		if f.spot > 0 then
			taken[f.spot] = true
		end
	end
	for n, f in faces do
		if f.spot == 0 and not (weak and n > 2) then
			local best, gap = 0, Houses.NEAR
			for i, s in spots do
				local far = math.sqrt((s[1] - x) ^ 2 + (s[2] - z) ^ 2)
				if not taken[i] and far < gap then
					best, gap = i, far
				end
			end
			if best > 0 then
				taken[best] = true
				f.spot, f.k = best, 0
			end
		end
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
		crashes, empty = found:GetAttribute("Crashes") or 0, found:GetAttribute("Empty") == true
	end
	me = found
	if found then
		choose(found.Position.X, found.Position.Z)
	end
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
		paint()
	end
	look -= dt
	if look <= 0 then
		look = 0.35
		search()
	end
	local root = me
	if not root or not root.Parent then
		return
	end
	local car = root.Position
	scared += dt
	happy += dt
	local hits = root:GetAttribute("Crashes") or 0
	if hits > crashes then
		scared = 0
	end
	crashes = hits
	local done = root:GetAttribute("Empty") == true
	if done and not empty then
		happy = 0
	end
	empty = done
	local soft = calm()
	for i, f in faces do
		local s = if f.spot > 0 then Houses.spots[id][f.spot] else nil
		if s then
			local awake = (s[1] - car.X) ^ 2 + (s[2] - car.Z) ^ 2 < Houses.FAR ^ 2
			f.k = math.clamp(f.k + (if awake then dt else -dt) / Houses.RISE, 0, 1)
			if f.k <= 0 and not awake then
				f.spot = 0
				show(f, false)
			else
				local grow = Houses.pop(f.k, soft)
				local mood = Houses.mood(clock, f.spot * 1.7, scared, happy, soft)
				local r = s[4] * grow * mood.size
				local y = s[3] + s[4] * (grow * 1.5 - 0.95) + mood.hop
				local x1, y1, z1 = Houses.look(car.X - s[1], car.Y - y, car.Z - s[2])
				local follow = 1 - math.exp(-9 * dt)
				f.lx += (x1 - f.lx) * follow
				f.ly += (y1 - f.ly) * follow
				f.lz += (z1 - f.lz) * follow
				local aim = V(f.lx, f.ly, f.lz).Unit
				for n, e in f.eyes do
					local side = if n == 1 then -1 else 1
					local at = V(s[1] + side * s[4] * 0.96, y, s[2])
					local to = CFrame.lookAt(at, at + aim) -- смотрит в -Z
					e.ball.Size, e.ball.CFrame = V(2 * r, 2 * r, 2 * r), to
					e.ball.Color = if mood.shut then lid else ball
					local p = r * mood.pupil
					local open = not mood.shut
					e.iris.Size, e.iris.CFrame = V(1.25 * p, 1.25 * p, 0.5 * r), to * move(0, 0, -0.82 * r)
					e.pupil.Size, e.pupil.CFrame = V(0.78 * p, 0.78 * p, 0.4 * r), to * move(0, 0, -0.93 * r)
					e.shine.Size, e.shine.CFrame = V(0.34 * r, 0.34 * r, 0.2 * r), to * move(-0.26 * r, 0.28 * r, -1.06 * r)
					e.brow.Size = V(1.5 * r, 0.34 * r, 0.4 * r)
					e.brow.CFrame = move(at) * turn(-0.5, 0, side * (if scared < Houses.SCARE then -0.35 else 0.16)) * move(0, r * (1.12 + mood.brow), 0.2 * r)
					e.ball.Parent, e.brow.Parent = folder, folder
					e.iris.Parent = if open then folder else nil
					e.pupil.Parent, e.shine.Parent = e.iris.Parent, e.iris.Parent
				end
			end
		end
	end
end)
