-- Памятники доставок (klarik9107): довёз посылку, и рядом с домом встаёт золотая фигура. К концу смены ими заставлена вся карта.
-- Где стоят и как падают. Без Roblox API, тест tests/monuments.luau. Рисует src/client/MonumentView.client.luau.
local Decor = require("./Decor")
local Guards = require("./Guards")
local Heaps = require("./Heaps")
local Lamps = require("./Lamps")
local Level = require("./Level") :: any
local Roadside = require("./Roadside")
local Wind = require("./Wind")

export type Spot = { x: number, z: number, route: number }
local Monuments = {
	FAR = 24, -- дальше от места доставки не ставим
	APART = 9, -- между памятниками
	SEE = 58, -- рисуем только те, что рядом с машиной
	WAIT = 0.35, -- после доставки
	RISE = 0.3, -- растёт постамент
	FALL = 0.45, -- падает фигура
	COINS = 14, -- монет вылетает из-под неё
	FLY = 1.1, -- секунд они летят
}

-- Место для каждой поездки. Где у дома тесно, памятника нет.
Monuments.spots = Roadside.once(function(known: Decor.Known): { [number]: Spot }
	local mates: { any } = {}
	for _, list in { Lamps.spots(known), Wind.spots(known), Heaps.spots(known), Guards.spots(known) } :: { any } do
		for _, s in list do
			table.insert(mates, s)
		end
	end
	local free = Roadside.tester(known, { body = 2, road = 5.4, mates = mates, apart = 3.8 })
	local list: { [number]: Spot } = {}
	for i, r in Level.routes do
		for far = 7, Monuments.FAR, 1.5 do
			for n = 0, 23 do
				-- Сначала север: оттуда фигура смотрит на камеру и дорогу не закрывает.
				local a = -math.pi / 2 + (if n % 2 == 0 then 1 else -1) * (n + 1) // 2 * math.pi / 12
				local x, z = r.gx + math.cos(a) * far, r.gz + math.sin(a) * far
				if not list[i] and free(x, z) then
					local apart = true
					for _, s in list do
						apart = apart and (s.x - x) ^ 2 + (s.z - z) ^ 2 > Monuments.APART ^ 2
					end
					if apart then
						list[i] = { x = x, z = z, route = i }
					end
				end
			end
		end
	end
	return list
end)

-- Появление: рост постамента 0..1, высота фигуры над ним и как её сплющило (1 обычная).
function Monuments.pose(age: number, calm: boolean): (number, number, number)
	local t = age - Monuments.WAIT
	if t <= 0 then
		return 0, 0, 0
	end
	local base = math.min(t / Monuments.RISE, 1)
	t -= Monuments.RISE
	if calm then
		return base, 0, math.clamp(t / 0.3, 0, 1)
	end
	if t < 0 then
		return base, 0, 0
	elseif t < Monuments.FALL then
		local k = t / Monuments.FALL
		return base, 24 * (1 - k * k), 1
	end
	t -= Monuments.FALL
	return base, 0, 1 - 0.35 * math.exp(-t * 6) * math.cos(t * 20)
end

-- Монета i: вбок, высота, вдоль, размер. Вылетает, когда фигура ударила.
function Monuments.coin(i: number, age: number): (number, number, number, number)
	local t = age - Monuments.WAIT - Monuments.RISE - Monuments.FALL
	if t < 0 or t > Monuments.FLY then
		return 0, 0, 0, 0
	end
	local a = i * 2.4
	local out = (4 + i % 3 * 2) * t
	return math.cos(a) * out, 1.4 + (15 + i % 4 * 2) * t - 19 * t * t, math.sin(a) * out, math.clamp((Monuments.FLY - t) / 0.2, 0, 1)
end

-- Все посылки довезены: памятники прыгают волной.
function Monuments.dance(route: number, clock: number, calm: boolean): number
	return if calm then 0 else math.max(math.sin(clock * 5 - route * 0.7), 0) * 1.6
end

return Monuments
