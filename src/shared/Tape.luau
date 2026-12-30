-- Запись лучшей смены, чтобы друг на том же сервере ехал рядом с ней. Без Roblox API, тест tests/tape.luau.
-- Пять байт на точку, вся смена обычно 2–5 килобайт. Сервер проверяет запись (Tape.read) и держит её, пока игрок здесь.
local Config = require("./Config")
local Level = require("./Level")
local Recording = require("./Recording")

type Trip = { Recording.Frame }
export type Rival = { id: number, time: number, friend: boolean }

local Tape = {
	STEP = 0.15, -- секунды между точками
	MAX_BYTES = 40000,
	MAX_POINTS = 1000, -- на одну поездку, это две с половиной минуты
	MARGIN = 30, -- в «Москве» дороги начинаются за краем карты
	FAST = 3, -- во сколько раз быстрее обычной скорости может сдвинуться машина: турбо, ленты, гейзеры
}
local VERSION, SCALE, POINT = 1, 32, 5
local TURN = math.pi * 2

function Tape.length(trip: Trip): number
	return trip[#trip].t
end

local function count(seconds: number): number
	return math.ceil(seconds / Tape.STEP - 1e-6) + 1
end

-- Время храним в сотых долях секунды.
local function rounded(trip: Trip): number
	return math.floor(Tape.length(trip) * 100 + 0.5) / 100
end

-- nil: смена слишком длинная или записана не вся.
function Tape.write(map: string, trips: { Trip }): buffer?
	local routes = Level.routesOf(map)
	local bytes = 2
	for i = 1, #routes do
		if not trips[i] or #trips[i] < 2 or count(rounded(trips[i])) > Tape.MAX_POINTS then
			return nil
		end
		bytes += 2 + count(rounded(trips[i])) * POINT
	end
	if bytes > Tape.MAX_BYTES then
		return nil
	end
	local data, at = buffer.create(bytes), 2
	buffer.writeu8(data, 0, VERSION)
	buffer.writeu8(data, 1, #routes)
	for i = 1, #routes do
		local seconds = rounded(trips[i])
		buffer.writeu16(data, at, math.floor(seconds * 100 + 0.5))
		at += 2
		for k = 0, count(seconds) - 1 do
			local x, z, yaw = Recording.sample(trips[i], math.min(k * Tape.STEP, seconds))
			buffer.writei16(data, at, math.clamp(math.floor(x * SCALE + 0.5), -32768, 32767))
			buffer.writei16(data, at + 2, math.clamp(math.floor(z * SCALE + 0.5), -32768, 32767))
			buffer.writeu8(data, at + 4, math.floor(yaw % TURN / TURN * 256 + 0.5) % 256)
			at += POINT
		end
	end
	return data
end

-- Разбирает запись и заодно проверяет: чужие, испорченные и невозможные поездки дают nil.
function Tape.read(map: string, data: any): { Trip }?
	if type(data) ~= "buffer" or not table.find(Level.ids, map) then
		return nil
	end
	local routes, size = Level.routesOf(map), buffer.len(data)
	if size < 2 or size > Tape.MAX_BYTES or buffer.readu8(data, 0) ~= VERSION or buffer.readu8(data, 1) ~= #routes then
		return nil
	end
	local edge, far = Level.sizeOf(map) / 2 + Tape.MARGIN, Config.Speed * Tape.FAST * Tape.STEP + 1
	local trips, at = {}, 2
	for i, route in routes do
		if at + 2 > size then
			return nil
		end
		local seconds = buffer.readu16(data, at) / 100
		local points = count(seconds)
		at += 2
		if points < 2 or points > Tape.MAX_POINTS or at + points * POINT > size then
			return nil
		end
		local trip: Trip = {}
		for k = 0, points - 1 do
			local x, z = buffer.readi16(data, at) / SCALE, buffer.readi16(data, at + 2) / SCALE
			local last = trip[k]
			if math.abs(x) > edge or math.abs(z) > edge or (last and math.sqrt((x - last.x) ^ 2 + (z - last.z) ^ 2) > far) then
				return nil
			end
			trip[k + 1] = { t = math.min(k * Tape.STEP, seconds), x = x, z = z, yaw = buffer.readu8(data, at + 4) / 256 * TURN }
			at += POINT
		end
		local first, last = trip[1], trip[points]
		if math.sqrt((first.x - route.sx) ^ 2 + (first.z - route.sz) ^ 2) > 5 or math.sqrt((last.x - route.gx) ^ 2 + (last.z - route.gz) ^ 2) > Config.GoalRadius + 2 then
			return nil -- не от старта до двери
		end
		trips[i] = trip
	end
	return if at == size then trips else nil
end

-- С кем интереснее ехать: сначала друзья, потом тот, чьё время ближе к моему. mine 0: рекорда ещё нет, берём самого неторопливого.
function Tape.choose(list: { Rival }, mine: number): Rival?
	local best: Rival?, score = nil, math.huge
	for _, rival in list do
		local value = (if mine > 0 then math.abs(rival.time - mine) else -rival.time) + (if rival.friend then 0 else 10000)
		if value < score or (value == score and best and rival.id < best.id) then
			best, score = rival, value
		end
	end
	return best
end

return Tape
