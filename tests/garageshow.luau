-- Жизнь в гараже. luau tests/garageshow.luau
local Show = require("../src/shared/GarageShow")
local Level = require("../src/shared/Level")
for _, id in Level.ids do local m = Show.maps[id] assert(m and #m.flag == 3 and #m.sky == 3 and #m.hill == 3 and table.find({ "egg", "box", "star", "cone" }, m.gift), "нет вида у карты " .. id) end
assert(Show.last(Level.ids, {}) == Level.ids[1] and Show.last(Level.ids, { 3, 0, 1, 0 }) == Level.ids[3])
assert(Show.lamp(1, 0) == 0 and Show.lamp(7, 5) == 1)
local was = Show.lift(0)
for t = 0, 40, 1 / 30 do
	local y = Show.lift(t)
	assert(y >= 0 and y <= 3.21 and math.abs(y - was) < 0.08, "подъёмник прыгает")
	was = y
	local fall, size, dry, n = Show.paint(t)
	assert(fall >= 0 and fall <= 1 and size >= 0 and size <= 1 and dry >= 0 and dry <= 1 and n >= 0)
	for i = 1, Show.DROPS do
		for _, speed in { -5, 9, 90 } do
			local x, y2 = Show.drop(i, t, speed, 60)
			assert(math.abs(x) <= 0.5 and math.abs(y2) <= 0.5, "капля вылетела из окна")
		end
	end
end
assert(#Show.sleepers({ a = 1, b = 1, c = 1, d = 1, e = 1 }, { "b" }) == 3 and Show.sleepers({ a = 1, b = 1 }, { "b" })[1] == "a")
print("garageshow OK")
