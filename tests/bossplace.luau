-- Босс-друг и предвестники стоят так, чтобы никому не мешать. luau tests/bossplace.luau
local Level = require("../src/shared/Level")
local Place = require("../src/shared/BossPlace")
local Rules = require("../src/shared/BossRules")
local Postcards = require("../src/shared/Postcards")

for _, id in Level.ids do
	Level.select(id)
	local s = assert(Place.friend(), id .. ": другу негде жить")
	assert(not Level.blocked(s.x, s.z, Place.BODY), id .. ": друг в стене")
	for i, r in Level.routes do
		for _, p in { { r.sx, r.sz }, { r.cx, r.cz }, { r.gx, r.gz } } do
			assert(Rules.far(s.x, s.z, p[1], p[2]) >= 10, `{id} {i}: друг мешает у старта, кружка или двери`)
		end
	end
	for _, p in Postcards.places[id] do
		assert(Rules.far(s.x, s.z, p[1], p[2]) >= 8, id .. ": друг закрыл открытку")
	end
	local sign = Place.sign(Rules.arena())
	assert(not Level.blocked(sign.x, sign.z, 2.5), id .. ": трещина под стеной")
	print(`{id}: друг {s.x} {s.z}, трещина {sign.x} {sign.z}`)
end
for total = 8, 12 do
	assert(Place.stage(0, total) == 0 and Place.stage(total - 3, total) == 1 and Place.stage(total - 1, total) == 3 and Place.stage(total, total) == 3)
end
print("OK: босс-друг и предвестники")
