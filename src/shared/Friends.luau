-- Знакомые: кому игрок уже привозил посылки и сколько раз. Решает сервер, без Roblox API, тест tests/friends.luau.
local Level = require("./Level")

local Friends = {}

Friends.total = 0
local known: { [string]: boolean } = {}
for _, id in Level.ids do
	for _, route in Level.routesOf(id) do
		if not known[route.id] then
			known[route.id] = true
			Friends.total += 1
		end
	end
end

-- Дружба растёт от посылок: знакомый, приятель, друг, лучший друг. Назад не уменьшается.
Friends.STEPS = { 1, 3, 6, 10 }
Friends.COINS = 50 -- подарок лучшего друга, один раз

function Friends.level(count: number?): number
	local level = 0
	for i, need in Friends.STEPS do
		if (count or 0) >= need then
			level = i
		end
	end
	return level
end

-- Дружба выросла именно с этой посылкой.
function Friends.grew(count: number?): boolean
	return count ~= nil and count > 1 and table.find(Friends.STEPS, count) ~= nil
end

-- Привёз посылку. Возвращает true, если это новое знакомство.
function Friends.meet(met: { [string]: number }, map: string, index: number): boolean
	local id = Level.routesOf(map)[index].id
	local before = met[id] or 0
	met[id] = math.min(before + 1, 9999)
	return before == 0
end

-- Чужие имена и испорченные числа выбрасываем. Кто прошёл карту раньше, чем появился список, уже знаком со всеми на ней.
function Friends.repair(saved: any, maps: { [string]: any }): { [string]: number }
	local met = {}
	if type(saved) == "table" then
		for id, count in saved do
			if known[id] and type(count) == "number" and count >= 1 and count < 1e6 then
				met[id] = math.floor(count)
			end
		end
	end
	for map in maps do
		if table.find(Level.ids, map) then
			for _, route in Level.routesOf(map) do
				met[route.id] = met[route.id] or 1
			end
		end
	end
	return met
end

function Friends.count(met: { [string]: number }): number
	local n = 0
	for _ in met do
		n += 1
	end
	return n
end

return Friends
