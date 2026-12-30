-- Переезд: ворота открыты вовремя, кольцо проходит в дороге, частицы не вылетают. luau tests/travelplan.luau
local Level = require("../src/shared/Level")
local Plan = require("../src/shared/TravelPlan")
for _, id in Level.ids do
	local air = assert(Plan.air[id], "нет погоды в пути для карты " .. id)
	for i = 1, 30 do
		for t = 0, 12, 0.7 do
			local x, y, z = Plan.drop(i, t, air[3], air[4])
			assert(math.abs(x) <= 36 and y >= -6 and y <= 28 and z >= -5 and z <= 17)
		end
	end
end
assert(Plan.gate(0, false) == 0 and Plan.gate(Plan.LEAVE, false) == 1, "уехали в закрытые ворота")
assert(Plan.gate(Plan.ARRIVE, true) == 0 and Plan.gate(Plan.FINISH - 1, true) == 1)
assert(Plan.ring(Plan.RING) == 0 and Plan.ring(Plan.ROAD) > 60, "кольцо появляется на глазах")
assert(Plan.RING > Plan.ROAD + 1 and Plan.RING < Plan.ARRIVE - 0.5)
assert(Plan.old(Plan.ROAD) == 1 and Plan.old(Plan.ARRIVE) == 0)
assert(Plan.title(Plan.ARRIVE) == 0 and Plan.title(10.5) == 1 and Plan.title(Plan.FINISH) == 0)
for t = 5, 8, 0.1 do
	local n = 0
	for i = 1, 8 do
		if Plan.wave(i, t) > 1.3 then n += 1 end
	end
	assert(n >= 1 and n < 8, "машут все разом или никто: " .. n)
end
print("OK: переезд")
