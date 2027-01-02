-- Силуэты на земле (klarik9107): плоские тени и пятна света, вид сверху. Нос в -Z, высоту ставит ShadeView.
-- Группы L и R: крылья, поворачиваются вокруг плеча, spin крутится. Цвет и прозрачность тоже ставит ShadeView.
-- Детали почти не накрывают друг друга: где накрыли бы, тень стала бы гуще.
local V, turn, pi = Vector3.new, CFrame.Angles, math.pi
local sin, cos = math.sin, math.cos
local INK = Color3.new(0, 0, 0)

export type Look = { build: (any) -> (), pivots: { [string]: Vector3 }?, beat: number?, sweep: number?, r: number } -- beat: взмахов в секунду, sweep: размах, r: радиус
local Models = { guest = {} :: { [string]: Look }, drift = {} :: { [string]: Look } }
local guest, drift = Models.guest, Models.drift
local T = 0.05

local function egg(k, x: number, z: number, w: number, d: number, yaw: number?) k.egg(x, 0, z, w, T, d, INK, turn(0, yaw or 0, 0)) end
local function box(k, x: number, z: number, w: number, d: number, yaw: number?) k.box(x, 0, z, w, T, d, INK, turn(0, yaw or 0, 0)) end
local function both(k, f: (number) -> ()) k.g("L") f(-1) k.g("R") f(1) k.g("body") end
local function wings(x: number, z: number): { [string]: Vector3 } return { L = V(-x, 0, z), R = V(x, 0, z) } end

