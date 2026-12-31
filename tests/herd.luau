-- Неоновая стая. Запуск: luau tests/herd.luau
local M = require("../src/shared/Herd")
local Config = require("../src/shared/Config") :: any
local who = M.who({ "a", "b", "c", "d", "e", "f", "g", "h" })
assert(#who == M.COUNT and not table.find(who, "h"), "легендарный бежит в стае")
for i = 1, #who do
	for j = 1, i - 1 do
		assert(who[i] ~= who[j], "двойник в стае")
	end
end
assert(#M.who({ "a" }) == M.COUNT)
assert(M.LONG < Config.DashCooldown, "новый рывок раньше, чем стая убежала")
for _, calm in { false, true } do
	for i = 1, M.COUNT do
		assert(M.pose(i, -0.01, calm) == nil and M.pose(i, M.LONG + 0.01, calm) == nil)
		for age = 0, M.LONG, 0.01 do
			local x, back, hop, grow = M.pose(i, age, calm)
			if x then
				assert(back > 2, "зверь выбежал вперёд и закрыл дорогу")
				assert(math.abs(x) >= 2 and math.abs(x) < 7 and hop >= 0 and hop <= 1.51 and grow >= 0 and grow <= 1)
				assert(not calm or hop == 0)
				assert(math.abs(x) > 3.5 or grow < 1 or age < 0.4, "зверь внутри машины")
			end
		end
	end
end
for i = 1, M.SPARKS do
	for age = 0, 3, 0.02 do
		local _, back, y, size = M.spark(i, age)
		assert(size >= 0 and size <= 0.75 and back >= 0 and y > -0.5)
	end
end
print("OK: стая")
