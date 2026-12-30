-- Дорога из «Шахты самоцветов» на следующую карту (klarik9107): два вагончика за шахтёрским локомотивом с фонарём.
-- Берёт инструменты у Travel.luau: k.box, k.tube и k.egg.
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local PI = math.pi
local M = Enum.Material
local FACE, UP = turn(0, PI / 2, 0), turn(0, 0, PI / 2)
local BRASS, STEEL, DARK, LAMP = rgb(196, 140, 80), rgb(120, 134, 156), rgb(37, 44, 62), rgb(255, 224, 150)
local GEMS = { rgb(170, 110, 240), rgb(70, 214, 150), rgb(240, 92, 114), rgb(245, 188, 92), rgb(96, 168, 250), rgb(90, 210, 190) }

return {
	-- Цвет в начале и в конце дороги и что пролетает мимо: туннель с балками.
	road = { rgb(34, 32, 54), rgb(58, 48, 92), "tunnel" },
	vehicle = function(k: any): any
		local function wheel(x: number, z: number, d: number)
			local place = move(x, d / 2 - 0.7, z)
			local spin = function(t: number)
				return place * turn(0, 0, -t * 7) * place:Inverse()
			end
			k.tube(place * FACE, 0.5, d, DARK, M.Metal)
			for n = 0, 1 do -- спицы, чтобы было видно, как крутится
				k.box(place * turn(0, 0, n * PI / 2) * move(0, 0, if z < 0 then -0.28 else 0.28), V(d * 0.84, 0.2, 0.1), BRASS, M.Metal, spin)
			end
		end
		for n, x in { -5.2, 2.6 } do
			k.box(move(x, 1, 0), V(7.2, 0.5, 5.2), DARK, M.Metal)
			for _, s in { -1, 1 } do
				k.box(move(x, 1.75, s * 2.6) * turn(s * 0.12, 0, 0), V(7.2, 1.3, 0.3), BRASS, M.Metal)
				k.box(move(x + s * 3.5, 1.75, 0), V(0.3, 1.3, 5.2), BRASS, M.Metal)
				k.box(move(x, 2.4, s * 2.7), V(7.5, 0.24, 0.4), DARK, M.Metal)
				wheel(x + s * 2.3, -2.7, 1.8)
				wheel(x + s * 2.3, 2.7, 1.8)
			end
			for g = -1, 1 do -- камни на борту вместо заклёпок
				k.box(move(x + g * 2.2, 1.75, -2.86) * turn(0, 0, PI / 4), V(0.75, 0.75, 0.3), GEMS[(n * 3 + g) % #GEMS + 1], M.Neon)
			end
		end
		-- Локомотив
		k.box(move(10.4, 1, 0), V(6.6, 0.7, 4.8), DARK, M.Metal)
		k.box(move(9, 3, 0), V(3.4, 3.6, 4.4), rgb(214, 104, 66), M.Metal)
		k.box(move(9, 5, 0), V(4, 0.4, 4.9), DARK, M.Metal)
		k.box(move(9, 3.7, -2.22), V(1.9, 1.4, 0.1), LAMP, M.Neon)
		k.box(move(12.2, 2.3, 0), V(3.2, 2, 4), rgb(232, 128, 78), M.Metal)
		for g = 0, 2 do
			k.box(move(11.3 + g * 0.8, 2.3, -2.03), V(0.3, 1.3, 0.1), DARK, M.Metal)
		end
		k.tube(move(14.1, 2.5, 0), 0.7, 2, BRASS, M.Metal)
		k.tube(move(14.4, 2.5, 0), 0.3, 1.5, LAMP, M.Neon)
		k.egg(move(18.6, 2.2, 0), V(8, 2.6, 3), LAMP, M.Neon, function(t)
			return move(math.sin(t * 31) * 0.15, 0, 0)
		end).Transparency = 0.82 -- луч фонаря
		k.tube(move(12.6, 4, 0) * UP, 1.4, 0.7, BRASS, M.Metal)
		k.egg(move(12.6, 4.9, 0), V(1, 0.7, 1), GEMS[1], M.Neon)
		wheel(8.8, -2.5, 2)
		wheel(8.8, 2.5, 2)
		wheel(12.4, -2.5, 2)
		wheel(12.4, 2.5, 2)
		k.box(move(-1.3, 0.9, 0), V(1.2, 0.3, 0.5), STEEL, M.Metal)
		k.box(move(6.6, 0.9, 0), V(1.2, 0.3, 0.5), STEEL, M.Metal)
		return {
			deck = 1.3, far = 23, start = "motor", ride = "subway",
			leave = function(a)
				return move(58 * a * a, -5 * a * a, 0) * turn(0, 0, -0.12 * a)
			end,
			arrive = function(a)
				return move(-52 * (1 - a), 9 * (1 - a) * (1 - a), 0) * turn(0, 0, -0.14 * (1 - a))
			end,
		}
	end,
}
