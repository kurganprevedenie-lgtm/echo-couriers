--!native
--!optimize 2
-- Звери и птицы из формул (klarik9107): мышцы, суставы, перья, мех, глаза с бликом. Чужих моделей нет.
-- Тело лепится из шаров и конусов, которые плавно сливаются (поле расстояний), потом по нему натягивается сетка.
-- Без Roblox API, тест tests/fauna.luau. Ставит src/client/Beasts.luau. Размеры и оси как у прежних фигурок: звери смотрят в -Z, утка плывёт в +X.
local Flora = require("./Flora")
type Mesh = Flora.Mesh
local Fauna = {}
local put, tri, face, dice = Flora.put, Flora.tri, Flora.face, Flora.dice
local sin, cos, sqrt, min, max, abs, pi, floor = math.sin, math.cos, math.sqrt, math.min, math.max, math.abs, math.pi, math.floor
local noise = math.noise

type Blob = { number } -- x y z  x y z  радиус1 радиус2  r g b : конус с круглыми концами
type Paint = (x: number, y: number, z: number, ny: number, r: number, g: number, b: number) -> (number, number, number)

-- Поле: расстояние до тела и цвет ближайшего куска.
local function field(blobs: { Blob }, soft: number, x: number, y: number, z: number): (number, number, number, number)
	local d, r, g, b = 1e9, 0, 0, 0
	for _, q in blobs do
		local ax, ay, az = q[1], q[2], q[3]
		local bx, by, bz = q[4] - ax, q[5] - ay, q[6] - az
		local px, py, pz = x - ax, y - ay, z - az
		local len = bx * bx + by * by + bz * bz
		local t = if len > 1e-9 then min(max((px * bx + py * by + pz * bz) / len, 0), 1) else 0
		local ux, uy, uz = px - bx * t, py - by * t, pz - bz * t
		local flat = q[12] -- сплющен в стороны: во сколько раз уже
		if flat then
			ux /= flat
		end
		local e = sqrt(ux * ux + uy * uy + uz * uz) - (q[7] + (q[8] - q[7]) * t)
		if d > 1e8 then
			d, r, g, b = e, q[9], q[10], q[11]
		else
			local h = min(max(0.5 + 0.5 * (d - e) / soft, 0), 1) -- 1: новый кусок ближе
			d = d + (e - d) * h - soft * h * (1 - h)
			r, g, b = r + (q[9] - r) * h, g + (q[10] - g) * h, b + (q[11] - b) * h
		end
	end
	return d, r, g, b
end

-- Сетка по полю (surface nets). cell: размер клетки.
local function sculpt(m: Mesh, blobs: { Blob }, soft: number, cell: number, paint: Paint?)
	local lo, hi = { 1e9, 1e9, 1e9 }, { -1e9, -1e9, -1e9 }
	for _, q in blobs do
		for a = 1, 3 do
			local r = max(q[7], q[8]) + cell * 2
			lo[a], hi[a] = min(lo[a], q[a] - r, q[a + 3] - r), max(hi[a], q[a] + r, q[a + 3] + r)
		end
	end
	local nx, ny, nz = floor((hi[1] - lo[1]) / cell) + 2, floor((hi[2] - lo[2]) / cell) + 2, floor((hi[3] - lo[3]) / cell) + 2
	local D = table.create(nx * ny * nz, 0)
	local function at(i, j, k) return (i * ny + j) * nz + k + 1 end
	for i = 0, nx - 1 do
		for j = 0, ny - 1 do
			for k = 0, nz - 1 do
				D[at(i, j, k)] = field(blobs, soft, lo[1] + i * cell, lo[2] + j * cell, lo[3] + k * cell)
			end
		end
	end
	local id: { [number]: number } = {}
	local E = cell * 0.5
	for i = 0, nx - 2 do
		for j = 0, ny - 2 do
			for k = 0, nz - 2 do
				local sx, sy, sz, n = 0, 0, 0, 0
				local function edge(a, b, x0, y0, z0, dx, dy, dz)
					if (a < 0) ~= (b < 0) then
						local t = a / (a - b)
						sx += x0 + dx * t sy += y0 + dy * t sz += z0 + dz * t n += 1
					end
				end
				local a, b, c, d = D[at(i, j, k)], D[at(i + 1, j, k)], D[at(i, j + 1, k)], D[at(i + 1, j + 1, k)]
				local e, f, g, h = D[at(i, j, k + 1)], D[at(i + 1, j, k + 1)], D[at(i, j + 1, k + 1)], D[at(i + 1, j + 1, k + 1)]
				edge(a, b, 0, 0, 0, 1, 0, 0) edge(c, d, 0, 1, 0, 1, 0, 0) edge(e, f, 0, 0, 1, 1, 0, 0) edge(g, h, 0, 1, 1, 1, 0, 0)
				edge(a, c, 0, 0, 0, 0, 1, 0) edge(b, d, 1, 0, 0, 0, 1, 0) edge(e, g, 0, 0, 1, 0, 1, 0) edge(f, h, 1, 0, 1, 0, 1, 0)
				edge(a, e, 0, 0, 0, 0, 0, 1) edge(b, f, 1, 0, 0, 0, 0, 1) edge(c, g, 0, 1, 0, 0, 0, 1) edge(d, h, 1, 1, 0, 0, 0, 1)
				if n > 0 then
					local x, y, z = lo[1] + (i + sx / n) * cell, lo[2] + (j + sy / n) * cell, lo[3] + (k + sz / n) * cell
					local _, r, gg, bb = field(blobs, soft, x, y, z)
					local gx = field(blobs, soft, x + E, y, z) - field(blobs, soft, x - E, y, z)
					local gy = field(blobs, soft, x, y + E, z) - field(blobs, soft, x, y - E, z)
					local gz = field(blobs, soft, x, y, z + E) - field(blobs, soft, x, y, z - E)
					local l = max(sqrt(gx * gx + gy * gy + gz * gz), 1e-6)
					gx, gy, gz = gx / l, gy / l, gz / l
					if paint then
						r, gg, bb = paint(x, y, z, gy, r, gg, bb)
					end
					local shade = 0.86 + gy * 0.14 -- снизу чуть темнее: тень от самого тела
					id[at(i, j, k)] = put(m, x, y, z, gx, gy, gz, r * shade, gg * shade, bb * shade)
				end
			end
		end
	end
	for i = 1, nx - 2 do
		for j = 1, ny - 2 do
			for k = 1, nz - 2 do
				local a = D[at(i, j, k)] < 0
				local function quad(p, q, r, s, flip)
					local A, B, C, E2 = id[p], id[q], id[r], id[s]
					if A and B and C and E2 then
						if flip then tri(m, A, C, B) tri(m, A, E2, C) else tri(m, A, B, C) tri(m, A, C, E2) end
					end
				end
				if a ~= (D[at(i + 1, j, k)] < 0) then quad(at(i, j - 1, k - 1), at(i, j, k - 1), at(i, j, k), at(i, j - 1, k), not a) end
				if a ~= (D[at(i, j + 1, k)] < 0) then quad(at(i - 1, j, k - 1), at(i - 1, j, k), at(i, j, k), at(i, j, k - 1), not a) end
				if a ~= (D[at(i, j, k + 1)] < 0) then quad(at(i - 1, j - 1, k), at(i, j - 1, k), at(i, j, k), at(i - 1, j, k), not a) end
			end
		end
	end
end
Fauna.sculpt = sculpt

-- Гладкое яйцо: глаза, клюв, панцирь. bend(u, v) сдвигает радиус: u вдоль X от -1 до 1.
local function egg(m: Mesh, x, y, z, a, b, c, n: number, paint: Paint | { number }, shape: ((number, number, number) -> (number, number, number))?)
	local rows = max(floor(n * 0.6), 3)
	local first = #m.v // 3
	for i = 0, rows do
		local w = i / rows * pi
		for j = 0, n - 1 do
			local u = j / n * 2 * pi
			local px, py, pz = cos(w), sin(w) * cos(u), sin(w) * sin(u)
			local qx, qy, qz = px, py, pz
			if shape then
				qx, qy, qz = shape(px, py, pz)
			end
			local nx, ny, nz = px / a, py / b, pz / c
			local l = sqrt(nx * nx + ny * ny + nz * nz)
			local X, Y, Z = x + qx * a, y + qy * b, z + qz * c
			local r, g, bb
			if type(paint) == "table" then
				r, g, bb = paint[1], paint[2], paint[3]
			else
				r, g, bb = paint(X, Y, Z, ny / l, px, py, pz)
			end
			put(m, X, Y, Z, nx / l, ny / l, nz / l, r, g, bb)
		end
	end
	for i = 0, rows - 1 do
		for j = 0, n - 1 do
			local p, q = first + i * n + j + 1, first + i * n + (j + 1) % n + 1
			if i > 0 then face(m, p, q, p + n) end
			if i < rows - 1 then face(m, q, q + n, p + n) end
		end
	end
end

-- Глаз: тёмный блестящий шарик, радужка и блик. side: в какую сторону смотрит.
local INK = { 0.035, 0.03, 0.04 }
local function eye(m: Mesh, x, y, z, r: number, dx, dy, dz, iris: { number })
	local l = sqrt(dx * dx + dy * dy + dz * dz)
	dx, dy, dz = dx / l, dy / l, dz / l
	egg(m, x, y, z, r, r, r, 8, function(X, Y, Z)
		local d = ((X - x) * dx + (Y - y) * dy + (Z - z) * dz) / r
		if d > 0.8 then return INK[1], INK[2], INK[3] elseif d > 0.35 then return iris[1], iris[2], iris[3] end
		return 0.06, 0.05, 0.05
	end)
	egg(m, x + dx * r * 0.78 - r * 0.1, y + dy * r * 0.78 + r * 0.42, z + dz * r * 0.78 + r * 0.1, r * 0.24, r * 0.24, r * 0.24, 4, { 1, 1, 1 })
end

-- Перо: узкая пластинка со стержнем, лежит вдоль d, шириной по s. Видно с обеих сторон.
local function feather(m: Mesh, x, y, z, dx, dy, dz, sx, sy, sz, long, wide, c: { number }, tip: { number })
	local nx, ny, nz = sy * dz - sz * dy, sz * dx - sx * dz, sx * dy - sy * dx
	if ny < 0 then nx, ny, nz = -nx, -ny, -nz end
	local w = wide / 2
	local function p(t, s, lift, k, q)
		local r = (c[1] + (tip[1] - c[1]) * q) * k
		return put(m, x + dx * long * t + sx * w * s + nx * lift, y + dy * long * t + sy * w * s + ny * lift, z + dz * long * t + sz * w * s + nz * lift, nx, ny, nz, r, (c[2] + (tip[2] - c[2]) * q) * k, (c[3] + (tip[3] - c[3]) * q) * k)
	end
	local A, B, C = p(0, -0.5, 0, 0.8, 0), p(0, 0, w * 0.25, 1.1, 0), p(0, 0.5, 0, 0.8, 0)
	local D, E, F = p(0.7, -1, -w * 0.1, 0.92, 0.3), p(0.72, 0, w * 0.3, 1.15, 0.3), p(0.7, 1, -w * 0.1, 0.92, 0.3)
	local T = p(1, 0, 0, 1, 1)
	for _, f in { { A, B, E }, { A, E, D }, { B, C, F }, { B, F, E }, { D, E, T }, { E, F, T } } do
		face(m, f[1], f[2], f[3])
	end
end

