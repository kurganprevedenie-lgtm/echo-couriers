-- Износ земли и мелочи: у стен, не под домами и не посреди дороги. luau tests/ground.luau
local Ground = require("../src/shared/Ground")
local Level = require("../src/shared/Level")
for _, id in Level.ids do
	Level.select(id)
	assert(Ground.maps[id], id .. ": новой карте нужна строка в Ground.luau")
	local f = Ground.field()
	local bits = Ground.litter(f)
	assert(#bits > 120 and #bits < 9000, `{id}: мелочей {#bits}`)
	for _, b in bits do
		assert(not Level.blocked(b.x, b.z, 0), `{id}: {b.kind} в стене {b.x} {b.z}`)
		assert(Level.blocked(b.x, b.z, 5.5), `{id}: {b.kind} посреди дороги {b.x} {b.z}`)
	end
	local N = 96
	local px = Ground.paint(f, N, 1)
	local sum, top, near, far, nn, nf = 0, 0, 0, 0, 0, 0
	for y = 0, N - 1 do
		for x = 0, N - 1 do
			local a = buffer.readu8(px, (y * N + x) * 4 + 3)
			sum += a
			top = math.max(top, a)
			local gap = Ground.gap(f, (x + 0.5) / N * f.half * 2 - f.half, (y + 0.5) / N * f.half * 2 - f.half)
			if gap > 0 and gap < 2 then near += a nn += 1 elseif gap > 8 then far += a nf += 1 end
		end
	end
	assert(sum / N / N < 90 and top <= 204 and near / nn > far / math.max(nf, 1), `{id}: грязь {sum / N / N} {top} {near / nn} {far / math.max(nf, 1)}`)
	print(id, "мелочей", #bits, "грязь в среднем", math.floor(sum / N / N), "у стен", math.floor(near / nn), "на дороге", math.floor(far / math.max(nf, 1)))
end
print("OK: износ земли")
