-- Украшенные дома: место свободное, гирлянда не бесконечная. luau tests/festive.luau
local Level = require("../src/shared/Level")
local Festive = require("../src/shared/Festive")
for _, id in Level.ids do
	Level.select(id)
	local spots = Festive.spots(Level)
	local bulbs = Festive.bulbs(spots, Level.size)
	print(`{id}: домов {#spots} из {#Level.routes}, лампочек {#bulbs}`)
	assert(#spots >= #Level.routes * 0.6, id .. ": мало украшенных домов")
	assert(#bulbs <= Festive.MAX and #bulbs >= 8, id .. ": гирлянда")
	for i, s in spots do
		assert(not Level.blocked(s.x, s.z, 1) and s.yaw == s.yaw, id .. ": украшение в стене")
		assert(i == 1 or s.trip > spots[i - 1].trip)
		for _, r in Level.routes do
			assert((s.x - r.gx) ^ 2 + (s.z - r.gz) ^ 2 > 25 and (s.x - r.cx) ^ 2 + (s.z - r.cz) ^ 2 > 25, id .. ": закрыло дверь или кружок")
		end
	end
	for _, b in bulbs do
		assert(b.y > 6 and b.y < 10 and b.trip > 1)
	end
	for _, r in Level.routes do
		assert(#Festive.tone(r.id) == 3)
	end
end
assert(Festive.grow(0) == 0 and Festive.grow(1) == 1)
local top = 0
for t = 0, 1, 0.01 do
	local g = Festive.grow(t)
	assert(g >= 0 and g < 1.6)
	top = math.max(top, g)
end
assert(top > 1.05, "нет отскока")
print("OK: украшенные дома")
