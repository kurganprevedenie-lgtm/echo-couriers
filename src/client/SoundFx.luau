-- Настоящие звуки: салют, звуки персонажей, старт, удары. Короткие сигналы интерфейса лежат в Sounds.luau.
-- Все номера из официальной библиотеки Roblox (авторы Roblox и ProSoundEffects), их можно использовать в любой игре.
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local SoundFx = {}

local IDS = {
	bell = "rbxassetid://9126073001",
	crackle = "rbxassetid://9114447275",
	rocket = "rbxassetid://9125805579",
	crowd = "rbxassetid://9112766176",
	chimes = "rbxassetid://9120749869",
	spoonA = "rbxassetid://9119515749",
	spoonB = "rbxassetid://9119518114",
	pan = "rbxassetid://9125720578",
	purr = "rbxassetid://9113984347",
	ratchet = "rbxassetid://9118046636",
	reel = "rbxassetid://9116480637",
	newspaper = "rbxassetid://9125723307",
	pages = "rbxassetid://9118835414",
	spring = "rbxassetid://12222124",
	page = "rbxassetid://12222076",
	beep = "rbxassetid://9114650491",
	-- персонажи «Москвы»
	wings = "rbxassetid://9113444620",
	coo = "rbxassetid://9116146941",
	rake = "rbxassetid://9118034161",
	brush = "rbxassetid://9113597175",
	bookPages = "rbxassetid://9113550272",
	bookCatch = "rbxassetid://9113549210",
	cup = "rbxassetid://9119923655",
	musicBox = "rbxassetid://9117040377",
	horn = "rbxassetid://9114402206",
	subwayDoor = "rbxassetid://9117093066",
	subway = "rbxassetid://9119665183",
	sputnik = "rbxassetid://9113798808",
	-- персонажи «Abyss 8»
	cane = "rbxassetid://9125573847",
	claws = "rbxassetid://9126278012",
	spark = "rbxassetid://9117879477",
	envelope = "rbxassetid://9114347537",
	suction = "rbxassetid://9113537815",
	pearl = "rbxassetid://9114618921",
	bubbles = "rbxassetid://9125409816",
	shipHorn = "rbxassetid://9119077202",
	-- персонажи «Садового квартала»
	water = "rbxassetid://9117865991",
	bee = "rbxassetid://9113414621",
	leaves = "rbxassetid://9114519078",
	dig = "rbxassetid://9120634046",
	seeds = "rbxassetid://9117511024",
	slime = "rbxassetid://9119054571",
	bikeBell = "rbxassetid://9125390528",
	-- тихий фон сцен и дорога между уровнями
	spaceHum = "rbxassetid://9119413402",
	city = "rbxassetid://9112784190",
	birds = "rbxassetid://9112831284",
	underwater = "rbxassetid://9112889917",
	rocketShip = "rbxassetid://9119423075",
	burner = "rbxassetid://9120561672",
	wind = "rbxassetid://9125598315",
	thruster = "rbxassetid://9119663854",
	applause = "rbxassetid://9113138035",
	tripSpare = "rbxassetid://9114132512", -- запасной старт поездки из библиотеки
	motor = "rbxassetid://9114260905", -- такси Гены в сцене «Москвы»
	vroom = "rbxassetid://9114831574", -- рёв машины на старте
	whoosh = "rbxassetid://9126229255",
	-- победа
	victory = "rbxassetid://12222253",
	partyHorn = "rbxassetid://9117240797",
	partyHornLong = "rbxassetid://9117240781",
	boom = "rbxasset://sounds/impact_explosion_03.mp3", -- лежит в самом Roblox
	thud = "rbxasset://sounds/action_jump_land.mp3",
}

local folder = Instance.new("Folder")
folder.Name = "SoundFx"
folder.Parent = SoundService
local scene = Instance.new("Folder") -- звуки сцены: если её пропустили, они сразу замолкают
scene.Name = "Scene"
scene.Parent = folder
-- Сцены звучат в небольшом зале, а под водой глуше.
local hall = Instance.new("SoundGroup")
hall.Name = "SceneHall"
hall.Volume = 2.2 -- общая громкость сцен: тише или громче меняем здесь
hall.Parent = SoundService
local echo = Instance.new("ReverbSoundEffect")
echo.DecayTime = 1.4
echo.DryLevel = 0
echo.WetLevel = -16
echo.Parent = hall
local tone = Instance.new("EqualizerSoundEffect")
tone.HighGain, tone.MidGain, tone.LowGain = 0, 0, 0
tone.Parent = hall

