-- Праздники по датам. luau tests/holiday.luau
local Holiday = require("../src/shared/Holiday")
local function at(y, m, d) -- полдень
	local a = (14 - m) // 12
	local yy, mm = y + 4800 - a, m + 12 * a - 3
	return ((d + (153 * mm + 2) // 5 + 365 * yy + yy // 4 - yy // 100 + yy // 400 - 32045) - 2440588) * 86400 + 43200
end
for _, c in { { 2026, 12, 31, "newyear" }, { 2027, 1, 10, "newyear" }, { 2027, 1, 11, nil }, { 2026, 12, 19, nil }, { 2027, 2, 28, nil }, { 2028, 2, 29, nil }, { 2027, 3, 1, "spring" }, { 2027, 4, 12, "space" }, { 2027, 4, 16, "spring" }, { 2027, 7, 1, "summer" }, { 2027, 10, 31, "autumn" }, { 2027, 12, 1, nil } } do
	local t = at(c[1], c[2], c[3])
	local m, d = Holiday.date(t)
	assert(m == c[2] and d == c[3], "дата " .. m .. " " .. d)
	assert(Holiday.of(t) == c[4], `праздник {c[2]} {c[3]}: {Holiday.of(t)}`)
end
local seen = {}
for i = 0, 365 * 4 do seen[Holiday.of(at(2026, 1, 1) + i * 86400) or "none"] = true end
for _, kind in Holiday.KINDS do assert(seen[kind] and Holiday.of(0, kind) == kind, "не бывает " .. kind) end
assert(Holiday.of(at(2026, 12, 31), "none") == nil and Holiday.of(at(2026, 12, 31), "чушь") == "newyear")
Holiday.ON = false
assert(Holiday.of(at(2026, 12, 31)) == nil and Holiday.of(0, "spring") == nil, "выключатель")
print("holiday OK")
