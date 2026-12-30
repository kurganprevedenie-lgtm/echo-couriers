-- Что внутри посылок: у каждого персонажа своё, по его фразе. Собрано из простых деталей, размер около 2 studs, середина в нуле.
-- Показывает сцена после доставки (Cutscene.luau). Новому персонажу нужна своя строка: проверяет tests/cargo.py.
local PetModel = require(script.Parent:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi = math.pi
local FACE = turn(0, pi / 2, 0)
local WHITE, INK, GOLD, STEEL = rgb(250, 248, 242), rgb(44, 40, 58), rgb(250, 200, 90), rgb(190, 200, 216)
local WOOD, RED, BLUE, GREEN = rgb(176, 122, 78), rgb(228, 80, 76), rgb(96, 160, 230), rgb(100, 180, 96)

local VIOLETS = rgb(134, 98, 214)

local C: { [string]: (any) -> () } = {}

local function jar(k, color, lid)
	k.up(0, -0.1, 0, 1.6, 1.5, color)
	k.up(0, 0.85, 0, 0.35, 1.6, lid)
	k.box(0, -0.1, -0.74, 0.9, 0.7, 0.1, WHITE)
end
local function lantern(k, color, glow)
	k.up(0, -0.9, 0, 0.3, 1.4, color)
	k.egg(0, 0, 0, 1.2, 1.6, 1.2, glow, nil, M.Neon)
	k.up(0, 0.85, 0, 0.35, 1.3, color)
	for i = 0, 3 do k.box(math.cos(i * pi / 2) * 0.6, 0, math.sin(i * pi / 2) * 0.6, 0.12, 1.6, 0.12, color) end
	k.box(0, 1.2, 0, 0.5, 0.5, 0.12, color)
end
local function letter(k, x, y, a, color)
	k.box(x, y, 0, 1.7, 1.1, 0.12, WHITE, turn(0, 0, a))
	k.box(x, y, -0.08, 0.35, 0.35, 0.08, color, turn(0, 0, a + pi / 4))
end
local function button(k, color)
	k.tube(0, 0, 0, 0.35, 1.9, 1.9, color, FACE)
	k.tube(0, 0, -0.06, 0.35, 1.4, 1.4, color:Lerp(WHITE, 0.25), FACE)
	for i = 0, 3 do k.egg((i % 2 - 0.5) * 0.5, (i // 2 - 0.5) * 0.5, -0.24, 0.24, 0.24, 0.1, INK) end
end
local function spool(k, thread)
	k.up(0, 0.8, 0, 0.25, 1.6, WOOD)
	k.up(0, -0.8, 0, 0.25, 1.6, WOOD)
	k.up(0, 0, 0, 1.4, 1.2, thread)
	for i = -1, 1 do k.up(0, i * 0.4, 0, 0.12, 1.3, thread:Lerp(WHITE, 0.3)) end
end
local function spring(k, color)
	for i = 0, 23 do
		local a = i * pi / 4
		k.egg(math.cos(a) * 0.6, -1.1 + i * 0.095, math.sin(a) * 0.6, 0.45, 0.24, 0.45, color, nil, M.Metal)
	end
end

-- «Док 7»
function C.bip3(k) for i = -1, 1 do k.egg(i * 0.75, 0.25, 0, 0.8, 0.95, 0.8, rgb(255, 236, 150), nil, M.Neon) k.up(i * 0.75, -0.45, 0, 0.5, 0.42, STEEL, M.Metal) end end
function C.gaika(k) k.egg(0, -0.2, 0, 2.2, 1.6, 2.2, RED) k.up(0, 0.5, 0, 0.2, 1.9, rgb(240, 150, 70)) k.both(function(s) k.egg(s * 1.2, 0.1, 0, 0.5, 0.3, 0.5, INK) end) k.egg(0.2, 1.1, 0, 0.6, 0.5, 0.5, WHITE, nil, nil, 0.4) end
function C.kvant(k) k.box(0, -0.3, 0, 1.8, 1.4, 1.6, rgb(200, 148, 96)) k.both(function(s) k.egg(s * 0.4, 0.75, 0, 0.45, 0.7, 0.3, rgb(120, 110, 140), turn(0, 0, s * -0.2)) end) k.egg(0, 0.45, 0, 1.3, 0.8, 1.1, rgb(120, 110, 140)) k.eyes(0.28, 0.5, -0.5, 0.3) end
function C.polkilo(k) k.up(0, 0.75, 0, 0.6, 1.8, STEEL, M.Metal) k.up(0, -0.3, 0, 1.7, 0.85, STEEL, M.Metal) for i = 0, 3 do k.up(0, -0.9 + i * 0.35, 0, 0.12, 1, rgb(150, 160, 180), M.Metal) end end
function C.shpulya(k) spool(k, rgb(255, 140, 60)) k.egg(1, -0.7, 0, 0.9, 0.2, 0.2, rgb(255, 140, 60)) end
function C.foton(k) k.box(0, 0, 0, 2.1, 1.5, 0.25, rgb(236, 232, 220)) k.box(0, 0.5, -0.14, 1.7, 0.28, 0.06, INK) k.box(-0.5, -0.2, -0.14, 0.7, 0.7, 0.06, rgb(150, 150, 160)) for i = 0, 2 do k.box(0.45, 0.05 - i * 0.25, -0.14, 0.8, 0.09, 0.06, rgb(120, 120, 130)) end end
function C.rezistor(k) k.up(0, -0.8, 0, 0.7, 1.2, rgb(206, 116, 76)) k.egg(0, 0.2, 0, 1.1, 1.8, 1.1, GREEN) k.egg(0.65, 0.35, 0, 0.45, 0.8, 0.45, GREEN) PetModel.flower(k, 0, 1.15, -0.1, 0.6, rgb(255, 130, 175)) end
function C.nol(k) k.box(0, 0, 0, 1.6, 2, 0.4, BLUE) k.box(0.06, 0, 0, 1.55, 1.85, 0.3, WHITE) k.tube(0, 0.2, -0.22, 0.08, 0.9, 0.9, GOLD, FACE) k.box(0, 0.2, -0.28, 0.14, 0.5, 0.06, INK) end
-- «Москва»
function C.lusya(k) for i, p in { { -0.55, -0.4 }, { 0.55, -0.4 }, { 0, 0.4 } } do k.egg(p[1], p[2], 0, 1.1, 1.05, 1.1, rgb(255, 160, 50)) k.egg(p[1] + 0.2, p[2] + 0.55, 0, 0.4, 0.12, 0.25, GREEN, turn(0, i, 0.4)) end end
function C.metelkin(k) k.up(0, 0.5, 0, 1.8, 0.2, WOOD) k.egg(0, -0.75, 0, 1.3, 1.2, 0.7, rgb(230, 190, 100)) k.box(0, -0.25, 0, 0.8, 0.16, 0.6, RED) end
function C.anya(k) for i, c in { BLUE, RED, GREEN } do k.box(i % 2 * 0.2 - 0.1, -0.9 + i * 0.5, 0, 1.9, 0.45, 1.3, c) k.box(i % 2 * 0.2 - 0.02, -0.9 + i * 0.5, -0.02, 1.9, 0.3, 1.32, WHITE) end end
function C.eduard(k) k.up(0, 0, 0, 1.6, 1.1, WHITE) k.up(0, -0.05, 0, 0.7, 1.16, rgb(150, 100, 66)) k.up(0, 0.9, 0, 0.25, 1.25, INK) k.egg(0.15, 1.35, 0, 0.5, 0.4, 0.4, WHITE, nil, nil, 0.4) end
function C.plie(k) for i = 0, 2 do k.up(0, -0.3 + i * 0.2, 0, 0.14, 2.3 - i * 0.45, rgb(255, 170 + i * 25, 205 + i * 15)) end k.egg(0, 0.65, 0, 0.9, 1, 0.8, rgb(255, 150, 190)) end
function C.gena(k) for i = 0, 11 do local a = i * pi / 6 k.egg(math.cos(a) * 0.9, math.sin(a) * 0.9, 0, 0.5, 0.5, 0.35, INK) end k.box(0, 0, 0, 1.6, 0.25, 0.2, STEEL) k.tube(0, 0, -0.08, 0.3, 0.6, 0.6, GOLD, FACE) end
function C.tonya(k) lantern(k, rgb(60, 110, 190), rgb(255, 230, 150)) end
function C.sputnik(k) k.egg(0, 0, 0, 1.3, 1.3, 1.3, STEEL, nil, M.Metal) for i = 0, 3 do local s, z = i % 2 * 2 - 1, i // 2 * 2 - 1 k.box(s * 0.75, 0.55, z * 0.5, 0.08, 1.5, 0.08, WHITE, turn(z * 0.5, 0, s * -0.8)) end k.egg(0, 0.1, -0.62, 0.3, 0.3, 0.2, RED, nil, M.Neon) end
-- «Садовый квартал»
function C.leikin(k) k.up(0, -0.1, 0, 1.3, 1.4, rgb(70, 175, 165)) k.egg(1.1, 0.2, 0, 1.2, 0.28, 0.28, rgb(70, 175, 165), turn(0, 0, 0.7)) k.egg(1.55, 0.65, 0, 0.35, 0.5, 0.5, GOLD) k.egg(-0.9, 0.3, 0, 0.3, 1.1, 0.3, rgb(50, 140, 132)) end
function C.tykva(k) k.up(0, -0.3, 0, 0.5, 2.2, rgb(226, 168, 98)) k.up(0, 0, 0, 0.3, 1.8, rgb(240, 140, 50)) for i = 0, 7 do k.egg(math.cos(i * pi / 4) * 0.95, 0, math.sin(i * pi / 4) * 0.95, 0.5, 0.4, 0.5, rgb(240, 196, 130)) end end
function C.zhuzha(k) jar(k, rgb(255, 184, 50), rgb(140, 90, 60)) k.egg(0, -0.1, -0.8, 0.5, 0.4, 0.1, GOLD) end
function C.gnom(k) k.egg(0, -0.1, 0, 1.5, 1.5, 1.5, rgb(235, 60, 110)) k.egg(0, -1.05, 0, 0.3, 0.8, 0.3, WHITE) for i = -1, 1 do k.egg(i * 0.35, 1, 0, 0.45, 1.1, 0.2, GREEN, turn(0, 0, i * -0.4)) end end
function C.ulita(k) letter(k, 0, 0, 0.1, RED) k.both(function(s) k.egg(s * 1.15, 0.2, 0.05, 0.9, 0.35, 0.14, rgb(220, 236, 255), turn(0, 0, s * 0.4)) end) end
function C.senya(k) for i = 0, 6 do k.egg((i % 3 - 1) * 0.6, (i // 3 - 1) * 0.65, i % 2 * 0.2, 0.42, 0.7, 0.24, if i % 2 == 0 then INK else rgb(90, 80, 96), turn(0, 0, i * 0.9)) end end
function C.ezh(k) for i, p in { { -0.5, -0.4 }, { 0.55, -0.35 }, { 0, 0.45 } } do k.egg(p[1], p[2], 0, 1.05, 0.95, 1.05, if i == 2 then GREEN else RED) k.up(p[1], p[2] + 0.6, 0, 0.35, 0.08, WOOD) end end
function C.krot(k) lantern(k, WOOD, rgb(255, 220, 110)) end
-- «Abyss 8»
function C.baty(k) k.tube(0, 0, 0, 0.4, 2.1, 2.1, GOLD, FACE, M.Metal) k.tube(0, 0, -0.04, 0.4, 1.7, 1.7, rgb(170, 236, 250), FACE) k.egg(-0.35, 0.4, -0.25, 0.5, 0.3, 0.1, WHITE, turn(0, 0, 0.6), M.Neon) end
function C.klesh(k) for i = 0, 5 do k.box(0, 0, 0, 2.2, 0.55, 0.5, STEEL, turn(0, 0, i * pi / 6), M.Metal) end k.tube(0, 0, -0.1, 0.5, 1, 1, rgb(228, 160, 74), FACE) k.tube(0, 0, -0.16, 0.5, 0.5, 0.5, INK, FACE) end
function C.lumen(k) k.box(0, 0, 0, 1.5, 1.5, 1.5, rgb(40, 60, 100)) k.egg(0, 0, 0, 1.7, 1.7, 1.7, rgb(255, 240, 160), nil, M.Neon) end
function C.manta(k) k.tube(0, 0, 0, 1.4, 1.1, 1.1, BLUE) k.both(function(s) k.egg(s * 0.75, 0, 0, 0.8, 1.1, 1.1, GOLD) end) k.box(0, 0, -0.56, 0.7, 0.45, 0.06, WHITE) end
function C.okto(k) for i = 0, 11 do local a = i * pi / 6 k.egg(math.cos(a) * 0.8, math.sin(a) * 0.8, i * 0.04, 0.5, 0.5, 0.5, if i % 2 == 0 then rgb(255, 110, 70) else rgb(255, 170, 80)) end k.box(0.8, 0.9, 0.3, 0.4, 0.6, 0.4, INK) end
function C.naut(k) k.egg(0, -0.4, 0, 2.2, 0.8, 1.7, rgb(255, 186, 176)) k.egg(0, 0.65, 0.5, 2.2, 1.6, 0.4, rgb(255, 206, 196), turn(-0.4, 0, 0)) k.egg(0, 0.1, -0.1, 0.9, 0.9, 0.9, WHITE, nil, M.Neon) end
function C.aqua(k) k.up(0, -0.1, 0, 1.5, 1.1, rgb(120, 230, 215)) k.up(0, 0.85, 0, 0.4, 0.6, WHITE) k.box(0, -0.1, -0.56, 0.7, 0.22, 0.08, RED) k.box(0, -0.1, -0.56, 0.22, 0.7, 0.08, RED) end
function C.mayak(k) k.box(0, 0, 0, 1.7, 1.5, 1.5, rgb(40, 70, 120)) k.box(0, 0, 0, 0.3, 1.55, 1.55, rgb(90, 255, 220), nil, M.Neon) k.box(0, 0, 0, 1.75, 0.3, 1.55, rgb(90, 255, 220), nil, M.Neon) end
-- «Деревня»
function C.village_milk(k) k.up(0, -0.25, 0, 1.6, 1.3, STEEL, M.Metal) k.up(0, 0.75, 0, 0.5, 0.8, STEEL, M.Metal) k.egg(0, 1.05, 0, 1, 0.3, 1, WHITE) end
function C.village_post(k) letter(k, -0.2, -0.4, 0.2, RED) letter(k, 0.25, 0.4, -0.15, BLUE) end
function C.village_egg(k) k.box(0, -0.6, 0, 2.2, 0.5, 1.3, rgb(170, 160, 150)) for i = 0, 5 do k.egg((i % 3 - 1) * 0.65, -0.15, (i // 3 - 0.5) * 0.6, 0.55, 0.75, 0.55, if i == 4 then rgb(240, 200, 160) else WHITE) end end
function C.village_bread(k) k.egg(0, 0, 0, 2.3, 1.2, 1.2, rgb(222, 160, 90)) for i = -1, 1 do k.egg(i * 0.55, 0.5, 0, 0.2, 0.25, 0.8, rgb(250, 214, 150), turn(0, 0.5, 0)) end end
function C.village_honey(k) jar(k, rgb(255, 176, 40), GOLD) end
function C.village_tools(k) k.box(0, 0, 0, 0.4, 2, 0.25, STEEL, turn(0, 0, 0.6), M.Metal) k.box(0, 0, 0.1, 0.4, 2, 0.25, rgb(228, 90, 70), turn(0, 0, -0.6)) k.both(function(s) k.tube(s * -0.65, 0.9, 0, 0.25, 0.8, 0.8, STEEL, FACE, M.Metal) end) end
function C.village_jam(k) jar(k, rgb(214, 50, 84), RED) k.egg(0, -0.1, -0.8, 0.4, 0.4, 0.1, RED) end
function C.village_rooster(k) k.egg(0, -0.2, 0.1, 1.3, 1.3, 1.5, rgb(236, 130, 60)) k.egg(0, 0.7, -0.4, 0.8, 0.9, 0.8, rgb(250, 180, 90)) k.egg(0, 1.25, -0.4, 0.2, 0.5, 0.6, RED) k.egg(0, 0.65, -0.9, 0.25, 0.22, 0.4, GOLD) k.eyes(0.24, 0.85, -0.7, 0.24) for i = -1, 1 do k.egg(i * 0.25, 0.5, 1, 0.25, 1.2, 0.4, if i == 0 then BLUE else GREEN, turn(0.5, 0, i * -0.3)) end end
-- «Ночная кухня»
function C.kit_baty(k) for i = 0, 5 do k.box((i % 3 - 1) * 0.7, (i // 3 - 0.5) * 0.8, i % 2 * 0.2, 0.55, 0.5, 0.4, if i % 2 == 0 then rgb(222, 160, 90) else rgb(248, 214, 150), turn(i, i * 0.6, 0)) end end
function C.kit_klesh(k) button(k, BLUE) end
function C.kit_lumen(k) k.egg(0, -0.2, 0, 1.8, 1.3, 1.8, rgb(104, 62, 44)) k.egg(0, 0.45, 0, 0.9, 0.9, 0.9, rgb(104, 62, 44)) k.egg(0.12, 0.95, 0, 0.35, 0.5, 0.35, rgb(120, 74, 52), turn(0, 0, -0.4)) end
function C.kit_manta(k) spool(k, rgb(200, 120, 220)) end
function C.kit_okto(k) k.box(-0.4, -0.4, 0, 1, 1, 1, WHITE) k.box(0.6, -0.4, 0.2, 0.9, 0.9, 0.9, rgb(255, 244, 236), turn(0, 0.4, 0)) k.box(0, 0.5, 0, 0.9, 0.9, 0.9, WHITE, turn(0, 0.8, 0)) end
function C.kit_naut(k) k.egg(0, -0.3, 0, 1.6, 1.6, 1.6, rgb(110, 200, 255)) k.egg(0, 0.6, 0, 0.7, 1.3, 0.7, rgb(150, 216, 255)) k.egg(-0.35, 0, -0.7, 0.3, 0.45, 0.1, WHITE, nil, M.Neon) end
function C.kit_aqua(k) k.egg(0, 0, 0, 0.8, 2.1, 0.8, rgb(255, 250, 232), turn(0, 0, 0.5)) k.egg(-0.4, 0.75, 0, 0.35, 0.45, 0.4, rgb(236, 214, 170), turn(0, 0, 0.5)) end
function C.kit_mayak(k) k.up(0, -0.2, 0, 1.7, 1.1, INK) k.up(0, 0.55, 0, 0.7, 1.14, GOLD) k.up(0, 1.05, 0, 0.3, 0.45, STEEL, M.Metal) k.box(0, -0.3, -0.56, 0.5, 0.16, 0.06, WHITE) k.box(0, -0.3, -0.56, 0.16, 0.5, 0.06, WHITE) end
-- «Чердак после полуночи»
function C.attic_zayac(k) k.up(0, -0.35, 0, 1.4, 0.28, GOLD, M.Metal) for i = 0, 7 do k.both(function(s) k.egg(s * 0.55 + math.cos(i * pi / 4) * 0.36, 0.7 + math.sin(i * pi / 4) * 0.36, 0, 0.28, 0.28, 0.24, GOLD, nil, M.Metal) end) end end
function C.attic_lira(k) local c = rgb(255, 130, 175) k.both(function(s) k.egg(s * 0.65, 0.3, 0, 1.2, 0.8, 0.3, c, turn(0, 0, s * 0.35)) k.box(s * 0.35, -0.7, 0, 0.35, 1.2, 0.12, c, turn(0, 0, s * 0.3)) end) k.egg(0, 0.15, -0.1, 0.45, 0.45, 0.4, rgb(255, 170, 200)) end
function C.attic_kit(k) button(k, rgb(80, 175, 165)) end
function C.attic_tim(k) k.up(0, 0.3, 0.3, 1.5, 0.9, INK) k.egg(0, -0.6, -0.15, 0.95, 0.75, 1.7, INK) k.up(0, 0.95, 0.3, 0.3, 1, GOLD) end
function C.attic_utka(k) spring(k, STEEL) end
function C.attic_knop(k) k.up(0, 0, 0, 2.3, 0.16, STEEL, M.Metal) k.egg(0, 1.1, 0, 0.32, 0.6, 0.16, STEEL, nil, M.Metal) for i = 0, 4 do k.egg(0.2 + i * 0.22, 0.9 - i * 0.35 + math.sin(i * 1.6) * 0.15, 0, 0.35, 0.12, 0.12, RED, turn(0, 0, -0.9)) end end
function C.attic_kubik(k) k.box(0, 0, 0, 1.6, 1.6, 1.6, BLUE, turn(0, 0.5, 0)) k.box(0, 0, 0, 1.2, 1.2, 1.66, GOLD, turn(0, 0.5, 0)) k.eyes(0.3, 0.2, -0.98, 0.34) k.egg(0, -0.3, -0.98, 0.5, 0.24, 0.1, RED) end
function C.attic_uh(k) k.box(0, 0, 0, 0.24, 2, 0.16, INK) k.wedge(0, 1.05, 0, 0.6, 0.5, 0.16, INK) k.tube(0, -0.7, 0, 0.24, 0.7, 0.7, GOLD, FACE, M.Metal) k.box(0, 1.05, 0, 0.55, 0.55, 0.15, INK, turn(0, 0, pi / 4)) end
-- «Ледяной порт»
function C.lastik(k) k.box(0, -0.6, 0, 2.2, 0.8, 1.5, WOOD) for i = -1, 1 do local c = ({ BLUE, rgb(255, 150, 120), STEEL })[i + 2] k.egg(i * 0.62, 0.25, 0, 0.5, 1.3, 0.7, c, turn(0, 0, i * -0.2)) k.egg(i * 0.78, 0.95, 0, 0.7, 0.4, 0.16, c) k.egg(i * 0.55, -0.02, -0.36, 0.16, 0.16, 0.1, INK) end end
function C.shlyop(k) k.egg(0, 0, 0, 1.9, 1.9, 1.9, RED) k.egg(0, 0, 0, 1.94, 0.5, 1.94, WHITE) k.egg(0, 0, 0, 0.5, 1.94, 1.94, GOLD) end
function C.sosulka(k) k.box(0, 0, 0, 2.3, 1.5, 0.12, rgb(246, 226, 180)) k.both(function(s) k.up(s * 1.15, 0, 0, 1.7, 0.35, WOOD) end) for i = 0, 2 do k.egg(-0.5 + i * 0.5, 0.25 - i % 2 * 0.5, -0.08, 0.5, 0.35, 0.08, rgb(120, 200, 236)) end k.box(0.6, -0.3, -0.09, 0.5, 0.12, 0.06, RED, turn(0, 0, pi / 4)) k.box(0.6, -0.3, -0.09, 0.5, 0.12, 0.06, RED, turn(0, 0, -pi / 4)) end
function C.plombir(k) for i, c in { RED, GOLD, BLUE, GREEN } do local x = (i - 2.5) * 0.6 k.egg(x, 0.2, 0, 0.5, 1.5, 0.5, c) k.egg(x, -0.5, -0.25, 0.5, 0.5, 1, c) k.up(x, 0.85, 0, 0.28, 0.54, WHITE) end end
function C.migalych(k) k.egg(0, 0.35, 0, 1.6, 1.7, 1.6, rgb(255, 236, 150), nil, M.Neon) k.up(0, -0.75, 0, 0.8, 0.8, STEEL, M.Metal) k.up(0, -1.2, 0, 0.2, 0.5, INK) end
function C.rogach(k) for i = 0, 4 do k.box(i * 0.06 - 0.1, -0.6 + i * 0.26, i * 0.02, 1.9, 0.2, 1.3, if i % 2 == 0 then WHITE else rgb(255, 226, 180), turn(0, i * 0.12, 0)) end k.box(0.1, 0.75, 0, 1.7, 0.1, 1.2, BLUE, turn(0, 0.5, 0)) k.egg(0.1, 0.83, 0, 0.5, 0.1, 0.5, RED) end
function C.morzhiha(k) k.box(0, -0.3, 0, 0.4, 2, 0.3, rgb(64, 166, 172), turn(0, 0, 0.5)) k.box(-0.7, 0.85, 0, 0.45, 1.1, 0.34, rgb(64, 166, 172), turn(0, 0, 0.5)) k.box(-0.95, 0.7, -0.1, 0.4, 1, 0.3, WHITE, turn(0, 0, 0.5)) end
function C.aisberg(k) k.up(0, -0.95, 0, 0.9, 0.24, rgb(236, 206, 160)) k.egg(0, 0.2, 0, 1.3, 2, 0.8, rgb(110, 66, 50)) k.egg(0, 0.85, 0, 1.1, 0.9, 0.7, WHITE) for i = 0, 3 do k.egg((i % 2 - 0.5) * 0.6, -0.2 + i // 2 * 0.5, -0.36, 0.16, 0.1, 0.1, GOLD) end end
-- «Остров Вулкан»
function C.zharik(k) for i = -1, 1 do k.egg(i * 0.6, -0.1, i % 2 * 0.2, 0.6, 1.7, 0.6, if i == 0 then rgb(255, 150, 50) else RED, turn(0, 0, i * -0.25)) k.egg(i * 0.38, 0.85, i % 2 * 0.2, 0.35, 0.5, 0.35, GREEN) end end
function C.perchik(k) k.tube(0, 0, 0, 0.6, 1.9, 1.9, rgb(62, 178, 172), FACE) k.tube(0, 0, -0.1, 0.6, 1.5, 1.5, WHITE, FACE) k.box(0, 0.25, -0.42, 0.14, 0.6, 0.06, INK) k.box(0.2, 0, -0.42, 0.45, 0.14, 0.06, INK) k.both(function(s) k.egg(s * 0.6, 1.05, 0, 0.7, 0.55, 0.6, GOLD) k.egg(s * 0.6, -1, 0, 0.3, 0.4, 0.3, GOLD) end) end
function C.pemza(k) k.both(function(s) local c = if s < 0 then BLUE else RED k.egg(s * 0.6, 0, 0.3, 0.85, 1.1, 1, c) k.egg(s * 0.6, -0.25, -0.35, 0.8, 0.65, 1.3, c) k.box(s * 0.6, -0.62, -0.05, 0.9, 0.25, 1.9, WHITE) for i = 0, 1 do k.box(s * 0.6, 0.1 - i * 0.05, -0.35 - i * 0.3, 0.5, 0.08, 0.1, WHITE) end end) end
function C.kokos(k) k.egg(0, -0.1, 0, 1.9, 1.9, 1.9, rgb(122, 82, 56), nil, M.Wood) for i = -1, 1 do k.egg(i * 0.3, 0.35 - math.abs(i) * 0.4, -0.86, 0.26, 0.26, 0.16, INK) end k.egg(0.35, 0.95, 0, 0.3, 0.9, 0.5, GREEN, turn(0, 0, -0.5)) end
function C.tihonya(k) k.egg(0, 0, 0, 2.4, 1.7, 0.9, WHITE) k.egg(0, 0, 0, 2.44, 0.35, 0.94, rgb(255, 170, 190)) k.both(function(s) k.egg(s * 1, 0.65, 0, 0.5, 0.4, 0.4, WHITE) k.egg(s * 1, -0.65, 0, 0.5, 0.4, 0.4, WHITE) end) end
function C.magma(k) k.box(0, 0.2, 0, 0.7, 2, 0.35, WHITE, turn(0, 0, -0.4)) k.box(0, 0.1, -0.16, 0.22, 1.4, 0.12, RED, turn(0, 0, -0.4), M.Neon) k.egg(-0.45, -0.9, 0, 0.9, 0.9, 0.6, RED, nil, M.Neon) for i = 0, 3 do k.box(0.35 + i * 0.13, -0.1 + i * 0.33, -0.2, 0.25, 0.06, 0.06, INK, turn(0, 0, -0.4)) end end
function C.kapi(k) k.egg(0, -0.35, 0.1, 1.8, 1.2, 2, GOLD) k.egg(0, 0.6, -0.35, 1.15, 1.1, 1.1, GOLD) k.egg(0, 0.5, -1, 0.6, 0.26, 0.5, rgb(255, 146, 60)) k.eyes(0.28, 0.78, -0.8, 0.26) k.egg(0, 0, 1.05, 0.6, 0.6, 0.5, GOLD, turn(0.6, 0, 0)) end
function C.dinya(k) k.egg(0, 0, 0, 1.7, 2.2, 1.7, WHITE) for i, p in { { -0.4, 0.5 }, { 0.45, 0.1 }, { -0.25, -0.5 }, { 0.3, 0.8 } } do k.egg(p[1], p[2], -0.72 + math.abs(p[2]) * 0.18, 0.45, 0.45, 0.2, if i % 2 == 0 then GREEN else rgb(255, 150, 70)) end end
function C.tumba(k) k.box(0, 0, 0, 1.2, 1.9, 0.7, GOLD) k.egg(0, 0.2, -0.36, 0.7, 0.7, 0.12, rgb(255, 130, 60)) for i = 0, 7 do k.box(math.cos(i * pi / 4) * 0.5, 0.2 + math.sin(i * pi / 4) * 0.5, -0.37, 0.2, 0.08, 0.06, rgb(255, 130, 60), turn(0, 0, i * pi / 4)) end k.up(0, 1.15, 0, 0.45, 0.5, WHITE) k.box(0, -0.6, -0.36, 0.8, 0.2, 0.06, WHITE) end
-- «Птичий аэропорт»
function C.pelikan(k) k.box(0, 0, 0, 2.2, 1.6, 0.9, RED) k.box(0, 0, 0, 0.3, 1.64, 0.94, WHITE) k.box(0, 1, 0, 0.8, 0.3, 0.3, INK) k.both(function(s) k.box(s * 0.7, 0, -0.46, 0.4, 0.5, 0.06, GOLD) end) end
function C.kolibri(k) k.up(0, 0, 0, 1.7, 1.1, rgb(255, 160, 70)) k.up(0, 0.92, 0, 0.2, 1.2, WHITE) k.box(0.3, 1.2, 0, 0.12, 1.3, 0.12, RED, turn(0, 0, -0.3)) k.tube(-0.6, 0.95, -0.2, 0.16, 0.9, 0.9, GOLD, FACE) end
function C.strizh(k) k.both(function(s) k.tube(s * 0.55, 0, 0, 1.7, 0.9, 0.9, INK, FACE) k.tube(s * 0.55, 0, -0.86, 0.1, 0.72, 0.72, rgb(150, 226, 255), FACE, M.Neon) end) k.box(0, 0.1, 0.1, 0.5, 0.4, 0.8, GOLD) end
function C.straus(k) k.egg(0, 0.2, 0, 2, 1.8, 2, BLUE) k.egg(0, 0, -0.6, 1.5, 0.8, 1, rgb(160, 230, 255)) k.box(0, 1.08, 0, 0.3, 0.12, 1.6, WHITE) k.both(function(s) k.egg(s * 0.95, -0.2, 0, 0.3, 0.8, 0.8, GOLD) end) end
function C.pavlin(k) k.box(0, 0, 0, 1.6, 2, 0.12, WHITE) k.box(0, 0.12, -0.08, 1.3, 1.4, 0.06, rgb(170, 220, 250)) k.egg(0, -0.1, -0.14, 0.5, 0.8, 0.1, rgb(48, 110, 196)) k.eyes(0.12, 0.12, -0.2, 0.18) for i = -1, 1 do k.egg(i * 0.42, 0.42, -0.1, 0.26, 0.7, 0.06, GREEN, turn(0, 0, i * -0.6)) end end
function C.aist(k) k.up(0, 0.1, 0, 0.7, 1.7, INK) k.egg(0, 0.6, 0, 2.4, 0.7, 2.3, WHITE) k.egg(0, -0.2, -0.85, 1.5, 0.16, 0.8, INK) k.both(function(s) k.egg(s * 0.35, 0.15, -0.86, 0.6, 0.22, 0.12, GOLD, turn(0, 0, s * 0.35)) end) end
function C.kivi(k) k.both(function(s) for i = 0, 2 do k.tube(s * (0.2 + i * 0.16), 0, 0, 0.08, 0.5, 0.5, STEEL) end k.egg(s * 1.15, 0.2, 0, 1.4, 0.3, 1.1, GOLD, turn(0, 0, s * 0.3)) k.egg(s * 1.5, 0.12, 0.1, 0.8, 0.26, 0.7, rgb(255, 154, 72), turn(0, 0, s * 0.2)) end) k.box(0, 0, 0, 0.4, 0.6, 0.6, WOOD) end
function C.flamingo(k) k.tube(0, 0, 0, 2.2, 1.2, 1.2, rgb(150, 130, 226)) k.tube(0, 0, 0, 2.24, 0.7, 0.7, rgb(196, 180, 250)) k.both(function(s) k.tube(s * 0.6, 0, 0, 0.2, 1.28, 1.28, rgb(255, 150, 180)) end) end
function C.dodo(k) k.box(0, 0, 0, 2.3, 1.2, 0.12, WHITE, turn(0, 0, 0.15)) k.box(0.05, 0.38, -0.02, 2.24, 0.34, 0.14, BLUE, turn(0, 0, 0.15)) k.box(0.6, -0.1, -0.08, 0.08, 0.7, 0.06, STEEL, turn(0, 0, 0.15)) k.egg(-0.4, -0.2, -0.1, 0.8, 0.24, 0.08, RED, turn(0, 0, 0.5)) end
function C.kondor(k) local b = rgb(214, 160, 104) k.egg(0, -0.4, 0, 1.4, 1.4, 1.2, b) k.egg(0, 0.6, 0, 1.3, 1.2, 1.1, b) k.egg(0, 0.4, -0.5, 0.6, 0.45, 0.4, WHITE) k.eyes(0.26, 0.76, -0.5, 0.26) k.both(function(s) k.egg(s * 0.5, 1.12, 0, 0.45, 0.45, 0.3, b) k.egg(s * 0.75, -0.2, -0.2, 0.45, 0.8, 0.45, b, turn(0, 0, s * 0.5)) k.egg(s * 0.45, -1, -0.3, 0.5, 0.45, 0.7, b) end) k.egg(0, 0.02, -0.52, 0.5, 0.26, 0.2, RED) end
-- «Луна-парк на Луне»
function C.lunik(k) k.egg(0, -0.2, 0, 0.9, 2, 0.9, rgb(255, 156, 76)) for i = -1, 1 do k.egg(i * 0.28, 1.05, 0, 0.3, 0.9, 0.3, GREEN, turn(0, 0, i * -0.4)) k.box(i * 0.12, -0.1 + i * 0.35, -0.42, 0.4, 0.06, 0.06, rgb(226, 120, 50)) end end
function C.popkorn(k) k.up(0, -0.1, 0, 1.5, 1.1, STEEL) k.egg(0, 0.72, 0, 1.14, 0.6, 1.14, BLUE) for i = -1, 1 do k.egg(i * 0.22, 1, 0, 0.12, 0.08, 0.12, INK) end k.box(0, -0.1, -0.55, 0.7, 0.6, 0.06, WHITE) end
function C.kassir(k) for i = -1, 1 do k.tube(i * 0.8, 0, 0, 0.2, 0.85, 0.85, VIOLETS, FACE) k.tube(i * 0.8, 0, -0.08, 0.2, 0.6, 0.6, rgb(170, 230, 255), FACE) end k.both(function(s) k.box(s * 0.4, 0.05, 0, 0.22, 0.12, 0.14, VIOLETS) k.box(s * 1.2, 0.1, 0.6, 0.12, 0.12, 1.3, VIOLETS) end) end
function C.vata(k) k.box(0, 0, 0, 0.26, 2.3, 0.26, WOOD, turn(0, 0, 0.35), M.Wood) k.egg(-0.4, 1.05, 0, 0.5, 0.4, 0.5, rgb(255, 176, 214)) for i = 0, 2 do k.box(-0.1 + i * 0.12, 0.2 - i * 0.4, -0.14, 0.32, 0.12, 0.05, rgb(255, 146, 196), turn(0, 0, 0.35)) end end
function C.kometych(k) k.box(0, 0.5, 0, 2.2, 0.6, 0.3, VIOLETS) for i = -4, 4 do k.box(i * 0.25, -0.25, 0, 0.13, 1.1, 0.22, VIOLETS) end for i = 0, 1 do k.box(0.7, 0.5, -0.18, 0.4, 0.12, 0.05, GOLD, turn(0, 0, i * pi / 2), M.Neon) end end
function C.zhongler(k) k.egg(0, 0, 0, 1.8, 1.8, 1.8, RED) for i = 0, 2 do k.egg(math.cos(i * 2.09) * 0.5, math.sin(i * 2.09) * 0.5, -0.66, 0.55, 0.55, 0.3, if i == 0 then GOLD elseif i == 1 then WHITE else BLUE) end end
function C.silach(k) k.tube(0, 0, 0, 1.6, 0.3, 0.3, STEEL) k.both(function(s) k.egg(s * 0.95, 0, 0, 1.15, 1.15, 1.15, INK) k.box(s * 0.95, 0, -0.56, 0.5, 0.26, 0.06, WHITE) end) end
function C.gadalka(k) k.egg(0, 0.25, 0, 1.7, 1.7, 1.7, rgb(150, 226, 255), nil, M.Neon) k.up(0, -0.75, 0, 0.4, 1.2, GOLD) k.egg(0, 0.3, -0.7, 0.5, 0.5, 0.3, WHITE) for i = 0, 2 do k.egg(math.cos(i * 2.09) * 0.17, 0.3 + math.sin(i * 2.09) * 0.17, -0.83, 0.14, 0.14, 0.08, INK) end end
function C.tuzik(k) k.tube(0, 0, 0, 1.5, 0.42, 0.42, WHITE, turn(0, 0, 0.3)) k.both(function(s) for _, v in { -0.24, 0.24 } do k.egg(s * 0.8 + v * -0.3, s * 0.24 + v, 0, 0.6, 0.6, 0.55, WHITE) end end) end
function C.mim(k) k.both(function(x) k.both(function(y) k.both(function(z) k.box(x * 0.8, y * 0.9, z * 0.8, 0.45, 0.07, 0.07, rgb(190, 236, 255), nil, M.Neon) k.box(x * 1, y * 0.7, z * 0.8, 0.07, 0.45, 0.07, rgb(190, 236, 255), nil, M.Neon) end) end) end) k.egg(0, 0, 0, 0.3, 0.3, 0.3, rgb(255, 250, 230), nil, M.Neon) end
function C.fotograf(k) k.tube(0, 0, 0, 1, 1.5, 1.5, INK, FACE) k.tube(0, 0, -0.1, 1, 0.6, 0.6, rgb(255, 156, 76), FACE) for i = 0, 2 do k.box(1 + i * 0.45, -0.5 - i * 0.08, 0, 0.44, 0.8, 0.08, INK, turn(0, 0, -0.18)) k.box(1 + i * 0.45, -0.5 - i * 0.08, -0.06, 0.28, 0.5, 0.04, ({ RED, GOLD, BLUE })[i + 1], turn(0, 0, -0.18)) end end
function C.direktor(k) for i = 0, 2 do k.up(0, -0.75 + i * 0.6, 0, 0.6, 2.2 - i * 0.6, if i % 2 == 0 then rgb(255, 170, 200) else WHITE) end for i = 0, 5 do k.egg(math.cos(i * 1.047) * 0.9, -0.42, math.sin(i * 1.047) * 0.9, 0.3, 0.26, 0.3, RED) end for i = -1, 1 do k.box(i * 0.28, 1.05, 0, 0.1, 0.5, 0.1, BLUE) k.egg(i * 0.28, 1.4, 0, 0.16, 0.28, 0.16, rgb(255, 220, 110), nil, M.Neon) end end
-- «Шахта самоцветов»
function C.mine_ametist(k) k.box(0, 0.35, 0, 0.4, 1.7, 0.4, WOOD, turn(0, 0, 0.5)) k.box(0.5, -0.65, 0, 1.3, 0.35, 0.7, WOOD, turn(0, 0, 0.5)) for i = -2, 2 do k.box(0.62 + i * 0.24, -0.98 + i * 0.13, 0, 0.16, 0.5, 0.6, rgb(190, 140, 250), turn(0, 0, 0.5)) end end
function C.mine_izumrud(k) k.box(0, 0.45, 0, 0.5, 1.3, 0.5, WOOD) k.box(0, -0.35, 0, 0.42, 0.7, 0.42, STEEL, nil, M.Metal) k.box(0, -0.85, 0, 0.36, 0.36, 0.36, GREEN, turn(0, 0, pi / 4)) end
function C.mine_rubin(k) k.egg(0, -0.25, 0, 1.6, 1.5, 1.4, RED) k.up(0, 0.55, 0, 0.3, 0.8, GOLD) k.egg(0, 0.85, 0, 1, 0.6, 0.9, RED) for i = 0, 4 do k.egg(math.cos(i * 1.26) * 0.9, 0.9 + i % 2 * 0.35, math.sin(i * 1.26) * 0.5, 0.2, 0.2, 0.2, GOLD, nil, M.Neon) end end
function C.mine_pirit(k) k.box(0, -0.3, 0, 0.28, 1.4, 0.24, GOLD, nil, M.Metal) for i = 0, 7 do k.egg(math.cos(i * pi / 4) * 0.42, 0.75 + math.sin(i * pi / 4) * 0.42, 0, 0.3, 0.3, 0.24, GOLD, nil, M.Metal) end k.box(0.3, -0.85, 0, 0.45, 0.2, 0.2, GOLD, nil, M.Metal) k.box(0.25, -0.5, 0, 0.35, 0.2, 0.2, GOLD, nil, M.Metal) end
function C.mine_opal(k) k.egg(0, 0, 0, 2.1, 1.4, 0.9, rgb(255, 170, 200)) for _, x in { -0.85, 0.85 } do for _, y in { -0.5, 0.5 } do k.egg(x, y, 0, 0.32, 0.32, 0.32, GOLD) end end end
function C.mine_sapfir(k) k.tube(0, 0, 0, 0.24, 2, 2, STEEL, FACE, M.Metal) k.tube(0, 0, -0.08, 0.2, 1.7, 1.7, rgb(120, 200, 255), FACE) k.box(-0.3, 0.3, -0.2, 0.18, 0.9, 0.05, WHITE, turn(0, 0, -0.7), M.Neon) end
function C.mine_yantar(k) k.box(0, 0, 0.06, 1.5, 1.7, 0.1, rgb(255, 232, 190)) k.both(function(s) k.box(s * 0.85, 0, 0, 0.25, 2.1, 0.3, GOLD) k.box(0, s * 0.95, 0, 1.9, 0.25, 0.3, GOLD) end) k.egg(0, 0, -0.05, 0.7, 0.95, 0.3, rgb(240, 140, 50)) end
function C.mine_malahit(k) for i = 0, 11 do k.egg(math.cos(i * pi / 6) * 0.8, math.sin(i * pi / 6) * 0.8, 0, 0.5, 0.5, 0.4, if i % 2 == 0 then rgb(50, 160, 130) else rgb(120, 220, 180)) end end
-- «Аул над облаками»
function C.aul_leila(k) k.box(0, 0, 0, 1.7, 1.8, 1.4, rgb(34, 168, 170)) k.box(0, 0.75, 0, 1.8, 0.35, 1.5, rgb(28, 130, 140)) k.box(0, 0, -0.72, 1.72, 0.25, 0.08, RED) k.tube(0, -0.1, -0.74, 0.1, 0.8, 0.8, GOLD, FACE) end
function C.aul_timur(k) k.box(0, 0, 0, 1.6, 1.1, 0.3, rgb(60, 60, 70), turn(0, 0, 0.3)) k.box(0, 0, -0.1, 1.2, 0.75, 0.2, RED, turn(0, 0, 0.3)) k.egg(0, 0, -0.2, 0.4, 0.4, 0.14, WHITE) end
function C.aul_amina(k) k.egg(0, -0.3, 0, 1.7, 1.6, 1.4, rgb(250, 240, 220)) k.up(0, 0.6, 0, 0.3, 0.8, WOOD) k.egg(0, 0.95, 0, 1.1, 0.6, 0.9, rgb(250, 240, 220)) k.box(0, -0.3, -0.7, 0.7, 0.7, 0.08, GOLD, turn(0, 0, pi / 4)) end
function C.aul_murad(k) k.box(0, -0.75, 0, 0.36, 0.9, 0.36, WOOD) k.box(0, -0.15, 0, 0.16, 0.5, 0.16, STEEL, nil, M.Metal) k.both(function(s) k.wedge(s * 0.36, 0.6, 0, 0.14, 1.2, 0.72, STEEL, turn(0, -s * pi / 2, 0), M.Metal) end) end
function C.aul_zara(k) k.both(function(s) k.tube(s * 0.6, 0, 0, 0.2, 1.1, 1.1, GOLD, FACE, M.Metal) k.tube(s * 0.6, 0, -0.06, 0.2, 0.86, 0.86, rgb(180, 226, 250), FACE) k.box(s * 1.12, 0, 0.5, 0.12, 0.14, 1.1, GOLD) end) k.box(0, 0.05, 0, 0.3, 0.14, 0.16, GOLD) end
function C.aul_ruslan(k) k.tube(0, 0, 0, 0.7, 1.8, 1.8, STEEL, FACE, M.Metal) for i = 0, 2 do k.box(0, 0, 0, 0.95, 1.66, 0.68, STEEL, turn(0, 0, i * pi / 3), M.Metal) end k.tube(0, 0, -0.04, 0.72, 0.9, 0.9, INK, FACE) end
function C.aul_rashid(k) k.egg(0, -0.1, 0, 1.6, 1.4, 1.5, RED) k.up(0, 0.6, 0, 0.2, 0.8, GOLD) k.egg(0, 0.8, 0, 0.35, 0.35, 0.35, GOLD) k.box(0.95, 0.15, 0, 0.8, 0.26, 0.26, RED, turn(0, 0, 0.7)) k.box(-0.95, 0, 0, 0.2, 0.9, 0.2, GOLD) k.box(-0.8, 0.4, 0, 0.4, 0.18, 0.2, GOLD) k.box(-0.8, -0.4, 0, 0.4, 0.18, 0.2, GOLD) end
function C.aul_madina(k) k.box(0.1, 0.3, 0, 0.24, 1.9, 0.24, WOOD, turn(0, 0, -0.4)) k.egg(-0.35, -0.75, 0, 1, 0.7, 1, STEEL, nil, M.Metal) k.egg(-0.35, -0.55, 0, 0.8, 0.4, 0.8, rgb(236, 140, 60)) end

local CargoModel = {}

function CargoModel.has(id: string): boolean
	return C[id] ~= nil
end

function CargoModel.new(id: string, scale: number?): PetModel.Body
	return PetModel.make("Cargo", C[id] or C.mayak, scale)
end

return CargoModel
