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

-- Мотор гудит выше на скорости. nil: машина не едет.
function SoundFx.motor(speed: number?, dt: number)
	local power = if speed then math.clamp(math.abs(speed) / Config.Speed, 0, 1) else 0
	local want = if speed then 0.08 + power * 0.17 else 0
	motor.Volume += (want - motor.Volume) * (1 - math.exp(-8 * dt))
	motor.PlaybackSpeed = 0.7 + power * 0.9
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

function SoundFx.entrance()
	play(IDS.whoosh, 0.15, 0.9, 1, scene)
end

-- Звук персонажа по имени из списка выше.
function SoundFx.cue(name: string, volume: number, speed: number)
	play(IDS[name], volume, speed, 2.4, scene)
end

function SoundFx.stopScene()
	scene:ClearAllChildren()
end

return SoundFx
