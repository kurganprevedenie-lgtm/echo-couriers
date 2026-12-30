-- Живые лица: luau tests/face.luau
local Face = require("../src/shared/Face")
local Level = require("../src/shared/Level")

for seed = 1, 8 do
	local shut, blinks, was, longest, run = 0, 0, false, 0, 0
	for i = 0, 6000 do
		local t = i / 100
		local closed = Face.blink(t, seed)
		if closed then shut += 1 run += 1 longest = math.max(longest, run) else run = 0 end
		if closed and not was then blinks += 1 end
		was = closed
		local look = Face.look(t, seed)
		assert(look >= -1 and look <= 1, "глаза убежали")
	end
	assert(blinks >= 18 and blinks <= 32, "моргает слишком часто или редко: " .. blinks)
	assert(shut / 6000 < 0.08 and longest <= 14, "глаза закрыты слишком долго")
end

assert(Face.letters(0, 0.3, 20) == 0 and Face.letters(99, 0.3, 20) == 20)
local moved = false
for i = 0, 300 do
	local t = i / 100
	local open = Face.talk(t, 0.3, 20)
	assert(open >= 0 and open <= 1)
	moved = moved or open > 0.8
	assert(open == 0 or t <= 0.3 + 20 / Face.SPEED, "говорит молча")
end
assert(moved, "рот не открывается")

-- Любая фраза успевает появиться до слов о поездке (REMARK в Cutscene.luau).
for _, id in Level.ids do
	for _, r in Level.routesOf(id) do
		assert(0.3 + utf8.len(r.after) / Face.SPEED < 3, r.id .. ": фраза слишком длинная")
	end
end
print("OK: живые лица")
