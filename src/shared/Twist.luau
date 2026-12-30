-- «Смена дня»: каждый день одна карта с забавным правилом, у всех игроков одинаковая, со своим рекордом на этот день.
-- Без Roblox API: правило применяет езда (Driving, Main), награду решает сервер (Pets.server.luau). Тест tests/twist.luau.
local Recording = require("./Recording")

export type Rule = { id: string, name: string, hint: string }
export type Progress = { day: number, time: number, days: number } -- time: лучшее за этот день, 0: ещё не пройдена. days: сколько смен дня пройдено всего

local Twist = {
	COINS = 100, -- за первую пройденную смену дня
	SPINS = 1,
	KEY_EVERY = 7, -- за каждую седьмую смену дня ключ. Дни не обязаны идти подряд: пропуск ничего не отнимает
	TURBO = 1.25,
	HOP = { period = 2.4, height = 5, clear = 2 }, -- clear: на такой разнице высот машина и эхо не задевают друг друга
}

Twist.rules = {
	{ id = "hops", name = "Попрыгунчики", hint = "Все прыгают по очереди. Проскочи под эхом!" },
	{ id = "ice", name = "Каток", hint = "Сегодня скользко везде. Поворачивай заранее!" },
	{ id = "back", name = "Задом наперёд", hint = "Эхо едут от финиша к старту!" },
	{ id = "turbo", name = "Турбо", hint = "Сегодня все едут быстрее!" },
} :: { Rule }

-- Карта та же, что в задании дня: одна смена двигает сразу два дела.
function Twist.pick(day: number, ids: { string }): (string, Rule)
	local map = ids[day % #ids + 1]
	local rule = Twist.rules[day % #Twist.rules + 1]
	if rule.id == "ice" and map == "iceport" then -- там скользко и так
		rule = Twist.rules[1]
	end
	return map, rule
end

function Twist.speed(rule: string?): number
	return if rule == "turbo" then Twist.TURBO else 1
end

-- Высота прыжка: игрок и эхо прыгают по очереди.
function Twist.height(rule: string?, clock: number, echo: boolean): number
	if rule ~= "hops" then
		return 0
	end
	local hop = Twist.HOP
	local half = hop.period / 2
	local k = ((clock + (if echo then half else 0)) % hop.period) / half
	return if k < 1 then math.max(4 * k * (1 - k), 0) * hop.height else 0
end

-- Разошлись ли по высоте: тогда удара нет.
function Twist.apart(rule: string?, clock: number): boolean
	return rule == "hops" and math.abs(Twist.height(rule, clock, false) - Twist.height(rule, clock, true)) > Twist.HOP.clear
end

-- Где эхо в эту секунду. Задом наперёд: та же запись с конца, потом эхо стоит у своего старта.
function Twist.sample(rule: string?, frames: { Recording.Frame }, clock: number): (number, number, number)
	if rule == "back" then
		return Recording.sample(frames, frames[#frames].t - clock)
	end
	return Recording.sample(frames, clock)
end

function Twist.new(): Progress
	return { day = 0, time = 0, days = 0 }
end

-- Новый день: прошлый рекорд уходит, счёт пройденных смен остаётся.
function Twist.roll(p: Progress, day: number)
	if day > p.day then
		p.day, p.time = day, 0
	end
end

-- Смена дня пройдена. limit: дольше этого едут только с продолжением раунда, такое время в рекорд не идёт.
function Twist.finish(p: Progress, day: number, time: number, limit: number): { first: boolean, record: boolean, before: number, coins: number, spins: number, keys: number, days: number }
	Twist.roll(p, day)
	time = math.floor(time * 10 + 0.5) / 10
	local before = p.time
	local first = before == 0
	local record = time <= limit and (first or time < before)
	if first or record then
		p.time = time
	end
	if first then
		p.days += 1
	end
	return {
		first = first, record = record, before = before, days = p.days,
		coins = if first then Twist.COINS else 0, spins = if first then Twist.SPINS else 0,
		keys = if first and p.days % Twist.KEY_EVERY == 0 then 1 else 0,
	}
end

function Twist.repair(saved: any): Progress
	local fresh = Twist.new() :: any
	if type(saved) == "table" then
		for key in Twist.new() :: any do
			local n = saved[key]
			fresh[key] = if type(n) == "number" and n == n and n >= 0 and n < 1e6 then n else 0
		end
	end
	return fresh
end

return Twist
