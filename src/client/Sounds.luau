local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local Sounds = {}
local signal = "rbxasset://sounds/volume_slider.ogg"

-- Короткие сигналы звучат у игрока независимо от высоты камеры.
local function pulse(asset: string, speed: number, volume: number, duration: number)
	local sound = Instance.new("Sound")
	sound.Name = "CourierSignal"
	sound.SoundId = asset
	sound.PlaybackSpeed = speed
	sound.Volume = volume
	sound.Parent = SoundService
	sound:Play()
	local fade = TweenInfo.new(duration * 0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, duration * 0.6)
	TweenService:Create(sound, fade, { Volume = 0 }):Play()
	Debris:AddItem(sound, duration + 0.05)
end

function Sounds.menu(opening: boolean)
	pulse(signal, if opening then 1.65 else 1.2, 0.26, 0.1)
end

function Sounds.start()
	pulse(signal, 0.95, 0.3, 0.12)
	task.delay(0.1, pulse, signal, 1.45, 0.3, 0.2)
end

function Sounds.pickup()
	SoundFx.pickup()
end

function Sounds.crash()
	SoundFx.crash()
end

function Sounds.star(index: number)
	SoundFx.star(index)
end

function Sounds.bump()
	SoundFx.bump()
end

function Sounds.hop(up: boolean)
	if up then SoundFx.hopUp() else SoundFx.hopDown() end
end

function Sounds.shutter()
	SoundFx.shutter()
end

function Sounds.trick(combo: number)
	SoundFx.trick(combo)
end

function Sounds.boom()
	SoundFx.explosion()
end

local function delivery(final: boolean)
	pulse(signal, 1.25, 0.35, 0.14)
	task.delay(0.12, pulse, signal, 1.75, 0.35, 0.21)
	if final then
		task.delay(0.31, pulse, signal, 2, 0.32, 0.38)
	end
end

local previous = nil

function Sounds.update(view)
	local last = previous
	previous = view
	if not last then
		return
	end

	if view.state == "over" and last.state ~= "over" then
		if view.battery > 0 then
			delivery(true)
			SoundFx.win()
		else
			pulse(signal, 0.82, 0.36, 0.24)
			task.delay(0.2, pulse, signal, 0.49, 0.38, 0.46)
		end
	elseif view.state == "cheer" and last.state ~= "cheer" then
		delivery(false)
	elseif last.state == "over" and view.state == "ready" then
		Sounds.start()
	elseif view.state == "drive" then
		-- Обычный расход за кадр ограничен 0,1 с. Удар сразу снимает HitCost.
		if last.battery - view.battery >= Config.HitCost then
			SoundFx.crash()
			pulse(signal, 0.57, 0.28, 0.14)
		elseif last.state == "ready" then
			SoundFx.tripStart(view.size or 1)
		end
		-- Последние пять секунд тикают.
		local left = math.ceil(view.battery)
		if left <= 5 and left >= 1 and left < math.ceil(last.battery) then
			SoundFx.tick(left)
		end
		local critical = Level.battery * 0.2
		if last.battery > critical and view.battery <= critical then
			task.delay(0.16, pulse, signal, 1.9, 0.27, 0.09)
			task.delay(0.32, pulse, signal, 1.9, 0.27, 0.09)
		end
	end
end

return Sounds
