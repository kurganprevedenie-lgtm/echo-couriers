-- Украшения домов, куда привезли посылку: по одному на карту. Лицо в -Z, стоит на y = 0, высота около 5 studs.
-- Группа sway качается, spin крутится. c: цвет персонажа, который привёз посылку.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi = math.pi
local WHITE, GOLD, WOOD, DARK = rgb(250, 250, 252), rgb(255, 208, 92), rgb(150, 104, 66), rgb(64, 70, 104)

local LOOKS = {}
function LOOKS.dock(k, c) -- антенна с тарелкой и огоньками
	k.up(0, 0.2, 0, 0.4, 1.7, DARK)
	k.up(0, 1.9, 0, 3.2, 0.3, rgb(170, 184, 214))
	k.g("sway")
	k.egg(0, 3.7, -0.2, 2.2, 2.2, 0.6, c, turn(0.35, 0, 0))
	k.egg(0, 3.75, -0.4, 1.6, 1.6, 0.4, WHITE, turn(0.35, 0, 0))
	k.egg(0, 3.95, -0.95, 0.4, 0.4, 0.4, rgb(120, 235, 255), nil, M.Neon)
	k.g("spin")
	k.box(0, 5, 0, 1.5, 0.12, 0.12, c, nil, M.Neon)
end
function LOOKS.moscow(k, c) -- нарядная ёлочка в кадке
	k.up(0, 0.4, 0, 0.8, 1.4, rgb(176, 66, 62))
	for i = 0, 3 do
		k.up(0, 1.2 + i * 0.9, 0, 0.9, 2.3 - i * 0.5, if i % 2 == 0 then rgb(52, 128, 88) else rgb(66, 150, 100))
	end
	for i = 0, 7 do
		local a = i * 2.4
		k.egg(math.cos(a) * (1.15 - i * 0.11), 1.2 + i * 0.42, math.sin(a) * (1.15 - i * 0.11), 0.34, 0.34, 0.34, if i % 2 == 0 then c else GOLD, nil, M.Neon)
	end
	k.g("spin")
	k.box(0, 5, 0, 0.7, 0.7, 0.16, GOLD, turn(0, 0, pi / 4), M.Neon)
end
function LOOKS.garden(k, c) -- арка из цветов на тачке
	k.box(0, 0.7, 0, 2.2, 0.7, 1.2, WOOD)
	k.tube(0, 0.4, -0.7, 0.2, 0.9, 0.9, DARK, turn(0, pi / 2, 0))
	k.g("sway")
	for i = 0, 6 do
		local a = pi * i / 6
		k.egg(math.cos(a) * 1.1, 1.3 + math.sin(a) * 2.6, 0, 0.85, 0.85, 0.7, ({ c, WHITE, rgb(255, 224, 110) })[i % 3 + 1])
	end
	k.egg(0, 1.2, 0, 2, 0.8, 1.1, rgb(94, 176, 84))
end
function LOOKS.abyss(k, c) -- светящийся коралл
	k.egg(0, 0.3, 0, 2.2, 0.8, 1.6, rgb(214, 196, 160))
	k.g("sway")
	for i, a in { -0.5, -0.15, 0.25, 0.6 } do
		local h = 2 + (i * 7 % 3) * 0.7
		k.up(math.sin(a) * h * 0.6, h / 2 + 0.3, 0, h, 0.4, c)
		k.egg(math.sin(a) * h * 0.6, h + 0.5, 0, 0.8, 0.8, 0.8, if i % 2 == 0 then rgb(140, 255, 226) else rgb(255, 190, 210), nil, M.Neon)
	end
end
function LOOKS.village(k, c) -- сноп с лентой и петушком на палочке
	k.g("sway")
	k.up(0, 1.3, 0, 2.6, 1.3, rgb(236, 190, 84))
	k.egg(0, 2.8, 0, 2.1, 1.4, 1.7, rgb(248, 210, 110))
	k.up(0, 1.5, 0, 0.4, 1.5, c)
	k.up(0, 4, 0, 1.6, 0.16, WOOD)
	k.egg(0, 4.9, 0, 1.1, 0.8, 0.3, rgb(230, 80, 62))
	k.egg(0.5, 5.3, 0, 0.5, 0.6, 0.28, rgb(250, 130, 60))
end
function LOOKS.kitchen(k, c) -- кекс со свечой
	k.up(0, 0.9, 0, 1.8, 2.1, c)
	k.egg(0, 2, 0, 2.7, 1.3, 2.7, rgb(255, 238, 220))
	k.egg(0, 2.7, 0, 1.9, 1.1, 1.9, WHITE)
	for i = 0, 5 do
		k.egg(math.cos(i * 1.05) * 1.05, 2.3, math.sin(i * 1.05) * 1.05, 0.26, 0.26, 0.26, ({ rgb(255, 120, 160), rgb(120, 200, 255), GOLD })[i % 3 + 1])
	end
	k.up(0, 3.8, 0, 1.4, 0.3, rgb(255, 160, 180))
	k.g("sway")
	k.egg(0, 4.8, 0, 0.4, 0.8, 0.4, rgb(255, 206, 96), nil, M.Neon)
end
function LOOKS.attic(k, c) -- старая лампа с абажуром и бантом
	k.up(0, 0.2, 0, 0.4, 1.5, rgb(120, 84, 70))
	k.up(0, 1.9, 0, 3.2, 0.25, GOLD)
	k.g("sway")
	k.up(0, 3.9, 0, 1.3, 2.2, c)
	k.up(0, 4.65, 0, 0.3, 1.5, rgb(250, 226, 180))
	k.up(0, 3.25, 0, 0.2, 2.35, rgb(255, 232, 170), M.Neon)
	k.both(function(s) k.egg(s * 0.45, 2.6, -0.2, 0.8, 0.5, 0.3, rgb(235, 100, 120), turn(0, 0, s * 0.4)) end)
