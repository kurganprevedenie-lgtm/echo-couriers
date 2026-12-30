-- Модели машин-скинов из простых деталей: ничего не нужно загружать в Roblox. Набор для сборки общий с питомцами.
-- Машина смотрит в -Z, колёса или низ на y = 0. seat: на какой высоте стоит персонаж.
local PetModel = require(script.Parent:WaitForChild("PetModel"))
local CarMotion = require(script.Parent:WaitForChild("CarMotion"))

local M = Enum.Material
local rgb = Color3.fromRGB
local V, move, turn = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local WHITE, INK, GOLD, RED = rgb(248, 248, 252), rgb(30, 32, 46), rgb(255, 200, 70), rgb(235, 70, 70)

-- fx: где и что летит. kind: fire | foam | spark
export type Fx = { kind: string, at: Vector3 }
export type Car = { body: PetModel.Body, seat: number, fx: { Fx }, id: string, hurt: number, tint: { BasePart }, hurts: { [string]: { BasePart } } }
type Build = { seat: number, fx: { Fx }?, make: (any) -> () }

local SkinModel = {}
local PIVOTS = { head = V(0, 2.4, -2), wingL = V(-1.6, 3, 0.4), wingR = V(1.6, 3, 0.4), tail = V(0, 2, 2.8), spin = V(0, 1.7, 0), wave = V() }

-- Передние колёса поворачивают, все крутятся: по группам их двигает SkinModel.pose.
local function wheels(k, x: number, z: number, d: number, tire: Color3, hub: Color3)
	for _, side in { -1, 1 } do
		for _, front in { -1, 1 } do
			local group = if front > 0 then "wheelB" elseif side < 0 then "wheelL" else "wheelR"
			k.pivots[group] = V(if front > 0 then 0 else side * x, d / 2, front * z)
			k.g(group)
			k.tube(side * x, d / 2, front * z, 0.7, d, d, tire)
			k.tube(side * (x + 0.06), d / 2, front * z, 0.7, d * 0.5, d * 0.5, hub)
			k.box(side * (x + 0.08), d / 2, front * z, 0.72, d * 0.8, d * 0.16, hub) -- спица: видно, что колесо крутится
		end
	end
	k.g("body")
end

local builds: { [string]: Build } = {}

