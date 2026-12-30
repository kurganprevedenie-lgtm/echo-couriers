-- Эффекты бустов и помех на обычных картах (klarik9107): столб света над бустом, вспышка при подборе
-- и то, что видно на самой машине, пока эффект действует. Только картинка: правила в Items.luau.
-- Вызывает ItemsView.luau, поэтому Main.client.luau о них ничего не знает.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Items = require(Shared:WaitForChild("Items"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local PI = math.pi
local UP = turn(0, 0, PI / 2)
local BLINK = 1 -- последняя секунда мигает
local POP = 0.6 -- сколько секунд длится вспышка подбора

local ItemsFx = {}

ItemsFx.COLORS = {
	turbo = rgb(255, 140, 50), shield = rgb(90, 190, 255), phantom = rgb(214, 226, 255),
	oil = rgb(70, 62, 92), slime = rgb(130, 224, 70), glitch = rgb(206, 90, 255),
} :: { [string]: Color3 }

local folder = Instance.new("Folder")
folder.Name = "ItemsFx"

local function part(shape: string, size: Vector3, color: Color3, material: Enum.Material?, alpha: number?): Part
	local p = Instance.new("Part")
	p.Shape = (Enum.PartType :: any)[shape]
	p.Size, p.Color, p.Material, p.Transparency = size, color, material or M.Neon, alpha or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

local function calm(): boolean -- игрок попросил меньше тряски и мигания
	return Players.LocalPlayer:GetAttribute("Calm") == true
end

-- Столб света: буст видно с другого конца карты. Помеху так не подсвечиваем, чтобы никто не поехал к ней нарочно.
function ItemsFx.beam(kind: string, x: number, z: number): { Part }
	local color = ItemsFx.COLORS[kind] or rgb(120, 255, 170)
	local beam = {}
	for n, wide in { 0.35, 1.1 } do
		local p = part("Cylinder", V(15, wide, wide), color, M.Neon, if n == 1 then 0.35 else 0.82)
		p.CFrame = at(x, 11.5, z) * UP
		p.Parent = folder
		beam[n] = p
	end
	return beam
end

-- Вспышка подбора: кольцо расходится по полу, осколки разлетаются. Одновременно летит не больше двух вспышек.
type Pop = { age: number, x: number, z: number, ring: Part, bits: { Part } }
local pops: { Pop } = {}
function ItemsFx.pop(kind: string, x: number, z: number)
	local color = ItemsFx.COLORS[kind] or rgb(255, 255, 255)
	local pop: Pop = { age = 0, x = x, z = z, ring = part("Cylinder", V(0.15, 2, 2), color, M.Neon, 0.2), bits = {} }
	pop.ring.CFrame = at(x, 0.4, z) * UP
	pop.ring.Parent = folder
	for n = 1, 10 do
		local bit = part("Block", Vector3.one * (0.35 + n % 3 * 0.12), if n % 3 == 0 then rgb(255, 255, 255) else color)
		bit.CFrame = at(x, 1.6, z)
		bit.Parent = folder
		pop.bits[n] = bit
	end
	table.insert(pops, pop)
end

local function movePops(dt: number)
	for i = #pops, 1, -1 do
		local pop = pops[i]
		pop.age += dt
		local k = pop.age / POP
		if k >= 1 then
			pop.ring:Destroy()
			for _, bit in pop.bits do
				bit:Destroy()
			end
			table.remove(pops, i)
			continue
		end
		local size = 2 + (1 - (1 - k) ^ 2) * 9
		pop.ring.Size = V(0.15, size, size)
		pop.ring.Transparency = 0.2 + k * 0.8
		for n, bit in pop.bits do
			local a = n / #pop.bits * PI * 2
			local far = k * (4 + n % 3 * 1.4)
			bit.CFrame = at(pop.x + math.cos(a) * far, 1.6 + k * 7 - k * k * 8 + n % 2, pop.z + math.sin(a) * far) * turn(k * 6 + n, k * 5, 0)
			bit.Transparency = k * k
		end
	end
end

-- Что видно на машине. Каждый эффект создаётся при первом включении, потом только прячется.
type Worn = { show: (robot: BasePart, t: number, on: boolean) -> () }
local worn: { [string]: Worn } = {}
local MAKE: { [string]: () -> Worn } = {}

local function visible(parts: { Part }, on: boolean)
	for _, p in parts do
		p.Parent = if on then folder else nil
	end
end

-- Щит: прозрачный пузырь и два бегущих вокруг обруча.
function MAKE.shield()
	local bubble = part("Ball", V(8.4, 8.4, 8.4), ItemsFx.COLORS.shield, M.ForceField, 0.3)
	local beads = {}
	for n = 1, 8 do
		beads[n] = part("Ball", Vector3.one * 0.5, rgb(220, 244, 255), M.Neon, 0.1)
	end
	local all = { bubble, table.unpack(beads) }
	return { show = function(robot, t, on)
		visible(all, on)
		if on then
			local pulse = 8.4 + math.sin(t * 5) * 0.25
			bubble.Size = Vector3.one * pulse
			bubble.CFrame = robot.CFrame * at(0, 1.4, 0)
			for n, bead in beads do
				local a = t * (if n % 2 == 0 then 2.4 else -2.4) + n * PI / 4
				bead.CFrame = robot.CFrame * at(0, 1.4, 0) * turn(0, 0, if n % 2 == 0 then 0.5 else -0.5) * at(math.cos(a) * 4.2, 0, math.sin(a) * 4.2)
			end
		end
	end }
end

-- Турбо: два языка пламени сзади.
function MAKE.turbo()
	local flames = {}
	for n, look in { { 1.3, rgb(255, 120, 40), 0.15 }, { 0.95, rgb(255, 176, 60), 0.1 }, { 0.6, rgb(255, 240, 170), 0 } } do
		for s = 1, 2 do
			table.insert(flames, { part = part("Ball", Vector3.one * look[1], look[2], M.Neon, look[3]), n = n, s = s * 2 - 3, size = look[1] })
		end
	end
	return { show = function(robot, t, on)
		for _, f in flames do
			f.part.Parent = if on then folder else nil
			if on then
				local flick = 0.8 + 0.3 * math.sin(t * 31 + f.n * 2 + f.s)
				f.part.Size = Vector3.one * f.size * flick
				f.part.CFrame = robot.CFrame * at(f.s * 0.9, -0.3, 2.6 + (3 - f.n) * 0.75 * flick)
			end
		end
	end }
end

-- Фантом: машина мерцает и становится полупрозрачной. Прозрачность своя, местная: чужие настройки деталей не трогаем.
function MAKE.phantom()
	local last: BasePart? = nil
	local function fade(robot: BasePart, amount: number)
		for _, p in robot:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = amount
			end
		end
	end
	return { show = function(robot, t, on)
		if on then
			last = robot
			fade(robot, 0.5 + 0.2 * math.sin(t * (if calm() then 2 else 7)))
		elseif last then
			fade(last, 0)
			last = nil
		end
	end }
end

-- Лента за колёсами. Лежит на невидимой детали, которая едет за машиной.
local function ribbon(color: Color3, wide: number, life: number, alpha: number): Worn
	local tail = part("Block", V(wide, 0.2, 0.2), color, M.SmoothPlastic, 1)
	local trails = {}
	for s = -1, 1, 2 do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = V(s * wide / 2 - 0.45, 0, 0), V(s * wide / 2 + 0.45, 0, 0)
		a.Parent, b.Parent = tail, tail
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Color = ColorSequence.new(color)
		trail.Transparency = NumberSequence.new(alpha, 1)
		trail.Lifetime = life
		trail.FaceCamera = false
		trail.LightInfluence = 1
		trail.Enabled = false
		trail.Parent = tail
		table.insert(trails, trail)
	end
	return { show = function(robot, _, on)
		if on then
			tail.Parent = folder
			local p = (robot.CFrame * at(0, 0, 1.9)).Position
			tail.CFrame = robot.CFrame.Rotation + V(p.X, 0.32, p.Z)
		end
		for _, trail in trails do
			trail.Enabled = on -- след остаётся лежать, пока сам не растает
		end
	end }
end

-- Капли с машины: летят вниз по дуге и начинают заново.
local function drops(color: Color3, count: number, size: number): Worn
	local list = {}
	for n = 1, count do
		list[n] = part("Ball", Vector3.one * size * (0.7 + n % 3 * 0.25), color, M.SmoothPlastic, 0.1)
	end
	return { show = function(robot, t, on)
		visible(list, on)
		if on then
			for n, p in list do
				local k = (t * 1.7 + n / count) % 1
				local a = n * 2.4
				p.CFrame = at(robot.Position + V(math.cos(a) * (1.4 + k), 1.6 - k * k * 3, math.sin(a) * (1.8 + k)))
			end
		end
	end }
end

local function both(a: Worn, b: Worn): Worn
	return { show = function(robot, t, on)
		a.show(robot, t, on)
		b.show(robot, t, on)
	end }
end

function MAKE.oil()
	return both(ribbon(rgb(24, 20, 32), 2.4, 1.6, 0.15), drops(rgb(30, 26, 40), 4, 0.5))
end

function MAKE.slime()
	return both(ribbon(rgb(120, 215, 60), 2.4, 1, 0.35), drops(rgb(130, 224, 70), 8, 0.75))
end

-- Помехи: над антенной бьются короткие молнии.
function MAKE.glitch()
	local bolts = {}
	for n = 1, 9 do
		bolts[n] = part("Block", V(0.16, 0.16, 1), if n % 3 == 0 then rgb(255, 255, 255) else ItemsFx.COLORS.glitch)
	end
	local random = Random.new()
	local nextAt = 0
	local shape: { Vector3 } = {}
	return { show = function(robot, t, on)
		visible(bolts, on)
		if not on then
			return
		end
		if t >= nextAt then -- новая форма несколько раз в секунду
			nextAt = t + (if calm() then 0.6 else 0.11)
			for arm = 0, 2 do
				local a = random:NextNumber(0, PI * 2)
				local spot = V(0, 4.6, 0)
				for k = 0, 3 do
					shape[arm * 4 + k + 1] = spot
					spot += V(math.cos(a) * 0.6 + random:NextNumber(-0.6, 0.6), random:NextNumber(0, 0.9), math.sin(a) * 0.6 + random:NextNumber(-0.6, 0.6))
				end
			end
		end
		for arm = 0, 2 do
			for k = 1, 3 do
				local a, b = robot.Position + shape[arm * 4 + k], robot.Position + shape[arm * 4 + k + 1]
				local bolt = bolts[arm * 3 + k]
				bolt.Size = V(0.16, 0.16, (b - a).Magnitude + 0.1)
				bolt.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
		end
	end }
end

-- Новая поездка: убираем всё старое.
function ItemsFx.clear(world: Instance)
	for _, pop in pops do
		pop.ring:Destroy()
		for _, bit in pop.bits do
			bit:Destroy()
		end
	end
	table.clear(pops)
	folder.Parent = world
end

-- Каждый кадр. clock: секунды поездки, по ним действуют эффекты.
local before = os.clock()
function ItemsFx.update(robot: BasePart, effects: Items.Effects, clock: number)
	local t = os.clock()
	movePops(math.clamp(t - before, 0, 0.1))
	before = t
	for kind, make in MAKE do
		local left = (effects[kind] or 0) - clock
		local on = left > 0
		if on and left < BLINK then
			on = t * (if calm() then 2 else 6) % 1 < 0.6
		end
		if on and not worn[kind] then
			worn[kind] = make()
		end
		if worn[kind] then
			worn[kind].show(robot, t, on)
		end
	end
end

return ItemsFx
