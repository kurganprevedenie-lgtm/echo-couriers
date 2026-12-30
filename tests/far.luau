-- Дали стоят за краем карты, не залезают друг на друга и на дорогу. luau tests/far.luau
local Level = require("../src/shared/Level")
local Far = require("../src/shared/Far")
for _, id in Level.ids do
	local map = assert(Far.maps[id], id .. ": нет далей")
	local half = Level.sizeOf(id) / 2
	assert(#map.items >= 5 and #map.items <= 15, id .. ": предметов " .. #map.items)
	local seen = {}
	for n, a in map.items do
		local reach = assert(Far.REACH[a.kind], a.kind) * a.size
		seen[a.kind] = true
		local sight = if a.side == "N" then 48 elseif a.side == "S" then 26 else 45
		assert(a.out <= sight or map.ground < -50, `{id} {n} {a.kind}: из машины не видно`)
		assert(a.out - (if a.kind == "road" then 4 else reach) >= -0.5 or (a.y or 0) + map.ground < -8 and a.out - reach > -30, `{id} {n} {a.kind}: залез на карту, {a.out - reach}`)
		for t = 0, 60, 3 do
			local x, z, face = Far.place(a, half, t)
			assert(math.max(math.abs(x), math.abs(z)) >= half + a.out - (if a.go and a.go[3] then a.go[1] else 0) - 0.01 and math.abs(face) <= 1)
			for m, b in map.items do
				if m > n and not a.go and not b.go and a.kind ~= "road" and b.kind ~= "road" and a.kind ~= "nebula" and b.kind ~= "nebula" then
					local bx, bz = Far.place(b, half, t)
					local gap = math.sqrt((x - bx) ^ 2 + (z - bz) ^ 2)
					local need = (reach + Far.REACH[b.kind] * b.size) * 0.75
					assert(gap > need, `{id}: {n} {a.kind} и {m} {b.kind} стоят друг на друге, {gap} из {need}`)
				end
			end
		end
		local sx, sz = Far.shift(a, half, half)
		assert(math.abs(sx) + math.abs(sz) < half * 0.13)
	end
	local kinds = 0
	for _ in seen do kinds += 1 end
	assert(kinds >= 3, id .. ": мало разного")
end
print("OK: дали")
