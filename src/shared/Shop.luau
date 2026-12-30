-- Товары за Robux. Номера берутся в Creator Dashboard. 0: товара ещё нет, в Studio покупка бесплатная для проверки, в игре карточка скрыта.
-- kind: product можно купить много раз, pass один раз и навсегда. price: цена, которую советуем поставить в Dashboard.
-- week: набор недели, наборы сменяют друг друга по кругу и возвращаются.
-- random: даёт спины. Там, где закон запрещает платные сундуки, такие товары скрыты и не выдаются.
export type Item = { key: string, id: number, kind: string, price: number, name: string, about: string, random: boolean?, keys: number?, pets: { string }?, trails: { string }?, skins: { string }?, season: number?, week: number?, once: boolean? }

local Shop = {}

Shop.items = {
	{ key = "starter", id = 0, kind = "product", price = 149, name = "Набор новичка", about = "8 ключей и звёздный след. Один раз", random = true, keys = 8, trails = { "stars" }, once = true },
	{ key = "keys1", id = 0, kind = "product", price = 25, name = "1 ключ", about = "Открывает сундук любой карты", random = true, keys = 1 },
	{ key = "keys5", id = 0, kind = "product", price = 99, name = "5 ключей", about = "Хватит на золотой сундук", random = true, keys = 5 },
	{ key = "keys15", id = 0, kind = "product", price = 249, name = "15 ключей", about = "Три золотых сундука", random = true, keys = 15 },
	{ key = "keys40", id = 0, kind = "product", price = 599, name = "40 ключей", about = "Самый выгодный: восемь золотых сундуков", random = true, keys = 40 },
	{ key = "vip", id = 0, kind = "pass", price = 399, name = "VIP", about = "Монеты ×2 и 5 бесплатных спинов в день вместо 3", random = true },
	{ key = "second", id = 0, kind = "pass", price = 199, name = "Второй питомец", about = "Рядом едут сразу два питомца" },
	{ key = "nloshka", id = 0, kind = "product", price = 149, name = "НЛОшка", about = "Особый питомец", pets = { "nloshka" }, once = true },
	{ key = "petushok", id = 0, kind = "product", price = 199, name = "Золотой Петушок", about = "Особый питомец", pets = { "petushok" }, once = true },
	{ key = "koroleva", id = 0, kind = "product", price = 199, name = "Королева Мёда", about = "Особый питомец", pets = { "koroleva" }, once = true },
	{ key = "oblachko", id = 0, kind = "product", price = 249, name = "Китёнок Облачко", about = "Особый питомец", pets = { "oblachko" }, once = true },
	{ key = "smetankin", id = 0, kind = "product", price = 149, name = "Кот Сметанкин", about = "Особый питомец", pets = { "smetankin" }, once = true },
	{ key = "t_neon", id = 0, kind = "product", price = 59, name = "Неоновый след", about = "След за машиной", trails = { "neon" }, once = true },
	{ key = "t_fire", id = 0, kind = "product", price = 79, name = "Огненный след", about = "След за машиной", trails = { "fire" }, once = true },
	{ key = "t_ice", id = 0, kind = "product", price = 79, name = "Ледяной след", about = "След за машиной", trails = { "ice" }, once = true },
	{ key = "t_rainbow", id = 0, kind = "product", price = 129, name = "Радужный след", about = "След за машиной", trails = { "rainbow" }, once = true },
	{ key = "allpets", id = 0, kind = "product", price = 699, name = "Все особые питомцы", about = "Пять питомцев сразу, дешевле на четверть", pets = { "nloshka", "petushok", "koroleva", "oblachko", "smetankin" }, once = true },
	{ key = "alltrails", id = 0, kind = "product", price = 249, name = "Все следы", about = "Неон, огонь, лёд и радуга", trails = { "neon", "fire", "ice", "rainbow" }, once = true },
	-- Золотая дорожка: все награды видны заранее, случайных нет. season: номер из Season.luau
	{ key = "season1", id = 0, kind = "product", price = 399, name = "Золотая дорожка", about = "3 машины, 2 следа и 2 знака за поездки", season = 1, once = true },
	-- Наборы недели: машина и след вместе дешевле, чем по отдельности
	{ key = "w_fire", id = 0, kind = "product", price = 189, name = "Огненный набор", about = "Ракета и огненный след", skins = { "rocket" }, trails = { "fire" }, week = 0, once = true },
	{ key = "w_sea", id = 0, kind = "product", price = 189, name = "Морской набор", about = "Акула и ледяной след", skins = { "shark" }, trails = { "ice" }, week = 1, once = true },
	{ key = "w_space", id = 0, kind = "product", price = 209, name = "Космический набор", about = "Тарелка и неоновый след", skins = { "ufo" }, trails = { "neon" }, week = 2, once = true },
	-- Машины: только вид, ехать быстрее не помогают
	{ key = "s_bed", id = 0, kind = "product", price = 99, name = "Кровать", about = "Машина: сонная кровать", skins = { "bed" }, once = true },
	{ key = "s_rocket", id = 0, kind = "product", price = 149, name = "Ракета", about = "Машина с огнём из сопла", skins = { "rocket" }, once = true },
	{ key = "s_shark", id = 0, kind = "product", price = 149, name = "Акула", about = "Машина виляет хвостом", skins = { "shark" }, once = true },
	{ key = "s_ufo", id = 0, kind = "product", price = 199, name = "Тарелка", about = "Парит и крутит огнями", skins = { "ufo" }, once = true },
	{ key = "s_dragon", id = 0, kind = "product", price = 299, name = "Дракон", about = "Машет крыльями и дышит огнём", skins = { "dragon" }, once = true },
	{ key = "thanks1", id = 0, kind = "product", price = 50, name = "Спасибо!", about = "Поддержать авторов. След из сердечек", trails = { "love" } },
	{ key = "thanks2", id = 0, kind = "product", price = 250, name = "Большое спасибо!", about = "Поддержать авторов. След из сердечек", trails = { "love" } },
	{ key = "thanks3", id = 0, kind = "product", price = 1000, name = "Огромное спасибо!", about = "Поддержать авторов. След из сердечек", trails = { "love" } },
} :: { Item }

