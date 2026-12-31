-- Регулировщики: места у перекрёстков, когда поднять флажок. luau tests/guards.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local Guards = require("../src/shared/Guards")
local Heaps = require("../src/shared/Heaps")
local Lamps = require("../src/shared/Lamps")
local Wind = require("../src/shared/Wind")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	local all = Decor.all()
	local before = #Lamps.spots(all)
	local list = Guards.spots(all)
	assert(list == Guards.spots(all) and #Lamps.spots(all) == before and before <= Lamps.MAX, id .. ": общий список испорчен")
	for i, s in list do
		assert(s.n == i and not Level.blocked(s.x, s.z, 1.5) and not Decor.moving(s.x, s.z), id .. ": не на месте")
		assert((s.x - s.cx) ^ 2 + (s.z - s.cz) ^ 2 < 11.1 ^ 2, id .. ": далеко от перекрёстка")
		for _, p in all.ways do
			assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 5.1 ^ 2, id .. ": на дороге")
		end
		for _, other in { Lamps.spots(all), Wind.spots(all), Heaps.spots(all) } :: { any } do
			for _, l in other do
				assert((l.x - s.x) ^ 2 + (l.z - s.z) ^ 2 > 3.5 ^ 2, id .. ": стоит в другом предмете")
			end
		end
	end
	table.insert(line, `{id} {#list}`)
	assert(#list >= 2 and #list <= Guards.MAX, id .. ": регулировщиков " .. #list)
end
-- эхо едет сюда, мимо, прочь, стоит, уже здесь
assert(math.abs(Guards.eta(36, 0, 30, 0) :: number - 1) < 1e-6)
assert(Guards.eta(36, 0, 0, 30) == nil and Guards.eta(36, 0, -30, 0) == nil and Guards.eta(36, 0, 1, 0) == nil and Guards.eta(90, 0, 30, 0) == nil)
assert(Guards.eta(3, 0, -30, 0) == 0, "эхо на перекрёстке: флажок поднят")
assert(Guards.flag(0, true, 0.1) > 1 - Guards.flag(1, false, 0.1), "поднимает быстрее, чем опускает")
local yaw = 3
for _ = 1, 60 do
	local new = Guards.face(yaw, -3, 1 / 30)
	assert(math.abs(new - yaw) < 0.2, "крутится длинным путём")
	yaw = new
end
assert(Guards.joy(0, 0.3) > 0.5 and Guards.joy(140, 0.3) == 0 and Guards.joy(140, 2.3) > 0.5 and Guards.joy(0, 9) == 0)
print("guards OK", table.concat(line, ", "))
