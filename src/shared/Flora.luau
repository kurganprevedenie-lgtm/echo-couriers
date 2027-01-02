--!native
--!optimize 2
-- Деревья, кусты, трава, цветы и камни из формул (klarik9107). Чужих моделей и картинок нет.
-- Без Roblox API, тест tests/flora.luau. В сетки превращает src/client/MeshForge.luau, по карте ставит src/client/NatureView.client.luau.
-- Сетка: v точки, n нормали, c цвета (по 3 числа на точку), f треугольники (номера точек с единицы). Цвет умножается на Color детали.
export type Mesh = { v: { number }, n: { number }, c: { number }, f: { number } }
-- Дерево: ствол с ветвями, места для веток с листвой (spots) и вся крона одной простой сеткой (leaf, только для дальних).
-- Ветки с листвой (Flora.spray) одни на всю породу: памяти под сетки мало, а так у каждой ветки свой наклон, размер, оттенок и такт ветра.
-- spot: x, y, z, куда смотрит (yaw, pitch), размер, яркость, номер формы.
export type Spot = { x: number, y: number, z: number, yaw: number, pitch: number, size: number, tone: number, shape: number }
export type Tree = { wood: Mesh, leaf: Mesh?, spots: { Spot }, high: number, wide: number }
type Rest = (() -> ())?
local Flora = {}

local floor, sin, cos, sqrt, min, max, abs, pi = math.floor, math.sin, math.cos, math.sqrt, math.min, math.max, math.abs, math.pi
local noise = math.noise

-- Случайные числа, одинаковые каждый раз.
local function dice(seed: number): () -> number
	local s = (seed * 7919 + 12347) % 2147483647
	for _ = 1, 3 do
		s = s * 48271 % 2147483647
	end
	return function()
		s = s * 48271 % 2147483647
		return s / 2147483647
	end
end
Flora.dice = dice

local function mesh(): Mesh
	return { v = {}, n = {}, c = {}, f = {} }
end
Flora.mesh = mesh
local function unit(x: number, y: number, z: number): (number, number, number)
	local d = sqrt(x * x + y * y + z * z)
	if d < 1e-6 then
		return 0, 1, 0
	end
	return x / d, y / d, z / d
end
local function put(m: Mesh, x, y, z, nx, ny, nz, r, g, b): number
	local v, n, c = m.v, m.n, m.c
	local i = #v
	v[i + 1], v[i + 2], v[i + 3] = x, y, z
	n[i + 1], n[i + 2], n[i + 3] = nx, ny, nz
	c[i + 1], c[i + 2], c[i + 3] = min(max(r, 0), 1), min(max(g, 0), 1), min(max(b, 0), 1)
	return i // 3 + 1
end
Flora.put = put
local function tri(m: Mesh, a: number, b: number, c: number)
	local f = m.f
	local i = #f
	f[i + 1], f[i + 2], f[i + 3] = a, b, c
end
Flora.tri = tri
-- Треугольник лицом туда же, куда смотрит нормаль первой точки: иначе Roblox осветит его как изнанку.
local function face(m: Mesh, a: number, b: number, c: number)
	local v, n = m.v, m.n
	local i, j, k = a * 3 - 2, b * 3 - 2, c * 3 - 2
	local ux, uy, uz = v[j] - v[i], v[j + 1] - v[i + 1], v[j + 2] - v[i + 2]
	local wx, wy, wz = v[k] - v[i], v[k + 1] - v[i + 1], v[k + 2] - v[i + 2]
	local d = (uy * wz - uz * wy) * n[i] + (uz * wx - ux * wz) * n[i + 1] + (ux * wy - uy * wx) * n[i + 2]
	if d < 0 then tri(m, a, c, b) else tri(m, a, b, c) end
end
Flora.face = face

-- Нормали по самим граням: для камней и зверей.
function Flora.smooth(m: Mesh)
	local v, n, f = m.v, m.n, m.f
	for i = 1, #n do
		n[i] = 0
	end
	for i = 1, #f, 3 do
		local a, b, c = f[i] * 3 - 2, f[i + 1] * 3 - 2, f[i + 2] * 3 - 2
		local ux, uy, uz = v[b] - v[a], v[b + 1] - v[a + 1], v[b + 2] - v[a + 2]
		local wx, wy, wz = v[c] - v[a], v[c + 1] - v[a + 1], v[c + 2] - v[a + 2]
		local x, y, z = uy * wz - uz * wy, uz * wx - ux * wz, ux * wy - uy * wx
		for _, k in { a, b, c } do
			n[k] += x
			n[k + 1] += y
			n[k + 2] += z
		end
	end
	for i = 1, #n, 3 do
		n[i], n[i + 1], n[i + 2] = unit(n[i], n[i + 1], n[i + 2])
	end
end

-- Деревья ------------------------------------------------------------------------------
-- high: высота, wide: радиус кроны, from: откуда начинается крона (доля высоты), trunk: толщина у земли, lean: наклон, droop: ветви свисают.
-- bark: цвет коры, furrow: глубина борозд, leaf: длина листа, slim: ширина листа к длине, lobes: зубцы, leaves: сколько листьев вблизи, top: форма кроны (1 шар, 2 высокая, 3 конус).
export type Kind = { high: number, wide: number, from: number, trunk: number, lean: number, droop: number, bark: { number }, furrow: number, leaf: number, slim: number, lobes: number, leaves: number, top: number, sprays: number, form: string, snow: number? }
Flora.kinds = {
	oak = { high = 14, wide = 6, from = 0.28, trunk = 0.72, lean = 0.05, droop = 0.1, bark = { 0.45, 0.36, 0.28 }, furrow = 0.16, leaf = 0.66, slim = 0.55, lobes = 1, leaves = 4200, top = 1, sprays = 28, form = "broad" },
	maple = { high = 14, wide = 5, from = 0.26, trunk = 0.5, lean = 0.04, droop = 0.05, bark = { 0.5, 0.43, 0.36 }, furrow = 0.1, leaf = 0.66, slim = 0.75, lobes = 1, leaves = 3770, top = 2, sprays = 26, form = "broad" },
	birch = { high = 16, wide = 3.9, from = 0.3, trunk = 0.33, lean = 0.06, droop = 0.55, bark = { 0.92, 0.9, 0.85 }, furrow = 0.03, leaf = 0.52, slim = 0.66, lobes = 0, leaves = 4455, top = 2, sprays = 27, form = "broad" },
	willow = { high = 12, wide = 5.6, from = 0.36, trunk = 0.6, lean = 0.1, droop = 1.3, bark = { 0.44, 0.38, 0.3 }, furrow = 0.14, leaf = 0.95, slim = 0.2, lobes = 0, leaves = 4250, top = 1, sprays = 25, form = "broad" },
	apple = { high = 9, wide = 4.4, from = 0.3, trunk = 0.4, lean = 0.1, droop = 0.25, bark = { 0.47, 0.39, 0.33 }, furrow = 0.09, leaf = 0.52, slim = 0.6, lobes = 0, leaves = 3410, top = 1, sprays = 22, form = "broad" },
	young = { high = 8, wide = 2.2, from = 0.35, trunk = 0.15, lean = 0.08, droop = 0.1, bark = { 0.5, 0.42, 0.33 }, furrow = 0.02, leaf = 0.42, slim = 0.6, lobes = 0, leaves = 1320, top = 2, sprays = 12, form = "broad" },
	dry = { high = 12, wide = 4.4, from = 0.3, trunk = 0.45, lean = 0.12, droop = 0, bark = { 0.56, 0.52, 0.47 }, furrow = 0.14, leaf = 0.6, slim = 0.5, lobes = 0, leaves = 12, top = 1, sprays = 1, form = "broad" },
	pine = { high = 17, wide = 3.9, from = 0.3, trunk = 0.42, lean = 0.03, droop = -0.1, bark = { 0.55, 0.37, 0.25 }, furrow = 0.12, leaf = 0.75, slim = 0.05, lobes = 0, leaves = 3750, top = 2, sprays = 25, form = "needle" },
	spruce = { high = 16, wide = 3.5, from = 0.06, trunk = 0.4, lean = 0.01, droop = 0.35, bark = { 0.42, 0.33, 0.27 }, furrow = 0.08, leaf = 0.8, slim = 0.06, lobes = 0, leaves = 3900, top = 3, sprays = 13, form = "needle" },
	palm = { high = 13, wide = 5.6, from = 0.9, trunk = 0.4, lean = 0.16, droop = 1, bark = { 0.6, 0.5, 0.38 }, furrow = 0.06, leaf = 1.7, slim = 0.1, lobes = 0, leaves = 900, top = 1, sprays = 14, form = "palm" },
} :: { [string]: Kind }

Flora.kinds.snowy = table.clone(Flora.kinds.spruce) -- ель под снегом: цвет хвои уже внутри
Flora.kinds.snowy.snow = 0.42