-- Обычная тележка: на ней едет каждый персонаж без купленной машины. Глаза-фары меняют выражение,
-- посылка прыгает в багажнике, после ударов появляются вмятины и пластырь. TINT красится в цвет робота.
local TINT, DARK = rgb(255, 110, 25), rgb(38, 44, 60)
local EYE = V(0.95, 2.05, -2.35) -- середина правого глаза
builds.cart = { seat = 1.75, make = function(k)
	local function paint(part)
		table.insert(k.tint, part)
	end
	local cream, shade = rgb(255, 226, 180), rgb(200, 78, 20)
	paint(k.box(0, 1.1, 0.2, 3.5, 0.9, 5, TINT))
	paint(k.tube(0, 1.12, -2.3, 3.5, 0.95, 0.95, TINT))
	paint(k.tube(0, 1.12, 2.75, 3.5, 0.95, 0.95, TINT))
	paint(k.egg(0, 1.55, -1.9, 3.3, 1.1, 2.2, TINT)) -- капот
	k.up(0, 1.6, 0, 0.3, 3.3, DARK) -- коврик под ногами
	k.both(function(s)
		for _, z in { -1.65, 1.75 } do k.egg(s * 1.8, 1.3, z, 1.15, 1, 1.9, shade) end -- крылья
		k.egg(s * 1.35, 1.1, -2.78, 0.5, 0.42, 0.3, rgb(255, 245, 190), nil, M.Neon) -- фары
		k.egg(s * 1.35, 1.2, 3.2, 0.5, 0.36, 0.2, rgb(255, 70, 80), nil, M.Neon)
		k.box(s * 1.45, 1.95, 2.35, 0.3, 0.9, 1.7, cream) -- борта багажника
	end)
	k.box(0, 1.95, 3.1, 3.1, 0.9, 0.3, cream)
	k.g("bumper")
	k.tube(0, 0.72, -2.75, 3.3, 0.5, 0.5, cream)
	k.tube(0, 1.06, -2.8, 0.7, 0.16, 0.16, INK) -- улыбка
	k.both(function(s) k.tube(s * 0.5, 1.15, -2.79, 0.4, 0.16, 0.16, INK, turn(0, 0, s * 0.55)) end)
	k.g("parcel")
	k.box(0, 2.4, 2.25, 1.8, 1.5, 1.4, rgb(214, 160, 100))
	k.box(0, 2.42, 2.25, 0.35, 1.52, 1.44, rgb(90, 220, 200))
	k.g("antenna")
	k.up(1.45, 3, 1.35, 2.2, 0.14, DARK)
	k.egg(1.45, 4.15, 1.35, 0.5, 0.5, 0.5, rgb(255, 235, 110), nil, M.Neon)
	k.g("body")
	k.both(function(s)
		k.egg(s * EYE.X, EYE.Y, EYE.Z, 1.15, 1.2, 0.9, WHITE)
		k.g("pupils")
		k.egg(s * EYE.X * 0.95, EYE.Y, EYE.Z - 0.32, 0.62, 0.74, 0.4, INK)
		k.egg(s * EYE.X * 0.95 - 0.13, EYE.Y + 0.2, EYE.Z - 0.49, 0.2, 0.2, 0.1, WHITE, nil, M.Neon)
		k.g(if s < 0 then "lidL" else "lidR")
		paint(k.egg(s * EYE.X, EYE.Y + 0.3, EYE.Z, 1.3, 0.85, 1.12, TINT))
		k.g("body")
	end)
	-- Следы ударов: до аварии прозрачные
	-- Видны сверху и сзади: оттуда смотрит камера
	k.g("hurt1") -- пластырь крестом на крыле
	for _, a in { 0.8, -0.8 } do k.box(1.85, 1.83, 1.75, 1.2, 0.1, 0.4, rgb(255, 226, 190), turn(0, a, 0)) end
	k.box(1.85, 1.86, 1.75, 0.3, 0.1, 0.3, rgb(255, 130, 140))
	k.g("hurt2") -- вмятины
	k.egg(-1.85, 1.72, 1.85, 0.75, 0.24, 1, rgb(120, 45, 15))
	k.egg(-1.75, 1.72, -1.6, 0.7, 0.24, 0.8, rgb(120, 45, 15))
	k.g("hurt3") -- копоть на багажнике и капоте
	k.egg(-0.7, 2, 3.24, 1, 0.6, 0.1, rgb(80, 68, 76))
	k.egg(0.8, 2.41, 3.1, 0.8, 0.1, 0.34, rgb(80, 68, 76))
	k.egg(0, 2.06, -1.7, 1.1, 0.14, 0.7, rgb(80, 68, 76))
	k.pivots.bumper, k.pivots.parcel, k.pivots.antenna = V(-1.6, 0.72, -2.75), V(0, 1.65, 2.25), V(1.45, 1.9, 1.35)
	k.pivots.pupils, k.pivots.lidL, k.pivots.lidR = V(), V(-EYE.X, EYE.Y, EYE.Z), EYE
	wheels(k, 1.75, 1.7, 1.45, INK, cream)
end }

builds.duck = { seat = 2.3, make = function(k)
	local c, light = rgb(255, 214, 60), rgb(255, 238, 140)
	k.egg(0, 1.9, 0.3, 4.8, 3.2, 6.4, c)
	k.egg(0, 1.2, 0.1, 4.2, 2.1, 5.6, light)
	k.egg(0, 3, 3, 1.8, 1.7, 1.9, c, turn(0.7, 0, 0))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 2.4, 2.3, 0.7, 0.9, 1.9, 3.2, rgb(250, 190, 40), turn(0.15, 0, s * 0.2))
		k.g("body")
		k.egg(s * 1.2, 0.3, -0.4, 1.4, 0.6, 2, rgb(255, 140, 40))
	end)
	k.g("head")
	k.egg(0, 4.1, -3, 2.7, 2.6, 2.6, c)
	k.eyes(0.75, 4.5, -4, 0.75)
	k.egg(0, 3.8, -4.5, 1.7, 0.5, 1.5, rgb(255, 130, 40))
	k.egg(0, 3.5, -4.3, 1.3, 0.4, 1.1, rgb(235, 105, 30))
	k.cheeks(1.05, 3.9, -4)
end }

builds.tub = { seat = 1.7, fx = { { kind = "foam", at = V(0, 3, 0) } }, make = function(k)
	local c, shade = WHITE, rgb(205, 220, 238)
	k.egg(0, 1.9, 0, 4.9, 2.9, 7, c)
	k.egg(0, 2.45, 0, 4.3, 2.1, 6.2, rgb(120, 205, 255))
	for i = 0, 15 do -- бортик
		local a = i / 16 * pi * 2
		k.egg(math.cos(a) * 2.3, 2.9, math.sin(a) * 3.3, 1.2, 0.6, 1.5, shade:Lerp(WHITE, 0.5), turn(0, -a, 0))
	end
	k.both(function(s)
		for _, z in { -2, 2 } do k.egg(s * 1.5, 0.45, z, 0.9, 0.9, 1.1, GOLD) end
	end)
	k.g("wave")
	for i, f in { { -1.3, -1.9, 1.3 }, { 1.1, -2.2, 1.5 }, { 1.5, 1.7, 1.4 }, { -1.3, 2.1, 1.5 }, { 0.3, 2.6, 1.2 }, { -1.8, 0.2, 0.9 } } do
		k.egg(f[1], 3.2 + i % 3 * 0.12, f[2], f[3], f[3] * 0.85, f[3], rgb(240, 250, 255))
	end
	k.g("body")
	k.up(0, 3.6, -3.6, 1.9, 0.45, GOLD, M.Metal)
	k.tube(0, 4.5, -3.2, 0.5, 0.5, 1.4, GOLD, nil, M.Metal)
	k.both(function(s) k.egg(s * 0.7, 3.4, -3.6, 0.7, 0.4, 0.4, if s < 0 then rgb(90, 160, 255) else RED) end)
end }

