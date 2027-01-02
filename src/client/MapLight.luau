-- Свет карт: у карты может быть своё время суток, на остальных обычная ночь из Atmosphere.client.luau.
-- К концу смены на улице вечереет (src/shared/Daylight.luau): чем больше сделано поездок, тем ниже солнце.
-- Всё в одном месте, чтобы при переходе с карты на карту свет одной не достался другой. Меняется плавно.
local Lighting = game:GetService("Lighting") :: any
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Daylight = require(Shared:WaitForChild("Daylight"))
local Scatter = require(Shared:WaitForChild("Scatter"))
local Config = require(Shared:WaitForChild("EnvironmentConfig"))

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
-- Настроение карты: контраст и лёгкий оттенок всей картинки. Слабые, чтобы цвета дорог и эхо не менялись.
local MOOD: { [string]: { any } } = {
	dock = { 0.1, rgb(240, 244, 255) },
	moscow = { 0.08, rgb(255, 247, 240) },
	garden = { 0.06, rgb(255, 252, 242) },
	abyss = { 0.06, rgb(238, 252, 255) },
	village = { 0.08, rgb(255, 249, 236) },
	kitchen = { 0.08, rgb(255, 248, 238) },
	attic = { 0.1, rgb(250, 244, 255) },
	mine = { 0.12, rgb(246, 243, 255) },
	aul = { 0.07, rgb(255, 248, 240) },
	iceport = { 0.06, rgb(244, 248, 255) },
	volcano = { 0.09, rgb(255, 246, 236) },
	airport = { 0.05, rgb(252, 252, 255) },
	lunapark = { 0.1, rgb(250, 243, 255) },
}
local haze = Instance.new("Atmosphere")
haze.Name, haze.Density, haze.Haze, haze.Glare = "MapHaze", 0, 0.4, 0
local bloom = Instance.new("BloomEffect")
bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "MapBloom", 0.18, 20, 1.4
local tone = Instance.new("ColorCorrectionEffect")
tone.Name = "MapTone"
tone.Parent = Lighting
Lighting.ShadowSoftness = 0.25
local rays = Instance.new("SunRaysEffect")
rays.Name, rays.Intensity, rays.Spread, rays.Enabled = "MapRays", 0.05, 0.7, false
rays.Parent = Lighting
local phone = game:GetService("UserInputService").TouchEnabled and not game:GetService("UserInputService").MouseEnabled

-- Реалистичный свет: солнце сильнее, ровной подсветки меньше, тени и отражения настоящие. Сколько: EnvironmentConfig.Light.
-- day: под открытым небом. Числа: во сколько раз темнее ровный свет, ярче солнце, сила неба и отражений, выдержка.
local EXTRA = { dock = 0.3, mine = 0.15 } -- этим картам выдержки нужно ещё больше: там почти всё тёмное
local REAL = { day = { 0.7, 1.2, 0.45, 0.8, 0.15 }, night = { 1.05, 1.15, 0.3, 0.6, 0.4 } }

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local moving: Tween? = nil
local first = true
local EVENING = TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) -- солнце сдвигается не рывком
local gloom = 0 -- тучи: 0 ясно, 1 пасмурно
local part = 0 -- какая часть смены уже позади

