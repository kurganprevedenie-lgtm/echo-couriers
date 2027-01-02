-- Что висит в воздухе на каждой карте (klarik9107): пыльца, светлячки пещеры, пепел, планктон. Без Roblox API, тест tests/motes.luau.
-- Частицы считает видеокарта игрока (ParticleEmitter), поэтому сотни штук ничего не стоят. Показывает src/client/AirView.client.luau.
-- rate: штук в секунду. life: сколько живёт. size и speed в studs. rise: тянет вверх или вниз. glow: светится. see: самая малая прозрачность.
export type Mote = { look: string, rate: number, life: number, size: number, speed: number, rise: number, wind: number, glow: number, see: number, color: { { number } }, low: number, high: number }
local Motes = { WEAK = 0.35, CALM = 0.5 } -- во сколько раз меньше на слабом телефоне и в спокойном режиме

local function m(look: string, rate: number, life: number, size: number, speed: number, rise: number, wind: number, glow: number, see: number, low: number, high: number, a: { number }, b: { number }): Mote
	return { look = look, rate = rate, life = life, size = size, speed = speed, rise = rise, wind = wind, glow = glow, see = see, low = low, high = high, color = { a, b } }
end

Motes.maps = {
	dock = { m("spark", 22, 6, 0.3, 0.6, 0, 0.4, 1, 0.25, 4, 26, { 150, 200, 255 }, { 220, 170, 255 }) },
	moscow = { m("spark", 14, 6, 0.24, 0.8, -0.05, 0.9, 0.8, 0.4, 3, 20, { 255, 226, 170 }, { 255, 190, 150 }) },
	garden = { m("spark", 26, 6, 0.3, 0.7, 0.12, 0.8, 0.9, 0.3, 2, 18, { 255, 244, 170 }, { 255, 214, 110 }) },
	abyss = { m("spark", 26, 7, 0.33, 0.5, 0.25, 0.5, 1, 0.25, 1, 22, { 120, 255, 230 }, { 120, 180, 255 }), m("smoke", 3, 7, 9, 0.8, 0.1, 0.7, 0, 0.93, 4, 20, { 90, 190, 210 }, { 60, 130, 180 }) },
	village = { m("spark", 18, 7, 0.33, 0.8, 0.08, 1.3, 0.5, 0.25, 2, 16, { 255, 255, 250 }, { 255, 246, 214 }) },
	kitchen = { m("spark", 12, 6, 0.24, 0.4, -0.08, 0.2, 0.7, 0.45, 4, 24, { 255, 240, 214 }, { 255, 220, 180 }) },
	attic = { m("spark", 24, 8, 0.24, 0.35, -0.04, 0.2, 0.9, 0.35, 3, 24, { 255, 230, 180 }, { 210, 190, 255 }) },
	mine = { m("spark", 24, 7, 0.36, 0.6, 0.15, 0.3, 1, 0.15, 1, 18, { 160, 120, 255 }, { 90, 240, 255 }) },
	aul = { m("smoke", 4, 9, 13, 1.4, 0, 2.2, 0, 0.9, 3, 12, { 255, 244, 236 }, { 226, 232, 255 }) },
	iceport = { m("spark", 30, 5, 0.27, 0.6, -0.35, 1.1, 1, 0.1, 3, 24, { 255, 255, 255 }, { 190, 226, 255 }) },
	volcano = { m("spark", 26, 4.5, 0.36, 1.2, 0.9, 0.9, 1, 0.1, 0, 14, { 255, 214, 110 }, { 255, 96, 40 }) },
	airport = { m("spark", 12, 6, 0.24, 0.8, 0.05, 1.4, 0.6, 0.45, 3, 18, { 255, 255, 255 }, { 255, 236, 200 }) },
	lunapark = { m("spark", 26, 6, 0.33, 0.5, 0.05, 0.4, 1, 0.15, 3, 24, { 255, 180, 240 }, { 150, 220, 255 }) },
} :: { [string]: { Mote } }

-- Сколько штук в секунду сейчас.
function Motes.rate(mote: Mote, weak: boolean, calm: boolean): number
	return mote.rate * (if weak then Motes.WEAK else 1) * (if calm then Motes.CALM else 1)
end

return Motes
