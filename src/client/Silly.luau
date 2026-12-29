-- Смешная авария: летят шапка, гайки и звёздочки, над роботом кружатся звёзды, эхо ворчит. Только картинка.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Silly = {}
local rgb = Color3.fromRGB
local GOLD, IRON, DARK = rgb(255, 215, 80), rgb(190, 200, 220), rgb(50, 58, 80)
local HATS = { rgb(255, 105, 125), rgb(110, 205, 255), rgb(79, 238, 187), rgb(200, 130, 255) }
local WORDS = { "Эй!", "Это же я!", "Ой-ой!", "Моя шапка!", "Аккуратнее!", "Бип!", "Сам такой!" }

-- Деталь, приклеенная к основе. Одна основа летит, остальные за ней.
local function piece(root: Part?, shape: Enum.PartType, size: Vector3, at: CFrame, color: Color3, neon: boolean?): Part
	local p = Instance.new("Part")
	p.Name = "Debris"
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.CastShadow, p.CanQuery, p.CanTouch = false, false, false
	if root then
		p.CanCollide, p.Massless = false, true
		p.CFrame = root.CFrame * at
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = root, p
		weld.Parent = p
		p.Parent = root
	else
		p.CFrame = at
	end
	return p
end

local BUILD = {}
function BUILD.hat(at: CFrame): Part
	local color = HATS[math.random(#HATS)]
	local brim = piece(nil, Enum.PartType.Cylinder, Vector3.new(0.3, 3, 3), at, color)
	piece(brim, Enum.PartType.Ball, Vector3.new(2.1, 2.1, 2.1), CFrame.new(0.25, 0, 0), color)
	piece(brim, Enum.PartType.Cylinder, Vector3.new(0.35, 2.3, 2.3), CFrame.new(0.3, 0, 0), DARK)
	piece(brim, Enum.PartType.Ball, Vector3.new(0.7, 0.7, 0.7), CFrame.new(1.45, 0, 0), GOLD)
	return brim
end
function BUILD.nut(at: CFrame): Part
	local nut = piece(nil, Enum.PartType.Block, Vector3.new(0.55, 1.4, 0.8), at, IRON)
	for _, a in { math.pi / 3, -math.pi / 3 } do
		piece(nut, Enum.PartType.Block, Vector3.new(0.55, 1.4, 0.8), CFrame.Angles(a, 0, 0), IRON)
	end
	piece(nut, Enum.PartType.Cylinder, Vector3.new(0.6, 0.75, 0.75), CFrame.new(), DARK)
	return nut
end
-- Звезда: пять клиньев вокруг середины.
function BUILD.star(at: CFrame): Part
	local star = piece(nil, Enum.PartType.Cylinder, Vector3.new(0.3, 0.9, 0.9), at, GOLD, true)
	for i = 0, 4 do
		piece(star, Enum.PartType.Block, Vector3.new(0.28, 0.62, 0.62), CFrame.Angles(i * math.pi * 2 / 5, 0, 0) * CFrame.new(0, 0.42, 0) * CFrame.Angles(math.pi / 4, 0, 0), GOLD, true)
	end
	return star
end
-- Пружина: кольца одно над другим, немного вразнобой.
function BUILD.spring(at: CFrame): Part
	local spring = piece(nil, Enum.PartType.Cylinder, Vector3.new(0.2, 1.3, 1.3), at, IRON)
	for i = 1, 4 do
		piece(spring, Enum.PartType.Cylinder, Vector3.new(0.2, 1.3, 1.3), CFrame.new(i * 0.42, 0, 0) * CFrame.Angles(0, 0, if i % 2 == 0 then 0.22 else -0.22), if i % 2 == 0 then IRON else GOLD)
	end
	return spring
end
Silly.BUILD = BUILD

-- Разлёт. big: взрыв, летит больше.
local flying = 0 -- сколько разлётов сейчас в воздухе: в параде аварий много, телефону тяжело
function Silly.crash(parent: Instance, position: Vector3, big: boolean)
	if flying >= 4 then
		return
	end
	flying += 1
	task.delay(2, function()
		flying -= 1
	end)
	local list = if big then { "hat", "spring", "nut", "star", "spring", "hat", "nut", "star", "spring", "star" } else { "hat", "nut", "nut", "star", "star" }
	for i, kind in list do
		local a = (i + math.random() * 0.6) / #list * math.pi * 2
		local at = CFrame.new(position + Vector3.new(math.cos(a) * 1.4, 2, math.sin(a) * 1.4)) * CFrame.Angles(math.random() * 6, 0, math.pi / 2)
		local root = BUILD[kind](at)
		local out, up = 7 + math.random() * 8, 30 + math.random() * 14
		if kind == "hat" then
			out, up = 5, 46 -- шапка взлетает выше всех
		end
		root.AssemblyLinearVelocity = Vector3.new(math.cos(a) * out, up, math.sin(a) * out)
		root.AssemblyAngularVelocity = Vector3.new(math.random(-9, 9), math.random(-9, 9), math.random(-9, 9))
		root.Parent = parent
		local fade = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1.5)
		TweenService:Create(root, fade, { Transparency = 1 }):Play()
		for _, p in root:GetChildren() do
			if p:IsA("BasePart") then
				TweenService:Create(p, fade, { Transparency = 1 }):Play()
			end
		end
		Debris:AddItem(root, 2)
	end
end

-- Эхо ворчит, когда в него врезались.
local lastWord = 0
function Silly.grumble(robot: BasePart)
	local old = robot:FindFirstChild("Grumble")
	if old then
		old:Destroy()
	end
	lastWord = (lastWord + math.random(#WORDS - 1) - 1) % #WORDS + 1 -- не повторяет прошлое слово
	local gui = Instance.new("BillboardGui")
	gui.Name = "Grumble"
	gui.Size = UDim2.fromOffset(150, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 7, 0)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3, label.TextColor3 = rgb(255, 255, 255), rgb(23, 30, 50)
	label.Font, label.TextSize, label.Text = Enum.Font.GothamBlack, 18, WORDS[lastWord]
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = label
	label.Parent = gui
	gui.Parent = robot
	Debris:AddItem(gui, 1.3)
end

-- Звёзды кружатся над головой после удара.
local halo: { Part } = {}
local dizzyUntil = 0
function Silly.dizzy(world: Instance, now: number)
	dizzyUntil = now + 1.6
	if #halo == 0 then
		for i = 1, 4 do
			halo[i] = BUILD.star(CFrame.new())
			for _, p in { halo[i], table.unpack(halo[i]:GetChildren()) } do
				if p:IsA("BasePart") then
					p.CanCollide = false
				end
			end
			halo[i].Anchored = true
		end
	end
	for _, star in halo do
		star.Parent = world
	end
end

function Silly.stop()
	dizzyUntil = 0
	for _, star in halo do
		star.Parent = nil
	end
end

function Silly.update(place: CFrame, now: number)
	if dizzyUntil == 0 then
		return
	elseif now >= dizzyUntil then
		Silly.stop()
		return
	end
	for i, star in halo do
		local a = now * 5 + i * math.pi / 2
		star.CFrame = CFrame.new(place.Position + Vector3.new(math.cos(a) * 2.6, 4.6 + math.sin(now * 8 + i) * 0.3, math.sin(a) * 2.6)) * CFrame.Angles(0, now * 4, math.pi / 2)
	end
end

return Silly