-- Покров: мех или мелкие перья лежат по телу. flow: куда их зачёсывает, wide мало: шерсть, много: перо.
local function coat(m: Mesh, seed: number, many: number, long: number, wide: number, lift: number, flow: (number, number, number) -> (number, number, number), edge: number, keep: ((number, number, number) -> boolean)?)
	local rnd = dice(seed)
	local v, n, c, f = m.v, m.n, m.c, m.f
	local faces = #f // 3
	lift *= 0.34 -- прилегает
	for _ = 1, floor(many * 0.62) do
		local k = floor(rnd() * faces) * 3 + 1
		local a = f[k] * 3 - 2
		local x, y, z, nx, ny, nz = v[a], v[a + 1], v[a + 2], n[a], n[a + 1], n[a + 2]
		if keep and not keep(x, y, z) then continue end
		local dx, dy, dz = flow(x, y, z)
		local d = dx * nx + dy * ny + dz * nz
		local q = max(sqrt(max(dx * dx + dy * dy + dz * dz - d * d, 0)), 0.05)
		dx, dy, dz = (dx - nx * d) / q + nx * lift, (dy - ny * d) / q + ny * lift, (dz - nz * d) / q + nz * lift
		local l = max(sqrt(dx * dx + dy * dy + dz * dz), 1e-4)
		dx, dy, dz = dx / l, dy / l, dz / l
		local sx, sy, sz = ny * dz - nz * dy, nz * dx - nx * dz, nx * dy - ny * dx
		local L, W = long * (0.7 + rnd() * 0.6), wide * 0.5
		local t = 0.88 + rnd() * 0.24
		local r, g, b = c[a] * t, c[a + 1] * t, c[a + 2] * t
		local o = 0.012
		local A = put(m, x - sx * W + nx * o, y - sy * W + ny * o, z - sz * W + nz * o, nx, ny, nz, r * 0.95, g * 0.95, b * 0.95)
		local B = put(m, x + sx * W + nx * o, y + sy * W + ny * o, z + sz * W + nz * o, nx, ny, nz, r * 0.95, g * 0.95, b * 0.95)
		local T = put(m, x + dx * L, y + dy * L, z + dz * L, nx, ny, nz, r * edge, g * edge, b * edge)
		face(m, A, B, T)
	end
end

local function leg(m: Mesh, path: { { number } }, c: { number }, sides: number?)
	Flora.tube(m, path, sides or 7, c, nil)
end
local function speck(x: number, y: number, z: number, scale: number): number
	return noise(x * scale, y * scale + 3.1, z * scale)
end

export type Shape = { meshes: { [string]: Mesh }, pivots: { [string]: { number } }, material: string? }
local make: { [string]: (number) -> Shape } = {}

-- Утки --------------------------------------------------------------------------------------
-- kind 1 селезень, 2 уточка, 3 утёнок. Плывёт в +X, вода на высоте 0.3.
function make.duck(kind: number): Shape
	local baby, drake = kind == 3, kind == 1
	local M: { [string]: Mesh } = {}
	local function new(name: string): Mesh
		local m = Flora.mesh()
		M[name] = m
		return m
	end
	local flank = if baby then { 0.93, 0.78, 0.36 } elseif drake then { 0.74, 0.72, 0.68 } else { 0.56, 0.42, 0.27 }
	local breast = if baby then { 0.97, 0.85, 0.42 } elseif drake then { 0.34, 0.17, 0.11 } else { 0.5, 0.35, 0.21 }
	local head = if baby then { 0.95, 0.8, 0.34 } elseif drake then { 0.03, 0.3, 0.17 } else { 0.55, 0.42, 0.28 }
	local rump = if baby then { 0.5, 0.38, 0.18 } elseif drake then { 0.1, 0.1, 0.11 } else { 0.42, 0.3, 0.19 }
	local function mottle(x, y, z, ny, r, g, b): (number, number, number)
		if drake then
			local fine = 1 + sin((x * 1.3 + y) * 46) * 0.05 + speck(x, y, z, 7) * 0.12 -- тонкая рябь на боках
			return r * fine, g * fine, b * fine
		elseif baby then
			local back = max(0, min((ny - 0.35) * 2, 1)) * 0.6
			return r * (1 - back * 0.5), g * (1 - back * 0.56), b * (1 - back * 0.5)
		end
		local s = 0.82 + speck(x, y, z, 6.5) * 0.7 + speck(x, y, z, 13) * 0.3
		return r * s, g * s, b * s
	end
	local body = new("body")
	sculpt(body, {
		{ -0.55, 0.52, 0, 0.5, 0.52, 0, 0.56, 0.62, flank[1], flank[2], flank[3] },
		{ 0.78, 0.62, 0, 0.9, 0.74, 0, 0.53, 0.42, breast[1], breast[2], breast[3] },
		{ -0.7, 0.66, 0, -1.28, 0.84, 0, 0.44, 0.17, rump[1], rump[2], rump[3] },
		{ -0.2, 0.36, 0.2, 0.45, 0.34, 0.2, 0.42, 0.4, flank[1] * 1.08, flank[2] * 1.08, flank[3] * 1.08 },
		{ -0.2, 0.36, -0.2, 0.45, 0.34, -0.2, 0.42, 0.4, flank[1] * 1.08, flank[2] * 1.08, flank[3] * 1.08 },
		{ 0.3, 0.86, 0, -0.5, 0.88, 0, 0.3, 0.26, flank[1] * 0.72, flank[2] * 0.68, flank[3] * 0.62 },
	}, 0.22, 0.165, mottle)
	local function back(x, y, z): (number, number, number) return -1, 0.12, z * 0.3 end
	coat(body, 5, if baby then 420 else 330, if baby then 0.17 else 0.25, if baby then 0.035 else 0.17, if baby then 0.5 else 0.16, back, if drake then 1.16 elseif baby then 1.1 else 1.5)
	local h = new("head")
	local neckTop = if baby then 1.36 else 1.55
	sculpt(h, {
		{ 0.86, 0.72, 0, 1.02, 1.05, 0, 0.36, 0.27, breast[1], breast[2], breast[3] },
		{ 1.02, 1.05, 0, 1.2, neckTop, 0, 0.26, 0.23, head[1], head[2], head[3] },
		{ 1.24, neckTop + 0.18, 0, 1.45, neckTop + 0.17, 0, 0.3, 0.24, head[1], head[2], head[3] },
		{ 1.4, neckTop + 0.08, 0.1, 1.4, neckTop + 0.08, -0.1, 0.2, 0.2, head[1], head[2], head[3] },
	}, 0.12, 0.1, function(x, y, z, ny, r, g, b)
		if drake then
			if y > 0.98 and y < 1.1 + (x - 1) * 0.2 then return 0.95, 0.95, 0.93 end -- белый ошейник
			if y > 1.05 then
				local glow = 0.75 + ny * 0.4 + speck(x, y, z, 5) * 0.2
				return 0.04 * glow, 0.42 * glow, 0.25 * glow + max(0, -ny) * 0.2 -- зелень с синим отливом
			end
		elseif not baby and abs(y - neckTop - 0.2) < 0.045 and x > 1.2 then
			return 0.2, 0.14, 0.1 -- тёмная полоска через глаз
		elseif not baby and y > neckTop + 0.34 then
			return 0.28, 0.2, 0.13
		end
		return mottle(x, y, z, ny, r, g, b)
	end)
	if baby then coat(h, 8, 170, 0.12, 0.03, 0.5, back, 1.1) else coat(h, 8, 130, 0.13, 0.07, 0.1, function() return -0.5, -1, 0 end, 1.12, function(x) return x < 1.5 end) end
	-- Клюв: верхняя и нижняя половинки, ноздри, ноготок на конце.
	local bill = if baby then { 0.62, 0.48, 0.34 } elseif drake then { 0.86, 0.74, 0.22 } else { 0.84, 0.48, 0.2 }
	local by = neckTop + 0.09
	local function spoon(px, py, pz): (number, number, number) -- к концу шире и площе, у лба высокий
		local t = (px + 1) / 2
		return px, (if py > 0 then py * (1.75 - t * 1.35) else py * 0.5) - t * t * 0.3 + max(t - 0.8, 0) * 1.4, pz * (0.78 + t * 0.42)
	end
	egg(h, 1.84, by, 0, 0.35, 0.085, 0.16, 12, function(x, y, z)
		local nose = (x - 1.72) ^ 2 + (abs(z) - 0.06) ^ 2 + (y - by - 0.085) ^ 2
		if nose < 0.0016 then return 0.15, 0.1, 0.08 end
		if x > 2.13 and abs(z) < 0.07 then return bill[1] * 0.45, bill[2] * 0.42, bill[3] * 0.5 end
		local t = 0.94 + noise(x * 6, z * 9, 2) * 0.2
		return bill[1] * t, bill[2] * t, bill[3] * t
	end, spoon)
	egg(h, 1.79, by - 0.055, 0, 0.31, 0.045, 0.125, 9, { bill[1] * 0.78, bill[2] * 0.72, bill[3] * 0.7 }, function(px, py, pz) return px, py - (px + 1) * 0.18, pz * (0.8 + px * 0.25) end)
	for s = -1, 1, 2 do
		eye(h, 1.44, neckTop + 0.25, s * 0.205, if baby then 0.07 else 0.06, 0.25, 0.1, s, { 0.2, 0.11, 0.05 })
		egg(new(if s < 0 then "lidL" else "lidR"), 1.44, neckTop + 0.25, s * 0.205, 0.076, 0.076, 0.07, 7, if drake then { 0.05, 0.3, 0.18 } else { head[1] * 0.8, head[2] * 0.8, head[3] * 0.8 })
	end
	-- Сложенные крылья: кроющие перья в три ряда, ниже маховые, у взрослых синее зеркальце.
	for s = -1, 1, 2 do
		local w = new(if s < 0 then "wingL" else "wingR")
		if baby then
			egg(w, 0.1, 0.74, s * 0.53, 0.36, 0.17, 0.1, 9, { 0.86, 0.69, 0.3 })
			coat(w, 3, 60, 0.15, 0.035, 0.5, function() return -1, -0.1, 0 end, 1.1)
		else
			local top = if drake then { 0.5, 0.45, 0.4 } else { 0.46, 0.33, 0.21 }
			egg(w, -0.02, 0.74, s * 0.56, 0.74, 0.3, 0.13, 12, function(x, y, z, ny)
				local k = 0.9 + speck(x, y, z, 7) * 0.3
				return top[1] * k, top[2] * k, top[3] * k
			end)
			for row = 0, 2 do
				for i = 0, 5 do
					local x, y = 0.5 - i * 0.17 - row * 0.16, 0.9 - row * 0.12 - i * 0.006
					local t = 0.85 + (i * 7 + row * 3) % 5 * 0.06
					feather(w, x, y, s * (0.655 + row * 0.014), -0.96, -0.1, 0, 0, 1, s * 0.25, 0.42, 0.2, { top[1] * t, top[2] * t, top[3] * t }, if drake then { 0.66, 0.62, 0.56 } else { 0.78, 0.62, 0.42 })
				end
			end
			for i = 0, 3 do -- зеркальце
				feather(w, -0.28 - i * 0.11, 0.62 + i * 0.012, s * 0.69, -0.98, 0.03, 0, 0, 1, s * 0.2, 0.3, 0.17, { 0.1, 0.16, 0.62 }, { 0.95, 0.95, 0.95 })
			end
			for i = 0, 6 do -- маховые сходятся над хвостом
				local t = 1 - i * 0.06
				feather(w, -0.42 - i * 0.05, 0.82 - i * 0.035, s * (0.6 - i * 0.012), -0.97, 0.06 + i * 0.012, -s * 0.24, 0, 1, s * 0.3, 0.86 - i * 0.06, 0.15, { 0.3 * t, 0.25 * t, 0.21 * t }, { 0.46, 0.39, 0.32 })
			end
		end
	end
	local t = new("tail")
	for i = -3, 3 do
		local a = i * 0.2
		feather(t, -1.14, 0.84 - abs(i) * 0.02, i * 0.045, -cos(a), 0.2, sin(a), -sin(a), 0, -cos(a), if baby then 0.26 else 0.56 - abs(i) * 0.04, 0.17, if drake then { 0.86, 0.84, 0.8 } elseif baby then { 0.6, 0.46, 0.2 } else { 0.5, 0.37, 0.24 }, if drake then { 1, 1, 1 } else { 0.72, 0.58, 0.4 })
	end
	if drake then
		for s = -1, 1, 2 do -- чёрные завитки селезня
			local curl = {}
			for i = 0, 7 do
				local w = i * 0.62
				table.insert(curl, { -1.16 - sin(w) * 0.15 - i * 0.012, 0.98 + (1 - cos(w)) * 0.12, s * 0.07, 0.035 * (1 - i / 9) })
			end
			leg(t, curl, { 0.04, 0.05, 0.05 }, 4)
		end
	end
	for i, s in { 1, -1 } do -- лапы: голень, сустав, три пальца с перепонкой, коготки
		local m = new(if i == 1 then "legA" else "legB")
		local c = { 0.92, 0.44, 0.13 }
		leg(m, { { -0.12, 0.3, s * 0.26, 0.1 }, { -0.2, 0.06, s * 0.28, 0.06 }, { -0.14, -0.1, s * 0.28, 0.055 }, { -0.24, -0.34, s * 0.28, 0.042 }, { -0.22, -0.42, s * 0.28, 0.05 } }, c, 6)
		local tips = {}
		for q = -1, 1 do
			local a = q * 0.5
			local x, z = -0.22 + cos(a) * 0.44, s * 0.28 + sin(a) * 0.44
			leg(m, { { -0.22, -0.42, s * 0.28, 0.035 }, { (x - 0.22) / 2, -0.42, (z + s * 0.28) / 2, 0.034 }, { x, -0.46, z, 0.018 } }, c, 4)
			tips[q + 2] = { x, z }
		end
		for q = 1, 2 do
			local A = put(m, -0.22, -0.43, s * 0.28, 0, 1, 0, 0.8, 0.36, 0.1)
			local B, C = put(m, tips[q][1], -0.46, tips[q][2], 0, 1, 0, 0.9, 0.46, 0.18), put(m, tips[q + 1][1], -0.46, tips[q + 1][2], 0, 1, 0, 0.9, 0.46, 0.18)
			local D = put(m, (tips[q][1] + tips[q + 1][1]) / 2 - 0.06, -0.45, (tips[q][2] + tips[q + 1][2]) / 2, 0, 1, 0, 0.95, 0.52, 0.22)
			face(m, A, B, D) face(m, A, D, C)
		end
	end
	return { meshes = M, pivots = { head = { 0.9, 0.85, 0 }, lidL = { 0.9, 0.85, 0 }, lidR = { 0.9, 0.85, 0 }, wingL = { 0.5, 0.95, -0.42 }, wingR = { 0.5, 0.95, 0.42 }, tail = { -1.1, 0.8, 0 }, legA = { -0.15, 0.2, 0.27 }, legB = { -0.15, 0.2, -0.27 } } }
