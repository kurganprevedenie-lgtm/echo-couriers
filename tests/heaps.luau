-- Кучки у обочин: места, полёт кусочков, сборка обратно. luau tests/heaps.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Lamps = require("../src/shared/Lamps")
local Wind = require("../src/shared/Wind")
local Heaps = require("../src/shared/Heaps")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	assert(Heaps.maps[id], id .. ": нет кучки")
	local all = Decor.all()
	local list, lamps, toys = Heaps.spots(all), Lamps.spots(all), Wind.spots(all)
	for i, s in list do
		assert(s.n == i and not Level.blocked(s.x, s.z, 1.4) and not Decor.moving(s.x, s.z), id .. ": не на месте")
		for _, p in all.ways do
			assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 4.9 ^ 2, id .. ": на дороге")
		end
		for _, other in { lamps, toys } do
			for _, l in other do
				assert((l.x - s.x) ^ 2 + (l.z - s.z) ^ 2 > 4.4 ^ 2, id .. ": в фонарике или вертушке")
			end
		end
	end
	table.insert(line, `{id} {#list}`)
	assert(#list >= 4 and #list <= Heaps.MAX, id .. ": кучек " .. #list)
	-- в стену и в пропасть не летит
	for _, s in list do
		for a = 0, 6, 0.5 do
			local dx, dz = math.cos(a), math.sin(a)
			local room = Heaps.room(s.x, s.z, dx, dz)
			assert(room >= 0.25 and room <= 1 and (room < 1 or not Level.blocked(s.x + dx * 5, s.z + dz * 5, 0.4)), id)
		end
	end
	local secret = Heaps.secret(id, #list)
	assert(secret >= 1 and secret <= #list)
end
-- медленная и далёкая машина кучку не трогает, быстрая рядом раскидывает
assert(Heaps.hit(5, 0.1) == 0 and Heaps.hit(9, 1) == 0 and Heaps.hit(5, 1) == 1 and Heaps.hit(5, 1) > Heaps.hit(5, 0.5))
-- летит прочь от машины, даже если она едет прямо на кучку или от неё
for a = 0, 6.2, 0.3 do
	local x, z = Heaps.aim(4, 0, math.cos(a) * 20, math.sin(a) * 20)
	assert(math.abs(x * x + z * z - 1) < 1e-6 and x > 0, "под колёса")
end
-- каждый кусочек летит без скачков, не проваливается и ложится; мокрое летит ниже сухого, в спокойном режиме ниже
for _, kind in { "drop", "flutter", "bounce", "float" } :: { any } do
	local top = {}
	for mode, throw in { { dx = 1, dz = 0, force = 1, wet = false, calm = false }, { dx = 1, dz = 0, force = 1, wet = true, calm = false }, { dx = 1, dz = 0, force = 1, wet = false, calm = true } } do
		top[mode] = 0
		for i = 1, Heaps.PIECES do
			local x0, y0, z0 = Heaps.rest(3, i)
			local x, y, z = Heaps.fly(kind, 3, i, 0, throw)
			assert(math.abs(x - x0) + math.abs(y - y0) + math.abs(z - z0) < 1e-6, "скачок в начале")
			for age = 0.01, 5, 0.01 do
				local a, b, c, _, roll = Heaps.fly(kind, 3, i, age, throw)
				assert((a - x) ^ 2 + (b - y) ^ 2 + (c - z) ^ 2 < 0.5 ^ 2, kind .. ": рывок")
				assert(b > 0.1 and b < 8 and a * a + c * c < 10 ^ 2 and roll == roll, kind .. ": улетел")
				x, y, z = a, b, c
				top[mode] = math.max(top[mode], b)
			end
			assert(y < 0.3, kind .. ": завис")
			local a, b, c = Heaps.fly(kind, 3, i, 9, throw)
			assert(math.abs(a - x) + math.abs(b - y) + math.abs(c - z) < 1e-6, kind .. ": ползёт")
		end
	end
	assert(top[2] < top[1] and top[3] < top[1], kind)
end
for i = 1, Heaps.PIECES do
	assert((Heaps.back(i, 0)) == 0 and (Heaps.back(i, Heaps.BACK)) == 1, "не собралась")
end
assert(Heaps.stir(12, 0.3, 1) > 0 and Heaps.stir(2, 0.3, 1) == 0 and Heaps.stir(12, 0.3, 0.2) == 0)
assert(Heaps.peek(0) == nil and Heaps.peek(Heaps.PEEK + 0.1) == nil and Heaps.peek(1) :: number > -0.1)
local was = Heaps.peek(0.16) :: number
for age = 0.17, Heaps.PEEK - 0.01, 0.01 do
	local now = Heaps.peek(age) :: number
	assert(math.abs(now - was) < 0.25 and now < 2, "дёргается")
	was = now
end
print("heaps OK", table.concat(line, ", "))