-- Загружаем заранее, чтобы первый звук не опоздал.
task.spawn(function()
	local list = {}
	for name, id in IDS do
		local s = Instance.new("Sound")
		s.Name = name
		s.SoundId = id
		table.insert(list, s)
	end
	ContentProvider:PreloadAsync(list)
end)

local function play(id: string, volume: number, speed: number, duration: number, parent: Instance?)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = speed
	if parent == scene then
		s.SoundGroup = hall
	end
	s.Parent = parent or folder
	s:Play()
	-- Плавно затихает в последней трети.
	TweenService:Create(s, TweenInfo.new(duration * 0.35, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, duration * 0.65), { Volume = 0 }):Play()
	Debris:AddItem(s, duration + 0.05)
end

local function vary(amount: number): number
	return 1 + (math.random() * 2 - 1) * amount
end

-- Езда
function SoundFx.crash()
	play(IDS.boom, 0.14, 2.2 * vary(0.12), 0.35)
	play(IDS.thud, 0.45, 0.55, 0.4)
	task.delay(0.12, play, IDS.spring, 0.1, vary(0.2), 0.6) -- смешное «боинг»
end

-- Авария в параде: тише обычной, их там много.
function SoundFx.bump()
	play(IDS.thud, 0.22, 0.7 * vary(0.15), 0.35)
	play(IDS.spring, 0.06, vary(0.25), 0.5)
end

-- Впритирку: лёгкий свист и колокольчик, в серии всё выше.
function SoundFx.trick(combo: number)
	play(IDS.whoosh, 0.12, 1.7, 0.4)
	task.delay(0.05, play, IDS.bell, 0.16, 0.9 + combo * 0.18, 0.5)
end

-- Снимок: два тихих щелчка.
function SoundFx.shutter()
	play(IDS.thud, 0.12, 2.4, 0.12)
	task.delay(0.09, play, IDS.thud, 0.09, 3, 0.12)
end

function SoundFx.explosion()
	play(IDS.boom, 0.4, 0.9, 2.2)
	play(IDS.thud, 0.4, 0.4, 0.7)
end

-- Машина отскочила от края кратера и полетела: мягкая пружина и долгий тихий свист. Села: лёгкий шлепок.
function SoundFx.hopUp()
	play(IDS.spring, 0.09, 0.8 * vary(0.08), 0.6)
	play(IDS.whoosh, 0.07, 0.7, 1.1)
end

function SoundFx.hopDown()
	play(IDS.thud, 0.16, 1.2 * vary(0.1), 0.3)
end

function SoundFx.pickup()
	play(IDS.bell, 0.4, 1, 0.5)
	task.delay(0.08, play, IDS.bell, 0.4, 1.5, 0.7)
end

-- Поездка началась. Звук загружен с аккаунта владельца игры, в играх других аккаунтов Roblox может его не дать.
-- Тогда играет запасной из библиотеки.
local tripStart = Instance.new("Sound")
tripStart.Name = "TripStart"
tripStart.SoundId = "rbxassetid://80507356788091"
tripStart.Volume = 0.35
tripStart.Parent = folder
task.spawn(function()
	ContentProvider:PreloadAsync({ tripStart })
end)
-- Вместе с ним машина ревёт «вруууум», у больших персонажей ниже. Дальше едем без фона.
function SoundFx.tripStart(size: number)
	SoundFx.stopScene()
	play(IDS.vroom, 0.4, vary(0.03) / size, 3)
	if tripStart.IsLoaded and tripStart.TimeLength > 0 then
		tripStart:Play()
	else
		play(IDS.tripSpare, 0.35, 1.25, 1.75)
	end
end

-- Звезда за смену: каждая следующая выше.
function SoundFx.star(index: number)
	play(IDS.bell, 0.25, 0.8 + index * 0.25, 0.9)
end

function SoundFx.tick(left: number)
	play(IDS.bell, 0.3, 0.6 + (5 - left) * 0.06, 0.25)
end

-- Смена пройдена: самая большая победа.
function SoundFx.win()
	play(IDS.crowd, 0.45, 1, 6)
	play(IDS.victory, 0.45, 1, 1.6)
	task.delay(0.9, play, IDS.partyHornLong, 0.3, 1, 1.6)
	task.delay(1.4, play, IDS.chimes, 0.35, 1, 2.6)
end

