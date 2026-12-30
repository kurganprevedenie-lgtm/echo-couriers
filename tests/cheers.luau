-- Танцы после доставки: luau tests/cheers.luau
local Cheers = require("../src/shared/Cheers")
local Level = require("../src/shared/Level")
for style = 1, #Cheers.styles do
	local up, pitch, roll = Cheers.pose(style, 0)
	assert(up == 0 and pitch == 0 and roll == 0, "танец начинается рывком")
	local moved = 0
	for i = 1, 600 do
		local a, b, c = Cheers.pose(style, i / 60)
		assert(a >= 0 and a < 3 and math.abs(b) < 0.4 and math.abs(c) < 0.4, "слишком сильно")
		assert(math.abs(a - up) < 0.45 and math.abs(b - pitch) < 0.08 and math.abs(c - roll) < 0.08, `танец {style} дёргается`)
		moved += math.abs(a - up) + math.abs(b - pitch) + math.abs(c - roll)
		up, pitch, roll = a, b, c
	end
	assert(moved > 5, "танец почти не виден")
end
local used = {}
for id in Level.couriers do
	local style = Cheers.of(id)
	assert(style == Cheers.of(id) and Cheers.styles[style])
	used[style] = (used[style] or 0) + 1
end
for style = 1, #Cheers.styles do assert((used[style] or 0) > 8, "танец почти ни у кого: " .. style) end
assert(Cheers.styles[Cheers.of(nil)] and Cheers.styles[Cheers.of("")])
print("OK: танцы после доставки")
