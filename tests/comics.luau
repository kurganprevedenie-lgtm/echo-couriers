-- Комиксы: слова и движение звёзд. Запуск: luau tests/comics.luau
local M = require("../src/shared/Comics")
local En = require("../src/shared/LangEn") :: any
local Level = require("../src/shared/Level") :: any
local Config = require("../src/shared/Config") :: any
local words = { M.boom, M.dash }
for _, id in Level.ids do
	assert(M.map[id], id .. ": какое слово при ударе?")
	for n = 1, Config.MaxCrashes do
		local kind, word = M.hit(id, n, Config.MaxCrashes)
		assert(word ~= "" and (kind == "boom") == (n == Config.MaxCrashes))
		table.insert(words, word)
	end
end
for level = 0, 9 do
	table.insert(words, M.trick(level))
end
for _, w in words do
	assert(En[w], "нет перевода: " .. w)
	assert(utf8.len(w) <= 8, "длинное слово не влезет в звезду: " .. w)
end
for kind, k in M.kinds do
	for age = -0.1, 2, 0.01 do
		local size, tilt = M.pose(kind, age, false)
		assert((size ~= nil) == (age >= 0 and age <= k.long))
		assert(not size or (size >= 0 and size < 1.3 and math.abs(tilt) < 0.3))
		local soft, flat = M.pose(kind, age, true)
		assert(not soft or (soft <= 0.75 and flat == 0), "в спокойном режиме не дрожит")
	end
	assert((M.pose(kind, k.long * 0.5, false) :: number) > 0.85, kind .. ": слово не успеть прочитать")
end
for i = 1, M.THINGS do
	for age = 0, M.THROW, 0.02 do
		local x, y, z, size = M.thing(i, age, true)
		assert(x and math.sqrt(x * x + z * z) < 24 and y > 0 and y < 14 and size >= 0 and size <= 1)
	end
	assert(M.thing(i, M.THROW + 0.01, true) == nil)
end
for i = 1, M.LINES do
	for t = 0, 3, 0.05 do
		local x, y, back, long = M.line(i, t)
		assert(math.abs(x) > 2.2 and y > 0.5 and back >= 1 and long >= 0 and long <= 1, "полоска задевает машину")
	end
end
print("OK: комиксы")
