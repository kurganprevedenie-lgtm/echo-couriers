-- Парад эхо: luau tests/parade.luau
local Parade = require("../src/shared/Parade")

-- Поездка по прямой из x0, z0 вправо со скоростью 30, crashes: когда врезался.
local function trip(x0, z0, seconds, crashes)
	local frames = {}
	for i = 0, seconds * 20 do table.insert(frames, { t = i / 20, x = x0 + i * 1.5, z = z0, yaw = 0 }) end
	return { frames = frames, crashes = crashes or {} }
end
local trips = {}
for i = 1, 8 do trips[i] = trip(-90, i * 20 - 90, 5 + i, if i == 4 then { 5 } else nil) end
trips[2].crashes = { 0.05, 2, 2.01 }

local plan = Parade.plan(trips)
assert(plan.length == 13 and plan.speed >= Parade.MIN_SPEED and plan.speed <= Parade.MAX_SPEED)
assert(plan.time > 5 and plan.time < 12, "парад слишком короткий или длинный: " .. plan.time)
assert(Parade.clock(plan, 0) == 0 and Parade.clock(plan, Parade.INTRO) == 0 and Parade.clock(plan, plan.time) == plan.length)

-- Планы идут подряд без дыр, один и тот же герой два раза подряд не показан.
local at, last = 0, nil
for i, shot in plan.shots do
	assert(math.abs(shot.from - at) < 1e-6 and shot.to > shot.from, "дыра между планами")
	assert(not shot.trip or shot.trip ~= last, "два одинаковых плана подряд")
	at, last = shot.to, shot.trip
	local now, index = Parade.shot(plan, (shot.from + shot.to) / 2)
	assert(now == shot and index == i)
end
assert(math.abs(at - plan.time) < 1e-6 and not plan.shots[1].trip and not plan.shots[#plan.shots].trip)
assert(Parade.shot(plan, 999) == plan.shots[#plan.shots])
local seen = false
for _, shot in plan.shots do
	for _, t in if shot.trip then trips[shot.trip].crashes else {} do
		seen = seen or (t >= Parade.clock(plan, shot.from) and t <= Parade.clock(plan, shot.to))
	end
end
assert(seen, "аварию не показали крупно")

-- Каждая авария случается ровно один раз при любом шаге кадра.
for _, step in { 0.016, 0.05, 0.4 } do
	local count, before = 0, 0
	for t = 0, plan.time + 0.5, step do
		local now = Parade.clock(plan, t)
		count += #Parade.crashed(trips, before, now)
		before = now
	end
	assert(count == 4, "аварий " .. count)
end

-- Крайности: одна короткая поездка, очень длинные поездки.
assert(#Parade.plan({ trip(0, 0, 1) }).shots == 5)
assert(Parade.plan({ trip(0, 0, 60), trip(0, 9, 50) }).speed == Parade.MAX_SPEED)
local words = function(n) return Parade.words(n, "авария", "аварии", "аварий") end
for n, text in { [0] = "0 аварий", [1] = "1 авария", [3] = "3 аварии", [5] = "5 аварий", [11] = "11 аварий", [12] = "12 аварий", [21] = "21 авария", [22] = "22 аварии" } do assert(words(n) == text, words(n)) end
print("OK: парад эхо")