builds.pizza = { seat = 1.7, make = function(k)
	k.up(0, 1.2, 0, 0.7, 6.8, rgb(222, 150, 70))
	k.up(0, 1.35, 0, 0.7, 5.9, rgb(255, 208, 80))
	for i = 0, 11 do -- поджаристый край
		local a = i / 12 * pi * 2
		k.egg(math.cos(a) * 3.15, 1.4, math.sin(a) * 3.15, 0.9, 0.9, 1.8, rgb(232, 165, 80), turn(0, -a, 0))
	end
	for i, s in { { 0, -2.2 }, { 1.9, -1.1 }, { 2, 1.2 }, { 0.1, 2.2 }, { -2, 1 }, { -1.8, -1.2 } } do
		k.up(s[1], 1.75, s[2], 0.16, 1.3, rgb(205, 55, 45))
		k.egg(s[1] * 0.6 + 0.4, 1.76, s[2] * 0.6 - 0.5 * (i % 2), 0.7, 0.14, 0.36, rgb(80, 170, 70), turn(0, i, 0))
	end
	wheels(k, 2.4, 2, 1.5, rgb(60, 70, 50), rgb(255, 120, 90)) -- оливки
end }

builds.melon = { seat = 3, make = function(k)
	local c, dark = rgb(90, 195, 80), rgb(30, 120, 55)
	k.egg(0, 2.1, 0, 4.9, 3.6, 7, c)
	for _, a in { -1.5, -1, 1, 1.5 } do
		k.egg(0, 2.1, 0, 0.55, 5, 7.04, dark, turn(0, 0, a))
	end
	k.egg(0, 3.4, 0, 4, 1.2, 5, rgb(225, 250, 200)) -- вырезанное окошко
	k.egg(0, 3.55, 0, 3.6, 1.2, 4.5, rgb(255, 85, 95))
	for i = 0, 9 do
		local a = i / 10 * pi * 2
		k.egg(math.cos(a) * 1.35, 3.95, math.sin(a) * 1.7, 0.18, 0.2, 0.34, INK, turn(0, -a, 0))
	end
	k.egg(0, 2.7, 3.6, 0.5, 0.5, 1.2, rgb(120, 90, 50), turn(0.5, 0, 0))
	k.eyes(0.8, 2.6, -3.1, 0.8)
	k.egg(0, 1.9, -3.4, 0.9, 0.3, 0.2, INK)
	wheels(k, 2, 2, 1.4, dark, rgb(255, 85, 95))
end }

builds.cheese = { seat = 2.1, make = function(k)
	local c, hole = rgb(255, 205, 70), rgb(230, 160, 40)
	k.wedge(0, 2.1, 0, 4.4, 2.6, 7, c)
	k.box(0, 0.75, 0, 4.4, 0.4, 7, rgb(240, 180, 55))
	k.both(function(s)
		for _, h in { { 1.6, 2.3, 1.2 }, { 2.4, 1.3, 0.8 }, { 0.2, 1.6, 0.9 }, { -1.4, 1.2, 0.6 }, { 2.9, 2.9, 0.6 } } do
			k.egg(s * 2.18, h[2], h[1], 0.2, h[3], h[3], hole)
		end
	end)
	for _, h in { { 1.2, -1.1, 0.8 }, { -1.1, -1.9, 0.6 }, { 0, -2.6, 0.45 } } do
		k.egg(h[1], 2.1 + h[2] * 0.37, h[2], h[3], 0.3, h[3], hole, turn(-0.36, 0, 0))
	end
	-- Мышонок-пассажир сзади
	k.egg(1.3, 3.8, 2.6, 0.9, 0.9, 1, rgb(170, 175, 190))
	k.both(function(s) k.egg(1.3 + s * 0.45, 4.25, 2.65, 0.55, 0.55, 0.18, rgb(255, 170, 185)) end)
	k.egg(1.12, 3.9, 2.14, 0.15, 0.18, 0.1, INK) k.egg(1.48, 3.9, 2.14, 0.15, 0.18, 0.1, INK)
	wheels(k, 2.1, 2.3, 1.5, rgb(255, 130, 60), rgb(255, 235, 170))
end }

