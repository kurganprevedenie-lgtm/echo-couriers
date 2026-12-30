-- Большая карта: другое число поездок, размер и заряд. luau tests/bigmap.luau
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Stars = require("../src/shared/Stars")
local EXTRA = { moscow = 40, garden = 36, abyss = 38 } -- тугие карты: заряда больше обычного
local Rules = require("../src/shared/RaceRules")
local Parade = require("../src/shared/Parade")
local PetRules = require("../src/shared/PetRules")
local Items = require("../src/shared/Items")

-- Старые карты прежние.
for _, id in Level.ids do
	local big = ({ dock = { 204, 40, 12 }, iceport = { 268, 40, 8 }, volcano = { 306, 75, 9 }, airport = { 388, 80, 10 }, lunapark = { 408, 70, 12 } } :: any)[id]
	if big then
		assert(Level.sizeOf(id) == big[1] and Level.batteryOf(id) == big[2] and #Level.routesOf(id) == big[3])
		assert(Stars.limit(id) == big[2] + big[3] * Level.bonusOf(id))
		continue
	end
	assert(Level.sizeOf(id) == 204 and Level.batteryOf(id) == (EXTRA[id] or Config.Battery) and #Level.routesOf(id) == 8, id)
	assert(Stars.limit(id) == (EXTRA[id] or Config.Battery) + 40, id)
end

local routes = {}
for i = 1, 12 do
	routes[i] = { id = "big" .. i, name = "Т", line = "т", after = "т", sx = -190, sz = i * 30 - 195, yaw = 0, gx = 190, gz = 195 - i * 30, cx = 0, cz = i * 20 - 130 }
end
Level.maps.big = { name = "Большая", badge = "Б", walls = { { x = 0, z = -201, w = 404, d = 2 } }, routes = routes, size = 404, battery = 60 }
table.insert(Level.ids, "big")
Stars.PAR.big = 110
Level.select("big")
assert(Level.size == 404 and Level.battery == 60 and Stars.limit("big") == 120)
assert(Stars.count("big", 100, 0) == 3 and Stars.count("big", 119, 0) == 2 and Stars.count("big", 121, 0) == 1)
assert(#Items.place(12) > 0, "на большой карте нет предметов")
assert(PetRules.trickCoins(12, 999) == PetRules.TRICKS_TRIP)

-- Гонка кончается на двенадцатой посылке, а не на восьмой.
local s = Rules.new()
Rules.join(s, 1, "А", "big") Rules.join(s, 2, "Б", "big")
Rules.tick(s, 0, 2) Rules.tick(s, 1, 2)
assert(s.map == "big")
local now = s.startAt
Rules.tick(s, now, 2)
for i = 1, 12 do
	now += Rules.minTime(i, "big") + 0.1
	assert(s.racers[1].time == nil and Rules.deliver(s, 1, i, now), "поездка " .. i)
end
assert(s.racers[1].time and not Rules.deliver(s, 1, 13, now + 60))

-- Парад показывает все двенадцать, но не тянется.
local trips = {}
for i = 1, 12 do
	trips[i] = { frames = { { t = 0, x = -190, z = i * 20, yaw = 0 }, { t = 14 + i, x = 190, z = i * 20, yaw = 0 } }, crashes = {} }
end
assert(Parade.plan(trips).time < 12)

Level.select("dock")
assert(Level.size == 204 and Level.battery == Level.batteryOf("dock"), "размер остался от большой карты")
print("OK: большие карты")
