-- Слабый телефон: luau tests/pace.luau
local Pace = require("../src/shared/Pace")
local function run(s, fps, seconds)
	for _ = 1, fps * seconds do Pace.feed(s, 1 / fps) end
	return s.weak
end
local s = Pace.new()
assert(not run(s, 60, 60) and not run(s, 40, 30), "хороший телефон урезали")
assert(not run(s, 20, 3), "решили слишком быстро")
assert(run(s, 20, 5), "слабый телефон не заметили")
assert(run(s, 60, 10), "вернули слишком рано")
assert(not run(s, 60, 15), "не вернули украшения")
for _ = 1, 20 do Pace.feed(s, 3) end
assert(not s.weak, "сворачивание игры приняли за слабый телефон")
-- На границе решение не прыгает туда-сюда.
local flips, was = 0, s.weak
for i = 1, 6000 do
	Pace.feed(s, if i % 40 < 20 then 1 / 24 else 1 / 36)
	if s.weak ~= was then flips += 1 was = s.weak end
end
assert(flips <= 1, "дёргается")
assert(Pace.tiny(1, false) and not Pace.tiny(1, true) and not Pace.tiny(4, false), "прячем только мелочи без огней")
print("OK: слабый телефон")
