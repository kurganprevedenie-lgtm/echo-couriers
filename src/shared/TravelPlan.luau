-- Переезд между картами на вид (klarik9107): ворота карты, кольцо между мирами, погода в пути, титры, взмахи рук.
-- Без Roblox API, тест tests/travelplan.luau. Модели src/client/TravelGates.luau, показывает TravelExtras.luau.
local TravelPlan = { LEAVE = 3.4, ROAD = 4.5, RING = 7.5, ARRIVE = 8.4, TITLE = 9, FINISH = 12.2, FADE = 0.45 }

-- Что летит в воздухе у каждой карты: вид, цвет, скорость вниз (минус: вверх) и вбок.
TravelPlan.air = {
	dock = { "spark", { 120, 230, 255 }, 1.5, 26 },
	moscow = { "snow", { 255, 255, 255 }, 4, 9 },
	garden = { "petal", { 255, 170, 205 }, 3, 11 },
	abyss = { "bubble", { 170, 240, 255 }, -6, 7 },
	village = { "leaf", { 255, 190, 80 }, 4, 13 },
	kitchen = { "crumb", { 255, 214, 150 }, 5, 8 },
	attic = { "spark", { 255, 222, 150 }, 1, 6 },
	mine = { "spark", { 190, 140, 255 }, -2, 8 },
	aul = { "petal", { 255, 226, 170 }, 2, 15 },
	iceport = { "snow", { 236, 248, 255 }, 6, 16 },
	volcano = { "ember", { 255, 140, 50 }, -5, 9 },
	airport = { "feather", { 250, 251, 255 }, 2.4, 18 },
	lunapark = { "confetti", { 255, 146, 196 }, 3.4, 8 },
} :: { [string]: { any } }

function TravelPlan.glide(t: number, a: number, b: number): number
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
local glide = TravelPlan.glide

-- Ворота: насколько открыты. Старые открываются перед отъездом, новые к приезду.
function TravelPlan.gate(t: number, arriving: boolean): number
	return if arriving then glide(t, TravelPlan.ARRIVE + 0.2, TravelPlan.ARRIVE + 1.2) else glide(t, TravelPlan.LEAVE - 1.6, TravelPlan.LEAVE - 0.3)
end

-- Кольцо между мирами летит навстречу и проходит через транспорт ровно в RING.
function TravelPlan.ring(t: number): number
	return (TravelPlan.RING - t) * 46
end

-- Погода меняется, когда пролетели кольцо: сколько частиц ещё старых (1) или уже новых (0).
function TravelPlan.old(t: number): number
	return 1 - glide(t, TravelPlan.RING - 0.15, TravelPlan.RING + 0.5)
end

-- Частица номер i: место в коробке 72 x 34 x 22.
function TravelPlan.drop(i: number, t: number, down: number, side: number): (number, number, number)
	local x = (i * 0.618 % 1) * 72 - side * t
	local y = (i * 0.7549 % 1) * 34 - down * t
	return x % 72 - 36, y % 34 - 6, (i * 0.5698 % 1) * 22 - 5
end

-- Пассажир машет рукой: по очереди, а не все сразу. Возвращает подъём руки и взмах.
function TravelPlan.wave(i: number, t: number): (number, number)
	local k = (t * 0.45 + i * 0.37) % 1
	local up = glide(k, 0, 0.12) * (1 - glide(k, 0.5, 0.64))
	return up * 2.6, up * math.sin(t * 11 + i) * 0.4
end

-- Титры новой карты: выезжают, стоят и уходят. Возвращает 0..1.
function TravelPlan.title(t: number): number
	return glide(t, TravelPlan.TITLE, TravelPlan.TITLE + 0.45) * (1 - glide(t, TravelPlan.FINISH - 0.7, TravelPlan.FINISH - 0.35))
end

return TravelPlan
