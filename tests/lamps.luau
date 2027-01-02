-- Фонарики у дорог: места и яркость. luau tests/lamps.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Lamps = require("../src/shared/Lamps")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	assert(Lamps.color[id], id .. ": нет цвета")
	local all = Decor.all()
	local list = Lamps.spots(all)
	for i, s in list do
		assert(s.n == i and s.x == s.x and s.z == s.z)
		assert(not Level.blocked(s.x, s.z, 0.8), id .. ": в стене")
		assert(not Decor.moving(s.x, s.z), id .. ": на пути поезда")
		for _, p in all.ways do
			assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 4.5 ^ 2, id .. ": на дороге")
		end
		for j = 1, i - 1 do
			assert((list[j].x - s.x) ^ 2 + (list[j].z - s.z) ^ 2 > 14 ^ 2, id .. ": два рядом")
		end
	end
	table.insert(line, `{id} {#list}`)
	assert(#list >= 10 and #list <= Lamps.MAX, id .. ": фонариков " .. #list)
end
assert(Lamps.power(0) == 0 and Lamps.power(1) == 1 and Lamps.power(0.4) > 0.3)
local front = Lamps.want(1, 28, 1, 99, 99)
local back = Lamps.want(1, 28, -1, 99, 99)
assert(front > 0.9 and back < 0.3, "вперёд светит дальше, чем назад")
assert(Lamps.want(0, 1, 1, 99, 99) == 0, "днём не горят")
local _, who = Lamps.want(1, 50, 1, 5, 99)
assert(who == "echo")
_, who = Lamps.want(1, 50, 1, 5, 10)
assert(who == "goal")
_, who = Lamps.want(1, 3, 1, 5, 99)
assert(who == "road", "рядом с машиной свет её")
local up, down = Lamps.step(0, 1, 0.1), 1 - Lamps.step(1, 0, 0.1)
assert(up > down * 3, "гаснет медленнее")
assert(Lamps.step(0.5, 0.51, 1) == 0.51 and Lamps.step(0.5, 0.49, 1) == 0.49)
assert(Lamps.wave(62, 0.5) == 0 and Lamps.wave(62, 1.05) > 0.9 and Lamps.wave(10, 9) == 0 and Lamps.wave(0, -1) == 0)
assert(Lamps.hit(5, 0.45, false) < 0.3 and Lamps.hit(5, 0.45, true) > 0.65 and Lamps.hit(50, 0.45, false) == 1 and Lamps.hit(5, 2, false) == 1)
print("lamps OK", table.concat(line, ", "))
