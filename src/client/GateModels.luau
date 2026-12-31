-- Стартовые ворота (klarik9107): у каждой карты свои. Столбы стоят на x = -3.3 и 3.3, перекладина на высоте 4.4, лицом в -Z (туда едет машина).
-- post(k, s): столб слева (s = -1) или справа, bar(k): перекладина, leaf: цвет створок, top(k): украшение наверху. Деталей не больше 14.
local M = Enum.Material
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local WHITE, GOLD, WOOD, IRON, GREEN, RED = rgb(250, 252, 255), rgb(255, 206, 96), rgb(150, 104, 68), rgb(84, 92, 122), rgb(88, 170, 96), rgb(226, 76, 80)
local W, H = 3.3, 4.4

export type Look = { post: (any, number) -> (), bar: (any) -> (), leaf: Color3, top: (any) -> () }
local Models: { [string]: Look } = {}

Models.dock = { leaf = rgb(96, 118, 168), post = function(k, s) k.box(s * W, 2.2, 0, 0.7, 4.4, 0.9, rgb(120, 136, 180)) k.box(s * W, 1, 0, 0.76, 0.5, 0.96, GOLD) end,
	bar = function(k) k.box(0, H, 0, 7.4, 0.7, 0.9, rgb(96, 110, 152)) end, top = function(k) k.up(0, 5, 0, 0.6, 0.8, IRON) k.egg(0, 5.4, 0, 0.7, 0.6, 0.7, rgb(255, 150, 60), nil, M.Neon) end }
Models.moscow = { leaf = rgb(170, 60, 58), post = function(k, s) k.box(s * W, 2.1, 0, 1, 4.2, 1, rgb(196, 78, 66)) k.box(s * W, 4.8, 0, 0.7, 1, 0.7, GREEN, turn(0, pi / 4, 0)) end,
	bar = function(k) k.box(0, H, 0, 6.4, 0.6, 0.8, rgb(236, 224, 204)) end, top = function(k) for i = 0, 1 do k.box(0, 5.3, 0, 0.9, 0.34, 0.24, GOLD, turn(0, 0, i * pi / 2)) end end }
Models.garden = { leaf = rgb(240, 244, 236), post = function(k, s) k.up(s * W, 2.1, 0, 4.2, 0.4, rgb(240, 244, 236)) k.egg(s * W, 4.4, 0, 1.3, 1.2, 1.3, GREEN) end,
	bar = function(k) k.egg(0, H + 0.1, 0, 7, 0.9, 0.9, rgb(110, 186, 104)) end, top = function(k) for i = -1, 1 do k.egg(i * 1.7, 4.95 - math.abs(i) * 0.15, 0, 0.8, 0.8, 0.8, if i == 0 then rgb(255, 150, 186) else rgb(255, 222, 130)) end end }
Models.abyss = { leaf = rgb(70, 130, 150), post = function(k, s) k.up(s * W, 2.1, 0, 4.2, 0.8, rgb(56, 100, 126)) k.egg(s * W, 4.5, 0, 0.9, 0.9, 0.9, rgb(130, 255, 230), nil, M.Neon) end,
	bar = function(k) k.tube(0, H, 0, 6.4, 0.6, 0.6, rgb(200, 146, 70)) end, top = function(k) for i = -2, 2 do k.egg(i * 0.42, 5 - math.abs(i) * 0.08, 0, 0.42, 1.2, 0.36, rgb(255, 176, 160), turn(0, 0, -i * 0.3)) end end }
Models.village = { leaf = rgb(190, 142, 88), post = function(k, s) k.box(s * W, 2.2, 0, 0.6, 4.4, 0.6, WOOD) k.egg(s * W, 0.4, 0.5, 1.1, 0.8, 0.9, rgb(240, 206, 110)) end,
	bar = function(k) k.box(0, H, 0, 7.8, 0.5, 0.6, WOOD) end, top = function(k) k.both(function(s) k.box(s * 1.8, 5.1, 0, 3.9, 0.3, 1.1, RED, turn(0, 0, -s * 0.32)) end) end }
Models.kitchen = { leaf = rgb(255, 236, 206), post = function(k, s) k.up(s * W, 2.1, 0, 4.2, 0.5, WHITE) k.up(s * W, 2.1, 0, 1.2, 0.54, RED) k.egg(s * W, 4.4, 0, 0.8, 0.8, 0.8, RED) end,
	bar = function(k) k.box(0, H, 0, 6.2, 0.7, 0.8, rgb(214, 156, 96)) end, top = function(k) k.egg(0, 5.1, 0, 1.6, 1, 1.2, WHITE) k.egg(0, 5.7, 0, 0.6, 0.6, 0.6, RED) end }
