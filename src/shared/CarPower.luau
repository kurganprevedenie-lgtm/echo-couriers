-- Прокачка машины за смену (klarik9107): после доставок на машину по одной прилетают детали, к последней поездке это суперкар.
-- Только картинка: скорость и удары не меняются. Без Roblox API, тест tests/carpower.luau. Модели PowerModels.luau.
local CarPower = {
	-- Порядок, в котором прилетают детали. front, side, rear: с какой стороны машины, туда сдвигаем под чужой кузов.
	list = {
		{ name = "neon", side = "low" }, { name = "pipes", side = "rear" }, { name = "plow", side = "front" }, { name = "spoiler", side = "rear" },
		{ name = "fins", side = "side" }, { name = "turbo", side = "rear" }, { name = "wings", side = "side" }, { name = "crown", side = "low" },
	} :: { { name: string, side: string } },
	FALL = 0.55, -- столько секунд деталь летит сверху
	LONG = 1.2, -- и столько всего до покоя
	GAP = 0.35, -- пауза между двумя деталями
	HALF = 1.9, -- половина ширины и длины обычной тележки
	LENGTH = 3.2,
	wing = { dock = "panel", moscow = "feather", garden = "petal", abyss = "fin", village = "feather", kitchen = "petal", attic = "panel", mine = "crystal", aul = "feather", iceport = "crystal", volcano = "flame", airport = "panel", lunapark = "flame" } :: { [string]: string },
}

-- Сколько деталей уже на машине. done: сколько доставок сделано, trips: сколько поездок в смене.
function CarPower.stage(done: number, trips: number, weak: boolean): number
	local n = math.clamp(math.ceil(done * #CarPower.list / math.max(trips - 1, 1)), 0, #CarPower.list)
	return if weak then math.min(n, 4) else n
end

-- Деталь прилетает: высота над местом, поворот, размер. Удар об машину в момент FALL, потом пружинит.
function CarPower.arrive(age: number, calm: boolean): (number, number, number)
	if age >= CarPower.LONG then
		return 0, 0, 1
	elseif age < CarPower.FALL then
		local k = age / CarPower.FALL
		local left = 1 - k * k
		return 11 * left, if calm then 0 else 6.3 * left, 0.3 + 0.9 * k
	end
	local k = (age - CarPower.FALL) / (CarPower.LONG - CarPower.FALL)
	return 0, 0, 1 + math.cos(k * 14) * 0.2 * (1 - k) ^ 2
end

-- Кольцо вспышки, когда деталь встала: ширина и прозрачность. nil: не видно.
function CarPower.flash(age: number): (number?, number)
	local k = (age - CarPower.FALL) / 0.45
	if k < 0 or k > 1 then
		return nil, 1
	end
	return 4 + 11 * k, 0.2 + 0.8 * k
end

-- Длина огня из труб. speed: доля полной скорости, больше 1 на рывке.
function CarPower.fire(speed: number, t: number, calm: boolean): number
	local flick = if calm then 0 else math.sin(t * 31) * 0.12 + math.sin(t * 47) * 0.08
	return 0.5 + 1.5 * math.clamp(speed, 0, 1) + (if speed > 1.15 then 2 else 0) + flick
end

-- Взмах крыльев: на стоянке сложены и дышат, в пути расправлены и дрожат на ветру.
function CarPower.flap(speed: number, t: number, calm: boolean): number
	local open = math.clamp(speed, 0, 1)
	return 0.75 - 0.6 * open + math.sin(t * (2.4 + open * 7)) * (if calm then 0.04 else 0.16 - 0.06 * open)
end

-- На сколько сдвинуть деталь под чужой кузов. half, length: половины ширины и длины машины.
function CarPower.shift(side: string, half: number, length: number): (number, number)
	if side == "side" then
		return math.clamp(half - CarPower.HALF, 0, 1.6), 0
	elseif side == "rear" then
		return 0, math.clamp(length - CarPower.LENGTH, 0, 2)
	elseif side == "front" then
		return 0, -math.clamp(length - CarPower.LENGTH, 0, 2)
	end
	return 0, 0
end

return CarPower
