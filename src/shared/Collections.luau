-- Награда за всех 10 питомцев одной карты: особый след и знак у имени, который видят друзья. Купить её нельзя.
-- Без Roblox API, тест tests/collections.luau. Выдаёт сервер.
local Pets = require("./Pets")

export type Set = { id: string, badge: string, trail: string, name: string }

local Collections = {}

-- id: карта и её сундук. Цвета следов в Shop.luau.
Collections.sets = {
	{ id = "dock", badge = "🚀", trail = "c_dock", name = "Космический" },
	{ id = "moscow", badge = "🏙️", trail = "c_moscow", name = "Столичный" },
	{ id = "garden", badge = "🌻", trail = "c_garden", name = "Цветочный" },
	{ id = "abyss", badge = "🐙", trail = "c_abyss", name = "Глубинный" },
	{ id = "village", badge = "🐓", trail = "c_village", name = "Деревенский" },
	{ id = "kitchen", badge = "🍩", trail = "c_kitchen", name = "Кухонный" },
	{ id = "attic", badge = "🧸", trail = "c_attic", name = "Лоскутный" },
	{ id = "iceport", badge = "🐧", trail = "c_iceport", name = "Полярный" },
	{ id = "volcano", badge = "🌋", trail = "c_volcano", name = "Вулканический" },
	{ id = "airport", badge = "🛫", trail = "c_airport", name = "Крылатый" },
	{ id = "lunapark", badge = "🎡", trail = "c_lunapark", name = "Праздничный" },
} :: { Set }
Collections.MASTER = "👑" -- собраны все карты

local size: { [string]: number } = {}
for _, pet in Pets.list do
	if pet.rarity ~= "shop" then
		size[pet.map] = (size[pet.map] or 0) + 1
	end
end

function Collections.count(owned: { [string]: number }, map: string): (number, number)
	local have = 0
	for _, pet in Pets.list do
		if pet.map == map and pet.rarity ~= "shop" and owned[pet.id] then
			have += 1
		end
	end
	return have, size[map]
end

-- Выдаёт следы за полные наборы, которых ещё не было. Возвращает новые наборы.
function Collections.collect(owned: { [string]: number }, trails: { [string]: boolean }): { string }
	local fresh = {}
	for _, set in Collections.sets do
		local have, all = Collections.count(owned, set.id)
		if have >= all and not trails[set.trail] then
			trails[set.trail] = true
			table.insert(fresh, set.id)
		end
	end
	return fresh
end

-- Знаки у имени: по одному за карту, а за все карты корона.
-- signs: знаки из сезонов, они идут следом.
function Collections.badges(trails: { [string]: boolean }, signs: { [string]: boolean }?): string
	local line, count = "", 0
	for _, set in Collections.sets do
		if trails[set.trail] then
			line ..= set.badge
			count += 1
		end
	end
	line = if count == #Collections.sets then Collections.MASTER else line
	local list = {}
	for sign in signs or {} do
		table.insert(list, sign)
	end
	table.sort(list)
	return line .. table.concat(list)
end

return Collections
