-- Фоторежим: luau tests/photo.luau
local Photo = require("../src/shared/Photo")

-- В любой позе машина не проваливается в пол и не улетает из кадра.
for i, pose in Photo.poses do
	local low = math.huge
	for _, x in { -1.7, 1.7 } do
		for _, z in { -2.2, 2.2 } do
			local y = x * math.sin(pose.roll) - 1.5 * math.cos(pose.roll)
			low = math.min(low, y * math.cos(pose.pitch) - z * math.sin(pose.pitch))
		end
	end
	local gap = 1.5 + pose.up + low
	assert(gap > -0.05 and gap < 2.6, `поза {i}: колёса на высоте {gap}`)
end
assert(#Photo.poses >= 4 and #Photo.frames >= 3)

-- Как ни води пальцем, камера над полом, выше стен и не слишком далеко.
local view = Photo.new(3, 1)
local x, _, z = Photo.eye(view)
assert(x * -math.sin(1) + z * -math.cos(1) > 0, "сначала видно лицо, а не спину")
math.randomseed(5)
for _ = 1, 5000 do
	Photo.drag(view, math.random(-300, 300), math.random(-300, 300), math.random(0, 900))
	Photo.zoom(view, math.random() * 4)
	local ex, ey, ez = Photo.eye(view)
	local far = math.sqrt(ex * ex + ey * ey + ez * ez)
	assert(ey > 2.5 and far > Photo.MIN_FAR - 0.01 and far < Photo.MAX_FAR + 0.01)
end

-- Кнопки листают по кругу.
local index, seen = 1, {}
for _ = 1, 4 do seen[index] = true index = Photo.next(index, 4) end
assert(index == 1 and #seen == 4 and Photo.next(1, 1) == 1)
print("OK: фоторежим")
