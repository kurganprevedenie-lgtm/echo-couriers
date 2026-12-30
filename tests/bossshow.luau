-- Вид битвы: позы у каждого босса, победный кадр, следы. luau tests/bossshow.luau
local Level = require("../src/shared/Level")
local Show = require("../src/shared/BossShow")
local seen = {}
for _, id in Level.ids do
	assert(Show.idles[id], id .. ": нет позы ожидания")
	local moved, print_ = 0, ""
	for t = 0, 20, 0.05 do
		local nod, look, up, tilt, turn = Show.idle(id, t)
		assert(math.abs(nod) <= 0.25 and math.abs(look) <= 0.4 and up >= -0.001 and up <= 1.5 and math.abs(tilt) <= 0.1 and math.abs(turn) <= 0.2, id .. ": слишком сильно")
		moved = math.max(moved, math.abs(nod) + math.abs(look) + up + math.abs(tilt) + math.abs(turn))
		if t > 3 and t < 3.3 then print_ ..= string.format("%.3f %.3f %.3f|", nod, look, up + tilt + turn) end
	end
	assert(moved > 0.05, id .. ": стоит столбом")
	assert(not seen[print_], id .. ": поза как у другого")
	seen[print_] = true
end
assert(Show.close(0) == 0 and Show.close(8.3) == 1 and Show.close(10.2) == 0)
local shaken = 0
for t = 0, 14, 0.1 do shaken = math.max(shaken, Show.shake(t)) assert(Show.shake(t) >= 0) end
assert(shaken > 0.9 and Show.mark(0) == 1 and Show.mark(Show.FADE) == 0)
print("OK: вид битвы")
