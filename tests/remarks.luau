-- Слова персонажей о поездке: luau tests/remarks.luau
local R = require("../src/shared/Remarks")
local function from(list, text) return table.find(list, text) ~= nil end
for turn = 1, 40 do
	assert(from(R.clean, R.pick({ crashes = 0, tricks = 0, pet = false }, turn)))
	assert(from(R.bumps, R.pick({ crashes = 4, tricks = 9, pet = false }, turn)))
	assert(from(R.tricks, R.pick({ crashes = 0, tricks = 3, pet = false }, turn)))
	assert(from(R.pet, R.pick({ crashes = 4, tricks = 0, pet = true }, turn * 3)))
	assert(R.pick({ crashes = 1, tricks = 0, pet = false }, turn) ~= R.pick({ crashes = 1, tricks = 0, pet = false }, turn + 1), "повтор подряд")
end
for level = 2, 4 do assert(from(R.grew[level], R.pick({ crashes = 5, tricks = 0, pet = true, friend = level, grew = true }, level))) end
assert(from(R.old, R.pick({ crashes = 0, tricks = 0, pet = false, friend = 4 }, 2)) and from(R.clean, R.pick({ crashes = 0, tricks = 0, pet = false, friend = 4 }, 1)))
for _, list in { R.clean, R.tricks, R.bumps, R.pet, R.old, R.grew[2], R.grew[3], R.grew[4] } do for _, text in list do assert(utf8.len(text) <= 30, text) end end
print("OK: слова персонажей")