end

-- Звери -------------------------------------------------------------------------------------
local function groups(names: { string }): { [string]: Mesh }
	local M = {}
	for _, n in names do M[n] = Flora.mesh() end
	return M
end
local function ear(m: Mesh, x, y, z, dx, dy, dz, sx, sy, sz, high, wide, out: { number }, inn: { number }) -- ухо раковиной
	local nx, ny, nz = sy * dz - sz * dy, sz * dx - sx * dz, sx * dy - sy * dx
	for side = -1, 1, 2 do
		local c = if side > 0 then inn else out
		local q = side * 0.012
		local L = put(m, x - sx * wide + nx * q, y - sy * wide + ny * q, z - sz * wide + nz * q, nx * side, ny * side, nz * side, c[1], c[2], c[3])
		local R = put(m, x + sx * wide + nx * q, y + sy * wide + ny * q, z + sz * wide + nz * q, nx * side, ny * side, nz * side, c[1], c[2], c[3])
		local d = -wide * 0.55
		local C = put(m, x + dx * high * 0.3 + nx * (d + q), y + dy * high * 0.3 + ny * (d + q), z + dz * high * 0.3 + nz * (d + q), nx * side, ny * side, nz * side, c[1] * 0.72, c[2] * 0.72, c[3] * 0.72)
		local A = put(m, x + dx * high * 0.55 - sx * wide * 0.85 + nx * q, y + dy * high * 0.55 - sy * wide * 0.85 + ny * q, z + dz * high * 0.55 - sz * wide * 0.85 + nz * q, nx * side, ny * side, nz * side, c[1], c[2], c[3])
		local B = put(m, x + dx * high * 0.55 + sx * wide * 0.85 + nx * q, y + dy * high * 0.55 + sy * wide * 0.85 + ny * q, z + dz * high * 0.55 + sz * wide * 0.85 + nz * q, nx * side, ny * side, nz * side, c[1], c[2], c[3])
		local T = put(m, x + dx * high + nx * q, y + dy * high + ny * q, z + dz * high + nz * q, nx * side, ny * side, nz * side, out[1] * 0.8, out[2] * 0.8, out[3] * 0.8)
		for _, f in { { L, R, C }, { L, C, A }, { R, B, C }, { A, C, T }, { C, B, T } } do face(m, f[1], f[2], f[3]) end
	end
end
local function whiskers(m: Mesh, x, y, z, along: (number, number) -> (number, number, number), long: number)
	for s = -1, 1, 2 do
		for i = -1, 1 do
			local dx, dy, dz = along(s, i)
			leg(m, { { x + dx * 0.06, y + dy * 0.06, z + dz * 0.06, 0.006 }, { x + dx * long, y + dy * long - 0.02, z + dz * long, 0.003 } }, { 0.95, 0.94, 0.9 }, 3)
		end
	end
end

local COATS = { { { 0.82, 0.47, 0.2 }, { 0.97, 0.88, 0.76 }, { 0.58, 0.28, 0.1 } }, { { 0.34, 0.34, 0.38 }, { 0.62, 0.62, 0.66 }, { 0.16, 0.16, 0.19 } }, { { 0.9, 0.85, 0.76 }, { 1, 0.98, 0.94 }, { 0.72, 0.62, 0.5 } } }
function make.cat(kind: number): Shape -- лежит калачиком, голова к -X
	local c, w, d = COATS[kind][1], COATS[kind][2], COATS[kind][3]
	local M = groups({ "body", "head", "tail" })
	local function stripes(x, y, z, ny, r, g, b)
		local s = sin(x * 17 + noise(x * 3, y * 3, z * 3) * 4)
		local k = if s > 0.35 and ny > -0.3 then min((s - 0.35) * 2.2, 1) * 0.75 else 0
		return r + (d[1] - r) * k, g + (d[2] - g) * k, b + (d[3] - b) * k
	end
	sculpt(M.body, {
		{ -0.2, 0.36, 0, 0.42, 0.34, 0, 0.3, 0.36, c[1], c[2], c[3] },
		{ 0.35, 0.26, 0.22, 0.12, 0.16, 0.34, 0.2, 0.12, c[1], c[2], c[3] }, { 0.35, 0.26, -0.22, 0.12, 0.16, -0.34, 0.2, 0.12, c[1], c[2], c[3] },
		{ -0.3, 0.24, 0.16, -0.66, 0.09, 0.15, 0.13, 0.085, w[1], w[2], w[3] }, { -0.3, 0.24, -0.16, -0.66, 0.09, -0.15, 0.13, 0.085, w[1], w[2], w[3] },
		{ -0.3, 0.46, 0, -0.42, 0.56, 0, 0.24, 0.2, w[1], w[2], w[3] },
	}, 0.11, 0.09, stripes)
	sculpt(M.head, {
		{ -0.5, 0.76, 0, -0.56, 0.76, 0, 0.23, 0.215, c[1], c[2], c[3] },
		{ -0.7, 0.68, 0.055, -0.74, 0.67, 0.05, 0.085, 0.07, w[1], w[2], w[3] }, { -0.7, 0.68, -0.055, -0.74, 0.67, -0.05, 0.085, 0.07, w[1], w[2], w[3] },
		{ -0.6, 0.72, 0.13, -0.6, 0.72, -0.13, 0.12, 0.12, c[1], c[2], c[3] }, { -0.68, 0.61, 0, -0.68, 0.61, 0, 0.06, 0.06, w[1], w[2], w[3] },
	}, 0.07, 0.066, stripes)
	egg(M.head, -0.805, 0.715, 0, 0.025, 0.022, 0.035, 6, { 0.86, 0.5, 0.48 })
	for s = -1, 1, 2 do
		eye(M.head, -0.715, 0.8, s * 0.105, 0.048, -1, 0.1, s * 0.35, if kind == 2 then { 0.95, 0.72, 0.15 } else { 0.5, 0.75, 0.3 })
		ear(M.head, -0.5, 0.92, s * 0.14, -0.05, 0.97, s * 0.22, 0, -s * 0.2, 1, 0.2, 0.085, c, { 0.9, 0.62, 0.56 })
	end
	whiskers(M.head, -0.74, 0.68, 0, function(s, i) return -0.25, i * 0.16, s * 0.95 end, 0.34)
	local tail = {}
	for i = 0, 7 do local t = i / 7 table.insert(tail, { 0.5 + sin(t * 2.6) * 0.34, 0.2 - t * 0.08, -0.1 + t * 0.62 + sin(t * 3) * 0.1, 0.085 * (1 - t * 0.35) }) end
	Flora.tube(M.tail, tail, 7, c, function(wa, y, r, cx, cz) local k = if sin(wa * 0.2 + y * 90) > 0 then 1 else 0.8 return 1, c[1] * k, c[2] * k, c[3] * k end)
	local function flow(x, y, z) return 1, -0.35, 0 end
	coat(M.body, 3, 420, 0.1, 0.022, 0.45, flow, 1.12) coat(M.head, 4, 180, 0.06, 0.018, 0.5, flow, 1.12) coat(M.tail, 5, 120, 0.1, 0.02, 0.6, function() return 0, 0.1, 1 end, 1.12)
	return { meshes = M, pivots = { head = { -0.35, 0.5, 0 }, tail = { 0.5, 0.2, -0.1 } } }
end

function make.dog(kind: number): Shape
	local c = ({ { 0.66, 0.43, 0.24 }, { 0.86, 0.78, 0.65 }, { 0.3, 0.25, 0.25 } })[kind]
	local w = { min(c[1] * 1.3, 0.97), min(c[2] * 1.38, 0.94), min(c[3] * 1.5, 0.88) }
	local d = { c[1] * 0.55, c[2] * 0.5, c[3] * 0.5 }
	local M = groups({ "body", "head", "tail", "legA", "legB" })
	local function saddle(x, y, z, ny, r, g, b)
		local k = max(0, min((y - 1.15 + noise(x * 2, y * 2, z * 2) * 0.3) * 2.4, 1)) * 0.55
		return r + (d[1] - r) * k, g + (d[2] - g) * k, b + (d[3] - b) * k
	end
	sculpt(M.body, {
		{ 0, 1.08, -0.42, 0, 1.12, 0.15, 0.4, 0.36, c[1], c[2], c[3] }, { 0, 1.12, 0.15, 0, 1.14, 0.78, 0.31, 0.33, c[1], c[2], c[3] },
		{ 0, 0.95, -0.55, 0, 1.2, -0.66, 0.3, 0.27, w[1], w[2], w[3] }, { 0, 1.2, -0.6, 0, 1.55, -0.82, 0.27, 0.22, c[1], c[2], c[3] },
		{ 0.2, 0.98, 0.72, 0.24, 0.72, 0.66, 0.24, 0.15, c[1], c[2], c[3] }, { -0.2, 0.98, 0.72, -0.24, 0.72, 0.66, 0.24, 0.15, c[1], c[2], c[3] },
		{ 0.22, 0.98, -0.46, 0.25, 0.72, -0.44, 0.2, 0.13, c[1], c[2], c[3] }, { -0.22, 0.98, -0.46, -0.25, 0.72, -0.44, 0.2, 0.13, c[1], c[2], c[3] },
	}, 0.16, 0.14, saddle)
	local band = {}
	for i = 0, 12 do local a = i / 12 * 2 * pi table.insert(band, { cos(a) * 0.27, 1.34 + sin(a) * 0.1, -0.72 + sin(a) * 0.25, 0.045 }) end
	leg(M.body, band, { 0.72, 0.16, 0.18 }, 5) -- ошейник
	egg(M.body, 0, 1.18, -0.98, 0.05, 0.06, 0.03, 6, { 0.9, 0.74, 0.3 })
	sculpt(M.head, {
		{ 0, 1.72, -0.9, 0, 1.76, -1.02, 0.28, 0.25, c[1], c[2], c[3] }, { 0, 1.64, -1.16, 0, 1.58, -1.5, 0.17, 0.115, w[1], w[2], w[3] },
		{ 0, 1.52, -1.14, 0, 1.47, -1.4, 0.1, 0.07, w[1] * 0.9, w[2] * 0.86, w[3] * 0.84 }, { 0.13, 1.63, -1.05, -0.13, 1.63, -1.05, 0.15, 0.15, c[1], c[2], c[3] },
	}, 0.09, 0.075, nil)
	egg(M.head, 0, 1.635, -1.62, 0.062, 0.05, 0.05, 8, INK)
	for s = -1, 1, 2 do
		eye(M.head, s * 0.145, 1.8, -1.2, 0.052, s * 0.45, 0.1, -1, { 0.4, 0.22, 0.1 })
		sculpt(M.head, { { s * 0.24, 1.9, -0.88, s * 0.34, 1.72, -0.88, 0.07, 0.1, d[1], d[2], d[3], 0.5 }, { s * 0.34, 1.72, -0.88, s * 0.35, 1.5, -0.92, 0.11, 0.07, d[1], d[2], d[3], 0.5 } }, 0.05, 0.07, nil)
	end
	local tail = {}
	for i = 0, 6 do local t = i / 6 table.insert(tail, { 0, 1.3 + t * 0.62 - t * t * 0.08, 1.02 + t * 0.3 - t * t * 0.3, 0.085 * (1 - t * 0.5) }) end
	leg(M.tail, tail, c)
	for i, z in { -0.44, 0.72 } do
		for s = -1, 1, 2 do
			local m = if (i == 1) == (s > 0) then M.legA else M.legB
			local x = s * 0.25
			if i == 1 then -- передняя: локоть, запястье
				leg(m, { { x, 0.86, z, 0.13 }, { x, 0.58, z + 0.05, 0.1 }, { x, 0.34, z, 0.075 }, { x, 0.14, z, 0.07 }, { x, 0.06, z - 0.03, 0.085 } }, c)
			else -- задняя: колено вперёд, скакательный сустав назад
				leg(m, { { x, 0.9, z - 0.06, 0.18 }, { x, 0.6, z - 0.08, 0.13 }, { x, 0.38, z + 0.13, 0.07 }, { x, 0.14, z + 0.06, 0.062 }, { x, 0.06, z + 0.02, 0.08 } }, c)
			end
			egg(m, x, 0.065, z - 0.08 + (if i == 2 then 0.05 else 0), 0.085, 0.065, 0.13, 8, w)
			for q = -1, 1 do egg(m, x + q * 0.045, 0.04, z - 0.2 + (if i == 2 then 0.05 else 0), 0.016, 0.02, 0.03, 4, INK) end
		end
	end
	local function flow(x, y, z) return 0, -0.45, 1 end
	coat(M.body, 3, 520, 0.13, 0.028, 0.4, flow, 1.12) coat(M.head, 4, 150, 0.08, 0.02, 0.35, flow, 1.1) coat(M.tail, 5, 170, 0.18, 0.03, 0.6, function() return 0, -0.3, 1 end, 1.15)
	return { meshes = M, pivots = { head = { 0, 1.4, -0.7 }, tail = { 0, 1.3, 1 }, legA = { 0, 0.85, 0 }, legB = { 0, 0.85, 0 } } }
