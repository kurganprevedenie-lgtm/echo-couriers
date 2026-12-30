-- Правила питомцев: что лежит в сохранении игрока, как открывается сундук, за что дают монеты и спины.
-- Без Roblox API: решает только сервер (Pets.server.luau), тест tests/pets.luau проверяет без Studio.
local Pets = require("./Pets")
local Postcards = require("./Postcards")
local Friends = require("./Friends")
local Shop = require("./Shop")
local Quests = require("./Quests")
local Season = require("./Season")
local Skins = require("./Skins")
local Stars = require("./Stars")
local Twist = require("./Twist")
local Score = require("./Score")

export type Profile = {
	version: number, coins: number, free: number, keys: number,
	pets: { [string]: number }, -- id питомца -> уровень
	worn: { string }, trails: { [string]: boolean }, trail: string,
	pity: { [string]: number }, opened: number,
	day: number, streak: number, today: number, -- today: сколько монет заработано за день
	codes: { [string]: boolean }, bought: { [string]: boolean }, receipts: { string },
	trips: number, -- сколько посылок доставлено за всё время
	maps: { [string]: Stars.Best }, -- звёзды и рекорды
	quests: Quests.Progress, -- задания дня
	skins: { [string]: boolean }, skin: string, -- машины
	signs: { [string]: boolean }, -- знаки у имени из сезонов
	season: Season.Progress,
	friends: { [string]: number }, -- кому сколько посылок привёз
	funnel: number, -- до какой ступени статистики дошёл
	calm: boolean, -- без тряски камеры и вспышек
	lang: string, -- язык надписей: ru или en. Пусто: игрок не выбирал
	twist: Twist.Progress, -- «Смена дня»
	cards: { [string]: boolean }, -- найденные открытки
	stats: Score.Stats, -- личная статистика
}

local PetRules = {
	COINS_TRIP = 20, -- за доставку
	COINS_SHIFT = 100, -- за всю смену
	TRICKS_TRIP = 30, -- больше этого за трюки в одной поездке не дают
	COINS_DAY = 4000, -- больше этого в день не дают: так накрутка не имеет смысла
	TRIP_TIME = 1, -- доставки чаще не засчитываем, секунды. Точнее по длине поездки: Stars.gap
	FREE_DAY = 3,
	FREE_DAY_VIP = 5,
	FREE_WEEK = 5, -- добавка за семь дней подряд
	FREE_TIME = 20 * 60, -- ещё один бесплатный спин за столько секунд в игре
	FREE_MAX = 10,
}

function PetRules.new(): Profile
	return { version = 1, coins = 200, free = 0, keys = 0, pets = {}, worn = {}, trails = {}, trail = "", pity = {}, opened = 0,
		day = 0, streak = 0, today = 0, codes = {}, bought = {}, receipts = {}, trips = 0, maps = {}, quests = Quests.new(), skins = {}, skin = "", signs = {}, season = Season.new(), friends = {}, funnel = 0, calm = false, lang = "", twist = Twist.new(), cards = {}, stats = Score.new() }
end

-- Старое сохранение без новых полей не ломается.
function PetRules.repair(saved: any): Profile
	local fresh = PetRules.new() :: any
	if type(saved) == "table" then
		for key, value in fresh do
			if type(saved[key]) == type(value) then
				fresh[key] = saved[key]
			end
		end
	end
	-- Испорченные числа и питомцы, которых в игре больше нет, не должны ломать вход и выдачу монет.
	for _, key in { "coins", "free", "keys", "trips", "opened", "today" } do
		local n = fresh[key]
		fresh[key] = if n == n and n >= 0 and n < 1e12 then math.floor(n) else 0
	end
	local worn = {}
	for _, id in fresh.worn do
		if type(id) == "string" and Pets.byId[id] and fresh.pets[id] then
			table.insert(worn, id)
		end
	end
	fresh.worn = worn
	fresh.lang = if fresh.lang == "ru" or fresh.lang == "en" then fresh.lang else ""
	fresh.maps = Stars.repair(fresh.maps)
	fresh.quests = Quests.repair(fresh.quests)
	fresh.twist = Twist.repair(fresh.twist)
	fresh.cards = Postcards.repair(fresh.cards)
	fresh.season = Season.repair(fresh.season)
	fresh.stats = Score.repair(fresh.stats)
	fresh.friends = Friends.repair(fresh.friends, fresh.maps)
	return fresh
