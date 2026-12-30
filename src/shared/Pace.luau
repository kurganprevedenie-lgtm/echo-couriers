-- Справляется ли телефон: по времени кадров решает, пора ли упростить украшения. Без Roblox API, тест tests/pace.luau.
-- Решение не дёргается: упрощаем после 4 плохих секунд, возвращаем только после 20 хороших.
local Pace = { SLOW = 1 / 28, FAST = 1 / 50, WAIT = 4, BACK = 20, TINY = 1.3, SHADE = 12 }

export type State = { average: number, bad: number, good: number, weak: boolean }

function Pace.new(): State
	return { average = 1 / 60, bad = 0, good = 0, weak = false }
end

-- dt: сколько длился кадр. Возвращает true, если пора упростить.
function Pace.feed(s: State, dt: number): boolean
	if dt > 0.5 then
		return s.weak -- свернул игру или грузилась карта: это не слабый телефон
	end
	s.average += (dt - s.average) * math.min(dt * 2, 1)
	s.bad = if s.average > Pace.SLOW then s.bad + dt else 0
	s.good = if s.average < Pace.FAST then s.good + dt else 0
	if s.bad > Pace.WAIT then
		s.weak = true
	elseif s.good > Pace.BACK then
		s.weak = false
	end
	return s.weak
end

-- Деталь такого размера (studs по самой длинной стороне) на слабом телефоне не показываем. Огоньки оставляем: по ним видно дорогу.
function Pace.tiny(size: number, neon: boolean): boolean
	return size < Pace.TINY and not neon
end

return Pace