end

local BIRD = { { { 0.5, 0.38, 0.28 }, { 0.82, 0.72, 0.58 }, { 0.3, 0.2, 0.14 } }, { { 0.28, 0.42, 0.6 }, { 0.95, 0.74, 0.36 }, { 0.12, 0.16, 0.24 } }, { { 0.9, 0.91, 0.93 }, { 1, 1, 1 }, { 0.45, 0.47, 0.52 } }, { { 0.2, 0.6, 0.36 }, { 0.92, 0.8, 0.24 }, { 0.1, 0.25, 0.3 } } }
function make.bird(kind: number): Shape -- воробей, синица, чайка, попугай
	local c, w, d = BIRD[kind][1], BIRD[kind][2], BIRD[kind][3]
	local M = groups({ "body", "head", "wingL", "wingR" })
	local function spots(x, y, z, ny, r, g, b)
		local k = 0.9 + speck(x, y, z, 11) * 0.4
		return r * k, g * k, b * k
	end
	sculpt(M.body, { { 0, 0.52, 0.1, 0, 0.56, -0.12, 0.24, 0.27, c[1], c[2], c[3] }, { 0, 0.44, -0.12, 0, 0.42, 0.1, 0.22, 0.18, w[1], w[2], w[3] }, { 0, 0.56, 0.25, 0, 0.6, 0.48, 0.15, 0.07, c[1], c[2], c[3] }, { 0, 0.66, -0.2, 0, 0.8, -0.28, 0.2, 0.16, c[1], c[2], c[3] } }, 0.09, 0.07, spots)
	coat(M.body, 4, 190, 0.11, 0.075, 0.12, function() return 0, -0.1, 1 end, 1.2)
	for i = -2, 2 do feather(M.body, i * 0.03, 0.6 - abs(i) * 0.008, 0.42, i * 0.1, 0.04, 1, 1, 0, -i * 0.1, 0.42 - abs(i) * 0.03, 0.09, d, c) end
	sculpt(M.head, { { 0, 0.92, -0.31, 0, 0.93, -0.36, 0.185, 0.165, c[1], c[2], c[3] }, { 0, 0.87, -0.4, 0, 0.84, -0.34, 0.12, 0.14, w[1], w[2], w[3] } }, 0.05, 0.055, function(x, y, z, ny, r, g, b)
		if kind ~= 3 and y > 1.01 then return d[1], d[2], d[3] end
		return spots(x, y, z, ny, r, g, b)
	end)
	local beak = if kind == 3 then { 0.95, 0.66, 0.14 } elseif kind == 4 then { 0.16, 0.14, 0.15 } else { 0.3, 0.24, 0.2 }
	local long = if kind == 3 then 0.24 else 0.15
	leg(M.head, { { 0, 0.925, -0.48, 0.06 }, { 0, 0.92, -0.48 - long * 0.6, 0.038 }, { 0, 0.895, -0.48 - long, 0.006 } }, beak, 6)
	leg(M.head, { { 0, 0.885, -0.48, 0.045 }, { 0, 0.875, -0.48 - long * 0.75, 0.008 } }, { beak[1] * 0.8, beak[2] * 0.8, beak[3] * 0.8 }, 5)
	for s = -1, 1, 2 do
		eye(M.head, s * 0.13, 0.965, -0.42, 0.034, s, 0.1, -0.4, { 0.14, 0.08, 0.04 })
		local m = if s < 0 then M.wingL else M.wingR -- раскрытое крыло: кроющие, потом маховые веером
		egg(m, s * 0.36, 0.66, -0.06, 0.24, 0.045, 0.13, 8, c)
		for i = 0, 8 do
			local t = i / 8
			local a = -0.15 + t * 1.35
			feather(m, s * (0.24 + t * 0.34), 0.655 + t * 0.01, -0.03 - t * 0.04, s * sin(a), 0, cos(a), cos(a), 0, -s * sin(a), 0.34 + t * 0.16, 0.12, if i % 2 == 0 then d else { d[1] * 1.15, d[2] * 1.15, d[3] * 1.15 }, c)
			if i < 7 then feather(m, s * (0.24 + t * 0.3), 0.685, -0.06 - t * 0.02, s * sin(a), -0.05, cos(a), cos(a), 0, -s * sin(a), 0.22, 0.11, c, w) end
		end
		leg(M.body, { { s * 0.09, 0.36, 0.02, 0.045 }, { s * 0.1, 0.2, 0.06, 0.022 }, { s * 0.1, 0.03, 0, 0.018 } }, { 0.55, 0.38, 0.28 }, 5)
		for q = -1, 2 do
			local a = if q == 2 then pi else q * 0.5
			leg(M.body, { { s * 0.1, 0.03, 0, 0.016 }, { s * 0.1 + sin(a) * 0.1, 0.02, -cos(a) * 0.1, 0.008 } }, { 0.5, 0.34, 0.25 }, 3)
		end
	end
	return { meshes = M, pivots = { head = { 0, 0.75, -0.24 }, wingL = { -0.2, 0.66, 0 }, wingR = { 0.2, 0.66, 0 } } }
end

function make.squirrel(_: number): Shape
	local c, w, d = { 0.68, 0.33, 0.14 }, { 0.96, 0.9, 0.8 }, { 0.45, 0.2, 0.09 }
	local M = groups({ "body", "head", "tail" })
	sculpt(M.body, {
		{ 0, 0.42, 0.14, 0, 0.82, 0, 0.33, 0.22, c[1], c[2], c[3] }, { 0, 0.46, -0.06, 0, 0.84, -0.12, 0.25, 0.16, w[1], w[2], w[3] },
		{ 0.22, 0.28, 0.1, 0.2, 0.1, -0.16, 0.2, 0.08, c[1], c[2], c[3] }, { -0.22, 0.28, 0.1, -0.2, 0.1, -0.16, 0.2, 0.08, c[1], c[2], c[3] },
		{ 0.17, 0.84, -0.06, 0.16, 0.62, -0.28, 0.09, 0.055, c[1], c[2], c[3] }, { -0.17, 0.84, -0.06, -0.16, 0.62, -0.28, 0.09, 0.055, c[1], c[2], c[3] },
		{ 0.16, 0.62, -0.28, 0.07, 0.66, -0.42, 0.05, 0.045, d[1], d[2], d[3] }, { -0.16, 0.62, -0.28, -0.07, 0.66, -0.42, 0.05, 0.045, d[1], d[2], d[3] },
	}, 0.07, 0.07, nil)
	for s = -1, 1, 2 do leg(M.body, { { s * 0.2, 0.08, -0.05, 0.08 }, { s * 0.21, 0.05, -0.32, 0.05 }, { s * 0.21, 0.04, -0.42, 0.02 } }, d, 6) end
	egg(M.body, 0, 0.66, -0.47, 0.085, 0.11, 0.085, 9, { 0.55, 0.34, 0.16 }) egg(M.body, 0, 0.74, -0.47, 0.1, 0.05, 0.1, 9, { 0.36, 0.24, 0.14 }) -- жёлудь
	sculpt(M.head, { { 0, 1.2, -0.1, 0, 1.18, -0.24, 0.215, 0.17, c[1], c[2], c[3] }, { 0, 1.11, -0.34, 0, 1.1, -0.4, 0.1, 0.07, w[1], w[2], w[3] }, { 0.1, 1.11, -0.2, -0.1, 1.11, -0.2, 0.13, 0.13, c[1], c[2], c[3] } }, 0.06, 0.055, nil)
	egg(M.head, 0, 1.14, -0.47, 0.03, 0.025, 0.022, 6, { 0.2, 0.12, 0.1 })
	for s = -1, 1, 2 do
		eye(M.head, s * 0.145, 1.24, -0.27, 0.05, s, 0.15, -0.6, { 0.16, 0.08, 0.04 })
		ear(M.head, s * 0.12, 1.36, -0.08, s * 0.16, 0.98, 0.05, 1, -s * 0.16, 0, 0.22, 0.06, c, { 0.85, 0.6, 0.5 })
		for i = -2, 2 do leg(M.head, { { s * 0.15 + i * 0.008, 1.52, -0.07, 0.01 }, { s * 0.18 + i * 0.025, 1.7, -0.05, 0.002 } }, d, 3) end -- кисточки
	end
	whiskers(M.head, 0, 1.11, -0.42, function(s, i) return s * 0.9, i * 0.18, -0.3 end, 0.24)
	sculpt(M.tail, { { 0, 0.3, 0.36, 0, 0.62, 0.62, 0.1, 0.17, c[1], c[2], c[3] }, { 0, 0.62, 0.62, 0, 1.25, 0.66, 0.17, 0.23, c[1], c[2], c[3] }, { 0, 1.25, 0.66, 0, 1.62, 0.84, 0.23, 0.17, 0.84, 0.5, 0.26 }, { 0, 1.62, 0.84, 0, 1.68, 1.06, 0.17, 0.08, 0.95, 0.72, 0.46 } }, 0.09, 0.085, nil)
	local function flow(x, y, z) return 0, -0.6, 1 end
	coat(M.body, 3, 330, 0.09, 0.02, 0.4, flow, 1.12) coat(M.head, 4, 130, 0.055, 0.016, 0.4, flow, 1.1)
	coat(M.tail, 5, 560, 0.24, 0.028, 0.9, function(x, y, z) return x * 2, 0.7, z - 0.6 end, 1.3) -- пышный хвост
	return { meshes = M, pivots = { head = { 0, 1, -0.05 }, tail = { 0, 0.4, 0.4 } } }
end

