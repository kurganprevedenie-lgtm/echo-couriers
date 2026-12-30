-- Перевод: luau tests/lang.luau
local Lang = require("../src/shared/Lang")
local En = require("../src/shared/LangEn")
local Level = require("../src/shared/Level")
local Pets = require("../src/shared/Pets")
local Quests = require("../src/shared/Quests")
local Shop = require("../src/shared/Shop")
local Skins = require("../src/shared/Skins")

assert(Lang.isRussian("ru-ru") and Lang.isRussian("RU") and not Lang.isRussian("en-us") and not Lang.isRussian("es-es"))
local function clean(text)
	local out = Lang.english(text)
	assert(not string.find(out, "[\208\209]"), "остался русский: " .. text .. " -> " .. out)
	return out
end
for ru, en in En do assert(clean(ru) == en, ru .. " -> " .. Lang.english(ru)) end

-- Настоящие надписи, собранные из кусков.
for ru, en in {
	["Бип-3 · 1/8\nУдары: 2/5\nW: газ · A/D: поворот · S: тормоз"] = "Beep-3 · 1/8\nHits: 2/5\nW: gas · A/D: turn · S: brake",
	["Смена закончена\nКоснись: ещё раз"] = "Shift complete\nTap: play again",
	["8 посылок · 1 авария · 3 трюка"] = "8 parcels · 1 crash · 3 tricks",
	["Рекорд! 48.2 с"] = "New best! 48.2 s",
	["58.9 с · рекорд 48.2 с"] = "58.9 s · best 48.2 s",
	["Серия ×3  +6 мон."] = "Combo ×3  +6 coins",
	["Следующий уровень\nМосква"] = "Next level\nMoscow",
	["Едем: Садовый квартал"] = "Next stop: Garden Quarter",
	["Москва!"] = "Moscow!",
	["Турбо! 3 · Масло: занесло 2"] = "Turbo! 3 · Oil: slippery 2",
	["Обычный, +6% монет\nУровень 2 из 10"] = "Common, +6% coins\nLevel 2 of 10",
	["Редкий\nСундук: Космокапсула"] = "Rare\nChest: Space capsule",
	["Новый!  +5% монет"] = "New!  +5% coins",
	["✅ Довези 5 посылок, Открой сундук"] = "✅ Deliver 5 parcels, Open a chest",
	["+60 монет  и  +1 спин 🎁"] = "+60 coins and +1 spin 🎁",
	["4 посылки: Садовый квартал"] = "4 parcels: Garden Quarter",
	["Все 10: след «Космический» и знак 🚀"] = "All 10: Cosmic trail and badge 🚀",
	["Победа!\n1. Ты · 0:52.4  +100 мон.\n2. Bob · 5/8 · выбыл"] = "You won!\n1. You · 0:52.4  +100 coins\n2. Bob · 5/8 · out",
	["Док 7  ★★☆"] = "Dock 7  ★★☆",
	["Продолжить раунд\n+20 с · тест, бесплатно"] = "Continue round\n+20 s · test, free",
	["Бесплатно через\n12:03"] = "Free in\n12:03",
	["Открыть золотую · тест (399 R$)"] = "Unlock gold · test (399 R$)",
	["🚀 Коллекция собрана!"] = "🚀 Collection complete!",
	["1. Ты · 3/8\nДо конца: 12"] = "1. You · 3/8\nTime left: 12",
	["Ракета и огненный след\nНабор этой недели. Потом он вернётся\nУ тебя уже есть 1 из 2"] = "Rocket and fire trail\nThis week's bundle. It will come back\nYou already own 1 of 2",
	["Поймали! Осталось жизней: ♥♥"] = "Caught! Lives left: ♥♥",
} do
	assert(clean(ru) == en, ru .. "\n-> " .. Lang.english(ru))
end
-- Имена игроков и обычный английский не портим.
assert(Lang.english("Bob") == "Bob" and Lang.english("Лёва") == "Лёва" and Lang.english("") == "")

-- Всё из списков игры.
for _, id in Level.ids do
	clean(Level.nameOf(id))
	Level.select(id)
	clean(Level.badge)
	for _, r in Level.routes do clean(r.name) clean(r.line) clean(r.after) end
end
for _, pet in Pets.list do clean(pet.name) end
for _, chest in Pets.chests do clean(chest.name) end
for _, item in Shop.items do clean(item.name) clean(item.about) end
for _, name in Shop.trailName do clean(name) clean(`След «{name}»`) end
for _, skin in Skins.list do clean(skin.name) end
for day = 1, 60 do for _, q in Quests.list(day) do clean(q.text) end end

-- Меняющиеся числа не забивают память и считаются быстро.
-- Пять кусков, берём самый быстрый: занятый компьютер не должен ронять тест.
local spent = math.huge
for part = 0, 4 do
	local start = os.clock()
	for i = part * 1000 + 1, part * 1000 + 1000 do clean(`Ступень {i} · {i % 60}/60`) end
	spent = math.min(spent, (os.clock() - start) * 5)
end
assert(spent < 1.5, "перевод медленный: " .. spent)
-- Русские имена в таблице гонки: остаются как есть, но не тормозят.
-- Берём самый быстрый из 40 разов: занятый другими делами компьютер не должен ронять тест.
local hard = math.huge
for i = 1, 40 do
	start = os.clock()
	local out = Lang.english(`{i}. Лёва · 3/8\n2. Супер Кот Вася · 2/8 · выбыл\n3. Маша, привет · 1/8\nДо конца: {i}`)
	hard = math.min(hard, os.clock() - start)
	assert(string.find(out, "Лёва") and string.find(out, "Time left"), out)
end
assert(hard < 0.004, "русские имена тормозят: " .. hard)
print(string.format("OK: перевод, %.3f мс на новую надпись", spent / 5))
