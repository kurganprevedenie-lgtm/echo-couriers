-- Посылки, открытки и чек на вид: luau tests/parcelshow.luau
local Level = require("../src/shared/Level")
local Postcards = require("../src/shared/Postcards")
local Show = require("../src/shared/ParcelShow")
local seen, most = {}, 0
for _, id in Level.ids do
	local p = assert(Show.maps[id], "нет упаковки: " .. id)
	local key = table.concat(p.box, ",")
	assert(not seen[key], "коробки одинаковые: " .. id)
	seen[key] = true
	local far = 0
	for i = 1, 3 do far += math.abs(p.box[i] - p.ribbon[i]) end
	assert(far > 90, "ленту не видно: " .. id)
	local runs = Show.sketch(Level.maps[id])
	local cells = 0
	for _, r in runs do
		assert(r[1] >= 0 and r[2] >= 0 and r[1] + r[3] <= Show.CELLS and r[2] < Show.CELLS)
		cells += r[3]
	end
	assert(#runs >= 8 and #runs <= 230, `рисунок карты {id}: кусков {#runs}`)
	assert(cells < Show.CELLS ^ 2 * 0.85, "карта закрашена целиком: " .. id)
	most = math.max(most, #runs)
	for _, s in Postcards.places[id] do
		local half = Level.sizeOf(id) / 2
		assert(math.abs(s[1]) <= half and math.abs(s[2]) <= half, "крестик мимо рисунка")
	end
end
local count = {}
for leg = 1, 12 do local t = Show.trait(leg) count[t] = (count[t] or 0) + 1 end
assert(count.fragile == 3 and count.big == 3 and count.plain == 6)
for t = 0, 2, 0.01 do assert(math.abs(Show.shiver(t, false)) <= 0.16 and Show.shiver(t, true) == 0) end
assert(Show.shiver(1, false) == 0 and Show.glitter(30) == 0 and Show.glitter(5) == 1)
for d = 0, 1, 0.1 do for t = 0, 5, 0.1 do local h = Show.halo(d, t) assert(h > 0.4 and h <= 1) end end
assert(Show.halo(1, 0) < Show.halo(0, 0), "ночью ореол ярче")
for line = 1, 5 do assert(Show.typed(line, 20, 0) == 0 and Show.typed(line, 20, 1.5) == -1) end
print("parcelshow OK, кусков в рисунке до", most)