function make.crab(kind: number): Shape -- красный, синий, розовый
	local c = ({ { 0.78, 0.25, 0.14 }, { 0.3, 0.46, 0.66 }, { 0.82, 0.38, 0.48 } })[kind]
	local pale = { min(c[1] * 1.25, 1), c[2] * 1.7 + 0.16, c[3] * 1.5 + 0.18 }
	local M = groups({ "body", "legA", "legB", "clawL", "clawR" })
	egg(M.body, 0, 0.46, 0, 0.64, 0.24, 0.47, 20, function(x, y, z, ny)
		if ny < -0.1 then return pale[1], pale[2], pale[3] end
		local k = 0.82 + speck(x, y, z, 6) * 0.5 + (if speck(x, y, z, 17) > 0.24 then 0.24 else 0) -- бугорки и крапинки
		return c[1] * k, c[2] * k, c[3] * k
	end, function(px, py, pz) -- спереди зубчатый край, сверху выпуклый
		local rim = 1 + (if pz < -0.2 then sin(px * 24) * 0.03 else 0) - max(pz, 0) * 0.18
		return px * rim * (1 - max(pz, 0) * 0.25), if py > 0 then py ^ 0.8 * 1.1 + noise(px * 4, pz * 4, 1) * 0.16 else py * 0.8, pz * rim
	end)
	for s = -1, 1, 2 do
		leg(M.body, { { s * 0.2, 0.56, -0.36, 0.045 }, { s * 0.22, 0.78, -0.42, 0.035 } }, c, 6)
		eye(M.body, s * 0.22, 0.83, -0.43, 0.065, s * 0.3, 0.2, -1, { 0.1, 0.07, 0.06 })
		leg(M.body, { { s * 0.08, 0.5, -0.46, 0.014 }, { s * 0.13, 0.62, -0.72, 0.004 } }, pale, 3) -- усики
		for i = 0, 3 do -- четыре пары ног, по три сустава
			local m = if (i % 2 == 0) == (s > 0) then M.legA else M.legB
			local z = -0.16 + i * 0.17
			local o = (i - 1.2) * 0.14
			leg(m, { { s * 0.5, 0.42, z, 0.065 }, { s * 0.82, 0.62, z + o, 0.055 }, { s * 1.03, 0.36, z + o * 1.8, 0.042 }, { s * 1.14, 0.02, z + o * 2.2, 0.008 } }, { c[1] * 0.82, c[2] * 0.82, c[3] * 0.82 }, 5)
		end
		local m, big = if s < 0 then M.clawL else M.clawR, if s < 0 then 1 else 0.84
		leg(m, { { s * 0.52, 0.45, -0.26, 0.09 }, { s * 0.8, 0.5, -0.4, 0.085 }, { s * 0.84, 0.52, -0.52, 0.08 } }, c, 6)
		egg(m, s * 0.82, 0.54, -0.66, 0.15 * big, 0.14 * big, 0.22 * big, 10, function(x, y, z, ny) local k = 0.9 + speck(x, y, z, 9) * 0.5 return c[1] * k, c[2] * k, c[3] * k end)
		for q = -1, 1, 2 do -- клешня: два загнутых пальца
			leg(m, { { s * 0.82, 0.54 + q * 0.06, -0.78, 0.085 * big }, { s * 0.81, 0.54 + q * 0.13, -0.95, 0.055 * big }, { s * 0.78, 0.54 + q * 0.03, -1.08, 0.008 } }, { c[1] * 0.7 + 0.2, c[2] * 0.7 + 0.16, c[3] * 0.7 + 0.14 }, 6)
		end
	end
	return { meshes = M, pivots = { clawL = { -0.55, 0.46, -0.26 }, clawR = { 0.55, 0.46, -0.26 }, legA = { 0, 0.42, 0 }, legB = { 0, 0.42, 0 } } }
end

function make.snail(kind: number): Shape
	local c = ({ { 0.62, 0.38, 0.2 }, { 0.78, 0.66, 0.42 }, { 0.5, 0.32, 0.3 } })[kind]
	local skin = { 0.62, 0.54, 0.4 }
	local M = groups({ "body", "head", "shell" })
	local function wet(x, y, z, ny, r, g, b)
		local k = 0.86 + speck(x, y, z, 14) * 0.5
		return r * k, g * k, b * k
	end
	sculpt(M.body, { { 0, 0.12, -0.5, 0, 0.14, 0.4, 0.15, 0.16, skin[1], skin[2], skin[3] }, { 0, 0.11, 0.4, 0, 0.05, 0.95, 0.13, 0.03, skin[1], skin[2], skin[3] }, { 0.1, 0.06, -0.4, 0.1, 0.06, 0.4, 0.08, 0.08, skin[1] * 1.1, skin[2] * 1.1, skin[3] }, { -0.1, 0.06, -0.4, -0.1, 0.06, 0.4, 0.08, 0.08, skin[1] * 1.1, skin[2] * 1.1, skin[3] } }, 0.08, 0.07, wet)
	sculpt(M.head, { { 0, 0.16, -0.45, 0, 0.36, -0.72, 0.15, 0.13, skin[1], skin[2], skin[3] }, { 0, 0.36, -0.72, 0, 0.34, -0.84, 0.13, 0.1, skin[1], skin[2], skin[3] } }, 0.08, 0.06, wet)
	for s = -1, 1, 2 do
		leg(M.head, { { s * 0.07, 0.42, -0.76, 0.035 }, { s * 0.11, 0.62, -0.84, 0.022 }, { s * 0.14, 0.78, -0.88, 0.02 } }, skin, 5)
		eye(M.head, s * 0.14, 0.8, -0.885, 0.034, s * 0.3, 0.2, -1, { 0.1, 0.08, 0.06 })
		leg(M.head, { { s * 0.05, 0.3, -0.9, 0.02 }, { s * 0.07, 0.25, -1, 0.012 } }, skin, 4)
	end
	-- Раковина: настоящая спираль, каждый виток шире прежнего.
	local coil = {}
	for i = 0, 46 do
		local t = i / 46
		local a = t * 2 * pi * 2.7
		local g = math.exp((t - 1) * 1.9)
		table.insert(coil, { 0.16 * (1 - t) + 0.02, 0.6 - cos(a + 0.9) * 0.34 * g, 0.18 + sin(a + 0.9) * 0.36 * g, 0.3 * g })
	end
	Flora.tube(M.shell, coil, 10, c, function(w, y, r, cx, cz)
		local k = 0.84 + sin(w * 3) * 0.14 + noise(y * 9, cz * 6, kind) * 0.34
		return 1, c[1] * k, c[2] * k, c[3] * k
	end)
	return { meshes = M, pivots = { head = { 0, 0.2, -0.4 }, shell = { 0, 0.3, 0.2 } } }
end

function make.beetle(kind: number): Shape
	local c = ({ { 0.08, 0.36, 0.24 }, { 0.14, 0.16, 0.42 }, { 0.36, 0.14, 0.32 } })[kind]
	local M = groups({ "body", "legA", "legB" })
	egg(M.body, 0, 0.36, 0.14, 0.37, 0.27, 0.56, 18, function(x, y, z, ny)
		if abs(x) < 0.016 and ny > 0 then return 0.02, 0.02, 0.03 end -- шов надкрылий
		local k = 0.75 + max(ny, 0) * 0.6 + sin(x * 60) * 0.1
		return c[1] * k, c[2] * k + max(ny, 0) * 0.08, c[3] * k
	end, function(px, py, pz) return px, if py > 0 then py else py * 0.6, pz end)
	egg(M.body, 0, 0.34, -0.42, 0.28, 0.2, 0.17, 12, { c[1] * 0.7, c[2] * 0.7, c[3] * 0.7 }) egg(M.body, 0, 0.3, -0.62, 0.16, 0.12, 0.13, 10, INK)
	for s = -1, 1, 2 do
		eye(M.body, s * 0.12, 0.34, -0.68, 0.035, s, 0.2, -0.6, { 0.2, 0.1, 0.05 })
		leg(M.body, { { s * 0.06, 0.34, -0.72, 0.035 }, { s * 0.18, 0.44, -0.95, 0.03 }, { s * 0.08, 0.56, -1.12, 0.008 } }, INK, 5) -- рога
		leg(M.body, { { s * 0.09, 0.32, -0.7, 0.012 }, { s * 0.3, 0.38, -0.9, 0.006 }, { s * 0.36, 0.34, -1.02, 0.014 } }, INK, 3)
		for i = 0, 2 do
			local z, o = -0.3 + i * 0.3, (i - 0.8) * 0.16
			leg(if (i % 2 == 0) == (s > 0) then M.legA else M.legB, { { s * 0.2, 0.24, z, 0.05 }, { s * 0.46, 0.34, z + o, 0.038 }, { s * 0.62, 0.05, z + o * 1.9, 0.02 }, { s * 0.72, 0.02, z + o * 2.3, 0.008 } }, { 0.07, 0.06, 0.08 }, 5)
		end
	end
	return { meshes = M, pivots = { legA = { 0, 0.22, 0 }, legB = { 0, 0.22, 0 } } }
end

function make.ladybird(_: number): Shape
	local M = groups({ "body", "wingL", "wingR" })
	egg(M.body, 0, 0.26, 0.04, 0.27, 0.16, 0.37, 12, INK) egg(M.body, 0, 0.3, -0.36, 0.2, 0.15, 0.13, 10, function(x, y, z) if abs(x) > 0.1 and y > 0.3 then return 0.95, 0.94, 0.88 end return 0.04, 0.04, 0.05 end)
	egg(M.body, 0, 0.26, -0.47, 0.11, 0.09, 0.08, 8, INK)
	for s = -1, 1, 2 do
		egg(M.body, s * 0.07, 0.29, -0.53, 0.02, 0.02, 0.02, 5, { 0.9, 0.9, 0.86 })
		leg(M.body, { { s * 0.05, 0.3, -0.52, 0.01 }, { s * 0.13, 0.37, -0.64, 0.012 } }, INK, 3)
		for i = 0, 2 do leg(M.body, { { s * 0.2, 0.18, i * 0.2 - 0.18, 0.025 }, { s * 0.36, 0.16, i * 0.24 - 0.22, 0.02 }, { s * 0.42, 0.01, i * 0.27 - 0.25, 0.006 } }, INK, 4) end
		egg(if s < 0 then M.wingL else M.wingR, s * 0.02, 0.27, 0.06, 0.33, 0.27, 0.42, 20, function(x, y, z)
			for _, p in { { 0.13, -0.16 }, { 0.22, 0.06 }, { 0.12, 0.26 } } do
				if (abs(x) - p[1]) ^ 2 + (z - p[2]) ^ 2 < 0.0048 then return 0.03, 0.03, 0.04 end
			end
			return 0.72, 0.07, 0.05
		end, function(px, py, pz) return if px * s < 0 then 0 else px, max(py, 0.02), pz end)
	end
	return { meshes = M, pivots = { wingL = { -0.05, 0.4, -0.3 }, wingR = { 0.05, 0.4, -0.3 } } }
end

function make.bat(_: number): Shape
	local c, skin = { 0.34, 0.25, 0.22 }, { 0.3, 0.19, 0.2 }
	local M = groups({ "body", "wingL", "wingR" })
	sculpt(M.body, { { 0, 0.02, 0.05, 0, -0.1, 0.24, 0.2, 0.12, c[1], c[2], c[3] }, { 0, 0.12, -0.12, 0, 0.14, -0.18, 0.18, 0.16, c[1] * 1.2, c[2] * 1.2, c[3] * 1.2 }, { 0, 0.07, -0.3, 0, 0.06, -0.36, 0.08, 0.06, skin[1] * 1.3, skin[2] * 1.3, skin[3] * 1.3 } }, 0.07, 0.06, nil)
	coat(M.body, 4, 190, 0.08, 0.02, 0.5, function() return 0, -0.4, 1 end, 1.25)
	for s = -1, 1, 2 do
		ear(M.body, s * 0.1, 0.25, -0.14, s * 0.25, 0.95, 0, 1, -s * 0.25, 0, 0.3, 0.085, skin, { 0.62, 0.42, 0.42 })
		eye(M.body, s * 0.09, 0.17, -0.3, 0.032, s * 0.5, 0.1, -1, { 0.9, 0.62, 0.2 })
		-- Крыло: кости пальцев и перепонка между ними.
		local m = if s < 0 then M.wingL else M.wingR
		local elbow, wrist = { s * 0.5, 0.16, -0.12 }, { s * 0.82, 0.12, -0.34 }
		leg(m, { { s * 0.15, 0.08, -0.05, 0.04 }, { elbow[1], elbow[2], elbow[3], 0.03 }, { wrist[1], wrist[2], wrist[3], 0.022 } }, skin, 5)
		local tips = { { s * 1.62, 0.04, -0.12 }, { s * 1.42, 0, 0.34 }, { s * 1.02, 0, 0.52 }, { s * 0.55, 0, 0.5 }, { s * 0.16, 0, 0.3 } }
		for i = 1, 3 do leg(m, { { wrist[1], wrist[2], wrist[3], 0.018 }, { tips[i][1], tips[i][2], tips[i][3], 0.006 } }, skin, 4) end
		local A = put(m, wrist[1], wrist[2] - 0.005, wrist[3], 0, 1, 0, 0.4, 0.26, 0.27)
		local E = put(m, elbow[1], elbow[2] - 0.005, elbow[3], 0, 1, 0, 0.4, 0.26, 0.27)
		local R = put(m, s * 0.14, 0.06, -0.02, 0, 1, 0, 0.4, 0.26, 0.27)
		local before = nil
		for i = 1, 5 do
			local t = put(m, tips[i][1], tips[i][2], tips[i][3], 0, 1, 0, 0.3, 0.18, 0.2)
			local from = if i <= 3 then A elseif i == 4 then E else R
			if before then
				local p, q = tips[i - 1], tips[i]
				local mid = put(m, (p[1] + q[1]) / 2 + (wrist[1] - (p[1] + q[1]) / 2) * 0.16, 0.02, (p[3] + q[3]) / 2 - 0.12, 0, 1, 0, 0.34, 0.21, 0.23) -- вырез между пальцами
				local last = if i <= 4 then A else E
				face(m, last, before, mid) face(m, last, mid, t)
				if from ~= last then face(m, last, t, from) end
			end
			before = t
		end
	end
	return { meshes = M, pivots = { wingL = { -0.18, 0.08, 0 }, wingR = { 0.18, 0.08, 0 } } }