-- Круглая трубка по точкам {x, y, z, радиус}: ветка, ствол, корень. paint(доля длины, угол) даёт яркость и сдвиг радиуса.
local function tube(m: Mesh, path: { { number } }, sides: number, bark: { number }, paint: ((number, number, number, number, number) -> (number, number, number, number))?)
	local n = #path
	if n < 2 then
		return
	end
	local px, py, pz = 0, 0, 1
	local before = 0
	for i = 1, n do
		local p, a, b = path[i], path[max(i - 1, 1)], path[min(i + 1, n)]
		local dx, dy, dz = unit(b[1] - a[1], b[2] - a[2], b[3] - a[3])
		if i == 1 and abs(dz) > 0.9 then
			px, pz = 1, 0
		end
		local d = px * dx + py * dy + pz * dz -- «бок» переносим вдоль ветки, чтобы она не перекручивалась
		px, py, pz = unit(px - dx * d, py - dy * d, pz - dz * d)
		local qx, qy, qz = dy * pz - dz * py, dz * px - dx * pz, dx * py - dy * px
		local first = #m.v // 3
		for s = 0, sides - 1 do
			local w = s / sides * 2 * pi
			local cx, cy, cz = px * cos(w) + qx * sin(w), py * cos(w) + qy * sin(w), pz * cos(w) + qz * sin(w)
			local r, cr, cg, cb = p[4], bark[1], bark[2], bark[3]
			if paint then
				local grow
				grow, cr, cg, cb = paint(w, p[2], p[4], cx, cz)
				r *= grow
			end
			put(m, p[1] + cx * r, p[2] + cy * r, p[3] + cz * r, cx, cy, cz, cr, cg, cb)
		end
		if i > 1 then
			for s = 0, sides - 1 do
				local t = (s + 1) % sides
				local a1, a2, b1, b2 = before + s + 1, before + t + 1, first + s + 1, first + t + 1
				face(m, a1, b1, a2)
				face(m, a2, b1, b2)
			end
		end
		before = first
	end
end
Flora.tube = tube

-- Лист: сгиб по жилке, кончик чуть вниз. lod 1: четыре треугольника, дальше два.
-- d: куда растёт, s: куда смотрит бок, out: нормаль кроны (мягкий свет), tone: цвет.
local function leaf(m: Mesh, x, y, z, dx, dy, dz, sx, sy, sz, ox, oy, oz, long, slim, lod, r, g, b, lobes)
	local ux, uy, uz = sy * dz - sz * dy, sz * dx - sx * dz, sx * dy - sy * dx
	if uy < 0 then
		ux, uy, uz = -ux, -uy, -uz
	end
	local w = long * slim * 0.5
	-- Нормаль: наполовину листа, наполовину кроны. Так крона светлая снаружи, а каждый лист всё же отдельный.
	local nx, ny, nz = unit(ux * 0.55 + ox * 0.75, uy * 0.55 + oy * 0.75, uz * 0.55 + oz * 0.75)
	local hx, hy, hz = x + dx * long * 0.45, y + dy * long * 0.45, z + dz * long * 0.45
	local fold, tip = w * 0.3, long * 0.14
	if lod == 1 and lobes == 0 then -- овальный лист: самое широкое место ближе к черешку, половинки сложены по жилке
		local A = put(m, x, y, z, nx, ny, nz, r * 0.8, g * 0.78, b * 0.7)
		local T = put(m, x + dx * long, y + dy * long - tip, z + dz * long, nx, ny, nz, r * 1.1, g * 1.06, b * 0.9)
		for side = 1, -1, -2 do
			local k = if side == 1 then 1.06 else 0.84 -- половинки разной светлоты: видна жилка
			local px, py, pz = (sx * side * w + ux * fold), (sy * side * w + uy * fold), (sz * side * w + uz * fold)
			local B = put(m, x + dx * long * 0.3 + px * 0.96, y + dy * long * 0.3 + py * 0.96, z + dz * long * 0.3 + pz * 0.96, nx, ny, nz, r * k, g * k, b * k)
			local C = put(m, x + dx * long * 0.66 + px * 0.72, y + dy * long * 0.66 + py * 0.72 - tip * 0.35, z + dz * long * 0.66 + pz * 0.72, nx, ny, nz, r * k * 1.04, g * k * 1.03, b * k * 0.96)
			face(m, A, B, C)
			face(m, A, C, T)
		end
		return
	end
	local A = put(m, x, y, z, nx, ny, nz, r * 0.72, g * 0.72, b * 0.7)
	local L = put(m, hx + sx * w + ux * fold, hy + sy * w + uy * fold, hz + sz * w + uz * fold, nx, ny, nz, r, g, b)
	local R = put(m, hx - sx * w + ux * fold, hy - sy * w + uy * fold, hz - sz * w + uz * fold, nx, ny, nz, r * 0.94, g * 0.94, b * 0.92)
	local T = put(m, x + dx * long, y + dy * long - tip, z + dz * long, nx, ny, nz, r * 1.08, g * 1.06, b * 0.9)
	if lod == 1 then
		local M = put(m, hx, hy, hz, nx, ny, nz, r * 1.16 + 0.03, g * 1.13 + 0.03, b * 1.05) -- светлая жилка
		face(m, A, M, L) face(m, L, M, T) face(m, A, R, M) face(m, R, T, M)
		if lobes > 0 then -- боковые доли: дуб и клён
			for k = -1, 1, 2 do
				local E = put(m, hx + dx * long * 0.34 + sx * w * 1.25 * k, hy + dy * long * 0.34 + sy * w * 1.25 * k, hz + dz * long * 0.34 + sz * w * 1.25 * k, nx, ny, nz, r, g, b)
				face(m, M, E, if k == 1 then L else R)
			end
		end
	else
		face(m, A, T, L) face(m, A, R, T)
	end
end
Flora.leafAt = leaf

type Node = { x: number, y: number, z: number, up: number, r: number, kids: number, far: number }
type Bone = { nodes: { Node }, tips: { number }, roots: number }

