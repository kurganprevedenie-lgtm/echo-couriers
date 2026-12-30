-- Проверка питомцев без Studio: luau tests/pets.luau
local Pets = require("../src/shared/Pets")
local Rules = require("../src/shared/PetRules")
local Shop = require("../src/shared/Shop")
local Moves = require("../src/shared/PetMoves")

-- Состав: 10 на карту, 4-3-2-1. Имена и появления не повторяются.
local count, names, shows = {}, {}, {}
for _, pet in Pets.list do
	local key = pet.map .. " " .. pet.rarity
	count[key] = (count[key] or 0) + 1
	assert(not names[pet.name], "имя повторяется: " .. pet.name)
	names[pet.name] = true
	local show = table.concat({ pet.enter, pet.act, pet.prop, pet.pattern }, " ")
	assert(not shows[show], pet.id .. ": такое появление уже есть")
	shows[show] = true
end
for _, map in { "dock", "moscow", "garden", "abyss", "village", "kitchen", "attic", "iceport", "volcano", "airport", "lunapark" } do
	for rarity, n in { common = 4, rare = 3, epic = 2, legendary = 1, shop = if map == "kitchen" or map == "attic" or map == "iceport" or map == "volcano" or map == "airport" or map == "lunapark" then 0 else 1 } do
		assert((count[map .. " " .. rarity] or 0) == n, map .. ": не то число " .. rarity)
	end
end

-- Все движения есть, числа нормальные, в конце выхода питомец стоит на месте.
local function sane(name, ...)
	for _, v in { ... } do assert(v == v and math.abs(v) < 60, name .. ": плохое число") end
end
for _, pet in Pets.list do
	local enter, act, pattern = Moves.enter[pet.enter], Moves.act[pet.act], Moves.pattern[pet.pattern]
	assert(enter and act and pattern, pet.id .. ": нет такого движения")
	for i = 0, 50 do
		sane(pet.enter, enter(i / 50))
		sane(pet.act, act(i / 5))
		sane(pet.pattern, pattern(i % 24 + 1, 24, i / 5))
	end
	local x, y, z, _, _, _, grow = enter(1)
	assert(math.abs(x) + math.abs(y) + math.abs(z) < 0.05 and math.abs(grow - 1) < 0.01, pet.enter .. ": не встал на место")
end

-- Шансы: сумма 100, и рулетка на самом деле их держит.
for _, chest in Pets.chests do
	local sum, each = 0, 0
	for _, part in chest.odds do sum += part end
	local sure = 0
	for _, id in chest.pets do each += Pets.chance(chest, id) sure += Pets.chance(chest, id, true) end
	assert(math.abs(sure - 100) < 1e-9, chest.id .. ": шансы при гарантии не дают 100")
	assert(math.abs(sum - 100) < 1e-9 and math.abs(each - 100) < 1e-9, chest.id .. ": шансы не дают 100")
	local got, n = {}, 200000
	for i = 1, n do
		local id = Rules.roll(chest, (i - 0.5) / n, false)
		got[id] = (got[id] or 0) + 1
	end
	for _, id in chest.pets do
		assert(math.abs((got[id] or 0) / n * 100 - Pets.chance(chest, id)) < 0.01, id .. ": выпадает не так часто, как написано")
	end
	-- Гарантия: даже при самом плохом числе легендарный приходит вовремя.
	local p = Rules.new()
	p.keys = 1000
	local at
	for i = 1, chest.pity do
		local r = Rules.open(p, chest.id, "keys", 0, true)
		if Pets.byId[r.pet].rarity == "legendary" then at = i break end
	end
	assert(at == chest.pity and p.pity[chest.id] == 0, chest.id .. ": гарантия не сработала")
end

-- Отказ ничего не списывает.
local p = Rules.new()
p.coins, p.keys, p.free = 10, 5, 0
for _, try in { { "dock", "coins" }, { "dock", "free" }, { "gold", "coins" }, { "gold", "free" }, { "nope", "keys" }, { "dock", "???" } } do
	local r, why = Rules.open(p, try[1], try[2], 0.5, true)
	assert(r == nil and why, "сундук открылся зря")
end
assert(not Rules.open(p, "gold", "keys", 0.5, false), "платный сундук открылся там, где запрещён")
assert(p.coins == 10 and p.keys == 5 and p.opened == 0, "отказ что-то списал")
assert(Rules.open(p, "gold", "keys", 0.5, true) and p.keys == 0)

-- Повтор поднимает уровень, но не выше предела.
p = Rules.new()
for _ = 1, 30 do Rules.givePet(p, "boltik") end
assert(p.pets.boltik == Pets.MAX_LEVEL and p.worn[1] == "boltik")
Rules.givePet(p, "iskra")
assert(Rules.wear(p, "iskra", 1) and #p.worn == 1 and p.worn[1] == "iskra")
assert(Rules.wear(p, "boltik", 2) and #p.worn == 2 and not Rules.wear(p, "gosha", 2))

-- Дни: подарок раз в день, седьмой день больше, предел соблюдён.
p = Rules.new()
assert(Rules.daily(p, 100, false) == 3 and Rules.daily(p, 100, false) == 0 and Rules.daily(p, 99, false) == 0)
for day = 101, 105 do p.free = 0 Rules.daily(p, day, false) end
p.free = 0
assert(Rules.daily(p, 106, false) == 8 and p.streak == 7)
Rules.addFree(p, 50)
assert(p.free == Rules.FREE_MAX)

-- Монеты: дневной предел.
p = Rules.new()
for _ = 1, 1000 do Rules.earn(p, Rules.COINS_TRIP, true) end
assert(p.today == Rules.COINS_DAY and p.coins == 200 + Rules.COINS_DAY)

-- Покупка выдаётся ровно один раз. Старое сохранение чинится.
p = Rules.new()
Rules.grant(p, Shop.byKey.keys5, "a") Rules.grant(p, Shop.byKey.keys5, "a") Rules.grant(p, Shop.byKey.starter, "b")
assert(p.keys == 13 and p.trail == "stars" and p.trails.stars)
for _, item in Shop.items do
	assert(item.keys or item.pets or item.trails or item.skins or item.season or item.kind == "pass", item.key .. ": ничего не даёт")
	for _, id in item.pets or {} do assert(Pets.byId[id].rarity == "shop", item.key .. ": это не особый питомец") end
	for _, id in item.trails or {} do assert(Shop.trails[id] and Shop.trailName[id], item.key .. ": нет следа") end
	assert(not item.keys or item.random, item.key .. ": ключи надо скрывать, где сундуки запрещены")
end
local old = Rules.repair({ coins = 77, pets = { boltik = 2 }, keys = "взлом" })
assert(old.coins == 77 and old.pets.boltik == 2 and old.keys == 0 and old.free == 0)
old = Rules.repair({ coins = 0 / 0, free = -5, keys = 2.7, pets = { boltik = 1, ghost = 2 }, worn = { "ghost", 5, "boltik", "kot" } })
assert(old.coins == 0 and old.free == 0 and old.keys == 2 and #old.worn == 1 and old.worn[1] == "boltik", "испорченное сохранение")
assert(Rules.earn(old, 20, false) >= 20)
print("OK: " .. #Pets.list .. " питомцев, " .. #Pets.chests .. " сундуков, шансы, гарантия, спины, покупки")
