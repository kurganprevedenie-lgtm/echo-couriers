-- Дорога из «Аула над облаками» на следующую карту (klarik9107): большая кабина канатной дороги над облаками.
-- Берёт инструменты у Travel.luau: k.box, k.tube и k.egg.
local rgb = Color3.fromRGB
local move, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local PI = math.pi
local M = Enum.Material
local FACE = turn(0, PI / 2, 0)
local RED, CREAM, STEEL, DARK, GOLD = rgb(206, 62, 60), rgb(250, 238, 212), rgb(150, 160, 178), rgb(56, 58, 74), rgb(246, 200, 104)

return {
	-- Цвет в начале и в конце дороги и что пролетает мимо: облака.
	road = { rgb(250, 186, 150), rgb(120, 176, 232), "clouds" },
	vehicle = function(k: any): any
		-- Открытая кабина: видно всех пассажиров
		k.box(move(0, 0.9, 0), V(17, 0.7, 6), DARK, M.Metal)
		for _, s in { -1, 1 } do
			k.box(move(0, 1.9, s * 2.9), V(17, 1.6, 0.35), RED, M.Metal)
			k.box(move(0, 2.8, s * 2.95), V(17.4, 0.3, 0.55), CREAM, M.Wood)
			k.box(move(s * 8.4, 1.9, 0), V(0.35, 1.6, 6), RED, M.Metal)
			for _, x in { -8.2, 8.2 } do
				k.box(move(x, 5.4, s * 2.7), V(0.35, 9, 0.35), CREAM, M.Metal)
			end
		end
		for n = -3, 3 do -- ковровый узор на борту
			k.box(move(n * 2.3, 1.9, -3.1) * turn(0, 0, PI / 4), V(1, 1, 0.12), GOLD, M.Fabric)
			k.box(move(n * 2.3, 1.9, -3.18) * turn(0, 0, PI / 4), V(0.5, 0.5, 0.12), RED, M.Fabric)
		end
		-- Крыша, фонарики и подвес к канату
		k.box(move(0, 10, 0), V(18.6, 0.6, 7), RED, M.Metal)
		k.box(move(0, 10.4, 0), V(15, 0.5, 5), CREAM, M.Metal)
		for n = -3, 3 do
			local place = move(n * 2.5, 9.1, -3.2)
			k.egg(place, V(0.7, 0.9, 0.7), if n % 2 == 0 then GOLD else rgb(255, 150, 110), M.Neon, function(t)
				return place * turn(0, 0, math.sin(t * 2.6 + n) * 0.25) * place:Inverse()
			end)
		end
		for _, s in { -1, 1 } do
			k.box(move(s * 2, 12, 0) * turn(0, 0, s * 0.5), V(0.5, 4, 0.5), DARK, M.Metal)
			local place = move(s * 1.6, 14.2, 0)
			local spin = function(t: number)
				return place * turn(0, 0, -t * 6) * place:Inverse()
			end
			k.tube(place * FACE, 0.6, 1.6, STEEL, M.Metal)
			for n = 0, 1 do
				k.box(place * turn(0, 0, n * PI / 2) * move(0, 0, -0.34), V(1.4, 0.24, 0.1), DARK, M.Metal, spin)
			end
		end
		k.box(move(0, 13.6, 0), V(5, 0.5, 0.5), DARK, M.Metal)
		k.box(move(0, 15.1, 0), V(240, 0.3, 0.3), DARK, M.Metal) -- канат
		-- Флажок
		k.box(move(-8.6, 11.8, 0), V(0.2, 3, 0.2), CREAM, M.Wood)
		for n = 0, 2 do
			local place = move(-9.4 - n * 1.1, 12.7, 0)
			k.box(place, V(1.1, 1.4 - n * 0.3, 0.12), if n % 2 == 0 then GOLD else RED, M.Fabric, function(t)
				return move(0, 0, math.sin(t * 6 - n * 1.2) * 0.2 * (n + 1))
			end)
		end
		return {
			deck = 1.3, far = 25, start = "motor", ride = "wind",
			leave = function(a)
				return move(56 * a * a, 14 * a * a, 0) * turn(0, 0, 0.05 * math.sin(a * 9))
			end,
			arrive = function(a)
				return move(-52 * (1 - a), 12 * (1 - a), 0) * turn(0, 0, 0.05 * math.sin(a * 9) * (1 - a))
			end,
		}
	end,
}
