-- Бюджет украшений: luau tests/budget.luau
local Budget = require("../src/shared/Budget")
local good = { part = 5000, moved = 500, shadow = 900, glass = 90, light = 7, emit = 12 }
assert(#Budget.over(good, { Decor = 600 }) == 0)
local heavy = table.clone(good)
heavy.moved, heavy.light = 5000, 80
local bad = Budget.over(heavy, { Decor = 5000 })
assert(#bad == 3, table.concat(bad, "; "))
local kept = Budget.keep({ 50, 3, 20, 3, 90 }, 3)
assert(kept[2] and kept[4] and kept[3] and not kept[1] and not kept[5])
local none = 0
for _ in Budget.keep({}, 5) do none += 1 end
assert(none == 0)
for key, count in Budget.WEAK do assert(count < (Budget.MAP :: any)[key], key) end
print("budget OK")
