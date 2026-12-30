-- Погода «Облавы»: luau tests/chasesky.luau
local Sky = require("../src/shared/ChaseSky")
local seen = {}
for _, s in Sky.list do
	assert(not seen[s.id], "погода записана дважды: " .. s.id)
	seen[s.id] = true
	for _, v in s.light do
		assert(v >= Sky.FLOOR and v <= 245, s.id .. ": дорогу не видно или всё засвечено")
	end
	assert(s.drops + s.haze * 7 + (if s.wet then 24 else 0) + (if s.drift then 14 else 0) <= Sky.LIMIT, s.id .. ": много деталей")
	assert((s.fall == nil) == (s.drops == 0) and (s.fall == nil or (#s.color > 0 and s.speed > 0)), s.id .. ": нечему падать")
	assert(s.lamps >= 1 and s.lamps <= 1.6, s.id .. ": фары")
end
-- Подряд одна и та же не идёт, а выпасть может любая.
local last, met = nil, {}
for n = 0, 999 do
	local s = Sky.pick(last, (n * 0.618) % 1)
	assert(s.id ~= last, "погода повторилась")
	last, met[s.id] = s.id, true
end
for _, s in Sky.list do
	assert(met[s.id], s.id .. " не выпадает")
end
assert(Sky.pick(nil, 1) and Sky.pick("clear", 0).id == "rain")
for n = -300, 300 do
	local x = Sky.wrap(n * 1.7, 40, 52)
	assert(x >= 40 - 52 and x <= 40 + 52, x)
end
print("OK: погода")
