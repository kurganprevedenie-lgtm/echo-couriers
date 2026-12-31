-- «Чистая езда» (klarik9107): едешь без ударов, и вокруг машины собираются значки карты. Без Roblox API, тест tests/streak.luau.
-- Модели src/client/StreakModels.luau, показывает src/client/StreakView.client.luau. Только картинка: монет и скорости не даёт.
local Streak = {
	-- Сколько studs без удара проехать до каждого значка. Последний зажигает ещё и кольцо звёздочек.
	AT = { 80, 200, 380, 620, 900 },
	WEAK = 3, -- значков на слабом телефоне, кольца нет
	STARS = 8, -- звёздочек в кольце
	RADIUS = 3.7,
	POP = 0.7, -- сколько секунд новый значок вылетает из-под колёс
	FALL = 1.6, -- сколько секунд значки катятся после удара
	CHEER = 1.8, -- сколько секунд пляшут после доставки
	SPIN = 1.2, -- сколько секунд кружат быстрее после трюка
	WAVE = 0.6, -- кольцо на земле при новом значке
	JUMP = 10, -- за один кадр столько не проехать: машину переставили на старт
	-- Цвета пяти значков каждой карты.
	colors = {
		dock = { { 120, 200, 255 }, { 255, 190, 96 }, { 150, 240, 190 }, { 255, 130, 120 }, { 255, 226, 110 } },
		moscow = { { 232, 70, 80 }, { 255, 200, 90 }, { 90, 190, 210 }, { 130, 200, 110 }, { 240, 140, 190 } },
		garden = { { 255, 170, 205 }, { 255, 240, 220 }, { 190, 150, 255 }, { 255, 170, 90 }, { 255, 222, 100 } },
		abyss = { { 255, 150, 130 }, { 255, 220, 120 }, { 130, 230, 220 }, { 200, 160, 255 }, { 255, 170, 210 } },
		village = { { 230, 70, 70 }, { 160, 210, 90 }, { 255, 200, 80 }, { 240, 120, 80 }, { 255, 226, 110 } },
		kitchen = { { 255, 150, 190 }, { 150, 100, 70 }, { 150, 220, 200 }, { 190, 160, 250 }, { 255, 222, 120 } },
		attic = { { 230, 90, 100 }, { 100, 190, 190 }, { 255, 200, 90 }, { 170, 140, 230 }, { 140, 200, 110 } },
		mine = { { 200, 130, 255 }, { 90, 230, 180 }, { 255, 110, 150 }, { 100, 190, 255 }, { 255, 220, 100 } },
		aul = { { 220, 90, 60 }, { 70, 150, 170 }, { 240, 180, 80 }, { 130, 170, 90 }, { 255, 220, 120 } },
		iceport = { { 170, 225, 255 }, { 255, 255, 255 }, { 150, 200, 255 }, { 200, 190, 255 }, { 255, 236, 160 } },
		volcano = { { 255, 130, 60 }, { 255, 90, 110 }, { 255, 190, 80 }, { 120, 210, 140 }, { 255, 230, 120 } },
		airport = { { 255, 255, 255 }, { 120, 190, 255 }, { 255, 140, 120 }, { 140, 220, 160 }, { 255, 224, 110 } },
		lunapark = { { 255, 140, 210 }, { 130, 200, 255 }, { 160, 240, 170 }, { 200, 150, 255 }, { 255, 226, 120 } },
	} :: { [string]: { { number } } },
}

-- Сколько значков уже заслужено. weak: слабый телефон.
function Streak.level(far: number, weak: boolean): number
	local count = 0
	for i, need in Streak.AT do
		if far >= need then
			count = i
		end
	end
	return if weak then math.min(count, Streak.WEAK) else count
end

-- Доля круга, где стоит значок i из count. Когда их прибавилось, остальные плавно раздвигаются (Streak.ease).
function Streak.slot(i: number, count: number): number
	return (i - 1) / math.max(count, 1)
end

function Streak.ease(from: number, to: number, dt: number, rate: number): number
	return from + (to - from) * (1 - math.exp(-rate * dt))
end

-- Место на круге от середины машины. turn: насколько повернулся круг, доли оборота. Невысоко, чтобы не закрыть дорогу и водителя.
function Streak.orbit(slot: number, turn: number, i: number, t: number, calm: boolean): (number, number, number)
	local a = (slot + turn) * math.pi * 2
	local bob = math.sin(t * 2.4 + i * 1.7) * (if calm then 0.08 else 0.25)
	return math.cos(a) * Streak.RADIUS, 1.5 + bob, math.sin(a) * Streak.RADIUS
end

-- Оборотов в секунду. trick: секунд после трюка «Впритирку».
function Streak.pace(trick: number, calm: boolean): number
	if calm then
		return 0.08
	end
	return 0.16 + (if trick < Streak.SPIN then math.sin(trick / Streak.SPIN * math.pi) * 0.9 else 0)
end

-- Новый значок: размер и какая часть пути от машины до круга пройдена. Чуть перелетает и возвращается.
function Streak.pop(age: number): (number, number)
	local p = math.clamp(age / Streak.POP, 0, 1)
	local back = 1 + 2.4 * (p - 1) ^ 3 + 1.4 * (p - 1) ^ 2
	return math.max(back, 0.02), back
end

-- Удар: значок i падает, подпрыгивает, катится прочь и тает. Сдвиг вбок, высота, размер, кувырок.
function Streak.fall(i: number, age: number): (number, number, number, number)
	local p = math.clamp(age / Streak.FALL, 0, 1)
	local far = (5 + i % 3) * (1 - (1 - p) ^ 2)
	local y
	if p < 0.3 then
		y = 1.5 + math.sin(p / 0.3 * math.pi) * 1.4 - p / 0.3 * 0.95
	else
		local q = (p - 0.3) / 0.7
		y = 0.55 + math.abs(math.sin(q * math.pi * 2)) * (1 - q) * 1.1
	end
	return far, y, math.clamp((1 - p) / 0.25, 0.02, 1), p * (8 + i)
end

-- Доставка: значки по очереди подпрыгивают, как болельщики.
function Streak.cheer(i: number, age: number, calm: boolean): number
	local a = age - i * 0.12
	if a < 0 or age > Streak.CHEER then
		return 0
	end
	return math.abs(math.sin(a * 5)) * (if calm then 0.5 else 1.8) * math.clamp((Streak.CHEER - age) / 0.4, 0, 1)
end

-- Кольцо по земле, когда прибавился значок: поперечник и прозрачность.
function Streak.wave(age: number): (number, number)
	local p = math.clamp(age / Streak.WAVE, 0, 1)
	return 3 + 8 * (1 - (1 - p) ^ 2), 0.72 + 0.28 * p
end

return Streak
