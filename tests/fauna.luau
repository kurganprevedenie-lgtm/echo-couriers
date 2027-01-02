-- Звери: сетки целые и не тяжёлые, у каждой части есть ось. luau tests/fauna.luau
local F = require("../src/shared/Fauna")
for name, count in F.kinds do
	local line = ""
	for kind = 1, count do
		local since = os.clock()
		local s = F.make(name, kind)
		local all, low, high = 0, 99, -99
		for part, m in s.meshes do
			assert(part == "body" or s.pivots[part], `{name}: нет оси у {part}`)
			assert(#m.v > 0 and #m.n == #m.v and #m.c == #m.v, `{name} {part}`)
			for _, x in m.v do assert(x == x and math.abs(x) < 10, `{name} {part}`) end
			for _, c in m.c do assert(c >= 0 and c <= 1) end
			for _, i in m.f do assert(i >= 1 and i <= #m.v / 3) end
			for i = 1, #m.n, 3 do local d = m.n[i] ^ 2 + m.n[i + 1] ^ 2 + m.n[i + 2] ^ 2 assert(d > 0.5 and d < 2, `{name} {part}: нормаль {d}`) end
			for i = 2, #m.v, 3 do low, high = math.min(low, m.v[i]), math.max(high, m.v[i]) end
			all += #m.f // 3
		end
		assert(all < 4600, `{name}: {all} треугольников`)
		line ..= `{all} ({math.floor((os.clock() - since) * 1000)} мс, {math.floor(low * 100) / 100}..{math.floor(high * 100) / 100})  `
	end
	print(name, line)
end
print("OK: звери")