local function passed(): number
	local count = 0
	for _, child in world:GetChildren() do
		if child.Name == "Robot" and child:GetAttribute("Echo") then
			count += 1
		end
	end
	return math.clamp(count / math.max(#Level.routes - 1, 1), 0, 1)
end

local function apply(slow: boolean?)
	local id = world:GetAttribute("Level")
	local change = if slow then EVENING else CHANGE
	local goals = table.clone(usual)
	for name, value in looks[id] or {} do
		if usual[name] == nil then
			usual[name] = Lighting[name]
		end
		goals[name] = value
	end
	if goals.ClockTime and looks[id] then
		goals.ClockTime = Daylight.hour(id, goals.ClockTime, part)
	end
	-- Рассеивание в воздухе (src/shared/Scatter.luau): чем ниже солнце, тем рыжее его свет и дымка вокруг него.
	local air = if Scatter.open[id] then Scatter.air(goals.ClockTime or Lighting.ClockTime) else nil
	usual.ColorShift_Top = usual.ColorShift_Top or Lighting.ColorShift_Top or Color3.new()
	goals.ColorShift_Top = goals.ColorShift_Top or usual.ColorShift_Top
	if air then
		local own = goals.ColorShift_Top
		local k = 0.05 + air.low * 0.12
		goals.ColorShift_Top = Color3.new(math.min(own.R + air.light[1] * k, 1), math.min(own.G + air.light[2] * k, 1), math.min(own.B + air.light[3] * k, 1))
	end
	local r, g, b = Daylight.tint(id, part)
	for _, name in { "Ambient", "OutdoorAmbient" } do
		local color = goals[name]
		if color then
			goals[name] = Color3.new(math.min(color.R * r, 1), math.min(color.G * g, 1), math.min(color.B * b, 1))
		end
	end
	local tier = Config.tier(phone, false)
	local k = if tier.shadows then Config.Light else 0
	local real = if Scatter.open[id] then REAL.day else REAL.night
	for _, name in { "Ambient", "OutdoorAmbient" } do
		if goals[name] then
			goals[name] = goals[name]:Lerp(Color3.new(goals[name].R * real[1], goals[name].G * real[1], goals[name].B * real[1]), k)
		end
	end
	usual.Brightness = usual.Brightness or Lighting.Brightness
	goals.Brightness = (goals.Brightness or usual.Brightness) * (1 + (real[2] - 1) * k)
	usual.ExposureCompensation = usual.ExposureCompensation or Lighting.ExposureCompensation
	goals.ExposureCompensation = (goals.ExposureCompensation or usual.ExposureCompensation) + (real[5] + (EXTRA[id] or 0)) * k
	Lighting.GlobalShadows = tier.shadows
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = real[3] * k, real[4] * k
	rays.Enabled = tier.rays and Scatter.open[id] == true
	if moving then
		moving:Cancel()
		moving = nil
	end
	if first then -- при входе в игру ждать нечего
		for name, value in goals do
			Lighting[name] = value
		end
	elseif next(goals) then
		local tween = TweenService:Create(Lighting, change, goals)
		moving = tween
		tween:Play()
	end
	local sky = SKY[id]
	haze.Parent = if sky then Lighting else nil
	bloom.Parent = if sky then Lighting else nil
	if sky then
		-- Густоту не трогаем, чтобы дорога была видна как раньше: меняются только цвета и сияние у солнца.
		local own = sky[2]
		local far, near = own, own
		local low = 0
		if air then
			low = air.low * (1 - gloom * 0.7)
			far = own:Lerp(Color3.new(unpack(air.far)), 0.4)
			near = own:Lerp(Color3.new(unpack(air.near)), 0.6)
		end
		TweenService:Create(haze, change, { Density = sky[1], Color = far, Decay = near, Haze = 0.4 + low * 1.1, Glare = low * 0.45 }):Play()
	end
	local dark = Daylight.dark(id or "dock", part)
	bloom.Intensity = 0.16 + dark * 0.14 -- вечером вывески и фары светятся сильнее
	local mood = MOOD[id]
	TweenService:Create(tone, change, {
		Saturation = (if sky then sky[3] else 0) - gloom * 0.16,
		Brightness = -gloom * 0.05,
		Contrast = if mood then mood[1] else 0,
		TintColor = if mood then mood[2] else rgb(255, 255, 255),
	}):Play()
end
world:GetAttributeChangedSignal("Level"):Connect(function()
	first, part = false, 0
	apply()
end)
world:GetAttributeChangedSignal("Relight"):Connect(function()
	apply()
end)
-- Новое эхо: ещё одна поездка позади. Эхо убрали: началась новая смена.
local waiting = false
local function echoes(child: Instance)
	if child.Name ~= "Robot" or waiting then
		return
	end
	waiting = true
	task.defer(function()
		waiting = false
		local now = passed()
		if now ~= part then
			part = now
			apply(true)
		end
	end)
end
world.ChildAdded:Connect(echoes)
world.ChildRemoved:Connect(echoes)

-- Насколько сейчас темно, 0..1: по этому числу горят фары. В пасмурную погоду их тоже включают.
function MapLight.dark(): number
	return math.max(Daylight.dark(world:GetAttribute("Level") or "dock", part), gloom * 0.8)
end

-- Погода меняет небо: MapWeather.client.luau.
function MapLight.gloom(value: number)
	if value ~= gloom then
		gloom = value
		apply(true)
	end
end

function MapLight.add(id: string, look: { [string]: any })
	looks[id] = look
	apply()
end

return MapLight