builds.sneaker = { seat = 2.2, make = function(k)
	local c, sole, line = rgb(255, 80, 110), WHITE, rgb(70, 225, 255)
	k.box(0, 0.75, 0.6, 4, 0.9, 5.4, sole)
	k.egg(0, 0.78, -2.1, 4, 0.92, 3.6, sole)
	k.box(0, 0.42, 0.4, 3.7, 0.3, 5.4, rgb(200, 210, 230))
	k.egg(0, 1.8, -1.8, 3.7, 2.3, 4, c)
	k.box(0, 2.1, 1.3, 3.5, 2.1, 3.6, c)
	k.egg(0, 2.4, 3, 3.5, 3, 1.4, rgb(225, 50, 85))
	k.egg(0, 1.6, -3.1, 3.2, 1.3, 1.7, WHITE)
	for i = 0, 2 do
		k.tube(0, 2.95 - i * 0.12, -0.6 - i * 0.65, 2.3, 0.28, 0.28, WHITE)
	end
	k.both(function(s)
		k.egg(s * 0.75, 3.1, 0, 1.3, 0.3, 0.5, WHITE, turn(0, s * 0.6, s * 0.3)) -- бантик
		k.box(s * 1.78, 2, 1.2, 0.1, 0.35, 2.6, line, turn(-0.4, 0, 0), M.Neon)
		k.box(s * 1.78, 1.5, 1.7, 0.1, 0.35, 2, line, turn(-0.4, 0, 0), M.Neon)
	end)
	wheels(k, 1.7, 2, 0.95, INK, line)
end }

builds.star = { seat = 1.9, fx = { { kind = "spark", at = V(0, 1.4, 3) } }, make = function(k)
	local c, deep = rgb(255, 215, 70), rgb(255, 170, 40)
	k.up(0, 1.4, 0, 1, 4.6, c)
	for i = 0, 4 do
		local a = turn(0, i * pi * 2 / 5, 0)
		k.box(0, 1.4, 0, 2.7, 0.98, 2.7, c, a * move(0, 0, -2) * turn(0, pi / 4, 0))
		local tip = a * V(0, 0, -3.7)
		k.egg(tip.X, 1.4, tip.Z, 0.8, 0.8, 0.8, WHITE, nil, M.Neon)
	end
	k.up(0, 1.45, 0, 1.05, 3.4, deep)
	k.eyes(0.5, 1.95, -2.5, 0.6)
	k.cheeks(0.85, 1.95, -2.2)
	k.both(function(s) k.egg(s * 1.6, 0.5, 0, 1, 1, 1, WHITE, nil, M.Neon) end)
	k.egg(0, 0.5, 1.8, 1, 1, 1, WHITE, nil, M.Neon)
	k.egg(0, 0.5, -1.8, 1, 1, 1, WHITE, nil, M.Neon)
end }

builds.bed = { seat = 2.4, make = function(k)
	local wood, quilt = rgb(165, 105, 65), rgb(95, 130, 255)
	k.box(0, 1.2, 0, 4.5, 0.7, 7, wood)
	k.box(0, 1.8, 0, 4.2, 0.8, 6.6, WHITE)
	k.egg(0, 2.15, 1.2, 4.7, 1, 5, quilt)
	k.box(0, 2.15, -0.9, 4.4, 0.35, 1, rgb(230, 238, 255))
	for i, s in { { -1.2, 0.6 }, { 1.1, 0.3 }, { 0.1, 1.7 }, { -1.3, 2.4 }, { 1.4, 2.3 } } do
		k.up(s[1], 2.64 - math.abs(s[2] - 1.2) * 0.07, s[2], 0.12, 0.55 + i % 2 * 0.2, GOLD) -- горошек на одеяле
	end
	k.egg(0, 2.6, -2.3, 3.4, 1, 1.5, WHITE)
	k.box(0, 2.7, -3.5, 4.7, 2.7, 0.4, wood)
	k.box(0, 2, 3.5, 4.7, 1.6, 0.4, wood)
	k.both(function(s)
		k.up(s * 2.2, 2.4, -3.5, 4, 0.6, rgb(135, 82, 50))
		k.egg(s * 2.2, 4.5, -3.5, 0.9, 0.9, 0.9, GOLD)
		k.egg(s * 1, 2.9, -3.8, 0.8, 0.8, 0.4, rgb(255, 245, 190), nil, M.Neon) -- фары-ночники
	end)
	wheels(k, 2, 2.5, 1.3, INK, GOLD)
end }

