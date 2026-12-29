-- Задания дня: luau tests/quests.luau
local Quests = require("../src/shared/Quests")
local Rules = require("../src/shared/PetRules")

-- Любой день: три разных выполнимых задания с короткими надписями.
local seen = {}
for day = 20000, 20060 do
	local list = Quests.list(day)
	assert(#list == 3 and list[2].map)
	for _, q in list do
		assert(q.goal > 0 and q.coins > 0 and utf8.len(q.text) <= 32, q.text)
		seen[q.text] = true
	end
	local p = Quests.new()
	assert(Quests.roll(p, day) and not Quests.roll(p, day) and not Quests.roll(p, day - 1))
	-- Обычный день игрока закрывает всё.
	local coins, all, times = 0, false, 0
	for shift = 1, 2 do
		for _ = 1, 8 do
			for event, amount in { trip = 1, clean = 1, trick = 1 } do
				local _, c, a = Quests.event(p, event, amount, list[2].map)
				coins += c
				all = all or a
				times += if a then 1 else 0
			end
		end
		for event, amount in { shift = 1, stars = 1 + shift, chest = 1 } do
			local _, c, a = Quests.event(p, event, amount, nil)
			coins += c
			all = all or a
			times += if a then 1 else 0
		end
	end
	assert(all and times == 1, "спин за три задания должен быть ровно один")
	assert(coins == list[1].coins + list[2].coins + list[3].coins and Quests.complete(p) == 3)
end
local kinds = 0
for _ in seen do kinds += 1 end
assert(kinds >= 10, "задания слишком одинаковые")

-- Чужая карта не считается, звёзды не складываются из разных смен.
local p = Quests.new()
Quests.roll(p, 20000)
Quests.event(p, "trip", 1, "нет такой карты")
assert(p.done[2] == 0)
for day = 20000, 20010 do
	if Quests.list(day)[3].event == "stars" then
		Quests.roll(p, day)
		Quests.event(p, "stars", 1) Quests.event(p, "stars", 1)
		assert(p.done[3] == 1)
		break
	end
end

-- Старое и испорченное сохранение.
assert(Rules.repair({ coins = 1 }).quests.day == 0)
local q = Rules.repair({ quests = { day = 5, done = { "x", 2 } } }).quests
assert(q.day == 5 and q.done[1] == 0 and q.done[2] == 2 and q.done[3] == 0)
print("OK: задания дня")
