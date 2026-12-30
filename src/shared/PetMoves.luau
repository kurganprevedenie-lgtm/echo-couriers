-- Движения для появления питомца: как выходит (enter), что делает потом (act), как летают предметы вокруг (pattern).
-- Только числа, без Roblox API: tests/pets.luau проверяет, что у каждого питомца из Pets.luau всё это есть.
local sin, cos, pi, abs, min, max = math.sin, math.cos, math.pi, math.abs, math.min, math.max

local function out(k: number): number -- быстро в начале, мягко в конце
	return 1 - (1 - k) ^ 3
end
local function back(k: number): number -- чуть дальше цели и обратно
	local c = 1.9
	return 1 + (c + 1) * (k - 1) ^ 3 + c * (k - 1) ^ 2
end
local function bounce(k: number): number
	if k < 0.36 then
		return 7.5625 * k * k
	elseif k < 0.73 then
		return 7.5625 * (k - 0.5455) ^ 2 + 0.75
	elseif k < 0.91 then
		return 7.5625 * (k - 0.8182) ^ 2 + 0.9375
	end
	return min(7.5625 * (k - 0.9545) ^ 2 + 0.984, 1)
end
local function fract(x: number): number
	return x - math.floor(x)
end

-- k от 0 до 1. Возвращает сдвиг x, y, z, поворот rx, ry, rz и рост. При k = 1 питомец стоит на месте.
local enter: { [string]: (number) -> (number, number, number, number, number, number, number) } = {}
function enter.drop(k) return 0, (1 - bounce(k)) * 11, 0, 0, (1 - out(k)) * 3, 0, 1 end
function enter.roll(k) return (1 - out(k)) * -10, sin(k * pi) * 0.8, 0, 0, 0, (1 - out(k)) * -10, 1 end
function enter.grow(k) return 0, 0, 0, 0, (1 - out(k)) * 8, 0, max(back(k), 0.02) end
function enter.slide(k) return (1 - back(k)) * 10, 0, 0, 0, 0, (1 - out(k)) * 0.5, 1 end
function enter.spiral(k) local r, a = (1 - k) * 6, (1 - k) * 10 return sin(a) * r, (1 - k) * 6, cos(a) * r - r * (1 - k), 0, a, 0, 0.3 + 0.7 * out(k) end
function enter.rocket(k) local up = if k < 0.55 then out(k / 0.55) * 10 else (1 - bounce((k - 0.55) / 0.45)) * 10 return 0, up - (if k < 0.02 then 2 else 0), 0, 0, k * pi * 4, 0, 1 end
function enter.portal(k) return 0, (1 - out(k)) * 2, (1 - out(k)) * 5, 0, 0, (1 - out(k)) * 7, max(out(k), 0.02) end
function enter.beam(k) return 0, (1 - out(k)) * 9, 0, 0, (1 - k) * 5, 0, 0.6 + 0.4 * k end
function enter.cannon(k) return (1 - k) * -11, sin(k * pi) * 7, 0, (1 - k) * -9, 0, 0, 1 end
function enter.storm(k) return 0, sin(k * pi) * 2.5 + (1 - out(k)) * 3, 0, 0, (1 - out(k)) * 6, 0, max(back(k), 0.02) end
function enter.fly(k) return (1 - out(k)) * 11, (1 - out(k)) * 6 + sin(k * pi * 5) * (1 - k), (1 - k) * 2, 0, 0, sin(k * pi * 3) * 0.3 * (1 - k), 1 end
function enter.hop(k) return (1 - k) * -9, abs(sin(k * pi * 3)) * 2.6, 0, 0, (1 - out(k)) * -1.4, 0, 1 end
function enter.burrow(k) return sin(k * 40) * 0.25 * (1 - k), (1 - back(k)) * -4.5, 0, 0, 0, sin(k * 30) * 0.15 * (1 - k), 1 end
function enter.bubble(k) return sin(k * 7) * 1.6 * (1 - k), (1 - k) * -5 + sin(k * pi) * 3, 0, 0, 0, sin(k * 9) * 0.3 * (1 - k), max(out(k), 0.05) end
function enter.swing(k) local a = cos(k * pi * 2.5) * (1 - k) * 1.3 return sin(a) * 9, (1 - cos(a)) * 9, 0, 0, 0, a, 1 end
function enter.egg(k) return if k < 0.6 then sin(k * 60) * 0.2 else 0, if k < 0.6 then 0 else sin((k - 0.6) / 0.4 * pi) * 2.5, 0, 0, 0, if k < 0.6 then sin(k * 45) * 0.2 else 0, if k < 0.6 then 0.45 else 0.45 + 0.55 * back((k - 0.6) / 0.4) end

