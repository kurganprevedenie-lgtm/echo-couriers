-- Памятники доставок: места на всех картах. Запуск: luau tests/monuments.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Guards = require("../src/shared/Guards")
local Heaps = require("../src/shared/Heaps")
local Lamps = require("../src/shared/Lamps")
local M = require("../src/shared/Monuments")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	local all = Decor.all()
	local spots, count = M.spots(all), 0
	for i, r in Level.routes do
		local s = spots[i]
		if s then
			count += 1
			assert(s.route == i and (s.x - r.gx) ^ 2 + (s.z - r.gz) ^ 2 <= M.FAR ^ 2, id .. ": далеко от дома")
			assert(not Level.blocked(s.x, s.z, 1.9), id .. ": в стене")
			for _, p in all.ways do
				assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 5.3 ^ 2, id .. ": на дороге")
			end
			for _, list in { Lamps.spots(all), Heaps.spots(all), Guards.spots(all) } :: { any } do
				for _, l in list do
					assert((l.x - s.x) ^ 2 + (l.z - s.z) ^ 2 > 3.7 ^ 2, id .. ": стоит в другом предмете")
				end
			end
		end
	end
	table.insert(line, `{id} {count}/{#Level.routes}`)
	assert(count >= #Level.routes * 0.5, `{id}: памятников {count} из {#Level.routes}`)
end
for t = -0.1, 6, 0.01 do
	for _, calm in { false, true } do
		local base, y, squash = M.pose(t, calm)
		assert(base >= 0 and base <= 1 and y >= 0 and y <= 24 and squash >= 0 and squash < 1.4)
		assert(not calm or y == 0)
	end
	for i = 1, M.COINS do
		local x, y, z, size = M.coin(i, t)
		assert(size >= 0 and size <= 1 and y > -6 and math.abs(x) < 10 and math.abs(z) < 10)
	end
end
assert(select(3, M.pose(5, false)) > 0.99 and select(3, M.pose(0.2, false)) == 0)
print("OK: памятники " .. table.concat(line, ", "))
