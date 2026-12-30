-- Раскраски и наклейки: luau tests/paints.luau
local Paints = require("../src/shared/Paints")

-- Как цвет видят при разных видах цветовой слепоты (матрицы Machado, 2009, полная форма), потом разница в пространстве Lab.
local SIGHT = {
	["обычное"] = { 1, 0, 0, 0, 1, 0, 0, 0, 1 },
	["протанопия"] = { 0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998 },
	["дейтеранопия"] = { 0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.01182, 0.04294, 0.968881 },
	["тританопия"] = { 1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.3039 },
}
local function lab(rgb: { number }, m: { number }): { number }
	local l = {}
	for i, c in rgb do
		c /= 255
		l[i] = if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
	end
	local s = {}
	for i = 0, 2 do
		s[i + 1] = math.clamp(m[i * 3 + 1] * l[1] + m[i * 3 + 2] * l[2] + m[i * 3 + 3] * l[3], 0, 1)
	end
	local function f(t: number): number
		return if t > 0.008856 then t ^ (1 / 3) else 7.787 * t + 16 / 116
	end
	local x = f((0.4124 * s[1] + 0.3576 * s[2] + 0.1805 * s[3]) / 0.9505)
	local y = f(0.2126 * s[1] + 0.7152 * s[2] + 0.0722 * s[3])
	local z = f((0.0193 * s[1] + 0.1192 * s[2] + 0.9505 * s[3]) / 1.089)
	return { 116 * y - 16, 500 * (x - y), 200 * (y - z) }
end
local function apart(a: { number }, b: { number }, m: { number }): number
	local p, q = lab(a, m), lab(b, m)
	return math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 + (p[3] - q[3]) ^ 2)
end

for name, m in SIGHT do
	for i, a in Paints.list do
		assert(apart(a.body, a.trim, m) > 30, `{name}: у «{a.name}» узор сливается с кузовом`)
		for j = i + 1, #Paints.list do
			local b = Paints.list[j]
			assert(apart(a.body, b.body, m) > 18, `{name}: «{a.name}» и «{b.name}» похожи, {apart(a.body, b.body, m)}`)
		end
	end
end

-- Детали: не больше предела, все на машине, соседние плоские слои не в одной плоскости.
local plain = {}
for _, p in Paints.list do
	local own = Paints.rows(p.id)
	assert(#own >= 12, p.name .. ": слишком пусто")
	for _, sticker in Paints.stickers do
		local rows = Paints.rows(p.id, sticker.id)
		assert(#rows <= Paints.LIMIT, `{p.name} и {sticker.name}: деталей {#rows}`)
		for i, r in rows do
			assert(math.abs(r.at[1]) < 2.7 and r.at[2] > 0.5 and r.at[2] < 4 and r.at[3] > -3 and r.at[3] < 4.3, `{p.name}: деталь {i} не на машине`)
			for k = 1, 3 do
				assert(r.size[k] >= 0.04 and r.size[k] < 3.3, `{p.name}: размер детали {i}`)
			end
			for j = i + 1, #rows do
				local o = rows[j]
				-- Одна и та же плоскость и рисунки налезают друг на друга: будет мерцать.
				for k = 1, 3, 2 do
					local a, b = r.at, o.at
					local flat = r.size[k] < 0.1 and o.size[k] < 0.1 and r.shape == "box" and o.shape == "box"
					local u = if k == 1 then 3 else 1
					if flat and math.abs(a[k] + r.size[k] / 2 * math.sign(a[k]) - b[k] - o.size[k] / 2 * math.sign(b[k])) < 0.002 then
						local gap = math.max(math.abs(a[u] - b[u]) - (r.size[u] + o.size[u]) / 2, math.abs(a[2] - b[2]) - (r.size[2] + o.size[2]) / 2)
						assert(gap > -0.02 or table.concat(r.color, " ") == table.concat(o.color, " "), `{p.name} {sticker.name}: детали {i} и {j} мерцают`)
					end
				end
			end
		end
	end
	-- Эхо в раскраске остаётся эхом: ближе к цвету эха, чем к самой машине.
	local echo = Paints.echo(p.id)
	for name, m in SIGHT do
		assert(apart(echo, Paints.ECHO, m) < 30 and apart(echo, p.body, m) > 25, `{name}: эхо «{p.name}» {apart(echo, Paints.ECHO, m)} {apart(echo, p.body, m)}`)
	end
	plain[p.id] = #own
end
assert(#Paints.stickers == 8 and #Paints.rows(nil, nil) == 0 and #Paints.rows("нет", "нет") == 0)
assert(Paints.hasSticker("star") and not Paints.hasSticker(5) and not Paints.hasSticker("нет"))
for _, s in Paints.stickers do
	assert(Paints.hasSticker(s.id), s.name)
end
print("OK: раскраски", plain.ametist, plain.kover, plain.zavod, plain.dozor)
