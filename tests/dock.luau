-- «Док 7»: дороги пересекаются, и твои прошлые поездки правда едут навстречу. luau tests/dock.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Items = require("../src/shared/Items")
local Stars = require("../src/shared/Stars")
Level.select("dock")

-- Едем кратчайшим путём с обычной скоростью: точка каждые 0.1 с.
local function drive(r, viaCell: boolean)
	local way = {}
	local function add(points)
		for _, p in points do
			table.insert(way, p)
		end
	end
	if viaCell then
		add(Items.path(r.sx, r.sz, r.cx, r.cz))
		add(Items.path(r.cx, r.cz, r.gx, r.gz))
	else
		add(Items.path(r.sx, r.sz, r.gx, r.gz))
	end
	assert(#way > 0, r.name .. ": нет дороги")
	local spots, budget = {}, 0
	for i = 2, #way do
		budget += math.sqrt((way[i][1] - way[i - 1][1]) ^ 2 + (way[i][2] - way[i - 1][2]) ^ 2)
		while budget >= Config.Speed / 10 do
			budget -= Config.Speed / 10
			table.insert(spots, way[i])
		end
	end
	return spots
end

local past, met, quiet, detour = {}, 0, 0, 0
for i, r in Level.routes do
	local short, long = drive(r, false), drive(r, true)
	assert(#long - #short >= 5, `{i}: за кружком почти нет крюка`)
	detour += (#long - #short) / 10
	assert((#long - #short) / 10 < Level.bonus - 3, `{i}: кружок не окупается`)
	local mine = 0
	for _, echo in past do
		local close = false
		for _, spots in { short, long } do
			for t = 8, #spots do
				for shift = -5, 5, 5 do -- водитель чуть быстрее или медленнее
					local e = echo[t + shift]
					close = close or (e ~= nil and (spots[t][1] - e[1]) ^ 2 + (spots[t][2] - e[2]) ^ 2 < 100)
				end
			end
		end
		mine += if close then 1 else 0
	end
	met += mine
	quiet += if i > 1 and mine == 0 then 1 else 0
	table.insert(past, long)
end
assert(met >= 20, "мало встреч с эхо: " .. met)
assert(quiet <= 1, "поездок без единой встречи: " .. quiet)

-- Старты и двери не совпадают, иначе на старте стоит чужая машина.
for i, a in Level.routes do
	for j, b in Level.routes do
		local function far(x, z, u, v)
			return (x - u) ^ 2 + (z - v) ^ 2 >= 12 * 12
		end
		assert(i == j or far(a.sx, a.sz, b.sx, b.sz), `старты {i} и {j}`)
		assert(i == j or far(a.gx, a.gz, b.gx, b.gz), `двери {i} и {j}`)
		assert(far(a.sx, a.sz, b.gx, b.gz), `старт {i} и дверь {j}`)
	end
	assert(utf8.len(a.after) <= 30, a.after .. ": не прочитать за паузу")
end

-- Настройки только у «Дока 7».
assert(Level.bonus == 10 and Level.retryCost() == 1 and Level.pause == 2 and #Level.peopleOf("dock") == 8)
for _, id in Level.ids do
	if id ~= "dock" then
		Level.select(id)
		assert(Level.bonus == Config.CellBonus and Level.retryCost() == Config.RetryCost and Level.pause == nil and Level.rewind == nil, id)
	end
end
Level.select("dock")

-- Рекорд времени со старых восьми поездок не сравниваем, звёзды остаются.
local old = Stars.repair({ dock = { stars = 3, time = 48 }, moscow = { stars = 2, time = 60 } })
assert(old.dock.stars == 3 and old.dock.time == 0 and old.moscow.time == 60)
Stars.finish(old, "dock", 90, 0)
assert(old.dock.time == 90 and Stars.repair(old).dock.time == 90)
print(`OK: «Док 7», встреч с эхо {met}, крюки {detour} с`)
