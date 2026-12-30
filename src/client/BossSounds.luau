-- Звуки боссов (klarik9107): собраны из уже проверенных записей SoundFx, только ниже и громче. Своих номеров тут нет.
local SoundService = game:GetService("SoundService")
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local BossSounds = {}

-- имя, громкость, скорость, сколько секунд, пауза перед звуком
local ROAR: { [string]: { { any } } } = {
	metal = { { "horn", 0.5, 0.42, 2 }, { "ratchet", 0.5, 0.5, 1.6, 0.1 }, { "boom", 0.4, 0.6, 2 } },
	steam = { { "burner", 0.6, 0.7, 2 }, { "bell", 0.35, 0.45, 2.4 }, { "shipHorn", 0.3, 1.5, 1.4, 0.2 } },
	plant = { { "slime", 0.6, 0.42, 2 }, { "claws", 0.5, 0.5, 1.4, 0.1 }, { "vroom", 0.3, 0.5, 1.6 } },
	deep = { { "shipHorn", 0.5, 0.5, 2.6 }, { "bubbles", 0.5, 0.6, 2 } },
	storm = { { "wind", 0.7, 1.2, 2.4 }, { "boom", 0.5, 0.45, 2.4 }, { "wings", 0.5, 0.7, 1.6 } },
	pan = { { "pan", 0.6, 0.5, 1.6 }, { "burner", 0.5, 0.6, 2 }, { "pan", 0.5, 0.7, 1.4, 0.4 } },
	gong = { { "bell", 0.6, 0.3, 3 }, { "ratchet", 0.4, 0.6, 1.6, 0.2 }, { "chimes", 0.4, 0.5, 2.4 } },
	dragon = { { "burner", 0.7, 0.45, 2.4 }, { "vroom", 0.5, 0.38, 2.2 }, { "boom", 0.4, 0.6, 2 } },
	stone = { { "boom", 0.6, 0.38, 2.6 }, { "vroom", 0.4, 0.3, 2.4 } },
	horn = { { "shipHorn", 0.6, 0.72, 2.6 }, { "claws", 0.3, 0.4, 1.4, 0.2 } },
	jet = { { "rocketShip", 0.6, 0.8, 2.6 }, { "vroom", 0.4, 0.8, 2 } },
	circus = { { "partyHornLong", 0.5, 0.5, 2.4 }, { "musicBox", 0.4, 0.7, 2.6 }, { "crowd", 0.3, 0.7, 2.4 } },
}

function BossSounds.cue(name: string, volume: number, speed: number, duration: number?)
	SoundFx.cue(name, volume, speed, duration)
end

local shift = 0 -- меняется, когда битва закончилась: опоздавшие звуки не играем
function BossSounds.roar(kind: string, volume: number)
	local mine = shift
	for _, s in ROAR[kind] do
		task.delay(s[5] or 0, function()
			if shift == mine then
				SoundFx.cue(s[1], s[2] * volume, s[3], s[4])
			end
		end)
	end
end

-- Музыка битвы: те же мелодии, что у «Облавы», с каждой фазой быстрее. Обычная музыка карты на это время молчит.
local TRACKS = { { id = 9039416842, gain = 0.4 }, { id = 9043067611, gain = 0.24 } }
local music: Sound? = nil
function BossSounds.music(index: number)
	local track = TRACKS[index % 2 + 1]
	local scene = SoundService:FindFirstChild("SoundFx") and (SoundService :: any).SoundFx:FindFirstChild("Scene")
	if not scene then
		return
	end
	local s = Instance.new("Sound")
	s.Name = "BossMusic"
	s.SoundId = "rbxassetid://" .. track.id
	s.Volume = track.gain
	s.Looped = true
	s.Parent = scene -- пока он здесь, Music.client.luau играет тише
	s:Play()
	music = s
end
function BossSounds.tempo(speed: number)
	if music then
		music.PlaybackSpeed = speed
	end
end
function BossSounds.stop()
	shift += 1
	music = nil
	SoundFx.stopScene()
end

return BossSounds
