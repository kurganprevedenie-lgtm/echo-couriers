-- Задания дня: три простых, у всех игроков одинаковые, чтобы можно было обсудить с друзьями.
-- Без Roblox API. Считает сервер (Pets.server.luau), тест tests/quests.luau. Награда приходит сама, забирать не надо.
local Level = require("./Level")

export type Quest = { event: string, goal: number, map: string?, text: string, coins: number }
export type Progress = { day: number, done: { number } }

local Quests = { SPINS = 1 } -- столько спинов за все три

-- Первое лёгкое, второе про карту дня, третье посложнее.
local EASY: { Quest } = {
	{ event = "trip", goal = 5, text = "Довези 5 посылок", coins = 60 },
	{ event = "clean", goal = 2, text = "2 поездки без аварий", coins = 60 },
	{ event = "chest", goal = 1, text = "Открой сундук", coins = 60 },
	{ event = "trip", goal = 7, text = "Довези 7 посылок", coins = 60 },
}
local HARD: { Quest } = {
	{ event = "shift", goal = 1, text = "Пройди смену целиком", coins = 120 },
	{ event = "trick", goal = 4, text = "4 трюка «Впритирку»", coins = 120 },
	{ event = "stars", goal = 2, text = "2 звезды за одну смену", coins = 120 },
}
local MAP_TRIPS = 4

function Quests.new(): Progress
	return { day = 0, done = { 0, 0, 0 } }
end

function Quests.list(day: number): { Quest }
	local map = Level.ids[day % #Level.ids + 1]
	return {
		EASY[day % #EASY + 1],
		{ event = "trip", goal = MAP_TRIPS, map = map, text = `{MAP_TRIPS} посылки: {Level.nameOf(map)}`, coins = 80 },
		HARD[day % #HARD + 1],
	}
end

-- Новый день: новые задания.
function Quests.roll(p: Progress, day: number): boolean
	if day <= p.day then
		return false
	end
	p.day, p.done = day, { 0, 0, 0 }
	return true
end

function Quests.complete(p: Progress): number
	local count = 0
	for i, quest in Quests.list(p.day) do
		count += if p.done[i] >= quest.goal then 1 else 0
	end
	return count
end

-- Что-то случилось. Возвращает выполненные только что задания и монеты за них. all: сейчас выполнено последнее из трёх.
function Quests.event(p: Progress, event: string, amount: number, map: string?): ({ string }, number, boolean)
	local texts, coins = {}, 0
	for i, quest in Quests.list(p.day) do
		if quest.event == event and (not quest.map or quest.map == map) and p.done[i] < quest.goal and amount > 0 then
			-- Звёзды нужны за одну смену, остальное копится за день.
			local now = if event == "stars" then math.max(p.done[i], amount) else p.done[i] + amount
			p.done[i] = math.min(now, quest.goal)
			if p.done[i] == quest.goal then
				table.insert(texts, quest.text)
				coins += quest.coins
			end
		end
	end
	return texts, coins, #texts > 0 and Quests.complete(p) == 3
end

function Quests.repair(saved: any): Progress
	local fresh = Quests.new()
	if type(saved) == "table" and type(saved.day) == "number" and type(saved.done) == "table" then
		fresh.day = saved.day
		for i = 1, 3 do
			local value = saved.done[i]
			fresh.done[i] = if type(value) == "number" and value == value then math.clamp(value, 0, 1000) else 0
		end
	end
	return fresh
end

return Quests
