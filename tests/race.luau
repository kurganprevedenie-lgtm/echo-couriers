-- Правила гонки. Запускается вместе с tests/logic.luau.
local Config = require("../src/shared/Config")
local Level = require("../src/shared/Level")
local Rules = require("../src/shared/RaceRules")

-- Один игрок гонку не начинает, двое начинают сразу, если больше никого нет.
local r = Rules.new()
Rules.join(r, 1, "А")
Rules.join(r, 1, "А")
assert(#r.queue == 1, "дважды в очередь нельзя")
assert(not Rules.tick(r, 0, 1) and r.phase == "idle")
Rules.join(r, 2, "Б")
Rules.tick(r, 0, 2)
Rules.tick(r, 0, 2)
assert(r.phase == "countdown" and #r.racers == 2 and #r.queue == 0)
assert(not Rules.deliver(r, 1, 1, 1), "до старта доставлять нельзя")
Rules.tick(r, Config.RaceCountdown, 2)
assert(r.phase == "running")

-- Доставки только по порядку и не быстрее возможного.
local now = r.startAt
assert(not Rules.deliver(r, 1, 1, now), "слишком быстро")
now += 30
assert(not Rules.deliver(r, 1, 2, now), "нельзя перепрыгнуть поездку")
assert(not Rules.deliver(r, 3, 1, now), "чужой не в гонке")
assert(Rules.deliver(r, 1, 1, now))
assert(not Rules.deliver(r, 1, 1, now + 30), "нельзя сдать дважды")
assert(Rules.standings(r.racers)[1].id == 1)

-- Б проходит всё первым и побеждает. А добирает время и остаётся вторым.
for i = 1, #Level.routes do
	now += Rules.minTime(i, r.map) + 0.1
	assert(Rules.deliver(r, 2, i, now), "честная доставка должна засчитаться")
end
assert(Rules.standings(r.racers)[1].id == 2)
assert(not Rules.tick(r, now + Config.RaceLast - 1, 2), "остальным дают доехать")
Rules.tick(r, now + Config.RaceLast, 2)
assert(r.phase == "idle" and r.results[1].id == 2 and r.results[2].done == 1)

-- Третий не нажал «Гонка»: ждём его RaceGather секунд, потом едем без него.
r = Rules.new()
Rules.join(r, 1, "А")
Rules.join(r, 2, "Б")
Rules.tick(r, 0, 3)
assert(not Rules.tick(r, Config.RaceGather - 1, 3) and r.phase == "gather")
Rules.leave(r, 2)
Rules.tick(r, 1, 3)
assert(r.phase == "idle", "соперник передумал, ждём нового")
Rules.join(r, 2, "Б")
Rules.tick(r, 2, 3)
Rules.tick(r, 2 + Config.RaceGather, 3)
assert(r.phase == "countdown")
Rules.tick(r, r.startAt, 3)

-- Все выбыли: гонка заканчивается сразу, выбывший может встать в очередь на следующую.
Rules.join(r, 1, "А")
assert(#r.queue == 0, "кто едет, в очередь не встаёт")
Rules.leave(r, 1)
Rules.join(r, 1, "А")
assert(#r.queue == 1)
assert(not Rules.tick(r, r.startAt + 1, 3))
Rules.leave(r, 2)
Rules.tick(r, r.startAt + 1, 3)
assert(r.phase == "idle" and #r.results == 2)

-- Лишние ждут следующей гонки.
r = Rules.new()
for id = 1, Config.RaceMax + 1 do
	Rules.join(r, id, "И")
end
Rules.tick(r, 0, Config.RaceMax + 1)
Rules.tick(r, 0, Config.RaceMax + 1)
assert(#r.racers == Config.RaceMax and #r.queue == 1)

-- Быстрая гонка для проверок ниже: собрать игроков и дать старт.
local function start(state, count, at)
	for id = 1, count do
		Rules.join(state, id, "И" .. id)
	end
	Rules.tick(state, at, count)
	Rules.tick(state, at, count)
	Rules.tick(state, state.startAt, count)
	assert(state.phase == "running" and #state.racers == count)
end
local function finish(state, id, at)
	for i = 1, #Level.routes do
		at += Rules.minTime(i, r.map) + 0.1
		assert(Rules.deliver(state, id, i, at))
	end
	return at
end

-- Выход посреди заезда: его посылки остаются в таблице, остальные едут дальше.
r = Rules.new()
start(r, 3, 0)
assert(Rules.deliver(r, 3, 1, r.startAt + 20))
Rules.leave(r, 3)
assert(not Rules.deliver(r, 3, 2, r.startAt + 60), "вышедший доставлять не может")
assert(not Rules.tick(r, r.startAt + 61, 2) and r.phase == "running")
local done = finish(r, 1, r.startAt + 61)
assert(not Rules.tick(r, done, 2), "второй ещё едет")
Rules.leave(r, 1)
assert(r.racers[1].time and not r.racers[1].out, "финишировавший не теряет место, если вышел")
finish(r, 2, r.startAt + 62)
Rules.tick(r, done + 2, 2)
assert(r.phase == "idle" and r.results[1].id == 1 and r.results[2].id == 2 and r.results[3].out)

-- Реванш: всё с нуля, старые доставки и время не переходят.
local round = r.round
start(r, 2, done + 10)
assert(r.round == round + 1)
for _, racer in r.racers do
	assert(racer.done == 0 and racer.time == nil and not racer.out)
end

-- Ничья: места у всех одинаковые, порядок не прыгает.
r = Rules.new()
start(r, 2, 0)
for _, id in { 2, 1 } do
	assert(Rules.deliver(r, id, 1, r.startAt + 20))
end
assert(Rules.standings(r.racers)[1].id == 1 and Rules.standings(r.racers)[2].id == 2)
r = Rules.new()
start(r, 2, 0)
finish(r, 2, r.startAt)
finish(r, 1, r.startAt)
assert(r.racers[1].time == r.racers[2].time)
assert(Rules.standings(r.racers)[1].id == 1, "при равном времени порядок тоже постоянный")

-- Никто не доехал: гонка всё равно заканчивается по времени.
r = Rules.new()
start(r, 2, 0)
assert(not Rules.tick(r, r.startAt + Config.RaceLimit - 1, 2))
Rules.tick(r, r.startAt + Config.RaceLimit, 2)
assert(r.phase == "idle" and #r.results == 2)

-- Все ушли во время отсчёта: гонка не зависает.
r = Rules.new()
Rules.join(r, 1, "А")
Rules.join(r, 2, "Б")
Rules.tick(r, 0, 2)
Rules.tick(r, 0, 2)
Rules.leave(r, 1)
Rules.leave(r, 2)
Rules.tick(r, r.startAt, 0)
Rules.tick(r, r.startAt, 0)
assert(r.phase == "idle")

-- Карту выбирают голосами. Чужое название карты голосом не считается.
local function vote(maps)
	local s = Rules.new()
	for id, map in maps do Rules.join(s, id, "И", if map == "-" then nil else map) end
	return Rules.pickMap(s), s
end
assert(vote({ "garden", "moscow", "moscow" }) == "moscow" and vote({ "abyss", "garden" }) == "abyss" and vote({ "-", "village" }) == "village")
assert(vote({ "луна", "-" }) == Level.ids[1])
local _, s = vote({ "-", "-" })
s.round = 3
assert(Rules.pickMap(s) == Level.ids[4], "без голосов карты идут по кругу")
-- На каждой карте гонку можно честно проехать, награда по местам.
for _, map in Level.ids do
	local g = Rules.new()
	for id = 1, 3 do Rules.join(g, id, "И" .. id, map) end
	Rules.tick(g, 0, 3) Rules.tick(g, 0, 3) Rules.tick(g, g.startAt, 3)
	assert(g.map == map and g.phase == "running")
	local at = g.startAt
	for i = 1, #Level.routesOf(map) do
		assert(not Rules.deliver(g, 1, i, at + Rules.minTime(i, map) * 0.9), "слишком быстро")
		at += Rules.minTime(i, map) + 0.1
		assert(Rules.deliver(g, 1, i, at))
	end
	assert(Rules.deliver(g, 2, 1, at))
	Rules.leave(g, 3)
	Rules.tick(g, at + Config.RaceLast, 3)
	assert(g.results[1].coins == Rules.COINS[1] and g.results[2].coins == Rules.COINS_PART and g.results[3].coins == 0)
end

return "OK: правила гонки"
