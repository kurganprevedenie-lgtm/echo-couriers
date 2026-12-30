-- Мелочи пола и стен: не в стенах, не на стартах, у каждой карты есть всё. luau tests/decor.luau [карта]
local Level = require("../src/shared/Level") :: any
local Decor = require("../src/shared/Decor")
local only = ...
local line = {}
for _, id in Level.ids do
	if only and only ~= id then continue end
	Level.select(id)
	local ways = Decor.ways()
	local roads, edges, walls = Decor.roads(ways), Decor.edges(ways), Decor.walls(ways)
	local nooks = 0
	for _, s in walls do
		assert(not Level.blocked(s.x, s.z, 0.8), id .. ": предмет в стене")
		nooks += if s.nook then 1 else 0
		for _, p in ways do
			assert((p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > 9.5, id .. ": предмет на пути")
		end
	end
	for _, list in { roads, edges, walls } do
		for _, s in list do
			for _, r in Level.routes do
				assert((s.x - r.sx) ^ 2 + (s.z - r.sz) ^ 2 > 45 and (s.x - r.cx) ^ 2 + (s.z - r.cz) ^ 2 > 45, id .. ": на старте или кружке")
			end
			assert(not Decor.moving(s.x, s.z), id .. ": на пути поезда")
			assert(math.abs(s.x) < Level.size / 2 and math.abs(s.z) < Level.size / 2, id .. ": за картой")
		end
	end
	table.insert(line, `{id} {#roads}/{#edges}/{#walls}/{nooks}`)
	assert(#roads >= 12 and #edges >= 8 and #walls >= 10 and nooks >= 3, id .. ": пусто " .. line[#line])
end
print("OK: мелочи " .. table.concat(line, " "))
