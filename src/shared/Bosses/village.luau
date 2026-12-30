-- Пугало Гром: тыквенная голова со свечой внутри, соломенные руки-вилы, вороны на плечах и плащ из лоскутов.
return function(k)
	local M, rgb = k.M, k.rgb
	local STRAW, GOLD, WOOD, DARK = rgb(240, 204, 104), rgb(214, 160, 60), rgb(134, 88, 54), rgb(84, 54, 40)
	local ORANGE, RUST, FIRE = rgb(255, 138, 36), rgb(216, 96, 24), rgb(255, 220, 80)
	local BLUE, RED, PATCH, GREEN, BLACK = rgb(66, 104, 168), rgb(204, 62, 58), rgb(236, 200, 150), rgb(98, 150, 70), rgb(36, 32, 48)

	local function straw(x, y, z, n, long, spread) -- пучок соломы вниз
		for i = 1, n do
			local a = i * 2 * math.pi / n
			k.stick(x + math.sin(a) * 0.5, y, z + math.cos(a) * 0.5, x + math.sin(a) * spread, y - long * (0.8 + (i % 3) * 0.15), z + math.cos(a) * spread, 0.42, if i % 2 == 0 then STRAW else GOLD)
		end
	end
	k.group("base", nil, 0, 0, 0)
	k.egg(0, 0.7, 0, 11, 2.2, 10, rgb(106, 74, 50), M.Ground)
	k.tube(0, 3, 0.6, 1.6, 6, WOOD, M.Wood)
	k.ring(9, 4.6, function(i, x, z, a) -- тыквы и колосья вокруг кочки
		if i % 3 == 0 then
			k.egg(x, 1.6, z, 2.4, 1.9, 2.4, ORANGE)
			k.egg(x, 1.6, z, 1.2, 2, 2.5, RUST, nil, 0, a)
			k.tube(x, 2.7, z, 0.4, 0.8, GREEN, nil, 0, 0, 16)
		else
			k.stick(x, 1, z, x * 1.15, 4, z * 1.15, 0.24, GOLD)
			k.egg(x * 1.17, 4.4, z * 1.17, 0.7, 1.7, 0.7, STRAW)
		end
	end)
	k.horn({ { 2.4, 1.2, -4 }, { 4.6, 0.7, -5.4 }, { 6.6, 1, -4.6 }, { 7.6, 0.6, -2.6 } }, 0.5, 0.3, GREEN)
	k.both(function(s) -- ноги-ходули
		k.group("leg" .. s, "base", s * 1.7, 6.4, 0, { { "sway", "x", 0.06, 1.8, s * 1.5 } })
		k.stick(s * 1.7, 6.6, 0, s * 2.6, 1.6, -0.6, 1.3, BLUE, M.Fabric)
		k.box(s * 2.2, 3.8, -1.05, 1.1, 1.1, 0.4, PATCH, M.Fabric, 0, 0, 12)
		k.egg(s * 2.7, 1.4, -1.4, 2.2, 1.6, 3.8, DARK)
		straw(s * 2.5, 2.8, -0.6, 7, 1.1, 1.2)
	end)

	k.group("body", "base", 0, 6, 0, { { "sway", "z", 0.07, 1.3 }, { "sway", "x", 0.03, 1.9 } })
	k.egg(0, 9.4, 0, 7.6, 8.4, 5.8, BLUE, M.Fabric)
	k.egg(0, 6.6, 0, 6.4, 3.4, 5.2, BLUE, M.Fabric)
	k.tube(0, 13.3, 0, 3, 1, STRAW)
	k.hoop(0, 6.6, 0, 3, 0.55, WOOD, nil, 14) -- верёвка-пояс
	k.stick(0.6, 6.4, -3, 1.2, 4.6, -3.2, 0.4, WOOD)
	k.stick(0.3, 6.4, -3, -0.4, 4.4, -3.2, 0.4, WOOD)
	for i, q in { { -2.4, 8, 14, RED }, { 2.6, 10.4, -12, GREEN }, { 2.1, 7.2, 20, PATCH }, { -2.6, 11, -16, PATCH } } do
		k.box(q[1], q[2], -2.6 + math.abs(q[1]) * 0.12, 1.7, 1.7, 0.5, q[4] :: any, M.Fabric, 0, -q[1] * 9, q[3])
		k.both(function(s)
			k.box(q[1] + s * 0.95, q[2], -2.9 + math.abs(q[1]) * 0.12, 0.5, 0.14, 0.2, BLACK, nil, 0, 0, q[3])
		end)
	end
	k.lamp(k.egg(0, 9.8, -2.8, 2.6, 2.8, 1, rgb(255, 170, 40), M.Neon))
	k.group("heart", "body", 0, 9.8, -3, { { "beat", nil, 0.35 } })
	k.lamp(k.ball(0, 9.8, -3.2, 1.5, FIRE, M.Neon))
	k.box(0, 9.8, -3.6, 0.2, 2.6, 0.25, WOOD, M.Wood, 0, 0, 24)
	k.box(0, 9.8, -3.6, 0.2, 2.6, 0.25, WOOD, M.Wood, 0, 0, -24)

	k.group("vest", "body", 0, 10, -3, nil, 1) -- броня 1: деревянный щит из забора с подковой
	for i = -2, 2 do
		k.box(i * 1.3, 9.7 + (if i % 2 == 0 then 0.3 else 0), -4, 1.15, 5, 0.5, if i % 2 == 0 then WOOD else rgb(158, 108, 66), M.WoodPlanks, 0, 0, i * 1.5)
		k.wedge(i * 1.3, 12.5 + (if i % 2 == 0 then 0.3 else 0), -4, 1.15, 0.8, 0.5, if i % 2 == 0 then WOOD else rgb(158, 108, 66), M.WoodPlanks)
	end
	k.both(function(e)
		k.box(0, 9.7 + e * 1.5, -4.35, 6.6, 0.6, 0.3, DARK, M.Wood)
		for i = -2, 2 do
			k.ball(i * 1.3, 9.7 + e * 1.5, -4.55, 0.3, rgb(200, 204, 216), M.Metal)
		end
	end)
	k.horn({ { -0.8, 8.8, -4.7 }, { -1, 9.9, -4.7 }, { 0, 10.8, -4.7 }, { 1, 9.9, -4.7 }, { 0.8, 8.8, -4.7 } }, 0.5, 0.5, rgb(200, 204, 216), M.Metal)

	k.group("cape", "body", 0, 13, 2, { { "sway", "x", 0.09, 1.5 } })
	for i = -3, 3 do -- рваный плащ
		k.box(i * 1.6, 8 + math.abs(i) * 0.2, 3.1 - math.abs(i) * 0.3, 1.75, 9.6 - (i % 3) * 0.9, 0.35, if i % 2 == 0 then RED else rgb(164, 42, 52), M.Fabric, -8, -i * 5, i * 5)
	end
	k.use("body")
	k.ring(10, 1, function(i, x, z) -- соломенный воротник
		k.stick(x * 1.2, 13.4, z * 1.2, x * 3.2, 12.6 - i % 2 * 0.5, z * 2.8, 0.55, if i % 2 == 0 then STRAW else GOLD)
	end)

	k.group("head", "body", 0, 13.6, 0, { { "look" } })
	k.egg(0, 17.2, 0, 7, 6.4, 6.6, ORANGE)
	for i = 0, 5 do -- дольки тыквы
		local a = i * 30 - 75
		k.egg(math.sin(math.rad(a)) * 1.5, 17.2, 0.3, 4.6, 6.7, 6.4, if i % 2 == 0 then RUST else ORANGE, nil, 0, a)
	end
	k.egg(0, 16.9, -1.4, 6.6, 5.8, 4.6, ORANGE)
	k.lamp(k.egg(0, 15.5, -3.2, 5, 2, 1.3, FIRE, M.Neon)) -- рот со свечой
	k.both(function(s)
		k.eye(s * 1.65, 18.1, -3.3, 2.2, s, DARK, 26)
	end)
	k.wedge(0, 16.9, -3.9, 0.8, 0.9, 0.7, DARK, nil, 0, 180)
	for i = -2, 2 do
		k.box(i * 1.05, 16.2 - math.abs(i) * 0.05, -3.8 + math.abs(i) * 0.12, 0.7, 0.7, 0.6, ORANGE, nil, 0, 0, 45)
	end
	k.group("jaw", "head", 0, 15.2, -0.6, { { "jaw", nil, 0.4 } })
	k.egg(0, 14.5, -1.3, 5.6, 1.7, 4.8, RUST)
	for i = -1, 1 do
		k.box(i * 1.3, 15.1, -3.5, 0.75, 0.75, 0.5, ORANGE, nil, 0, 0, 45)
	end
	k.group("hat", "head", 0, 20, 0, { { "sway", "z", 0.06, 1.7 } }, 2) -- броня 2: дырявая шляпа с гнездом
	k.tube(0, 20.2, 0, 11, 0.5, DARK, nil, 0, 0, 4)
	k.tube(0, 21.4, 0, 6, 2.2, rgb(104, 68, 48), nil, 0, 0, 4)
	k.tube(0.3, 23.3, 0.3, 4.6, 2.2, DARK, nil, 6, 0, 10)
	k.egg(0.8, 25, 0.8, 3, 2.6, 2.8, rgb(104, 68, 48), nil, 0, 0, 24)
	k.hoop(0, 21, 0, 3.05, 0.6, RED, M.Fabric, 14)
	k.box(-2, 22.4, -2, 1.5, 1.5, 0.3, PATCH, M.Fabric, 0, 40, 10)
	k.horn({ { 2.8, 21.2, -1.4 }, { 4.2, 23, -1.6 }, { 4.6, 25.2, -0.8 } }, 0.9, 0.4, rgb(244, 244, 250), nil, BLACK)
	k.ring(7, 4.6, function(i, x, z)
		k.stick(x, 20.2, z, x * 1.25, 19.2, z * 1.25, 0.35, if i % 2 == 0 then STRAW else GOLD)
	end)
	k.ball(-3.4, 21, -2.6, 1.2, RED) -- яблоко
	k.use("head")
	k.both(function(s)
		straw(s * 2.8, 19.8, 0.4, 5, 2.6, 0.9)
	end)

	-- Ворона: сидит, крутит головой
	local function crow(name, parent, x, y, z, s, phase)
		k.group(name, parent, x, y, z, { { "sway", "y", 0.5, 1.3, phase }, { "bob", 4, 0.12, phase } })
		k.egg(x, y + 0.9 * s, z, 1.5 * s, 1.6 * s, 2.4 * s, BLACK, nil, -16)
		k.ball(x, y + 2 * s, z - 1 * s, 1.3 * s, BLACK)
		k.stick(x, y + 1.9 * s, z - 1.5 * s, x, y + 1.7 * s, z - 2.5 * s, 0.4 * s, GOLD)
		k.both(function(e)
			k.ball(x + e * 0.45 * s, y + 2.25 * s, z - 1.45 * s, 0.4 * s, FIRE, M.Neon)
			k.egg(x + e * 0.8 * s, y + 1 * s, z + 0.3 * s, 0.4 * s, 1.2 * s, 2.1 * s, rgb(58, 54, 80))
			k.stick(x + e * 0.3 * s, y + 0.2 * s, z, x + e * 0.3 * s, y - 0.3 * s, z, 0.2 * s, GOLD)
		end)
		k.box(x, y + 0.6 * s, z + 1.5 * s, 0.9 * s, 0.2 * s, 1.4 * s, BLACK, nil, -20)
	end
	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 3.4, 12, 0, { { "arm", nil, 1.9, s }, { "sway", "z", 0.07, 1.6, s } })
		k.stick(s * 2.8, 12.2, 0, s * 7.4, 12.6, -0.6, 2.3, BLUE, M.Fabric)
		k.box(s * 5.2, 12.5, -1.1, 1.3, 1.3, 0.5, if s > 0 then RED else GREEN, M.Fabric, 0, 0, 14)
		k.stick(s * 7.4, 12.6, -0.6, s * 9, 9, -2.6, 1.7, BLUE, M.Fabric)
		crow("crow" .. side, "arm" .. side, s * 6.2, 14.1, -0.2, if s > 0 then 1.15 else 0.9, s)
		k.group("hand" .. side, "arm" .. side, s * 9, 9, -2.6, { { "sway", "z", 0.13, 2, s } })
		k.hoop(s * 9.1, 8.8, -2.7, 0.9, 0.4, WOOD, nil, 8)
		straw(s * 9.2, 8.8, -2.8, 9, 2.4, 1.7)
	end)
	k.use("handR") -- вилы
	k.stick(9.4, 2.4, -3.4, 9.4, 15.6, -3.4, 0.55, WOOD, M.Wood)
	k.box(9.4, 15.8, -3.4, 3.6, 0.6, 0.6, rgb(130, 138, 156), M.Metal)
	for i = -1, 1 do
		k.stick(9.4 + i * 1.5, 15.8, -3.4, 9.4 + i * 1.5, 19.4, -3.7, 0.45, rgb(206, 214, 230), M.Metal)
	end
	k.use("handL") -- фонарь
	k.stick(-9.2, 8, -3, -9.2, 5.6, -3.4, 0.25, DARK, M.Metal)
	k.tube(-9.2, 5.5, -3.4, 2, 0.4, DARK, M.Metal)
	k.lamp(k.tube(-9.2, 4.4, -3.4, 1.5, 1.9, FIRE, M.Neon))
	k.tube(-9.2, 3.3, -3.4, 2, 0.4, DARK, M.Metal)
	k.ring(4, 0.85, function(_, x, z)
		k.stick(-9.2 + x, 5.4, -3.4 + z, -9.2 + x, 3.4, -3.4 + z, 0.2, DARK, M.Metal)
	end, 45)
end
