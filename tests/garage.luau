-- Гараж: luau tests/garage.luau
local Garage = require("../src/shared/Garage")
local Level = require("../src/shared/Level")
local Pets = require("../src/shared/Pets")
local PetRules = require("../src/shared/PetRules")
local Skins = require("../src/shared/Skins")

local new = Garage.card(PetRules.new())
assert(new.car == "cart" and #new.cars == 0 and #new.pets == 0 and new.stars == 0 and #new.cups == #Level.ids, "гараж новичка")
assert(Garage.layout(new).width == 30)
assert(Garage.card({}).car == "cart", "пустые данные")

local p = PetRules.new()
p.coins, p.keys, p.skin = 777, 5, "duck"
for _, s in Skins.list do p.skins[s.id] = true end
for _, pet in Pets.list do p.pets[pet.id] = 2 end
p.pets.unknown = 1
p.worn = { "boltik" }
for _, map in Level.ids do p.maps[map] = { stars = 3, time = 50 } end
local full = Garage.card(p)
assert(full.car == "duck" and #full.cars == #Skins.list - 1 and not table.find(full.cars, "duck"))
assert(#full.pets == Garage.PETS and full.pets[1] == "boltik" and Pets.byId[full.pets[2]].rarity == "legendary", "сначала свои, потом редкие")
assert(full.stars == #Level.ids * 3)
for key in full :: any do
	assert(key ~= "coins" and key ~= "keys" and key ~= "bought", "лишнее видно другим")
end

-- Машины не стоят друг в друге и влезают в комнату при любом их числе.
for count = 0, #Skins.list - 1 do
	local card = table.clone(full)
	card.cars = table.move(full.cars, 1, count, 1, {})
	local room = Garage.layout(card)
	assert(#room.cars == count)
	for i, a in room.cars do
		assert(math.abs(a.x) + 3 < room.width / 2, "машина за краем")
		for j = i + 1, count do
			local b = room.cars[j]
			assert(math.max(math.abs(a.x - b.x), math.abs(a.z - b.z)) > 6, "машины стоят вплотную")
		end
	end
	-- Питомцы не заходят под главную машину, к рядам и друг в друга.
	for t = 0, 40, 0.5 do
		local seen = {}
		for i = 1, Garage.PETS do
			local x, z = Garage.walk(i, t)
			assert(math.abs(x) > 5 and math.abs(x) < room.width / 2 and z < 0, "питомец не там")
			for _, q in seen do assert(math.sqrt((q[1] - x) ^ 2 + (q[2] - z) ^ 2) > 1.8, "питомцы столкнулись") end
			table.insert(seen, { x, z })
		end
	end
end
print("OK: гараж")
