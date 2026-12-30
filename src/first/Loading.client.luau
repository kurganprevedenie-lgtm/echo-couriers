-- Заставка загрузки: робот-курьер и его эхо едут по дороге, внизу одна подсказка. Уходит, когда готово меню.
-- Работает раньше остальной игры, поэтому ничего из Shared не ждёт и перевод держит при себе.
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local rgb = Color3.fromRGB
local TIPS = {
	{ "Эхо едет так, как ехал ты", "Your echo drives just like you did" },
	{ "Проедь впритирку к эху: дадут монеты", "Pass close to an echo to earn coins" },
	{ "Дважды газ: рывок", "Double tap gas to dash" },
	{ "Маленькие курьеры быстрее больших", "Small couriers are faster than big ones" },
	{ "Каждый день новые задания", "New quests every day" },
	{ "Собери всех питомцев карты: дадут особый след", "Collect every pet on a map for a special trail" },
}
local lang = string.sub(string.lower(LocalizationService.RobloxLocaleId), 1, 2)
local russian = lang == "ru" or lang == "be" or lang == "kk" or RunService:IsStudio() -- в Studio команде удобнее по-русски

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "LoadingUi", true, 1000, false

local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, radius: number, alpha: number?): Frame
	local f = Instance.new("Frame")
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.BackgroundTransparency = color, 0, alpha or 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = f
	f.Parent = parent
	return f
end
local function text(parent: Instance, y: number, h: number, size: number, value: string, color: Color3, font: Enum.Font): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(560, h)
	l.Font, l.TextSize, l.TextColor3, l.Text, l.TextWrapped = font, size, color, value, true
	l.Parent = parent
	return l
end

local back = Instance.new("Frame")
back.Name, back.Size, back.BackgroundColor3, back.BorderSizePixel = "Back", UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 0
local tint = Instance.new("UIGradient")
tint.Color, tint.Rotation = ColorSequence.new(rgb(13, 19, 49), rgb(41, 97, 136)), 90
tint.Parent = back
back.Parent = gui
local card = Instance.new("CanvasGroup")
card.Name, card.BackgroundTransparency = "Card", 1
card.AnchorPoint, card.Position, card.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(560, 270)
card.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = card
local function fit()
	scale.Scale = math.clamp(math.min(gui.AbsoluteSize.X / 600, gui.AbsoluteSize.Y / 330), 0.5, 1.6)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

text(card, 0, 64, 50, if russian then "ЭХО-КУРЬЕРЫ" else "ECHO COURIERS", rgb(255, 241, 202), Enum.Font.GothamBlack)
text(card, 214, 52, 20, TIPS[math.random(#TIPS)][if russian then 1 else 2], rgb(150, 235, 215), Enum.Font.GothamBold)
box(card, 40, 172, 480, 8, rgb(56, 74, 105), 4)

-- Машинка из прямоугольников. Первая настоящая, остальные её эхо.
local cars: { Frame } = {}
for i = 4, 1, -1 do
	local echo = i > 1
	local alpha = if echo then 0.35 + i * 0.12 else 0
	local body = if echo then rgb(60, 160, 255) else rgb(255, 110, 25)
	local car = Instance.new("Frame")
	car.BackgroundTransparency, car.Size = 1, UDim2.fromOffset(76, 60)
	box(car, 4, 22, 68, 26, body, 10, alpha)
	box(car, 8, 4, 26, 22, if echo then body else rgb(214, 160, 100), 4, alpha)
	box(car, 18, 4, 6, 22, if echo then body else rgb(90, 220, 200), 0, alpha)
	box(car, 46, 12, 20, 20, Color3.new(1, 1, 1), 10, alpha)
	box(car, 56, 17, 9, 11, rgb(30, 32, 46), 5, alpha)
	for _, x in { 10, 48 } do
		box(car, x, 40, 18, 18, rgb(30, 32, 46), 9, alpha)
	end
	car.Parent = card
	cars[i] = car
end
gui.Parent = playerGui
fit()
ReplicatedFirst:RemoveDefaultLoadingScreen()

local started = os.clock()
local link = RunService.RenderStepped:Connect(function()
	local t = os.clock() - started
	for i, car in cars do
		local k = t * 0.42 - (i - 1) * 0.17
		car.Position = UDim2.fromOffset(-80 + (k % 1.5) / 1.5 * 640, 116 - math.abs(math.sin(k * 14)) * 5)
	end
end)

-- Ждём меню, но не дольше 20 секунд: игра важнее заставки.
while not playerGui:GetAttribute("MenuReady") and os.clock() - started < 20 do
	task.wait()
end
TweenService:Create(card, TweenInfo.new(0.25), { GroupTransparency = 1 }):Play()
TweenService:Create(back, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
task.wait(0.4)
link:Disconnect()
gui:Destroy()