end

function make.deer(kind: number): Shape -- 1 олениха, 2 олень с рогами
	local c, w, d = { 0.56, 0.34, 0.19 }, { 0.92, 0.85, 0.74 }, { 0.3, 0.18, 0.11 }
	local M = groups({ "body", "head" })
	local function dapple(x, y, z, ny, r, g, b) -- светлые пятна на спине, тёмный хребет
		if ny > 0.9 and abs(x) < 0.12 and z > -0.9 then return d[1], d[2], d[3] end
		if y > 2.55 and ny > -0.1 and speck(x, y, z, 3.1) > 0.3 then return w[1], w[2], w[3] end
		local k = 0.92 + speck(x, y, z, 6) * 0.24
		return r * k, g * k, b * k
	end
	local blobs: { Blob } = {
		{ 0, 2.56, -0.62, 0, 2.62, 0.3, 0.6, 0.52, c[1], c[2], c[3] }, { 0, 2.62, 0.3, 0, 2.66, 1.18, 0.5, 0.55, c[1], c[2], c[3] },
		{ 0, 2.2, -0.5, 0, 2.3, 0.7, 0.42, 0.36, w[1] * 0.9, w[2] * 0.86, w[3] * 0.8 }, { 0, 2.78, -0.85, 0, 3.05, -1.05, 0.44, 0.33, c[1], c[2], c[3] },
		{ 0, 2.72, 1.52, 0, 2.46, 1.72, 0.17, 0.07, w[1], w[2], w[3] },
	}
	for s = -1, 1, 2 do
		table.insert(blobs, { s * 0.3, 2.5, 1.12, s * 0.38, 1.82, 1.06, 0.42, 0.21, c[1], c[2], c[3] })
		table.insert(blobs, { s * 0.3, 2.42, -0.72, s * 0.36, 1.72, -0.7, 0.34, 0.16, c[1], c[2], c[3] })
	end
	sculpt(M.body, blobs, 0.2, 0.23, dapple)
	for s = -1, 1, 2 do
		leg(M.body, { { s * 0.36, 1.95, -0.7, 0.18 }, { s * 0.37, 1.35, -0.72, 0.125 }, { s * 0.37, 1.12, -0.76, 0.115 }, { s * 0.37, 0.95, -0.72, 0.08 }, { s * 0.37, 0.32, -0.7, 0.066 }, { s * 0.37, 0.2, -0.74, 0.085 }, { s * 0.37, 0.12, -0.78, 0.075 } }, c, 8)
		leg(M.body, { { s * 0.38, 2.05, 1.05, 0.24 }, { s * 0.39, 1.6, 0.94, 0.17 }, { s * 0.39, 1.16, 1.28, 0.1 }, { s * 0.39, 1.0, 1.28, 0.09 }, { s * 0.39, 0.34, 1.14, 0.068 }, { s * 0.39, 0.2, 1.1, 0.085 }, { s * 0.39, 0.12, 1.06, 0.075 } }, c, 8)
		for _, z in { -0.82, 1.02 } do for q = -1, 1, 2 do leg(M.body, { { s * 0.38 + q * 0.04, 0.16, z + 0.02, 0.06 }, { s * 0.38 + q * 0.04, 0.01, z - 0.06, 0.055 } }, INK, 6) end end
	end
	sculpt(M.head, {
		{ 0, 2.95, -0.98, 0, 3.7, -1.34, 0.34, 0.22, c[1], c[2], c[3] }, { 0, 3.7, -1.34, 0, 4.28, -1.52, 0.22, 0.2, c[1], c[2], c[3] },
		{ 0, 4.42, -1.56, 0, 4.4, -1.78, 0.25, 0.22, c[1], c[2], c[3] }, { 0, 4.34, -1.9, 0, 4.18, -2.34, 0.17, 0.115, c[1] * 1.1, c[2] * 1.1, c[3] * 1.1 },
		{ 0, 4.16, -1.9, 0, 4.1, -2.26, 0.1, 0.08, w[1], w[2], w[3] }, { 0, 3.55, -1.44, 0, 4.1, -1.66, 0.12, 0.1, w[1], w[2], w[3] },
	}, 0.1, 0.12, function(x, y, z, ny, r, g, b) local k = 0.93 + speck(x, y, z, 7) * 0.2 return r * k, g * k, b * k end)
	egg(M.head, 0, 4.2, -2.44, 0.085, 0.065, 0.05, 8, INK)
	for s = -1, 1, 2 do
		eye(M.head, s * 0.2, 4.43, -1.85, 0.065, s, 0.1, -0.4, { 0.18, 0.09, 0.04 })
		ear(M.head, s * 0.18, 4.56, -1.5, s * 0.82, 0.55, 0.1, 0.1, -0.1, 0.98, 0.58, 0.14, c, { 0.9, 0.76, 0.66 })
		if kind == 2 then -- рога: ствол и отростки
			local horn = { 0.62, 0.5, 0.36 }
			leg(M.head, { { s * 0.12, 4.62, -1.58, 0.075 }, { s * 0.34, 5.02, -1.4, 0.06 }, { s * 0.6, 5.42, -1.42, 0.05 }, { s * 0.66, 5.9, -1.62, 0.015 } }, horn, 6)
			for _, q in { { 0.2, 4.78, -1.52, 0.3, 4.98, -1.92 }, { 0.42, 5.14, -1.4, 0.5, 5.5, -1.05 }, { 0.58, 5.4, -1.42, 0.92, 5.72, -1.34 } } do
				leg(M.head, { { s * q[1], q[2], q[3], 0.05 }, { s * (q[1] + q[4]) / 2, (q[2] + q[5]) / 2 - 0.03, (q[3] + q[6]) / 2, 0.036 }, { s * q[4], q[5], q[6], 0.008 } }, horn, 5)
			end
		end
	end
	local function flow(x, y, z) return 0, -0.5, 1 end
	coat(M.body, 3, 420, 0.17, 0.035, 0.25, flow, 1.1) coat(M.head, 4, 190, 0.13, 0.03, 0.3, function() return 0, -1, 0.3 end, 1.1)
	return { meshes = M, pivots = { head = { 0, 3, -0.95 } } }
end

-- Рыба прыгает в +X. 1 речная, 2 ледяная, 3 пещерная.
function make.fish(kind: number): Shape
	local c = ({ { 0.72, 0.46, 0.24 }, { 0.5, 0.62, 0.72 }, { 0.5, 0.34, 0.72 } })[kind]
	local M = groups({ "body", "tail" })
	egg(M.body, 0.05, 0, 0, 1.12, 0.42, 0.24, 20, function(x, y, z, ny)
		local row = floor(x * 9)
		local scale = if sin(x * 56) * sin((y + row % 2 * 0.05) * 56) > 0.25 then 1.22 else 0.9 -- чешуя
		local belly = max(0, min((-y + 0.05) * 3.4, 1))
		if x > 0.72 and x < 0.77 then scale = 0.5 elseif x > 0.77 then scale = 1 end -- жаберная щель
		local k = scale * (0.8 + max(ny, 0) * 0.25)
		return (c[1] + (0.95 - c[1]) * belly) * k, (c[2] + (0.94 - c[2]) * belly) * k, (c[3] + (0.9 - c[3]) * belly) * k
	end, function(px, py, pz) local t = (px + 1) / 2 return px, py * (0.35 + sin(t ^ 0.8 * pi) * 0.72), pz * (0.3 + sin(t ^ 0.7 * pi) * 0.8) end)
	for s = -1, 1, 2 do
		eye(M.body, 0.94, 0.09, s * 0.13, 0.055, 0.2, 0.1, s, { 0.92, 0.76, 0.3 })
		for i = 0, 3 do feather(M.body, 0.58, -0.1 - i * 0.02, s * 0.2, -0.9, -0.25 - i * 0.16, s * 0.3, 0, 1, 0, 0.42 - i * 0.04, 0.1, c, { 0.9, 0.7, 0.5 }) end
	end
	for i = 0, 6 do feather(M.body, 0.3 - i * 0.11, 0.33 - i * 0.012, 0, -0.5, 0.86, 0, 0.86, 0.5, 0, 0.36 - i * 0.025, 0.14, c, { c[1] * 1.3, c[2] * 1.2, c[3] * 1.1 }) end
	for i = 0, 3 do feather(M.body, -0.35 - i * 0.09, -0.26 + i * 0.02, 0, -0.6, -0.8, 0, 0.8, -0.6, 0, 0.26, 0.12, c, { 0.9, 0.7, 0.5 }) end
	for s = -1, 1, 2 do for i = 0, 4 do local a = s * (0.1 + i * 0.16) feather(M.tail, -1.0, 0, 0, -cos(a), sin(a), 0, sin(a), cos(a), 0, 0.5 + i * 0.07, 0.17, c, { c[1] * 1.3, c[2] * 1.2, c[3] * 1.1 }) end end
	return { meshes = M, pivots = { tail = { -1, 0, 0 } } }
end

-- Курица клюёт зерно. Смотрит в -Z.
function make.hen(kind: number): Shape
	local c, d = ({ { 0.62, 0.34, 0.16 }, { 0.94, 0.92, 0.87 }, { 0.3, 0.26, 0.25 } })[kind], ({ { 0.16, 0.12, 0.1 }, { 0.72, 0.7, 0.66 }, { 0.08, 0.1, 0.1 } })[kind]
	local M = groups({ "body", "head", "wingL", "wingR" })
	sculpt(M.body, { { 0, 0.72, -0.16, 0, 0.74, 0.22, 0.37, 0.33, c[1], c[2], c[3] }, { 0, 0.8, 0.34, 0, 1.06, 0.6, 0.24, 0.12, c[1], c[2], c[3] }, { 0, 0.86, -0.34, 0, 1.05, -0.42, 0.24, 0.17, c[1] * 1.1, c[2] * 1.15, c[3] * 1.15 } }, 0.13, 0.1, function(x, y, z, ny, r, g, b) local k = 0.9 + speck(x, y, z, 8) * 0.4 return r * k, g * k, b * k end)
	coat(M.body, 4, 240, 0.17, 0.13, 0.15, function() return 0, -0.25, 1 end, 1.25)
	for i = -2, 2 do feather(M.body, i * 0.035, 1.04, 0.56, i * 0.1, 0.82, 0.5, 1, 0, 0, 0.5 - abs(i) * 0.05, 0.15, d, c) end
	sculpt(M.head, { { 0, 0.96, -0.4, 0, 1.3, -0.52, 0.17, 0.11, c[1] * 1.15, c[2] * 1.2, c[3] * 1.2 }, { 0, 1.38, -0.55, 0, 1.38, -0.59, 0.135, 0.12, c[1] * 1.1, c[2] * 1.1, c[3] * 1.1 } }, 0.06, 0.06, nil)
	coat(M.head, 5, 110, 0.13, 0.06, 0.2, function() return 0, -1, 0.2 end, 1.2, function(_, y) return y < 1.34 end)
	leg(M.head, { { 0, 1.37, -0.68, 0.045 }, { 0, 1.34, -0.77, 0.028 }, { 0, 1.31, -0.83, 0.005 } }, { 0.88, 0.66, 0.24 }, 6)
	for i = 0, 3 do egg(M.head, 0, 1.52 + sin(i * 1.05) * 0.025, -0.66 + i * 0.065, 0.02, 0.06, 0.045, 6, { 0.8, 0.1, 0.09 }) end -- гребень
	for s = -1, 1, 2 do
		egg(M.head, s * 0.04, 1.24, -0.67, 0.022, 0.06, 0.03, 6, { 0.8, 0.1, 0.09 })
		eye(M.head, s * 0.105, 1.41, -0.63, 0.027, s, 0, -0.4, { 0.9, 0.5, 0.12 })
		local w = if s < 0 then M.wingL else M.wingR
		egg(w, s * 0.35, 0.78, 0.06, 0.07, 0.2, 0.34, 9, c)
		for i = 0, 6 do feather(w, s * (0.4 - i * 0.004), 0.9 - i * 0.045, -0.06 + i * 0.03, -s * 0.06, -0.14, 1, 0, 1, 0, 0.44, 0.12, if i > 3 then d else c, { c[1] * 1.3, c[2] * 1.3, c[3] * 1.3 }) end
		leg(M.body, { { s * 0.13, 0.5, 0.02, 0.09 }, { s * 0.14, 0.32, 0.04, 0.04 }, { s * 0.14, 0.05, -0.02, 0.03 } }, { 0.86, 0.62, 0.24 }, 6)
		for q = -1, 2 do local a = if q == 2 then pi else q * 0.55 leg(M.body, { { s * 0.14, 0.05, -0.02, 0.026 }, { s * 0.14 + sin(a) * 0.17, 0.02, -0.02 - cos(a) * 0.17, 0.008 } }, { 0.84, 0.58, 0.22 }, 4) end
	end
	return { meshes = M, pivots = { head = { 0, 0.95, -0.36 }, wingL = { -0.3, 0.95, 0 }, wingR = { 0.3, 0.95, 0 } } }
