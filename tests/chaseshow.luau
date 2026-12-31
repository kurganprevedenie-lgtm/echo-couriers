-- Жизнь города «Облавы»: luau tests/chaseshow.luau
local Chase = require("../src/shared/Chase")
local Show = require("../src/shared/ChaseShow")
local got = {}
local spots = Show.spots()
for _, s in spots do
	assert(Chase.open(s.i, s.j) and not Chase.open(s.i, s.j - 1) and not Chase.depot(s.i, s.j), "вещь не у стены")
	got[s.kind] = (got[s.kind] or 0) + 1
end
for kind, from in Show.FROM do assert((got[kind] or 0) >= 12 and from >= 2 and from <= 5, "мало: " .. kind) end
assert(#spots < 190, "вещей слишком много " .. #spots)
local lamps, fans = Show.lamps(), Show.fans()
assert(#lamps >= 20 and #fans >= 24 and #fans <= 60, `прожекторов {#lamps}, групп {#fans}`)
for _, list in { lamps, fans } do for _, s in list do assert(not Chase.open(s.i, s.j), "стоит на дороге") end end
for n = 1, #lamps do for t = 0, 60, 0.5 do
	local x, z = Show.sweep(n, t, false) assert(math.abs(x) <= 24 and math.abs(z) <= 24)
	local a, b = Show.sweep(n, t, true) local c, d = Show.sweep(n, t + 0.1, true) assert((a - c) ^ 2 + (b - d) ^ 2 < 0.5, "в спокойном режиме луч быстрый")
end end
assert(Show.mood("win", false, 0, 0, 99) == "party" and Show.mood("lose", false, 0, 0, 0) == "sad" and Show.mood(nil, false, 0.9, 10, 99) == "fear" and Show.mood(nil, false, 0, 10, 99) == "cheer" and Show.mood(nil, false, 0, 100, 99) == "idle")
for _, m in { "party", "cheer", "fear", "sad", "idle" } do for t = 0, 5, 0.1 do
	local y, arm = Show.fan(m, t, 3, false) assert(y >= 0 and y < 1.2 and arm >= 0 and arm <= 1)
	assert(Show.fan(m, t, 3, true) <= 0.1, "в спокойном режиме прыгает")
end end
for a = 0, 2, 0.01 do local f, c = Show.flame(a), Show.cage(a) assert(f >= 0 and f <= 1 and c >= 0 and c <= 12) end
assert(Show.flame(Show.BURN) == 0 and Show.cage(0.28) < 0.01 and Show.cage(0.9) < 0.1)
for n = 0, 2 do for t = 0, 20, 0.05 do
	local x, y, z, k = Show.salute(n, t)
	if x then assert(y >= 6 and y <= 15.1 and k >= 0 and k <= 1 and math.abs(z) < 24) end
end end
assert(#Show.TICKETS >= 4)
print("chaseshow OK", #spots, #lamps, #fans)
