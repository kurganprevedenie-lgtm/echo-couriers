-- Значки «Чистой езды» (klarik9107): у каждой карты свой. build(k, c): середина в нуле, поперечник около 1.2, лицо в +Z.
-- Группа glow вечером светится. Деталей не больше шести. Новой карте нужны своя строка и цвета в Streak.colors.
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local sin, cos = math.sin, math.cos
local WHITE, GOLD, INK, GREEN = rgb(252, 252, 255), rgb(255, 206, 96), rgb(40, 42, 58), rgb(110, 190, 100)
local FLAT = turn(0, pi / 2, 0) -- цилиндр лицом в +Z

local Models: { [string]: (any, Color3) -> () } = {}

function Models.dock(k, c) -- шестерёнка
	k.g("glow") k.tube(0, 0, 0, 0.3, 0.95, 0.95, c, FLAT)
	k.g("body") for i = 0, 2 do k.box(0, 0, 0, 1.3, 0.3, 0.24, c:Lerp(INK, 0.25), turn(0, 0, i * pi / 3)) end
	k.tube(0, 0, 0, 0.36, 0.4, 0.4, INK, FLAT)
end
function Models.moscow(k, c) -- матрёшка
	k.egg(0, -0.2, 0, 1, 1.05, 0.95, c) k.egg(0, 0.42, 0, 0.72, 0.72, 0.7, c) k.egg(0, 0.42, 0.14, 0.5, 0.5, 0.5, rgb(255, 224, 196))
	k.g("glow") k.egg(0, -0.18, 0.3, 0.5, 0.55, 0.42, GOLD)
end
function Models.garden(k, c) -- цветок
	k.g("glow") for i = 0, 4 do local a = i / 5 * pi * 2 k.egg(cos(a) * 0.38, sin(a) * 0.38, 0, 0.58, 0.58, 0.24, c) end
	k.g("body") k.egg(0, 0, 0.08, 0.46, 0.46, 0.3, GOLD)
end
function Models.abyss(k, c) -- рыбка
	k.g("glow") k.egg(0, 0, 0, 1.1, 0.8, 0.5, c)
	k.g("body") k.egg(-0.65, 0.18, 0, 0.5, 0.3, 0.16, c:Lerp(WHITE, 0.4), turn(0, 0, -0.6)) k.egg(-0.65, -0.18, 0, 0.5, 0.3, 0.16, c:Lerp(WHITE, 0.4), turn(0, 0, 0.6))
	k.egg(0.28, 0.1, 0.2, 0.26, 0.28, 0.14, WHITE) k.egg(0.31, 0.1, 0.27, 0.14, 0.17, 0.08, INK)
end
function Models.village(k, c) -- яблоко
	k.g("glow") k.egg(-0.17, 0, 0, 0.84, 0.98, 0.92, c) k.egg(0.17, 0, 0, 0.84, 0.98, 0.92, c)
	k.g("body") k.box(0, 0.58, 0, 0.12, 0.36, 0.12, rgb(120, 84, 56), turn(0, 0, 0.2)) k.egg(0.26, 0.62, 0, 0.5, 0.16, 0.28, GREEN, turn(0, 0, 0.4))
end
function Models.kitchen(k, c) -- пончик
	k.tube(0, 0, 0, 0.42, 1.2, 1.2, rgb(226, 170, 100), FLAT)
	k.g("glow") k.tube(0, 0, 0.12, 0.36, 1.06, 1.06, c, FLAT)
	k.g("body") k.tube(0, 0, 0.14, 0.36, 0.36, 0.36, rgb(120, 78, 54), FLAT) k.box(-0.32, 0.2, 0.32, 0.2, 0.08, 0.06, WHITE, turn(0, 0, 0.7)) k.box(0.3, -0.22, 0.32, 0.2, 0.08, 0.06, WHITE, turn(0, 0, -0.5))
end
function Models.attic(k, c) -- катушка ниток
	k.up(0, 0.45, 0, 0.18, 1, rgb(226, 186, 130)) k.up(0, -0.45, 0, 0.18, 1, rgb(226, 186, 130))
	k.g("glow") k.up(0, 0, 0, 0.76, 0.82, c)
end
function Models.mine(k, c) -- самоцвет
	k.g("glow") k.box(0, 0, 0, 0.8, 0.8, 0.8, c, turn(0.62, 0, pi / 4)) k.box(0, 0, 0, 0.42, 1.25, 0.42, c:Lerp(WHITE, 0.45), turn(0, pi / 4, 0))
end
function Models.aul(k, c) -- кувшин
	k.g("glow") k.egg(0, -0.14, 0, 0.96, 0.9, 0.96, c)
	k.g("body") k.up(0, 0.36, 0, 0.5, 0.4, c:Lerp(INK, 0.2)) k.up(0, 0.6, 0, 0.12, 0.6, GOLD) k.up(0, -0.1, 0, 0.12, 1.02, GOLD) k.box(0.46, 0.28, 0, 0.14, 0.56, 0.14, GOLD, turn(0, 0, 0.5))
end
function Models.iceport(k, c) -- снежинка
	k.g("glow") for i = 0, 2 do k.box(0, 0, 0, 1.35, 0.2, 0.2, c, turn(0, 0, i * pi / 3)) end
	k.g("body") k.egg(0, 0, 0, 0.5, 0.5, 0.36, WHITE)
end
function Models.volcano(k, c) -- огонёк с глазами
	k.g("glow") k.egg(0, -0.12, 0, 0.96, 0.96, 0.8, c) k.egg(0.05, 0.42, 0, 0.5, 0.8, 0.44, c, turn(0, 0, -0.25)) k.egg(0, -0.22, 0.2, 0.56, 0.56, 0.5, rgb(255, 236, 150))
	k.g("body") k.both(function(s) k.egg(s * 0.15, -0.14, 0.43, 0.12, 0.18, 0.08, INK) end)
end
function Models.airport(k, c) -- самолётик
	k.g("glow") k.egg(0, 0, 0, 1.3, 0.42, 0.42, c)
	k.g("body") k.box(0.05, 0, 0, 0.4, 0.1, 1.3, c:Lerp(INK, 0.18)) k.box(-0.52, 0.2, 0, 0.26, 0.42, 0.1, GOLD) k.egg(0.36, 0.13, 0, 0.36, 0.24, 0.3, rgb(120, 190, 255))
end
function Models.lunapark(k, c) -- планета с кольцом
	k.g("glow") k.egg(0, 0, 0, 0.92, 0.92, 0.92, c)
	k.g("body") k.tube(0, 0, 0, 0.08, 1.5, 1.5, GOLD, turn(0, 0, pi / 2 - 0.35))
end

return Models