end
function LOOKS.mine(k, c) -- друза кристаллов с фонарём
	k.egg(0, 0.35, 0, 2.5, 0.9, 1.8, rgb(92, 88, 122))
	for i, a in { -0.55, -0.2, 0.1, 0.45 } do
		local h = 1.8 + (i * 5 % 4) * 0.55
		k.box(math.sin(a) * h * 0.5, h / 2 + 0.3, 0, 0.55, h, 0.55, if i % 2 == 0 then c else rgb(196, 150, 255), turn(0, 0.6, -a), M.Neon, 0.12)
	end
	k.g("sway")
	k.up(0, 4.3, 0, 0.7, 0.7, rgb(255, 214, 120), M.Neon)
	k.up(0, 4.75, 0, 0.2, 0.9, DARK)
end
function LOOKS.aul(k, c) -- шест с лентами и кувшин
	k.up(0, 2.5, 0, 5, 0.22, WOOD)
	k.egg(1, 0.75, -0.2, 1.1, 1.5, 1.1, rgb(204, 120, 80))
	k.up(1, 1.6, -0.2, 0.4, 0.6, rgb(226, 150, 100))
	k.g("sway")
	for i, tone in { c, WHITE, rgb(110, 190, 235), GOLD } do
		k.box(-0.8, 4.7 - i * 0.62, 0, 1.6, 0.36, 0.08, tone, turn(0, 0, 0.1 * i))
	end
	k.egg(0, 5.1, 0, 0.5, 0.5, 0.5, GOLD, nil, M.Neon)
end
function LOOKS.iceport(k, c) -- снеговик с флажком
	k.egg(0, 0.9, 0, 2.2, 1.9, 2.1, WHITE)
	k.egg(0, 2.5, 0, 1.6, 1.5, 1.5, rgb(240, 247, 255))
	k.box(0, 1.95, 0, 1.5, 0.35, 1.4, c)
	k.egg(0, 2.5, -0.9, 0.24, 0.24, 0.7, rgb(255, 150, 70))
	k.both(function(s) k.egg(s * 0.32, 2.8, -0.68, 0.2, 0.24, 0.16, DARK) end)
	k.up(0, 3.45, 0, 0.7, 1, DARK)
	k.up(1.3, 2.3, 0, 3.6, 0.16, WOOD)
	k.g("sway")
	k.box(1.9, 3.7, 0, 1.2, 0.8, 0.08, c)
end
function LOOKS.volcano(k, c) -- тотем с венком
	for i, tone in { rgb(170, 110, 70), c, rgb(196, 134, 84) } do
		k.up(0, i * 1.3 - 0.6, 0, 1.25, 1.6, tone)
		k.both(function(s) k.egg(s * 0.36, i * 1.3 - 0.4, -0.72, 0.36, 0.42, 0.2, WHITE) end)
		k.box(0, i * 1.3 - 0.95, -0.78, 0.8, 0.16, 0.12, DARK)
	end
	k.g("sway")
	for i = 0, 6 do
		k.egg(math.cos(i * 0.9) * 0.9, 4.1, math.sin(i * 0.9) * 0.9, 0.6, 0.45, 0.6, ({ rgb(255, 130, 160), rgb(255, 224, 110), WHITE })[i % 3 + 1])
	end
	k.egg(0, 4.7, 0, 0.7, 1.1, 0.7, rgb(255, 170, 70), nil, M.Neon)
end
function LOOKS.airport(k, c) -- стопка чемоданов и полосатый ветроуказатель
	k.box(0, 0.6, 0, 2.2, 1.2, 1.1, c)
	k.box(0.1, 1.6, 0, 1.7, 0.9, 1, rgb(110, 150, 210))
	k.box(0, 0.6, -0.57, 0.3, 1.2, 0.05, GOLD)
	k.up(-0.4, 3.5, 0, 3, 0.18, WHITE)
	k.g("sway")
	for i = 0, 3 do
		k.tube(0.1 + i * 0.55, 4.7 - i * 0.05, 0, 0.55, 0.95 - i * 0.14, 0.95 - i * 0.14, if i % 2 == 0 then rgb(255, 130, 70) else WHITE)
	end
end
function LOOKS.lunapark(k, c) -- связка шариков на звёздной тумбе
	k.up(0, 0.5, 0, 1, 1.9, rgb(112, 92, 190))
	k.up(0, 1.05, 0, 0.12, 2.1, GOLD, M.Neon)
	k.up(0, 2.2, 0, 2.4, 0.1, WHITE)
	k.g("sway")
	for i, at in { { 0, 5.1 }, { -0.9, 4.3 }, { 0.9, 4.3 }, { 0, 3.8 } } do
		k.egg(at[1], at[2], (i % 2) * 0.4, 1.3, 1.5, 1.3, ({ c, rgb(255, 146, 196), rgb(110, 224, 196), GOLD })[i])
	end
end

local FestiveModels = { LOOKS = LOOKS }
function FestiveModels.new(id: string, color: Color3): PetModel.Body
	local body = PetModel.make("Festive", function(k)
		LOOKS[id](k, color)
	end, 1)
	body.pivots = { sway = Vector3.new(0, 1.6, 0), spin = Vector3.zero }
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	return body
end
return FestiveModels