builds.rocket = { seat = 3.2, fx = { { kind = "fire", at = V(0, 2, 4.4) } }, make = function(k)
	local side = turn(0, pi / 2, 0)
	k.egg(0, 2, -2.2, 3.5, 3.5, 5.6, RED)
	k.tube(0, 2, 0.4, 5, 3.5, 3.5, WHITE, side)
	k.tube(0, 2, -1.6, 0.4, 3.62, 3.62, GOLD, side)
	k.tube(0, 2, 2.5, 0.5, 3.62, 3.62, RED, side)
	k.tube(0, 2, 3.3, 1.2, 2.5, 2.5, rgb(90, 98, 120), side, M.Metal)
	k.tube(0, 2, 3.95, 0.1, 1.9, 1.9, rgb(255, 180, 60), side, M.Neon)
	k.both(function(s)
		k.box(s * 2.2, 1.6, 2.6, 1.7, 0.35, 2, RED, turn(0, s * -0.5, s * -0.25))
		k.tube(s * 1.72, 2.2, 0.2, 0.25, 1.3, 1.3, GOLD)
		k.tube(s * 1.8, 2.2, 0.2, 0.25, 0.95, 0.95, rgb(90, 220, 255), nil, M.Neon)
		k.egg(s * 0.75, 2.75, -4.05, 0.8, 0.9, 0.5, WHITE)
		k.egg(s * 0.72, 2.75, -4.26, 0.45, 0.55, 0.26, INK)
	end)
	k.box(0, 4, 2.6, 0.35, 1.7, 1.9, RED, turn(-0.4, 0, 0))
end }

builds.shark = { seat = 2.9, make = function(k)
	local c, belly = rgb(80, 135, 190), rgb(235, 245, 252)
	k.egg(0, 2, 0, 4.1, 3, 7.6, c)
	k.egg(0, 1.5, -0.3, 3.7, 2.4, 6.8, belly)
	k.egg(0, 2.4, -3, 3.3, 1.8, 3, c)
	k.box(0, 1.35, -3.3, 2.1, 0.55, 0.9, rgb(150, 40, 60)) -- улыбка
	for i = -2, 2 do
		k.egg(i * 0.42, 1.58, -3.72, 0.32, 0.4, 0.2, WHITE)
	end
	k.eyes(1.15, 2.75, -3.6, 0.75)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 2.6, 1.6, 0.4, 2.4, 0.4, 1.5, c, turn(0, s * -0.5, s * -0.25))
		k.g("body")
		for i = 0, 2 do k.box(s * 2, 2.1, -1.2 + i * 0.45, 0.12, 0.9, 0.14, rgb(45, 85, 135)) end
	end)
	k.egg(0, 4, 2.2, 0.5, 2.4, 1.7, c, turn(0.5, 0, 0))
	k.g("tail")
	k.egg(0, 2.1, 3.7, 1.2, 1.2, 2, c)
	k.egg(0, 3.1, 4.6, 0.4, 2.3, 1.2, c, turn(0.6, 0, 0))
	k.egg(0, 1.4, 4.4, 0.4, 1.5, 1, c, turn(-0.6, 0, 0))
end }

builds.ufo = { seat = 2.4, fx = { { kind = "spark", at = V(0, 0.7, 0) } }, make = function(k)
	local metal = rgb(190, 200, 225)
	k.egg(0, 1.7, 0, 6.8, 1.7, 6.8, metal, nil, M.Metal)
	k.egg(0, 1.2, 0, 4.6, 1.5, 4.6, rgb(120, 130, 165), nil, M.Metal)
	k.up(0, 0.55, 0, 0.2, 2.8, rgb(120, 255, 190), M.Neon)
	k.up(0, 2.5, 0, 0.35, 3.7, rgb(110, 90, 220))
	k.g("spin")
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		k.egg(math.cos(a) * 3, 1.85, math.sin(a) * 3, 0.75, 0.6, 0.75, if i % 2 == 0 then rgb(255, 230, 90) else rgb(255, 100, 200), nil, M.Neon)
	end
	k.g("body")
	k.both(function(s)
		k.tube(s * 1.2, 3.1, 2.4, 1.3, 0.12, 0.12, metal, turn(0, 0, pi / 2))
		k.egg(s * 1.2, 3.9, 2.4, 0.5, 0.5, 0.5, rgb(120, 255, 190), nil, M.Neon)
	end)
end }

