-- Скины машин: luau tests/skins.luau
local Skins = require("../src/shared/Skins")
local Shop = require("../src/shared/Shop")
local Rules = require("../src/shared/PetRules")
local Level = require("../src/shared/Level")

assert(#Skins.list == 16)
local free, sold = 0, {}
for _, item in Shop.items do
	for _, id in item.skins or {} do
		assert(Skins.byId[id] and not item.random and item.once, item.key)
		sold[id] = sold[id] or item.week == nil
	end
end
for _, skin in Skins.list do
	local ways = (if skin.coins then 1 else 0) + (if skin.stars then 1 else 0) + (if skin.season then 1 else 0) + (if sold[skin.id] then 1 else 0)
	assert(ways == 1, skin.id .. ": получить можно ровно одним способом")
	assert(utf8.len(skin.name) <= 14 and (skin.stars or 0) <= 3 * #Level.ids)
	free += if skin.coins or skin.stars then 1 else 0
end
assert(free >= 6, "машин за игру должно быть не меньше, чем за Robux")

-- Монеты: не хватает, хватает, снять, надеть, второй раз не списывает.
local p = Rules.new()
assert(Rules.useSkin(p, "duck") and p.coins == 200 and not p.skins.duck)
p.coins = 1100
assert(Rules.useSkin(p, "duck") == nil and p.coins == 100 and p.skin == "duck")
assert(Rules.useSkin(p, "duck") == nil and p.skin == "" and p.coins == 100)
assert(Rules.useSkin(p, "duck") == nil and p.skin == "duck" and p.coins == 100)
-- Звёзды не тратятся, скины за Robux просто так не дают.
assert(Rules.useSkin(p, "tub") and not p.skins.tub)
p.maps = { dock = { stars = 3, time = 50 } }
assert(Rules.useSkin(p, "tub") == nil and p.skin == "tub" and p.maps.dock.stars == 3)
assert(Rules.useSkin(p, "dragon") and Rules.useSkin(p, "нет") and p.skin == "tub")
Rules.grant(p, Shop.byKey.s_dragon, "чек")
assert(p.skins.dragon and p.skin == "dragon")
local old = Rules.repair({ coins = 1, skins = "?" })
assert(next(old.skins) == nil and old.skin == "")
-- Наборы недели: каждую неделю ровно один, и он правда дешевле, чем вещи по отдельности.
local function alone(field, id)
	for _, item in Shop.items do
		if not item.week and item[field] and #item[field] == 1 and item[field][1] == id then return item.price end
	end
	error("нет отдельной цены: " .. id)
end
for week = 0, 9 do
	local on = {}
	for _, item in Shop.items do
		if item.week and Shop.onSale(item, week * 604800 + 5) then table.insert(on, item) end
	end
	assert(#on == 1, "набор недели должен быть один")
	assert(on[1].price < alone("skins", on[1].skins[1]) + alone("trails", on[1].trails[1]), "ложная скидка")
end
local have, all = Shop.has(Shop.byKey.w_fire, { pets = {}, trails = {}, skins = { rocket = true } })
assert(have == 1 and all == 2)
local rich = { pets = {}, trails = { stars = true, fire = true }, skins = { rocket = true } }
assert(Shop.complete(Shop.byKey.w_fire, rich) and Shop.complete(Shop.byKey.s_rocket, rich) and not Shop.complete(Shop.byKey.s_ufo, rich))
assert(not Shop.complete(Shop.byKey.starter, rich), "след уже есть, но ключи игрок ещё не получал")
print("OK: 16 машин")
