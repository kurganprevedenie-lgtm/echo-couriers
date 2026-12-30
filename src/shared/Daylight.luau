-- Время суток на картах (klarik9107): к концу смены на улице вечереет, темнеет и включаются фары. Без Roblox API, тест tests/daylight.luau.
-- Свет ставит src/client/MapLight.luau, фары CarLook.luau, фонари у дверей Doorstep.luau.
local Daylight = {}

-- hour: час в конце смены. dark: насколько темно в начале и в конце, 0 день, 1 ночь.
-- tint: каким становится ровный свет к концу смены (множители красного, зелёного, синего). Темнее 0.75 не делаем: дорогу должно быть видно.
export type Day = { hour: number?, dark: { number }, tint: { number }? }
local DAYS: { [string]: Day } = {
	dock = { dark = { 0.9, 1 } },
	moscow = { hour = 18.6, dark = { 0.15, 1 }, tint = { 0.82, 0.88, 1.12 } }, -- закат и синий вечер
	garden = { hour = 17.5, dark = { 0, 0.55 }, tint = { 1.06, 0.92, 0.88 } }, -- утро, полдень и золотой вечер
	abyss = { dark = { 0.9, 1 } },
	village = { hour = 17.9, dark = { 0.1, 0.75 }, tint = { 1.02, 0.86, 0.94 } },
	kitchen = { dark = { 0.6, 0.6 } },
	attic = { dark = { 0.75, 0.85 } },
	mine = { dark = { 1, 1 } },
	aul = { hour = 18.3, dark = { 0.1, 0.95 }, tint = { 0.92, 0.84, 1.04 } }, -- от рассвета до первых огней
	iceport = { hour = 10.5, dark = { 0.5, 0 }, tint = { 1.05, 1.03, 0.98 } }, -- тут наоборот: рассветает
	volcano = { hour = 18.2, dark = { 0.35, 0.9 }, tint = { 0.95, 0.84, 0.98 } },
	airport = { hour = 17.6, dark = { 0, 0.6 }, tint = { 1.05, 0.92, 0.92 } },
	lunapark = { dark = { 0.8, 1 }, tint = { 0.94, 0.92, 1.04 } },
}
Daylight.DAYS = DAYS

local function between(a: number, b: number, part: number): number
	return a + (b - a) * math.clamp(part, 0, 1)
end

-- part: какая часть смены прошла, 0..1.
function Daylight.dark(id: string, part: number): number
	local day = DAYS[id]
	return if day then between(day.dark[1], day.dark[2], part) else 0.5
end

function Daylight.hour(id: string, start: number, part: number): number
	local day = DAYS[id]
	return if day and day.hour then between(start, day.hour, part) else start
end

function Daylight.tint(id: string, part: number): (number, number, number)
	local tint = DAYS[id] and DAYS[id].tint
	if not tint then
		return 1, 1, 1
	end
	return between(1, tint[1], part), between(1, tint[2], part), between(1, tint[3], part)
end

return Daylight
