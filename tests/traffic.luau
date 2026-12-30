-- Транспорт вдали: за краем карты, без рывков, видно из машины. luau tests/traffic.luau
local Level = require("../src/shared/Level")
local Traffic = require("../src/shared/Traffic")
local lanes = 0
for _, id in Level.ids do
	local half = Level.sizeOf(id) / 2
	local list = assert(Traffic.maps[id], id .. ": нет транспорта")
	for _, lane in list do
		lanes += 1
		assert(lane.out <= 40 and lane.cars >= 1, id)
		local whole, ran = lane.run + lane.stop + lane.wait, 0
		for car = 0, lane.cars - 1 do
			local px, pz, pgrow
			for t = 0, whole * 2, 0.05 do
				local x, z, yaw, grow = Traffic.place(lane, half, car, t)
				assert(x == x and yaw == yaw and grow >= 0 and grow <= 1, id .. ": не число")
				if lane.ring then
					assert(math.abs(math.sqrt(x * x + z * z) - lane.ring) < 0.01 and lane.ring > half + 4)
				else
					assert(math.max(math.abs(x), math.abs(z)) >= half + 1, id .. ": заехал на карту")
				end
				if px and grow > 0.02 and pgrow > 0.02 then
					local dx, dz = x - px, z - pz
					local d = math.sqrt(dx * dx + dz * dz)
					assert(d < 3, `{id} {lane.kind}: прыгнул на {d}`)
					ran += d
					if d > 0.05 then -- едет носом вперёд
						assert((-math.sin(yaw) * dx - math.cos(yaw) * dz) / d > 0.99, `{id} {lane.kind}: едет задом`)
					end
				end
				px, pz, pgrow = x, z, grow
			end
		end
		assert(lane.at or ran > half, id .. ": стоит")
	end
end
print("OK: транспорт вдали, линий " .. lanes)