end

-- Корова пасётся. Смотрит в -Z.
function make.cow(kind: number): Shape
	local c, w = ({ { 0.16, 0.13, 0.12 }, { 0.5, 0.27, 0.14 }, { 0.26, 0.17, 0.12 } })[kind], { 0.94, 0.91, 0.86 }
	local M = groups({ "body", "head", "tail" })
	local function patch(x, y, z, ny, r, g, b)
		local dark = noise(x * 0.9 + kind * 3, y * 0.9, z * 0.9) + noise(x * 2.4, y * 2.4, z * 2.4) * 0.25 > 0.02
		local q = if r > 0.9 then w elseif dark then c else w
		local k = 0.95 + speck(x, y, z, 7) * 0.14
		return q[1] * k, q[2] * k, q[3] * k
	end
	local blobs: { Blob } = { { 0, 1.95, -0.95, 0, 1.95, 0.2, 0.62, 0.68, 0.5, 0.5, 0.5 }, { 0, 1.95, 0.2, 0, 2.05, 1.15, 0.68, 0.58, 0.5, 0.5, 0.5 }, { 0, 2.3, -1, 0, 2.42, -1.3, 0.38, 0.3, 0.5, 0.5, 0.5 }, { 0, 1.28, 0.82, 0, 1.24, 0.95, 0.2, 0.17, 0.92, 0.7, 0.66 } }
	for s = -1, 1, 2 do
		table.insert(blobs, { s * 0.36, 1.9, 1.12, s * 0.42, 1.2, 1.15, 0.4, 0.21, 0.5, 0.5, 0.5 })
		table.insert(blobs, { s * 0.36, 1.8, -0.95, s * 0.4, 1.15, -0.95, 0.34, 0.19, 0.5, 0.5, 0.5 })
	end
	sculpt(M.body, blobs, 0.2, 0.19, function(x, y, z, ny, r, g, b) if y < 1.36 and z > 0.6 and z < 1.2 and abs(x) < 0.24 then return 0.92, 0.68, 0.64 end return patch(x, y, z, ny, r, g, b) end)
	for s = -1, 1, 2 do
		for _, z in { -0.95, 1.15 } do
			local bend = if z > 0 then 0.13 else -0.03
			leg(M.body, { { s * 0.41, 1.35, z, 0.2 }, { s * 0.42, 0.8, z + bend, 0.14 }, { s * 0.42, 0.66, z + bend, 0.13 }, { s * 0.42, 0.26, z, 0.1 }, { s * 0.42, 0.15, z - 0.02, 0.125 } }, w, 8)
			for q = -1, 1, 2 do leg(M.body, { { s * 0.42 + q * 0.055, 0.17, z - 0.03, 0.085 }, { s * 0.42 + q * 0.055, 0.01, z - 0.1, 0.09 } }, INK, 6) end
		end
	end
	sculpt(M.head, { { 0, 2.35, -1.25, 0, 2.42, -1.72, 0.34, 0.26, 0.5, 0.5, 0.5 }, { 0, 2.5, -1.85, 0, 2.42, -2.05, 0.28, 0.25, 0.5, 0.5, 0.5 }, { 0, 2.34, -2.2, 0, 2.12, -2.52, 0.2, 0.17, w[1], w[2], w[3] }, { 0, 2.06, -2.56, 0, 2.06, -2.6, 0.18, 0.17, 0.86, 0.66, 0.6 } }, 0.12, 0.12, function(x, y, z, ny, r, g, b)
		if z < -2.5 then return 0.84, 0.62, 0.57 elseif abs(x) < 0.09 and z < -1.9 then return w[1], w[2], w[3] end
		return c[1], c[2], c[3]
	end)
	for s = -1, 1, 2 do
		egg(M.head, s * 0.09, 2.12, -2.76, 0.03, 0.04, 0.02, 5, INK)
		eye(M.head, s * 0.24, 2.5, -2.12, 0.065, s, 0.1, -0.45, { 0.16, 0.09, 0.05 })
		ear(M.head, s * 0.24, 2.58, -1.84, s * 0.97, 0, 0.15, 0, 0.2, 0.98, 0.42, 0.13, c, { 0.9, 0.7, 0.64 })
		leg(M.head, { { s * 0.15, 2.7, -1.86, 0.065 }, { s * 0.36, 2.84, -1.9, 0.05 }, { s * 0.42, 3.06, -2, 0.01 } }, { 0.86, 0.8, 0.68 }, 6)
	end
	leg(M.tail, { { 0, 2.42, 1.66, 0.07 }, { 0, 2.1, 1.84, 0.045 }, { 0, 1.3, 1.86, 0.03 } }, c, 5) egg(M.tail, 0, 1.14, 1.86, 0.07, 0.22, 0.07, 7, c)
	return { meshes = M, pivots = { head = { 0, 2.25, -1.2 }, tail = { 0, 2.4, 1.66 } } }
end

-- Летящие птицы: голубь, чайка, попугай, журавль, орёл. Смотрят в -Z, размах как у прежних фигурок MapLife.
local FLY = {
	{ body = { 0.6, 0.63, 0.7 }, wing = { 0.68, 0.7, 0.76 }, tip = { 0.3, 0.32, 0.37 }, head = { 0.36, 0.44, 0.46 }, beak = { 0.35, 0.3, 0.3 }, span = 1.7, long = 0.75, neck = 0, legs = 0 },
	{ body = { 0.95, 0.95, 0.95 }, wing = { 0.66, 0.7, 0.75 }, tip = { 0.1, 0.1, 0.12 }, head = { 0.97, 0.97, 0.96 }, beak = { 0.92, 0.66, 0.16 }, span = 2.05, long = 0.8, neck = 0, legs = 0 },
	{ body = { 0.78, 0.13, 0.1 }, wing = { 0.9, 0.66, 0.12 }, tip = { 0.1, 0.25, 0.66 }, head = { 0.8, 0.12, 0.1 }, beak = { 0.14, 0.12, 0.12 }, span = 1.85, long = 0.85, neck = 0, legs = 0, tail = 1.3 },
	{ body = { 0.82, 0.83, 0.85 }, wing = { 0.78, 0.8, 0.83 }, tip = { 0.12, 0.13, 0.15 }, head = { 0.7, 0.1, 0.1 }, beak = { 0.52, 0.46, 0.34 }, span = 2.6, long = 0.95, neck = 1, legs = 1 },
	{ body = { 0.32, 0.2, 0.12 }, wing = { 0.38, 0.25, 0.15 }, tip = { 0.13, 0.09, 0.07 }, head = { 0.93, 0.9, 0.84 }, beak = { 0.92, 0.68, 0.14 }, span = 5.6, long = 1.6, neck = 0, legs = 0, tail = 0.9 },
}
function make.flyer(kind: number): Shape
	local q: any = FLY[kind]
	local M = groups({ "body", "wingL", "wingR" })
	local L = q.long
	local c, h = q.body, q.head
	local size = L / 0.8
	local nz = -L * 0.95 - q.neck * 0.95
	local blobs: { Blob } = {
		{ 0, 0, -L * 0.3, 0, 0, L * 0.35, 0.3 * size, 0.24 * size, c[1], c[2], c[3] },
		{ 0, 0.02, L * 0.35, 0, 0.05, L * 0.95, 0.2 * size, 0.07 * size, c[1], c[2], c[3] },
		{ 0, 0.05 * size, -L * 0.5, 0, 0.12 * size, nz, (if q.neck > 0 then 0.14 else 0.22) * size, (if q.neck > 0 then 0.1 else 0.17) * size, c[1], c[2], c[3] },
		{ 0, 0.14 * size, nz, 0, 0.14 * size, nz - 0.08 * size, 0.18 * size, 0.15 * size, h[1], h[2], h[3] },
	}
	sculpt(M.body, blobs, 0.1 * size, 0.085 * size, function(x, y, z, ny, r, g, b) local k = 0.94 + speck(x, y, z, 6 / size) * 0.24 return r * k, g * k, b * k end)
	coat(M.body, 4, 130, 0.2 * size, 0.12 * size, 0.1, function() return 0, 0, 1 end, 1.15)
	local hook = if kind == 5 or kind == 3 then 0.09 else 0.02
	leg(M.body, { { 0, 0.15 * size, nz - 0.18 * size, 0.07 * size }, { 0, 0.14 * size, nz - 0.32 * size, 0.045 * size }, { 0, (0.14 - hook) * size, nz - 0.42 * size - q.neck * 0.2, 0.008 } }, q.beak, 6)
	for s = -1, 1, 2 do
		eye(M.body, s * 0.125 * size, 0.19 * size, nz - 0.12 * size, 0.035 * size, s, 0, -0.3, if kind == 5 then { 0.95, 0.75, 0.2 } else { 0.3, 0.16, 0.08 })
		if q.legs > 0 then leg(M.body, { { s * 0.08, -0.12, 0.4, 0.05 }, { s * 0.07, -0.04, 1.2, 0.025 }, { s * 0.07, -0.02, 1.95, 0.02 }, { s * 0.07, -0.02, 2.2, 0.01 } }, { 0.2, 0.18, 0.18 }, 4) end
		local m = if s < 0 then M.wingL else M.wingR
		local bone = {}
		for i = 0, 4 do
			local t = i / 4
			table.insert(bone, { s * (0.12 * size + q.span * 0.78 * t), 0.08 * size + sin(t * pi) * 0.07 * size, -L * 0.28 - sin(t * 2.4) * L * 0.16, 0.085 * size * (1 - t * 0.72) })
		end
		leg(m, bone, q.wing, 6)
		local count = 15
		for i = 0, count do -- маховые: у тела короче, на конце пальцами
			local t = i / count
			local b = bone[min(floor(t * 4) + 1, 4)]
			local e = bone[min(floor(t * 4) + 2, 5)]
			local u = t * 4 - min(floor(t * 4), 3)
			local x, y, z = b[1] + (e[1] - b[1]) * u, b[2] + (e[2] - b[2]) * u, b[3] + (e[3] - b[3]) * u
			local a = max(t - 0.55, 0) * 2.9
			local long = q.span * (0.34 + 0.12 * sin(t * pi)) * (if t > 0.9 then 0.9 else 1)
			local dark = t > 0.62
			feather(m, x, y - 0.005, z, s * sin(a), 0, cos(a), cos(a), 0, -s * sin(a), long, q.span * 0.1, if dark then q.tip else q.wing, if dark then q.tip else { q.wing[1] * 0.8, q.wing[2] * 0.8, q.wing[3] * 0.8 })
			if i % 2 == 0 then feather(m, x, y + 0.03 * size, z, s * sin(a * 0.8), 0, cos(a * 0.8), cos(a * 0.8), 0, -s * sin(a * 0.8), long * 0.52, q.span * 0.15, q.wing, { min(q.wing[1] * 1.15, 1), min(q.wing[2] * 1.15, 1), min(q.wing[3] * 1.15, 1) }) end
		end
	end
	for i = -3, 3 do
		local a = i * 0.13
		feather(M.body, i * 0.03 * size, 0.06 * size - abs(i) * 0.006, L * 0.8, sin(a), 0, cos(a), cos(a), 0, -sin(a), 0.62 * size * (q.tail or 1) - abs(i) * 0.04, 0.16 * size, if kind == 5 then h else q.tip, if kind == 3 then { 0.95, 0.75, 0.15 } else c)
	end
	return { meshes = M, pivots = { wingL = { -0.1 * size, 0.05, 0 }, wingR = { 0.1 * size, 0.05, 0 } } }