-- t: секунды. Возвращает сдвиг, поворот и бег (0 стоит, 1 бежит, 2 очень рад).
local act: { [string]: (number) -> (number, number, number, number, number, number, number) } = {}
function act.wiggle(t) return 0, 0, 0, 0, sin(t * 9) * 0.28, sin(t * 9 + 1) * 0.07, 1.4 end
function act.jump(t) return 0, abs(sin(t * 4.2)) * 1.7, 0, 0, 0, 0, 1.2 end
function act.bounce(t) local s = abs(sin(t * 5.5)) return 0, s * 1.1, 0, 0, sin(t * 2.75) * 0.7, 0, 0.8 end
function act.nod(t) return 0, 0, 0, max(sin(t * 6), 0) * -0.24, 0, 0, 0.6 end
function act.float(t) return sin(t * 1.3) * 0.6, 0.9 + sin(t * 2.1) * 0.5, 0, 0, sin(t * 0.9) * 0.5, sin(t * 1.6) * 0.12, 0.7 end
function act.circle(t) local a = t * 2.6 return sin(a) * 1.9, 0, cos(a) * 1.9 - 0.4, 0, a - pi / 2, 0.12, 1.6 end
function act.shimmy(t) return sin(t * 5) * 0.9, abs(cos(t * 5)) * 0.25, 0, 0, 0, sin(t * 5) * -0.14, 1.5 end
function act.pounce(t) local k = fract(t / 1.6) return 0, if k > 0.45 then sin((k - 0.45) / 0.55 * pi) * 2 else 0, if k > 0.45 then sin((k - 0.45) / 0.55 * pi) * -1.8 else k * 0.8, if k > 0.45 then 0 else k * -0.3, 0, 0, if k > 0.45 then 2 else 0.3 end
function act.stomp(t) local k = fract(t / 0.9) return 0, if k < 0.5 then sin(k * 2 * pi) * 1.2 else 0, 0, 0, sin(t * 1.7) * 0.4, if k > 0.5 then sin(k * 60) * 0.03 else 0, 1.7 end
function act.roar(t) local k = fract(t / 2.6) return if k > 0.4 and k < 0.8 then sin(t * 55) * 0.06 else 0, 0, if k < 0.4 then 0.5 * k else -0.5 * (1 - k), if k > 0.4 and k < 0.8 then 0.28 else -0.12, 0, 0, if k > 0.4 and k < 0.8 then 2 else 0.4 end
function act.peck(t) local k = fract(t / 1.1) return sin(t * 1.4) * 0.8, 0, 0, if k < 0.5 then -abs(sin(k * 4 * pi)) * 0.4 else 0, sin(t * 1.4) * 0.5, 0, 1 end
function act.spin(t) return 0, 0.15 + sin(t * 3) * 0.15, 0, 0, t * 5, 0, 1 end
function act.wave(t) return 0, abs(sin(t * 3)) * 0.3, 0, 0, 0, sin(t * 6) * 0.2, 1.8 end
function act.soar(t) return sin(t * 1.1) * 1.8, 1.8 + sin(t * 2.2) * 0.8, 0, -0.1, sin(t * 1.1) * -0.4, cos(t * 1.1) * -0.3, 2 end
function act.prance(t) return sin(t * 1.5) * 1.3, abs(sin(t * 6)) * 0.8, 0, sin(t * 6) * 0.14, cos(t * 1.5) * 0.7, 0, 1.8 end
function act.coil(t) return sin(t * 1.4) * 1.1, 0.7 + sin(t * 2) * 0.6, cos(t * 1.4) * 0.8, sin(t * 2) * 0.12, sin(t * 0.8) * 0.8, sin(t * 1.4) * 0.16, 1.6 end
function act.breathe(t) local k = fract(t / 2.2) return 0, 0, if k > 0.5 then -0.7 * sin((k - 0.5) * 2 * pi) else 0, if k < 0.5 then 0.2 * sin(k * 2 * pi) else -0.2 * sin((k - 0.5) * 2 * pi), sin(t * 0.8) * 0.4, 0, if k > 0.5 then 2 else 0.6 end

