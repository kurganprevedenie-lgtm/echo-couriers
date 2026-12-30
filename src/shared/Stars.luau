-- Звёзды и рекорды за смену. Без Roblox API: решает сервер (Pets.server.luau), тест tests/stars.luau.
-- 1: довёз все посылки. 2: мало аварий. 3: уложился во время.
local Config = require("./Config")
local Level = require("./Level")

export type Best = { stars: number, time: number, v: number? } -- time 0: рекорда ещё нет, v: для каких маршрутов карты он поставлен
export type Report = { time: number, crashes: number } -- за одну доставку, вместе с повторами
export type Shift = { map: string, stars: number, time: number, crashes: number, record: boolean, before: number, fresh: number, coins: number }

local Stars = {
	CRASHES = 5, -- столько аварий за смену можно на вторую звезду
	-- Секунды на третью звезду: 0.95 от времени робота-водителя из теста. Он не объезжает эхо и ждёт у переездов.
	PAR = { dock = 115, moscow = 101, garden = 99, abyss = 100, village = 114, kitchen = 105, attic = 99, mine = 103, aul = 119, iceport = 137, volcano = 126, airport = 149, lunapark = 141 } :: { [string]: number },
	COINS = 100, -- за каждую новую звезду, один раз
	FASTEST = 2.4, -- быстрее этого (во сколько раз от обычной скорости) не ездит никто: самый шустрый персонаж с турбо и двумя рывками подряд
}

-- Больше этого заряда за смену не собрать. Дольше ехал только тот, кто продолжил раунд: ему одна звезда и без рекорда.
function Stars.limit(map: string): number
	return Level.batteryOf(map) + #Level.routesOf(map) * Config.CellBonus
end

-- Быстрее этого по прямой до цели не доехать.
function Stars.fastest(map: string, route: number): number
	local r = Level.routesOf(map)[route]
	local way = math.sqrt((r.gx - r.sx) ^ 2 + (r.gz - r.sz) ^ 2) - Config.GoalRadius
	return math.max(way, 0) / (Config.Speed * Stars.FASTEST)
end

-- Меньше стольких секунд между двумя доставками не бывает: дорога и радость у двери. Секунду прощаем на задержку сети.
-- Раньше тут было просто 4 секунды, и на коротких поездках шахты, аула и порта пропадали монеты и звёзды.
function Stars.gap(map: string, route: number, faster: number?): number
	return Stars.fastest(map, route) / (faster or 1) + Config.CheerTime - 1
end

-- Похож ли отчёт на правду. wall: сколько секунд прошло на сервере с прошлой доставки, nil для первой. faster: во сколько раз быстрее ездят в «Смене дня».
function Stars.honest(map: string, route: number, report: any, wall: number?, faster: number?): boolean
	if type(report) ~= "table" then
		return false
	end
	local time, crashes = report.time, report.crashes
	if type(time) ~= "number" or time ~= time or type(crashes) ~= "number" or crashes ~= crashes then
		return false
	end
	return crashes >= 0 and crashes % 1 == 0 and crashes < 1000
		and time >= Stars.fastest(map, route) / (faster or 1) and time < 1000
		and (wall == nil or time <= wall + 2) -- ехал дольше, чем прошло на самом деле, не бывает
end

function Stars.count(map: string, time: number, crashes: number): number
	if time > Stars.limit(map) then
		return 1
	end
	return 1 + (if crashes <= Stars.CRASHES then 1 else 0) + (if time <= Stars.PAR[map] then 1 else 0)
end

-- Итог смены: меняет лучшие результаты и говорит, что нового. Хуже прежнего не становится.
function Stars.finish(maps: { [string]: Best }, map: string, time: number, crashes: number): Shift
	time = math.floor(time * 10 + 0.5) / 10
	local best = maps[map] or { stars = 0, time = 0 }
	local stars = Stars.count(map, time, crashes)
	local fresh = math.max(stars - best.stars, 0)
	local record = time <= Stars.limit(map) and (best.time == 0 or time < best.time)
	maps[map] = { stars = math.max(stars, best.stars), time = if record then time else best.time, v = Level.versionOf(map) }
	return { map = map, stars = stars, time = time, crashes = crashes, record = record, before = best.time, fresh = fresh, coins = fresh * Stars.COINS }
end

function Stars.total(maps: any): number
	local sum = 0
	for _, id in Level.ids do
		sum += if maps and maps[id] then maps[id].stars else 0
	end
	return sum
end

-- Чужие или испорченные записи из сохранения выбрасываем.
function Stars.repair(saved: any): { [string]: Best }
	local clean = {}
	for _, id in Level.ids do
		local best = if type(saved) == "table" then saved[id] else nil
		if type(best) == "table" and type(best.stars) == "number" and type(best.time) == "number" then
			clean[id] = { stars = math.clamp(math.floor(best.stars), 0, 3), time = if (best.v or 1) == Level.versionOf(id) then math.max(best.time, 0) else 0, v = Level.versionOf(id) }
		end
	end
	return clean
end

return Stars
