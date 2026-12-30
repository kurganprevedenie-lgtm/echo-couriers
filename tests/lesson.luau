-- Подсказки первых поездок: luau tests/lesson.luau
local Lesson = require("../src/shared/Lesson")
local Rules = require("../src/shared/PetRules")

local function moment(state, route, more)
	local m = { state = state, route = route, race = false, touch = false, turning = false, dashing = false, hit = false }
	for k, v in more or {} do m[k] = v end
	return m
end

-- Кто новичок.
local p = Rules.new()
local function view() return { saves = true, stored = true, trips = p.trips, opened = p.opened, free = 3 } end
assert(Lesson.newcomer(view()) and not Lesson.newcomer(nil))
assert(not Lesson.newcomer({ saves = true, stored = false, trips = 0, opened = 0 }), "без сохранения не знаем, новичок ли")
p.trips = Lesson.TRIPS
assert(not Lesson.newcomer(view()))
assert(not Lesson.newcomer({ saves = true, stored = true, trips = 0, opened = 5 }), "старый игрок с питомцами не новичок")
assert(Rules.repair({ coins = 5 }).trips == 0, "старое сохранение без trips не ломается")

-- Первая поездка: старт, поворот, тишина. Батарея не тратится до доставки.
assert(not require("../src/shared/Config").TestNewcomer, "TestNewcomer забыли выключить")
local l = Lesson.new(true)
assert(Lesson.update(l, moment("ready", 1), 0.1) == "go" and Lesson.freeTime(l, 1, false))
assert(not Lesson.freeTime(l, 1, true), "в гонке время идёт у всех одинаково")
assert(Lesson.update(l, moment("drive", 1), 0.1) == "turn")
for _ = 1, 10 do Lesson.update(l, moment("drive", 1, { turning = true }), 0.1) end
assert(Lesson.update(l, moment("drive", 1), 0.1) == nil, "поворот освоен, подсказка лишняя")
assert(Lesson.update(l, moment("ready", 1), 0.1) == nil, "старт второй раз не объясняем")
Lesson.delivered(l)
assert(not Lesson.freeTime(l, 1, false), "бесплатное время только один раз")

-- Вторая: про эхо, потом удар прерывает и дочитывается до конца.
assert(Lesson.update(l, moment("cheer", 1), 0.1) == nil)
assert(Lesson.update(l, moment("ready", 2), 0.1) == "echo")
assert(Lesson.update(l, moment("drive", 2), 0.1) == "goal")
assert(Lesson.update(l, moment("drive", 2, { hit = true }), 0.1) == "hit")
assert(Lesson.update(l, moment("drive", 2), 0.1) == "hit")
for _ = 1, 30 do Lesson.update(l, moment("drive", 2), 0.1) end
assert(l.done.hit and Lesson.update(l, moment("drive", 2, { hit = true }), 0.1) ~= "hit")
for _ = 1, 40 do Lesson.update(l, moment("drive", 2), 0.1) end
assert(Lesson.update(l, moment("drive", 2), 0.1) == nil, "подсказка не висит вечно")

-- Третья: приглашение к сундуку, кружок, рывок. На телефоне вместо рывка тормоз.
assert(Lesson.invites(l, view(), 3, "ready", false))
assert(not Lesson.invites(l, view(), 2, "ready", false) and not Lesson.invites(l, view(), 3, "drive", false))
assert(Lesson.invites(l, view(), 4, "ready", false), "уехал слишком быстро: позовём перед следующей поездкой")
assert(not Lesson.invites(l, view(), 3, "ready", true) and not Lesson.invites(l, nil, 3, "ready", false))
assert(not Lesson.invites(l, { free = 0, opened = 0 }, 3, "ready", false), "нечего открывать: не зовём")
l.done.invite = true
assert(not Lesson.invites(l, view(), 3, "ready", false), "зовём один раз")
assert(Lesson.update(l, moment("ready", 3), 0.1) == "cell")
assert(Lesson.update(l, moment("drive", 3, { touch = true }), 0.1) == "brake")
assert(Lesson.update(l, moment("drive", 3), 0.1) == "dash")
Lesson.update(l, moment("drive", 3, { dashing = true }), 0.1)
assert(Lesson.update(l, moment("drive", 3), 0.1) == nil)
assert(Lesson.update(l, moment("ready", 4), 0.1) == "trick" and Lesson.update(l, moment("drive", 4), 0.1) == nil)
assert(Lesson.update(l, moment("ready", 5), 0.1) == nil, "про трюк говорим один раз")

-- Опытному игроку один раз про трюк, во второй поездке. Уже сделал трюк или гонка: ничего.
l = Lesson.new(false)
assert(Lesson.update(l, moment("ready", 1), 0.1) == nil and Lesson.update(l, moment("ready", 2, { race = true }), 0.1) == nil)
assert(Lesson.update(l, moment("ready", 2), 0.1) == "trick" and Lesson.update(l, moment("drive", 2), 0.1) == nil and Lesson.update(l, moment("ready", 3), 0.1) == nil)
l = Lesson.new(false)
l.done.trick = true
for route = 1, 8 do for _, state in { "ready", "drive" } do assert(Lesson.update(l, moment(state, route, { hit = true }), 0.1) == nil) end end
assert(not Lesson.freeTime(l, 1, false) and not Lesson.invites(l, view(), 3, "ready", false))
assert(Lesson.update(Lesson.new(true), moment("drive", 1, { race = true }), 0.1) == nil)
print("OK: подсказки первых поездок")
