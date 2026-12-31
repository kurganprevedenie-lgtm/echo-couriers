-- Парад и фото на вид: luau tests/paradeshow.luau
local Level = require("../src/shared/Level")
local Photo = require("../src/shared/Photo")
local Show = require("../src/shared/ParadeShow")
-- Новые позы: колёса не в полу, как в tests/photo.luau
for i, pose in Show.poses do
	local low = math.huge
	for _, x in { -1.7, 1.7 } do for _, z in { -2.2, 2.2 } do
		local y = x * math.sin(pose.roll) - 1.5 * math.cos(pose.roll)
		low = math.min(low, y * math.cos(pose.pitch) - z * math.sin(pose.pitch))
	end end
	local gap = 1.5 + pose.up + low
	assert(gap > -0.05 and gap < 3.6, `поза {i}: колёса на высоте {gap}`)
end
assert(#Show.poses == 2 and #Show.frames == 3)
local empty = Photo.frames[#Photo.frames]
assert(empty.side == 0, "последней должна быть «без рамки»")
for i, f in Show.frames do
	assert(f.side > 0 and f.side < 0.08 and f.top <= 0.12 and #f.dots > 1, "рамка " .. i)
	-- Название карты читается на рамке: яркость букв и рамки разная.
	local function light(c) return (c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11) / 255 end
	assert(math.abs(light(f.text) - light(f.border)) > 0.25, "не прочитать рамку " .. i)
end
assert(Show.tile(0) == 0 and Show.tile(5) == 1)
for n = 1, 48 do for age = 0, Show.FALL, 0.05 do
	local x, y, z, see = Show.petal(n, age)
	assert(math.abs(x) < 9 and math.abs(z) < 9 and y >= 0.12 and y < 6 and see >= 0 and see <= 1)
end end
for _, kind in Show.BAND do for t = 0, 8, 0.05 do local hop, arm = Show.play(kind, t, false) assert(hop >= 0 and hop <= 0.26 and arm >= 0 and arm <= 1) assert(Show.play(kind, t, true) == 0) end end
for n = 1, 3 do for t = 0, 9, 0.2 do local x, y, z = Show.balloon(n, t, 60, -60, false) assert(math.abs(x) < 4.5 and y > 6.8 and y < 10 and math.abs(z) < 3) end end
local kinds = {}
for _, id in Level.ids do
	local kind = Show.back(id)
	kinds[kind] = true
	for n = 1, Show.BACK do for t = 0, 40, 4 do local _, y, deep = Show.spot(kind, n, t, false) assert(y > 1 and y < 26 and deep >= 14, kind .. y) end end
end
local count = 0 for _ in kinds do count += 1 end
assert(count >= 4, "задники почти одинаковые")
print("paradeshow OK, задников", count)
