-- Тени и свет с неба (klarik9107): по земле плывут тени облаков, свет из окон и блики, иногда пролетает гость карты:
-- орёл, самолёт, кит, мотылёк. Под тенью загораются фонарики (LampView). Числа src/shared/SkyShade.luau, силуэты ShadeModels.luau.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local SkyShade = require(Shared:WaitForChild("SkyShade"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local ShadeModels = require(script.Parent:WaitForChild("ShadeModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local LOW = 0.4 -- выше рисунков на дороге и пятен фонариков

local folder = Instance.new("Folder")
folder.Name = "SkyShade"
type Print = { body: PetModel.Body, look: ShadeModels.Look, shown: number }
local drifts: { Print } = {}
local flyer: Print? = nil
local id, clock, look, dark = "", 0, 0, 0
local pace, weak = Pace.new(), false
local born, count, from = 0, 0, Vector3.zero -- когда, который по счёту и мимо какого места летит гость

local function outline(form: ShadeModels.Look, name: string, tone: { number }): Print
	local body = PetModel.make(name, form.build)
	body.pivots = form.pivots or {}
	for i, piece in body.pieces do
		piece.part.Color = Color3.fromRGB(tone[1], tone[2], tone[3])
		piece.part.CastShadow = false
		piece.rest += Vector3.new(0, i * 0.006, 0) -- чуть на разной высоте, чтобы не мигали
	end
	return { body = body, look = form, shown = -1 }
end

local function show(p: Print, see: number)
	local model = p.body.model
	if see <= 0.004 then
		if model.Parent then
			model.Parent = nil
		end
		return
	end
	if math.abs(see - p.shown) > 0.006 or not model.Parent then
		p.shown = see
		for _, piece in p.body.pieces do
			piece.part.Transparency = 1 - see
		end
	end
	if model.Parent ~= folder then
		model.Parent = folder
	end
end

local function ground(x: number, z: number, r: number): number
	return SkyShade.land(id, Level.size / 2, x, z, r)
end

local function build()
	for _, p in drifts do
		p.body.model:Destroy()
	end
	table.clear(drifts)
	if flyer then
		flyer.body.model:Destroy()
	end
	id = Level.id
	local shade = SkyShade.maps[id]
	for n = 1, SkyShade.DRIFTS do
		drifts[n] = outline(ShadeModels.drift[shade.drift], "Drift", shade.light)
	end
	flyer = outline(ShadeModels.guest[shade.guest], "Flyer", shade.tone)
	born, count = clock + 6, 0 -- первый гость через шесть секунд
end

local function groups(p: Print, age: number, soft: boolean): { [string]: CFrame }
	local l = p.look
	local flap = sin(age * (l.beat or 0) * math.pi * 2 * (if soft then 0.5 else 1)) * (l.sweep or 0)
	local wave = sin(age * 7) * 0.32
	return {
		L = turn(0, flap, 0), R = turn(0, -flap, 0), spin = turn(0, age * 1.5, 0),
		tail = turn(0, sin(age * 1.6) * 0.16, 0), even = move(0, 0, wave), odd = move(0, 0, -wave),
	}
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	clock += dt
	table.clear(SkyShade.now)
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		build()
	end
	local eye = workspace.CurrentCamera.CFrame
	local at = eye.Position
	if eye.LookVector.Y < -0.1 then
		at += eye.LookVector * (at.Y / -eye.LookVector.Y)
	end
	if math.abs(at.X) > 400 or math.abs(at.Z) > 400 then
		return -- сцена с персонажем
	end
	look -= dt
	if look <= 0 then
		look = 0.5
		local done = 0
		for _, c in world:GetChildren() do
			if c.Name == "Robot" and c:GetAttribute("Echo") then
				done += 1
			end
		end
		dark = Daylight.dark(id, done / math.max(#Level.routes - 1, 1))
	end
	local shade = SkyShade.maps[id]
	local power = SkyShade.power(shade, dark)
	local shadow = shade.drift == "cloud"
	for n, p in drifts do
		local x, z, see = SkyShade.drift(id, n, clock, at.X, at.Z)
		see *= power * ground(x, z, p.look.r) * (if weak then 0 else 1)
		show(p, see * shade.pale)
		if p.body.model.Parent then
			PetModel.place(p.body, move(x, LOW + n * 0.03, z) * turn(0, n * 1.3 + (if shade.drift == "ring" then sin(clock * 0.4 + n) * 0.3 else 0), 0), {}, 0.85 + n % 3 * 0.15)
			if shadow then
				table.insert(SkyShade.now, { x = x, z = z, r = p.look.r, deep = see * 0.6 })
			end
		end
	end
	local p = flyer
	if not p then
		return
	end
	local age = clock - born
	if age > SkyShade.EVERY then
		born, count, age = clock, count + 1, 0
	end
	if age < dt * 1.5 then
		from = at -- летит мимо того места, где сейчас игрок
	end
	local x, z, angle, flies = SkyShade.guest(shade, count, age)
	x += from.X
	z += from.Z
	local see = if flies then power * ground(x, z, p.look.r) else 0
	show(p, see * shade.deep)
	if p.body.model.Parent then
		local jump = if shade.hop then SkyShade.hop(age) else 0
		PetModel.place(p.body, move(x, LOW + 0.2, z) * turn(0, math.atan2(-math.cos(angle), -math.sin(angle)), 0), groups(p, age, calm()), 1 + jump * 0.18)
		if not shade.hop then
			table.insert(SkyShade.now, { x = x, z = z, r = p.look.r, deep = see })
		end
	end
end)
