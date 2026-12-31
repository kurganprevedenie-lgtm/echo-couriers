-- Вокруг персонажа в сцене после доставки (klarik9107): соседи хлопают и подходят на общее фото, погода и вечер как на карте,
-- пружина и сияние у коробки, конфетти по теме карты, вспышка фото. Правила src/shared/SceneShow.luau, зовёт Cutscene.luau.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Gait = require(Shared:WaitForChild("Gait"))
local Riders = require(Shared:WaitForChild("Riders"))
local Daylight = require(Shared:WaitForChild("Daylight"))
local SceneShow = require(Shared:WaitForChild("SceneShow"))
local Pace = require(Shared:WaitForChild("Pace"))
local Dances = require(script.Parent:WaitForChild("Dances"))
local FaceRig = require(script.Parent:WaitForChild("FaceRig"))
local Confetti = require(script.Parent:WaitForChild("Confetti")) :: any
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local SceneExtras = {}

local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, pi = math.sin, math.pi
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local PIECES, FALL = 34, 40

local folder: Folder? = nil
local guests: { { animate: (number) -> any, face: any } } = {}
local pieces: { { part: Part, i: number } } = {}
local drops: { Part } = {}
local coils: { Part } = {}
local rays: { Part } = {}
local center, box = Vector3.zero, CFrame.identity
local rises, weather = false, nil :: string?

local pace, weak = Pace.new(), false -- на слабом телефоне соседей и конфетти меньше
RunService.Heartbeat:Connect(function(dt)
	weak = Pace.feed(pace, dt)
end)

local gui = Instance.new("ScreenGui") -- рамка снимка и мягкая вспышка
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.Enabled = "ScenePhoto", false, true, false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local flash = Instance.new("Frame")
flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency, flash.BorderSizePixel = UDim2.fromScale(1, 1), rgb(255, 250, 236), 1, 0
flash.Parent = gui
local frame = Instance.new("Frame")
frame.AnchorPoint, frame.Position, frame.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.45), UDim2.fromScale(0.9, 0.78)
frame.BackgroundTransparency = 1
frame.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = frame
local border = Instance.new("UIStroke")
border.Color, border.Thickness, border.Transparency = rgb(255, 250, 236), 12, 1
border.Parent = frame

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

-- Сосед хлопает в такт, перед фото идёт на своё место и поднимает руку.
local function clap(i: number, spot: Vector3): (number, number) -> any
	return function(t)
		local x, z, step = SceneShow.guest(i, t)
		local face = math.atan2(x, z) * 0.7 -- вполоборота к персонажу
		if t > SceneShow.GROUP + 0.4 then
			face = 0
		end
		local at = move(spot + V(x, 0.05, z)) * turn(0, face, 0)
		if step > 0 then
			local g = Gait.pose(t * 13, step, false)
			return { root = at * move(0, g.bob, 0) * turn(0, 0, g.roll * 0.6), armL = turn(g.armL, 0, 0), armR = turn(g.armR, 0, 0) }
		end
		local beat = sin(t * 11 + i)
		local posing = t > SceneShow.GROUP + 0.4
		local hop = if posing then 0 else math.abs(sin(t * 5.5 + i)) * 0.25
		return {
			root = at * move(0, hop, 0) * turn(0, 0, sin(t * 2.7 + i) * 0.05), head = turn(-0.05, sin(t * 1.3 + i) * 0.12, 0),
			armL = turn(if posing then 0.4 else 1.5, 0, if posing then 0 else beat * 0.3), armR = turn(if posing then 2.6 else 1.5, 0, if posing then sin(t * 8) * 0.25 else -beat * 0.3),
			wingL = turn(0, 0, beat * 0.4), wingR = turn(0, 0, -beat * 0.4),
		}
	end
end

