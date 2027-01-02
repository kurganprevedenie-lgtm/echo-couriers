-- Ветер: места вертушек, порывы, ветерок от машины. luau tests/wind.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Lamps = require("../src/shared/Lamps")
local Wind = require("../src/shared/Wind")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	local air = Wind.maps[id]
	assert(air and air.power > 0 and air.power <= 1, id .. ": нет ветра")
	local all = Decor.all()
	local list, lamps = Wind.spots(all), Lamps.spots(all)
	for i, s in list do
		assert(s.n == i and not Level.blocked(s.x, s.z, 1.6) and not Decor.moving(s.x, s.z), id .. ": не на месте")
		for _, p in all.ways do
			assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 5.9 ^ 2, id .. ": на дороге")
		end
		for _, l in lamps do
			assert((l.x - s.x) ^ 2 + (l.z - s.z) ^ 2 > 4.9 ^ 2, id .. ": в фонарике")
		end
	end
	table.insert(line, `{id} {#list}`)
	assert(#list >= 5 and #list <= Wind.MAX, id .. ": вертушек " .. #list)
	-- за один круг бывает и тихо, и ветрено, значение всегда от 0 до 1
	local low, high = 1, 0
	for t = 0, Wind.EVERY, 0.05 do
		local v = Wind.at(air, 20, -30, t, false)
		assert(v >= 0 and v <= 1)
		low, high = math.min(low, v), math.max(high, v)
	end
	assert(low < 0.25 and high > air.power * 0.9, id .. ": порыв не чувствуется")
end
-- порыв приходит сначала туда, откуда дует
local air = Wind.maps.garden
local dx, dz = math.cos(air.angle), math.sin(air.angle)
assert(math.abs(Wind.phase(air, 0, 0, 5) - Wind.phase(air, dx * 30, dz * 30, 5 + 30 / Wind.SPEED)) < 1e-6)
assert(Wind.at(air, 0, 0, 5, true) >= Wind.at(air, 0, 0, 5, false), "в дождь ветренее")
assert(Wind.wake(1, 20, 20) > 0.9 and Wind.wake(1, 0, 20) == 0 and Wind.wake(9, 20, 20) == 0)
local up = Wind.spin(0, 1, 0.1)
local down = 9 - Wind.spin(9, 0, 0.1)
assert(up > down * 3, "крутится по инерции")
local last = 0
for age = 0, Wind.LIFE, 0.02 do
	for n = 1, Wind.STREAKS do
		for i = 0, Wind.BITS - 1 do
			local a, s, u, see = Wind.streak(n, i, age)
			assert(a == a and math.abs(s) < 18 and u >= 0 and u < 10 and see >= 0 and see <= 1)
			last = math.max(last, see)
		end
	end
end
assert(last > 0.9 and select(4, Wind.streak(1, 0, Wind.LIFE + 1)) == 0)
print("wind OK", table.concat(line, ", "))
