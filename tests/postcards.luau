-- Спрятанные открытки: luau tests/postcards.luau
local Level = require("../src/shared/Level")
local Cards = require("../src/shared/Postcards")
local PetRules = require("../src/shared/PetRules")
local seen = {}
for _, id in Level.ids do
	local spots, story = Cards.places[id], Cards.story[id]
	assert(spots and #spots == 3 and story and #story == 3, id .. ": нужно три открытки")
	Level.select(id)
	-- Докуда можно доехать со старта первой поездки.
	local half, reach = Level.size / 2, {}
	local first = Level.routes[1]
	local function key(x, z) return math.floor(x) * 1000 + math.floor(z) end
	local queue, head = { { first.sx, first.sz } }, 1
	reach[key(first.sx, first.sz)] = true
	while head <= #queue do
		local at = queue[head]
		head += 1
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local x, z = at[1] + d[1], at[2] + d[2]
			local k = key(x, z)
			if not reach[k] and math.abs(x) < half + 40 and math.abs(z) < half + 40 and not Level.blocked(x, z, 2) then
				reach[k] = true
				table.insert(queue, { x, z })
			end
		end
	end
	for i, s in spots do
		assert(not Level.blocked(s[1], s[2], 2.5) and reach[key(s[1], s[2])], `{id} {i}: не доехать`)
		assert(not Level.floating(s[1], s[2]) and Level.carry(s[1], s[2]) == 0, "открытка на батуте или ленте")
		for _, r in Level.routes do
			for _, p in { { r.sx, r.sz }, { r.gx, r.gz }, { r.cx, r.cz } } do
				assert((p[1] - s[1]) ^ 2 + (p[2] - s[2]) ^ 2 > 144, `{id} {i}: на виду`)
			end
		end
		assert(not seen[story[i]] and utf8.len(story[i]) <= 62, story[i])
		seen[story[i]] = true
	end
end
Level.select("dock")
local cards = {}
assert(Cards.find(cards, "dock", 1).count == 1 and not Cards.find(cards, "dock", 1), "второй раз не платим")
assert(not Cards.find(cards, "нет", 1) and not Cards.find(cards, "dock", 4) and not Cards.find(cards, 5, {}) and not Cards.find(cards, "dock", 1.5))
assert(Cards.find(cards, "dock", 3).spins == 0 and Cards.find(cards, "dock", 2).spins == 1 and Cards.count(cards, "dock") == 3)
local fixed = Cards.repair({ dock1 = true, dock9 = true, moscow2 = "да" })
assert(fixed.dock1 and not fixed.dock9 and not fixed.moscow2)
assert(next(PetRules.repair({ coins = 1 }).cards) == nil and PetRules.repair({ cards = { dock1 = true } }).cards.dock1)
print("OK: открытки")
