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
}
export type State = {
	phase: string, -- idle | gather | countdown | running
	round: number,
	queue: { { id: number, name: string } },
	racers: { Racer },
	results: { Racer },
	startAt: number, -- когда кончится сбор или отсчёт, а потом начало гонки
	endsAt: number,
}

local Rules = {}

function Rules.new(): State
	return { phase = "idle", round = 0, queue = {}, racers = {}, results = {}, startAt = 0, endsAt = 0 }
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

function Rules.join(state: State, id: number, name: string)
	local i = find(state.racers, id)
	if find(state.queue, id) or (i and racing(state.racers[i])) then
		return
	end
	table.insert(state.queue, { id = id, name = name })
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

-- Быстрее этого поездку не проехать: по прямой на полной скорости, с запасом на задержку сети.
function Rules.minTime(index: number): number
	local r = Level.routes[index]
	local distance = math.sqrt((r.gx - r.sx) ^ 2 + (r.gz - r.sz) ^ 2) - Config.GoalRadius
	return distance / Config.Speed * 0.8
end

function Rules.deliver(state: State, id: number, index: number, now: number): boolean
	local i = find(state.racers, id)
	local racer = i and state.racers[i]
	if state.phase ~= "running" or not racer or not racing(racer) then
		return false
	elseif index ~= racer.done + 1 or index > #Level.routes or now - racer.lastAt < Rules.minTime(index) then
		return false
	end
	racer.done = index
	racer.lastAt = now
	if index == #Level.routes then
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
	state.racers = {}
	state.phase = "idle"
	return true
end

return Rules
