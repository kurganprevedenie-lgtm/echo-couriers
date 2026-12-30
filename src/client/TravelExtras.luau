-- Переезд красивее (klarik9107): ворота старой и новой карты, кольцо между мирами, облака в три слоя, погода в пути,
-- титры новой карты и мягкий выход из сцены. Время и правила src/shared/TravelPlan.luau, зовёт Travel.luau.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Plan = require(Shared:WaitForChild("TravelPlan"))
local Pace = require(Shared:WaitForChild("Pace"))
local CellShow = require(Shared:WaitForChild("CellShow"))
local Gates = require(script.Parent:WaitForChild("TravelGates"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local TravelExtras = {}

local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local DROPS, PUFFS, RING = 36, 15, 16
local GATE = V(0, 0, 9.5) -- ворота стоят за транспортом, перед декорациями карты

local pace, weak = Pace.new(), false

type Gate = { body: PetModel.Body, at: CFrame, arriving: boolean }
local root: Folder? = nil
local road: Folder? = nil
local gates: { Gate } = {}
local ring: { Part } = {}
local drops: { Part } = {}
local puffs: { { part: Part, x: number, y: number, z: number, speed: number } } = {}
local airs: { { any } } = {}
local way = Vector3.zero
local newer = false

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Enabled = "TravelTitle", false, true, 9, false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local card = Instance.new("Frame")
card.AnchorPoint, card.Position, card.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.07), UDim2.new(0.86, 0, 0, 92)
card.BackgroundColor3 = rgb(23, 30, 50)
card.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(560, 92)
limit.Parent = card
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = card
local stripe = Instance.new("UIStroke")
stripe.Thickness = 4
stripe.Parent = card
local function text(y: number, h: number, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Position, label.Size = 1, UDim2.new(0, 14, 0, y), UDim2.new(1, -28, 0, h)
	label.Font, label.TextScaled, label.TextColor3 = Enum.Font.GothamBlack, true, color
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size
	cap.Parent = label
	label.Parent = card
	return label
end
local nameLabel = text(10, 46, 38, rgb(255, 241, 202))
local stopLabel = text(58, 22, 18, rgb(150, 205, 255))

-- Затемнение после сцены: даже если её пропустили, новая карта проступает плавно.
local veil = Instance.new("ScreenGui")
veil.Name, veil.ResetOnSpawn, veil.IgnoreGuiInset, veil.DisplayOrder, veil.Enabled = "TravelVeil", false, true, 10, false
veil.Parent = gui.Parent
local shade = Instance.new("Frame")
shade.Size, shade.BackgroundColor3, shade.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(), 0
shade.Parent = veil
local fading = 1

RunService.Heartbeat:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	if fading < 1 then
		fading = math.min(fading + math.min(dt, 0.05) / Plan.FADE, 1)
		shade.BackgroundTransparency = fading
		veil.Enabled = fading < 1
	end
end)

local function part(size: Vector3, color: Color3, alpha: number, material: Enum.Material, egg: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.Parent = road
	return p
end

local function gate(id: string, at: Vector3, arriving: boolean)
	local body = PetModel.make("Gate", Gates.build[id] or Gates.build.dock)
	body.pivots = { L = V(0, 0, 0), R = V(0, 0, 0), up = V(0, 0, 0), spin = V(if id == "airport" then Gates.half + 9 else 0, Gates.spin[id] or 0, 0) }
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	body.model.Parent = root
	table.insert(gates, { body = body, at = move(at + GATE), arriving = arriving })
end

local SHAPES: { [string]: { any } } = { -- размер частицы и круглая ли она
	spark = { V(1.2, 0.14, 0.14), false }, snow = { V(0.5, 0.5, 0.5), true }, petal = { V(0.8, 0.12, 0.55), true }, bubble = { V(0.9, 0.9, 0.9), true },
	leaf = { V(0.9, 0.1, 0.6), true }, crumb = { V(0.45, 0.4, 0.45), false }, ember = { V(0.5, 0.5, 0.5), true }, feather = { V(1.3, 0.1, 0.4), true }, confetti = { V(0.7, 0.06, 0.5), false },
}
local GLOW = { spark = true, ember = true }

local function look(p: Part, air: { any }, i: number)
	local kind, c = air[1], air[2]
	local shape = SHAPES[kind]
	p.Size = shape[1] * (0.7 + i % 4 * 0.2)
	p.Color = if kind == "confetti" then ({ rgb(255, 146, 196), rgb(255, 212, 92), rgb(110, 224, 196) })[i % 3 + 1] else rgb(c[1], c[2], c[3])
	p.Material = if GLOW[kind] then NEON else SMOOTH
	p.Transparency = if kind == "bubble" then 0.45 else 0.1
	local mesh = p:FindFirstChildOfClass("SpecialMesh")
	if mesh then
		mesh.MeshType = if shape[2] then Enum.MeshType.Sphere else Enum.MeshType.Brick
	end
end

function TravelExtras.show(stage: Instance, here: Vector3, between: Vector3, there: Vector3, from: string, to: string, name: string)
	TravelExtras.clear()
	local f, r = Instance.new("Folder"), Instance.new("Folder")
	f.Name, r.Name = "TravelExtras", "TravelRoad"
	root, road, way, newer = f, r, between, false
	gate(from, here, false)
	gate(to, there, true)
	airs = { Plan.air[from] or Plan.air.dock, Plan.air[to] or Plan.air.dock }
	for i = 1, if weak then 14 else DROPS do
		drops[i] = part(V(1, 1, 1), rgb(255, 255, 255), 0, SMOOTH, true)
		look(drops[i], airs[1], i)
	end
	-- Облака в три слоя: ближние быстрее дальних.
	for i = 1, if weak then 6 else PUFFS do
		local layer = i % 3
		local wide = 9 + layer * 9
		local p = part(V(wide, wide * 0.34, wide * 0.4), rgb(255, 255, 255):Lerp(rgb(150, 160, 210), layer * 0.3), 0.55 + layer * 0.12, SMOOTH, true)
		puffs[i] = { part = p, x = i * 0.618 % 1 * 150, y = (i * 0.7549 % 1) * 30 - 4, z = 22 + layer * 14, speed = 34 - layer * 11 }
	end
	-- Кольцо цветов новой карты: через него въезжаем в другой мир.
	local style = CellShow.styles[to] or CellShow.styles.dock
	for i = 1, RING do
		local c = style.colors[i % 2 + 1]
		ring[i] = part(V(2.4, 3.6, 1.8), rgb(c[1], c[2], c[3]), 0, if i % 2 == 0 then NEON else SMOOTH, style.shape == "egg")
	end
	local first = style.colors[1]
	stripe.Color = rgb(first[1], first[2], first[3])
	nameLabel.Text = name
	stopLabel.Text = `Карта {table.find(Level.ids, to) or 1} из {#Level.ids}`
	f.Parent = stage
	gui.Enabled = true
	fading, veil.Enabled = 1, false
end

function TravelExtras.update(t: number)
	if not root or not road then
		return
	end
	local quiet = calm()
	for _, g in gates do
		local seen = if g.arriving then t >= Plan.ARRIVE else t < Plan.ROAD
		g.body.model.Parent = if seen then root else nil
		if seen then
			local open = Plan.gate(t, g.arriving)
			local slide = open * (Gates.half + 1)
			PetModel.place(g.body, g.at, { L = move(-slide, 0, 0), R = move(slide, 0, 0), up = move(0, open * 19, 0), spin = turn(0, 0, -t * 1.4) })
		end
	end
	local driving = t >= Plan.ROAD and t < Plan.ARRIVE
	road.Parent = if driving then root else nil
	if driving then
		if Plan.old(t) < 0.5 and not newer then -- пролетели кольцо: погода уже новая
			newer = true
			for i, p in drops do
				look(p, airs[2], i)
			end
		end
		local air = airs[if newer then 2 else 1]
		local shrink = math.abs(Plan.old(t) * 2 - 1) -- у самого кольца частицы редеют
		for i, p in drops do
			local x, y, z = Plan.drop(i, t, air[3], air[4])
			p.CFrame = move(way + V(x, if shrink < i / #drops then -60 else y, z)) * turn(t * 2 + i, i, t)
		end
		for _, puff in puffs do
			puff.part.CFrame = move(way + V((puff.x - puff.speed * (t - Plan.ROAD)) % 150 - 75, puff.y, puff.z))
		end
		local x = Plan.ring(t)
		for i, p in ring do
			local a = i / #ring * pi * 2 + (if quiet then 0 else t * 0.8)
			p.CFrame = move(way + V(x, 5 + sin(a) * 15, 1 + cos(a) * 13)) * turn(a, 0, 0)
		end
	end
	local shown = Plan.title(t)
	card.Position = UDim2.new(0.5, 0, 0.07, math.round((1 - shown) * -190))
	card.Visible = shown > 0
end

function TravelExtras.clear()
	for _, g in gates do
		g.body.model:Destroy()
	end
	if road then
		road:Destroy()
	end
	if root then
		root:Destroy()
	end
	root, road = nil, nil
	for _, list in { gates, ring, drops, puffs } :: { any } do
		table.clear(list)
	end
	gui.Enabled = false
end

-- Сцена кончилась или её пропустили.
function TravelExtras.hide()
	if root then
		TravelExtras.clear()
		fading, shade.BackgroundTransparency, veil.Enabled = 0, 0, true
	end
end

return TravelExtras
