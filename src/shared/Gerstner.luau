-- Волны Герстнера и отражение Френеля (klarik9107). Без Roblox API, тест tests/gerstner.luau. Рисует src/client/OceanView.client.luau.
-- Вода в такой волне ходит по кругу: гребень острый, впадина пологая. Складываем несколько волн разной длины и направления.
export type Wave = { x: number, z: number, long: number, high: number, steep: number }

local Gerstner = {}
local G = 9.8

local function wave(degrees: number, long: number, high: number, steep: number): Wave
	local a = math.rad(degrees)
	return { x = math.cos(a), z = math.sin(a), long = long, high = high, steep = steep }
end

-- Море: длинная зыбь, поперёк неё ветровая волна и мелкая рябь.
Gerstner.SEA = { wave(70, 34, 0.5, 0.75), wave(18, 21, 0.3, 0.7), wave(118, 12, 0.15, 0.6), wave(-25, 8, 0.07, 0.5) } :: { Wave }
-- Река и пруд: вода почти спокойная.
Gerstner.RIVER = { wave(8, 13, 0.09, 0.7), wave(64, 8, 0.06, 0.6), wave(-40, 6, 0.04, 0.5) } :: { Wave }

-- Куда сместилась точка воды (x, z) в момент t и куда смотрит её поверхность: dx, dy, dz, nx, ny, nz.
function Gerstner.at(waves: { Wave }, x: number, z: number, t: number): (number, number, number, number, number, number)
	local dx, dy, dz, nx, ny, nz = 0, 0, 0, 0, 1, 0
	for _, w in waves do
		local k = 2 * math.pi / w.long
		local f = k * (w.x * x + w.z * z) - math.sqrt(G * k) * t * 0.55 -- чуть медленнее настоящей: карта игрушечная
		local s, c = math.sin(f), math.cos(f)
		local q = w.steep / #waves / (k * w.high) -- делим на число волн, чтобы гребень не завернулся петлёй
		dx += q * w.high * w.x * c
		dz += q * w.high * w.z * c
		dy += w.high * s
		nx -= w.x * k * w.high * c
		nz -= w.z * k * w.high * c
		ny -= q * k * w.high * s
	end
	local m = math.sqrt(nx * nx + ny * ny + nz * nz)
	return dx, dy, dz, nx / m, ny / m, nz / m
end

-- Выше этого вода не поднимется.
function Gerstner.top(waves: { Wave }): number
	local top = 0
	for _, w in waves do
		top += w.high
	end
	return top
end

-- Формула Шлика: смотришь прямо вниз, видно глубину, смотришь вскользь, отражается небо. cos: угол между взглядом и нормалью.
Gerstner.F0 = 0.05 -- у настоящей воды 0.02, но наша камера смотрит сверху, и отражение было бы едва видно
function Gerstner.fresnel(cos: number): number
	return Gerstner.F0 + (1 - Gerstner.F0) * (1 - math.clamp(cos, 0, 1)) ^ 5
end

-- Солнечная дорожка: насколько отражённый взгляд попал в солнце. n: нормаль, v: от воды к камере, s: к солнцу, все длины 1.
function Gerstner.glint(nx: number, ny: number, nz: number, vx: number, vy: number, vz: number, sx: number, sy: number, sz: number): number
	if sy <= 0 then
		return 0
	end
	local hx, hy, hz = vx + sx, vy + sy, vz + sz
	local m = math.max(math.sqrt(hx * hx + hy * hy + hz * hz), 1e-6)
	return math.max((nx * hx + ny * hy + nz * hz) / m, 0) ^ 90
end

-- Цвет воды в точке, 0..1. high: высота воды -1..1, на гребнях светлее и белеет пена.
function Gerstner.shade(deep: { number }, sky: { number }, sun: { number }, f: number, glint: number, high: number, foam: number): (number, number, number)
	local white = math.clamp((high - 0.55) / 0.4, 0, 1) * foam
	local body = 1 + high * 0.16
	local function one(i: number): number
		local c = math.min(deep[i] * body, 1)
		c += (sky[i] - c) * f
		c += (1 - c) * white
		return math.clamp(c + sun[i] * glint * 0.8, 0, 1)
	end
	return one(1), one(2), one(3)
end

return Gerstner