-- Сцена
function SoundFx.rocket()
	play(IDS.rocket, 0.02, 1.5 * vary(0.15), 0.55, scene)
end

function SoundFx.firework(crackle: boolean)
	-- Мягкий хлопок вместо взрыва: салют не должен заглушать мелодию.
	play(IDS.thud, 0.055, 0.7 * vary(0.15), 0.35, scene)
	if crackle then
		play(IDS.crackle, 0.025, 1.1, 1.2, scene)
	end
end

function SoundFx.confetti()
	play(IDS.thud, 0.15, 1.6, 0.3, scene)
end

-- Тихий фон места: станция, город, птицы, вода. Нарастает плавно.
local BACKS = { dock = { "spaceHum", 0.05 }, moscow = { "city", 0.06 }, garden = { "birds", 0.12 }, abyss = { "underwater", 0.16 }, village = { "birds", 0.12 }, iceport = { "wind", 0.05 }, volcano = { "birds", 0.1 }, airport = { "birds", 0.1 }, lunapark = { "spaceHum", 0.04 } }
function SoundFx.ambience(id: string)
	tone.HighGain = if id == "abyss" then -9 else 0
	local back = BACKS[id]
	if back then
		local s = Instance.new("Sound")
		s.SoundId = IDS[back[1]]
		s.Looped = true
		s.Volume = 0
		s.SoundGroup = hall
		s.Parent = scene
		s:Play()
		TweenService:Create(s, TweenInfo.new(0.8), { Volume = back[2] }):Play()
	end
end

-- Выход персонажа: на каждой карте своё.
function SoundFx.entrance(id: string)
	play(IDS.whoosh, 0.13, vary(0.06), 1, scene)
	if id == "garden" or id == "village" then
		play(IDS.leaves, 0.25, 1.1, 1.1, scene)
	elseif id == "abyss" then
		play(IDS.bubbles, 0.25, 1, 1.3, scene)
	end
end

-- Персонаж встал на место: победа. Три варианта по кругу, чтобы не надоедало, и каждый раз радуется толпа.
local wins = 0
local shown = 0 -- номер сцены: если её пропустили, отложенные звуки уже не играют
local function later(delay: number, id: string, volume: number, speed: number, duration: number)
	local mine = shown
	task.delay(delay, function()
		if mine == shown then
			play(id, volume, speed, duration, scene)
		end
	end)
end
function SoundFx.present()
	wins += 1
	local kind = wins % 3
	if kind == 1 then
		-- Колокольчики вверх по ступенькам
		for i, note in { 1, 1.26, 1.5, 2 } do
			later((i - 1) * 0.12, IDS.bell, 0.2, note, if i == 4 then 1.4 else 0.6)
		end
		later(0.5, IDS.chimes, 0.16, 1, 2)
	elseif kind == 2 then
		later(0, IDS.victory, 0.22, 1, 1.4)
		later(0.7, IDS.partyHorn, 0.12, 1, 0.9)
	else
		later(0, IDS.partyHorn, 0.12, 1, 0.7)
		later(0.35, IDS.partyHorn, 0.12, 1.2, 0.9)
		later(0.8, IDS.bell, 0.2, 2, 1.2)
	end
	later(0.25, if kind == 2 then IDS.applause else IDS.crowd, 0.16, 1, 3)
end

-- Топот после прыжка: чем выше прыжок, тем громче.
function SoundFx.land(height: number, size: number)
	play(IDS.thud, 0.05 + math.min(height, 4) * 0.035, vary(0.08) * 1.05 / size, 0.3, scene)
end

-- Звук персонажа по имени из списка выше.
function SoundFx.cue(name: string, volume: number, speed: number, duration: number?)
	local id = IDS[name]
	if not id then -- нет такого звука: сцена идёт дальше без него
		warn("SoundFx: нет звука " .. name)
		return
	end
	play(id, volume, speed * vary(0.02), duration or 2.4, scene)
end

-- Любой звук по номеру: сундуки и голоса питомцев (PetSounds.luau). Пропустили сцену: замолкает вместе с ней.
function SoundFx.scene(id: string, volume: number, speed: number, duration: number)
	play(id, volume, speed, duration, scene)
end

function SoundFx.stopScene()
	shown += 1
	-- Затихает за треть секунды, а не обрывается.
	for _, s in scene:GetChildren() do
		s.Parent = folder
		TweenService:Create(s, TweenInfo.new(0.35), { Volume = 0 }):Play()
		Debris:AddItem(s, 0.4)
	end
end

return SoundFx