-- Рост ветвей к свету (Space Colonization): в кроне рассыпаны точки света, ветки тянутся к ближайшим и делятся.
local function grow(k: Kind, seed: number, rest: Rest): Bone
	local rnd = dice(seed)
	local nodes: { Node } = {}
	local function node(x, y, z, up): number
		table.insert(nodes, { x = x, y = y, z = z, up = up, r = 0, kids = 0, far = if up > 0 then nodes[up].far + 1 else 0 })
		if up > 0 then
			nodes[up].kids += 1
		end
		return #nodes
	end
	local step = k.high * 0.032
	local base = k.high * k.from
	local aim = rnd() * 6.28
	local lx, lz = cos(aim) * k.lean, sin(aim) * k.lean
	-- Ствол: изгибается, идёт почти до макушки.
	local last, y, x, z = node(0, 0, 0, 0), 0, 0, 0
	local crown = base + (k.high - base) * (if k.top == 2 then 0.8 else 0.5)
	while y < crown do
		y += step
		x += (lx + noise(y * 0.3, seed * 1.7, 3.1) * 0.3) * step
		z += (lz + noise(y * 0.3, seed * 2.3, 8.4) * 0.3) * step
		last = node(x, y, z, last)
	end
	local trunk = #nodes
	-- Точки света: больше у поверхности кроны, с провалами.
	local light = {}
	local mid, half = (base + k.high) / 2, (k.high - base) / 2
	local cx, cz = x * 0.8, z * 0.8
	local tries = 0
	while #light < 520 and tries < 7000 do
		tries += 1
		local a, h, d = rnd() * 2 * pi, rnd() * 2 - 1, rnd() ^ 0.42
		local wide = if k.top == 2 then sqrt(max(1 - abs(h) ^ 2.4, 0)) * (1 - h * 0.22) else sqrt(max(1 - h * h, 0)) * (1 - h * 0.1)
		local bump = 0.84 + noise(cos(a) * 1.6 + seed, h * 1.8, sin(a) * 1.6) * 0.62 -- неровный силуэт
		local px, py, pz = cx + cos(a) * wide * d * k.wide * bump, mid + h * half * (0.9 + bump * 0.12), cz + sin(a) * wide * d * k.wide * bump
		if noise(px * 0.42, py * 0.42, pz * 0.42 + seed) > -0.28 then
			table.insert(light, { px, py, pz, 1e9, 0 })
		end
	end
	local function near(from: number)
		for _, p in light do
			for i = from, #nodes do
				local n = nodes[i]
				local d = (n.x - p[1]) ^ 2 + (n.y - p[2]) ^ 2 + (n.z - p[3]) ^ 2
				if d < p[4] and (i > trunk or n.y > base * 0.85) then
					p[4], p[5] = d, i
				end
			end
		end
	end
	near(1)
	local kill = (step * 1.7) ^ 2
	for _ = 1, 34 do
		local pull: { [number]: { number } } = {}
		for _, p in light do
			if p[5] > 0 then
				local n = nodes[p[5]]
				local dx, dy, dz = unit(p[1] - n.x, p[2] - n.y, p[3] - n.z)
				local q = pull[p[5]]
				if q then
					q[1] += dx q[2] += dy q[3] += dz
				else
					pull[p[5]] = { dx, dy, dz }
				end
			end
		end
		local from = #nodes + 1
		local order = {}
		for i in pull do
			table.insert(order, i)
		end
		table.sort(order)
		for _, i in order do
			local q, n = pull[i], nodes[i]
			if n.kids > 3 then
				continue
			end
			local out = min(n.far / 28, 1)
			local dx, dy, dz = unit(q[1] + (rnd() - 0.5) * 0.7, q[2] + (rnd() - 0.5) * 0.5 - k.droop * out * 0.6, q[3] + (rnd() - 0.5) * 0.7)
			node(n.x + dx * step, n.y + dy * step, n.z + dz * step, i)
		end
		if #nodes < from then
			break
		end
		near(from)
		for i = #light, 1, -1 do
			if light[i][4] < kill then
				table.remove(light, i)
			end
		end
		if rest then
			rest()
		end
		if #light == 0 or #nodes > 1300 then
			break
		end
	end
	-- Ветки растут рывками: сглаживаем изломы, развилки остаются на месте.
	for _ = 1, 3 do
		local sx, sy, sz, count = table.create(#nodes, 0), table.create(#nodes, 0), table.create(#nodes, 0), table.create(#nodes, 0)
		for i, n in nodes do
			if n.up > 0 then
				sx[n.up] += n.x sy[n.up] += n.y sz[n.up] += n.z count[n.up] += 1
			end
		end
		for i = trunk + 1, #nodes do
			local n, p, c = nodes[i], nodes[nodes[i].up], count[i]
			if c > 0 then
				n.x, n.y, n.z = n.x * 0.5 + p.x * 0.25 + sx[i] / c * 0.25, n.y * 0.5 + p.y * 0.25 + sy[i] / c * 0.25, n.z * 0.5 + p.z * 0.25 + sz[i] / c * 0.25
			end
		end
	end
	-- Толщина: ветка толще того, что на ней выросло (закон Леонардо).
	local tips = {}
	for i = #nodes, 1, -1 do
		local n = nodes[i]
		if n.kids == 0 then
			n.r = 0.022 * k.high / 14
			table.insert(tips, i)
		else
			n.r = n.r ^ (1 / 2.3)
		end
		if n.up > 0 then
			nodes[n.up].r += n.r ^ 2.3
		end
	end
	local scale = k.trunk / max(nodes[1].r, 0.01)
	for i, n in nodes do
		local thick = n.r * scale
		n.r = if i <= trunk then thick * (1 - n.y / k.high * 0.3) else max(thick * 0.9, 0.02)
	end
	return { nodes = nodes, tips = tips, roots = trunk }
end

-- Кора: борозды вдоль ствола, у земли шире (корневая шейка), на северной стороне мох. У берёзы чёрные чёрточки.
local function barkPaint(k: Kind, seed: number, name: string)
	local lobes = 4 + seed % 3
	local rough = k.furrow / k.trunk
	return function(w: number, y: number, r: number, cx: number, cz: number): (number, number, number, number)
		local flare = math.exp(-max(y, 0) / (k.trunk * 1.3))
		local ridge = 1 - abs(noise(cos(w) * 2.6 + seed, y * 0.35, sin(w) * 2.6)) * 2.4 -- гребни коры
		local deep = ridge * rough * 0.6 + noise(cos(w) * 6, y * 0.9, sin(w) * 6 + seed) * rough * 0.5
		local grow = 1 + deep * min(r / k.trunk, 1) * 1.2 + flare * (0.5 + 0.55 * cos(w * lobes + seed))
		local tone = 0.72 + ridge * 0.34 + noise(w, y * 1.3, seed) * 0.16
		local cr, cg, cb = k.bark[1] * tone, k.bark[2] * tone, k.bark[3] * tone
		if name == "birch" then
			local mark = noise(w * 0.8 + seed, y * 2.6, 4.4)
			local dark = if mark > 0.24 or y < 0.7 and ridge < 0.6 then 0.24 else 1
			tone = (0.92 + noise(w * 2, y * 5, 1) * 0.1) * dark
			cr, cg, cb = k.bark[1] * tone, k.bark[2] * tone, k.bark[3] * tone
		elseif name == "pine" and y > k.high * 0.35 then
			cr, cg = cr * 1.25, cg * 1.08 -- рыжий верх сосны
		end
		local moss = max(0, min((noise(cx * 2 + seed, y * 0.8, cz * 2) + cz * 0.5 - y * 0.16 + 0.1) * 2, 0.75))
		if name ~= "palm" then
			cr, cg, cb = cr + (0.3 - cr) * moss, cg + (0.42 - cg) * moss, cb + (0.18 - cb) * moss
		end
		return grow, cr, cg, cb
	end
end

-- Корни: расходятся от ствола, извиваются и уходят в землю.
local function roots(m: Mesh, k: Kind, rnd: () -> number, lod: number, paint: any)
	local count = if lod == 1 then 6 else 3
	for i = 1, count do
		local a = (i + rnd() * 0.6) / count * 2 * pi
		local long = k.trunk * (2.3 + rnd() * 1.8)
		local path = {}
		local steps = if lod == 1 then 4 else 2
		for s = 0, steps do
			local t = s / steps
			a += (rnd() - 0.5) * 0.35
			local d = k.trunk * 0.55 + long * t
			table.insert(path, { cos(a) * d, k.trunk * (0.5 * (1 - t) ^ 1.6 - 0.3 * t), sin(a) * d, k.trunk * (0.36 * (1 - t * 0.75)) })
		end
		tube(m, path, if lod == 1 then 5 else 3, k.bark, function(w, _, _, cx, cz)
			local _, r, g, b = paint(w, 0.4, 0.1, cx, cz)
			return 1, r * 0.9, g * 0.9, b * 0.9
		end)
	end
end

local function broad(name: string, k: Kind, seed: number, lod: number, rest: Rest): Tree
	local bone = grow(k, seed, rest)
	local nodes = bone.nodes
	local rnd = dice(seed + 77)
	local wood, green = mesh(), mesh()
	local paint = barkPaint(k, seed, name)
	-- Ветви цепочками: самая толстая ветка продолжает цепочку, остальные начинают свои от того же узла.
	local heavy: { [number]: number } = {}
	for i, n in nodes do
		if n.up > 0 and (not heavy[n.up] or nodes[heavy[n.up]].r < n.r) then
			heavy[n.up] = i
		end
	end
	local thin = if lod == 1 then min(0.07, k.trunk * 0.2) elseif lod == 2 then min(0.13, k.trunk * 0.27) else min(0.24, k.trunk * 0.45)
	for i, n in nodes do
		if (n.up == 0 or heavy[n.up] ~= i) and (n.up == 0 or n.r > thin) then
			local path = {}
			if n.up > 0 then -- начало прячется внутри родителя: ветка и правда растёт из ствола
				local p = nodes[n.up]
				table.insert(path, { p.x, p.y, p.z, min(n.r * 1.35, p.r * 0.95) })
			end
			local at: number? = i
			while at do
				local q = nodes[at]
				if q.r < thin * 0.7 and #path > 1 then
					table.insert(path, { q.x, q.y, q.z, q.r * 0.4 })
					break
				end
				table.insert(path, { q.x, q.y, q.z, q.r })
				at = heavy[at]
			end
			if n.up == 0 and lod < 3 then -- у земли точек больше: видно, как ствол расширяется
				local a, b = path[1], path[2]
				for s = 5, 1, -1 do
					local t = (s / 6) ^ 1.4
					table.insert(path, 2, { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] })
				end
				path[1][2] = -k.trunk * 0.4
			end
			local main = n.up == 0
			tube(wood, path, if main then ({ 16, 7, 4 })[lod] elseif n.r > 0.16 then ({ 6, 4, 3 })[lod] else 3, k.bark, paint)
		end
	end
	if rest then rest() end
	if lod < 3 then
		roots(wood, k, rnd, lod, paint)
		for _ = 1, if lod == 1 then 3 else 0 do -- обломанные сучки
			local p = nodes[floor(bone.roots * (0.3 + rnd() * 0.45)) + 1]
			local a, long = rnd() * 6.28, p.r * (1.6 + rnd() * 1.4)
			tube(wood, { { p.x, p.y, p.z, p.r * 0.34 }, { p.x + cos(a) * long, p.y + long * 0.35, p.z + sin(a) * long, p.r * 0.2 }, { p.x + cos(a) * long * 1.04, p.y + long * 0.38, p.z + sin(a) * long * 1.04, 0.01 } }, 5, { 0.66, 0.54, 0.38 })
		end
	end
	-- Места для веток с листвой: самые дальние друг от друга концы ветвей.
	local twigs, spots = {}, {}
	for i, n in nodes do
		if i > bone.roots and n.r < k.trunk * 0.3 then
			table.insert(twigs, { x = n.x, y = n.y, z = n.z, d = 1e9, n = n })
		end
	end
	local mid = k.high * (1 + k.from) / 2
	local half = k.high * (1 - k.from) / 2
	local top = nodes[bone.roots]
	local last: any = { x = top.x, y = 0, z = top.z } -- первая ветка: на самой макушке
	for j = 1, if k.leaves < 100 then 0 else k.sprays do
		local far = nil
		for _, t in twigs do
			t.d = min(t.d, (t.x - last.x) ^ 2 + (t.y - last.y) ^ 2 * 1.3 + (t.z - last.z) ^ 2)
			if not far or t.d > far.d then far = t end
		end
		if not far then break end
		last = far
		local up = nodes[far.n.up]
		local ox, oz = far.x - top.x * 0.6, far.z - top.z * 0.6
		local out = sqrt(ox * ox + oz * oz) / k.wide
		local high = (far.y - mid) / half
		local yaw = math.atan2(-(oz + (far.z - up.z) * 2), ox + (far.x - up.x) * 2) + (rnd() - 0.5) * 0.5
		local pitch = high * (1 - min(out, 1) * 0.6) * 0.9 - k.droop * 0.25 + (rnd() - 0.5) * 0.3
		local size = (0.82 + rnd() * 0.36) * (1 - max(high, 0) * 0.14)
		-- Ветка начинается чуть ближе к стволу, чем её конец: листва закрывает развилки.
		local back = Flora.reach(k) * size * 0.42
		table.insert(spots, { x = far.x - cos(yaw) * cos(pitch) * back, y = far.y - sin(pitch) * back, z = far.z + sin(yaw) * cos(pitch) * back, yaw = yaw, pitch = pitch, size = size,
			tone = 0.84 + high * 0.12 + min(out, 1) * 0.06 + (rnd() - 0.5) * 0.12, shape = j % 2 + 1 })
	end
	if lod == 3 then
		for _, t in spots do
			local ca, sa = cos(t.yaw), sin(t.yaw)
			local R = Flora.reach(k) * t.size
			local cx, cy, cz = t.x + ca * cos(t.pitch) * R * 0.5, t.y + sin(t.pitch) * R * 0.5, t.z - sa * cos(t.pitch) * R * 0.5
			for j = 1, 10 do
				local a, e = j * 2.4 + t.yaw, rnd() * 1.8 - 0.8
				local f = sqrt(max(1 - e * e, 0))
				local qx, qy, qz = cos(a) * f, e, sin(a) * f
				local x, y, z = cx + qx * R * 0.45, cy + qy * R * 0.34, cz + qz * R * 0.45
				local ox, oy, oz = unit(x - top.x * 0.6, (y - mid) * 0.9 + 1.4, z - top.z * 0.6)
				local dx, dy, dz = unit(qx + ox * 0.5, qy * 0.5 - 0.3 - k.droop, qz + oz * 0.5)
				local sx, sy, sz = unit(dz, (rnd() - 0.5) * 0.8, -dx)
				local tone = t.tone * (0.72 + (e + 0.8) * 0.16) * (0.84 + rnd() * 0.3)
				leaf(green, x - dx * 0.5, y - dy * 0.5, z - dz * 0.5, dx, dy, dz, sx, sy, sz, ox, oy, oz, k.leaf * 2.5, max(k.slim, 0.35), 2, tone, tone, tone * 0.94, 0)
			end
		end
	end
	return { wood = wood, leaf = if lod == 3 then green else nil, spots = spots, high = k.high, wide = k.wide }
