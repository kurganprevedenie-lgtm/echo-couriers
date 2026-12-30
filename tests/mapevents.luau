-- Большое событие есть у каждой карты, идёт недолго и не залетает на дорогу. luau tests/mapevents.luau
local Level = require("../src/shared/Level")
local MapEvents = require("../src/shared/MapEvents")
for _, id in Level.ids do
	local e = assert(MapEvents.maps[id], id .. ": нет события")
	Level.select(id)
	local trips = #Level.routes
	assert(e.long >= 8 and e.long <= 25 and e.count <= 14, id .. ": слишком долго или много")
	assert(not MapEvents.due(id, 0, trips) and MapEvents.due(id, trips - 1, trips), id .. ": не в свою поездку")
	assert(MapEvents.fade(e, 0) == 0 and MapEvents.fade(e, e.long / 2) == 1 and MapEvents.fade(e, e.long) == 0)
	if e.kind == "fly" then
		for i = 1, e.count do
			local first, last = MapEvents.path(e, i, 0), MapEvents.path(e, i, e.long)
			assert(first <= -100 and last >= 100, `{id} {i}: появляется или пропадает на глазах, {first} {last}`)
			for t = 0, e.long, 0.5 do
				local _, y, z, roll = MapEvents.path(e, i, t)
				assert(y > 5 and y < 20 and z < -18 and math.abs(roll) < 0.3, id .. ": залетел на дорогу")
			end
		end
	else
		assert(e.color and #e.color >= 3)
	end
end
print("OK: большие события")