guest.shuttle = { r = 8, build = function(k) -- грузовой челнок
	box(k, 0, 0, 4, 10) egg(k, 0, -5.6, 4, 4) k.both(function(s) box(k, s * 3.8, 2, 3.4, 5, s * -0.25) box(k, s * 1.2, 5.9, 1.4, 1.6) end)
end }
guest.blimp = { r = 9, build = function(k) -- дирижабль
	egg(k, 0, 0, 7, 17) k.both(function(s) box(k, s * 2.6, 8, 2.8, 2.6, s * 0.4) end) box(k, 0, 9.4, 0.7, 2.4)
end }
guest.kite = { r = 7, pivots = { L = V(0, 0, 4), R = V(0, 0, 7.4) }, beat = 0.5, sweep = 0.4, build = function(k) -- воздушный змей с хвостом
	box(k, 0, 0, 5.6, 5.6, pi / 4)
	k.g("L") for i = 0, 1 do box(k, 0, 4.9 + i * 1.7, 1.5, 0.7, 0.5 - i) end
	k.g("R") for i = 0, 1 do box(k, 0, 8.3 + i * 1.7, 1.5, 0.7, 0.5 - i) end
end }
guest.whale = { r = 13, pivots = { L = V(-2.6, 0, -3), R = V(2.6, 0, -3), spin = V(0, 0, 8) }, beat = 0.25, sweep = 0.35, build = function(k) -- кит
	egg(k, 0, -2, 8, 19)
	both(k, function(s) egg(k, s * 5.6, -1, 5.4, 2.4, s * -0.6) end)
	k.g("tail") box(k, 0, 9, 1.8, 3.6) k.both(function(s) egg(k, s * 2.4, 11.6, 5, 2.2, s * -0.4) end)
end }
guest.bunny = { r = 5, build = function(k) -- солнечный зайчик, самый настоящий
	egg(k, 0, 1.6, 4.4, 5.4) egg(k, 0, -2.6, 3.2, 3.2) k.both(function(s) egg(k, s * 0.95, -5.6, 1.1, 3.6, s * -0.22) end) egg(k, 0, 4.9, 1.5, 1.5)
end }
guest.fly = { r = 5, pivots = wings(0.9, -0.4), beat = 9, sweep = 0.22, build = function(k) -- муха над столом
	egg(k, 0, 1.2, 3, 4.6) egg(k, 0, -2, 2.4, 2) both(k, function(s) egg(k, s * 2.9, 1.6, 2.2, 5, s * 0.85) end)
	k.both(function(s) for i = 0, 1 do box(k, s * 1.9, -1.3 + i * 1.2 - 0.6, 1.6, 0.22, s * (0.5 - i * 0.7)) end end)
end }
guest.moth = { r = 6, pivots = wings(0.6, 0), beat = 2.2, sweep = 0.4, build = function(k) -- ночной мотылёк
	egg(k, 0, 0.2, 1.4, 5) both(k, function(s) egg(k, s * 3.3, -1.1, 5.2, 3.8, s * 0.35) egg(k, s * 2.5, 2.1, 3.6, 3, s * -0.4) end)
	k.both(function(s) box(k, s * 0.7, -3, 0.18, 1.8, s * -0.5) end)
end }
guest.bat = { r = 6, pivots = wings(0.7, -0.6), beat = 2.6, sweep = 0.42, build = function(k) -- летучая мышь
	egg(k, 0, 0, 1.8, 3.4) k.both(function(s) box(k, s * 0.5, -1.9, 0.5, 0.9, s * -0.3) end)
	both(k, function(s) box(k, s * 2.4, -0.7, 3.4, 1.6, s * 0.15) box(k, s * 5.1, -0.4, 2.4, 1.2, s * -0.4) for i = 0, 1 do box(k, s * (1.9 + i * 1.7), 0.7, 1, 1, pi / 4) end end)
end }
guest.eagle = { r = 9, pivots = wings(1, -0.8), beat = 0.3, sweep = 0.16, build = function(k) -- орёл парит
	egg(k, 0, 0, 2.4, 6) egg(k, 0, -3.3, 1.5, 1.7) for i = -1, 1 do box(k, i * 0.75, 3.9, 0.8, 2.4, i * 0.3) end
	both(k, function(s) box(k, s * 3.6, -1, 5.4, 2.6, s * -0.12) for i = 0, 3 do box(k, s * (7.2 + i * 0.1), -2 + i * 0.75, 2.8, 0.5, s * (0.35 - i * 0.22)) end end)
end }
guest.geese = { r = 11, pivots = wings(0, 0), beat = 0, sweep = 0, build = function(k) -- клин гусей
	for i = -2, 2 do
		local x, z = i * 4.4, math.abs(i) * 3.6 - 3
		egg(k, x, z, 0.9, 3.2) egg(k, x, z - 2, 0.4, 1.6)
		k.g(if i % 2 == 0 then "even" else "odd") k.both(function(s) box(k, x + s * 1.5, z + 0.1, 2.3, 0.8, s * -0.3) end) k.g("body")
	end
end }
guest.ptero = { r = 9, pivots = wings(0.8, -0.8), beat = 0.6, sweep = 0.24, build = function(k) -- птеродактиль
	egg(k, 0, 0.3, 1.9, 5) box(k, 0, -3.6, 0.6, 3) egg(k, 0, -2.4, 1.1, 1.2) box(k, 0, 3.4, 0.4, 1.8)
	both(k, function(s) box(k, s * 3, -0.9, 4.6, 2.8, s * 0.2) box(k, s * 6.6, -0.6, 3.6, 1.5, s * -0.45) end)
end }
guest.plane = { r = 12, build = function(k) -- самолёт
	egg(k, 0, 0, 3, 17) k.both(function(s) box(k, s * 5.4, 0.9, 8.6, 2.8, s * -0.42) box(k, s * 2, 7.2, 3, 1.5, s * -0.42) egg(k, s * 4.2, -1.6, 1.1, 2) end)
end }
guest.saucer = { r = 7, pivots = { spin = V(0, 0, 0) }, build = function(k) -- летающая тарелка с огоньками
	egg(k, 0, 0, 9, 9) k.g("spin") for i = 0, 5 do local a = i * pi / 3 egg(k, cos(a) * 5.6, sin(a) * 5.6, 1.4, 1.4) end
end }

drift.cloud = { r = 13, build = function(k) -- тень облака
	egg(k, 0, 0, 17, 13) egg(k, 8.4, 2.4, 11, 9) egg(k, -8.2, -1.4, 12, 9)
end }
drift.pane = { r = 8, build = function(k) -- свет из окна в четыре стекла
	for i = 0, 3 do box(k, (i % 2 - 0.5) * 6.4, (i // 2 - 0.5) * 7.6, 5.8, 7) end
end }
drift.ring = { r = 7, build = function(k) -- солнечная сеточка на дне
	for i = 0, 5 do local a = i * 1.05 egg(k, cos(a) * 4.6, sin(a) * 3.6, 4.6, 0.9, -a + 0.6 + i % 2 * 0.7) end
end }
drift.spot = { r = 8, build = function(k) egg(k, 0, 0, 15, 12) egg(k, 0, 0, 9, 7) end } -- пятно света с тёплой серединой

return Models
