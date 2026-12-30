-- Жители гуляют в стороне от дорог, никто не раздваивается. luau tests/strolls.luau
local Level = require("../src/shared/Level")
local Strolls = require("../src/shared/Strolls")
local Gait = require("../src/shared/Gait")

local seed = 5
local function random(): number
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end
for _, id in Level.ids do
	Level.select(id)
	local homes = Strolls.homes(Strolls.COUNT)
	assert(#homes >= 2, id .. ": негде гулять")
	for n, home in homes do
		local w = Strolls.new(home, n, 1)
		local seen, walked = {}, 0
		for i = 1, 60 * 60 do
			local x, z = w.x, w.z
			Strolls.step(w, 1 / 60, nil, random)
			walked += math.sqrt((w.x - x) ^ 2 + (w.z - z) ^ 2)
			seen[w.at] = true
			assert(not Level.blocked(w.x, w.z, 1.2), id .. ": прошёл сквозь стену")
			for _, r in Level.routes do
				assert((w.x - r.gx) ^ 2 + (w.z - r.gz) ^ 2 > 36 and (w.x - r.sx) ^ 2 + (w.z - r.sz) ^ 2 > 36, id .. ": встал у двери или на старте")
			end
		end
		assert(walked > 60 and seen[2] or seen[3], id .. ": не гуляет")
		Strolls.step(w, 1 / 60, { x = w.x + 3, z = w.z, speed = 0 }, random)
		assert(w.mode ~= "scare", id .. ": испугался стоящей машины")
		Strolls.step(w, 1 / 60, { x = w.x + 3, z = w.z, speed = 20 }, random)
		assert(w.mode == "scare", id .. ": не испугался машины")
	end
	for trip = 1, #Level.routes do
		local list = Strolls.who(trip, Strolls.COUNT)
		for _, who in list do
			for i = 1, trip do
				assert(Level.routes[i].id ~= who and Level.rider(i) ~= who, `{id} {trip}: {who} раздвоился`)
			end
		end
		assert(trip > 3 or #list >= 3, `{id} {trip}: на улице пусто`)
	end
	print(`{id}: мест для прогулок {#homes}`)
end
-- Походка: ноги в противофазе, стоя всё спокойно.
for i = 0, 40 do
	local p = Gait.pose(i / 5, 1, true)
	assert(math.abs(p.legL + p.legR) < 1e-9 and math.abs(p.armL + p.legL * 0.55 / 0.62) < 1e-9)
	local still = Gait.pose(i / 5, 0, true)
	assert(still.legL == 0 and still.bob == 0 and still.roll == 0)
end
assert(Gait.side(-1, 0.5, 1, 6) == "legL" and Gait.side(1, 0.5, 1, 6) == "legR")
assert(Gait.side(0, 0.5, 1, 6) == nil and Gait.side(1, 0.5, 4, 6) == nil and Gait.side(1, 3, 1, 6) == nil)
print("OK: прогулки и походка")
