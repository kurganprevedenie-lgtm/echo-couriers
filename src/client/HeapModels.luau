-- Кучки и те, кто в них прячется (klarik9107). bit(k, i): один кусочек с серединой в нуле, mound: цвет горки под ними.
-- guest(k): зверушка лицом в +Z (к камере), стоит на y = 0, рост около 1.8. Новой карте нужны своя строка и строка в Heaps.maps.
local M = Enum.Material
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local WHITE, INK, GOLD, PINK = rgb(250, 252, 255), rgb(30, 32, 46), rgb(255, 206, 96), rgb(255, 150, 170)

export type Look = { mound: Color3, bit: (any, number) -> (), guest: (any) -> () }
local Models: { [string]: Look } = {}

local function pick(i: number, list: { Color3 }): Color3
	return list[i % #list + 1]
end
-- Тело, голова, глаза и нос. Уши, лапы и хвост у каждого свои.
local function beast(k, body: Color3, face: Color3, nose: Color3)
	k.egg(0, 0.55, -0.1, 1.2, 1.1, 1.1, body)
	k.egg(0, 1.25, 0.15, 1.1, 0.95, 0.95, body)
	k.egg(0, 1.1, 0.5, 0.66, 0.5, 0.4, face)
	k.both(function(s) k.egg(s * 0.27, 1.42, 0.55, 0.2, 0.26, 0.14, INK) end)
	k.egg(0, 1.18, 0.72, 0.2, 0.16, 0.12, nose)
end
local function ears(k, x: number, w: number, h: number, color: Color3, lean: number)
	k.both(function(s) k.egg(s * x, 1.62 + h * 0.3, 0.05, w, h, 0.22, color, turn(0, 0, -s * lean)) end)
end

Models.dock = { mound = rgb(96, 108, 140), bit = function(k, i) -- гайки и болты
	if i % 3 == 0 then k.tube(0, 0, 0, 1.1, 0.34, 0.34, rgb(196, 206, 226), nil, M.Metal)
	else k.up(0, 0, 0, 0.36, 0.85, pick(i, { rgb(255, 190, 96), rgb(170, 184, 214), rgb(120, 200, 255) }), M.Metal) end
end, guest = function(k) -- робомышь
	beast(k, rgb(150, 166, 200), rgb(220, 230, 246), rgb(110, 250, 255)) ears(k, 0.5, 0.6, 0.6, rgb(255, 190, 96), 0.3) k.up(0, 2, 0.1, 0.6, 0.1, INK) k.egg(0, 2.35, 0.1, 0.24, 0.24, 0.24, rgb(110, 250, 255), nil, M.Neon)
end }
Models.moscow = { mound = rgb(196, 112, 58), bit = function(k, i) -- кленовые листья
	k.egg(0, 0, 0, 1, 0.14, 0.76, pick(i, { rgb(236, 96, 62), rgb(255, 176, 66), rgb(214, 66, 70), rgb(250, 206, 92) }), turn(0.2, i, 0))
end, guest = function(k) -- ёжик
	beast(k, rgb(112, 84, 74), rgb(246, 214, 176), INK) for i = -2, 2 do k.egg(i * 0.26, 1.7 - math.abs(i) * 0.1, -0.2, 0.22, 0.6, 0.22, rgb(78, 58, 56), turn(-0.4, 0, -i * 0.25)) end k.egg(0.1, 2, -0.1, 0.7, 0.14, 0.5, rgb(255, 176, 66), turn(0, 0.6, 0.15))
end }
Models.garden = { mound = rgb(236, 150, 184), bit = function(k, i) -- лепестки
	k.egg(0, 0, 0, 0.95, 0.16, 0.6, pick(i, { rgb(255, 176, 206), WHITE, rgb(255, 128, 168), rgb(255, 222, 130) }), turn(0.25, i, 0))
end, guest = function(k) -- крот
	beast(k, rgb(92, 82, 104), rgb(150, 134, 156), PINK) k.both(function(s) k.egg(s * 0.62, 0.8, 0.35, 0.5, 0.36, 0.3, PINK) end) k.up(0, 1.75, 0.1, 0.36, 1, rgb(255, 222, 130)) k.up(0, 1.62, 0.1, 0.1, 1.5, rgb(255, 222, 130))
end }
Models.abyss = { mound = rgb(214, 190, 150), bit = function(k, i) -- ракушки и жемчужины
	if i % 4 == 0 then k.egg(0, 0, 0, 0.6, 0.6, 0.6, rgb(226, 246, 255)) else k.egg(0, 0, 0, 0.9, 0.4, 0.76, pick(i, { rgb(255, 170, 150), rgb(255, 214, 170), rgb(170, 226, 230) }), turn(0.2, i, 0)) end
end, guest = function(k) -- осьминожек
	k.egg(0, 1.2, 0, 1.3, 1.3, 1.2, rgb(240, 120, 150)) for i = 0, 5 do local a = i / 6 * pi * 2 k.egg(math.cos(a) * 0.55, 0.3, math.sin(a) * 0.55, 0.42, 0.7, 0.42, rgb(224, 98, 134), turn(math.sin(a) * 0.4, 0, -math.cos(a) * 0.4)) end k.both(function(s) k.egg(s * 0.28, 1.25, 0.55, 0.32, 0.4, 0.2, WHITE) k.egg(s * 0.26, 1.24, 0.66, 0.18, 0.24, 0.1, INK) end)
end }
Models.village = { mound = rgb(226, 184, 92), bit = function(k, i) -- солома
	k.box(0, 0, 0, 1.4, 0.16, 0.2, pick(i, { rgb(250, 214, 116), rgb(236, 190, 90), rgb(255, 230, 150) }), turn(0, i * 1.1, 0.15)) k.box(0, 0.06, 0, 1.2, 0.14, 0.18, rgb(244, 204, 104), turn(0, i * 1.1 + 0.9, -0.1))
end, guest = function(k) -- цыплёнок
	k.egg(0, 0.7, 0, 1.2, 1.2, 1.15, rgb(255, 224, 92)) k.egg(0, 1.45, 0.1, 0.9, 0.85, 0.85, rgb(255, 230, 110)) k.both(function(s) k.egg(s * 0.24, 1.55, 0.47, 0.16, 0.22, 0.12, INK) k.egg(s * 0.62, 0.8, 0, 0.26, 0.66, 0.7, rgb(250, 206, 70), turn(0, 0, s * 0.4)) k.tube(s * 0.2, 0.12, 0.15, 0.14, 0.24, 0.24, rgb(255, 150, 60)) end) k.egg(0, 1.38, 0.58, 0.24, 0.18, 0.32, rgb(255, 150, 60)) k.egg(0, 1.95, 0, 0.16, 0.4, 0.16, rgb(255, 224, 92), turn(0.3, 0, 0))
end }
Models.kitchen = { mound = rgb(214, 150, 96), bit = function(k, i) -- колечки хлопьев и ягоды
	if i % 4 == 0 then k.egg(0, 0, 0, 0.6, 0.56, 0.6, rgb(108, 116, 214)) else k.up(0, 0, 0, 0.32, 0.86, pick(i, { rgb(255, 196, 92), rgb(240, 120, 110), rgb(140, 206, 120) })) end
end, guest = function(k) -- мышка
	beast(k, rgb(178, 172, 186), WHITE, PINK) ears(k, 0.52, 0.72, 0.72, rgb(178, 172, 186), 0.4) k.wedge(0, 0.75, 0.62, 0.5, 0.36, 0.4, GOLD, turn(0, pi, 0))
end }
Models.attic = { mound = rgb(150, 96, 130), bit = function(k, i) -- пуговицы
	k.up(0, 0, 0, 0.22, 0.95, pick(i, { rgb(226, 76, 92), rgb(96, 180, 190), rgb(255, 206, 96), rgb(170, 130, 220) }))
end, guest = function(k) -- котёнок с клубком
	beast(k, rgb(250, 176, 96), WHITE, PINK) k.both(function(s) k.wedge(s * 0.36, 1.82, 0.05, 0.36, 0.42, 0.24, rgb(250, 176, 96)) end) k.egg(0.62, 0.35, 0.5, 0.66, 0.66, 0.66, rgb(96, 180, 190))
end }
Models.mine = { mound = rgb(86, 78, 112), bit = function(k, i) -- самоцветы
	k.box(0, 0, 0, 0.6, 0.6, 0.6, pick(i, { rgb(190, 130, 255), rgb(90, 230, 190), rgb(255, 120, 170), rgb(110, 190, 255) }), turn(0.6, i, 0.7))
end, guest = function(k) -- кротёнок-шахтёр в каске
	beast(k, rgb(104, 92, 116), rgb(190, 164, 170), PINK) k.egg(0, 1.68, 0.1, 1.15, 0.7, 1.1, GOLD) k.egg(0, 1.82, 0.62, 0.3, 0.3, 0.16, rgb(255, 250, 200), nil, M.Neon)
end }
Models.aul = { mound = rgb(214, 128, 60), bit = function(k, i) -- абрикосы и листики
	if i % 5 == 0 then k.egg(0, 0, 0, 0.8, 0.16, 0.5, rgb(110, 176, 92), turn(0.3, i, 0)) else k.egg(0, 0, 0, 0.72, 0.68, 0.72, pick(i, { rgb(255, 176, 76), rgb(255, 150, 70), rgb(255, 200, 110) })) end
end, guest = function(k) -- сурок
	beast(k, rgb(196, 144, 92), rgb(246, 220, 180), INK) ears(k, 0.42, 0.3, 0.3, rgb(160, 112, 72), 0.2) k.both(function(s) k.box(s * 0.07, 0.95, 0.68, 0.13, 0.2, 0.08, WHITE) k.egg(s * 0.35, 0.75, 0.4, 0.24, 0.5, 0.26, rgb(160, 112, 72)) end)
end }
Models.iceport = { mound = rgb(222, 236, 248), bit = function(k, i) -- снежки
	local d = 0.72 + i % 3 * 0.12 k.egg(0, 0, 0, d, d * 0.9, d, pick(i, { WHITE, rgb(226, 240, 255), rgb(240, 248, 255) }))
end, guest = function(k) -- тюленёнок
	k.egg(0, 0.65, -0.1, 1.2, 1.2, 1.4, rgb(236, 242, 250)) k.egg(0, 1.25, 0.25, 1.05, 0.95, 0.95, WHITE) k.both(function(s) k.egg(s * 0.26, 1.38, 0.66, 0.26, 0.3, 0.16, INK) k.egg(s * 0.2, 1.08, 0.72, 0.32, 0.26, 0.22, rgb(222, 230, 242)) k.egg(s * 0.72, 0.45, 0.1, 0.6, 0.2, 0.4, rgb(214, 224, 238), turn(0, 0, -s * 0.5)) end) k.egg(0, 1.2, 0.8, 0.2, 0.15, 0.12, INK)
end }
Models.volcano = { mound = rgb(150, 132, 134), bit = function(k, i) -- пальмовые листики, пепел и угольки
	if i % 4 == 0 then k.box(0, 0, 0, 0.5, 0.5, 0.5, rgb(255, 130, 60), turn(0.5, i, 0.4), M.Neon) else k.egg(0, 0, 0, 1, 0.18, 0.62, pick(i, { rgb(204, 190, 190), rgb(120, 190, 110), rgb(232, 220, 214) }), turn(0.2, i, 0)) end
end, guest = function(k) -- ящерка
	beast(k, rgb(112, 200, 110), rgb(236, 240, 150), INK) for i = 0, 2 do k.wedge(0, 1.85 - i * 0.4, -0.1 - i * 0.28, 0.16, 0.42, 0.4, rgb(255, 140, 70)) end k.egg(0, 0.3, -0.8, 0.4, 0.4, 1, rgb(112, 200, 110), turn(0.3, 0, 0))
end }
Models.airport = { mound = rgb(206, 220, 236), bit = function(k, i) -- перья
	k.egg(0, 0, 0, 1.2, 0.14, 0.42, pick(i, { WHITE, rgb(150, 206, 250), rgb(255, 214, 130), rgb(236, 242, 250) }), turn(0, i, 0.15))
end, guest = function(k) -- воробей в очках лётчика
	k.egg(0, 0.7, 0, 1.15, 1.15, 1.1, rgb(170, 122, 90)) k.egg(0, 0.65, 0.2, 0.9, 0.9, 0.85, rgb(246, 226, 200)) k.egg(0, 1.4, 0.1, 0.95, 0.85, 0.85, rgb(150, 100, 76)) k.box(0, 1.5, 0.1, 1, 0.16, 0.9, INK) k.both(function(s) k.egg(s * 0.24, 1.5, 0.52, 0.4, 0.4, 0.16, GOLD) k.egg(s * 0.24, 1.5, 0.58, 0.26, 0.26, 0.12, INK) k.egg(s * 0.62, 0.75, -0.05, 0.24, 0.7, 0.7, rgb(130, 86, 66), turn(0, 0, s * 0.4)) end) k.egg(0, 1.28, 0.58, 0.2, 0.18, 0.32, GOLD)
end }
Models.lunapark = { mound = rgb(255, 226, 150), bit = function(k, i) -- попкорн
	local c = pick(i, { rgb(255, 248, 224), rgb(255, 230, 160), rgb(255, 196, 220) }) k.egg(-0.14, 0, 0, 0.6, 0.56, 0.56, c) k.egg(0.2, 0.1, 0.1, 0.5, 0.5, 0.5, c)
end, guest = function(k) -- инопланетянин
	k.egg(0, 0.5, 0, 0.8, 1, 0.7, rgb(120, 220, 150)) k.egg(0, 1.4, 0.05, 1.3, 1.05, 1, rgb(140, 236, 166)) k.both(function(s) k.egg(s * 0.28, 1.42, 0.48, 0.4, 0.5, 0.2, INK, turn(0, 0, s * 0.3)) k.egg(s * 0.24, 1.52, 0.58, 0.12, 0.12, 0.08, WHITE) k.box(s * 0.3, 2, 0, 0.08, 0.5, 0.08, rgb(120, 220, 150), turn(0, 0, -s * 0.3)) k.egg(s * 0.38, 2.28, 0, 0.24, 0.24, 0.24, rgb(255, 140, 220), nil, M.Neon) end)
end }

return Models
