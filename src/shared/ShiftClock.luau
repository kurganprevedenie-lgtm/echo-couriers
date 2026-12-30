-- Часы смены (klarik9107): сколько поездок уже позади и куда смотрят стрелки. Без Roblox API, тест tests/shiftclock.luau.
-- Смена идёт с десяти вечера до шести утра.
local ShiftClock = { START = 22, HOURS = 8 }

-- cars: сколько машин на карте вместе с эхо. Первая поездка это начало смены, последняя почти утро.
function ShiftClock.progress(cars: number, trips: number): number
	if trips < 2 then
		return 0
	end
	return math.clamp((cars - 1) / (trips - 1), 0, 1)
end

-- Углы часовой и минутной стрелки в радианах, по часовой от двенадцати.
function ShiftClock.hands(progress: number): (number, number)
	local hours = ShiftClock.START + ShiftClock.HOURS * progress
	return hours % 12 / 12 * math.pi * 2, hours % 1 * math.pi * 2
end

-- Последняя ли это поездка смены.
function ShiftClock.last(cars: number, trips: number): boolean
	return trips > 1 and cars >= trips
end

return ShiftClock
