-- Свет карт: у карты может быть своё время суток, на остальных обычная ночь из Atmosphere.client.luau.
-- Всё в одном месте, чтобы при переходе с карты на карту свет одной не достался другой. Меняется плавно.
local Lighting = game:GetService("Lighting") :: any
local TweenService = game:GetService("TweenService")

local rgb = Color3.fromRGB
local MapLight = {}
local looks: { [string]: { [string]: any } } = {}
local usual: { [string]: any } = {} -- обычные значения, запоминаем перед первой заменой
local CHANGE = TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

-- Лёгкая дымка вдали и нежное свечение вывесок. Дымка слабая: дорога и эхо видны как раньше.
-- Числа: густота дымки, её цвет, насыщенность цвета. У «Abyss 8» своя дымка в Abyss.client.luau.
local SKY: { [string]: { any } } = {
	dock = { 0.12, rgb(120, 130, 215), 0.06 },
	moscow = { 0.14, rgb(255, 205, 175), 0.04 },
	garden = { 0.12, rgb(200, 232, 255), 0.08 },
	village = { 0.13, rgb(255, 222, 170), 0.06 },
	kitchen = { 0.1, rgb(235, 190, 160), 0.04 },
	attic = { 0.12, rgb(165, 150, 215), 0.05 },
	mine = { 0.1, rgb(150, 140, 205), 0.08 },
	aul = { 0.14, rgb(255, 214, 190), 0.06 },
	iceport = { 0.13, rgb(215, 190, 235), 0.06 },
	volcano = { 0.12, rgb(255, 205, 165), 0.08 },
	airport = { 0.1, rgb(205, 228, 248), 0.05 },
	lunapark = { 0.11, rgb(170, 150, 225), 0.07 },
}
local haze = Instance.new("Atmosphere")
haze.Name, haze.Density, haze.Haze, haze.Glare = "MapHaze", 0, 0.4, 0
local bloom = Instance.new("BloomEffect")
bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "MapBloom", 0.18, 20, 1.4
local tone = Instance.new("ColorCorrectionEffect")
tone.Name = "MapTone"
tone.Parent = Lighting
Lighting.ShadowSoftness = 0.5 -- мягкие края теней

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local moving: Tween? = nil
local first = true
local function apply()
	local id = world:GetAttribute("Level")
	local goals = table.clone(usual)
	for name, value in looks[id] or {} do
		if usual[name] == nil then
			usual[name] = Lighting[name]
		end
		goals[name] = value
	end
	if moving then
		moving:Cancel()
		moving = nil
	end
	if first then -- при входе в игру ждать нечего
		for name, value in goals do
			Lighting[name] = value
		end
	elseif next(goals) then
		local tween = TweenService:Create(Lighting, CHANGE, goals)
		moving = tween
		tween:Play()
	end
	local sky = SKY[id]
	haze.Parent = if sky then Lighting else nil
	bloom.Parent = if sky then Lighting else nil
	if sky then
		haze.Color, haze.Decay = sky[2], sky[2]
		TweenService:Create(haze, CHANGE, { Density = sky[1] }):Play()
	end
	TweenService:Create(tone, CHANGE, { Saturation = if sky then sky[3] else 0 }):Play()
end
world:GetAttributeChangedSignal("Level"):Connect(function()
	first = false
	apply()
end)
world:GetAttributeChangedSignal("Relight"):Connect(apply)

function MapLight.add(id: string, look: { [string]: any })
	looks[id] = look
	apply()
end

return MapLight