local function dragon(k, c: Color3, belly: Color3, horn: Color3)
	k.egg(0, 1.9, 0.4, 3.9, 3, 6.4, c)
	k.egg(0, 1.5, 0, 3.4, 2.5, 5.6, belly)
	k.both(function(s)
		for _, z in { -1.5, 2 } do
			k.egg(s * 1.5, 0.6, z, 1.3, 1.2, 1.7, c)
			k.egg(s * 1.5, 0.25, z - 0.7, 1.1, 0.4, 0.5, WHITE)
		end
		k.g(if s < 0 then "wingL" else "wingR")
		k.egg(s * 3, 3.6, 1, 3.4, 0.3, 2.3, horn, turn(0.1, s * -0.35, s * 0.45))
		k.egg(s * 2.8, 3.66, 0.2, 3.4, 0.4, 0.5, c, turn(0, s * -0.35, s * 0.45))
		k.g("body")
	end)
	k.g("head")
	k.egg(0, 3, -2.6, 1.9, 2.4, 1.9, c, turn(-0.4, 0, 0))
	k.egg(0, 4.3, -3.4, 2.4, 2, 2.2, c)
	k.egg(0, 3.9, -4.7, 1.8, 1.2, 1.9, c)
	k.egg(0, 3.5, -4.5, 1.6, 0.7, 1.7, belly)
	k.eyes(0.8, 4.9, -4.1, 0.85)
	k.both(function(s)
		k.egg(s * 0.4, 4.35, -5.5, 0.3, 0.25, 0.25, INK)
		k.egg(s * 0.75, 5.5, -2.7, 0.45, 1.5, 0.45, horn, turn(0.5, 0, s * -0.25))
	end)
	k.g("tail")
	k.egg(0, 1.9, 3.7, 1.8, 1.6, 2.2, c)
	k.egg(0, 2.3, 4.8, 1.2, 1.1, 1.6, c)
	k.egg(0, 3, 5.5, 1, 1.5, 0.5, horn)
	k.g("body")
	for i, z in { 1.9, 2.8 } do
		k.egg(0, 3.4 - i * 0.2, z, 0.4, 1.1, 0.9, horn)
	end
end
builds.dragon = { seat = 3, fx = { { kind = "fire", at = V(0, 3.9, -6) } }, make = function(k)
	dragon(k, rgb(70, 190, 105), rgb(255, 225, 130), rgb(255, 170, 60))
end }
builds.icedragon = { seat = 3, fx = { { kind = "ice", at = V(0, 3.9, -6) } }, make = function(k)
	dragon(k, rgb(120, 200, 255), rgb(235, 250, 255), rgb(130, 110, 255))
	for i, at in { V(-1, 3.2, 1.6), V(1.1, 3.1, 2.2), V(0.9, 3.2, -0.6) } do -- кристаллы на спине
		k.box(at.X, at.Y, at.Z, 0.5, 1.3, 0.5, rgb(200, 245, 255), turn(0.3 * i, 0.7, 0.35), M.Neon)
	end
end }

-- Сезон «Снежная почта»
builds.sled = { seat = 1.9, make = function(k)
	local red, wood = rgb(225, 55, 65), rgb(175, 110, 65)
	k.both(function(s)
		k.box(s * 1.7, 0.25, 0.3, 0.35, 0.3, 6.2, GOLD, nil, M.Metal)
		k.egg(s * 1.7, 0.75, -3.1, 0.4, 1.5, 1, GOLD, turn(0.5, 0, 0), M.Metal)
		for _, z in { -1.6, 1.8 } do k.box(s * 1.7, 0.75, z, 0.3, 0.9, 0.4, GOLD, nil, M.Metal) end
		k.box(s * 2, 2, 0.6, 0.4, 1.4, 5, red)
		k.egg(s * 2, 2.7, 2.6, 0.5, 1.6, 1.8, red)
		k.egg(s * 2.24, 2, 0.6, 0.12, 0.7, 3.4, GOLD)
	end)
	k.box(0, 1.35, 0.2, 4, 0.4, 5.8, wood)
	k.egg(0, 1.9, -2.7, 4, 1.7, 1.4, red)
	k.box(0, 2.4, 3, 4, 2.4, 0.5, red)
	k.egg(0, 3.6, 3, 4.2, 0.7, 0.8, WHITE)
	for i, g in { { -1, 2.2, rgb(90, 200, 120) }, { 0.9, 2.1, rgb(110, 170, 255) } } do -- подарки
		k.box(g[1], 2.2, g[2], 1.4, 1.3, 1.2, g[3])
		k.box(g[1], 2.22, g[2], 0.3, 1.34, 1.24, WHITE)
		k.egg(g[1], 3, g[2], 0.8, 0.4, 0.4, GOLD, turn(0, i, 0))
	end
end }

