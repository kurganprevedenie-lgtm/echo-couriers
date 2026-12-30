-- «Смена дня»: luau tests/twist.luau
local Twist = require("../src/shared/Twist")
local Level = require("../src/shared/Level")
local Driving = require("../src/shared/Driving")
local PetRules = require("../src/shared/PetRules")
local Quests = require("../src/shared/Quests")
local Stars = require("../src/shared/Stars")

-- Каждый день карта и правило есть, соседние дни разные, карта та же, что в задании дня.
local seen, count, before = {}, 0, ""
for day = 20800, 20800 + 60 do
	local map, rule = Twist.pick(day, Level.ids)
	assert(table.find(Level.ids, map) and rule.name ~= "" and rule.hint ~= "")
	assert(Quests.list(day)[2].map == map, "карта не из задания дня")
	assert(map .. rule.id ~= before and not (map == "iceport" and rule.id == "ice"))
	before = map .. rule.id
	if not seen[before] then seen[before] = true count += 1 end
end
assert(count > 40, "мало разных смен: " .. count)

-- Прыжки плавные и по очереди: никто не висит, оба вместе не прыгают.
local free = 0
for i = 0, 2400 do
	local t = i / 100
	local a, b = Twist.height("hops", t, false), Twist.height("hops", t, true)
	assert(a >= 0 and b >= 0 and math.min(a, b) < 1e-9 and math.max(a, b) < 5.001)
	assert(math.abs(a - Twist.height("hops", t + 0.01, false)) < 0.3, "прыжок рывком")
	free += if Twist.apart("hops", t) then 1 else 0
end
assert(free > 1500 and free < 2200, "эхо или всегда, или никогда не мешает: " .. free)
assert(Twist.height(nil, 0.6, false) == 0 and not Twist.apart(nil, 0.6) and Twist.speed(nil) == 1)

-- Правила правда меняют езду, а без правила всё прежнее.
local function run(rule: string?): (number, number)
	Level.select("dock")
	Level.twist = rule
	local car: Driving.Body = { x = 0, z = 88, yaw = 0, speed = 0 }
	for i = 1, 66 do
		Level.tick(i / 60)
		Driving.step(car, if i > 36 then 1 else 0, false, 1 / 60)
	end
	return car.x, car.z
end
local function top(rule: string?): number
	Level.select("dock")
	Level.twist = rule
	local car: Driving.Body = { x = 88, z = 88, yaw = 0, speed = 0 }
	for _ = 1, 120 do Driving.step(car, 0, false, 1 / 60) end
	return car.speed
end
assert(top("turbo") > top(nil) * 1.2 and top("ice") == top(nil), "турбо не действует")
assert(math.abs(run("ice") - run(nil)) > 1, "каток не скользит")
Level.twist = "hops"
Level.tick(0.6)
assert(not Driving.hitEcho({ x = 0, z = 75, yaw = 0, speed = 10 }, 1, 75, 0), "задел прыгающее эхо")
Level.tick(0)
assert(Driving.hitEcho({ x = 0, z = 75, yaw = 0, speed = 10 }, 1, 75, 0), "на земле эхо должно быть твёрдым")
Level.select("dock")
assert(Level.twist == nil, "правило осталось на следующей карте")
local frames = { { t = 0, x = 0, z = 0, yaw = 0 }, { t = 2, x = 10, z = 0, yaw = 0 } }
assert(Twist.sample("back", frames, 0) == 10 and Twist.sample("back", frames, 5) == 0 and Twist.sample(nil, frames, 0) == 0)

-- Награда: один раз в день, рекорд только лучше, каждый седьмой раз ключ, пропуски не вредят.
local p = Twist.new()
local r = Twist.finish(p, 100, 70.04, 90)
assert(r.first and r.record and r.coins == 100 and r.spins == 1 and r.keys == 0 and p.time == 70)
r = Twist.finish(p, 100, 75, 90)
assert(not r.first and not r.record and r.coins == 0 and p.time == 70)
r = Twist.finish(p, 100, 60, 90)
assert(r.record and r.before == 70 and r.coins == 0 and p.days == 1)
for day = 1, 6 do r = Twist.finish(p, 100 + day * 3, 95, 90) assert(r.first and not r.record) end
assert(r.keys == 1 and p.days == 7, "нет ключа за седьмую смену")
Twist.roll(p, 50)
assert(p.day == 118, "день пошёл назад")
assert(Twist.repair("ой").days == 0 and Twist.repair({ day = 0 / 0, days = 3, time = -1 }).days == 3)
assert(PetRules.repair({ coins = 5 }).twist.days == 0 and PetRules.repair({ twist = { day = 7, time = 50, days = 2 } }).twist.days == 2, "старое сохранение")

-- В турбо сервер верит чуть более быстрой езде, но не чему угодно.
local quick = Stars.fastest("dock", 1) / 1.1
assert(not Stars.honest("dock", 1, { time = quick, crashes = 0 }) and Stars.honest("dock", 1, { time = quick, crashes = 0 }, nil, Twist.TURBO))
print("OK: смена дня")
