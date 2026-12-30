-- Экран «Облавы» во время езды: груз, опасность по краям, взлетающие очки, пауза и отсчёт. Файл графики (klarik9107).
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ChaseParcels = require(script.Parent:WaitForChild("ChaseParcels"))
local setText = require(script.Parent:WaitForChild("SetText"))

local rgb = Color3.fromRGB
local CREAM, GOLD, INK, DIM = rgb(255, 241, 202), rgb(255, 206, 78), rgb(23, 30, 50), rgb(74, 82, 112)

local ChaseScreen = {}

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

-- Пять ячеек груза под строкой с жизнями: цвет вида посылки, у срочной секунды.
export type Load = { kind: string, broken: boolean?, due: number? }
function ChaseScreen.slots(gui: Instance, most: number): ({ Load }, number) -> ()
	local row = Instance.new("Frame")
	row.Name = "Slots"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position, row.Size = UDim2.new(0.5, 0, 0, 110), UDim2.fromOffset(most * 38, 34)
	row.BackgroundTransparency = 1
	row.Parent = gui
	local cells = {}
	for n = 1, most do
		local f = Instance.new("TextLabel")
		f.Position, f.Size = UDim2.fromOffset((n - 1) * 38 + 3, 0), UDim2.fromOffset(32, 32)
		f.BorderSizePixel = 0
		f.Font, f.TextSize, f.TextColor3, f.Text = Enum.Font.GothamBlack, 15, INK, ""
		round(f, 8)
		f.Parent = row
		cells[n] = f
	end
	return function(load: { Load }, clock: number)
		for n, f in cells do
			local parcel = load[n]
			f.BackgroundTransparency = if parcel then 0 else 0.55
			f.BackgroundColor3 = if not parcel then INK elseif parcel.broken then DIM else ChaseParcels.COLORS[parcel.kind]
			setText(f, if not parcel then "" elseif parcel.broken then "✕" elseif parcel.due then tostring(math.max(math.ceil(parcel.due - clock), 0)) elseif parcel.kind == "gold" then "★" else "")
		end
	end
end

-- Красные края: чем ближе дрон, тем ярче. Плавно, без мигания.
function ChaseScreen.danger(gui: Instance): (number, number) -> ()
	local sides = {}
	for n, spot in { { 0, 0, 1, 0.16, 90 }, { 0, 0.84, 1, 0.16, 270 }, { 0, 0, 0.1, 1, 0 }, { 0.9, 0, 0.1, 1, 180 } } do
		local f = Instance.new("Frame")
		f.Position, f.Size = UDim2.fromScale(spot[1], spot[2]), UDim2.fromScale(spot[3], spot[4])
		f.BackgroundColor3, f.BorderSizePixel, f.BackgroundTransparency, f.ZIndex = rgb(255, 50, 60), 0, 1, 0
		local fade = Instance.new("UIGradient")
		fade.Rotation = spot[5]
		fade.Transparency = NumberSequence.new(0, 1)
		fade.Parent = f
		f.Parent = gui
		sides[n] = f
	end
	local now = 0
	return function(level: number, dt: number)
		now += (math.clamp(level, 0, 1) - now) * math.min(dt * 5, 1)
		for _, f in sides do
			f.Visible = now > 0.02
			f.BackgroundTransparency = 1 - 0.55 * now
		end
	end
end

