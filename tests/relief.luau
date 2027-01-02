-- Рельеф: не заходит на карту, не закрывает предметы вдали, не слишком высокий. luau tests/relief.luau
local Relief = require("../src/shared/Relief")
local Level = require("../src/shared/Level")
local count = 0
for id, land in Relief.maps do
	count += 1
	Level.select(id)
	local half = Level.size / 2
	local keep = Relief.keep(id, half)
	local top, free, slope, last = 0, 0, 0, 0
	local field = Relief.field(id, half, {})
	local reach = field.reach
	for x = -reach, reach, 4 do
		last = 0
		for z = -reach, reach, 4 do
			local near = 1e9
			for _, o in keep do
				near = math.min(near, math.sqrt((x - o[1]) ^ 2 + (z - o[2]) ^ 2) - o[3])
			end
			local gap = field.gap[(x + reach) / 4 * field.n + (z + reach) / 4 + 1]
			assert(gap == 99 or gap < math.max(near, 0) * 1.5 + 3 and gap > math.max(near, 0) - 3, `{id}: расстояние {gap} вместо {near}`)
			local h = Relief.height(land, half, x, z, gap)
			assert(h == h and h >= 0 and h <= land.high, id .. ": высота " .. h)
			if Relief.edge(land, half, x, z) < 4 or gap < 1 then
				assert(h == 0, `{id}: холм на карте или на предмете {x} {z}`)
			end
			if Relief.edge(land, half, x, z) >= Relief.OUT - 2 then
				assert(h < 0.01, id .. ": обрыв на внешнем краю")
			end
			if h > 2 then free += 1 end
			top, slope, last = math.max(top, h), math.max(slope, math.abs(h - last) / 4), h
		end
	end
	assert(top > land.high * 0.45 and free > 250, `{id}: рельефа почти нет, {top} {free}`)
	assert(slope < 3.2, id .. ": обрыв " .. slope)
	assert(land.colors[land.flat] and land.colors[land.steep] and land.colors[land.top], id .. ": нет цвета")
	print(id, "высота", math.floor(top * 10) / 10, "клеток", free, "уклон", math.floor(slope * 100) / 100)
end
assert(count >= 6)
print("OK: рельеф")