-- Цвета следа от машины к хвосту: красный, зелёный, синий.
Shop.trails = {
	stars = { { 255, 244, 190 }, { 255, 206, 84 }, { 180, 120, 255 } },
	neon = { { 90, 255, 220 }, { 60, 180, 255 }, { 120, 80, 255 } },
	fire = { { 255, 240, 150 }, { 255, 140, 40 }, { 220, 40, 30 } },
	ice = { { 255, 255, 255 }, { 160, 230, 255 }, { 70, 140, 255 } },
	love = { { 255, 200, 220 }, { 255, 90, 140 }, { 220, 40, 100 } },
	-- За полную коллекцию карты (Collections.luau), не продаются
	-- Сезонный путь
	snow = { { 255, 255, 255 }, { 200, 230, 255 }, { 150, 190, 255 } },
	candy = { { 255, 255, 255 }, { 255, 70, 90 }, { 255, 235, 235 }, { 220, 30, 60 } },
	aurora = { { 120, 255, 190 }, { 70, 200, 255 }, { 190, 110, 255 } },
	c_dock = { { 230, 245, 255 }, { 120, 130, 255 }, { 60, 30, 140 } },
	c_moscow = { { 255, 235, 190 }, { 235, 70, 70 }, { 130, 20, 50 } },
	c_garden = { { 255, 240, 120 }, { 140, 225, 90 }, { 255, 130, 190 } },
	c_abyss = { { 150, 255, 235 }, { 30, 160, 190 }, { 30, 50, 130 } },
	c_village = { { 255, 225, 130 }, { 225, 150, 60 }, { 120, 180, 70 } },
	c_kitchen = { { 255, 245, 225 }, { 255, 150, 190 }, { 150, 85, 55 } },
	c_attic = { { 255, 220, 130 }, { 90, 190, 175 }, { 150, 95, 190 } },
	c_iceport = { { 255, 255, 255 }, { 120, 235, 205 }, { 235, 120, 170 } },
	c_volcano = { { 255, 225, 120 }, { 255, 110, 50 }, { 60, 175, 165 } },
	c_airport = { { 255, 255, 255 }, { 90, 175, 245 }, { 255, 150, 70 } },
	c_lunapark = { { 255, 214, 100 }, { 255, 120, 180 }, { 130, 100, 225 } },
	rainbow = { { 255, 80, 80 }, { 255, 220, 70 }, { 90, 230, 120 }, { 80, 160, 255 }, { 200, 100, 255 } },
}

Shop.trailName = { stars = "Звёздный", neon = "Неоновый", fire = "Огненный", ice = "Ледяной", rainbow = "Радужный", love = "Сердечный", snow = "Снежный", candy = "Карамельный", aurora = "Сияние",
	c_dock = "Космический", c_moscow = "Столичный", c_garden = "Цветочный", c_abyss = "Глубинный", c_village = "Деревенский", c_kitchen = "Кухонный", c_attic = "Лоскутный", c_iceport = "Полярный", c_volcano = "Вулканический", c_airport = "Крылатый", c_lunapark = "Праздничный" }

Shop.WEEKS = 3 -- столько наборов недели
-- Продаётся ли товар на этой неделе. now: время сервера в секундах.
function Shop.onSale(item: Item, now: number): boolean
	return item.week == nil or now // 604800 % Shop.WEEKS == item.week
end

-- Что из товара у игрока уже есть: сколько вещей и сколько всего.
function Shop.has(item: Item, view: any): (number, number)
	local have, all = 0, 0
	for field, list in { pets = item.pets or {}, trails = item.trails or {}, skins = item.skins or {} } do
		for _, id in list do
			all += 1
			have += if view[field][id] then 1 else 0
		end
	end
	return have, all
end

-- Покупать нечего: всё из товара у игрока уже есть. Ключи и дорожка сезона так не считаются.
function Shop.complete(item: Item, view: any): boolean
	local have, all = Shop.has(item, view)
	return item.once == true and not item.keys and not item.season and all > 0 and have == all
end

Shop.byKey = {} :: { [string]: Item }
for _, item in Shop.items do
	Shop.byKey[item.key] = item
end

return Shop
