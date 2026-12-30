-- Вода и лава: всё живое остаётся в воде и не выходит на дорогу. luau tests/waters.luau
local Level = require("../src/shared/Level")
local Waters = require("../src/shared/Waters")
local want = { village = 20, garden = 2, iceport = 4, aul = 8, mine = 1, volcano = 9 }
for _, id in Level.ids do
	Level.select(id)
	local list = Waters.of(id)
	assert(#list >= (want[id] or 0) and (want[id] or #list == 0), id .. ": воды " .. #list)
	for _, b in list do
		for n = 1, 40 do
			local x, z = Waters.point(b, n)
			assert(Waters.inside(b, x, z, 0), id .. ": мимо воды")
			assert(b.y < -5 or Level.blocked(x, z, 0.1), `{id}: вода на дороге {x} {z}`)
			if b.kind == "lava" then
				local dx, dz, size = Waters.drift(b, n, n * 3.3)
				assert(Waters.inside(b, dx, dz, 0) and size >= 0 and size <= 1, id .. ": корочка вышла из реки")
			end
		end
		assert(#Waters.near(list, b.x, b.z, 5) >= 1)
	end
	if Waters.swim[id] then
		assert(#list > 0, id .. ": уткам негде плавать")
	end
end
for t = 0, 20, 0.1 do
	local out, see = Waters.wave(3, t)
	assert(out >= 0 and out <= 16 and see >= 0 and see <= 1)
end
assert(Waters.leap(0) < 0 and Waters.leap(0.5) > 2.5 and Waters.leap(1) < 0)
print("OK: вода")
