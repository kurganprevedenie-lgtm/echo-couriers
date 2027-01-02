-- Рывок на вид: трюки, волна, огонь. Запуск: luau tests/dashshow.luau
local M = require("../src/shared/DashShow")
local Config = require("../src/shared/Config") :: any
assert(M.LONG < Config.DashCooldown, "новый рывок раньше, чем кончился трюк")
local seen = {}
for n = 1, #M.list do
	seen[M.which(n, false, false)] = true
	assert(M.which(n, true, false) == "wheelie" and M.which(n, false, true) == "wheelie")
end
for _, kind in M.list do
	assert(seen[kind], kind .. " не показывается")
	for _, calm in { false, true } do
		local y0, p0, r0 = M.pose(kind, 0, calm)
		assert(y0 == 0 and p0 == 0 and r0 == 0)
		local ly, lp, lr = 0, 0, 0
		for age = 0, M.LONG + 0.05, 1 / 120 do
			local y, pitch, roll = M.pose(kind, age, calm)
			assert(y >= 0 and y < 3.6, "слишком высоко: непонятно, где машина")
			-- Без рывков: полный оборот и ноль выглядят одинаково.
			assert(math.abs(y - ly) < 0.35, kind .. ": дёрнулась по высоте")
			assert(math.abs(math.sin((pitch - lp) / 2)) < 0.12 and math.abs(math.sin((roll - lr) / 2)) < 0.12, kind .. ": дёрнулась")
			-- Вверх колёсами только в воздухе.
			assert(math.cos(pitch) * math.cos(roll) > 0.2 or y > 1.5, kind .. ": крышей по дороге")
			ly, lp, lr = y, pitch, roll
		end
	end
end
for age = -0.1, 2, 0.01 do
	local far, thick = M.ring(age)
	assert(far >= 0 and far <= 10 and thick >= 0 and thick <= 1)
	assert(M.ghost(age) >= 0 and M.ghost(age) <= 1)
	for _, calm in { false, true } do
		local long = M.fire(age, age, calm)
		assert(long >= 0 and long <= 1.36)
	end
	local out, y, size = M.puff(age)
	assert(out < 5.3 and y < 1.1 and size >= 0 and size < 1.3)
end
print("OK: рывок")
