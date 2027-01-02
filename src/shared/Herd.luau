-- Неоновая стая (klarik9107): на рывке из-под колёс вырываются светящиеся звери карты и бегут по бокам. Без Roblox API, тест tests/herd.luau.
-- Рисует src/client/HerdView.client.luau, звери из PetModel.luau.
local Giants = require("./Giants")
local Herd = {
	COUNT = 4,
	LONG = 1.7, -- секунд бегут: рывок короче, стая догоняет и растворяется
	SIZE = 1.75, -- во сколько раз больше питомца
	SPARKS = 12,
	guests = Giants.guests, -- у этих карт своих питомцев нет
}

-- Кто бежит: четыре разных зверя карты, но не легендарный: он прыгает в конце смены.
function Herd.who(list: { string }): { string }
	local out = {}
	local most = math.max(#list - 1, 1)
	for i = 1, Herd.COUNT do
		table.insert(out, list[(math.floor((i - 1) * most / Herd.COUNT)) % #list + 1])
	end
	return out
end

-- Зверь i: вбок от машины, позади неё, высота прыжка, рост 0..1. nil: не бежит.
function Herd.pose(i: number, age: number, calm: boolean): (number?, number, number, number)
	local start = (i - 1) // 2 * 0.12
	local t = age - start
	local long = Herd.LONG - start
	if t < 0 or t > long then
		return nil, 0, 0, 0
	end
	local side = if i % 2 == 0 then 1 else -1
	local row = (i - 1) // 2
	local out = math.min(t / 0.25, 1)
	-- Вырываются сзади, почти догоняют машину и отстают. Вперёд не выбегают: дорогу видно.
	local back = 9 - 6.5 * math.sin(math.min(t / 0.9, 1) * math.pi / 2) + row * 4.5 + math.max(t - 1, 0) * 7
	local hop = if calm then 0 else math.abs(math.sin(t * 9 + i * 0.8)) * 1.5
	local grow = math.min(t / 0.18, 1) * math.clamp((long - t) / 0.3, 0, 1)
	return side * (2 + (2.9 + row * 1.6) * out), back, hop, grow
end

-- Искра i: сколько секунд назад вылетела из-под лап. Вбок, позади, высота, размер.
function Herd.spark(i: number, age: number): (number, number, number, number)
	local t = age - i * 0.09
	if t < 0 or t > 0.7 then
		return 0, 0, 0, 0
	end
	local side = if i % 2 == 0 then 1 else -1
	return side * (4 + i % 3 + t * 5), 8 + i % 4 * 2 + t * 6, 0.6 + 7 * t - 10 * t * t, 0.75 * (1 - t / 0.7)
end

return Herd
