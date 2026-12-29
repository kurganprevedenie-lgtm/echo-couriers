-- Награды за коллекцию: luau tests/collections.luau
local C = require("../src/shared/Collections")
local Pets = require("../src/shared/Pets")
local Shop = require("../src/shared/Shop")

local owned, trails, seen = {}, {}, {}
assert(#C.collect(owned, trails) == 0 and C.badges(trails) == "")
for i, set in C.sets do
	assert(Pets.chestById[set.id] and Shop.trails[set.trail] and Shop.trailName[set.trail] == set.name, set.id)
	assert(not seen[set.badge], "знаки повторяются")
	seen[set.badge] = true
	for _, item in Shop.items do assert(not table.find(item.trails or {}, set.trail), "след за коллекцию нельзя продавать") end
	local ids = {}
	for _, pet in Pets.list do if pet.map == set.id and pet.rarity ~= "shop" then table.insert(ids, pet.id) end end
	assert(#ids == 10)
	for k, id in ids do
		assert(#C.collect(owned, trails) == 0, "награда раньше времени")
		owned[id] = 1
		assert(C.count(owned, set.id) == k)
	end
	local fresh = C.collect(owned, trails)
	assert(#fresh == 1 and fresh[1] == set.id and #C.collect(owned, trails) == 0, "награда ровно один раз")
	assert(C.badges(trails) == C.MASTER or i < #C.sets)
end
assert(C.badges(trails) == C.MASTER)
print("OK: награды за коллекцию")
