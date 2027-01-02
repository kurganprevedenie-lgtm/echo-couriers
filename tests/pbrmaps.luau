-- PBR-карты: бесшовные, одинаковые каждый раз, цвет не меняет краску. luau tests/pbrmaps.luau
local P = require("../src/shared/PbrMaps")
local N = 64
for name, kind in P.kinds do
	local m = P.bake(name, N, 1)
	local sum, low, high, edge, mid, up = 0, 255, 0, 0, 0, 0
	for y = 0, N - 1 do
		for x = 0, N - 1 do
			local o = (y * N + x) * 4
			local c = buffer.readu8(m.color, o + 1)
			sum += c
			low, high = math.min(low, c), math.max(high, c)
			up += buffer.readu8(m.normal, o + 2)
			assert(buffer.readu8(m.normal, o + 2) >= 127 and buffer.readu8(m.color, o + 3) == 255, name)
		end
		local a = buffer.readu8(m.color, y * N * 4 + 1)
		edge += math.abs(a - buffer.readu8(m.color, (y * N + N - 1) * 4 + 1))
		mid += math.abs(buffer.readu8(m.color, (y * N + 31) * 4 + 1) - buffer.readu8(m.color, (y * N + 32) * 4 + 1))
	end
	local mean = sum / N / N
	assert(mean > 150 and high - low > 12, `{name}: средний цвет {mean}, разброс {high - low}`)
	assert(name == "planks" or edge < mid * 3 + N * 4, `{name}: виден шов {edge} {mid}`)
	assert(up / N / N > 170, `{name}: рельеф слишком резкий {up / N / N}`)
	assert(kind.studs >= 4 and kind.studs <= 20)
	local again = P.bake(name, N, 1)
	assert(buffer.tostring(again.color) == buffer.tostring(m.color), name .. ": каждый раз разный")
	print(name, "яркость", math.floor(mean), "от", low, "до", high, "шов", edge, mid, "нормаль", math.floor(up / N / N))
end
print("OK: PBR-карты")