builds.snowman = { seat = 2.8, make = function(k)
	local snow, blue = rgb(245, 250, 255), rgb(200, 225, 250)
	k.egg(0, 1.9, 0.6, 4.6, 3.3, 5.6, snow)
	k.egg(0, 1.1, 0.6, 4.2, 1.9, 5.2, blue)
	k.g("head")
	k.egg(0, 3.6, -2.8, 2.8, 2.7, 2.7, snow)
	k.eyes(0.6, 4, -3.8, 0.55)
	k.egg(0, 3.55, -4.7, 0.5, 0.5, 1.8, rgb(255, 140, 50))
	for i = -2, 2 do k.egg(i * 0.32, 3 + math.abs(i) * 0.1, -4, 0.2, 0.2, 0.2, INK) end
	k.up(0, 4.9, -2.8, 0.25, 2.7, INK)
	k.up(0, 5.6, -2.8, 1.3, 1.8, INK)
	k.up(0, 5.2, -2.8, 0.35, 1.9, RED)
	k.g("body")
	k.egg(0, 2.6, -1.7, 3, 0.8, 2.4, RED, turn(0.4, 0, 0)) -- шарф
	k.box(1.2, 2.2, -2.7, 0.7, 1.8, 0.3, RED, turn(0.2, 0, 0.2))
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		k.tube(s * 2.8, 2.6, 0, 2, 0.22, 0.22, rgb(120, 80, 55), turn(0, 0, s * 0.5))
		k.egg(s * 3.6, 3.1, 0, 0.8, 0.8, 0.8, rgb(90, 200, 120))
		k.g("body")
	end)
	k.both(function(s) k.box(s * 1.5, 0.2, 0.4, 0.5, 0.25, 6.4, rgb(255, 170, 60)) end) -- лыжи
end }

builds.ginger = { seat = 2.2, make = function(k)
	local dough, icing = rgb(190, 115, 60), WHITE
	k.box(0, 1.4, 0.3, 4.3, 1.4, 6.2, dough)
	k.egg(0, 1.4, -2.8, 4.3, 1.4, 2.2, dough)
	k.both(function(s)
		for i = 0, 6 do k.egg(s * 2.15, 2.1, -2.4 + i * 0.95, 0.4, 0.5, 0.85, icing) end
		k.egg(s * 0.9, 1.9, -3.7, 0.55, 0.55, 0.35, rgb(90, 230, 120))
		k.box(s * 2.18, 1.3, 1, 0.1, 0.8, 1, rgb(255, 235, 140), nil, M.Neon)
	end)
	k.egg(0, 1.35, -3.9, 1.5, 0.3, 0.3, RED)
	k.box(0, 3, 2.7, 3.6, 2.2, 1.5, dough) -- домик сзади
	k.box(-1, 4.5, 2.7, 2.7, 0.4, 2, icing, turn(0, 0, 0.65))
	k.box(1, 4.5, 2.7, 2.7, 0.4, 2, icing, turn(0, 0, -0.65))
	k.tube(1.1, 5, 2.9, 1, 0.5, 0.5, RED, turn(0, 0, pi / 2))
	for i = 0, 3 do k.egg(-1.2 + i * 0.8, 2.15, -1.6 + i % 2 * 0.5, 0.45, 0.35, 0.45, ({ RED, rgb(110, 205, 255), GOLD, rgb(140, 225, 90) })[i + 1]) end
	for _, x in { -2.1, 2.1 } do for _, z in { -1.9, 2 } do -- колёса-леденцы
		k.tube(x, 0.8, z, 0.6, 1.6, 1.6, WHITE)
		k.tube(x, 0.8, z, 0.66, 1.1, 1.1, RED)
		k.tube(x, 0.8, z, 0.72, 0.55, 0.55, WHITE)
	end end
end }

function SkinModel.has(id: string): boolean
	return builds[id] ~= nil
end

-- shadow: тёмный силуэт, как у ненайденных питомцев
function SkinModel.new(id: string, scale: number?, shadow: boolean?): Car
	local build = builds[id]
	assert(build, "нет модели машины: " .. id)
	local pivots, tint = table.clone(PIVOTS), {}
	local body = PetModel.make(id, function(k)
		k.pivots, k.tint = pivots, tint
		build.make(k)
	end, scale)
	body.pivots = pivots
	local hurts = {}
	for _, piece in body.pieces do
		if string.sub(piece.group, 1, 4) == "hurt" then
			hurts[piece.group] = hurts[piece.group] or {}
			table.insert(hurts[piece.group], piece.part)
			piece.part.Transparency = 1
		end
	end
	if shadow then
		PetModel.shade(body, true)
	end
	local car: Car = { body = body, seat = build.seat * (scale or 1), fx = build.fx or {}, id = id, hurt = 0, tint = tint, hurts = hurts }
	SkinModel.pose(car, CFrame.identity, 0, 0)
	return car
