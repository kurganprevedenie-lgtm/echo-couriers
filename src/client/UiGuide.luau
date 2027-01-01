-- Памятка «Как играть»: клавиши, телефон, геймпад и цель смены. Файл интерфейса (WhoisGregory).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local PetData = require(script.Parent:WaitForChild("PetData"))

local Guide = {}

local ink = Color3.fromRGB(37, 47, 75)
local slate = Color3.fromRGB(56, 74, 105)
local cream = Color3.fromRGB(255, 241, 202)
local mint = Color3.fromRGB(79, 238, 187)
local gold = Color3.fromRGB(255, 206, 78)

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, size: number, bold: boolean?): TextLabel
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Position = UDim2.fromOffset(x, y)
	item.Size = UDim2.fromOffset(w, h)
	item.Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
	item.TextSize = size
	item.TextColor3 = cream
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Text = text
	item.Parent = parent
	return item
end

local function card(parent: Instance, name: string, height: number, order: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.Size = UDim2.new(1, -12, 0, height)
	frame.BackgroundColor3 = slate
	round(frame, 12)
	frame.Parent = parent
	return frame
end

local function key(parent: Instance, caption: string, x: number, y: number, width: number, color: Color3?)
	local cap = Instance.new("Frame")
	cap.Name = "Key" .. caption
	cap.Position, cap.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, 29)
	cap.BackgroundColor3 = color or cream
	round(cap, 6)
	cap.Parent = parent
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = ink, 2
	edge.Parent = cap
	local text = label(cap, caption, 0, 0, width, 26, 13, true)
	text.TextColor3, text.TextXAlignment = ink, Enum.TextXAlignment.Center
	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.new(1, 0, 0, 3)
	shadow.Position = UDim2.new(0, 0, 1, -3)
	shadow.BackgroundColor3 = ink
	shadow.BackgroundTransparency = 0.6
	round(shadow, 3)
	shadow.Parent = cap
end

