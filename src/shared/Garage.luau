-- Гараж курьера: что в нём видно и где что стоит. Без Roblox API, тест tests/garage.luau.
-- Card: только то, что можно показать другим игрокам. Монет, ключей и покупок в ней нет.
local Collections = require("./Collections")
local Level = require("./Level")
local Pets = require("./Pets")
local Skins = require("./Skins")

export type Card = { car: string, cars: { string }, pets: { string }, cups: { number }, stars: number, trips: number, badges: string }
export type Layout = { width: number, cars: { { x: number, y: number, z: number } } }

local Garage = {
	PETS = 8, -- больше телефону тяжело, а глазу тесно
	CAR_STEP = 7.6,
	ROWS = { { y = 0, z = 6.5 }, { y = 2.6, z = 13.5 } }, -- второй ряд стоит на ступеньке
	WALL = 19,
}

local ORDER = { legendary = 1, shop = 2, epic = 3, rare = 4, common = 5 }

function Garage.card(p: any): Card
	local card: Card = { car = if Skins.byId[p.skin] then p.skin else "cart", cars = {}, pets = {}, cups = {}, stars = 0, trips = p.trips or 0, badges = Collections.badges(p.trails or {}, p.signs) }
	for _, skin in Skins.list do
		if p.skins and p.skins[skin.id] and skin.id ~= card.car then
			table.insert(card.cars, skin.id)
		end
	end
	for id in p.pets or {} do
		if Pets.byId[id] then
			table.insert(card.pets, id)
		end
	end
	-- Сначала те, кто едет с игроком, потом самые редкие.
	local function rank(id: string): number
		return (if table.find(p.worn or {}, id) then 0 else 10) + ORDER[Pets.byId[id].rarity]
	end
	table.sort(card.pets, function(a, b)
		local ra, rb = rank(a), rank(b)
		return if ra ~= rb then ra < rb else a < b
	end)
	for i = #card.pets, Garage.PETS + 1, -1 do
		table.remove(card.pets, i)
	end
	-- Кубок за каждую карту: звёзд от 0 до 3.
	for i, map in Level.ids do
		local best = p.maps and p.maps[map]
		card.cups[i] = if best then best.stars else 0
		card.stars += card.cups[i]
	end
	return card
end

-- Места машин и ширина комнаты: мало вещей, камера ближе.
function Garage.layout(card: Card): Layout
	local count = #card.cars
	local first = if count > 4 then math.ceil(count / 2) else count
	local layout: Layout = { width = 30, cars = {} }
	for i = 1, count do
		local row = if i <= first then 1 else 2
		local inRow = if row == 1 then first else count - first
		local place = if row == 1 then i else i - first
		layout.cars[i] = { x = (place - (inRow + 1) / 2) * Garage.CAR_STEP, y = Garage.ROWS[row].y, z = Garage.ROWS[row].z }
	end
	layout.width = math.max(layout.width, first * Garage.CAR_STEP + 4, math.ceil(#card.pets / 2) * 13 + 10)
	return layout
end

-- Питомец номер i гуляет по своему кругу слева или справа от главной машины. Возвращает x, z и поворот.
function Garage.walk(i: number, t: number): (number, number, number)
	local side = if i % 2 == 1 then 1 else -1
	local a = t * (0.5 + i % 3 * 0.12) + i * 1.7
	local x, z = side * (8.5 + (i - 1) // 2 * 6.5) + math.cos(a) * 2.1, -4 + math.sin(a) * 1.8
	local dx, dz = -math.sin(a) * 2.1, math.cos(a) * 1.8
	return x, z, math.atan2(-dx, -dz)
end

return Garage
