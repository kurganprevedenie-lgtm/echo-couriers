-- Комиксы (klarik9107): при ударе, рывке и трюке над дорогой выскакивает огромная звезда со словом, как в мультике.
-- Какое слово, какой размер и как двигается. Без Roblox API, тест tests/comics.luau. Рисует src/client/ComicView.client.luau.
export type Kind = { long: number, size: number, color: { number } }
local Comics = {
	STARS = 3, -- столько звёзд сразу
	THINGS = 8, -- столько предметов карты разлетается
	THROW = 1.3, -- секунд они летят
	LINES = 10, -- полосок скорости на рывке
	REST = 1.1, -- секунд: чаще рывок слово не пишет
	SERIES = 5, -- секунд: следующий трюк успел, слово громче
	-- Слова ударов: первое общее, второе своё у карты, дальше по кругу.
	hits = { "БАМ!", "", "БДЫЩ!", "БУМ!" },
	map = { dock = "ДЗЫНЬ!", moscow = "БРЯК!", garden = "ШУРХ!", abyss = "БУЛЬК!", village = "ШМЯК!", kitchen = "ЗВЯК!", attic = "ПУФ!", mine = "КРАК!", aul = "ДЗИНЬ!", iceport = "ХРУСЬ!", volcano = "ПЫЩ!", airport = "ВЖИК!", lunapark = "БОИНГ!" } :: { [string]: string },
	boom = "БАБАХ!",
	dash = "ВЖУХ!",
	tricks = { "ОГО!", "ЛОВКО!", "КРУТО!", "УЛЁТ!", "ЛЕГЕНДА!" },
	kinds = {
		hit = { long = 0.95, size = 11, color = { 255, 92, 72 } },
		boom = { long = 1.5, size = 19, color = { 255, 60, 60 } },
		dash = { long = 0.7, size = 8.5, color = { 64, 190, 255 } },
		trick = { long = 1, size = 9.5, color = { 178, 104, 255 } },
	} :: { [string]: Kind },
}

-- Слово удара. n: который по счёту, most: на каком машина взрывается.
function Comics.hit(map: string, n: number, most: number): (string, string)
	if n >= most then
		return "boom", Comics.boom
	end
	local word = Comics.hits[(n - 1) % #Comics.hits + 1]
	return "hit", if word == "" then Comics.map[map] or Comics.hits[1] else word
end

-- Слово трюка: level растёт, пока трюки идут подряд.
function Comics.trick(level: number): string
	return Comics.tricks[math.clamp(level, 1, #Comics.tricks)]
end

-- Звезда: размер 0..1.25 и наклон в радианах. nil: уже погасла.
function Comics.pose(kind: string, age: number, calm: boolean): (number?, number)
	local long = Comics.kinds[kind].long
	if age < 0 or age > long then
		return nil, 0
	end
	local gone = math.clamp((long - age) / 0.16, 0, 1)
	if calm then
		return math.min(age / 0.25, 1) * gone * 0.75, 0
	end
	local up = math.min(age / 0.1, 1)
	local spring = if age < 0.1 then 0 else math.cos((age - 0.1) * 26) * 0.25 * math.exp(-(age - 0.1) * 9)
	return (up + spring) * gone, -0.1 + math.sin(age * 22) * 0.12 * math.exp(-age * 5)
end

-- Предмет i летит в сторону: вбок, вверх, вбок и размер. big: взрыв, дальше и выше.
function Comics.thing(i: number, age: number, big: boolean): (number?, number, number, number)
	if age < 0 or age > Comics.THROW then
		return nil, 0, 0, 0
	end
	local a = i * 2.4
	local out = (if big then 13 else 8) * (0.8 + (i % 3) * 0.2) * age
	local high = (if big then 19 else 14) + (i % 4) * 2
	local y = 1.5 + high * age - high / Comics.THROW * age * age
	local size = math.min(age / 0.12, 1) * math.clamp((Comics.THROW - age) / 0.25, 0, 1)
	return math.cos(a) * out, y, math.sin(a) * out, size
end

-- Полоска скорости i: сбоку, высота, насколько позади, длина 0..1.
function Comics.line(i: number, clock: number): (number, number, number, number)
	local side = if i % 2 == 0 then 1 else -1
	local t = (clock * 2.6 + i * 0.37) % 1
	return side * (2.4 + (i * 7 % 5) * 0.5), 0.8 + (i * 3 % 4) * 0.7, 1 + t * 9, math.sin(t * math.pi)
end

return Comics
