-- Все питомцы и сундуки. Без Roblox API, поэтому проверяется тестом tests/pets.luau.
-- По 10 питомцев на карту: 4 обычных, 3 редких, 2 эпических, 1 легендарный. Плюс 5 особых только из магазина, без случайности.
-- У каждого своё появление: enter (как выходит), act (что делает), prop и pattern (что летает вокруг). Повторов нет, это проверяет тест.
export type Pet = { id: string, name: string, map: string, rarity: string, enter: string, act: string, prop: string, pattern: string }
export type Chest = { id: string, name: string, coins: number?, keys: number, free: boolean, odds: { [string]: number }, pity: number, pets: { string } }

local Pets = {}

Pets.RARITIES = { "common", "rare", "epic", "legendary" }
Pets.RARITY_NAME = { common = "Обычный", rare = "Редкий", epic = "Эпический", legendary = "Легендарный", shop = "Особый" }
-- Сколько процентов к монетам за доставку даёт надетый питомец, и ещё столько за каждый уровень сверх первого.
Pets.BONUS = { common = 5, rare = 10, epic = 15, legendary = 25, shop = 0 }
Pets.BONUS_LEVEL = 1
Pets.MAX_LEVEL = 10

local rows = {
	-- id, имя, карта, редкость, выход, действие, предметы, узор
	{ "boltik", "Щенок Болтик", "dock", "common", "drop", "wiggle", "nut", "fountain" },
	{ "iskra", "Мышка Искорка", "dock", "common", "roll", "jump", "spark", "burst" },
	{ "kubik", "Слайм Кубик", "dock", "common", "grow", "bounce", "cube", "orbit" },
	{ "gaechka", "Черепашка Гаечка", "dock", "common", "slide", "nod", "nut", "rain" },
	{ "orbi", "Планетка Орби", "dock", "rare", "spiral", "float", "star", "orbit" },
	{ "kometa", "Лисёнок Комета", "dock", "rare", "rocket", "circle", "spark", "spiral" },
	{ "antenka", "Жучок Антенка", "dock", "rare", "portal", "shimmy", "ring", "wave" },
	{ "neonik", "Кот Неоник", "dock", "epic", "beam", "pounce", "neon", "helix" },
	{ "meteor", "Ёж Метеорчик", "dock", "epic", "cannon", "stomp", "rock", "rain" },
	{ "zvezdoryk", "Лев Звездорык", "dock", "legendary", "storm", "roar", "star", "galaxy" },

	{ "gosha", "Голубь Гоша", "moscow", "common", "fly", "peck", "feather", "rain" },
	{ "murka", "Кошка Мурка", "moscow", "common", "hop", "wiggle", "yarn", "fountain" },
	{ "chik", "Воробей Чик", "moscow", "common", "roll", "peck", "crumb", "burst" },
	{ "taksik", "Такса Таксик", "moscow", "common", "slide", "circle", "ticket", "fountain" },
	{ "matreshik", "Матрёшик", "moscow", "rare", "grow", "spin", "flower", "orbit" },
	{ "belka", "Белочка Парковая", "moscow", "rare", "hop", "jump", "acorn", "rain" },
	{ "samovar", "Самоварчик", "moscow", "rare", "burrow", "shimmy", "steam", "column" },
	{ "mishka", "Мишка Ушанка", "moscow", "epic", "drop", "stomp", "snow", "rain" },
	{ "mashinist", "Кот Машинист", "moscow", "epic", "rocket", "wave", "ticket", "spiral" },
	{ "zharptica", "Жар-птица", "moscow", "legendary", "storm", "soar", "feather", "phoenix" },

	{ "tochka", "Коровка Точка", "garden", "common", "fly", "shimmy", "leaf", "orbit" },
	{ "ulitik", "Улитик", "garden", "common", "slide", "wave", "drop", "fountain" },
	{ "kvak", "Лягушонок Квак", "garden", "common", "hop", "bounce", "drop", "burst" },
	{ "zhora", "Червячок Жора", "garden", "common", "burrow", "wiggle", "crumb", "fountain" },
	{ "pyltsa", "Бабочка Пыльца", "garden", "rare", "spiral", "circle", "flower", "spiral" },
	{ "klever", "Кролик Клевер", "garden", "rare", "burrow", "jump", "clover", "burst" },
	{ "listik", "Ёжик Листик", "garden", "rare", "roll", "spin", "leaf", "rain" },
	{ "kaktus", "Кактусёнок", "garden", "epic", "grow", "wave", "flower", "wave" },
	{ "roza", "Лисичка Роза", "garden", "epic", "portal", "pounce", "petal", "helix" },
	{ "cvetorog", "Единорог Цветорог", "garden", "legendary", "storm", "prance", "petal", "bloom" },

	{ "bul", "Рыбка Буль", "abyss", "common", "bubble", "float", "bubble", "fountain" },
	{ "klac", "Крабик Клац", "abyss", "common", "burrow", "shimmy", "shell", "fountain" },
	{ "zvezdochka", "Звёздочка Морская", "abyss", "common", "spiral", "spin", "bubble", "orbit" },
	{ "kasya", "Креветка Кася", "abyss", "common", "swing", "jump", "bubble", "burst" },
	{ "konyok", "Морской Конёк", "abyss", "rare", "bubble", "nod", "bubble", "column" },
	{ "fugu", "Рыбка Фугу", "abyss", "rare", "grow", "float", "drop", "wave" },
	{ "volna", "Черепашка Волна", "abyss", "rare", "slide", "float", "drop", "spiral" },
	{ "chernilka", "Осьминожка Чернилка", "abyss", "epic", "portal", "wave", "ink", "helix" },
	{ "ogonyok", "Удильщик Огонёк", "abyss", "epic", "beam", "circle", "neon", "spiral" },
	{ "leviafan", "Левиафанчик", "abyss", "legendary", "storm", "coil", "bubble", "whirlpool" },

	{ "pip", "Цыплёнок Пип", "village", "common", "egg", "peck", "shell", "burst" },
	{ "hryun", "Поросёнок Хрюн", "village", "common", "roll", "wiggle", "mud", "fountain" },
	{ "kryak", "Утёнок Кряк", "village", "common", "slide", "shimmy", "drop", "rain" },
	{ "kudryash", "Ягнёнок Кудряш", "village", "common", "hop", "nod", "wool", "orbit" },
	{ "mu", "Телёнок Му", "village", "rare", "swing", "stomp", "milk", "fountain" },
	{ "dunya", "Козочка Дуня", "village", "rare", "cannon", "jump", "clover", "rain" },
	{ "ga", "Гусь Га", "village", "rare", "fly", "circle", "feather", "burst" },
	{ "veterok", "Жеребёнок Ветерок", "village", "epic", "rocket", "pounce", "hay", "spiral" },
	{ "uhu", "Сова Амбарная", "village", "epic", "beam", "nod", "feather", "helix" },
	{ "gorynych", "Дракоша Горыныч", "village", "legendary", "storm", "breathe", "spark", "inferno" },

	{ "pechenka", "Печенька Крошка", "kitchen", "common", "roll", "nod", "crumb", "fountain" },
	{ "lozhkin", "Ложкин", "kitchen", "common", "hop", "spin", "sugar", "orbit" },
	{ "lukovka", "Луковка", "kitchen", "common", "burrow", "shimmy", "leaf", "rain" },
	{ "solya", "Солонка Соля", "kitchen", "common", "slide", "jump", "sugar", "rain" },
	{ "pyh", "Чайничек Пых", "kitchen", "rare", "swing", "wiggle", "steam", "column" },
	{ "hrustik", "Тостер Хрустик", "kitchen", "rare", "cannon", "bounce", "toast", "burst" },
	{ "kislinka", "Лимончик Кислинка", "kitchen", "rare", "bubble", "peck", "citrus", "spiral" },
	{ "glazur", "Пончик Глазурь", "kitchen", "epic", "spiral", "spin", "candy", "helix" },
	{ "zhguchka", "Перчинка Жгучка", "kitchen", "epic", "rocket", "stomp", "spark", "column" },
	{ "tortozavr", "Тортозавр", "kitchen", "legendary", "storm", "prance", "candy", "carousel" },

	{ "pugovka", "Пуговка", "attic", "common", "roll", "bounce", "button", "fountain" },
	{ "yula", "Юла Вертушка", "attic", "common", "drop", "spin", "spark", "wave" },
	{ "motya", "Катушка Мотя", "attic", "common", "hop", "nod", "yarn", "rain" },
	{ "nosok", "Носок Потеряшка", "attic", "common", "slide", "wave", "patch", "orbit" },
	{ "slonik", "Слоник Заплатка", "attic", "rare", "swing", "stomp", "patch", "fountain" },
	{ "chuh", "Паровозик Чух", "attic", "rare", "cannon", "circle", "steam", "helix" },
	{ "nochka", "Летучая мышка Ночка", "attic", "rare", "fly", "float", "moon", "rain" },
	{ "din", "Шкатулка Динь", "attic", "epic", "grow", "spin", "note", "spiral" },
	{ "igogosha", "Лошадка Качалка", "attic", "epic", "rocket", "prance", "button", "helix" },
	{ "grifon", "Грифон Полночь", "attic", "legendary", "storm", "soar", "moon", "midnight" },

	{ "snezhik", "Снежок Пуф", "iceport", "common", "roll", "bounce", "snow", "burst" },
	{ "pingvi", "Пингвинёнок Топ", "iceport", "common", "slide", "wiggle", "fish", "fountain" },
	{ "seledka", "Селёдка Блёстка", "iceport", "common", "bubble", "circle", "drop", "wave" },
	{ "varezhka", "Варежка Маша", "iceport", "common", "drop", "wave", "yarn", "orbit" },
	{ "vyuzhka", "Песец Вьюжка", "iceport", "rare", "hop", "pounce", "snow", "spiral" },
	{ "belek", "Белёк Плюх", "iceport", "rare", "burrow", "wiggle", "fish", "rain" },
	{ "buek", "Буёк Бульк", "iceport", "rare", "swing", "nod", "ring", "orbit" },
	{ "narval", "Нарвал Дзынь", "iceport", "epic", "beam", "jump", "crystal", "helix" },
	{ "mamont", "Мамонтёнок Мороз", "iceport", "epic", "cannon", "stomp", "snow", "wave" },
	{ "avrora", "Олень Аврора", "iceport", "legendary", "storm", "prance", "crystal", "aurora" },

	{ "ugolek", "Уголёк Искрик", "volcano", "common", "drop", "jump", "ember", "fountain" },
	{ "kokosik", "Кокосик", "volcano", "common", "roll", "wiggle", "shell", "orbit" },
	{ "ananas", "Ананасик", "volcano", "common", "hop", "spin", "citrus", "rain" },
	{ "gekkon", "Геккон Липучка", "volcano", "common", "slide", "peck", "leaf", "wave" },
	{ "tukan", "Тукан Бананыч", "volcano", "rare", "fly", "shimmy", "banana", "burst" },
	{ "fakelok", "Факелок", "volcano", "rare", "grow", "float", "ember", "spiral" },
	{ "lemur", "Лемурчик Полоска", "volcano", "rare", "swing", "circle", "banana", "fountain" },
	{ "magmur", "Кот Магмур", "volcano", "epic", "portal", "stomp", "ember", "helix" },
	{ "topa", "Трицератопс Топа", "volcano", "epic", "cannon", "bounce", "rock", "wave" },
	{ "vulkasha", "Тирекс Вулкаша", "volcano", "legendary", "storm", "roar", "ember", "eruption" },

	{ "chemod", "Чемоданчик Клац", "airport", "common", "drop", "shimmy", "ticket", "burst" },
	{ "podushka", "Подушка Дрёма", "airport", "common", "hop", "nod", "cloud", "orbit" },
	{ "konus", "Конус Стоп", "airport", "common", "slide", "spin", "ring", "fountain" },
	{ "biletik", "Билетик Фью", "airport", "common", "swing", "wave", "ticket", "rain" },
	{ "vertolet", "Вертолётик Вжух", "airport", "rare", "beam", "circle", "plane", "spiral" },
	{ "radarchik", "Радарчик Пик", "airport", "rare", "grow", "nod", "ring", "wave" },
	{ "chaika", "Чайка Хвать", "airport", "rare", "fly", "pounce", "crumb", "fountain" },
	{ "samolet", "Самолётик Ас", "airport", "epic", "rocket", "soar", "plane", "helix" },
	{ "grozik", "Тучка Грозик", "airport", "epic", "portal", "float", "drop", "rain" },
	{ "turbin", "Орёл Турбин", "airport", "legendary", "storm", "soar", "plane", "squadron" },

	{ "gelik", "Шарик Гелик", "lunapark", "common", "beam", "float", "star", "rain" },
	{ "popkorinka", "Попкоринка", "lunapark", "common", "hop", "jump", "crumb", "column" },
	{ "kraterok", "Кратерок Плюх", "lunapark", "common", "burrow", "bounce", "moon", "orbit" },
	{ "fyusha", "Ракетка Фьюша", "lunapark", "common", "rocket", "spin", "spark", "burst" },
	{ "lunohodik", "Луноходик Тыр", "lunapark", "rare", "roll", "circle", "moon", "wave" },
	{ "mesyac", "Месяц Сонька", "lunapark", "rare", "swing", "float", "moon", "spiral" },
	{ "marsik", "Марсик Зелёнка", "lunapark", "rare", "portal", "shimmy", "neon", "fountain" },
	{ "astrokot", "Кот Космонавт", "lunapark", "epic", "rocket", "float", "star", "helix" },
	{ "saturna", "Панда Сатурна", "lunapark", "epic", "drop", "bounce", "ring", "orbit" },
	{ "galaktion", "Слон Галактион", "lunapark", "legendary", "storm", "prance", "star", "circus" },

	-- Только в магазине
	{ "nloshka", "НЛОшка", "dock", "shop", "beam", "float", "ring", "column" },
	{ "petushok", "Золотой Петушок", "moscow", "shop", "fly", "wave", "coin", "fountain" },
	{ "koroleva", "Королева Мёда", "garden", "shop", "spiral", "wiggle", "honey", "orbit" },
	{ "oblachko", "Китёнок Облачко", "abyss", "shop", "swing", "float", "cloud", "wave" },
	{ "smetankin", "Кот Сметанкин", "village", "shop", "bubble", "pounce", "milk", "burst" },
}

