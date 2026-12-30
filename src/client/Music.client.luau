-- Фоновая музыка: у меню, каждой карты и «Облавы» своя. По две мелодии, они сменяют друг друга, чтобы не надоесть.
-- Все записи из лицензированной библиотеки Roblox (автор APMOfficial), их можно использовать в любой игре.
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local VOLUME = 0.2 -- общая громкость музыки: тише или громче меняем здесь
local IN_SCENE = 0.35 -- во сколько раз музыка тише в сценах, чтобы были слышны персонажи
local FADE = 1.5 -- секунды плавной смены

-- Номер и поправка громкости: записи сделаны с разной силой, поправка их выравнивает (измерено в Studio).
type Track = { id: number, gain: number }
local TRACKS: { [string]: { Track } } = {
	menu = { { id = 9043887091, gain = 0.65 }, { id = 9042295159, gain = 0.7 } }, -- Lo-fi Chill, Spirit Warmth
	dock = { { id = 9042294264, gain = 0.8 }, { id = 9042294499, gain = 0.75 } }, -- Cool Touch, Round About Now
	moscow = { { id = 1845341094, gain = 1.37 }, { id = 89526375621825, gain = 0.96 } }, -- Chill Jazz, Lazy Swing
	garden = { { id = 9039994116, gain = 1.71 }, { id = 9043323476, gain = 2.31 } }, -- Good Times Ahead, Woodland Walks
	abyss = { { id = 1836098384, gain = 0.61 }, { id = 1846656403, gain = 1.07 } }, -- Dreamy Chillstep, Calm Underwater Life
	village = { { id = 1848345369, gain = 2.5 }, { id = 1847211346, gain = 0.89 } }, -- Country Guitars, Spotted Pony
	kitchen = { { id = 9042295159, gain = 0.7 }, { id = 1836098384, gain = 0.61 } }, -- Spirit Warmth, Dreamy Chillstep: временно те же, что у меню и Abyss 8
	attic = { { id = 9039416842, gain = 2.05 }, { id = 89526375621825, gain = 0.96 } }, -- Sneaky Sneaky, Lazy Swing: временно те же, что у «Облавы» и Москвы
	iceport = { { id = 1846656403, gain = 1.07 }, { id = 9042294264, gain = 0.8 } }, -- Calm Underwater Life, Cool Touch: временно те же, что у Abyss 8 и «Дока 7»
	volcano = { { id = 9039994116, gain = 1.71 }, { id = 9042294499, gain = 0.75 } }, -- Good Times Ahead, Round About Now: временно те же, что у Сада и «Дока 7»
	airport = { { id = 89526375621825, gain = 0.96 }, { id = 9042294499, gain = 0.75 } }, -- Lazy Swing, Round About Now: временно те же, что у Москвы и «Дока 7»
	lunapark = { { id = 9043067611, gain = 1.19 }, { id = 9042295159, gain = 0.7 } }, -- Jester Day, Spirit Warmth: временно те же, что у «Облавы» и меню
	mine = { { id = 1836098384, gain = 0.61 }, { id = 9042294264, gain = 0.8 } }, -- Dreamy Chillstep, Cool Touch: временно те же, что у Abyss 8 и «Дока 7»
	aul = { { id = 9043323476, gain = 2.31 }, { id = 1848345369, gain = 2.5 } }, -- Woodland Walks, Country Guitars: временно те же, что у Сада и Деревни
	chase = { { id = 9039416842, gain = 2.05 }, { id = 9043067611, gain = 1.19 } }, -- Sneaky Sneaky, Jester Day
}

local group = Instance.new("SoundGroup")
group.Name = "Music"
group.Volume = 1
group.Parent = SoundService

local place = "" -- что играет сейчас: ключ из TRACKS
local current: Sound? = nil

local function fadeOut(s: Sound)
	TweenService:Create(s, TweenInfo.new(FADE), { Volume = 0 }):Play()
	task.delay(FADE + 0.1, s.Destroy, s)
end

local function start(key: string, index: number)
	local list = TRACKS[key]
	local track = list[index]
	local s = Instance.new("Sound")
	s.Name = key .. index
	s.SoundId = "rbxassetid://" .. track.id
	s.Volume = 0
	s.SoundGroup = group
	s.Parent = group
	current = s
	-- Доиграла: следующая мелодия этой же карты.
	s.Ended:Connect(function()
		if current == s then
			s:Destroy()
			start(key, index % #list + 1)
		end
	end)
	s:Play()
	TweenService:Create(s, TweenInfo.new(FADE), { Volume = VOLUME * track.gain }):Play()
end

local function switch(key: string)
	if key == place or not TRACKS[key] then
		return
	end
	place = key
	local old = current
	current = nil
	if old then
		fadeOut(old)
	end
	start(key, math.random(#TRACKS[key]))
end

switch("menu")
workspace.ChildAdded:Connect(function(child)
	if child.Name == "ChaseWorld" then
		switch("chase")
	end
end)
if workspace:FindFirstChild("ChaseWorld") then
	switch("chase")
end

-- Сцена идёт, пока в её папке есть звуки: у каждой сцены есть тихий фон места.
task.spawn(function()
	local scene = SoundService:WaitForChild("SoundFx", math.huge):WaitForChild("Scene", math.huge)
	local quiet = false
	local function check()
		local now = #scene:GetChildren() > 0
		if now ~= quiet then
			quiet = now
			TweenService:Create(group, TweenInfo.new(0.8), { Volume = if now then IN_SCENE else 1 }):Play()
		end
	end
	scene.ChildAdded:Connect(check)
	scene.ChildRemoved:Connect(check)
end)

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local function follow()
	switch(if world:GetAttribute("Menu") then "menu" else world:GetAttribute("Level") or place)
end
world:GetAttributeChangedSignal("Menu"):Connect(follow)
world:GetAttributeChangedSignal("Level"):Connect(follow)
follow()