function Guide.create(gui: ScreenGui, onBack: () -> ()): Frame
	local frame = Instance.new("Frame")
	frame.Name = "ControlGuide"
	frame.AnchorPoint, frame.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(350, 510)
	frame.BackgroundColor3 = ink
	frame.Visible = false
	round(frame, 22)
	frame.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness = gold, 4
	stroke.Parent = frame
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	local function fit()
		local size = gui.AbsoluteSize
		scale.Scale = math.min(1.45, size.X / 374, size.Y / 534)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	local handle = Instance.new("Frame")
	handle.Name = "BagHandle"
	handle.AnchorPoint, handle.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, 4)
	handle.Size = UDim2.fromOffset(102, 20)
	handle.BackgroundColor3 = gold
	round(handle, 10)
	handle.Parent = frame
	local hole = Instance.new("Frame")
	hole.Position, hole.Size = UDim2.fromOffset(15, 8), UDim2.fromOffset(72, 13)
	hole.BackgroundColor3 = ink
	round(hole, 8)
	hole.Parent = handle
	label(frame, "КАК УПРАВЛЯТЬ", 18, 12, 278, 31, 23, true)
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.Position, back.Size = UDim2.fromOffset(291, 16), UDim2.fromOffset(41, 28)
	back.BackgroundColor3, back.TextColor3 = gold, ink
	back.Font, back.TextSize, back.Text = Enum.Font.GothamBlack, 20, "←"
	round(back, 8)
	back.Parent = frame
	back.Activated:Connect(onBack)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Instructions"
	scroll.Position, scroll.Size = UDim2.fromOffset(12, 53), UDim2.fromOffset(326, 395)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = gold
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder -- иначе карточки встают по имени
	layout.Parent = scroll

	if UserInputService.MouseEnabled then
		local mouse = card(scroll, "Mouse", 114, 1)
		label(mouse, "УПРАВЛЕНИЕ", 12, 7, 250, 23, 17, true).TextColor3 = mint
		label(mouse, "Веди курсор — робот сам едет к нему.", 12, 31, 298, 20, 12)
		local mode = Instance.new("TextButton")
		mode.Name = "DriveMode"
		mode.Position, mode.Size = UDim2.fromOffset(12, 58), UDim2.fromOffset(302, 43)
		mode.BackgroundColor3, mode.TextColor3 = gold, ink
		mode.Font, mode.TextSize = Enum.Font.GothamBold, 14
		round(mode, 9)
		mode.Parent = mouse
		local function drawMode()
			mode.Text = if Players.LocalPlayer:GetAttribute("MouseDrive") == false then "Режим: клавиши  ·  M — сменить" else "Режим: мышь  ·  M — сменить"
		end
		drawMode()
		mode.Activated:Connect(function()
			Players.LocalPlayer:SetAttribute("MouseDrive", Players.LocalPlayer:GetAttribute("MouseDrive") == false)
		end)
		local modeChanged = Players.LocalPlayer:GetAttributeChangedSignal("MouseDrive"):Connect(drawMode)
		frame.Destroying:Connect(function()
			modeChanged:Disconnect()
		end)
	end

	local keyboard = card(scroll, "Keyboard", 181, 2)
	label(keyboard, "КЛАВИАТУРА", 12, 8, 250, 23, 17, true).TextColor3 = mint
	key(keyboard, "W", 16, 38, 35)
	label(keyboard, "газ", 65, 39, 90, 26, 14)
	key(keyboard, "A", 159, 38, 35)
	key(keyboard, "D", 199, 38, 35)
	label(keyboard, "поворот", 241, 39, 72, 26, 13)
	key(keyboard, "S", 16, 75, 35)
	label(keyboard, "тормоз", 65, 76, 92, 25, 14)
	key(keyboard, "R", 159, 75, 35)
	label(keyboard, "заново", 205, 76, 94, 25, 14)
	key(keyboard, "W", 16, 112, 35, mint)
	key(keyboard, "W", 56, 112, 35, mint)
	label(keyboard, "два нажатия — рывок", 105, 113, 205, 25, 13)
	label(keyboard, "Стрелки ↑ ← ↓ → тоже работают.", 16, 149, 290, 23, 12).TextColor3 = gold

	local phone = card(scroll, "Phone", 145, 3)
	label(phone, "ТЕЛЕФОН", 12, 7, 250, 23, 17, true).TextColor3 = mint
	local display = Instance.new("Frame")
	display.Position, display.Size = UDim2.fromOffset(15, 39), UDim2.fromOffset(290, 60)
	display.BackgroundColor3 = ink
	round(display, 10)
	display.Parent = phone
	local line = Instance.new("Frame")
	line.Position, line.Size = UDim2.fromOffset(144, 0), UDim2.fromOffset(2, 60)
	line.BackgroundColor3 = gold
	line.Parent = display
	label(display, "◀  ВЛЕВО", 14, 16, 127, 28, 16, true).TextColor3 = mint
	label(display, "ВПРАВО  ▶", 159, 16, 127, 28, 16, true).TextColor3 = mint
	label(phone, "Робот едет сам. Зажми левую или правую половину.", 13, 102, 296, 18, 11)
	label(phone, "Обе половины сразу — тормоз.", 13, 121, 296, 18, 12, true).TextColor3 = gold

	local gamepad = card(scroll, "Gamepad", 133, 4)
	label(gamepad, "ГЕЙМПАД", 12, 7, 250, 23, 17, true).TextColor3 = mint
	key(gamepad, "◉", 16, 36, 35)
	label(gamepad, "поворот", 64, 38, 90, 24, 13)
	key(gamepad, "A / R2", 160, 36, 77, mint)
	label(gamepad, "газ", 247, 38, 56, 24, 13)
	key(gamepad, "B / L2", 16, 73, 77)
	label(gamepad, "тормоз", 103, 75, 92, 24, 13)
	key(gamepad, "X", 208, 73, 35)
	label(gamepad, "рывок", 250, 75, 60, 24, 13)
	key(gamepad, "Y", 16, 105, 35)
	label(gamepad, "заново", 63, 107, 95, 22, 13)

	local rules = card(scroll, "Goal", 136, 5)
	label(rules, "ЦЕЛЬ СМЕНЫ", 12, 7, 260, 23, 17, true).TextColor3 = mint
	local info = label(rules, "Вези посылку по зелёной стрелке. Прошлые поездки становятся эхо и мешают. Кружки на полу добавляют секунды. Пять ударов, и машина взорвётся. Проехал рядом с эхо без удара — получил монеты.", 12, 32, 295, 94, 12)
	info.TextWrapped = true
	info.TextYAlignment = Enum.TextYAlignment.Top

	local calm = Instance.new("TextButton")
	calm.Name = "Calm"
	calm.Position, calm.Size = UDim2.fromOffset(12, 457), UDim2.fromOffset(326, 41)
	calm.BackgroundColor3, calm.TextColor3 = slate, cream
	calm.Font, calm.TextSize = Enum.Font.GothamBold, 14
	round(calm, 9)
	calm.Parent = frame
	local function drawCalm()
		calm.Text = if Players.LocalPlayer:GetAttribute("Calm") then "Тряска и вспышки: выключены" else "Тряска и вспышки: включены"
	end
	drawCalm()
	calm.Activated:Connect(function()
		local on = not Players.LocalPlayer:GetAttribute("Calm")
		Players.LocalPlayer:SetAttribute("Calm", on)
		drawCalm()
		task.spawn(PetData.ask, "calm", on)
	end)

	return frame
end

return Guide
