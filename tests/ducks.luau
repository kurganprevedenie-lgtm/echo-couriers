-- Утки: не вылезают на берег, не прыгают, не крутятся рывком, успевают сделать всё. luau tests/ducks.luau
local D = require("../src/shared/Ducks")
for _, pond in { { x = 10, z = -5, w = 16, d = 16, round = true, core = 2.9 }, { x = 0, z = 0, w = 40, d = 7 }, { x = 3, z = 3, w = 6, d = 5 } } :: { any } do
	local mother = D.new(2, pond)
	local flock = { D.new(1, pond), mother, D.new(3, pond, mother, 1.5), D.new(4, pond, mother, 2.5) }
	local seen, dt, went = {}, 1 / 30, 0
	local was = {}
	for i = 1, 30 * 240 do
		for n, d in flock do
			local x, z, yaw = d.x, d.z, d.yaw
			D.step(d, pond, dt, if i % 3000 > 2800 then 1 else 0)
			local p = D.pose(d)
			local go = math.sqrt((d.x - x) ^ 2 + (d.z - z) ^ 2)
			went += go
			if pond.core and i > 60 and n < 3 then assert((d.x - pond.x) ^ 2 + (d.z - pond.z) ^ 2 > 1.9 ^ 2, "на лягушке") end
			assert(go < 0.16, `прыжок {go}`)
			assert(math.abs(d.yaw - yaw) < 0.06, "крутанулась")
			if pond.round then assert((d.x - pond.x) ^ 2 + (d.z - pond.z) ^ 2 <= (pond.w / 2 - 1.6) ^ 2) else assert(math.abs(d.x - pond.x) < pond.w / 2 and math.abs(d.z - pond.z) < pond.d / 2) end
			seen[d.state] = true
			local o = was[n]
			if o then
				assert(math.abs(p.pitch - o.pitch) < 0.12 and math.abs(p.headYaw - o.headYaw) < 0.3 and math.abs(p.bob - o.bob) < 0.03, `поза дёрнулась {d.state} {p.pitch - o.pitch} {p.headYaw - o.headYaw}`)
			end
			was[n] = p
		end
	end
	local a, b = flock[3], flock[4]
	assert(math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) > 0.4, "утята друг на друге")
	assert(seen.swim and seen.rest and seen.preen and seen.dabble and seen.flap)
	assert(went > 60, `проплыли {went}`)
end
print("OK: утки")
