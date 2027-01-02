-- Тени и свет с неба (klarik9107): что плывёт и пролетает по земле. Без Roblox API, тест tests/skyshade.luau.
-- Силуэты src/client/ShadeModels.luau, показывает src/client/ShadeView.client.luau. На езду не влияет.
-- В «Деревне» тёмного на дороге нельзя: тень спутают с грязью, а грязь замедляет. Там только солнечный свет.
local Edge = require("./AulEdge") :: any
local Wind = require("./Wind")

export type Shade = {
	drift: string, -- что плывёт всё время: cloud облака, pane свет из окна, ring блики воды, spot пятна света
	guest: string, -- кто пролетает
	tone: { number }, light: { number }, -- цвет гостя и цвет плывущего
	deep: number, pale: number, -- насколько видно гостя и плывущее, 0..1
	speed: number, day: boolean?, -- скорость гостя. day: вечером тени пропадают вместе с солнцем
	hop: boolean?,
}
local DUSK, SUN = { 24, 30, 58 }, { 255, 236, 170 }
local SkyShade = {
	DRIFTS = 4, WIDE = 78, DRIFT_SPEED = 5,
	EVERY = 26, -- секунд между гостями
	REACH = 95, -- с какого края гость прилетает и где пропадает
	maps = {
		dock = { drift = "spot", guest = "shuttle", tone = { 8, 12, 34 }, light = { 120, 180, 255 }, deep = 0.4, pale = 0.1, speed = 26 },
		moscow = { drift = "cloud", guest = "blimp", tone = DUSK, light = DUSK, deep = 0.26, pale = 0.13, speed = 15, day = true },
		garden = { drift = "cloud", guest = "kite", tone = DUSK, light = DUSK, deep = 0.26, pale = 0.13, speed = 16, day = true },
		abyss = { drift = "ring", guest = "whale", tone = { 4, 14, 34 }, light = { 140, 245, 235 }, deep = 0.42, pale = 0.12, speed = 13 },
		village = { drift = "spot", guest = "bunny", tone = SUN, light = SUN, deep = 0.3, pale = 0.12, speed = 17, day = true, hop = true },
		kitchen = { drift = "pane", guest = "fly", tone = { 60, 40, 40 }, light = { 255, 240, 200 }, deep = 0.3, pale = 0.12, speed = 24 },
		attic = { drift = "pane", guest = "moth", tone = { 26, 18, 34 }, light = { 170, 200, 255 }, deep = 0.4, pale = 0.12, speed = 15 },
		mine = { drift = "spot", guest = "bat", tone = { 10, 8, 24 }, light = { 190, 140, 255 }, deep = 0.45, pale = 0.1, speed = 24 },
		aul = { drift = "cloud", guest = "eagle", tone = DUSK, light = DUSK, deep = 0.28, pale = 0.12, speed = 20, day = true },
		iceport = { drift = "cloud", guest = "geese", tone = { 40, 60, 110 }, light = { 60, 84, 130 }, deep = 0.28, pale = 0.13, speed = 19 },
		volcano = { drift = "cloud", guest = "ptero", tone = DUSK, light = DUSK, deep = 0.3, pale = 0.12, speed = 21, day = true },
		airport = { drift = "cloud", guest = "plane", tone = DUSK, light = DUSK, deep = 0.28, pale = 0.12, speed = 34, day = true },
		lunapark = { drift = "spot", guest = "saucer", tone = { 40, 24, 74 }, light = { 255, 170, 230 }, deep = 0.32, pale = 0.12, speed = 22 },
	} :: { [string]: Shade },
}

-- Насколько тени видны при такой темноте: дневные к вечеру тают.
function SkyShade.power(shade: Shade, dark: number): number
	return if shade.day then math.clamp((0.75 - dark) / 0.45, 0, 1) else 1
end

-- Плывущее номер n: место у точки (cx, cz) и насколько проявилось. Поле бесконечное: ушло за край, появилось с другого, края прозрачные.
function SkyShade.drift(id: string, n: number, t: number, cx: number, cz: number): (number, number, number)
	local angle, wide = Wind.maps[id].angle, SkyShade.WIDE
	local x = n * 61.7 + math.cos(angle) * SkyShade.DRIFT_SPEED * t
	local z = n * 97.3 + math.sin(angle) * SkyShade.DRIFT_SPEED * t + n % 2 * 23
	local dx, dz = (x - cx + wide) % (wide * 2) - wide, (z - cz + wide) % (wide * 2) - wide
	local edge = math.max(math.abs(dx), math.abs(dz)) / wide
	return cx + dx, cz + dz, math.clamp((1 - edge) / 0.25, 0, 1)
end

-- Гость пролёта номер k через age секунд: место от точки, мимо которой он летит, куда смотрит, и летит ли ещё.
function SkyShade.guest(shade: Shade, k: number, age: number): (number, number, number, boolean)
	local angle = k * 2.4 + 0.5
	local along = -SkyShade.REACH + age * shade.speed
	local side = math.sin(k * 5.1) * 16 + math.sin(age * 0.8 + k) * 5 -- не ровно над машиной
	local fx, fz = math.cos(angle), math.sin(angle)
	local bend = math.cos(age * 0.8 + k) * 4 / shade.speed
	return fx * along - fz * side, fz * along + fx * side, angle + math.atan(bend), age >= 0 and along < SkyShade.REACH
end

-- Есть ли под тенью земля, 0..1. За краем карты и над пропастью «Аула» тень тает, иначе она повиснет в воздухе.
function SkyShade.land(id: string, half: number, x: number, z: number, r: number): number
	local inside = half - math.max(math.abs(x), math.abs(z)) - r * 0.6
	if id == "aul" then
		local best = -1e9
		for _, a in Edge.areas do
			best = math.max(best, math.min(x - a[1], a[2] - x, z - a[3], a[4] - z))
		end
		for _, lane in Edge.lanes do
			for i = 1, #lane.points - 1 do
				local p, q = lane.points[i], lane.points[i + 1]
				local dx, dz = q[1] - p[1], q[2] - p[2]
				local t = math.clamp(((x - p[1]) * dx + (z - p[2]) * dz) / (dx * dx + dz * dz), 0, 1)
				best = math.max(best, lane.width / 2 - math.sqrt((x - p[1] - dx * t) ^ 2 + (z - p[2] - dz * t) ^ 2))
			end
		end
		inside = math.min(inside, best)
	end
	return math.clamp(inside / 6, 0, 1)
end

-- Прыжок солнечного зайчика: насколько он вытянулся, 0..1.
function SkyShade.hop(age: number): number
	return math.abs(math.sin(age * 4.2))
end

-- Кто сейчас закрыл солнце: по этому списку фонарики думают, что наступил вечер. Заполняет ShadeView.
SkyShade.now = {} :: { { x: number, z: number, r: number, deep: number } }
function SkyShade.over(x: number, z: number): number
	local best = 0
	for _, s in SkyShade.now do
		local gap = math.sqrt((x - s.x) ^ 2 + (z - s.z) ^ 2)
		best = math.max(best, math.clamp((s.r - gap) / 4, 0, 1) * s.deep)
	end
	return best
end

return SkyShade
