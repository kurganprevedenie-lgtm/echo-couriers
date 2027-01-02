-- Сетки воды: не выходят из реки, смотрят лицом вверх, волны не заливают берег. luau tests/ocean.luau
local Ocean = require("../src/shared/Ocean")
local Waters = require("../src/shared/Waters")
local Level = require("../src/shared/Level")
local function check(name: string, patch)
	for _, f in patch.faces do
		local a, b, c = patch.points[f[1]], patch.points[f[2]], patch.points[f[3]]
		assert((b.z - a.z) * (c.x - a.x) - (b.x - a.x) * (c.z - a.z) > 0, name .. ": треугольник лицом вниз")
	end
	assert(#patch.points < 1200, name .. ": точек " .. #patch.points)
end
local wet = 0
for _, id in Level.ids do
	Level.select(id)
	local list, bodies, points = Ocean.patches(id), Waters.of(id), 0
	for _, patch in list do
		wet += 1
		points += #patch.points
		check(id, patch)
		for _, p in patch.points do
			local inside = false
			for _, b in bodies do
				inside = inside or Waters.inside(b, p.x, p.z, -1.6)
			end
			assert(inside and p.bank >= 0 and p.bank <= 1, `{id}: точка вне воды {p.x} {p.z}`)
			for t = 0, 30, 7 do
				local dx, y, dz = Ocean.move(false, Ocean.rise[id], p.bank, p.x, p.z, t)
				assert(y >= Ocean.LIFT - 1e-6 and y < 0.46 and math.abs(dx) + math.abs(dz) < 2, `{id}: волна {y} {dx} {dz}`)
			end
		end
	end
	local water = 0
	for _, b in bodies do
		if b.kind == "water" then
			water += 1
			assert(Ocean.level(id, b, b.x, b.z, 3) > b.y)
		end
	end
	assert((water > 0) == (#list > 0) and points < 1500, `{id}: сеток {#list}, точек {points}`)
	assert((water == 0 and not Waters.sea[id]) or Ocean.deep[id] and Ocean.shoal[id], id .. ": нет цвета воды")
	assert((Ocean.seas[id] ~= nil) == (Waters.sea[id] ~= nil))
	if Ocean.seas[id] then
		local half = Level.size / 2
		for n = 1, 2000 do
			local x = n * 7.7 % (half * 2 + 120) - half - 60
			local y = Ocean.seaLevel(id, half, x, half + n % 60, n)
			assert(y > Ocean.seas[id].base and y < 0.6, id .. ": море " .. y)
			if math.max(math.abs(x) - half, n % 60) < 5 then
				assert(y < -0.2, id .. ": заливает берег " .. y)
			end
		end
	end
end
check("море", Ocean.net())
assert(wet >= 9)
print("OK: сетки воды")