-- actorOf: как собрать персонажа (Cutscene.actor)
function SceneExtras.show(stage: Instance, spot: Vector3, gift: CFrame, index: number, actorOf: (string, number, number, number) -> Model, lamp: SpotLight)
	SceneExtras.hide()
	local confetti: any = Confetti[Level.id] or Confetti.dock
	local f = Instance.new("Folder")
	f.Name = "SceneExtras"
	folder, center, box = f, spot, gift
	local hero = Level.routes[index].id
	-- Соседи: жители этой карты, кроме героя сцены.
	local people = {}
	for _, who in Level.peopleOf(Level.id) do
		if who.id ~= hero then
			table.insert(people, who.id)
		end
	end
	for i = 1, math.min(if weak then 2 else SceneShow.GUESTS, #people) do
		local id = people[(index * 3 + i - 1) % #people + 1]
		local tall = 4.6 * math.clamp(Riders.get(id).size, 0.8, 1.15)
		local model = actorOf(id, i, tall, 4)
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.CastShadow = false
			end
		end
		model.Parent = f
		local groups = Dances.get(id).groups
		table.insert(guests, { animate = Dances.rig(model, { beat = 1, sounds = {}, colors = {}, groups = groups, dance = clap(i, spot) }, CFrame.identity), face = FaceRig.new(model) })
	end
	rises = confetti[3] > 0
	for i = 1, if weak then 12 else PIECES do
		local size = confetti[2] * (0.5 + i % 3 * 0.2)
		local flat = not rises
		pieces[i] = { i = i, part = part(if flat then V(size, 0.06, size * 0.7) else V(size, size, size), confetti[1][i % #confetti[1] + 1], 1, if i % 4 == 0 then NEON else SMOOTH, rises) }
	end
	-- Погода как на карте.
	weather = workspace:FindFirstChild("EchoCouriersWorld") and (workspace :: any).EchoCouriersWorld:GetAttribute("Fall") or nil
	if weather then
		for i = 1, if weak then 14 else FALL do
			drops[i] = part(if weather == "snow" then V(0.24, 0.24, 0.24) else V(0.06, 1.5, 0.06), if weather == "snow" then rgb(255, 255, 255) else rgb(170, 210, 250), 0.25, SMOOTH, weather == "snow")
		end
	end
	for i = 1, 5 do -- пружина под подарком
		coils[i] = part(V(1.1, 0.14, 1.1), if i % 2 == 0 then rgb(255, 206, 78) else rgb(220, 228, 240), 1, SMOOTH, true)
	end
	for i = 1, 6 do -- лучи за подарком
		rays[i] = part(V(0.24, 3.2, 0.06), rgb(255, 236, 170), 1, NEON)
	end
	-- Вечером свет теплее и ярче: видно лица.
	local dark = Daylight.dark(Level.id, (index - 1) / math.max(#Level.routes - 1, 1))
	lamp.Brightness = 2.1 + dark * 1.3
	lamp.Color = rgb(255, 246, 228):Lerp(rgb(255, 206, 150), dark)
	f.Parent = stage
	gui.Enabled = true
	SceneExtras.update(0)
end

function SceneExtras.update(t: number)
	if not folder then
		return
	end
	for i, g in guests do
		g.animate(t)
		FaceRig.update(g.face, t, i * 3, if t > SceneShow.OPEN then math.abs(sin(t * 7 + i)) * 0.7 else 0)
	end
	for _, piece in pieces do
		local x, y, z, spin = SceneShow.confetti(piece.i, t, rises)
		piece.part.Transparency = if x then 0.05 else 1
		if x then
			piece.part.CFrame = move(center + V(x, y, z)) * turn(spin, spin * 0.7, 0)
		end
	end
	for i, p in drops do
		local x, z = (i * 0.618 % 1 - 0.5) * 34, (i * 0.7549 % 1) * 16 - 7
		local fall = (t * (if weather == "snow" then 2.4 else 22) + i * 1.7) % 13
		p.CFrame = move(center + V(x + (if weather == "snow" then sin(t + i) * 0.8 else 0), 13 - fall, z))
	end
	local lid = SceneShow.lid(t)
	local out = SceneShow.glide(t, SceneShow.OPEN + 0.1, SceneShow.OPEN + 0.7)
	for i, p in coils do
		p.Transparency = if out > 0.05 then 0 else 1
		local stretch = out * (0.42 + (lid - 1) * 0.12)
		p.CFrame = box * move(0, 1.2 + (i - 1) * stretch, 0) * turn(0.16, i * 1.3, 0)
	end
	local soft = if calm() then 0.8 else 0.62 + sin(t * 4) * 0.08
	for i, p in rays do
		p.Transparency = if out > 0.5 then soft else 1
		p.CFrame = box * move(0, 3.7, 1.1) * turn(0, 0, i / 6 * pi + t * 0.5)
	end
	-- Снимок: рамка и короткая вспышка, в спокойном режиме без вспышки.
	local s = t - SceneShow.PHOTO
	border.Transparency = 1 - SceneShow.glide(t, SceneShow.PHOTO - 0.25, SceneShow.PHOTO)
	flash.BackgroundTransparency = if s < 0 or calm() then 1 else math.min(0.35 + s * 2.4, 1)
end

function SceneExtras.hide()
	gui.Enabled = false
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, list in { guests, pieces, drops, coils, rays } :: { any } do
		table.clear(list)
	end
end

return SceneExtras