end

-- Сколько раз ударилась: пластырь, вмятины, копоть.
function SkinModel.damage(car: Car, crashes: number)
	car.hurt = crashes
	for i = 1, 3 do
		for _, part in car.hurts["hurt" .. i] or {} do
			part.Transparency = if crashes >= i then 0 else 1
		end
	end
end

function SkinModel.paint(car: Car, color: Color3)
	for _, part in car.tint do
		part.Color = color
	end
end

-- Веко: насколько закрывает глаз и как наклонено внутрь.
local LIDS = { calm = { 1, 0 }, scared = { 1.7, 0 }, joy = { -2.3, 0 }, thrill = { 0.15, 0.4 } }

-- at: точка на полу под машиной, run: от 0 (стоит) до 1 (едет на полной)
-- motion и mood: крен, колёса и лицо на дороге (CarMotion.luau). В окошках их нет.
function SkinModel.pose(car: Car, at: CFrame, t: number, run: number, motion: CarMotion.Motion?, mood: string?)
	local flap = math.sin(t * (4 + run * 8)) * (0.08 + run * 0.22)
	local hover = if car.id == "ufo" or car.id == "star" then 0.2 + math.sin(t * 3) * 0.15 else 0
	local tilt = turn(0, 0, math.sin(t * 9) * 0.02 * run)
	local spin, steer = t * run * 8, 0
	if motion then
		tilt = turn(motion.pitch, 0, motion.roll) * tilt
		spin, steer = motion.spin, motion.steer
	end
	-- Кузов кренится, а колёса остаются на полу.
	local function wheel(group: string, angle: number): CFrame?
		local pivot = car.body.pivots[group]
		return if pivot then move(-pivot) * tilt:Inverse() * move(pivot) * turn(0, angle, 0) * turn(-spin, 0, 0) else nil
	end
	local lid = LIDS[mood or "calm"]
	local open, slant = lid[1], lid[2]
	if (mood or "calm") == "calm" and t % 3.4 < 0.13 then
		open = -0.7 -- моргает
	end
	local shake = if mood == "scared" then math.sin(t * 45) * 0.05 else 0
	local hurt = math.min(car.hurt, 4)
	PetModel.place(car.body, at * move(0, hover, 0) * tilt, {
		head = turn(math.sin(t * 3) * 0.03, math.sin(t * 1.7) * 0.06, 0),
		wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap),
		tail = turn(0, math.sin(t * (4 + run * 6)) * 0.2, 0),
		spin = turn(0, t * 2.5, 0), wave = move(0, math.sin(t * 4) * 0.1, 0),
		wheelL = wheel("wheelL", steer) :: any, wheelR = wheel("wheelR", steer) :: any, wheelB = wheel("wheelB", 0) :: any,
		parcel = move(0, math.abs(math.sin(t * 11)) * 0.32 * run, 0) * turn(0, 0, math.sin(t * 11) * 0.08 * run),
		antenna = turn(math.sin(t * 13) * 0.1 * run + hurt * 0.14, 0, hurt * -0.26),
		bumper = turn(0, 0, if hurt >= 3 then -0.16 + math.sin(t * 15) * 0.03 * run else 0),
		pupils = move(math.clamp(-steer * 0.35, -0.16, 0.16) + shake, if mood == "scared" then 0.1 else 0, 0),
		lidL = turn(open, 0, -slant), lidR = turn(open, 0, slant),
	})
end

-- Тележка эха: мало деталей, приклеена к роботу и ничего не считает на ходу. Возвращает высоту сиденья.
function SkinModel.ghost(root: BasePart, color: Color3, transparency: number): number
	local dark = color:Lerp(DARK, 0.5)
	local body = PetModel.make("GhostCart", function(k)
		k.box(0, 1.1, 0.2, 3.5, 0.9, 5, color, nil, M.Neon)
		k.tube(0, 1.12, -2.3, 3.5, 0.95, 0.95, color, nil, M.Neon)
		k.box(0, 2.3, 2.25, 1.8, 1.4, 1.4, dark)
		for _, z in { -1.7, 1.7 } do k.tube(0, 0.72, z, 4.2, 1.45, 1.45, dark) end
		k.both(function(s) k.egg(s * EYE.X, EYE.Y, EYE.Z, 1.15, 1.2, 0.9, rgb(190, 245, 255), nil, M.Neon) end)
	end)
	for _, piece in body.pieces do
		local p = piece.part
		p.Anchored, p.Massless, p.CastShadow, p.Transparency = false, true, false, transparency
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = root, p
		weld.C0 = move(0, -1.5, 0) * piece.rest
		weld.Parent = p
	end
	body.model.Parent = root
	return builds.cart.seat
end

return SkinModel
