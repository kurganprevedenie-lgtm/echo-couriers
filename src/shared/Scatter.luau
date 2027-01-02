-- Рассеивание света в воздухе (klarik9107): почему днём небо синее, а на закате рыжее. Без Roblox API, тест tests/scatter.luau.
-- Честный расчёт: луч идёт сквозь воздух, молекулы (Рэлей) рассеивают синий, пыль (Ми) светится вокруг солнца. Результат ставит MapLight.luau.
local Scatter = {}

local PLANET, TOP = 6360e3, 6420e3
local AIR, DUST = { 5.8e-6, 13.5e-6, 33.1e-6 }, 21e-6
local HIGH_AIR, HIGH_DUST, SIDE = 7994, 1200, 0.76
local STEPS, SUNSTEPS = 12, 6

-- Карты под открытым небом. Остальные в космосе, под землёй, под водой или в комнате: солнца там нет.
Scatter.open = { moscow = true, garden = true, village = true, aul = true, iceport = true, volcano = true, airport = true } :: { [string]: boolean }

-- Куда светит солнце в такой час: направление на него, длина 1.
function Scatter.sun(hour: number): (number, number, number)
	local a = (hour - 6) / 12 * math.pi
	local x, y, z = math.cos(a), math.sin(a), 0.35
	local m = math.sqrt(x * x + y * y + z * z)
	return x / m, y / m, z / m
end

local function exit(px: number, py: number, dx: number, dy: number): number -- сколько до края воздуха
	local b = px * dx + py * dy
	return -b + math.sqrt(math.max(b * b - (px * px + py * py) + TOP * TOP, 0))
end

local function hidden(px: number, py: number, dx: number, dy: number): boolean -- солнце за горизонтом для этой точки
	local b = px * dx + py * dy
	return b < 0 and px * px + py * py - b * b < PLANET * PLANET
end

-- Цвет неба в направлении взгляда. up: синус угла взгляда над горизонтом, toward: 1 в сторону солнца, -1 от него, sunUp: синус высоты солнца.
function Scatter.sky(up: number, toward: number, sunUp: number): (number, number, number)
	local vx, vy = math.sqrt(math.max(1 - up * up, 0)) * toward, up
	local sx, sy = math.sqrt(math.max(1 - sunUp * sunUp, 0)), sunUp
	local px, py = 0, PLANET + 200
	local step = exit(px, py, vx, vy) / STEPS
	local mu = vx * sx + vy * sy
	local phaseAir = 3 / (16 * math.pi) * (1 + mu * mu)
	local phaseDust = 3 / (8 * math.pi) * (1 - SIDE * SIDE) * (1 + mu * mu) / ((2 + SIDE * SIDE) * (1 + SIDE * SIDE - 2 * SIDE * mu) ^ 1.5)
	local deepAir, deepDust = 0, 0
	local air, dust = { 0, 0, 0 }, { 0, 0, 0 }
	for i = 0, STEPS - 1 do
		local x, y = px + vx * step * (i + 0.5), py + vy * step * (i + 0.5)
		local h = math.sqrt(x * x + y * y) - PLANET
		local a, d = math.exp(-h / HIGH_AIR) * step, math.exp(-h / HIGH_DUST) * step
		deepAir += a
		deepDust += d
		if hidden(x, y, sx, sy) then
			continue
		end
		local long = exit(x, y, sx, sy) / SUNSTEPS
		local sunAir, sunDust = 0, 0
		for j = 0, SUNSTEPS - 1 do
			local q = math.max(math.sqrt((x + sx * long * (j + 0.5)) ^ 2 + (y + sy * long * (j + 0.5)) ^ 2) - PLANET, 0)
			sunAir += math.exp(-q / HIGH_AIR) * long
			sunDust += math.exp(-q / HIGH_DUST) * long
		end
		for c = 1, 3 do
			local left = math.exp(-(AIR[c] * (deepAir + sunAir) + DUST * 1.1 * (deepDust + sunDust)))
			air[c] += left * a
			dust[c] += left * d
		end
	end
	local function out(c: number): number
		return 1 - math.exp(-22 * (air[c] * AIR[c] * phaseAir + dust[c] * DUST * phaseDust))
	end
	return out(1), out(2), out(3)
end

-- Цвет самого солнечного света: чем ниже солнце, тем длиннее путь сквозь воздух и тем он рыжее. Самый яркий цвет равен 1.
function Scatter.light(sunUp: number): (number, number, number)
	local up = math.max(sunUp, 0.02)
	local long = 1 / (up + 0.15 * (93.885 - math.deg(math.acos(up))) ^ -1.253) -- сколько «толщин» воздуха проходит луч
	local r, g, b = math.exp(-AIR[1] * HIGH_AIR * long), math.exp(-AIR[2] * HIGH_AIR * long), math.exp(-AIR[3] * HIGH_AIR * long)
	return 1, g / r, b / r
end

export type Air = { far: { number }, near: { number }, top: { number }, light: { number }, low: number }
-- Всё, что нужно карте в этот час. low: 1, когда солнце у самого горизонта, 0 высоко.
function Scatter.air(hour: number): Air
	local _, up = Scatter.sun(hour)
	up = math.max(up, 0.03) -- ночью держим последние сумерки: небо карты и так тёмное
	return {
		far = { Scatter.sky(0.06, -1, up) }, near = { Scatter.sky(0.06, 1, up) }, top = { Scatter.sky(0.7, -1, up) },
		light = { Scatter.light(up) }, low = math.clamp(1 - up / 0.55, 0, 1),
	}
end

return Scatter