end

-- Бабочка: белые крылья с узором, цвет даёт деталь.
function make.butterfly(_: number): Shape
	local M = groups({ "body", "wingL", "wingR" })
	leg(M.body, { { 0, 0, -0.42, 0.05 }, { 0, 0.02, -0.28, 0.08 }, { 0, 0.02, -0.05, 0.09 }, { 0, 0, 0.45, 0.02 } }, { 0.14, 0.1, 0.08 }, 6)
	for s = -1, 1, 2 do
		leg(M.body, { { s * 0.03, 0.03, -0.44, 0.012 }, { s * 0.2, 0.14, -0.72, 0.008 }, { s * 0.22, 0.15, -0.77, 0.02 } }, { 0.1, 0.08, 0.07 }, 3)
		local m = if s < 0 then M.wingL else M.wingR
		for w, shape in { { { 0.15, -0.35 }, { 0.62, -0.72 }, { 1.08, -0.78 }, { 1.16, -0.5 }, { 0.98, -0.12 }, { 0.5, 0.06 } }, { { 0.1, 0.02 }, { 0.55, 0.06 }, { 0.84, 0.3 }, { 0.78, 0.66 }, { 0.5, 0.92 }, { 0.24, 0.6 } } } do
			local root = put(m, s * 0.05, 0.02, -0.1 + w * 0.06, 0, 1, 0, 0.5, 0.44, 0.4)
			local mid, rim = {}, {}
			for i, p in shape do
				mid[i] = put(m, s * p[1] * 0.74, 0.03, p[2] * 0.74, 0, 1, 0, if i % 2 == 0 then 1 else 0.86, if i % 2 == 0 then 1 else 0.86, if i % 2 == 0 then 1 else 0.86)
				rim[i] = put(m, s * p[1], 0.02, p[2], 0, 1, 0, 0.1, 0.07, 0.07)
			end
			for i = 1, #shape - 1 do
				face(m, root, mid[i], mid[i + 1]) face(m, mid[i], rim[i], rim[i + 1]) face(m, mid[i], rim[i + 1], mid[i + 1])
			end
		end
	end
	return { meshes = M, pivots = { wingL = { -0.1, 0, 0 }, wingR = { 0.1, 0, 0 } } }
end

-- Кит (1) и дельфин (2): плывут в -Z, длина кита 8, дельфина 3.4.
function make.whale(kind: number): Shape
	local big = kind == 1
	local k = if big then 1 else 0.36
	local c, w = if big then { 0.2, 0.28, 0.38 } else { 0.36, 0.46, 0.56 }, { 0.82, 0.86, 0.88 }
	local M = groups({ "body", "tail" })
	local function S(t) return t * k end
	local function skin(x, y, z, ny, r, g, b)
		local belly = max(0, min((-ny - 0.05) * 2.2, 1)) * (if z < S(2) then 1 else 0)
		local fold = if big and belly > 0.3 and z < S(0.5) and sin(x / k * 16) > 0.55 then 0.7 else 1 -- складки на горле
		local t = 0.92 + speck(x, y, z, 2 / k) * 0.26
		return (c[1] + (w[1] - c[1]) * belly) * t * fold, (c[2] + (w[2] - c[2]) * belly) * t * fold, (c[3] + (w[3] - c[3]) * belly) * t * fold
	end
	if big then
		sculpt(M.body, { { 0, 0, -2.6, 0, 0, -0.4, 1.15, 1.5, c[1], c[2], c[3] }, { 0, 0, -0.4, 0, 0.1, 2.4, 1.5, 0.75, c[1], c[2], c[3] }, { 0, 0.1, 2.4, 0, 0.15, 3.6, 0.75, 0.4, c[1], c[2], c[3] }, { 0, -0.2, -3.2, 0, -0.25, -3.5, 0.85, 0.6, c[1], c[2], c[3] }, { 0, 1, 1.6, 0, 1.3, 2, 0.35, 0.1, c[1], c[2], c[3] } }, 0.5, 0.42, skin)
	else
		sculpt(M.body, { { 0, 0, -0.9, 0, 0, 0, 0.36, 0.5, c[1], c[2], c[3] }, { 0, 0, 0, 0, 0.04, 1, 0.5, 0.24, c[1], c[2], c[3] }, { 0, 0.04, 1, 0, 0.05, 1.5, 0.24, 0.12, c[1], c[2], c[3] }, { 0, -0.08, -1.15, 0, -0.14, -1.62, 0.17, 0.08, c[1], c[2], c[3] } }, 0.16, 0.15, skin)
	end
	local function fin(m: Mesh, x, y, z, dx, dy, dz, long, wide, up) -- плавник: толстый у тела, острый на конце, загнут назад
		local path = {}
		for i = 0, 4 do
			local t = i / 4
			table.insert(path, { x + dx * long * t, y + dy * long * t, z + dz * long * t + t * t * wide * 0.5, t })
		end
		local before = nil
		for _, p in path do
			local half = wide * 0.5 * (1 - p[4]) ^ 0.7 + 0.01
			local A = put(m, p[1], p[2], p[3] - half, if up then -1 else 0, if up then 0 else 1, 0, c[1] * 0.85, c[2] * 0.85, c[3] * 0.85)
			put(m, p[1], p[2], p[3] + half, if up then -1 else 0, if up then 0 else 1, 0, c[1] * 0.7, c[2] * 0.7, c[3] * 0.7)
			if before then
				face(m, before, before + 1, A) face(m, before + 1, A + 1, A)
				local P, R = put(m, p[1], p[2], p[3] - half, if up then 1 else 0, if up then 0 else -1, 0, c[1], c[2], c[3]), put(m, p[1], p[2], p[3] + half, if up then 1 else 0, if up then 0 else -1, 0, c[1], c[2], c[3])
				face(m, P, R, before)
				face(m, R, before + 1, before)
			end
			before = A
		end
	end
	local tail = if big then 3.7 else 1.5
	if not big then fin(M.body, 0, 0.42, 0.1, 0, 0.8, 0.5, 0.62, 0.6, true) end
	for s = -1, 1, 2 do
		if big then fin(M.body, s * 1.2, -0.6, -1.6, s * 0.86, -0.34, 0.36, 2.3, 1, false) else fin(M.body, s * 0.36, -0.2, -0.7, s * 0.7, -0.5, 0.5, 0.75, 0.36, false) end
		eye(M.body, s * (if big then 1.18 else 0.3), if big then -0.1 else 0.02, if big then -2.7 else -1.12, if big then 0.13 else 0.05, s, 0, -0.3, { 0.16, 0.12, 0.1 })
		fin(M.tail, 0, if big then 0.15 else 0.05, tail + S(0.5), s * 0.9, 0, 0.3, if big then 2 else 0.8, if big then 1.3 else 0.5, false)
	end
	leg(M.tail, if big then { { 0, 0.14, 3.2, 0.52 }, { 0, 0.15, 4.2, 0.24 }, { 0, 0.15, 4.7, 0.08 } } else { { 0, 0.05, 1.3, 0.16 }, { 0, 0.05, 1.8, 0.05 } }, c, 8)
	return { meshes = M, pivots = { tail = { 0, 0, if big then 3 else 1.2 } } }
end

-- Овца. Смотрит в -Z, высота около 2.4.
function make.sheep(kind: number): Shape
	local wool, skin = ({ { 0.9, 0.86, 0.78 }, { 0.32, 0.27, 0.25 } })[kind], ({ { 0.24, 0.2, 0.19 }, { 0.72, 0.64, 0.56 } })[kind]
	local M = groups({ "body", "head" })
	local function curls(x, y, z, ny, r, g, b)
		local k = 0.86 + abs(speck(x, y, z, 4.6)) * 0.5
		return r * k, g * k, b * k
	end
	local blobs: { Blob } = { { 0, 1.5, -0.55, 0, 1.52, 0.6, 0.7, 0.74, wool[1], wool[2], wool[3] }, { 0, 1.75, -0.85, 0, 1.95, -1.1, 0.48, 0.36, wool[1], wool[2], wool[3] }, { 0, 1.55, 1.2, 0, 1.2, 1.38, 0.17, 0.12, wool[1], wool[2], wool[3] } }
	for i = 1, 26 do -- завитки руна по всему телу
		local a, t = i * 2.4, (i - 0.5) / 26 * 2 - 1
		local f = sqrt(1 - t * t)
		local x, y, z = cos(a) * f * 0.66, 1.56 + sin(a) * f * 0.6, t * 1.12 + 0.05
		table.insert(blobs, { x, y, z, x, y, z, 0.25, 0.25, wool[1], wool[2], wool[3] })
	end
	sculpt(M.body, blobs, 0.09, 0.16, curls)
	for s = -1, 1, 2 do
		for _, z in { -0.62, 0.72 } do
			leg(M.body, { { s * 0.36, 1.05, z, 0.19 }, { s * 0.37, 0.62, z + (if z > 0 then 0.06 else 0), 0.11 }, { s * 0.37, 0.2, z, 0.08 }, { s * 0.37, 0.12, z - 0.03, 0.1 } }, skin, 7)
			for q = -1, 1, 2 do leg(M.body, { { s * 0.37 + q * 0.04, 0.14, z - 0.03, 0.06 }, { s * 0.37 + q * 0.04, 0.01, z - 0.08, 0.06 } }, INK, 5) end
		end
	end
	sculpt(M.head, { { 0, 2.06, -1.2, 0, 2.1, -1.4, 0.27, 0.25, skin[1], skin[2], skin[3] }, { 0, 2.02, -1.5, 0, 1.82, -1.86, 0.2, 0.14, skin[1], skin[2], skin[3] }, { 0, 2.28, -1.22, 0, 2.3, -1.34, 0.22, 0.16, wool[1], wool[2], wool[3] }, { 0.1, 2.34, -1.16, -0.1, 2.34, -1.16, 0.18, 0.18, wool[1], wool[2], wool[3] } }, 0.08, 0.1, function(x, y, z, ny, r, g, b) if r == wool[1] then return curls(x, y, z, ny, r, g, b) end return r, g, b end)
	for s = -1, 1, 2 do
		eye(M.head, s * 0.2, 2.12, -1.54, 0.055, s, 0.05, -0.5, { 0.75, 0.56, 0.2 })
		ear(M.head, s * 0.22, 2.16, -1.28, s * 0.95, -0.28, 0.1, 0, 0.25, 0.97, 0.46, 0.11, skin, { 0.78, 0.58, 0.52 })
		egg(M.head, s * 0.05, 1.86, -1.98, 0.018, 0.02, 0.02, 4, INK)
		if kind == 2 then -- закрученные рога
			local horn = {}
			for i = 0, 9 do local a = i * 0.55 table.insert(horn, { s * (0.2 + i * 0.028), 2.3 + sin(a + 0.6) * 0.2 - 0.06, -1.14 - cos(a + 0.6) * 0.2 + 0.12, 0.09 * (1 - i / 11) }) end
			leg(M.head, horn, { 0.62, 0.54, 0.42 }, 6)
		end
	end
	return { meshes = M, pivots = { head = { 0, 1.7, -1 } } }
end

Fauna.kinds = { flyer = 5, butterfly = 1, whale = 2, sheep = 2, duck = 3, cat = 3, dog = 3, bird = 4, squirrel = 1, crab = 3, snail = 3, beetle = 3, ladybird = 1, bat = 1, deer = 2, fish = 3, hen = 3, cow = 3 } :: { [string]: number }
function Fauna.make(name: string, kind: number): Shape
	return make[name]((kind - 1) % Fauna.kinds[name] + 1)
end

return Fauna