-- Очки взлетают над местом и тают.
function ChaseScreen.fly(world: Instance, position: Vector3, text: string, color: Color3)
	local post = Instance.new("Part")
	post.Name = "Debris"
	post.Anchored, post.CanCollide, post.CanQuery, post.CanTouch, post.Transparency = true, false, false, false, 1
	post.Size, post.Position = Vector3.one * 0.2, position
	post.Parent = world
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromScale(14, 5)
	board.AlwaysOnTop = true
	board.Parent = post
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font, label.TextScaled, label.Text, label.TextColor3 = Enum.Font.GothamBlack, true, text, color
	label.TextStrokeTransparency = 0.2
	label.Parent = board
	TweenService:Create(post, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = position + Vector3.new(0, 9, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(post, 1.4)
end

-- Кнопка паузы и затемнение. Возвращает функцию: стоит ли игра на паузе.
function ChaseScreen.pause(gui: Instance, toggle: () -> ()): (boolean, boolean) -> ()
	local b = Instance.new("TextButton")
	b.Name = "Pause"
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position, b.Size = UDim2.new(1, -130, 0, 60), UDim2.fromOffset(44, 38)
	b.BackgroundColor3, b.TextColor3 = CREAM, INK
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBlack, 16, "II"
	round(b, 12)
	b.Parent = gui
	b.Activated:Connect(toggle)
	local veil = Instance.new("TextButton")
	veil.Name = "Veil"
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3, veil.BackgroundTransparency, veil.BorderSizePixel, veil.AutoButtonColor = INK, 0.35, 0, false
	veil.Font, veil.TextSize, veil.TextColor3 = Enum.Font.GothamBlack, 30, GOLD
	veil.Text = "Пауза\nP или нажми сюда: дальше"
	veil.ZIndex, veil.Visible = 8, false
	veil.Parent = gui
	veil.Activated:Connect(toggle)
	return function(paused: boolean, driving: boolean)
		veil.Visible = paused
		b.Visible = driving
	end
end

-- 3, 2, 1 перед стартом: крупная цифра посередине.
function ChaseScreen.count(gui: Instance): (number?) -> ()
	local label = Instance.new("TextLabel")
	label.Name = "Count"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position, label.Size = UDim2.fromScale(0.5, 0.42), UDim2.fromOffset(200, 200)
	label.BackgroundTransparency = 1
	label.Font, label.TextColor3, label.TextStrokeTransparency = Enum.Font.GothamBlack, GOLD, 0
	label.Parent = gui
	return function(left: number?)
		label.Visible = left ~= nil
		if left then
			setText(label, tostring(math.ceil(left)))
			label.TextSize = 80 + 50 * (left % 1)
		end
	end
end

-- Подсказки новичку: каждая один раз, пока игрок на сервере.
local HINTS = {
	drive = "Собирай светящиеся коробки. Маленькая стрелка ведёт к ближайшей",
	carry = "Жёлтая стрелка ведёт на склад. Полный кузов дороже!",
	sold = "Отлично! Успей сдать ещё за 30 секунд, и очки вырастут",
	seen = "Дрон заметил тебя! Сверни за угол или спрячься в кустах",
	pocket = "Предмет в кармане. Пробел включает его",
	alert = "Чем больше сдано, тем выше тревога: пять чёрточек сверху",
}
function ChaseScreen.hint(player: Player, key: string): string?
	local name = "ChaseHint_" .. key
	if player:GetAttribute(name) then
		return nil
	end
	player:SetAttribute(name, true)
	return HINTS[key]
end

-- Маленький экран: всё, кроме мини-карты, чуть меньше, кнопки под пальцы крупнее.
function ChaseScreen.fit(gui: Instance, map: GuiObject, touch: { GuiButton })
	local scales: { [GuiObject]: UIScale } = {}
	local function scale(object: GuiObject, value: number)
		local s = scales[object]
		if not s then
			s = Instance.new("UIScale")
			s.Parent = object
			scales[object] = s
		end
		s.Scale = value
	end
	return function(viewport: Vector2, usesTouch: boolean)
		local small = viewport.Y < 520
		scale(map, if small then 0.72 else 1)
		for _, name in { "Score", "Event", "Slots", "Result" } do
			local object = gui:FindFirstChild(name)
			if object then
				scale(object :: GuiObject, if small then 0.8 else 1)
			end
		end
		for _, b in touch do
			scale(b, if usesTouch then 1.2 else 1)
		end
	end
end

return ChaseScreen
