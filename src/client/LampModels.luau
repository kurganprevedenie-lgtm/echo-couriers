-- Фонарики у дорог (klarik9107): у каждой карты свой. Стоят на y = 0, рост до 3 studs. Огонь в группе glow, его цвет меняет LampView.
-- Камера смотрит сверху, поэтому огонь ничем не накрыт. Новой карте нужна своя функция и цвет в Lamps.color.
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local sin, cos = math.sin, math.cos
local GOLD, WHITE, WOOD, IRON = rgb(255, 206, 96), rgb(248, 250, 255), rgb(140, 98, 66), rgb(66, 70, 92)

local Lamps: { [string]: (any) -> () } = {}

function Lamps.dock(k) -- маячок в клетке
	k.up(0, 0.2, 0, 0.4, 1.3, rgb(74, 86, 122))
	k.up(0, 0.75, 0, 0.8, 0.7, rgb(104, 118, 156))
	for i = 0, 2 do k.box(cos(i * pi * 2 / 3) * 0.55, 1.5, sin(i * pi * 2 / 3) * 0.55, 0.12, 1, 0.12, rgb(150, 164, 200)) end
	k.g("glow") k.egg(0, 1.6, 0, 0.95, 1.1, 0.95, WHITE)
end
function Lamps.moscow(k) -- чугунный фонарь с шаром
	k.up(0, 0.2, 0, 0.4, 0.9, IRON)
	k.up(0, 1.3, 0, 2, 0.24, IRON)
	k.up(0, 2.3, 0, 0.16, 0.6, GOLD)
	k.g("glow") k.egg(0, 2.75, 0, 0.9, 0.9, 0.9, WHITE)
end
function Lamps.garden(k) -- колокольчик-подснежник
	for i = -1, 1, 2 do k.egg(i * 0.42, 0.22, 0, 0.9, 0.22, 0.4, rgb(86, 168, 92), turn(0, 0, i * 0.5)) end
	k.up(0, 0.85, 0, 1.5, 0.16, rgb(96, 180, 98))
	for i = 0, 4 do k.egg(cos(i * pi * 0.4) * 0.45, 1.72, sin(i * pi * 0.4) * 0.45, 0.55, 0.3, 0.55, rgb(255, 246, 214)) end
	k.g("glow") k.egg(0, 1.85, 0, 0.7, 0.6, 0.7, WHITE)
end
function Lamps.abyss(k) -- жемчужина в ракушке
	k.up(0, 0.15, 0, 0.3, 1.2, rgb(70, 112, 130))
	k.egg(0, 0.5, 0, 1.7, 0.5, 1.5, rgb(240, 150, 170))
	k.egg(0, 1.05, 0.62, 1.7, 1.3, 0.36, rgb(250, 176, 190), turn(-0.35, 0, 0))
	k.g("glow") k.egg(0, 0.98, -0.08, 0.8, 0.8, 0.8, WHITE)
end
function Lamps.village(k) -- керосиновый фонарь на столбике
	k.box(0, 0.8, 0, 0.3, 1.6, 0.3, WOOD)
	k.box(0, 1.65, 0, 0.8, 0.14, 0.8, rgb(176, 66, 56))
	k.both(function(s) k.box(s * 0.36, 2.05, 0, 0.1, 0.7, 0.1, rgb(176, 66, 56)) end)
	k.g("glow") k.egg(0, 2.08, 0, 0.6, 0.76, 0.6, WHITE)
end
function Lamps.kitchen(k) -- свеча в формочке для кекса
	k.up(0, 0.3, 0, 0.6, 1.2, rgb(226, 92, 96))
	k.up(0, 0.64, 0, 0.12, 1.4, rgb(255, 236, 214))
	k.up(0, 1.15, 0, 1, 0.5, rgb(255, 246, 226))
	k.g("glow") k.egg(0, 1.98, 0, 0.42, 0.72, 0.42, WHITE)
end
function Lamps.attic(k) -- лампочка на катушке
	k.up(0, 0.12, 0, 0.24, 1.2, rgb(196, 146, 96))
	k.up(0, 0.55, 0, 0.66, 0.8, rgb(206, 84, 96))
	k.up(0, 0.98, 0, 0.24, 1.2, rgb(196, 146, 96))
	k.up(0, 1.25, 0, 0.36, 0.44, rgb(170, 176, 196))
	k.g("glow") k.egg(0, 1.85, 0, 0.9, 1, 0.9, WHITE)
end
function Lamps.mine(k) -- кристалл в камнях
	for i = 0, 2 do k.egg(cos(i * 2.1) * 0.5, 0.2, sin(i * 2.1) * 0.5, 0.8, 0.5, 0.7, rgb(84 + i * 10, 78 + i * 8, 108)) end
	k.g("glow")
	k.box(0, 0.95, 0, 0.5, 1.6, 0.5, WHITE, turn(0, 0.6, 0.12))
	k.box(0.42, 0.65, 0.1, 0.32, 1, 0.32, WHITE, turn(0.1, 0.2, -0.45))
	k.box(-0.38, 0.6, -0.15, 0.3, 0.9, 0.3, WHITE, turn(0, 0.9, 0.5))
end
function Lamps.aul(k) -- каменная чаша с огнём
	k.up(0, 0.3, 0, 0.6, 1.2, rgb(164, 142, 116))
	k.up(0, 0.8, 0, 0.5, 0.8, rgb(186, 164, 134))
	k.up(0, 1.18, 0, 0.3, 1.5, rgb(150, 128, 104))
	k.g("glow") k.egg(0, 1.55, 0, 0.8, 1.1, 0.8, WHITE) k.egg(0.25, 1.4, 0.15, 0.5, 0.7, 0.5, WHITE)
end
function Lamps.iceport(k) -- огонёк в снежной горке
	k.egg(0, 0.2, 0, 1.9, 0.8, 1.9, WHITE)
	for i = 0, 3 do k.box(cos(i * pi / 2) * 0.5, 0.85, sin(i * pi / 2) * 0.5, 0.36, 0.7, 0.36, rgb(206, 230, 246), turn(0, i * pi / 2, 0)) end
	k.g("glow") k.egg(0, 1.1, 0, 0.8, 0.95, 0.8, WHITE)
end
function Lamps.volcano(k) -- бамбуковый факел
	k.up(0, 0.9, 0, 1.8, 0.3, rgb(206, 176, 96))
	k.up(0, 0.9, 0, 0.14, 0.4, rgb(150, 120, 62))
	k.up(0, 1.8, 0, 0.4, 0.66, rgb(120, 82, 56))
	k.g("glow") k.egg(0, 2.3, 0, 0.62, 0.95, 0.62, WHITE)
end
function Lamps.airport(k) -- огонёк полосы
	k.up(0, 0.14, 0, 0.28, 1.4, rgb(246, 190, 60))
	k.up(0, 0.45, 0, 0.36, 0.9, IRON)
	k.g("glow") k.egg(0, 0.8, 0, 0.9, 0.7, 0.9, WHITE)
end
function Lamps.lunapark(k) -- леденец-звезда
	k.up(0, 0.15, 0, 0.3, 1, rgb(120, 96, 190))
	for i = 0, 3 do k.up(0, 0.5 + i * 0.42, 0, 0.42, 0.24, if i % 2 == 0 then WHITE else rgb(240, 96, 140)) end
	k.g("glow")
	for i = 0, 2 do k.box(0, 2.35, 0, 1.25, 0.36, 0.36, WHITE, turn(-0.6, 0, 0) * turn(0, 0, i * pi / 3)) end
end

return Lamps
