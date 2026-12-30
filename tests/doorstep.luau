-- Дверь и получатель у каждой точки доставки: luau tests/doorstep.luau
local Level = require("../src/shared/Level")
local Doorstep = require("../src/shared/Doorstep")
local walls, count = 0, 0
for _, id in Level.ids do
	Level.select(id)
	for i, r in Level.routes do
		local s = Doorstep.find(Level, i)
		local name = `{id} {i}`
		local far = math.sqrt((s.x - r.gx) ^ 2 + (s.z - r.gz) ^ 2)
		assert(far > 4 and far < 8, name .. ": получатель не у точки")
		assert(not Level.blocked(s.x, s.z, 1.2), name .. ": получатель в стене")
		assert(math.sqrt((s.doorX - r.gx) ^ 2 + (s.doorZ - r.gz) ^ 2) <= 10, name .. ": дверь далеко")
		assert((s.x - s.doorX) ^ 2 + (s.z - s.doorZ) ^ 2 > 6, name .. ": получатель внутри двери")
		-- Лицом к посылке и не спиной к камере
		assert(-math.sin(s.yaw) * (r.gx - s.x) - math.cos(s.yaw) * (r.gz - s.z) > 0, name .. ": стоит спиной")
		assert(-math.sin(s.doorYaw) * (r.gx - s.doorX) - math.cos(s.doorYaw) * (r.gz - s.doorZ) > 0, name .. ": дверь спиной")
		assert(s.doorZ <= r.gz + 0.1, name .. ": дверь не видно")
		count += 1
		walls += if s.wall then 1 else 0
	end
end
print(`OK: дверей {count}, из них в стене {walls}`)
