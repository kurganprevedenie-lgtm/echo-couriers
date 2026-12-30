-- Лужи, порывы ветра и зарницы. luau tests/puddles.luau
local Level = require("../src/shared/Level")
local MapSky = require("../src/shared/MapSky")
local Puddles = require("../src/shared/Puddles")
for _, id in Level.ids do
	local rain = false
	for _, s in MapSky.maps[id] do
		rain = rain or s.fall == "rain"
		assert(not s.storm or s.fall == "rain", id .. ": зарница без дождя")
	end
	if not rain then
		continue
	end
	Level.select(id)
	local list = Puddles.places(Puddles.COUNT)
	print(`{id}: луж {#list}`)
	assert(#list >= 8, id .. ": мало луж")
	for _, p in list do
		assert(not Level.blocked(p.x, p.z, p.wide / 2), id .. ": лужа в стене")
		assert(Puddles.inside(p, p.x, p.z, 1) and not Puddles.inside(p, p.x, p.z, 0) and not Puddles.inside(p, p.x + 9, p.z, 1))
	end
end
local wet = 0
for _ = 1, 100 do wet = Puddles.step(wet, true, 0.1) end
assert(wet == 1, "лужи не набрались")
for _ = 1, 100 do wet = Puddles.step(wet, false, 0.1) end
assert(wet > 0.5 and wet < 1, "лужи высохли сразу")
local low, high, lit, starts, was = 9, 0, 0, 0, 0
for t = 0, 600, 0.02 do
	local g = MapSky.gust(t)
	low, high = math.min(low, g), math.max(high, g)
	local f = MapSky.flash(t)
	assert(f >= 0 and f <= 1)
	lit += if f > 0 then 0.02 else 0
	starts += if f > 0 and was == 0 then 1 else 0
	was = f
end
assert(low >= 0.3 and low < 0.8 and high > 1.6 and high <= 2.5, "ветер: " .. low .. " " .. high)
-- Зарницы редкие: чаще раза в 8 секунд мигать нельзя.
assert(starts >= 30 and starts <= 75 and lit < 60, "зарницы: " .. starts)
print("OK: лужи, ветер и зарницы")
