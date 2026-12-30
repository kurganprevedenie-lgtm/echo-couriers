-- Время суток: у каждой карты своё, вечер не делает дорогу невидимой. luau tests/daylight.luau
local Level = require("../src/shared/Level")
local Daylight = require("../src/shared/Daylight")
for _, id in Level.ids do
	assert(Daylight.DAYS[id], id .. ": нет строки в Daylight")
	local before = Daylight.dark(id, 0)
	local way = Daylight.dark(id, 1) - before
	for i = 0, 10 do
		local part = i / 10
		local dark = Daylight.dark(id, part)
		assert(dark >= 0 and dark <= 1 and (dark - before) * way >= 0, id .. ": темнота скачет")
		before = dark
		local r, g, b = Daylight.tint(id, part)
		assert(math.min(r, g, b) >= 0.75 and math.max(r, g, b) <= 1.2, id .. ": слишком темно или ярко")
		local hour = Daylight.hour(id, 9, part)
		assert(hour >= 0 and hour < 24)
	end
	assert(Daylight.hour(id, 9, 0) == 9)
end
print("OK: время суток")
