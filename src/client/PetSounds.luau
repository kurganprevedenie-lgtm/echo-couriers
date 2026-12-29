-- Голоса питомцев и звуки сундуков. Номера только из библиотеки Roblox и ProSoundEffects.
-- У каждого питомца свой голос: номер, громкость, скорость (выше: тоньше), длина в секундах.
-- Громкость подобрана по измеренной силе записи: все звучат одинаково и негромко.
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local PetSounds = {}

type Voice = { any }
PetSounds.voices = {
	boltik = { 9113955372, 0.47, 1.5, 0.9 }, iskra = { 9117006438, 0.09, 1, 0.9 }, kubik = { 9112752910, 0.09, 1, 1 },
	gaechka = { 9120220652, 0.17, 1, 1.2 }, orbi = { 9113798808, 0.06, 1.1, 1.6 }, kometa = { 9125646918, 0.53, 1.1, 1.8 },
	antenka = { 9113411566, 0.27, 1, 1.6 }, neonik = { 9113984526, 0.45, 1.3, 1.2 }, meteor = { 9114446852, 0.14, 0.8, 1.3 },
	zvezdoryk = { 9116302511, 0.07, 1.05, 2 },
	gosha = { 9116146941, 0.77, 1, 1.6 }, murka = { 9113984347, 0.15, 1.1, 1.6 }, chik = { 9117009473, 0.23, 1.3, 0.8 },
	taksik = { 9113955086, 0.54, 1.7, 0.8 }, matreshik = { 9120757555, 0.18, 1.2, 0.9 }, belka = { 9119556240, 0.34, 1.2, 0.9 },
	samovar = { 9120223935, 0.05, 0.8, 1.2 }, mishka = { 9113629819, 0.20, 0.9, 1.8 }, mashinist = { 9120223277, 0.08, 1, 1.8 },
	zharptica = { 9125473976, 0.18, 1.3, 1.2 },
	tochka = { 9113414107, 0.31, 1.3, 1.4 }, ulitik = { 9120086770, 0.14, 0.9, 0.9 }, kvak = { 9113859538, 0.08, 1, 1 },
	zhora = { 9125994570, 0.05, 1, 0.9 }, pyltsa = { 9114369623, 0.16, 1.1, 2 }, klever = { 9119536579, 0.19, 1.2, 0.8 },
	listik = { 9114519078, 1.20, 1.2, 1.2 }, kaktus = { 9113660780, 0.22, 1.1, 1.2 }, roza = { 9119557307, 0.19, 1, 0.9 },
	cvetorog = { 9119447936, 0.53, 1, 3 },
	bul = { 9112751536, 0.24, 1, 0.9 }, klac = { 9113958292, 0.12, 1.1, 1 }, zvezdochka = { 9120752412, 1.20, 1.2, 1.8 },
	kasya = { 9114428331, 0.10, 1.2, 0.8 }, konyok = { 9118860934, 0.13, 1.1, 1 }, fugu = { 9118408758, 0.12, 0.9, 1 },
	volna = { 9117947034, 0.28, 1, 1 }, chernilka = { 9119990452, 0.12, 1, 1 }, ogonyok = { 9114246115, 0.05, 1.2, 1.6 },
	leviafan = { 9114160185, 0.06, 0.9, 3 },
	pip = { 9117010372, 0.27, 1.4, 0.7 }, hryun = { 9117352636, 0.21, 1, 1 }, kryak = { 9117241038, 0.30, 0.9, 0.7 },
	kudryash = { 9116207047, 0.07, 1.1, 1.1 }, mu = { 9113627811, 0.08, 1.3, 1.7 }, dunya = { 9113443288, 0.19, 1, 1.1 },
	ga = { 9117240429, 0.17, 0.75, 0.9 }, veterok = { 9114127036, 0.11, 1.1, 1.8 }, uhu = { 9117181540, 0.13, 1.1, 2.4 },
	gorynych = { 9126100173, 0.08, 1, 2.4 },
	-- «Ночная кухня»: номера уже есть в проекте, высота другая
	pechenka = { 9120757555, 0.18, 1.5, 0.8 }, lozhkin = { 9119515749, 0.16, 1.3, 0.8 }, lukovka = { 9120086770, 0.14, 1.3, 0.9 },
	solya = { 9120223277, 0.07, 1.4, 1 }, pyh = { 9120223935, 0.05, 1.2, 1.2 }, hrustik = { 9125720578, 0.12, 1.4, 0.8 },
	kislinka = { 9112751536, 0.22, 1.35, 0.9 }, glazur = { 9119447936, 0.45, 1.3, 1.6 }, zhguchka = { 9114444052, 0.13, 1.4, 1 },
	tortozavr = { 9126100173, 0.07, 1.25, 2.2 },
	nloshka = { 162670150, 0.32, 1.2, 1.6 }, petushok = { 9114898444, 0.15, 1.1, 2 }, koroleva = { 9113414621, 0.13, 1, 1.6 },
	oblachko = { 9119035917, 0.10, 0.9, 2.4 }, smetankin = { 9113984347, 0.16, 0.8, 2 },
} :: { [string]: Voice }

PetSounds.effects = {
	open = { 9120873789, 0.11, 1, 0.9 }, magic = { 9125646918, 0.53, 0.8, 1.8 }, sparkle = { 9119447936, 0.41, 1.2, 2.6 },
	coins = { 9113849492, 0.16, 1.1, 0.9 }, zap = { 9116280294, 0.04, 1.1, 0.9 },
	thunder = { 9126082854, 0.08, 1, 3.6 }, thunderBig = { 9120016256, 0.11, 1, 5 }, fanfare = { 9114898444, 0.10, 1, 2.4 },
	fire = { 9114444052, 0.14, 1, 1.1 },
} :: { [string]: Voice }

local TICK = "rbxasset://sounds/volume_slider.ogg"
local THUD = "rbxasset://sounds/action_jump_land.mp3"

local function run(v: Voice, volume: number?, speed: number?)
	SoundFx.scene("rbxassetid://" .. v[1], v[2] * (volume or 1), v[3] * (speed or 1), v[4])
end

function PetSounds.voice(id: string)
	local v = PetSounds.voices[id]
	if v then
		run(v)
	end
end

function PetSounds.play(name: string, volume: number?, speed: number?)
	run(PetSounds.effects[name], volume, speed)
end

-- Карточка прошла под стрелкой: чем медленнее лента, тем ниже щелчок.
function PetSounds.tick(slow: number)
	SoundFx.scene(TICK, 0.12, 1.9 - slow * 0.7, 0.07)
end

function PetSounds.thud(power: number)
	SoundFx.scene(THUD, 0.08 + power * 0.14, 0.75 + math.random() * 0.2, 0.3)
end

PetSounds.stop = SoundFx.stopScene

return PetSounds
