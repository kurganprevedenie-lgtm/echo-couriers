-- Фоторежим: парад замирает, камеру крутят пальцем или мышкой, кнопки меняют машину, позу и рамку.
-- Числа в Photo.luau. Снимок сохраняет сам Roblox и всегда сначала спрашивает игрока.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Photo = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Photo"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb = Color3.fromRGB
local INK, CREAM, MINT, SLATE = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(62, 76, 108)
local SAVE_TIME = 3 -- столько секунд ждём снимок, потом кнопки возвращаются сами

local UiPhoto = {
	view = nil :: Photo.View?, -- есть, пока фоторежим открыт
	onOpen = function() end,
	onDone = function() end,
}

local function screenGui(name: string, order: number): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = order
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end
local picture = screenGui("PhotoFrame", 8) -- рамка до самых краёв, остаётся на снимке
picture.ScreenInsets = Enum.ScreenInsets.None
local gui = screenGui("PhotoUi", 9)

local function button(name: string, text: string, color: Color3, ink: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Text = name, text
	b.AnchorPoint = Vector2.new(0.5, 1)
	b.BackgroundColor3, b.TextColor3, b.Font = color, ink, Enum.Font.GothamBlack
	b.AutoButtonColor = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = b
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.ApplyStrokeMode = INK, 3, Enum.ApplyStrokeMode.Border
	edge.Parent = b
	b.Parent = gui
	return b
end
local enter = button("Enter", "📸 Фото", MINT, INK) -- видна во время парада
local tools = {
	button("Car", "Машина", SLATE, CREAM),
	button("Pose", "Поза", SLATE, CREAM),
	button("Frame", "Рамка", SLATE, CREAM),
	button("Shoot", "Снимок", MINT, INK),
	button("Done", "Готово", CREAM, INK),
}

local badge, cars = "", 1
local shot = 0 -- номер снимка: поздний ответ Roblox не должен трогать новый

local function layout()
	local size = gui.AbsoluteSize
	local scale = math.clamp(math.min(size.X / 760, size.Y / 420), 0.85, 1.4)
	local w, h, gap = 108 * scale, 46 * scale, 8 * scale
	enter.Size, enter.TextSize = UDim2.fromOffset(w * 1.25, h), 19 * scale
	enter.Position = UDim2.new(1, -w * 0.625 - gap * 2, 0.87, -gap * 2)
	-- На узком экране кнопки в два ряда.
	local first = if size.X < (w + gap) * #tools then 3 else #tools
	for i, b in tools do
		local upper = i <= first
		local count, place = if upper then first else #tools - first, if upper then i else i - first
		b.Size, b.TextSize = UDim2.fromOffset(w, h), 18 * scale
		b.Position = UDim2.new(0.5, (place - (count + 1) / 2) * (w + gap), 1, -gap * 2 - (if upper and first < #tools then h + gap else 0))
	end
end

local function drawFrame(index: number)
	picture:ClearAllChildren()
	local style = Photo.frames[index]
	if style.side == 0 then
		return
	end
	local size = picture.AbsoluteSize
	local short = math.min(size.X, size.Y)
	local side, top = short * style.side, short * style.top
	local color = rgb(table.unpack(style.border))
	local function strip(x: number, y: number, w: number, h: number)
		local f = Instance.new("Frame")
		f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		f.BackgroundColor3, f.BorderSizePixel = color, 0
		f.Parent = picture
	end
	strip(0, 0, size.X, top)
	strip(0, size.Y - side, size.X, side)
	strip(0, 0, side, size.Y)
	strip(size.X - side, 0, side, size.Y)
	-- Кружочки или ромбики по краю, середина верха свободна для названия карты.
	local dot = side * 0.45
	local function dots(x: number, y: number, i: number)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(dot, dot)
		f.BackgroundColor3, f.BorderSizePixel = rgb(table.unpack(style.dots[i % #style.dots + 1])), 0
		f.Rotation = if style.round then 0 else 45
		if style.round then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
		end
		f.Parent = picture
	end
	if #style.dots > 0 then
		for i = 0, 13 do
			local k = (i + 0.5) / 14
			dots(size.X * k, size.Y - side / 2, i)
			if i < 9 then
				local y = top + (size.Y - top - side) * (i + 0.5) / 9
				dots(side / 2, y, i)
				dots(size.X - side / 2, y, i + 1)
			end
		end
	end
	local label = Instance.new("TextLabel")
	label.Name = "Place"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromOffset(size.X, top)
	label.Font, label.TextSize, label.TextColor3 = Enum.Font.GothamBlack, top * 0.42, rgb(table.unpack(style.text))
	label.Text = badge
	label.Parent = picture
end

-- Парад идёт: видна только кнопка «Фото».
function UiPhoto.offer(on: boolean)
	gui.Enabled = on
	if on then
		layout()
		enter.Visible = true
		for _, b in tools do
			b.Visible = false
		end
	end
end

function UiPhoto.open(place: string, count: number, car: number, yaw: number)
	badge, cars = place, count
	UiPhoto.view = Photo.new(car, yaw)
	layout()
	enter.Visible = false
	for _, b in tools do
		b.Visible = true
	end
	gui.Enabled, picture.Enabled = true, true
	drawFrame(1)
end

function UiPhoto.hide()
	UiPhoto.view = nil
	shot += 1
	gui.Enabled, picture.Enabled = false, false
end

-- Мягкая вспышка. Кто выключил вспышки, её не увидит.
local function flash()
	if Players.LocalPlayer:GetAttribute("Calm") then
		return
	end
	local f = Instance.new("Frame")
	f.Name = "Flash"
	f.Size, f.BackgroundColor3, f.BorderSizePixel = UDim2.fromScale(1, 1), CREAM, 0
	f.BackgroundTransparency = 0.45
	f.ZIndex = 5
	f.Parent = picture
	TweenService:Create(f, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	task.delay(0.6, f.Destroy, f)
end

-- Кнопки прячутся, рамка остаётся. Не вышло у Roblox: пару секунд чистый экран, можно снять самому.
local function shoot()
	shot += 1
	local mine = shot
	local function back()
		if shot == mine and UiPhoto.view then
			gui.Enabled = true
		end
	end
	gui.Enabled = false
	task.delay(SAVE_TIME, back)
	task.delay(0.15, function()
		if shot ~= mine then
			return
		end
		pcall(function()
			local service = game:GetService("CaptureService") :: any
			service:TakeScreenshotCaptureAsync(function(result, capture)
				if shot ~= mine then
					return
				end
				Sounds.shutter()
				flash()
				back()
				if result == Enum.ScreenshotCaptureResult.Success and capture then
					pcall(function()
						service:PromptSaveCapturesToGallery({ capture }, function() end)
					end)
				end
			end, { UICaptureMode = Enum.UICaptureMode.All })
		end)
	end)
end

enter.Activated:Connect(function()
	UiPhoto.onOpen()
end)
local function on(index: number, act: (Photo.View) -> ())
	tools[index].Activated:Connect(function()
		local view = UiPhoto.view
		if view then
			act(view)
		end
	end)
end
on(1, function(view)
	view.car = Photo.next(view.car, cars)
end)
on(2, function(view)
	view.pose = Photo.next(view.pose, #Photo.poses)
	Sounds.hop(true)
end)
on(3, function(view)
	view.frame = Photo.next(view.frame, #Photo.frames)
	drawFrame(view.frame)
end)
on(4, shoot)
on(5, function()
	UiPhoto.hide()
	UiPhoto.onDone()
end)

-- Один палец или мышка крутят камеру, два пальца и колесо приближают.
local held: { [InputObject]: Vector2 } = {}
local function flat(input: InputObject): Vector2
	return Vector2.new(input.Position.X, input.Position.Y)
end
local function spread(): number
	local first: Vector2? = nil
	for _, at in held do
		if first then
			return (at - first).Magnitude
		end
		first = at
	end
	return 0
end
UserInputService.InputBegan:Connect(function(input, processed)
	if UiPhoto.view and not processed and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
		held[input] = flat(input)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	local view = UiPhoto.view
	if not view then
		return
	elseif input.UserInputType == Enum.UserInputType.MouseWheel then
		Photo.zoom(view, 1.15 ^ input.Position.Z)
		return
	end
	-- У мышки движение и нажатие это разные InputObject.
	local key: InputObject? = if held[input] then input else nil
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		for other in held do
			key = other
		end
	end
	if not key then
		return
	end
	local was, before, now = held[key], spread(), flat(input)
	held[key] = now
	if before > 0 then
		Photo.zoom(view, spread() / before)
	else
		Photo.drag(view, now.X - was.X, now.Y - was.Y, gui.AbsoluteSize.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	held[input] = nil
end)
UserInputService.WindowFocusReleased:Connect(function()
	table.clear(held)
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	layout() -- телефон повернули
	if UiPhoto.view then
		drawFrame(UiPhoto.view.frame)
	end
end)

return UiPhoto
