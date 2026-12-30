-- Звёзды и рекорды: luau tests/stars.luau
local Stars = require("../src/shared/Stars")
local Level = require("../src/shared/Level")
local Rules = require("../src/shared/PetRules")
local Riders = require("../src/shared/Riders")
local Config = require("../src/shared/Config")

for _, id in Level.ids do
	local par = Stars.PAR[id]
	assert(par and par < Stars.limit(id), id .. ": третья звезда невозможна или достаётся даром")
	assert(Stars.count(id, par, 0) == 3 and Stars.count(id, par + 1, 0) == 2 and Stars.count(id, par + 1, 99) == 1 and Stars.count(id, par, 99) == 2)
	assert(Stars.count(id, Stars.limit(id) + 1, 0) == 1, "продолжение за Robux не даёт больше одной звезды")
	for route = 1, #Level.routesOf(id) do
		local fast = Stars.fastest(id, route)
		assert(fast > 0.3 and fast < 10, id .. route)
		assert(Stars.honest(id, route, { time = fast + 1, crashes = 0 }, fast + 3))
		-- Доставка с турбо, рывками и пропущенной сценой обязана засчитаться: раньше она пропадала вместе со звёздами.
		local ride = Riders.get(Level.routesOf(id)[route].id)
		local best = fast * Stars.FASTEST / (ride.speed * 1.4 * 1.2)
		assert(Stars.honest(id, route, { time = best, crashes = 0 }, best + Config.CheerTime + 0.5), id .. route .. ": честная быстрая езда не засчитана")
		assert(best + Config.CheerTime + 0.5 - 1 > Stars.gap(id, route) and best + Config.CheerTime + 0.5 > Rules.TRIP_TIME, id .. route .. ": быстрая доставка выброшена")
		assert(not Stars.honest(id, route, { time = fast * 0.9, crashes = 0 }, 100), "телепорт прошёл проверку")
	end
end
local good = { time = 6, crashes = 1 }
assert(Stars.honest("dock", 4, good, nil) and not Stars.honest("dock", 4, good, 3), "ехал дольше, чем прошло")
for _, bad in { false, 5, {}, { time = 0 / 0, crashes = 0 }, { time = 6 }, { time = "6", crashes = 0 }, { time = 6, crashes = -1 }, { time = 6, crashes = 0.5 }, { time = math.huge, crashes = 0 } } do
	assert(not Stars.honest("dock", 4, bad, nil), "сервер поверил ерунде")
end

-- Рекорды только улучшаются, монеты за звезду один раз.
local maps = {}
local r = Stars.finish(maps, "dock", 130.04, 9)
assert(r.stars == 1 and r.record and r.before == 0 and r.coins == 100 and maps.dock.time == 130)
r = Stars.finish(maps, "dock", 100, 2)
assert(r.stars == 3 and r.record and r.before == 130 and r.fresh == 2 and r.coins == 200)
r = Stars.finish(maps, "dock", 116, 9)
assert(r.stars == 1 and not r.record and r.coins == 0 and maps.dock.stars == 3 and maps.dock.time == 100)
r = Stars.finish(maps, "moscow", 200, 0)
assert(r.stars == 1 and not r.record and maps.moscow.time == 0)
assert(Stars.total(maps) == 4 and Stars.total(nil) == 0)

-- Сохранения: старое без звёзд, испорченное, нормальное.
assert(next(Rules.repair({ coins = 3 }).maps) == nil and Rules.repair({ coins = 3 }).coins == 3)
local p = Rules.repair({ maps = { dock = { stars = 9, time = 50 }, ["луна"] = { stars = 3, time = 1 }, moscow = "да" } })
assert(p.maps.dock.stars == 3 and p.maps["луна"] == nil and p.maps.moscow == nil)
print("OK: звёзды и рекорды")
