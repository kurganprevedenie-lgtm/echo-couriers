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
for _, list in { R.clean, R.tricks, R.bumps, R.pet } do for _, text in list do assert(utf8.len(text) <= 30, text) end end
print("OK: слова персонажей")
