-- Рейтинг и личная статистика: что считаем и кто выше. Без Roblox API, тест tests/score.luau.
-- Таблицы хранит и отдаёт сервер (src/server/Top.luau), страницы меню рисует src/client/UiRating.luau.
local Level = require("./Level")
local Stars = require("./Stars")

export type Stats = { time: number, shifts: number, crashes: number, tricks: number, races: number, wins: number } -- time: секунд в игре
export type Row = { id: number, name: string, value: number }

local Score = {
	boards = { "stars", "trips", "wins", "time" }, -- time: рекорды, у каждой карты своя таблица
	SIZE = 50, -- столько мест видно
}
local STAR = 100000 -- одна звезда дороже любой разницы во времени
local NO_TIME = 600 -- карта без рекорда считается пройденной за столько секунд

function Score.new(): Stats
	return { time = 0, shifts = 0, crashes = 0, tricks = 0, races = 0, wins = 0 }
end

function Score.repair(saved: any): Stats
	local clean = Score.new() :: any
	for key in clean do
		local n = if type(saved) == "table" then saved[key] else nil
		if type(n) == "number" and n == n and n >= 0 and n < 1e12 then
			clean[key] = math.floor(n)
		end
	end
	return clean
end

-- Есть ли такая таблица. Карта нужна только рекордам.
function Score.known(board: any, map: any): boolean
	if board == "time" then
		return type(map) == "string" and table.find(Level.ids, map) ~= nil
	end
	return type(board) == "string" and table.find(Score.boards, board) ~= nil
end

-- Имя хранилища. У рекордов в имени версия маршрутов: поменяли карту, таблица начинается заново.
function Score.store(board: string, map: string?): string
	return if board == "time" then `Top1_time_{map}_{Level.versionOf(map :: string)}` else `Top1_{board}`
end

-- В рекордах лучше меньшее число, в остальных большее.
function Score.rising(board: string): boolean
	return board == "time"
end

-- Число игрока для таблицы, целое. nil: показывать пока нечего.
function Score.value(p: any, board: string, map: string?): number?
	if board == "stars" then
		local stars, time = Stars.total(p.maps), 0
		for _, id in Level.ids do
			local best = p.maps[id]
			time += if best and best.time > 0 then math.min(best.time, NO_TIME) else NO_TIME
		end
		-- Звёзд поровну: выше тот, кто быстрее.
		return if stars > 0 then stars * STAR + STAR - 1 - math.floor(time * 10) else nil
	elseif board == "time" then
		local best = p.maps[map]
		return if best and best.time > 0 then math.floor(best.time * 10 + 0.5) else nil
	end
	local n = if board == "trips" then p.trips else p.stats.wins
	return if n > 0 then n else nil
end

-- Что написать игроку: звёзды, посылки и победы числом, рекорд в секундах.
function Score.shown(board: string, value: number): number
	return if board == "stars" then value // STAR elseif board == "time" then value / 10 else value
end

-- Сохранённая таблица вместе с теми, кто сейчас на сервере: у них числа свежее. Возвращает места по порядку.
function Score.merge(board: string, saved: { Row }, live: { Row }): { Row }
	local rows, here = {}, {}
	for _, row in live do
		here[row.id] = true
		table.insert(rows, row)
	end
	for _, row in saved do
		if not here[row.id] then
			table.insert(rows, row)
		end
	end
	local rising = Score.rising(board)
	table.sort(rows, function(a, b)
		if a.value ~= b.value then
			return (a.value < b.value) == rising
		end
		return a.id < b.id
	end)
	return rows
end

return Score
