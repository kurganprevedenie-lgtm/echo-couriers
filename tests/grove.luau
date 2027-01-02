-- Сбор растений из деталей, трава и ветер. luau tests/grove.luau
local G = require("../src/shared/Grove")
local function item(shape, x, y, z, w, h, d, extra)
	local i = { shape = shape, x = x, y = y, z = z, w = w, h = h, d = d, yaw = 0, leafy = false, rock = false, wood = false, r = 0.3, g = 0.6, b = 0.2, name = "Part", ref = {} } :: any
	for k, v in extra do i[k] = v end
	return i
end
local leaf, wood = { leafy = true }, { wood = true }
local list = { item("pole", 0, 3, 0, 1.9, 6, 1.9, wood), item("round", 0, 8, 0, 8, 8, 8, leaf), item("round", 2, 7, 1, 5.6, 5.6, 5.6, leaf),
	item("pole", 30, 3, 0, 1, 6, 1, wood), -- столб без листвы остаётся столбом
	item("round", 50, 1, 0, 3, 2.4, 3, leaf), item("box", 60, 1.3, 0, 2, 2.6, 3.1, leaf), item("round", 70, 0.6, 0, 2, 2, 2, { rock = true }) }
for i = 0, 3 do table.insert(list, item("pole", 90 + i * i * 0.2, i * 3 + 1.6, 0, 1.3, 3.3, 1.3, wood)) end
for i = 0, 6 do table.insert(list, item("round", 92 + math.cos(i) * 3, 12, math.sin(i) * 3, 1.8, 0.4, 7, leaf)) end
local plants = G.sort("garden", list)
local by, seen = {}, {}
for _, p in plants do
	by[p.species] = (by[p.species] or 0) + 1
	by[p.kind] = (by[p.kind] or 0) + 1
	for _, r in p.hide do assert(not seen[r], "деталь в двух растениях") seen[r] = true end
end
assert(by.tree == 2 and by.palm == 1 and by.hedge == nil or by.hedge == 2, "растения")
assert((by.bush or 0) == 2 and by.rock == 2, `куст {by.bush} камень {by.rock}`)
assert(plants[2].high == 12 and #plants[2].hide == 3)
assert(#G.sort("garden", list) == #plants)
-- Трава: только на траве, не на дороге из плитки и не в доме
local f = G.field(60)
G.lay(f, 0, 0, 300, 300, 0, false, -1, 0, true)
G.lay(f, 0, 0, 20, 120, 0, false, -1, 0.1, false)
G.lay(f, 40, 0, 12, 12, 0.4, false, 0, 9, false)
local function wave(x, y, z) return math.sin(x * 7 + z) * math.cos(y * 5) * 0.4 end
local grass = G.meadow(f, "garden", function(x) return if x < -30 then -2 else 6 end, wave)
assert(#grass > 60, `травы {#grass}`)
local thick, thin = 0, 0
for _, t in grass do
	assert(math.abs(t.x) > 9 and not (math.abs(t.x - 40) < 4 and math.abs(t.z) < 4), "трава на дороге или в доме")
	if t.x < -30 then thick += 1 elseif t.x > 10 then thin += 1 end
end
assert(thick > thin * 0.8, `густая {thick} редкая {thin}`)
-- Ветер: плавный, есть порывы и затишье
local low, high = 1, 0
for t = 0, 400 do
	local x, z, calm = G.wind(t)
	assert(math.abs(x * x + z * z - 1) < 1e-6)
	local a, b = G.gust(t, 10, 5, x, z, calm), G.gust(t + 1 / 60, 10, 5, x, z, calm)
	assert(a >= 0 and a <= 1 and math.abs(a - b) < 0.05)
	low, high = math.min(low, a), math.max(high, a)
end
assert(low < 0.1 and high > 0.7, `ветер {low}..{high}`)
-- Камыш только у воды, лист падает плавно и доходит до земли.
local reeds = G.reeds("garden", { { kind = "water", x = 0, z = 0, w = 16, d = 16, y = 0.8, round = true } })
assert(#reeds > 1 and #reeds < 12, "камыша " .. #reeds)
for _, r in reeds do local d = math.sqrt(r.x ^ 2 + r.z ^ 2) assert(d > 6 and d < 8) end
assert(#G.reeds("iceport", { { kind = "water", x = 0, z = 0, w = 16, d = 16, y = 0 } }) == 0)
local _, last = G.fall(0, 1, 9, 0.6)
for q = 0, 300 do local _, y = G.fall(q / 30, 1, 9, 0.6) assert(math.abs(y - last) < 0.2 and y > 0) last = y end
assert(last < 0.2)
print("OK: роща", #plants, "трава", #grass)
