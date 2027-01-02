-- Последняя поездка смены (klarik9107): вся карта празднует. Бегут цветные пятна, светят прожекторы, летят шары, конфетти и подарки.
-- Где что летит. Без Roblox API, тест tests/lasttrip.luau. Рисует src/client/LastTripView.client.luau.
local LastTrip = {
	SPOTS = 10, -- цветных пятен на земле
	BEAMS = 4, -- прожекторов
	BALLOONS = 6,
	PAPERS = 32, -- бумажек конфетти
	GIFTS = 3, -- подарков на парашютах
	UP = 6, -- секунд летит шар
	SKY = 24, -- на такой высоте лопается: выше он закроет камеру
	DOWN = 3.6, -- секунд опускается подарок
	OPEN = 2.2, -- секунд он открыт
	PAUSE = 1.2,
}

-- Праздник идёт? echoes: сколько поездок уже довезено.
function LastTrip.on(echoes: number, trips: number): boolean
	return trips > 1 and echoes >= trips - 1
end

-- Пятно i: вбок, вдоль и размер. Два круга навстречу друг другу. show: 0..1, вырастает.
function LastTrip.spot(i: number, clock: number, show: number, calm: boolean): (number, number, number)
	local inner = i % 2 == 0
	local speed = if calm then 0.12 else 0.75
	local a = i / LastTrip.SPOTS * math.pi * 2 + clock * (if inner then speed else -speed)
	local far = (if inner then 10 else 17) * (0.3 + 0.7 * show)
	local size = (if inner then 4.8 else 6.8) * show * (1 + (if calm then 0 else math.sin(clock * 4 + i) * 0.14))
	return math.cos(a) * far, math.sin(a) * far, size
end

-- Прожектор i: где стоит от машины и наклон в радианах. Стоят на севере, у верхнего края экрана.
function LastTrip.beam(i: number, clock: number, calm: boolean): (number, number, number, number)
	local side = i - (LastTrip.BEAMS + 1) / 2
	local sway = if calm then 0 else math.sin(clock * 1.1 + i * 1.7) * 0.42
	return side * 15, -24 - math.abs(side) * 2, -side * 0.12 + sway, if calm then 0 else math.sin(clock * 0.8 + i) * 0.2
end

-- Шар i: какой по счёту взлёт и сколько секунд он длится.
function LastTrip.balloon(i: number, clock: number): (number, number)
	local t = clock + i * LastTrip.UP / LastTrip.BALLOONS
	return math.floor(t / LastTrip.UP), t % LastTrip.UP
end

-- Откуда взлетает: сбоку от машины и не ближе к камере, чем машина.
function LastTrip.place(i: number, n: number): (number, number)
	local a = (i * 37 + n * 53) % 100 / 100
	return (if (i + n) % 2 == 0 then 1 else -1) * (17 + a * 13), 4 - (i * 61 + n * 29) % 100 / 100 * 24
end

-- Высота и размер шара.
function LastTrip.rise(age: number): (number, number)
	local k = age / LastTrip.UP
	return LastTrip.SKY * k * (0.6 + 0.4 * k), math.min(age / 0.5, 1) * math.clamp((LastTrip.UP - age) / 0.15, 0, 1)
end

-- Бумажка i вокруг машины: вбок, высота, вдоль.
function LastTrip.paper(i: number, clock: number, calm: boolean): (number, number, number)
	local speed = (if calm then 2.5 else 5) + i % 3
	local y = 22 - (clock * speed + i * 5.3) % 22
	local sway = if calm then 0 else math.sin(clock * 2 + i) * 1.2
	return ((i * 47) % 100 / 100 - 0.5) * 64 + sway, y + 0.4, ((i * 71) % 100 / 100 - 0.72) * 46
end

-- Подарок i: какой по счёту, высота, открыт 0..1 и размер.
function LastTrip.gift(i: number, clock: number): (number, number, number, number)
	local long = LastTrip.DOWN + LastTrip.OPEN + LastTrip.PAUSE
	local t = clock + i * long / LastTrip.GIFTS
	local age = t % long
	local n = math.floor(t / long)
	if age < LastTrip.DOWN then
		return n, 20 * (1 - age / LastTrip.DOWN), 0, math.min(age / 0.3, 1)
	end
	local since = age - LastTrip.DOWN
	if since > LastTrip.OPEN then
		return n, 0, 1, 0
	end
	return n, 0, math.min(since / 0.25, 1), math.clamp((LastTrip.OPEN - since) / 0.3, 0, 1)
end

return LastTrip
