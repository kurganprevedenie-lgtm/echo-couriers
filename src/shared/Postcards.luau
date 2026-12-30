-- Спрятанные открытки: по три на карте, в стороне от путей. Все вместе рассказывают историю первого курьера и его эха.
-- Без Roblox API, тест tests/postcards.luau. Находку записывает сервер (Pets.server.luau), вид в src/client/PostcardView.luau.
-- Места подобраны программой night-tools/hide.luau: у стены, доехать можно, случайно мимо почти не проедешь.
local Postcards = { COINS = 30, SPINS = 1, RADIUS = 4 } -- монеты за открытку, спин за все три на карте

Postcards.places = {
	dock = { { 40, -96 }, { -72, -96 }, { -72, 96 } },
	moscow = { { 54, -6 }, { -96, 76 }, { -96, -56 } },
	garden = { { 18, -94 }, { 40, 58 }, { -62, 70 } },
	abyss = { { -28, 96 }, { -82, -96 }, { 56, -96 } },
	village = { { 96, 96 }, { -96, -96 }, { 96, -96 } },
	kitchen = { { -28, 96 }, { -82, -96 }, { 56, -96 } },
	attic = { { -96, 96 }, { -54, -10 }, { 54, -10 } },
	iceport = { { -128, -14 }, { -104, 128 }, { -56, -128 } },
	volcano = { { -147, 147 }, { -147, -23 }, { 13, 147 } },
	airport = { { 0, -188 }, { -188, -118 }, { -188, 78 } },
	lunapark = { { -198, 198 }, { -2, 140 }, { -198, -172 } },
} :: { [string]: { { number } } }

Postcards.story = {
	dock = { "Первый курьер так спешил, что забыл на дороге своё эхо.", "Эхо подождало его и поехало следом. Так всё и началось.", "С тех пор на «Доке 7» никто не возит посылки в одиночку." },
	moscow = { "В Москве эхо впервые увидело снег и слепило себе нос.", "Оно училось кричать «поберегись!», но вышло только «бип».", "Дворник каждое утро здоровается с эхом. Вдруг ответит?" },
	garden = { "В Саду эхо полюбило круги: по ним можно ехать вечно.", "Улитка один раз обогнала эхо и рассказывает об этом всем.", "Кто посадил изгородь кольцами? Эхо, пока искало выход." },
	abyss = { "Под водой эхо звучит громче, поэтому рыбы шепчут.", "Старый корабль вёз почту. Эхо развезло её всю за неделю.", "Кит поёт, эхо подпевает. Получается почти дуэт." },
	village = { "В деревне эхо научилось кукарекать. Петух был против.", "Тут эху впервые дали пирожок. Он проехал насквозь.", "Куры больше не боятся эха. Они боятся тебя." },
	kitchen = { "Ночью на кухне эхо ищет крошки, чтобы вспомнить вкус.", "Тортозавр съел целый торт и сказал, что это было эхо.", "Чайник свистит, когда видит эхо. Или когда закипел." },
	attic = { "На чердаке лежит самый первый руль первого курьера.", "Игрушки знают, куда он уехал, но молчат до полуночи.", "В сундуке записка: «Я вернусь. Пусть эхо меня дождётся»." },
	iceport = { "Ледокол видел курьера: тот плыл на льдине и махал.", "Следы на льду вели туда, где тепло и пахнет дымом.", "Эхо скользило, падало и всё равно ехало следом." },
	volcano = { "На острове курьер сушил варежки над самым вулканом.", "Он написал на песке: «Лечу к птицам. Догоняйте!»", "Эхо прочитало это трижды и впервые в жизни поспешило." },
	airport = { "Билет курьера нашли в гнезде: «Луна, место у окна».", "Аист говорит, что курьер помогал всем нести чемоданы.", "Эхо купило билет на тот же рейс, на соседнее место." },
	lunapark = { "На Луне эхо увидело знакомую спину. И знакомую шапку.", "Курьер обернулся и сказал: «Как долго! Я скучал».", "Теперь они вместе катаются на колесе и ждут твою посылку." },
} :: { [string]: { string } }

local function key(map: string, index: number): string
	return map .. index
end

function Postcards.has(cards: { [string]: boolean }?, map: string, index: number): boolean
	return cards ~= nil and cards[key(map, index)] == true
end

function Postcards.count(cards: { [string]: boolean }?, map: string): number
	local n = 0
	for i = 1, 3 do
		n += if Postcards.has(cards, map, i) then 1 else 0
	end
	return n
end

-- Нашёл открытку. nil: такой нет или она уже найдена.
function Postcards.find(cards: { [string]: boolean }, map: any, index: any): { map: string, index: number, count: number, coins: number, spins: number }?
	if type(map) ~= "string" or not Postcards.places[map] or (index ~= 1 and index ~= 2 and index ~= 3) or Postcards.has(cards, map, index) then
		return nil
	end
	cards[key(map, index)] = true
	local count = Postcards.count(cards, map)
	return { map = map, index = index, count = count, coins = Postcards.COINS, spins = if count == 3 then Postcards.SPINS else 0 }
end

function Postcards.repair(saved: any): { [string]: boolean }
	local fresh = {}
	if type(saved) == "table" then
		for map in Postcards.places do
			for i = 1, 3 do
				if saved[key(map, i)] == true then
					fresh[key(map, i)] = true
				end
			end
		end
	end
	return fresh
end

return Postcards