end

-- Ветка с листвой: растёт вдоль +X, вверх +Y. Светлая сверху и на концах, тёмная внутри.
function Flora.reach(k: Kind): number
	return k.wide * 0.38 + 1
end
function Flora.spray(name: string, shape: number, lod: number, rest: Rest): Mesh
	local k = Flora.kinds[name]
	local rnd = dice(shape * 13 + 5)
	local m = mesh()
	local R = Flora.reach(k)
	local twig = { 0.62, 0.42, 0.34 }
	if k.form == "palm" then -- один лист пальмы
		local long = k.wide
		local rise = ({ 0.55, 0.3 })[shape]
		local function at(s: number): (number, number)
			return long * s * (1 - s * 0.14), long * (rise * s - (0.5 + rise * 0.5) * s * s)
		end
		local rib = {}
		for s = 0, if lod == 1 then 8 else 4 do
			local t = s / (if lod == 1 then 8 else 4)
			local x, y = at(t)
			table.insert(rib, { x, y, 0, 0.11 * (1 - t * 0.85) })
		end
		tube(m, rib, if lod == 1 then 5 else 3, { 0.85, 0.78, 0.5 })
		local pairs_ = ({ 34, 15 })[lod]
		for j = 2, pairs_ do
			local s = j / pairs_
			local x, y = at(s)
			local size = k.leaf * (0.45 + 0.8 * sin((0.12 + s * 0.8) * pi))
			for side = -1, 1, 2 do
				local w = side * (1.2 - s * 0.65)
				local dx, dy, dz = unit(cos(w), -0.3 - s * 0.3 + (rnd() - 0.5) * 0.3, sin(w))
				local tone = (0.72 + s * 0.24) * (0.86 + rnd() * 0.26)
				leaf(m, x, y, 0, dx, dy, dz, -sin(w) * 0.8, 0.5, cos(w) * 0.8, 0.2, 0.95, side * 0.25, size * (if rnd() < 0.06 then 0.5 else 1), k.slim * ({ 1.05, 2.2 })[lod], 2, tone * (if s > 0.9 then 1.25 else 1), tone, tone * 0.85, 0)
			end
		end
		return m
	end
	local ends = {}
	local arms = 7
	for i = 0, arms do
		local s = 0.18 + i / arms * 0.62
		local side = if i % 2 == 0 then 1 else -1
		local a = if i == arms then 0 else side * (0.95 - s * 0.5) + (rnd() - 0.5) * 0.3
		local long = R * (if i == arms then 0.34 else 0.62 - s * 0.3)
		local rise = (rnd() - 0.3) * 0.7
		local x0, y0 = R * s, R * (0.12 * s - 0.1 * s * s)
		local path = {}
		for q = 0, 2 do
			local t = q / 2
			local x, y, z = x0 + cos(a) * long * t, y0 + long * (rise * t - (0.3 + k.droop * 0.7) * t * t), sin(a) * long * t
			table.insert(path, { x, y, z, 0.035 * (1 - t * 0.7) })
			table.insert(ends, { x, y, z, cos(a), sin(a) })
		end
		if lod == 1 then
			tube(m, path, 3, twig)
		end
	end
	tube(m, { { 0, 0, 0, 0.07 }, { R * 0.45, R * 0.035, 0, 0.05 }, { R * 0.85, R * 0.03, 0, 0.02 } }, if lod == 1 then 4 else 3, twig)
	local needle = k.form == "needle"
	local want = floor(k.leaves / k.sprays * ({ 1, 0.5 })[lod])
	local big = ({ 1, 1.36 })[lod]
	for j = 1, want do
		local p = ends[(j * 5 + floor(rnd() * 2)) % #ends + 1]
		local a, e = j * 2.4, rnd() * 2 - 1
		local f = sqrt(1 - e * e)
		local off = (0.1 + rnd() ^ 1.4) * k.leaf * (if needle then 0.25 else 1.05)
		local x, y, z = p[1] + cos(a) * f * off, p[2] + e * off * 0.8 + off * 0.15 - k.droop * rnd() * R * 0.35, p[3] + sin(a) * f * off
		local ox, oy, oz = unit((x - R * 0.35) / R, y / R * 1.3 + 0.55, z / R) -- выпуклая подушка: свет сверху
		local dx, dy, dz = unit(p[4] * 0.6 + cos(a) * f, e * 0.5 - 0.3 - k.droop * 1.4, p[5] * 0.6 + sin(a) * f)
		local sx, sy, sz = unit(dz + (rnd() - 0.5) * 0.5, (rnd() - 0.5) * 0.9, -dx + (rnd() - 0.5) * 0.5)
		local deep = min(sqrt((x / R - 0.35) ^ 2 * 1.6 + (z / R) ^ 2 * 2.4 + (y / R) ^ 2 * 4), 1.1)
		local tone = (0.56 + deep * 0.32 + y / R * 0.3) * (0.86 + rnd() * 0.28)
		local warm = (rnd() - 0.45) * 0.14
		local r, g, b = tone * (1 + warm * 1.3), tone * (1 + warm * 0.25), tone * (1 - warm)
		if rnd() < 0.02 then
			r, g, b = tone * 1.3, tone * 0.82, tone * 0.5 -- подсохший лист
		end
		local size = k.leaf * big * (0.65 + rnd() * 0.6)
		if needle then -- пучок сосновых иголок
			for q = 1, if lod == 1 then 7 else 3 do
				local w, t = q * 2.4 + a, 0.25 + rnd() * 0.75
				local nx, ny, nz = unit(p[4] * 0.6 + cos(w) * t, 0.35 + rnd() * 0.5 - 0.1, p[5] * 0.6 + sin(w) * t)
				local wd = size * (if lod == 1 then 0.05 else 0.13)
				local A = put(m, x - sin(w) * wd, y, z + cos(w) * wd, ox, oy, oz, r * 0.66, g * 0.66, b * 0.66)
				local B = put(m, x + sin(w) * wd, y, z - cos(w) * wd, ox, oy, oz, r * 0.66, g * 0.66, b * 0.66)
				face(m, A, B, put(m, x + nx * size, y + ny * size, z + nz * size, ox, oy, oz, r * 1.1, g * 1.1, b))
			end
		else
			leaf(m, x, y, z, dx, dy, dz, sx, sy, sz, ox, oy, oz, size, k.slim, lod, r, g, b, k.lobes)
		end
		if rest and j % 60 == 0 then rest() end
	end
	return m
end

-- Ярус ели: шесть разлапистых ветвей вокруг ствола, радиус 1. Ярусы одной формы разного размера складываются в дерево.
function Flora.whorl(name: string, shape: number, lod: number): Mesh
	local k = Flora.kinds[name]
	local rnd = dice(shape * 17 + 3)
	local m = mesh()
	for b = 1, 7 do
		local a = (b + rnd() * 0.6) / 7 * 2 * pi
		local long = 0.78 + rnd() * 0.3
		local lift = (rnd() - 0.5) * 0.1
		local function at(s: number): (number, number, number)
			return cos(a) * long * s, lift * s - 0.42 * s * (1.2 - s * 0.72), sin(a) * long * s
		end
		local bough = {}
		for q = 0, if lod == 1 then 3 else 1 do
			local s = q / (if lod == 1 then 3 else 1)
			local x, y, z = at(s)
			table.insert(bough, { x, y, z, 0.022 * (1.15 - s) })
		end
		tube(m, bough, 3, { 0.6, 0.44, 0.34 })
		local tufts = ({ 24, 11 })[lod]
		for j = 1, tufts do
			local s = 0.08 + j / tufts * 0.92
			local x, y, z = at(s)
			local side = if j % 2 == 0 then 1 else -1
			local w = a + (if j == tufts then 0 else side * (0.75 + rnd() * 0.35))
			local size = (0.4 * (1.12 - s) + 0.13) * (0.85 + rnd() * 0.3)
			local ox, oy, oz = unit(cos(a) * 0.7, 0.8, sin(a) * 0.7)
			local tone = (0.5 + s * 0.42) * (0.85 + rnd() * 0.28)
			local r, g, c = tone, tone, tone * 0.95
			local function snow(): (number, number, number)
				if k.snow then
					local white = rnd() < k.snow
					return if white then 0.88 else tone * 0.2, if white then 0.93 else tone * 0.45, if white then 1 else tone * 0.36
				end
				return r, g, c
			end
			if lod == 1 then -- лапа: веточка и иголки в обе стороны
				local lx, lz = cos(w), sin(w)
				for q = 0, 4 do
					for e = -1, 1, 2 do
						local t = q / 5
						local px, py, pz = x + lx * size * t, y - size * 0.25 * t, z + lz * size * t
						local nr, ng, nb = snow()
						local v = w + e * 0.7
						local l = size * (0.42 - t * 0.16)
						local A = put(m, px - lx * 0.022, py, pz - lz * 0.022, ox, oy, oz, nr * 0.7, ng * 0.7, nb * 0.7)
						local B = put(m, px + lx * 0.03, py, pz + lz * 0.03, ox, oy, oz, nr * 0.8, ng * 0.8, nb * 0.8)
						face(m, A, B, put(m, px + cos(v) * l, py - l * 0.16, pz + sin(v) * l, ox, oy, oz, nr * 1.12, ng * 1.12, nb))
					end
				end
			else
				local nr, ng, nb = snow()
				leaf(m, x, y, z, cos(w), -0.28, sin(w), -sin(w), 0.08, cos(w), ox, oy, oz, size * 1.15, 0.5, 2, nr, ng, nb, 0)
			end
		end
	end
	return m
end

-- Ель: прямой ствол и ярусы (Flora.whorl). spots: size это радиус яруса.
local function needle(name: string, k: Kind, seed: number, lod: number, rest: Rest): Tree
	local rnd = dice(seed + 5)
	local wood, green = mesh(), mesh()
	local paint = barkPaint(k, seed, name)
	local aim = rnd() * 6.28
	local function axis(y: number): (number, number)
		return cos(aim) * k.lean * y + noise(y * 0.2, seed, 1) * 0.4, sin(aim) * k.lean * y + noise(y * 0.2, seed, 6) * 0.4
	end
	local x0, z0 = axis(0)
	local path = {}
	local cuts = ({ 20, 8, 3 })[lod]
	for i = 0, cuts do
		local y = k.high * (i / cuts) ^ 1.25
		local x, z = axis(y)
		table.insert(path, { x - x0, if i == 0 then -0.3 else y, z - z0, k.trunk * (1 - y / k.high) ^ 0.85 + 0.03 })
	end
	tube(wood, path, ({ 14, 7, 4 })[lod], k.bark, paint)
	if lod < 3 then
		roots(wood, k, rnd, lod, paint)
	end
	local spots = {}
	local base = k.high * k.from + 1.4
	for t = 0, k.sprays - 1 do
		local h = t / (k.sprays - 1)
		local y = base + (k.high * 0.985 - base) * h ^ 0.92
		local x, z = axis(y)
		local size = (k.wide * (1 - h) ^ 0.82 + 0.5) * (0.88 + rnd() * 0.24)
		table.insert(spots, { x = x - x0, y = y, z = z - z0, yaw = t * 2.4 + rnd(), pitch = (rnd() - 0.5) * 0.1, size = size, tone = 0.84 + h * 0.18 + (rnd() - 0.5) * 0.08, shape = t % 2 + 1 })
		if lod == 3 then
			for b = 1, 8 do
				local a = b / 8 * 6.283 + t * 2.4
				local r, g, c = spots[#spots].tone * (0.8 + rnd() * 0.25), 0, 0
				g, c = r, r * 0.95
				if k.snow then
					local white = rnd() < k.snow
					r, g, c = if white then 0.88 else r * 0.2, if white then 0.93 else g * 0.45, if white then 1 else c * 0.36
				end
				local dx, dy, dz = unit(cos(a), -0.36, sin(a))
				leaf(green, x - x0, y, z - z0, dx, dy, dz, -sin(a), 0, cos(a), cos(a) * 0.7, 0.75, sin(a) * 0.7, size * (0.9 + rnd() * 0.3), 0.62, 2, r, g, c, 0)
			end
		end
	end
	return { wood = wood, leaf = if lod == 3 then green else nil, spots = spots, high = k.high, wide = k.wide }
end

-- Пальма: кольчатый наклонный ствол, листья дугами (Flora.spray).
local function palm(name: string, k: Kind, seed: number, lod: number, rest: Rest): Tree
	local rnd = dice(seed + 9)
	local wood, green = mesh(), mesh()
	local path = {}
	local cuts = ({ 36, 12, 4 })[lod]
	local top = k.high * 0.84
	for i = 0, cuts do
		local t = i / cuts
		table.insert(path, { k.lean * k.high * t * t, top * t - (if i == 0 then 0.3 else 0), noise(t * 2, seed, 0) * 0.5 * t, k.trunk * (1 - t * 0.42) * (if i % 2 == 0 and lod < 3 then 1.09 else 0.95) * (1 + 0.7 * math.exp(-t * 14)) })
	end
	tube(wood, path, ({ 11, 7, 4 })[lod], k.bark, function(w, y)
		local tone = 0.75 + (noise(w * 2, y * 3, seed) + 0.5) * 0.35
		return 1, k.bark[1] * tone, k.bark[2] * tone, k.bark[3] * tone
	end)
	local tip = path[#path]
	local spots = {}
	for f = 1, k.sprays do
		local a, old = f * 2.4 + rnd() * 0.3, f / k.sprays
		table.insert(spots, { x = tip[1], y = top - 0.1, z = tip[3], yaw = a, pitch = 0.62 - old * 1.15, size = 0.86 + rnd() * 0.26, tone = 1.06 - old * 0.2, shape = f % 2 + 1 })
		if lod == 3 then
			local tone = spots[f].tone
			for q = -1, 1, 2 do
				local dx, dy, dz = unit(cos(a + q * 0.16), 0.5 - old, -sin(a + q * 0.16))
				leaf(green, tip[1], top, tip[3], dx, dy, dz, sin(a), 0, cos(a), 0, 1, 0, k.wide * 0.95, 0.24, 2, tone, tone, tone * 0.85, 0)
			end
		end
	end
	if lod < 3 then
		for i = 1, 4 do -- кокосы
			local a = i * 1.7
			local x, y, z = tip[1] + cos(a) * 0.5, top - 0.35, tip[3] + sin(a) * 0.5
			tube(wood, { { x, y + 0.34, z, 0.05 }, { x, y + 0.2, z, 0.24 }, { x, y, z, 0.32 }, { x, y - 0.22, z, 0.24 }, { x, y - 0.34, z, 0.03 } }, 7, { 0.38, 0.27, 0.17 })
		end
	end
	return { wood = wood, leaf = if lod == 3 then green else nil, spots = spots, high = k.high, wide = k.wide }
end

-- lod: 1 вплотную, 2 обычная камера, 3 вдали.
function Flora.tree(name: string, seed: number, lod: number, rest: Rest): Tree
	local k = Flora.kinds[name]
	return (if name == "spruce" or k.snow then needle elseif k.form == "palm" then palm else broad)(name, k, seed, lod, rest)
end

-- Куст: несколько стеблей от земли, на них побеги с листьями. Радиус 1, высота около 1.7. bloom: сколько цветов.
function Flora.bush(seed: number, lod: number, bloom: number, rest: Rest): Tree
	local rnd = dice(seed + 31)
	local wood, green = mesh(), mesh()
	local tips = {}
	for i = 1, 9 do
		local a, out = i * 2.4 + rnd() * 0.5, 0.25 + rnd() * 0.65
		local high = 1.45 - out * 0.65 + rnd() * 0.25
		local path = {}
		for s = 0, 4 do
			local t = s / 4
			local x, y, z = cos(a) * out * t ^ 1.2 + noise(t * 3, i, seed) * 0.12, high * t ^ 0.85, sin(a) * out * t ^ 1.2 + noise(t * 3, i, seed + 9) * 0.12
			table.insert(path, { x, y, z, 0.05 * (1 - t * 0.8) })
			if s > 0 then
				table.insert(tips, { x, y, z })
			end
		end
		if lod < 3 then
			tube(wood, path, if lod == 1 then 5 else 3, { 0.42, 0.34, 0.26 })
		end
	end
	local want = floor(330 * ({ 1, 0.7, 0.3 })[lod])
	local big = ({ 0.36, 0.42, 0.6 })[lod]
	for j = 1, want do
		local p = tips[(j * 5) % #tips + 1]
		local a, e = j * 2.4, rnd() * 1.7 - 0.6
		local f = sqrt(max(1 - e * e, 0))
		local off = 0.1 + rnd() * 0.42
		local x, y, z = p[1] + cos(a) * f * off, max(p[2] + e * off, 0.06), p[3] + sin(a) * f * off
		local ox, oy, oz = unit(x, y - 0.55, z)
		local dx, dy, dz = unit(ox + cos(a) * 0.7, oy * 0.6 + (rnd() - 0.45), oz + sin(a) * 0.7)
		local sx, sy, sz = unit(dz, (rnd() - 0.5) * 0.8, -dx)
		local deep = min(sqrt(x * x + (y - 0.7) ^ 2 + z * z), 1)
		local tone = (0.48 + deep * 0.46) * (0.84 + rnd() * 0.3)
		local warm = (rnd() - 0.4) * 0.16
		leaf(green, x, y, z, dx, dy, dz, sx, sy, sz, ox, oy, oz, big * (0.7 + rnd() * 0.6), 0.52, lod, tone * (1 + warm), tone, tone * (1 - warm), 0)
		if rest and j % 120 == 0 then rest() end
	end
	local flowers = mesh()
	for j = 1, bloom do
		local p = tips[(j * 7) % #tips + 1]
		local a = j * 2.4
		Flora.blossom(flowers, p[1] * 1.12 + cos(a) * 0.2, p[2] + 0.2, p[3] * 1.12 + sin(a) * 0.2, 0.11, rnd, 1, 1, 1)
	end
	return { wood = wood, leaf = green, high = 1.7, wide = 1, bloom = flowers } :: any
end

-- Цветок: пять лепестков и серединка, смотрит вверх.
function Flora.blossom(m: Mesh, x, y, z, size: number, rnd: () -> number, r, g, b)
	local turn = rnd() * 6.28
	local centre = put(m, x, y, z, 0, 1, 0, 1, 0.82, 0.25)
	for i = 0, 4 do
		local a = turn + i * 1.2566
		local L = put(m, x + cos(a - 0.5) * size * 0.72, y + size * 0.3, z + sin(a - 0.5) * size * 0.72, 0, 1, 0, r * 0.94, g * 0.94, b * 0.94)
		local T = put(m, x + cos(a) * size * 1.2, y + size * 0.18, z + sin(a) * size * 1.2, 0, 1, 0, r, g, b)
		local R = put(m, x + cos(a + 0.5) * size * 0.72, y + size * 0.3, z + sin(a + 0.5) * size * 0.72, 0, 1, 0, r * 0.9, g * 0.9, b * 0.9)
		face(m, centre, L, T)
		face(m, centre, T, R)
	end
end

-- Кувшинка: три венчика острых лепестков. Размер около 1.
function Flora.lily(): Mesh
	local m = mesh()
	for ring = 0, 2 do
		local count, long, rise = 9 - ring * 2, 0.5 - ring * 0.1, 0.14 + ring * 0.2
		for i = 1, count do
			local a = i / count * 2 * pi + ring * 0.4
			local ca, sa = cos(a), sin(a)
			local k = 0.84 + ring * 0.08
			local A = put(m, ca * 0.05, 0.02, sa * 0.05, 0, 1, 0, k, k * 0.86, k * 0.9)
			local L = put(m, ca * long * 0.6 - sa * 0.1, rise * 0.5, sa * long * 0.6 + ca * 0.1, ca * 0.3, 0.9, sa * 0.3, k, k, k)
			local R = put(m, ca * long * 0.6 + sa * 0.1, rise * 0.5, sa * long * 0.6 - ca * 0.1, ca * 0.3, 0.9, sa * 0.3, k * 0.94, k * 0.94, k * 0.94)
			local M = put(m, ca * long * 0.6, rise * 0.34, sa * long * 0.6, 0, 1, 0, k * 0.9, k * 0.86, k * 0.88)
			local T = put(m, ca * long, rise, sa * long, 0, 1, 0, 1, 0.94, 0.97)
			face(m, A, M, L) face(m, A, R, M) face(m, M, T, L) face(m, M, R, T)
		end
	end
	tube(m, { { 0, 0.02, 0, 0.09 }, { 0, 0.16, 0, 0.07 }, { 0, 0.2, 0, 0.01 } }, 7, { 1, 0.8, 0.25 })
	return m
end
-- Лист кувшинки: круг с вырезом, край чуть загнут, видны прожилки. Радиус 0.5.
function Flora.pad(): Mesh
	local m = mesh()
	local centre = put(m, 0, 0, 0, 0, 1, 0, 0.95, 1, 0.8)
	local before = nil
	local n = 26
	for i = 0, n do
		local a = 0.16 + i / n * (2 * pi - 0.32)
		local k = if i % 2 == 0 then 1.05 else 0.8
		local M = put(m, cos(a) * 0.32, 0, sin(a) * 0.32, 0, 1, 0, 0.9 * k, k, 0.8 * k)
		local r = 0.49 + sin(a * 5) * 0.012
		local E = put(m, cos(a) * r, 0.03 + sin(a * 3) * 0.012, sin(a) * r, 0, 1, 0, 0.84, 0.72, 0.6)
		if before then
			face(m, centre, before, M)
			face(m, before, before + 1, M)
			face(m, before + 1, E, M)
		end
		before = M
	end
	return m
end

-- Живая изгородь: листья на поверхности бруска 1 × 1 × 1, ветки торчат чуть наружу. Внутри остаётся тёмная середина.
function Flora.hedge(seed: number, lod: number, sx: number, sy: number, sz: number): Mesh
	local rnd = dice(seed + 3)
	local m = mesh()
	local want = ({ 440, 220, 90 })[lod]
	local big = ({ 0.44, 0.62, 0.92 })[lod]
	local faces = { { 1, 0, 0, sy * sz }, { -1, 0, 0, sy * sz }, { 0, 1, 0, sx * sz * 1.4 }, { 0, 0, 1, sx * sy * 0.5 }, { 0, 0, -1, sx * sy * 0.5 } }
	local all = 0
	for _, f in faces do all += f[4] end
	for _, f in faces do
		for _ = 1, floor(want * f[4] / all) do
			local a, b = rnd() - 0.5, rnd() - 0.5
			local x = if f[1] ~= 0 then f[1] * 0.5 * sx else a * sx
			local y = if f[2] ~= 0 then 0.5 * sy else (if f[1] ~= 0 then a else b) * sy
			local z = if f[3] ~= 0 then f[3] * 0.5 * sz else b * sz
			local dx, dy, dz = unit(f[1] * 0.55 + rnd() - 0.5, f[2] * 0.4 + rnd() * 0.9 - 0.3, f[3] * 0.55 + rnd() - 0.5)
			local ux, uy, uz = unit(dz, (rnd() - 0.5) * 0.8, -dx)
			local tone = (0.62 + (y / sy + 0.5) * 0.28) * (0.8 + rnd() * 0.36)
			local warm = (rnd() - 0.4) * 0.15
			leaf(m, x - dx * 0.1, y - dy * 0.1, z - dz * 0.1, dx, dy, dz, ux, uy, uz, f[1], f[2] + 0.35, f[3], big * (0.7 + rnd() * 0.6), 0.55, lod, tone * (1 + warm), tone, tone * (1 - warm), 0)
		end
	end
	return m
end

-- Трава и мелкие растения. Участок size × size, в каждой травинке тёмное основание и светлый кончик -----------------------
-- kind: lawn газон, meadow луг с колосьями и цветами, dry сухая, reed камыш у воды, fern папоротник, sea водоросли.
Flora.grasses = {
	lawn = { count = 190, high = 0.5, wide = 0.055, lean = 0.5, root = { 0.22, 0.34, 0.1 }, tip = { 0.56, 0.74, 0.28 } },
	meadow = { count = 150, high = 1.15, wide = 0.07, lean = 0.6, root = { 0.22, 0.34, 0.1 }, tip = { 0.62, 0.76, 0.3 } },
	dry = { count = 110, high = 0.75, wide = 0.05, lean = 0.75, root = { 0.36, 0.33, 0.18 }, tip = { 0.8, 0.72, 0.45 } },
	reed = { count = 46, high = 3, wide = 0.11, lean = 0.28, root = { 0.22, 0.32, 0.12 }, tip = { 0.6, 0.7, 0.34 } },
	sea = { count = 60, high = 1.9, wide = 0.13, lean = 0.55, root = { 0.05, 0.22, 0.2 }, tip = { 0.2, 0.62, 0.5 } },
} :: { [string]: { count: number, high: number, wide: number, lean: number, root: { number }, tip: { number } } }
-- Вторая сторона с той же нормалью: травинка сзади не чернеет.
local function twin(m: Mesh): Mesh
	local f = m.f
	for i = 1, #f, 3 do
		tri(m, f[i], f[i + 2], f[i + 1])
	end
	return m
end
function Flora.grass(kind: string, seed: number, size: number, lod: number): Mesh
	local k = Flora.grasses[kind]
	local rnd = dice(seed + 400)
	local m = mesh()
	local clumps = floor(k.count / 6)
	for c = 1, clumps do
		local cx, cz = (rnd() - 0.5) * size, (rnd() - 0.5) * size
		local tall = k.high * (0.6 + rnd() * 0.7)
		local way = rnd() * 6.28
		local hue = rnd()
		for _ = 1, if lod == 1 then 6 else 3 do
			local x, z = cx + (rnd() - 0.5) * 0.5, cz + (rnd() - 0.5) * 0.5
			local h = tall * (0.55 + rnd() * 0.6)
			local a = way + (rnd() - 0.5) * 2.6
			local bend = h * k.lean * (0.4 + rnd() * 0.8)
			local w = k.wide * (0.7 + rnd() * 0.6) * (if lod == 1 then 1 else 1.7)
			local face = rnd() * 6.28
			local wx, wz = cos(face) * w, sin(face) * w
			local r0, g0, b0 = k.root[1], k.root[2], k.root[3]
			local tone = 0.86 + rnd() * 0.24
			local r1, g1, b1 = (k.tip[1] + hue * 0.12) * tone, k.tip[2] * tone, k.tip[3] * tone
			local nx, ny, nz = unit(cos(a) * 0.25, 1, sin(a) * 0.25) -- нормаль вверх: трава освещена как земля под ней
			local A, B = put(m, x - wx, -0.05, z - wz, nx, ny, nz, r0, g0, b0), put(m, x + wx, -0.05, z + wz, nx, ny, nz, r0, g0, b0)
			local hx, hz = x + cos(a) * bend * 0.34, z + sin(a) * bend * 0.34
			local C = put(m, hx - wx * 0.8, h * 0.56, hz - wz * 0.8, nx, ny, nz, (r0 + r1) * 0.56, (g0 + g1) * 0.56, (b0 + b1) * 0.56)
			local D = put(m, hx + wx * 0.8, h * 0.56, hz + wz * 0.8, nx, ny, nz, (r0 + r1) * 0.56, (g0 + g1) * 0.56, (b0 + b1) * 0.56)
			local T = put(m, x + cos(a) * bend, h, z + sin(a) * bend, nx, ny, nz, r1, g1, b1)
			Flora.face(m, A, B, D) Flora.face(m, A, D, C) Flora.face(m, C, D, T)
		end
		if lod == 1 and (kind == "meadow" or kind == "dry") and c % 5 == 0 then -- колос
			local h = k.high * (1.25 + rnd() * 0.4)
			local lx, lz = cos(way) * 0.3, sin(way) * 0.3
			tube(m, { { cx, 0, cz, 0.02 }, { cx + lx * 0.5, h * 0.7, cz + lz * 0.5, 0.016 }, { cx + lx * 0.8, h * 0.84, cz + lz * 0.8, 0.055 }, { cx + lx, h, cz + lz, 0.01 } }, 3, { 0.78, 0.68, 0.42 })
		elseif kind == "reed" and c % 2 == 0 then -- початок камыша
			local h = k.high * (0.95 + rnd() * 0.25)
			tube(m, { { cx, 0, cz, 0.035 }, { cx, h * 0.74, cz, 0.03 } }, 3, { 0.42, 0.52, 0.24 })
			tube(m, { { cx, h * 0.72, cz, 0.03 }, { cx, h * 0.75, cz, 0.1 }, { cx, h * 0.93, cz, 0.1 }, { cx, h * 0.96, cz, 0.02 }, { cx, h * 1.06, cz, 0.008 } }, 6, { 0.36, 0.22, 0.13 })
		end
	end
	return twin(m)
end

-- Мелочи у стен: кустик травы, опавший лист с жилкой, веточка с сучком. Цвет даёт деталь. Размеры как у прежних брусков.
function Flora.bit(kind: string, seed: number): Mesh
	local rnd = dice(seed + 1300)
	local m = mesh()
	if kind == "tuft" then
		for i = 1, 15 do
			local a = i / 15 * 6.28 + rnd() * 0.5
			local h, bend, w = 0.8 + rnd() * 0.75, 0.25 + rnd() * 0.5, 0.05 + rnd() * 0.035
			local ca, sa = cos(a), sin(a)
			local x, z = ca * 0.1, sa * 0.1
			local wx, wz = -sa * w, ca * w
			local t = 0.85 + rnd() * 0.25
			local A, B = put(m, x - wx, -0.05, z - wz, 0, 1, 0, 0.5 * t, 0.5 * t, 0.45 * t), put(m, x + wx, -0.05, z + wz, 0, 1, 0, 0.5 * t, 0.5 * t, 0.45 * t)
			local C, D = put(m, x + ca * bend * 0.35 - wx, h * 0.6, z + sa * bend * 0.35 - wz, 0, 1, 0, 0.82 * t, 0.82 * t, 0.76 * t), put(m, x + ca * bend * 0.35 + wx, h * 0.6, z + sa * bend * 0.35 + wz, 0, 1, 0, 0.76 * t, 0.76 * t, 0.7 * t)
			local T = put(m, x + ca * bend, h, z + sa * bend, 0, 1, 0, min(t, 1), min(t, 1), 0.85 * min(t, 1))
			face(m, A, B, D) face(m, A, D, C) face(m, C, D, T)
		end
		return twin(m)
	elseif kind == "leaf" then
		leaf(m, -0.42, 0.06, 0, 0.98, 0.12, 0.05, 0, 0.25, 0.97, 0, 1, 0, 0.84, 0.62, 1, 0.86, 0.86, 0.86, seed % 2)
		tube(m, { { -0.62, 0.02, 0.03, 0.012 }, { -0.42, 0.06, 0, 0.016 } }, 3, { 0.6, 0.55, 0.5 })
		return twin(m)
	end
	local path = {}
	for i = 0, 4 do
		table.insert(path, { -0.95 + i * 0.475, 0.04 + sin(i * 1.7) * 0.05, sin(i * 1.3 + seed) * 0.09, 0.085 - i * 0.014 })
	end
	tube(m, path, 5, { 0.92, 0.9, 0.88 })
	tube(m, { { 0.1, 0.06, 0.05, 0.045 }, { 0.38, 0.14, 0.3, 0.03 }, { 0.5, 0.18, 0.5, 0.01 } }, 4, { 0.86, 0.84, 0.82 })
	tube(m, { { -0.4, 0.05, 0, 0.04 }, { -0.25, 0.1, -0.26, 0.012 } }, 3, { 0.86, 0.84, 0.82 })
	return m
end

-- Полевые цветы: стебель, два листика, цветок. hue: 1 ромашки и жёлтые, 2 васильки и маки, 3 сиреневые.
local PETAL = { { { 1, 1, 0.97 }, { 1, 0.84, 0.28 } }, { { 0.38, 0.46, 0.95 }, { 0.92, 0.24, 0.18 } }, { { 0.72, 0.5, 0.92 }, { 0.98, 0.66, 0.8 } } }
function Flora.flowers(seed: number, hue: number, count: number, size: number): Mesh
	local rnd = dice(seed + 800)
	local m = mesh()
	for i = 1, count do
		local a, d = rnd() * 6.28, rnd() ^ 0.7 * size * 0.5
		local x, z, h = cos(a) * d, sin(a) * d, 0.7 + rnd() * 0.6
		local lx, lz = (rnd() - 0.5) * 0.3, (rnd() - 0.5) * 0.3
		tube(m, { { x, -0.05, z, 0.022 }, { x + lx * 0.4, h * 0.6, z + lz * 0.4, 0.018 }, { x + lx, h, z + lz, 0.014 } }, 3, { 0.3, 0.46, 0.18 })
		for s = -1, 1, 2 do
			leaf(m, x + lx * 0.2, h * 0.3, z + lz * 0.2, cos(a) * s, 0.5, sin(a) * s, -sin(a), 0, cos(a), 0, 1, 0, 0.34, 0.3, 2, 0.32, 0.52, 0.2, 0)
		end
		local p = PETAL[hue][i % 2 + 1]
		Flora.blossom(m, x + lx, h, z + lz, 0.13 + rnd() * 0.07, rnd, p[1], p[2], p[3])
	end
	return m
end

-- Папоротник: вайи дугами, на каждой пары долей, к концу меньше.
function Flora.fern(seed: number, lod: number): Mesh
	local rnd = dice(seed + 900)
	local m = mesh()
	for f = 1, 9 do
		local a, long = f * 2.4 + rnd() * 0.4, 1.3 + rnd() * 0.6
		local count = if lod == 1 then 13 else 6
		for j = 1, count do
			local s = j / count
			local x, y, z = cos(a) * long * s, long * (1.1 * s - 0.95 * s * s) + 0.05, sin(a) * long * s
			for side = -1, 1, 2 do
				local w = a + side * 1.25
				local tone = 0.55 + s * 0.35 + rnd() * 0.1
				leaf(m, x, y, z, cos(w), -0.12, sin(w), cos(a), 0.2, sin(a), 0, 1, 0, 0.44 * (1.08 - s) * (if s < 0.2 then 0.6 else 1) + 0.05, if lod == 1 then 0.34 else 0.7, 2, tone * 0.62, tone, tone * 0.4, 0)
			end
		end
	end
	return m
end

-- Гриб, шишка, пень, упавший ствол ---------------------------------------------------------
function Flora.mushroom(seed: number): Mesh
	local rnd = dice(seed + 60)
	local m = mesh()
	for i = 1, 3 do
		local x, z, k = (rnd() - 0.5) * 0.9, (rnd() - 0.5) * 0.9, 0.5 + rnd() * 0.55
		tube(m, { { x, -0.05, z, 0.12 * k }, { x + 0.02, 0.25 * k, z, 0.085 * k }, { x + 0.04, 0.5 * k, z, 0.09 * k } }, 7, { 0.93, 0.88, 0.78 })
		local cap = if i % 2 == 0 then { 0.72, 0.42, 0.22 } else { 0.62, 0.34, 0.18 }
		tube(m, { { x + 0.04, 0.44 * k, z, 0.08 * k }, { x + 0.04, 0.45 * k, z, 0.34 * k }, { x + 0.04, 0.53 * k, z, 0.35 * k }, { x + 0.04, 0.66 * k, z, 0.24 * k }, { x + 0.04, 0.72 * k, z, 0.01 } }, 10, cap)
	end
	return m
end
function Flora.stump(seed: number, lying: boolean): Mesh
	local m = mesh()
	local k = Flora.kinds.oak
	local paint = barkPaint(k, seed, "oak")
	local function rings(w: number, y: number, r: number, cx: number, cz: number): (number, number, number, number)
		local tone = 0.8 + sin(r * 60) * 0.1
		return 1, 0.78 * tone, 0.6 * tone, 0.4 * tone
	end
	if lying then
		local path = {}
		for i = 0, 9 do
			local t = i / 9
			table.insert(path, { -3 + t * 6, 0.42 + noise(t * 3, seed, 0) * 0.2, noise(t * 2, seed, 5) * 0.5, 0.52 - t * 0.2 })
		end
		tube(m, path, 12, k.bark, function(w, y, r, cx, cz)
			local _, a, b, c = paint(w, 2 + y, r, cx, cz)
			local top = max(0, sin(w)) * 0.5 -- сверху мох
			return 1 + noise(cos(w) * 2, seed, sin(w) * 2) * 0.24, a + (0.28 - a) * top, b + (0.42 - b) * top, c + (0.16 - c) * top
		end)
		tube(m, { { -3.02, 0.42 + noise(0, seed, 0) * 0.2, noise(0, seed, 5) * 0.5, 0.01 }, { -3.01, 0.42 + noise(0, seed, 0) * 0.2, noise(0, seed, 5) * 0.5, 0.5 } }, 12, k.bark, rings)
	else
		tube(m, { { 0, -0.3, 0, 0.8 }, { 0, 0.12, 0, 0.8 }, { 0, 0.5, 0, 0.72 }, { 0, 1.1, 0, 0.66 } }, 16, k.bark, paint)
		tube(m, { { 0, 1.1, 0, 0.7 }, { 0, 1.13, 0, 0.45 }, { 0, 1.12, 0, 0.2 }, { 0, 1.12, 0, 0.01 } }, 16, k.bark, rings)
		roots(m, k, dice(seed), 1, paint)
	end
	return m
end

-- Камень: шар обрезают плоскости раскола, потом шум делает сколы, выемки и трещины. Радиус около 1, низ уходит в землю.
function Flora.rock(seed: number, lod: number, moss: number, rest: Rest): Mesh
	local rnd = dice(seed + 15)
	local m = mesh()
	local n = ({ 9, 6, 4 })[lod]
	local cuts = {}
	for _ = 1, 15 do
		local x, y, z = unit(rnd() * 2 - 1, rnd() * 1.7 - 0.7, rnd() * 2 - 1)
		table.insert(cuts, { x, y, z, 0.62 + rnd() * 0.3 })
	end
	local sx, sy, sz = 0.92 + rnd() * 0.22, 0.86 + rnd() * 0.25, 0.9 + rnd() * 0.2
	local index: { [string]: number } = {}
	local function at(x, y, z): number -- точка на кубе, общая у соседних граней
		local key = `{x}_{y}_{z}`
		local i = index[key]
		if i then
			return i
		end
		local a, b, c = x / n * 2 - 1, y / n * 2 - 1, z / n * 2 - 1
		local px, py, pz = unit(a * (1.35 - a * a * 0.35), b * (1.35 - b * b * 0.35), c * (1.35 - c * c * 0.35))
		local r = 1.06
		for _, q in cuts do
			local d = px * q[1] + py * q[2] + pz * q[3]
			if d > 0 then
				r = min(r, q[4] / d)
			end
		end
		local wx, wy = noise(px * 1.3, py * 1.3, pz * 1.3 + seed), noise(px * 1.3 + 7, py * 1.3, pz * 1.3 + seed)
		local rough = noise(px * 2.4 + wx, py * 2.4 + wy, pz * 2.4 + seed)
		local ridge = 1 - abs(noise(px * 4.6 + wy, py * 4.6 + wx, pz * 4.6 + seed)) * 2
		local crack = 1 - min(abs(noise(px * 1.7 + wx * 0.8, py * 1.7, pz * 1.7 - seed)) * 16, 1)
		r += rough * 0.1 + ridge * 0.045 + noise(px * 11, py * 11, pz * 11 + seed) * 0.03 - crack * 0.07
		local band = sin((py + wx * 0.5) * 9 + seed) * 0.05
		local tone = 0.78 + rough * 0.3 + ridge * 0.1 - crack * 0.4 + band + noise(px * 15, py * 15, pz * 15) * 0.16
		tone *= 0.7 + min(max(py + 0.9, 0), 1) * 0.34 -- у земли темнее и сырее
		local cr, cg, cb = tone * (1.02 + wx * 0.1), tone, tone * (0.97 - wx * 0.08)
		local green = max(0, min((py * 0.9 + noise(px * 3, py * 3, pz * 3 + seed * 2) * 1.5 - 0.62 + moss * 0.6) * 2.4, 1)) * min(moss * 1.4, 0.85)
		cr, cg, cb = cr + (0.36 - cr) * green, cg + (0.48 - cg) * green, cb + (0.2 - cb) * green
		if moss > 0 and noise(px * 7 + 3, py * 7, pz * 7 - seed) > 0.43 then
			cr, cg, cb = cr * 0.5 + 0.42, cg * 0.5 + 0.43, cb * 0.5 + 0.3 -- лишайник
		end
		i = put(m, px * r * sx, py * r * sy, pz * r * sz, px, py, pz, cr, cg, cb)
		index[key] = i
		return i
	end
	for u = 0, n - 1 do
		for w = 0, n - 1 do
			local function quad(a, b, c, d)
				face(m, a, b, c)
				face(m, a, c, d)
			end
			quad(at(u, n, w), at(u, n, w + 1), at(u + 1, n, w + 1), at(u + 1, n, w))
			quad(at(u, 0, w), at(u + 1, 0, w), at(u + 1, 0, w + 1), at(u, 0, w + 1))
			quad(at(u, w, n), at(u + 1, w, n), at(u + 1, w + 1, n), at(u, w + 1, n))
			quad(at(u, w, 0), at(u, w + 1, 0), at(u + 1, w + 1, 0), at(u + 1, w, 0))
			quad(at(n, u, w), at(n, u + 1, w), at(n, u + 1, w + 1), at(n, u, w + 1))
			quad(at(0, u, w), at(0, u, w + 1), at(0, u + 1, w + 1), at(0, u + 1, w))
		end
		if rest then rest() end
	end
	Flora.smooth(m)
	return m
end

return Flora
