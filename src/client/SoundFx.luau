-- Настоящие звуки: салют, звуки персонажей, мотор, удары. Короткие сигналы интерфейса лежат в Sounds.luau.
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
	motor = "rbxassetid://9114260905",
	whoosh = "rbxassetid://9126229255",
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
end

function SoundFx.explosion()
	play(IDS.boom, 0.4, 0.9, 2.2)
	play(IDS.thud, 0.4, 0.4, 0.7)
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
tripStart.Volume = 0.5
tripStart.Parent = folder
task.spawn(function()
	ContentProvider:PreloadAsync({ tripStart })
end)
function SoundFx.tripStart()
	if tripStart.IsLoaded and tripStart.TimeLength > 0 then
		tripStart:Play()
	else
		play(IDS.tripSpare, 0.35, 1.25, 1.75)
	end
end

function SoundFx.tick(left: number)
	play(IDS.bell, 0.3, 0.6 + (5 - left) * 0.06, 0.25)
end

function SoundFx.win()
	play(IDS.crowd, 0.18, 1, 4.5)
end

local motor = Instance.new("Sound")
motor.Name = "Motor"
motor.SoundId = IDS.motor
motor.Looped = true
motor.Volume = 0
motor.Parent = folder

-- Мотор гудит выше на скорости, у больших персонажей ниже. nil: машина не едет.
function SoundFx.motor(speed: number?, dt: number, size: number)
	local power = if speed then math.clamp(math.abs(speed) / Config.Speed, 0, 1) else 0
	local want = if speed then 0.08 + power * 0.17 else 0
	motor.Volume += (want - motor.Volume) * (1 - math.exp(-8 * dt))
	motor.PlaybackSpeed = (0.7 + power * 0.9) / size
	if speed and not motor.IsPlaying then
		motor:Play()
	elseif not speed and motor.Volume < 0.005 and motor.IsPlaying then
		motor:Stop()
	end
end

-- Сцена
function SoundFx.rocket()
	play(IDS.rocket, 0.04, 1.5 * vary(0.15), 0.55, scene)
end

function SoundFx.firework(crackle: boolean)
	-- Мягкий хлопок вместо взрыва: салют не должен заглушать мелодию.
	play(IDS.thud, 0.12, 0.7 * vary(0.15), 0.35, scene)
	if crackle then
		play(IDS.crackle, 0.05, 1.1, 1.2, scene)
	end
end

function SoundFx.confetti()
	play(IDS.thud, 0.15, 1.6, 0.3, scene)
end

-- Тихий фон места: станция, город, птицы, вода. Нарастает плавно.
local BACKS = { dock = { "spaceHum", 0.05 }, moscow = { "city", 0.06 }, garden = { "birds", 0.12 }, abyss = { "underwater", 0.16 } }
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
	if id == "garden" then
		play(IDS.leaves, 0.25, 1.1, 1.1, scene)
	elseif id == "abyss" then
		play(IDS.bubbles, 0.25, 1, 1.3, scene)
	end
end

-- Персонаж встал на место: две мягкие ноты.
function SoundFx.present()
	play(IDS.bell, 0.1, 0.8, 0.9, scene)
	task.delay(0.13, play, IDS.bell, 0.1, 1.2, 1.2, scene)
end

-- Топот после прыжка: чем выше прыжок, тем громче.
function SoundFx.land(height: number, size: number)
	play(IDS.thud, 0.05 + math.min(height, 4) * 0.035, vary(0.08) * 1.05 / size, 0.3, scene)
end

-- Звук персонажа по имени из списка выше.
function SoundFx.cue(name: string, volume: number, speed: number, duration: number?)
	play(IDS[name], volume, speed * vary(0.02), duration or 2.4, scene)
end

function SoundFx.stopScene()
	-- Затихает за треть секунды, а не обрывается.
	for _, s in scene:GetChildren() do
		s.Parent = folder
		TweenService:Create(s, TweenInfo.new(0.35), { Volume = 0 }):Play()
		Debris:AddItem(s, 0.4)
	end
end

return SoundFx
