-- Гиганты (klarik9107): после доставки питомец карты ростом с дом выпрыгивает из-под земли, перелетает через машину и ныряет обратно.
-- С каждой поездкой гость редче и крупнее, в последнюю прыгает легендарный. Без Roblox API, тест tests/giants.luau.
local Giants = {
	LONG = 1.85, -- весь прыжок, секунд: короче паузы между поездками (Config.TripPause)
	WIDE = 30, -- откуда и докуда летит вбок от машины
	NORTH = 1, -- на сколько севернее машины: под ним видна её тень
	HIGH = 13, -- высота верхней точки
	TAIL = 7, -- разноцветных шаров в хвосте
	BITS = 14, -- комьев в брызгах
	SPLASH = 0.8, -- сколько секунд летят брызги
	-- Своих питомцев у этих карт нет: берём чужих и красим в цвет карты.
	guests = {
		mine = { "gaechka", "kubik", "klac", "volna", "fugu", "meteor", "leviafan", "gorynych" },
		aul = { "gosha", "murka", "klever", "listik", "belka", "mishka", "cvetorog", "turbin" },
	} :: { [string]: { string } },
	tint = { mine = { 176, 116, 255 }, aul = { 226, 150, 84 } } :: { [string]: { number } },
}

-- Кто прыгает: list от обычных к легендарному. trip: номер поездки, trips: сколько их.
function Giants.who(list: { string }, trip: number, trips: number): string
	local k = math.clamp((trip - 1) / math.max(trips - 1, 1), 0, 1)
	return list[1 + math.floor(k * (#list - 1) + 0.5)]
end

-- Во сколько раз больше обычного питомца.
function Giants.size(trip: number, trips: number): number
	return 4.1 + 0.9 * math.clamp((trip - 1) / math.max(trips - 1, 1), 0, 1)
end

export type Pose = { x: number, y: number, z: number, pitch: number, roll: number, grow: number }

-- Где гигант через age секунд. x вбок по ходу прыжка, y: высота ног. spin: крутит сальто через бок. nil: под землёй.
function Giants.pose(age: number, spin: boolean): Pose?
	local k = age / Giants.LONG
	if k < 0 or k > 1 then
		return nil
	end
	-- Вверху чуть зависает: так успеваешь разглядеть.
	local slow = k + math.sin(k * 2 * math.pi) * 0.09
	local up = 1 - (2 * slow - 1) ^ 2
	local turn = if spin then math.clamp((k - 0.3) / 0.4, 0, 1) else 0
	return {
		x = (2 * slow - 1) * Giants.WIDE, y = -7 + (Giants.HIGH + 7) * up, z = -Giants.NORTH,
		pitch = (1 - 2 * slow) * 0.9, roll = turn * turn * (3 - 2 * turn) * math.pi * 2, grow = 0.55 + 0.45 * math.min(up * 1.6, 1),
	}
end

-- Когда бьют брызги: на вылете и на нырке.
function Giants.splashes(): (number, number)
	return 0.08, Giants.LONG * 0.9
end

-- Ком номер i в брызгах: вбок, вверх, вглубь и размер. nil: упал.
function Giants.bit(i: number, age: number): (number?, number, number, number)
	if age < 0 or age > Giants.SPLASH then
		return nil, 0, 0, 0
	end
	local k = age / Giants.SPLASH
	local a = i * 2.399
	local out = (3 + i % 4 * 1.6) * (0.4 + 1.5 * k)
	return math.cos(a) * out, (12 + i % 5 * 3) * k * (1 - k) * 1.6 + 0.3, math.sin(a) * out, (1.7 + i % 3 * 0.5) * (1 - k * k)
end

return Giants
