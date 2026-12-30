-- Дороги на каждой карте пересекаются, и твои прошлые поездки правда едут навстречу. luau tests/trips.luau
-- Только одна карта: luau tests/trips.luau -a moscow. Маршруты подбирает перебор, руками менять не надо.
local only = ...
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Items = require("../src/shared/Items")
local Stars = require("../src/shared/Stars")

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
		local _, slow = Level.terrainAt(way[i][1], way[i][2]) -- в деревне грязь
		budget += math.sqrt((way[i][1] - way[i - 1][1]) ^ 2 + (way[i][2] - way[i - 1][2]) ^ 2) / slow
		while budget >= Config.Speed / 10 do
			budget -= Config.Speed / 10
			table.insert(spots, way[i])
		end
	end
	return spots
end

for _, id in Level.ids do
	if only and only ~= id then
		continue
	end
	Level.select(id)
	local past, met, quiet, detour = {}, 0, 0, 0
	for i, r in Level.routes do
		local short, long = drive(r, false), drive(r, true)
		assert(#long - #short >= 5, `{id} {i}: за кружком почти нет крюка`)
		detour += (#long - #short) / 10
		assert((#long - #short) / 10 < Config.CellBonus - 3, `{id} {i}: кружок не окупается`)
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
	assert(met >= 24, id .. ": мало встреч с эхо: " .. met)
	assert(quiet <= 1, id .. ": поездок без единой встречи: " .. quiet)

	-- Старты и двери не совпадают, иначе на старте стоит чужая машина.
	for i, a in Level.routes do
		for j, b in Level.routes do
			local function far(x, z, u, v)
				return (x - u) ^ 2 + (z - v) ^ 2 >= 12 * 12
			end
			assert(i == j or far(a.sx, a.sz, b.sx, b.sz), `{id}: старты {i} и {j}`)
			assert(i == j or (a.gx - b.gx) ^ 2 + (a.gz - b.gz) ^ 2 >= 100, `{id}: двери {i} и {j}`)
			assert(far(a.sx, a.sz, b.gx, b.gz), `{id}: старт {i} и дверь {j}`)
		end
		assert(utf8.len(a.after) <= 30, a.after .. ": не прочитать за паузу")
	end
	assert(#Level.routes == 12, id .. ": поездок двенадцать")
	print(`{id}: встреч с эхо {met}, крюки {detour // 0.1 / 10} с`)
end

Level.select("dock")
assert(#Level.peopleOf("dock") == 8 and #Level.peopleOf("airport") == 10)

-- Рекорд времени со старых поездок не сравниваем, звёзды остаются.
local old = Stars.repair({ dock = { stars = 3, time = 48 }, moscow = { stars = 2, time = 60 } })
assert(old.dock.stars == 3 and old.dock.time == 0 and old.moscow.stars == 2 and old.moscow.time == 0)
Stars.finish(old, "dock", 90, 0)
assert(old.dock.time == 90 and Stars.repair(old).dock.time == 90)
print("OK: дороги пересекаются")
