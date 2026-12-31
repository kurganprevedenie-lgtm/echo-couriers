-- Звери: страх, собака у забора, свои места на каждой карте. luau tests/wild.luau
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Wild = require("../src/shared/Wild")
local m = Wild.mood()
for _ = 1, 30 do Wild.scare(m, "bird", 5, 20, 1 / 30) end
assert(m.fear == 1, "птица не испугалась")
for _ = 1, 60 do Wild.scare(m, "bird", 60, 20, 1 / 30) end
assert(m.fear == 1, "успокоилась слишком быстро")
for _ = 1, 260 do Wild.scare(m, "bird", 60, 20, 1 / 30) end
assert(m.fear == 0, "не успокоилась")
local calm, cat = Wild.mood(), Wild.mood()
Wild.scare(calm, "bird", 9, 0, 0.1)
Wild.scare(cat, "cat", 1, 40, 0.1)
assert(calm.fear == 0 and cat.fear == 0, "пугаются зря")
local dog = { kind = "dog", x = 0, y = 0, z = 0, yaw = 0, reach = 7, n = 1 }
local at = 0
for z = 20, -20, -0.5 do
	local before = at
	at = Wild.chase(dog, at, 6, z, 1 / 30)
	assert(math.abs(at) <= 7.001 and math.abs(at - before) < 0.6, "собака сорвалась")
end
assert(at > 5, "собака не бежит за машиной")
local line = {}
for _, id in Level.ids do
	Level.select(id)
	local all = Decor.all()
	local kinds, total = {}, 0
	for _, a in Wild.spots(all) do
		total += 1
		kinds[a.kind] = (kinds[a.kind] or 0) + 1
		assert(a.x == a.x and a.y == a.y and a.reach >= Wild.kinds[a.kind].need, id .. a.kind)
		if a.kind ~= "bird" and a.kind ~= "deer" and a.y == 0 then
			for far = -a.reach, a.reach, 0.5 do
				assert(not Level.blocked(a.x - math.sin(a.yaw) * far, a.z - math.cos(a.yaw) * far, 0.9), id .. ": в стене " .. a.kind)
			end
		end
	end
	local count = 0
	for _ in kinds do count += 1 end
	assert(count >= 3 and total >= 8 and total <= 45, `{id}: видов {count}, зверей {total}`)
	table.insert(line, `{id} {count}/{total}`)
end
print("OK: звери " .. table.concat(line, " "))