Models.attic = { leaf = rgb(150, 110, 160), post = function(k, s) for i = 0, 2 do k.box(s * W, 0.7 + i * 1.4, 0, 1.05, 1.36, 1.05, ({ RED, GOLD, rgb(96, 176, 190) })[(i + (s + 1)) % 3 + 1], turn(0, i * 0.2, 0)) end end,
	bar = function(k) k.box(0, H + 0.1, 0, 7.4, 0.5, 0.8, rgb(206, 160, 110)) end, top = function(k) k.wedge(-0.5, 5, 0, 0.8, 0.9, 1, GREEN, turn(0, -pi / 2, 0)) k.wedge(0.5, 5, 0, 0.8, 0.9, 1, GREEN, turn(0, pi / 2, 0)) end }
Models.mine = { leaf = rgb(120, 88, 66), post = function(k, s) k.box(s * W, 2.2, 0, 0.7, 4.4, 0.7, WOOD, turn(0, 0, s * 0.05)) k.egg(s * W, 0.3, 0.4, 1.3, 0.8, 1, rgb(92, 84, 118)) end,
	bar = function(k) k.box(0, H, 0, 7.8, 0.7, 0.8, WOOD) end, top = function(k) for i = -1, 1 do k.box(i * 0.6, 5.1 - math.abs(i) * 0.2, 0, 0.5, 1.2, 0.5, if i == 0 then rgb(200, 140, 255) else rgb(110, 220, 200), turn(0, i, -i * 0.4)) end end }
Models.aul = { leaf = rgb(164, 84, 62), post = function(k, s) k.box(s * W, 2.1, 0, 1.1, 4.2, 1.1, rgb(196, 172, 136)) k.box(s * W, 4.6, 0, 1.3, 0.4, 1.3, rgb(168, 144, 112)) end,
	bar = function(k) k.box(0, H - 0.1, 0, 5.8, 0.7, 0.9, rgb(182, 158, 124)) end, top = function(k) k.egg(0, 4.95, 0, 0.8, 0.8, 0.8, rgb(214, 110, 60)) k.up(0, 5.4, 0, 0.4, 0.34, rgb(214, 110, 60)) end }
Models.iceport = { leaf = rgb(206, 230, 246), post = function(k, s) k.box(s * W, 2.1, 0, 0.9, 4.2, 0.9, rgb(170, 214, 240)) k.egg(s * W, 4.4, 0, 1.2, 0.7, 1.2, WHITE) end,
	bar = function(k) k.box(0, H, 0, 6.4, 0.6, 0.8, rgb(150, 198, 232)) end, top = function(k) k.egg(0, 4.8, 0, 5, 0.5, 1, WHITE) for i = 0, 2 do k.box(0, 5.6, 0, 1.3, 0.2, 0.2, WHITE, turn(0, 0, i * pi / 3)) end end }
Models.volcano = { leaf = rgb(190, 150, 96), post = function(k, s) k.box(s * W, 2, 0, 1.1, 4, 1, rgb(112, 100, 104)) k.box(s * W, 2.6, -0.52, 0.7, 0.24, 0.1, rgb(255, 150, 70), nil, M.Neon) end,
	bar = function(k) k.box(0, H - 0.1, 0, 7.6, 0.5, 0.9, rgb(130, 116, 116)) end, top = function(k) for i = -1, 1 do k.egg(i * 0.7, 4.9, 0, 1.7, 0.24, 0.7, GREEN, turn(0, 0, i * 0.6)) end end }
Models.airport = { leaf = rgb(226, 234, 244), post = function(k, s) k.up(s * W, 2.1, 0, 4.2, 0.5, WHITE) k.up(s * W, 1.4, 0, 0.8, 0.54, RED) k.egg(s * W, 4.4, 0, 0.6, 0.6, 0.6, rgb(120, 220, 160), nil, M.Neon) end,
	bar = function(k) k.box(0, H, 0, 6.6, 0.7, 0.7, rgb(70, 96, 150)) end, top = function(k) k.egg(0, 5.1, 0, 1.6, 0.6, 0.6, WHITE) k.box(0, 5.1, 0, 0.5, 0.12, 1.9, rgb(120, 190, 255)) end }
Models.lunapark = { leaf = rgb(150, 110, 220), post = function(k, s) k.up(s * W, 2.1, 0, 4.2, 0.6, rgb(255, 160, 214)) k.up(s * W, 1.6, 0, 0.8, 0.64, WHITE) k.egg(s * W, 4.5, 0, 1, 1, 1, rgb(130, 200, 255)) end,
	bar = function(k) k.box(0, H, 0, 6.4, 0.8, 0.7, rgb(110, 80, 190)) end, top = function(k) k.egg(0, 5.2, 0, 1, 1, 1, GOLD) k.up(0, 5.2, 0, 0.1, 1.7, rgb(255, 160, 214)) end }

return Models