-- i: номер предмета, n: сколько их, t: секунды. Возвращает место вокруг питомца и размер от 0 до 1.
local pattern: { [string]: (number, number, number) -> (number, number, number, number) } = {}
function pattern.fountain(i, n, t) local p, a = fract(t * 0.6 + i / n), i * 2.4 return cos(a) * p * 4.2, 1.5 + 14 * p * (1 - p), sin(a) * p * 4.2, sin(p * pi) end
function pattern.burst(i, n, t)
	local p, a, b = fract(t / 1.7), i * 2.4, (i / n - 0.35) * 2.2
	local r = 1 + out(p) * 5
	return cos(a) * cos(b) * r, 2 + sin(b) * r, sin(a) * cos(b) * r, (1 - p) ^ 0.7
end
function pattern.orbit(i, n, t) local a = i / n * 2 * pi + t * 1.5 return cos(a) * 3.4, 2 + sin(t * 2 + i * 1.7) * 0.8, sin(a) * 3.4, 0.9 end
function pattern.rain(i, n, t) local p = fract(t * 0.32 + i * 0.618) return (fract(i * 0.7549) - 0.5) * 11 + sin(t * 2 + i) * 0.4, 9 * (1 - p), (fract(i * 0.5698) - 0.4) * 6, min(p * 6, (1 - p) * 6, 1) end
function pattern.spiral(i, n, t) local p = fract(t * 0.28 + i / n) local a, r = p * 11, 3.6 * (1 - p) + 0.6 return cos(a) * r, p * 6.5, sin(a) * r, min(p * 5, (1 - p) * 4, 1) end
function pattern.wave(i, n, t) local x = (i / n - 0.5) * 12 return x, 2.6 + sin(x * 0.9 + t * 3.4) * 1.7, 2 + cos(x * 0.5 + t) * 0.6, 0.9 end
function pattern.helix(i, n, t) local side, p = i % 2, fract(i / n + t * 0.12) local a = p * 9 + side * pi + t return cos(a) * 2.9, p * 7, sin(a) * 2.9, min(p * 6, (1 - p) * 6, 1) end
function pattern.column(i, n, t) local p, a = fract(t * 0.45 + i * 0.618), i * 2.4 + t * 0.4 return cos(a) * 2.7, p * 8, sin(a) * 2.7, sin(p * pi) end
-- Легендарные: большие узоры за спиной
function pattern.galaxy(i, n, t) local r = 1.6 + i / n * 6.4 local a = i % 3 * 2 * pi / 3 + r * 0.75 - t * 0.9 return cos(a) * r, 3 + sin(a) * r * 0.55, 2.5 + sin(a) * r * 0.5, 0.5 + 0.5 * sin(t * 4 + i) ^ 2 end
function pattern.phoenix(i, n, t) local side, u = if i % 2 == 0 then 1 else -1, (i // 2) / (n / 2) return side * (1.2 + u * 6.5), 2.4 + sin(u * 2.4) * 3.6 + sin(t * 3.2 - u * 2) * u * 1.5, 2.2 + u, 1 - u * 0.45 end
function pattern.bloom(i, n, t) local r, a = math.sqrt(i / n) * 6.5 * min(t * 0.8, 1), i * 2.39996 + t * 0.25 return cos(a) * r, 3 + sin(a) * r * 0.75, 2.6 - r * 0.1, 0.55 + 0.45 * (i / n) end
function pattern.whirlpool(i, n, t) local p = i / n local a = i * 0.9 + t * (4 - 2.4 * p) local r = 1.4 + p * 4.6 return cos(a) * r, p * 6.5, sin(a) * r + 0.6, 0.5 + p * 0.5 end
function pattern.inferno(i, n, t) local p, a = fract(t * 0.8 + i * 0.618), i * 2.4 local r = 4.2 - p * 1.6 return cos(a) * r, p * 6.5, sin(a) * r + 0.8, 1 - p end
-- Торт: карусель сладостей в три яруса, соседние ярусы крутятся навстречу.
function pattern.carousel(i, n, t) local tier = i % 3 local a = i / n * 2 * pi * 3 + t * (if tier == 1 then -1.3 else 1.3) local r = 6 - tier * 1.3 return cos(a) * r, 0.8 + tier * 2.5 + sin(t * 3 + i) * 0.3, sin(a) * r * 0.7 + 1.5, 0.95 - tier * 0.12 end

-- Полночь: два круга по 12, как цифры на часах. Внешний идёт толчками, как секундная стрелка.
function pattern.midnight(i, n, t)
	local inner = i // 12 % 2
	local beat = math.floor(t * 2) + min(fract(t * 2) * 4, 1)
	local a = i * pi / 6 + (if inner == 1 then t * 0.5 else -beat * pi / 6)
	local r = (if inner == 1 then 3.6 else 6) * min(t * 0.9, 1)
	return cos(a) * r, 3.4 + sin(a) * r * 0.85, 2.8, if inner == 1 then 0.6 else 0.95
end
-- Северное сияние: три ленты волной высоко за спиной, концы лент тоньше.
function pattern.aurora(i, n, t)
	local band, u = i % 3, (i // 3 + 0.5) / (n / 3)
	local x = (u - 0.5) * 15
	return x, 4.4 + band * 1.7 + sin(x * 0.45 + t * 1.6 + band) * 1.4, 3 + cos(x * 0.4 + t + band * 2) * 1.1, min(t * 0.9, 1) * (0.5 + 0.5 * sin(u * pi))
end
-- Извержение: искры бьют вверх из-за спины толчками, раскрываются зонтом и падают.
function pattern.eruption(i, n, t)
	local p, a = fract(t * 0.42 + (i % 6) / 6 + i / n * 0.1), i * 2.39996
	local r = (1.4 + (i % 5) * 1.1) * p
	return cos(a) * r * 1.5, 1 + 26 * p * (1 - p) + (i % 5) * 0.3, 3 + sin(a) * r * 0.6, min(p * 5, (1 - p) * 3, 1)
end
-- Эскадрилья: самолётики летят по большой восьмёрке за спиной, пятёрками, крыло к крылу.
function pattern.squadron(i, n, t)
	local team, place = i % 5, i // 5
	local a = t * 1.3 - place / math.ceil(n / 5) * 2 * pi
	local side = team - 2
	return sin(a) * 6.6 + side * 0.5 * cos(a), 5 + sin(a * 2) * 2.6 + side * 0.55, 3 + cos(a) * 1.4 + abs(side) * 0.3, min(t * 0.8, 1) * 0.9
end
-- Цирк: предметы летают тремя радугами над головой, как мячики жонглёра, соседние навстречу.
function pattern.circus(i, n, t)
	local ring = i % 3
	local p = fract(i * 0.618 + t * 0.32)
	if ring == 1 then
		p = 1 - p
	end
	local wide = 7.4 - ring * 1.7
	return cos(p * pi) * wide, 0.8 + sin(p * pi) * (8 - ring * 1.6), 2.6 - ring * 0.5, min(sin(p * pi) * 3, 1) * 0.95
end

return { enter = enter, act = act, pattern = pattern }
