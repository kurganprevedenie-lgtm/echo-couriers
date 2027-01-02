-- Фонарики у дорог (klarik9107): где стоят и насколько ярко горят. Без Roblox API, тест tests/lamps.luau.
-- Модели src/client/LampModels.luau, показывает src/client/LampView.client.luau. Не твёрдые и не на пути.
local Decor = require("./Decor")
local Roadside = require("./Roadside")

export type Spot = Roadside.Spot
local Lamps = {
	MAX = 26, -- фонариков на карте
	POOLS = 8, -- световых пятен на дороге сразу
	AHEAD = 40, -- за сколько studs до машины фонарик загорается
	BEHIND = 16, -- и на сколько позади ещё горит
	ECHO = 13,
	GOAL = 24,
	SPEED = 62, -- волна после доставки, studs в секунду
	WAVE = 2.4, -- сколько секунд она бежит
	HIT = 0.9, -- сколько секунд огни притухают от удара
	-- Цвет огня у каждой карты: тёплый там, где дорога холодная, и наоборот.
	color = {
		dock = { 255, 190, 96 }, moscow = { 255, 208, 122 }, garden = { 255, 226, 120 }, abyss = { 120, 255, 226 },
		village = { 255, 184, 92 }, kitchen = { 255, 206, 130 }, attic = { 255, 196, 110 }, mine = { 190, 150, 255 },
		aul = { 255, 176, 84 }, iceport = { 150, 230, 255 }, volcano = { 255, 140, 64 }, airport = { 120, 200, 255 }, lunapark = { 255, 140, 220 },
	} :: { [string]: { number } },
}

-- known: места мелочей карты (Decor.all), чтобы фонарик не вырос из бочки.
Lamps.spots = Roadside.once(function(known: Decor.Known): { Roadside.Spot }
	return Roadside.pick(known, { max = Lamps.MAX, out = 5.6, gap = 15, body = 1.7, road = 4.6 })
end)

-- Сила фонариков по темноте: днём спят, в сумерках просыпаются.
function Lamps.power(dark: number): number
	return math.clamp((dark - 0.2) / 0.4, 0, 1)
end

-- Насколько ярко гореть. gap: до машины, ahead: 1 прямо перед ней, -1 позади. echo и goal: до ближайшего эхо и до точки доставки.
-- Второе число: чей это свет.
function Lamps.want(power: number, gap: number, ahead: number, echo: number, goal: number): (number, string)
	local reach = Lamps.BEHIND + (Lamps.AHEAD - Lamps.BEHIND) * math.clamp((ahead + 1) / 2, 0, 1)
	local mine = math.clamp((reach - gap) / 10, 0, 1)
	local rest = 0.22
	if goal < Lamps.GOAL then
		return math.max(0.7, mine) * power, "goal"
	elseif echo < Lamps.ECHO and echo < gap then
		return math.max(0.75, mine) * power, "echo"
	end
	return (rest + (1 - rest) * mine) * power, "road"
end

-- Загорается быстро, гаснет медленно: за машиной остаётся светлый хвост.
function Lamps.step(glow: number, want: number, dt: number): number
	return if want > glow then math.min(glow + dt * 5, want) else math.max(glow - dt * 0.6, want)
end

-- Волна после доставки: насколько фонарик в gap studs от машины вспыхнул через age секунд. Бежит и днём.
function Lamps.wave(gap: number, age: number): number
	if age < 0 or age > Lamps.WAVE then
		return 0
	end
	local late = age - gap / Lamps.SPEED
	return if late < 0 then 0 else math.clamp(1 - late / 0.8, 0, 1)
end

-- Удар: огни рядом один раз мягко притухают и возвращаются. Это не мигание, спокойному режиму хватает половины.
function Lamps.hit(gap: number, age: number, calm: boolean): number
	if age < 0 or age > Lamps.HIT or gap > 34 then
		return 1
	end
	return 1 - math.sin(age / Lamps.HIT * math.pi) * (if calm then 0.3 else 0.75)
end

return Lamps
