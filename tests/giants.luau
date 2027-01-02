-- Гиганты после доставки. Запуск: luau tests/giants.luau
local G = require("../src/shared/Giants")
local Level = require("../src/shared/Level") :: any
local Pets = require("../src/shared/Pets") :: any
local Config = require("../src/shared/Config") :: any
local known = {}
for _, pet in Pets.list do
	known[pet.id] = pet
end
for _, id in Level.ids do
	local list = G.guests[id] or {}
	if #list == 0 then
		for _, rarity in Pets.RARITIES do
			for _, pet in Pets.list do
				if pet.map == id and pet.rarity == rarity then
					table.insert(list, pet.id)
				end
			end
		end
	else
		assert(G.tint[id], id .. ": гостей красим в цвет карты")
	end
	assert(#list >= 8, id .. ": мало гостей")
	for _, who in list do
		assert(known[who], id .. ": нет питомца " .. who)
	end
	local trips = #Level.routesOf(id)
	assert(G.who(list, 1, trips) == list[1] and G.who(list, trips, trips) == list[#list], id .. ": в конце легендарный")
	assert(known[list[#list]].rarity == "legendary", id .. ": последний не легендарный")
	assert(G.size(trips, trips) > G.size(1, trips))
end
assert(G.LONG < Config.TripPause, "прыжок не влезает в паузу между поездками")
local top, last = 0, -math.huge
for t = 0, G.LONG, 0.01 do
	local p = G.pose(t, true) :: any
	assert(p.x >= last - 0.001 and math.abs(p.x) <= G.WIDE + 0.01, "летит только вперёд")
	last, top = p.x, math.max(top, p.y)
	if math.abs(p.x) < 6 then
		assert(p.y > 8, "над машиной слишком низко: " .. p.y)
	end
end
assert(math.abs(top - G.HIGH) < 0.1 and G.pose(G.LONG + 0.1, true) == nil and G.pose(-0.1, true) == nil)
assert((G.pose(0, true) :: any).y < -5 and (G.pose(G.LONG, true) :: any).y < -5, "начинает и кончает под землёй")
assert((G.pose(1.2, false) :: any).roll == 0)
for i = 1, G.BITS do
	for t = 0, G.SPLASH, 0.05 do
		local x, y, z, size = G.bit(i, t)
		assert(x and y > 0 and size >= 0 and math.abs(z) < 20)
	end
	assert(G.bit(i, G.SPLASH + 0.1) == nil)
end
print("OK: гиганты")
