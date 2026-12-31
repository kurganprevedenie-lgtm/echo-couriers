-- «Чистая езда»: когда прибавляются значки, где кружат, как падают. luau tests/streak.luau
local Level = require("../src/shared/Level") :: any
local Streak = require("../src/shared/Streak")
for _, id in Level.ids do
	local list = Streak.colors[id]
	assert(list and #list == #Streak.AT, id .. ": нужно пять цветов")
	for _, c in list do
		assert(#c == 3 and math.max(c[1], c[2], c[3]) >= 140, id .. ": значок не видно на тёмной дороге")
	end
end
local was = 0
for far = 0, 2000, 5 do
	local n = Streak.level(far, false)
	assert(n == was or n == was + 1, "сразу два значка")
	assert(Streak.level(far, true) == math.min(n, Streak.WEAK))
	was = n
end
assert(was == #Streak.AT and Streak.level(0, false) == 0)
for count = 1, 5 do
	for i = 1, count do
		for t = 0, 6, 0.1 do
			local x, y, z = Streak.orbit(Streak.slot(i, count), t * 0.2, i, t, false)
			local r = math.sqrt(x * x + z * z)
			assert(math.abs(r - Streak.RADIUS) < 1e-6 and y > 0.9 and y < 2.1, "закроет водителя или уйдёт в землю")
		end
	end
end
assert((Streak.pop(0)) < 0.1 and math.abs((Streak.pop(Streak.POP)) - 1) < 1e-6 and (Streak.pop(5)) == 1)
local most = 0
for age = 0, Streak.POP, 0.01 do
	most = math.max(most, (Streak.pop(age)))
end
assert(most > 1.02 and most < 1.3, "перелёт " .. most)
for i = 1, 5 do
	local x, y = Streak.fall(i, 0)
	assert(x == 0 and math.abs(y - 1.5) < 1e-6, "скачок в начале")
	for age = 0.01, Streak.FALL, 0.01 do
		local a, b, size = Streak.fall(i, age)
		assert(a >= x and math.abs(b - y) < 0.2 and b > 0.5 and b < 3.5 and size > 0 and size <= 1, "рывок")
		x, y = a, b
	end
	assert(select(3, Streak.fall(i, Streak.FALL)) < 0.05, "не растаял")
	for age = 0, 3, 0.05 do
		local h, soft = Streak.cheer(i, age, false), Streak.cheer(i, age, true)
		assert(h >= 0 and h <= 1.8 and soft <= h + 1e-9)
	end
end
assert(Streak.pace(0.6, false) > Streak.pace(9, false) and Streak.pace(0.6, true) < Streak.pace(9, false))
assert(select(2, Streak.wave(Streak.WAVE)) == 1)
print("streak OK")
