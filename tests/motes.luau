-- Частицы в воздухе: у каждой карты есть свои, и их в меру. luau tests/motes.luau
local Motes = require("../src/shared/Motes")
local Level = require("../src/shared/Level")
for _, id in Level.ids do
	local list = assert(Motes.maps[id], id .. ": новой карте нужна строка в Motes.luau")
	local alive = 0
	for _, m in list do
		alive += m.rate * m.life
		assert((m.look == "spark" or m.look == "smoke") and m.high > m.low and m.low >= 0 and #m.color == 2)
		assert(m.look == "spark" and m.size < 1 or m.see >= 0.88, id .. ": закрывает дорогу")
		assert(Motes.rate(m, true, false) < m.rate / 2 and Motes.rate(m, false, true) < m.rate)
	end
	assert(alive > 20 and alive < 260, `{id}: сразу в воздухе {alive}`)
end
print("OK: частицы в воздухе")
