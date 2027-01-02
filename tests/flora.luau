-- Растения и камни: сетки целые, одинаковые каждый раз, в пределах Roblox. luau tests/flora.luau
local F = require("../src/shared/Flora")
local function check(name: string, m: any, limit: number): number
	local points, count = #m.v / 3, #m.f / 3
	assert(#m.n == #m.v and #m.c == #m.v and #m.f % 3 == 0, name)
	assert(count <= limit, `{name}: треугольников {count}`)
	for _, x in m.v do assert(x == x and math.abs(x) < 60, name) end
	for i = 1, #m.n, 3 do local d = m.n[i] ^ 2 + m.n[i + 1] ^ 2 + m.n[i + 2] ^ 2 assert(d > 0.9 and d < 1.1, `{name}: нормаль {d}`) end
	for _, c in m.c do assert(c >= 0 and c <= 1, name) end
	for _, i in m.f do assert(i >= 1 and i <= points and i % 1 == 0, name) end
	-- Грани смотрят туда же, куда нормали: вывернутую Roblox рисует тёмной.
	local back = 0
	for t = 1, #m.f, 3 do
		local i, j, k = m.f[t] * 3 - 2, m.f[t + 1] * 3 - 2, m.f[t + 2] * 3 - 2
		local v, n = m.v, m.n
		local ux, uy, uz, wx, wy, wz = v[j] - v[i], v[j + 1] - v[i + 1], v[j + 2] - v[i + 2], v[k] - v[i], v[k + 1] - v[i + 1], v[k + 2] - v[i + 2]
		if (uy * wz - uz * wy) * n[i] + (uz * wx - ux * wz) * n[i + 1] + (ux * wy - uy * wx) * n[i + 2] < -1e-9 then back += 1 end
	end
	assert(back <= count * (if F.grasses[name] or name == "tuft" or name == "leaf" then 0.5 else 0.01), `{name}: вывернуто {back} из {count}`)
	return count
end
for name in F.kinds do
	local line = {}
	for lod = 1, 3 do
		local since = os.clock()
		local t = F.tree(name, 3, lod)
		local a, b = check(name, t.wood, ({ 5500, 2200, 640 })[lod]), if lod == 3 and name ~= "dry" then check(name, assert(t.leaf), 620) else 0
		if lod < 3 then
			for shape = 1, if name == "dry" then 0 else 2 do b += check(name, if name == "spruce" or name == "snowy" then F.whorl(name, shape, lod) else F.spray(name, shape, lod), ({ 2300, 700 })[lod]) end
			for _, p in t.spots do assert(p.y > 0 and p.y < t.high * 1.1 and p.size > 0.3 and p.tone > 0.5) end
		end
		table.insert(line, `{lod}: ствол {a} листва {b} {math.floor((os.clock() - since) * 1000)} мс`)
		local low, high = 99, -99
		for i = 2, #t.wood.v, 3 do low, high = math.min(low, t.wood.v[i]), math.max(high, t.wood.v[i]) end
		assert(low < 0 and high > t.high * 0.5, `{name}: ствол от {low} до {high}`)
	end
	assert(F.tree(name, 3, 2).wood.v[40] == F.tree(name, 3, 2).wood.v[40])
	print(name, table.concat(line, "   "))
end
for lod = 1, 3 do
	local b = F.bush(2, lod, 12)
	print("куст", check("bush", b.leaf, 2600) + check("bush", b.wood, 1000) + check("bloom", (b :: any).bloom, 200), "изгородь", check("hedge", F.hedge(1, lod, 3, 2.6, 3.1), 1800), "камень", check("rock", F.rock(5, lod, 0.5), 2100))
end
for kind in F.grasses do for lod = 1, 2 do print(kind, lod, check(kind, F.grass(kind, 1, 7, lod), 1300)) end end
for _, kind in { "tuft", "leaf", "twig" } do check(kind, F.bit(kind, 1), 130) end
print("цветы", check("flowers", F.flowers(1, 1, 9, 3), 400), "папоротник", check("fern", F.fern(1, 1), 600), "гриб", check("mushroom", F.mushroom(1), 400), "пень", check("stump", F.stump(1, false), 900), "бревно", check("log", F.stump(1, true), 500))
print("OK: растения и камни")
