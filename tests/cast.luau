-- Персонажи шахты, аула и кухни: запуск luau -O2 --codegen tests/cast.luau
-- Не слишком ли много деталей, есть ли голова и руки (или вещь вместо рук), стоит ли на полу, не мерцают ли детали и виден ли на любом фоне.
local CASTS = {
	Mine = { "ametist", "izumrud", "malahit", "opal", "pirit", "rubin", "sapfir", "yantar" },
	Aul = { "amina", "leila", "madina", "murad", "rashid", "ruslan", "timur", "zara" },
	Kitchen = { "aqua", "baty", "klesh", "lumen", "manta", "mayak", "naut", "okto" },
}
local LIMIT, TOGETHER = 380, 1900 -- деталей у одного и у восьмерых вместе: в поездке они сидят в одной машине
local problems = {}
local function check(ok: any, words: string)
	if not ok then
		table.insert(problems, words)
	end
end

local function bright(c: { number }): number -- светлота от 0 до 100
	local y = 0
	for i, k in { 0.2126, 0.7152, 0.0722 } do
		y += k * (c[i] / 255) ^ 2.2
	end
	return if y > 0.008856 then 116 * y ^ (1 / 3) - 16 else 903 * y
end

type Face = { n: { number }, o: number, at: { number }, u: { number }, v: { number }, hu: number, hv: number, color: string }
local function dot(a: { number }, b: { number }): number
	return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end
-- Два прямоугольника в одной плоскости налезают друг на друга?
local function cross(a: Face, b: Face): boolean
	local d = { b.at[1] - a.at[1], b.at[2] - a.at[2], b.at[3] - a.at[3] }
	for _, axis in { a.u, a.v, b.u, b.v } do
		local reach = math.abs(dot(a.u, axis)) * a.hu + math.abs(dot(a.v, axis)) * a.hv + math.abs(dot(b.u, axis)) * b.hu + math.abs(dot(b.v, axis)) * b.hv
		if math.abs(dot(d, axis)) > reach - 0.03 then
			return false
		end
	end
	return true
end

for map, ids in CASTS do
	local all = 0
	for _, id in ids do
		local rows = require(`../src/shared/{map}Cast/{id}`) :: { any }
		local who = map .. " " .. id
		all += #rows
		check(#rows <= LIMIT, `{who}: деталей {#rows}`)
		local names, low, faces = {}, math.huge, {} :: { Face }
		local area, onDark, onLight = 0, 0, 0
		for _, r in rows do
			local s, c = r[3], r[4]
			names[r[1]] = true
			local axes = {}
			for k = 0, 2 do
				axes[k + 1] = { c[4 + k], c[7 + k], c[10 + k] }
			end
			local half = 0
			for k = 1, 3 do
				half += math.abs(axes[k][2]) * s[k] / 2
			end
			low = math.min(low, c[2] - half)
			local size = s[1] * s[2] + s[2] * s[3] + s[1] * s[3]
			local light = bright(r[5])
			area += size
			onDark += if light > 40 then size else 0 -- ночной пол примерно 15
			onLight += if light < 68 then size else 0 -- снег и облака примерно 95
			if r[2] == "Block" then
				for k = 1, 3 do
					local u, v = k % 3 + 1, (k + 1) % 3 + 1
					for _, side in { -1, 1 } do
						local n = { axes[k][1] * side, axes[k][2] * side, axes[k][3] * side }
						local at = { c[1] + n[1] * s[k] / 2, c[2] + n[2] * s[k] / 2, c[3] + n[3] * s[k] / 2 }
						if s[u] > 0.12 and s[v] > 0.12 then
							table.insert(faces, { n = n, o = dot(n, at), at = at, u = axes[u], v = axes[v], hu = s[u] / 2, hv = s[v] / 2, color = table.concat(r[5], ",") })
						end
					end
				end
			end
		end
		check(names.Head, who .. ": нет головы")
		check(names.Arm_L or names.Arm_R or names.Prop, who .. ": в танце двигать нечего")
		check(math.abs(low) < 0.25, `{who}: стоит на высоте {low}`)
		check(onDark / area > 0.3 and onLight / area > 0.15, `{who}: на тёмном видно {onDark / area}, на светлом {onLight / area}`)
		local flicker = 0
		for i, a in faces do
			for j = i + 1, #faces do
				local b = faces[j]
				if a.color ~= b.color and math.abs(a.o - b.o) < 0.003 and dot(a.n, b.n) > 0.9999 and cross(a, b) then
					flicker += 1
				end
			end
		end
		check(flicker == 0, `{who}: мерцает пар граней {flicker}`)
	end
	check(all <= TOGETHER, `{map}: вместе {all} деталей`)
	print(map, all)
end
assert(#problems == 0, "\n" .. table.concat(problems, "\n"))
print("OK: персонажи")
