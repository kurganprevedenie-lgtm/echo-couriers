-- Погода карт: у каждой есть своя, деталей немного, радуга только после дождя. luau tests/mapsky.luau
local Level = require("../src/shared/Level")
local MapSky = require("../src/shared/MapSky")
for _, id in Level.ids do
	local list = assert(MapSky.maps[id], id .. ": нет погоды")
	Level.select(id)
	local trips = #Level.routes
	for _, s in list do
		assert(s.from < s.to and s.from >= 0 and s.to <= 1 and s.speed ~= 0, id .. ": время")
		assert(s.drops > 0 and s.drops <= MapSky.LIMIT and #s.color > 0, id .. ": детали")
		assert(s.gloom >= 0 and s.gloom <= 0.8, id .. ": слишком темно")
		assert(not s.rainbow or s.fall == "rain", id .. ": радуга без дождя")
	end
	local seen, bow = 0, false
	for done = 0, trips - 1 do
		local part = done / (trips - 1)
		local sky, rainbow = MapSky.at(id, part), MapSky.rainbow(id, part)
		seen += if sky then 1 else 0
		assert(not (sky and rainbow), id .. ": радуга во время дождя")
		assert(not bow or rainbow, id .. ": радуга пропала")
		bow = rainbow
	end
	assert(seen >= 2, `{id}: погоду не успеть заметить`)
end
print("OK: погода карт")
