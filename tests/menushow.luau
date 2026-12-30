-- Жизнь в меню. luau tests/menushow.luau
local Show = require("../src/shared/MenuShow")
local Level = require("../src/shared/Level")
local was = Show.sky(0)
for h = 0, 24, 0.1 do
	local s = Show.sky(h)
	for _, key in { "top", "bottom", "planet" } do
		for i = 1, 3 do
			local v = (s :: any)[key][i]
			assert(v >= 0 and v <= 255 and math.abs(v - (was :: any)[key][i]) < 14, "небо прыгает в " .. h)
		end
	end
	was = s
end
assert(Show.sky(12).stars < 0.2 and Show.sky(1).stars > 0.9)
for i = 1, #Level.ids + 3 do local x, y = Show.star(i) assert(x >= 0 and x <= 1 and y >= 0 and y <= 1) end
for _, size in { { 1280, 720 }, { 844, 390 }, { 390, 844 }, { 667, 375 }, { 1920, 1080 }, { 768, 1024 }, { 320, 480 } } do
	local w, h = size[1], size[2]
	local scale = math.min(2.25, w / 304, h / 232)
	for _, b in { (Show.boxes(w, h)) or false, select(2, Show.boxes(w, h)) or false } do
		if b then
			assert(b.x >= 0 and b.x + b.w <= w and b.y >= 0 and b.y + b.h <= h, "за экраном")
			assert(b.x + b.w <= w / 2 - 132 * scale or b.x >= w / 2 + 132 * scale or b.y + b.h <= h / 2 - 108 * scale, "закрывает сумку")
		end
	end
end
assert(Show.boxes(1280, 720) and Show.boxes(390, 844), "нет места созвездию")
for _, fall in { "rain", "snow", "leaf", "glint", "star" } do for i = 1, 22 do for t = 0, 20, 0.9 do local x, y = Show.drop(i, t, fall) assert(x >= 0 and x <= 1 and y >= 0 and y <= 1) end end end
assert(not Show.full(Level.ids, nil) and not Show.full(Level.ids, { dock = { stars = 3 } }))
local all = {} for _, id in Level.ids do all[id] = { stars = 3 } end
assert(Show.full(Level.ids, all))
assert(Show.cloud(0, false) == 0 and select(2, Show.cloud(9, false)) == 1 and Show.cloud(1, true) == 0)
print("menushow OK")
