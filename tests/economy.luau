-- Хватает ли радости от монет: 300 придуманных детей играют по три смены в день. Запуск: luau tests/economy.luau
-- Первая машина скоро, полная коллекция карты не вечность, но и не за день. Меняешь цены, шансы или награды: проверь здесь.
local R, Pets, Skins = require("../src/shared/PetRules"), require("../src/shared/Pets"), require("../src/shared/Skins")
math.randomseed(7)

local KIDS, SHIFTS, QUESTS = 300, 3, 260 -- смен в день, монет за три задания дня
local cheapest = math.huge
for _, skin in Skins.list do
	cheapest = math.min(cheapest, skin.coins or math.huge)
end
local chest = Pets.chestById.dock

local days, opened, empty, car = 0, 0, 0, 0
for _ = 1, KIDS do
	local p, earned, played, carAt, day, own = R.new(), 0, 0, nil, 0, 0
	earned = p.coins
	while own < #chest.pets and day < 100 do
		day += 1
		R.daily(p, day, false)
		for shift = 1, SHIFTS do
			played += 1
			earned += R.earn(p, 8 * (R.COINS_TRIP + 4) + R.COINS_SHIFT, false) -- на поездку два трюка по 2 монеты
			if shift == 1 then
				p.coins += QUESTS
				earned += QUESTS
				R.addFree(p, 1)
			end
			carAt = carAt or (if earned >= cheapest then played else nil)
		end
		while own < #chest.pets do
			local pay = if p.free > 0 then "free" elseif p.coins >= chest.coins then "coins" else nil
			if not pay then
				break
			end
			local before = table.clone(p.pets)
			local got = assert(R.open(p, chest.id, pay, math.random(), false))
			opened += 1
			own += if before[got.pet] then 0 else 1
			empty += if (before[got.pet] or 0) >= Pets.MAX_LEVEL then 1 else 0
		end
	end
	days += day
	car += carAt or 99
end
days, car, empty = days / KIDS, car / KIDS, empty / opened
print(string.format("первая машина: %.1f смены, коллекция «Дока 7»: %.1f дня, питомец уже на максимуме: %.0f%% открытий", car, days, empty * 100))
assert(car <= 3, "до первой машины слишком долго")
assert(days >= 3 and days <= 10, "коллекция собирается слишком быстро или слишком долго")
assert(empty < 0.1, "сундук слишком часто ничего не даёт")
print("OK")