end

-- Новый день: бесплатные спины. day: номер дня. Возвращает, сколько дали.
function PetRules.daily(p: Profile, day: number, vip: boolean): number
	if day <= p.day then
		return 0
	end
	p.streak = if day == p.day + 1 then p.streak + 1 else 1
	p.day, p.today = day, 0
	local gift = (if vip then PetRules.FREE_DAY_VIP else PetRules.FREE_DAY) + (if p.streak % 7 == 0 then PetRules.FREE_WEEK else 0)
	local before = p.free
	p.free = math.min(p.free + gift, math.max(PetRules.FREE_MAX, before))
	return p.free - before
end

function PetRules.addFree(p: Profile, amount: number)
	p.free = math.min(p.free + amount, math.max(PetRules.FREE_MAX, p.free))
end

-- Монеты за езду с учётом питомцев и VIP, не больше дневного предела.
function PetRules.earn(p: Profile, base: number, vip: boolean): number
	local percent = 100
	for _, id in p.worn do
		percent += Pets.bonus(id, p.pets[id] or 1)
	end
	local amount = math.floor(base * percent / 100) * (if vip then 2 else 1)
	amount = math.clamp(amount, 0, math.max(PetRules.COINS_DAY - p.today, 0))
	p.coins += amount
	p.today += amount
	return amount
end

-- Монеты за трюки. Их считает игра игрока, поэтому верим только в меру: чем больше эхо на дороге, тем выше потолок.
function PetRules.trickCoins(route: number, points: any): number
	if type(points) ~= "number" or points ~= points or math.abs(points) == math.huge then
		return 0
	end
	return math.clamp(math.floor(points), 0, math.min((route - 1) * 8, PetRules.TRICKS_TRIP))
end

-- Событие для заданий дня: сразу выдаёт награду. list: { { event, amount, map? } }. Возвращает, что показать игроку, или nil.
function PetRules.quest(p: Profile, list: { any }): any
	local texts, coins, spins = {}, 0, 0
	for _, entry in list do
		local done, got, all = Quests.event(p.quests, entry[1], entry[2], entry[3])
		for _, text in done do
			table.insert(texts, text)
		end
		coins += got
		if all then
			spins += Quests.SPINS
		end
	end
	if #texts == 0 then
		return nil
	end
	p.coins += coins -- сверх дневного предела: заданий всего три
	PetRules.addFree(p, spins)
	return { texts = texts, coins = coins, spins = spins }
end

-- «Смена дня» пройдена: награда за первый раз сверх дневного предела. Возвращает итог для экрана.
function PetRules.twist(p: Profile, day: number, time: number, limit: number): any
	local result = Twist.finish(p.twist, day, time, limit)
	p.coins += result.coins
	p.keys += result.keys
	PetRules.addFree(p, result.spins)
	return result
end