Pets.list = {} :: { Pet }
Pets.byId = {} :: { [string]: Pet }
for _, r in rows do
	local pet = { id = r[1], name = r[2], map = r[3], rarity = r[4], enter = r[5], act = r[6], prop = r[7], pattern = r[8] }
	table.insert(Pets.list, pet)
	Pets.byId[pet.id] = pet
end

local function from(test: (Pet) -> boolean): { string }
	local ids = {}
	for _, pet in Pets.list do
		if pet.rarity ~= "shop" and test(pet) then
			table.insert(ids, pet.id)
		end
	end
	return ids
end
local function ofMap(map: string): { string }
	return from(function(pet)
		return pet.map == map
	end)
end

-- odds: проценты по редкости, в сумме 100. pity: после стольких открытий подряд без легендарного он выпадет точно.
Pets.chests = {
	{ id = "dock", name = "Космокапсула", coins = 200, keys = 1, free = true, odds = { common = 60, rare = 29, epic = 9.5, legendary = 1.5 }, pity = 50, pets = ofMap("dock") },
	{ id = "moscow", name = "Расписной ларец", coins = 250, keys = 1, free = true, odds = { common = 58, rare = 29, epic = 11, legendary = 2 }, pity = 45, pets = ofMap("moscow") },
	{ id = "garden", name = "Цветочный сундук", coins = 300, keys = 1, free = true, odds = { common = 56, rare = 29, epic = 12.5, legendary = 2.5 }, pity = 40, pets = ofMap("garden") },
	{ id = "abyss", name = "Затонувший сундук", coins = 350, keys = 1, free = true, odds = { common = 54, rare = 29, epic = 14, legendary = 3 }, pity = 35, pets = ofMap("abyss") },
	{ id = "village", name = "Бабушкин сундук", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("village") },
	{ id = "kitchen", name = "Банка с печеньем", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("kitchen") },
	{ id = "attic", name = "Сундук с игрушками", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("attic") },
	{ id = "iceport", name = "Морской рундук", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("iceport") },
	{ id = "volcano", name = "Сундук вулкана", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("volcano") },
	{ id = "airport", name = "Чемодан путешественника", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("airport") },
	{ id = "lunapark", name = "Сундук фокусника", coins = 400, keys = 1, free = true, odds = { common = 52, rare = 29, epic = 15.5, legendary = 3.5 }, pity = 30, pets = ofMap("lunapark") },
	-- Золотой: только эпические и легендарные со всех карт
	{ id = "gold", name = "Золотой сундук", coins = nil, keys = 5, free = false, odds = { epic = 85, legendary = 15 }, pity = 10, pets = from(function(pet)
		return pet.rarity == "epic" or pet.rarity == "legendary"
	end) },
} :: { Chest }
Pets.chestById = {} :: { [string]: Chest }
for _, chest in Pets.chests do
	Pets.chestById[chest.id] = chest
end

-- Шанс одного питомца в процентах: шанс редкости поровну между её питомцами.
-- sure: сработала гарантия, теперь выпадает только легендарный.
function Pets.chance(chest: Chest, id: string, sure: boolean?): number
	local rarity, count = Pets.byId[id].rarity, 0
	for _, other in chest.pets do
		if Pets.byId[other].rarity == rarity then
			count += 1
		end
	end
	local odds = if sure then (if rarity == "legendary" then 100 else 0) else chest.odds[rarity] or 0
	return odds / count
end

function Pets.bonus(id: string, level: number): number
	local base = Pets.BONUS[Pets.byId[id].rarity]
	return if base == 0 then 0 else base + (level - 1) * Pets.BONUS_LEVEL
end

return Pets
