-- Правила гонки: очередь, старт, места и финиш. Без Roblox API, поэтому тестируется отдельно.
-- Хозяин этих данных сервер. Время now везде в секундах.
local Config = require("./Config")
local Level = require("./Level")

export type Racer = {
	id: number,
	name: string,
	done: number, -- сколько посылок доставлено
	lastAt: number, -- когда была последняя доставка (или старт)
	time: number?, -- время финиша от старта
	out: boolean, -- села батарея или вышел из гонки
	coins: number?, -- награда, появляется в итогах
}
export type State = {
	phase: string, -- idle | gather | countdown | running
	round: number,
	map: string, -- на какой карте гонка
	queue: { { id: number, name: string, map: string? } }, -- map: где игрок нажал «Гонка», это его голос
	racers: { Racer },
	results: { Racer },
	startAt: number, -- когда кончится сбор или отсчёт, а потом начало гонки
	endsAt: number,
}

local Rules = {
	COINS = { 100, 70, 50, 40 }, -- за место тем, кто доехал
	COINS_PART = 3, -- не доехал: столько за каждую довезённую посылку
}

function Rules.new(): State
	return { phase = "idle", round = 0, map = Level.ids[1], queue = {}, racers = {}, results = {}, startAt = 0, endsAt = 0 }
end

local function find(list: { any }, id: number): number?
	for i, item in list do
		if item.id == id then
			return i
		end
	end
	return nil
end

local function racing(racer: Racer): boolean
	return racer.time == nil and not racer.out
end

function Rules.join(state: State, id: number, name: string, map: any?)
	local i = find(state.racers, id)
	if find(state.queue, id) or (i and racing(state.racers[i])) then
		return
	end
	table.insert(state.queue, { id = id, name = name, map = if type(map) == "string" and table.find(Level.ids, map) then map else nil })
end

-- Карта гонки: за какую больше голосов, при равенстве за ту, что выбрали раньше. Никто не выбирал: карты по кругу.
function Rules.pickMap(state: State): string
	local votes, best = {}, nil
	for i = 1, math.min(#state.queue, Config.RaceMax) do
		local map = state.queue[i].map
		if map then
			votes[map] = (votes[map] or 0) + 1
		end
	end
	for i = 1, math.min(#state.queue, Config.RaceMax) do
		local map = state.queue[i].map
		if map and (not best or votes[map] > votes[best]) then
			best = map
		end
	end
	return best or Level.ids[state.round % #Level.ids + 1]
end

-- Монеты по итогам. Кто бросил на старте, не получает ничего, поэтому гонять вторым аккаунтом бесполезно.
function Rules.coins(place: number, racer: Racer): number
	if racer.time then
		return Rules.COINS[math.min(place, #Rules.COINS)]
	end
	return racer.done * Rules.COINS_PART
end

-- Игрок передумал, сдался, остался без заряда или вышел из игры.
function Rules.leave(state: State, id: number)
	local q = find(state.queue, id)
	if q then
		table.remove(state.queue, q)
	end
	local i = find(state.racers, id)
	if i and racing(state.racers[i]) then
		state.racers[i].out = true
	end
end

-- Быстрее этого поездку не проехать: по прямой на полной скорости. Запас на быстрых персонажей, рывок и задержку сети.
function Rules.minTime(index: number, map: string): number
	local r = Level.routesOf(map)[index]
	local distance = math.sqrt((r.gx - r.sx) ^ 2 + (r.gz - r.sz) ^ 2) - Config.GoalRadius
	return distance / Config.Speed * 0.7
end

function Rules.deliver(state: State, id: number, index: number, now: number): boolean
	local i = find(state.racers, id)
	local racer = i and state.racers[i]
	if state.phase ~= "running" or not racer or not racing(racer) then
		return false
	elseif index ~= racer.done + 1 or index > #Level.routesOf(state.map) or now - racer.lastAt < Rules.minTime(index, state.map) then
		return false
	end
	racer.done = index
	racer.lastAt = now
	if index == #Level.routesOf(state.map) then
		racer.time = now - state.startAt
		-- Победитель есть, остальным даём немного времени доехать.
		state.endsAt = math.min(state.endsAt, now + Config.RaceLast)
	end
	return true
end

-- Сначала доехавшие по времени, потом остальные: у кого больше посылок и кто довёз их раньше.
function Rules.standings(racers: { Racer }): { Racer }
	local list = table.clone(racers)
	table.sort(list, function(a, b)
		if a.time or b.time then
			return (a.time or math.huge) < (b.time or math.huge)
		elseif a.done ~= b.done then
			return a.done > b.done
		elseif a.lastAt ~= b.lastAt then
			return a.lastAt < b.lastAt
		end
		return a.id < b.id
	end)
	return list
end

-- Двигает гонку вперёд. online: сколько игроков на сервере. true, если что-то поменялось.
function Rules.tick(state: State, now: number, online: number): boolean
	if state.phase == "idle" then
		if #state.queue < 2 then
			return false
		end
		state.phase = "gather"
		state.startAt = now + Config.RaceGather
		return true
	elseif state.phase == "gather" then
		if #state.queue < 2 then
			state.phase = "idle"
			return true
		end
		local everyone = #state.queue >= math.min(online, Config.RaceMax)
		if now < state.startAt and not everyone then
			return false
		end
		state.phase = "countdown"
		state.map = Rules.pickMap(state)
		state.startAt = now + Config.RaceCountdown
		state.racers = {}
		for _ = 1, math.min(#state.queue, Config.RaceMax) do
			local who = table.remove(state.queue, 1) :: any
			table.insert(state.racers, { id = who.id, name = who.name, done = 0, lastAt = state.startAt, out = false })
		end
		state.round += 1
		return true
	elseif state.phase == "countdown" then
		if now < state.startAt then
			return false
		end
		state.phase = "running"
		state.endsAt = state.startAt + Config.RaceLimit
		return true
	end
	-- running
	local left = 0
	for _, racer in state.racers do
		if racing(racer) then
			left += 1
		end
	end
	if left > 0 and now < state.endsAt then
		return false
	end
	state.results = Rules.standings(state.racers)
	for place, racer in state.results do
		racer.coins = Rules.coins(place, racer)
	end
	state.racers = {}
	state.phase = "idle"
	return true
end

return Rules
