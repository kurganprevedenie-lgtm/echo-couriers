-- Гонка на вид: luau tests/raceshow.luau
local Level = require("../src/shared/Level")
local Show = require("../src/shared/RaceShow")
local info = {}
for _, id in Level.ids do
	Level.select(id)
	local look = Show.maps[id]
	assert(look and #look.a == 3 and #look.b == 3, id .. ": нет цветов ворот")
	for name, p in { gate = Show.gate(), tape = Show.tape() } do
		assert(p.wide >= 3.5 and p.wide <= 7 and not Level.blocked(p.x, p.z, 1), `{id}: {name} в стене`)
	end
	local last, tape = Level.routes[#Level.routes], Show.tape()
	local far = math.sqrt((tape.x - last.gx) ^ 2 + (tape.z - last.gz) ^ 2)
	assert(far > 3 and far < 16, `{id}: лента далеко от двери {far}`)
	local total = 0
	for index = 1, #Level.routes, 5 do
		local turns = Show.turns(index)
		total += #turns
		for _, t in turns do
			assert(not Level.blocked(t.x, t.z, 0.7), id .. ": флажок в стене")
			for _, p in Show.path(index) do assert((p[1] - t.x) ^ 2 + (p[2] - t.z) ^ 2 > 3, id .. ": флажок на дороге") end
		end
	end
	local stands = Show.stands()
	assert(#stands >= 2, id .. ": нет трибун")
	table.insert(info, `{id} {total}/{#stands}`)
end
-- Обгон слева и справа, вдалеке ничего
local side, was = 0, 0
for z = -10, 10 do local s s, was = Show.pass(was, 3, z, 0) side += s end
assert(side == 1, "обогнал: " .. side)
side, was = 0, 0
for z = 10, -10, -1 do local s s, was = Show.pass(was, -3, z, 0) side += s end
assert(side == -1 and Show.pass(1, 30, 0, 0) == 0)
assert(Show.outside(60, 0) and not Show.outside(20, 10))
for p = 1, 4 do assert(Show.rise(p, 0) == 0 and Show.rise(p, 5) == 1) end
for n = 1, 40 do for t = 0, 9, 0.3 do local _, y = Show.paper(n, t) assert(y >= 0 and y <= 15) end end
print("raceshow OK", table.concat(info, " "))
