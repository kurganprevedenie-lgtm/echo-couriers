-- Стартовые ворота (klarik9107): в начале каждой поездки вырастают за машиной, на них горит столько лампочек, какая это поездка.
-- Машина уехала: створки закрываются, ворота складываются. Без Roblox API, тест tests/startgate.luau.
-- Модели src/client/GateModels.luau, показывает src/client/StartView.client.luau. Не твёрдые, на езду не влияют.
local StartGate = {
	BACK = 2.8, -- ворота стоят за машиной
	WIDE = 3.3, -- от середины до столба
	RISE = 0.7, -- секунд вырастают
	BULB = 0.07, -- лампочки зажигаются по очереди
	GONE = 9, -- машина отъехала на столько studs: пора закрываться
	SHUT = 0.45, -- секунд закрываются створки
	FOLD = 0.4, -- и столько складываются ворота
	JUMP = 10, -- за кадр столько не проехать: машину поставили на старт
	NEAR = 2.5, -- старт ли это: так близко к его точке
	ROWS = 4, -- пар огоньков вдоль выезда
	-- Цвет лампочек и огоньков каждой карты.
	colors = {
		dock = { 255, 200, 90 }, moscow = { 255, 214, 120 }, garden = { 255, 236, 130 }, abyss = { 130, 255, 230 }, village = { 255, 210, 100 },
		kitchen = { 255, 170, 190 }, attic = { 255, 214, 130 }, mine = { 200, 150, 255 }, aul = { 255, 190, 90 }, iceport = { 160, 230, 255 },
		volcano = { 255, 150, 70 }, airport = { 130, 210, 255 }, lunapark = { 255, 150, 225 },
	} :: { [string]: { number } },
}

-- Какая это поездка: номер маршрута, чей старт под машиной. hint: сколько поездок уже сделано, его старт проверяем первым.
function StartGate.route(routes: { any }, x: number, z: number, hint: number): number?
	local function here(r: any): boolean
		return r ~= nil and (r.sx - x) ^ 2 + (r.sz - z) ^ 2 < StartGate.NEAR ^ 2
	end
	if here(routes[hint + 1]) then
		return hint + 1
	end
	for i, r in routes do
		if here(r) then
			return i
		end
	end
	return nil
end

-- Рост ворот: чуть выше нужного и обратно. calm: без перелёта.
function StartGate.rise(age: number, calm: boolean): number
	local p = math.clamp(age / StartGate.RISE, 0, 1)
	return math.max(if calm then p * p * (3 - 2 * p) else 1 + 2.7 * (p - 1) ^ 3 + 1.7 * (p - 1) ^ 2, 0.02)
end

-- Сколько лампочек уже горит из lit.
function StartGate.bulbs(lit: number, age: number): number
	return math.clamp(math.floor((age - StartGate.RISE) / StartGate.BULB), 0, lit)
end

-- После отъезда: насколько закрыты створки (0..1) и какого роста ворота. nil: пора убрать.
function StartGate.leave(age: number): (number, number?)
	local shut = math.clamp(age / StartGate.SHUT, 0, 1)
	local fold = math.clamp((age - StartGate.SHUT - 0.15) / StartGate.FOLD, 0, 1)
	return shut * shut * (3 - 2 * shut), if fold >= 1 then nil else math.max(1 - fold * fold, 0.02)
end

-- Огоньки выезда: бегут вперёд от машины. row: пара, 1 ближе всех. Яркость 0..1.
function StartGate.run(row: number, t: number, calm: boolean): number
	if calm then
		return 0.7
	end
	local p = (t * 1.6 - row * 0.2) % 1
	return 0.25 + 0.75 * math.max(1 - p * 2.2, 0)
end

return StartGate