-- Какой питомец выпал. random: число от 0 до 1. sure: легендарный гарантирован.
function PetRules.roll(chest: Pets.Chest, random: number, sure: boolean): string
	local list, total = {}, 0
	for _, id in chest.pets do
		local chance = Pets.chance(chest, id, sure)
		if chance > 0 then
			total += chance
			table.insert(list, { id = id, upTo = total })
		end
	end
	for _, entry in list do
		if random * total < entry.upTo then
			return entry.id
		end
	end
	return list[#list].id
end

function PetRules.givePet(p: Profile, id: string): (boolean, number)
	local isNew = p.pets[id] == nil
	p.pets[id] = math.min((p.pets[id] or 0) + 1, Pets.MAX_LEVEL)
	if #p.worn == 0 then
		p.worn = { id }
	end
	return isNew, p.pets[id]
end

-- Открыть сундук. pay: free, coins или keys. paidAllowed: разрешены ли игроку платные сундуки.
-- Возвращает итог или nil и причину. Сначала проверка, потом списание: при отказе ничего не пропадает.
function PetRules.open(p: Profile, chestId: string, pay: string, random: number, paidAllowed: boolean): (any, string?)
	local chest = Pets.chestById[chestId]
	if not chest then
		return nil, "Нет такого сундука"
	elseif pay == "free" then
		if not chest.free then
			return nil, "Этот сундук открывают ключами"
		elseif p.free < 1 then
			return nil, "Бесплатные спины кончились"
		end
		p.free -= 1
	elseif pay == "coins" then
		if not chest.coins then
			return nil, "Этот сундук открывают ключами"
		elseif p.coins < chest.coins then
			return nil, "Не хватает монет"
		end
		p.coins -= chest.coins
	elseif pay == "keys" then
		if not paidAllowed then
			return nil, "В твоей стране платные сундуки закрыты"
		elseif p.keys < chest.keys then
			return nil, "Не хватает ключей"
		end
		p.keys -= chest.keys
	else
		return nil, "Непонятная оплата"
	end
	local missed = p.pity[chestId] or 0
	local id = PetRules.roll(chest, random, PetRules.sure(p, chest))
	p.pity[chestId] = if Pets.byId[id].rarity == "legendary" then 0 else missed + 1
	p.opened += 1
	local isNew, level = PetRules.givePet(p, id)
	return { pet = id, new = isNew, level = level }, nil
end

-- Следующее открытие точно даст легендарного?
function PetRules.sure(p: { pity: { [string]: number } }, chest: Pets.Chest): boolean
	return (p.pity[chest.id] or 0) + 1 >= chest.pity
end

-- Надеть или снять питомца. slots: сколько питомцев можно взять с собой.
function PetRules.wear(p: Profile, id: string, slots: number): boolean
	if not p.pets[id] then
		return false
	end
	local at = table.find(p.worn, id)
	if at then
		table.remove(p.worn, at)
	else
		while #p.worn >= slots do
			table.remove(p.worn, 1)
		end
		table.insert(p.worn, id)
	end
	return true
end

-- Опыт сезонного пути. Возвращает только что выданные ступени.
function PetRules.season(p: Profile, xp: number): { { step: number, gold: boolean } }
	p.season.xp += xp
	return Season.collect(p, function(spins)
		PetRules.addFree(p, spins)
	end)
end

-- Машина: надеть, снять, купить за монеты или открыть за звёзды. Возвращает причину отказа.
function PetRules.useSkin(p: Profile, id: string): string?
	return Skins.press(p, id, Stars.total(p.maps))
end

function PetRules.useTrail(p: Profile, id: string): boolean
	if id ~= "" and not p.trails[id] then
		return false
	end
	p.trail = if p.trail == id then "" else id
	return true
end

-- Выдать купленное. Одна и та же покупка второй раз ничего не даёт.
function PetRules.grant(p: Profile, item: Shop.Item, receipt: string)
	if table.find(p.receipts, receipt) then
		return
	end
	table.insert(p.receipts, receipt)
	while #p.receipts > 60 do
		table.remove(p.receipts, 1)
	end
	p.bought[item.key] = true
	p.keys += item.keys or 0
	for _, id in item.trails or {} do
		p.trails[id] = true
		p.trail = id
	end
	for _, id in item.skins or {} do
		p.skins[id] = true
		p.skin = id
	end
	if item.season == Season.ID then
		p.season.gold = true
		PetRules.season(p, 0) -- сразу отдаём пройденные ступени
	end
	for _, id in item.pets or {} do
		-- Набор не повышает уровень тем, кого уже купили отдельно.
		if not p.pets[id] then
			PetRules.givePet(p, id)
		end
	end
end

return PetRules
