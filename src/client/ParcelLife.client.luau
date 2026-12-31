-- Посылки, открытки и мелочи красиво (klarik9107): упаковка по карте в багажнике, у точки и в полёте, звон хрупкой,
-- бегущие по стрелке украшения, блеск и ореол открыток, рисунок карты на листке, печать чека.
-- Числа в src/shared/ParcelShow.luau, модели в ParcelModels.luau. Checkpoint, PostcardView и UiReceipt не меняем, только смотрим на их детали.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Daylight = require(Shared:WaitForChild("Daylight"))
local Lang = require(Shared:WaitForChild("Lang"))
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local ParcelShow = require(Shared:WaitForChild("ParcelShow"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Postcards = require(Shared:WaitForChild("Postcards"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local ParcelModels = require(script.Parent:WaitForChild("ParcelModels"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local screens = Players.LocalPlayer:WaitForChild("PlayerGui")
local rgb, V, move, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local INK, CREAM, RED = rgb(26, 32, 52), rgb(255, 250, 236), rgb(226, 62, 62)
local BOX = rgb(214, 160, 100) -- цвет обычной посылки в SkinModel и Doorstep: по нему её узнаём

local folder = Instance.new("Folder")
folder.Name = "ParcelLife"
folder.Parent = workspace
local pace, clock, look = Pace.new(), 0, 0

local function part(size: Vector3, color: Color3, ball: boolean?): Part
	local p = Instance.new("Part")
	p.Shape = if ball then Enum.PartType.Ball else Enum.PartType.Block
	p.Size, p.Color, p.Material = size, color, Enum.Material.Neon
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

-- Упаковки ----------------------------------------------------------------------
type Wrap = { body: PetModel.Body, base: number }
local wraps: { [string]: Wrap } = {} -- cart: в багажнике, goal: над точкой, fly: летит к получателю
local key = ""
local runners: { PetModel.Body } = {}
local rang, crashes = -10, 0
local carried: BasePart? = nil
local link: RBXScriptConnection? = nil
local ribbon: BasePart? = nil

local function hide(body: PetModel.Body)
	if body.model.Parent then
		body.model.Parent = nil
	end
end

local function rebuild(id: string, trait: string)
	for _, w in wraps do
		w.body.model:Destroy()
	end
	for _, r in runners do
		r.model:Destroy()
	end
	table.clear(runners)
	for name, scale in { cart = 1, goal = 1.5, fly = 1 } do
		local body = ParcelModels.pack(id, trait, scale)
		for _, piece in body.pieces do
			piece.part.CastShadow = false
		end
		if name == "goal" then -- украшение карты на крышке
			local top = ParcelModels.ornament(id, 1.5)
			PetModel.place(top, CFrame.identity, {})
			runners[4] = top
		end
		wraps[name] = { body = body, base = scale }
	end
	for n = 1, 3 do
		runners[n] = ParcelModels.ornament(id, 1.5)
	end
	for _, r in runners do
		for _, piece in r.pieces do
			piece.part.CastShadow = false
		end
	end
end

local function put(body: PetModel.Body, at: CFrame, grow: number?)
	PetModel.place(body, at, {}, grow)
	if body.model.Parent ~= folder then
		body.model.Parent = folder
	end
end

-- Номер поездки узнаём по точке доставки: она стоит у нужной двери.
local function legOf(model: Instance): number
	local base = model:FindFirstChildWhichIsA("BasePart")
	if base then
		for n, r in Level.routes do
			if (r.gx - base.Position.X) ^ 2 + (r.gz - base.Position.Z) ^ 2 < 1 then
				return n
			end
		end
	end
	return 1
end

local function driver(): BasePart?
	for _, c in world:GetChildren() do
		if c.Name == "Robot" and c:IsA("BasePart") and not c:GetAttribute("Echo") then
			return c
		end
	end
	return nil
end

-- Посылка в тележке этой машины: деталь цвета картона и лента поверх неё.
local function boxOf(root: BasePart): (BasePart?, BasePart?)
	for _, m in world:GetChildren() do
		if m.Name == "SkinCar" then
			for _, p in m:GetChildren() do
				if p:IsA("BasePart") and p.Color == BOX and (p.Position - root.Position).Magnitude < 9 then
					for _, q in m:GetChildren() do
						if q ~= p and q:IsA("BasePart") and math.abs(q.Size.X / p.Size.X - 0.35 / 1.8) < 0.01 and math.abs(q.Size.Y / p.Size.Y - 1.52 / 1.5) < 0.01 then
							return p, q
						end
					end
				end
			end
		end
	end
	return nil, nil
end

local me: BasePart? = nil
local function seat()
	local p = carried
	local w = wraps.cart
	if not w then
		return
	end
	if not (p and p.Parent and me and me.Parent) or me:GetAttribute("Empty") then
		hide(w.body)
		return
	end
	p.Transparency = 1
	if ribbon then
		ribbon.Transparency = 1
	end
	put(w.body, p.CFrame * move(0, 0, 0) * turn(0, 0, ParcelShow.shiver(clock - rang, calm())), p.Size.X / 1.8)
end

local function carry(p: BasePart?, r: BasePart?)
	if p == carried then
		return
	end
	if link then
		link:Disconnect()
		link = nil
	end
	carried, ribbon = p, r
	if p then -- едем точно вместе с тележкой, без отставания на кадр
		link = p:GetPropertyChangedSignal("CFrame"):Connect(seat)
	end
end

-- Осколки света от хрупкой посылки
local shards: { Part } = {}
for n = 1, 6 do
	shards[n] = part(V(0.28, 0.28, 0.06), if n % 2 == 0 then rgb(190, 240, 255) else rgb(255, 255, 255))
end

-- Открытки ----------------------------------------------------------------------
type Card = { part: BasePart, halo: Part }
local cards: { Card } = {}
local stars: { Part } = {}
for n = 1, 8 do
	stars[n] = part(V(0.3, 0.3, 0.3), if n % 2 == 0 then rgb(255, 226, 120) else rgb(255, 255, 255))
	stars[n].Name = "Glitter"
end
local function findCards()
	for _, c in cards do
		c.halo:Destroy()
	end
	table.clear(cards)
	for _, m in world:GetChildren() do
		local p = if m.Name == "Postcard" then m:FindFirstChildWhichIsA("BasePart", true) else nil
		if p then
			local halo = part(V(0.06, 6, 6), rgb(255, 236, 160))
			halo.Name, halo.Shape = "Halo", Enum.PartType.Cylinder
			halo.CFrame = move(p.Position.X, 0.12, p.Position.Z) * turn(0, 0, math.pi / 2)
			halo.Parent = folder
			table.insert(cards, { part = p, halo = halo })
		end
	end
end

-- Листок открытки: сверху рисунок карты, крестик показывает, где она лежала.
local function frame(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, spin: number?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.Rotation = color, 0, spin or 0
	f.Parent = parent
	return f
end
local picture: Frame? = nil
local drawn = ""
local function draw(paper: GuiObject)
	local words = {}
	for _, l in paper:GetChildren() do
		if l:IsA("TextLabel") then
			words[l.Text] = true
		end
	end
	for map, lines in Postcards.story do
		for n, text in lines do
			if words[text] or words[Lang.english(text)] then
				if drawn == map .. n and picture and picture.Parent then
					return
				end
				if picture then
					picture:Destroy()
				end
				drawn = map .. n
				local side, pack = 116, ParcelShow.maps[map]
				local size = Level.sizeOf(map)
				local card = frame(paper, 330, -50, side + 12, side + 12, rgb(255, 255, 255), 5)
				card.Name, card.ZIndex = "MapPicture", 0 -- выглядывает из-за листка
				local field = frame(card, side / 2 + 6, side / 2 + 6, side, side, CREAM:Lerp(rgb(pack.box[1], pack.box[2], pack.box[3]), 0.22))
				field.ZIndex = 0
				local step = side / ParcelShow.CELLS
				for _, r in ParcelShow.sketch(Level.maps[map]) do
					frame(field, (r[1] + r[3] / 2) * step, (r[2] + 0.5) * step, r[3] * step + 0.5, step + 0.5, rgb(pack.box[1], pack.box[2], pack.box[3])).ZIndex = 0
				end
				local spot = Postcards.places[map][n]
				for _, a in { 45, -45 } do
					local bar = frame(field, (spot[1] / size + 0.5) * side, (spot[2] / size + 0.5) * side, 16, 4, RED, a)
					bar.Name, bar.ZIndex = "Cross", 0
				end
				picture = card
				return
			end
		end
	end
end

-- Чек: щель принтера, буквы по одной, потом печать карты.
local lines: { TextLabel } = {}
local slot: Frame? = nil
local seal: Frame? = nil
local printed: number? = nil
local function startPrint(paper: GuiObject)
	if not slot then
		local bar = frame(paper, 98, 0, 212, 12, INK)
		bar.Name = "Slot"
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = bar
		slot = bar
		for _, l in paper:GetChildren() do
			if l:IsA("TextLabel") then
				table.insert(lines, l)
			end
		end
		table.sort(lines, function(a, b)
			return a.Position.Y.Offset < b.Position.Y.Offset
		end)
	end
	if seal then
		seal:Destroy()
	end
	local pack = ParcelShow.maps[Level.id] or ParcelShow.maps.dock
	local color = rgb(pack.box[1], pack.box[2], pack.box[3])
	local ring = frame(paper, 164, 72, 44, 44, color, -14)
	ring.Name, ring.BackgroundTransparency, ring.Visible = "Seal", 1, false
	for _, thick in { 44, 32 } do
		local f = if thick == 44 then ring else frame(ring, 22, 22, thick, thick, color)
		f.BackgroundTransparency = if thick == 44 then 1 else 0.75
		local round, edge = Instance.new("UICorner"), Instance.new("UIStroke")
		round.CornerRadius, round.Parent = UDim.new(0.5, 0), f
		edge.Color, edge.Thickness, edge.Transparency, edge.Parent = color, if thick == 44 then 3 else 0, 0.2, f
	end
	for n = 0, 2 do
		frame(ring, 22, 22, 24, 5, color, n * 60)
	end
	seal = ring
	printed = 0
end

RunService.RenderStepped:Connect(function(dt)
	if not script.Parent then
		return
	end
	local weak = Pace.feed(pace, dt)
	clock += dt
	look -= dt
	local point = world:FindFirstChild("Checkpoint")
	if look <= 0 then
		look = 0.3
		me = driver()
		local trait = if point then ParcelShow.trait(legOf(point)) else "plain"
		local want = Level.id .. trait
		if want ~= key then
			key = want
			rebuild(Level.id, trait)
		end
		if me then
			carry(boxOf(me))
		end
		local n = 0
		for _, m in world:GetChildren() do
			if m.Name == "Postcard" then
				n += 1
			end
		end
		if n ~= #cards or cards[1] and not cards[1].part:IsDescendantOf(world) then
			findCards()
		end
	end

	-- Багажник и звон
	local bumps = if me then me:GetAttribute("Crashes") or 0 else 0
	if bumps > crashes and me and not me:GetAttribute("Empty") and string.sub(key, -7) == "fragile" then
		rang = clock
		SoundFx.cue("spoonA", 0.35, 1.7, 0.8)
	end
	crashes = bumps
	seat()
	local since = clock - rang
	for n, s in shards do
		local on = since < 0.7 and carried ~= nil and not calm()
		s.Parent = if on then folder else nil
		if on and carried then
			local a = n * math.pi / 3
			s.CFrame = move(carried.Position + V(math.cos(a) * since * 6, 1 + since * 7 - since * since * 12, math.sin(a) * since * 6)) * turn(since * 9, a, 0)
			s.Transparency = since / 0.7
		end
	end

	-- Точка доставки: наша коробка вместо обычной
	local goal, runs = wraps.goal, runners
	local hung: BasePart? = nil
	if point then
		for _, p in point:GetChildren() do
			if p:IsA("BasePart") and math.abs(p.Size.Y - 2.2) < 0.01 and math.abs(p.Size.X - 2.6) < 0.01 then
				hung = p
			elseif p:IsA("BasePart") and math.abs(p.Size.Y - 2.3) < 0.01 then
				p.Transparency = 1
			end
		end
	end
	if goal and hung then
		hung.Transparency = 1
		put(goal.body, hung.CFrame)
		put(runs[4], hung.CFrame * move(0, 0.75 * goal.body.scale + 0.15, 0))
	elseif goal then
		hide(goal.body)
		hide(runs[4])
	end

	-- Полёт к получателю
	local door = world:FindFirstChild("Doorstep") or workspace:FindFirstChild("Doorstep")
	local flying: BasePart? = nil
	for _, p in if door then door:GetChildren() else {} do
		if p.Name == "Parcel" and p:IsA("BasePart") then
			p.Transparency = 1
			if p.Color == BOX then
				flying = p
			end
		end
	end
	if wraps.fly then
		if flying then
			put(wraps.fly.body, flying.CFrame)
		else
			hide(wraps.fly.body)
		end
	end

	-- По стрелке бегут украшения карты
	local guide = world:FindFirstChild("Guide")
	local shaft: BasePart? = nil
	for _, p in if guide then guide:GetChildren() else {} do
		if p.ClassName == "Part" and (p :: BasePart).Material == Enum.Material.Neon then
			shaft = p :: BasePart
			break
		end
	end
	for n = 1, 3 do
		local r = runs[n]
		if r then
			if shaft and shaft.Size.Z > 4 and not (weak and n > 1) then
				local k = (clock * (if calm() then 0.12 else 0.35) + n / 3) % 1
				local grow = math.min(1, k * 5, (1 - k) * 5) * shaft.Size.X / 1.5
				put(r, shaft.CFrame * move(0, 0.35, shaft.Size.Z * (0.5 - k)), math.max(grow, 0.02))
			else
				hide(r)
			end
		end
	end

	-- Открытки
	local near, best = nil, ParcelShow.NEAR
	local dark = Daylight.dark(Level.id, 0.5)
	for _, c in cards do
		c.halo.Transparency = ParcelShow.halo(dark, clock)
		local gap = if me then (V(me.Position.X, 0, me.Position.Z) - V(c.part.Position.X, 0, c.part.Position.Z)).Magnitude else 99
		if gap < best and c.part:IsDescendantOf(world) then
			near, best = c, gap
		end
	end
	local shine = if near then ParcelShow.glitter(best) else 0
	for n, s in stars do
		local on = near ~= nil and shine > 0.02 and not (weak and n > 3)
		s.Parent = if on then folder else nil
		if on and near then
			local a = clock * (if calm() then 0.4 else 1.3) + n * math.pi / 4
			local blink = 0.5 + 0.5 * math.sin(clock * 5 + n * 2)
			s.CFrame = move(near.part.Position + V(math.cos(a) * 2.6, math.sin(n * 1.9 + clock) * 1.3, math.sin(a) * 2.6)) * turn(a, a, 0.8)
			s.Transparency = 1 - shine * (if calm() then 0.6 else blink)
		end
	end

	-- Листок и чек
	local cardGui = screens:FindFirstChild("PostcardUi") :: ScreenGui?
	local paper = if cardGui and cardGui.Enabled then cardGui:FindFirstChild("Paper") else nil
	if paper then
		draw(paper :: GuiObject)
	end
	local bill = screens:FindFirstChild("ReceiptUi")
	local receipt = if bill then bill:FindFirstChild("Receipt") :: GuiObject? else nil
	if receipt and receipt.Visible then
		if not printed then
			startPrint(receipt)
		end
		local t = (printed :: number) + dt
		printed = t
		for n, l in lines do
			l.MaxVisibleGraphemes = if calm() then -1 else ParcelShow.typed(n, utf8.len(l.Text) or #l.Text, t)
		end
		if seal then
			seal.Visible = t > 1.4 or calm()
		end
	else
		printed = nil
	end
end)
