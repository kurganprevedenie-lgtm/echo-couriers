-- Шеф Кастрюлло: медная кастрюля с кипящим супом, поварской колпак, половник и сковорода.
return function(k)
	local M, rgb = k.M, k.rgb
	local COPPER, DEEP, SHINE = rgb(236, 128, 76), rgb(168, 78, 46), rgb(255, 196, 140)
	local STEEL, DARK, WHITE, CREAM = rgb(196, 206, 222), rgb(56, 58, 76), rgb(255, 252, 246), rgb(246, 232, 208)
	local RED, GREEN, SOUP, YELLOW, SKIN = rgb(224, 58, 52), rgb(92, 176, 78), rgb(255, 160, 50), rgb(255, 214, 80), rgb(255, 206, 160)

	k.group("base", nil, 0, 0, 0) -- плита на ножках с огнём
	k.box(0, 2.6, 0, 11, 2.6, 9.6, DARK, M.Metal)
	k.box(0, 4.05, 0, 11.6, 0.5, 10.2, STEEL, M.Metal)
	k.both(function(s)
		k.both(function(e)
			k.horn({ { s * 4.4, 1.8, e * 3.8 }, { s * 5.2, 0.9, e * 4.4 }, { s * 4.8, 0.4, e * 4.8 } }, 1.2, 0.9, STEEL, M.Metal)
		end)
		for i = 0, 1 do -- ручки плиты
			k.disc(s * (2.4 + i * 2), 3, -4.95, 1.3, 0.4, CREAM)
			k.box(s * (2.4 + i * 2), 3.2, -5.2, 0.25, 0.8, 0.2, RED, nil, 0, 0, s * 20)
		end
	end)
	k.lamp(k.box(0, 2.6, -4.85, 3, 1.4, 0.3, rgb(255, 130, 40), M.Neon))
	for i = -1, 1 do
		k.box(i * 0.9, 2.6, -5.05, 0.2, 1.6, 0.2, STEEL, M.Metal)
	end
	k.ring(12, 3.9, function(i, x, z, a) -- языки пламени
		k.group("fire" .. i, "base", x, 4.2, z, { { "bob", 9, 0.25, i * 1.7 } })
		k.lamp(k.egg(x, 5, z, 1.1, 2.4, 1.1, rgb(255, 120, 30), M.Neon))
		k.egg(x * 0.96, 4.7, z * 0.96, 0.7, 1.5, 0.7, YELLOW, M.Neon)
	end)

	k.group("body", "base", 0, 5, 0, { { "sway", "z", 0.05, 2 }, { "bob", 4, 0.14 } })
	k.egg(0, 6.6, 0, 9.6, 3.4, 9.2, DEEP, M.Metal)
	k.tube(0, 9.4, 0, 10, 6.4, COPPER, M.Metal)
	k.tube(0, 12.8, 0, 10.8, 0.7, SHINE, M.Metal)
	k.tube(0, 6.6, 0, 10.2, 0.5, DEEP, M.Metal)
	k.ring(16, 5.05, function(_, x, z)
		k.ball(x, 7.4, z, 0.45, SHINE, M.Metal)
	end)
	k.both(function(s) -- ушки кастрюли
		k.horn({ { s * 4.9, 11.6, 2 }, { s * 6.6, 11.8, 1.8 }, { s * 6.6, 11.8, 3.6 }, { s * 4.4, 11.6, 3.6 } }, 0.9, 0.9, DARK)
	end)
	k.disc(0, 9, -4.7, 4.2, 0.8, DARK, M.Metal) -- окошко в суп
	k.lamp(k.disc(0, 9, -5, 3.4, 0.4, SOUP, M.Neon))
	k.group("heart", "body", 0, 9, -5, { { "beat", nil, 0.3 }, { "sway", "z", 0.5, 2.4 } })
	k.lamp(k.ball(0, 9, -5.1, 1.7, YELLOW, M.Neon))
	k.ball(0.9, 8.3, -5.2, 0.7, RED)
	k.ball(-0.9, 9.6, -5.2, 0.6, GREEN)

	k.group("apron", "body", 0, 9, -5, nil, 1) -- броня 1: фартук из разделочной доски
	k.box(0, 9.2, -5.7, 6, 5.2, 0.6, rgb(206, 150, 92), M.WoodPlanks)
	k.box(0, 6.4, -5.7, 4.6, 0.8, 0.6, rgb(180, 122, 70), M.WoodPlanks)
	k.both(function(s)
		k.box(s * 2.7, 9.2, -6.05, 0.4, 5.2, 0.2, rgb(168, 108, 60), M.Wood)
		k.stick(s * 2.5, 11.6, -5.7, s * 3.4, 13, -4, 0.35, RED)
		k.ball(s * 2.1, 11, -6.1, 0.55, STEEL, M.Metal)
	end)
	k.egg(0, 9.4, -6.15, 2.4, 2.8, 0.5, RED) -- перец на эмблеме
	k.egg(0, 10.9, -6.15, 1.4, 0.7, 0.5, GREEN)
	k.stick(-1.9, 7.6, -6.2, 1.9, 11.2, -6.2, 0.35, STEEL, M.Metal)
	k.stick(1.9, 7.6, -6.2, -1.9, 11.2, -6.2, 0.35, STEEL, M.Metal)

	k.group("soup", "body", 0, 12.6, 0, { { "spin", "y", 0.4 } }) -- суп с овощами
	k.lamp(k.tube(0, 12.9, 0, 9.4, 0.7, SOUP, M.Neon))
	k.ring(9, 4, function(i, x, z, a)
		if i % 3 == 0 then
			k.tube(x, 13.3, z, 1.5, 0.5, rgb(255, 118, 30), nil, 12, a, 10)
		elseif i % 3 == 1 then
			k.egg(x, 13.4, z, 1.5, 1.2, 1.3, YELLOW)
		else
			k.ball(x, 13.4, z, 1, GREEN)
		end
	end)

	k.group("head", "body", 0, 13.4, 0, { { "look" } })
	k.egg(0, 16.4, 0, 7.6, 6.4, 6.8, SKIN)
	k.both(function(s)
		k.eye(s * 1.6, 17.6, -3.1, 2.1, s, DEEP, 24)
		k.ball(s * 2.9, 15.7, -2.4, 1.6, rgb(255, 140, 120))
		k.ball(s * 3.8, 16.6, 0, 1.6, SKIN)
		k.horn({ { s * 0.4, 15.6, -3.9 }, { s * 1.8, 15.2, -4.1 }, { s * 3.2, 15.8, -3.7 }, { s * 4, 17, -3.4 }, { s * 3.5, 17.6, -3.4 } }, 1.1, 0.4, DEEP)
	end)
	k.ball(0, 16.5, -3.8, 1.8, rgb(255, 160, 130))
	k.egg(0, 14.5, -2.9, 3.6, 1.7, 1.6, rgb(90, 24, 36))
	k.teeth(5, 2.5, 15, -3.6, 0.55, -1)
	k.group("jaw", "head", 0, 14.4, -1, { { "jaw", nil, 0.42 } })
	k.egg(0, 13.7, -2.4, 4.4, 1.5, 2.8, SKIN)
	k.wedge(0, 13.1, -3.7, 1, 1.3, 0.9, DEEP, nil, 180)
	k.use("head")
	k.hoop(0, 13.5, 0, 3.4, 0.9, RED, M.Fabric, 14) -- платок
	k.both(function(s)
		k.wedge(s * 0.9, 12.9, -3.7, 0.6, 1.4, 1.4, RED, M.Fabric, 0, 90 * s, 0)
	end)

	k.group("hat", "head", 0, 19, 0, { { "sway", "z", 0.08, 2.2 } }, 2) -- броня 2: колпак с вилкой и ножом
	k.tube(0, 20, 0, 6.6, 2.4, WHITE, M.Fabric)
	k.tube(0, 19.1, 0, 6.9, 0.6, RED)
	k.ring(7, 2.3, function(i, x, z)
		k.ball(x, 22.4, z, 3.6, if i % 2 == 0 then WHITE else CREAM, M.Fabric)
	end)
	k.ball(0, 23.4, 0, 4.2, WHITE, M.Fabric)
	k.stick(3.4, 19.4, -1.4, 4.8, 24.6, -1, 0.4, STEEL, M.Metal)
	k.box(4.9, 25, -1, 1.4, 0.4, 0.4, STEEL, M.Metal, 0, 0, -14)
	for i = -1, 1 do
		k.stick(4.9 + i * 0.55, 25, -1, 5.2 + i * 0.55, 26.4, -1, 0.24, STEEL, M.Metal)
	end
	k.disc(0, 20.2, -3.4, 1.6, 0.3, YELLOW, M.Metal)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 5, 11, -0.4, { { "arm", nil, 2.1, s }, { "sway", "x", 0.09, 1.8, s } })
		k.ball(s * 5.4, 11, -0.6, 2.8, WHITE, M.Fabric)
		k.stick(s * 5.8, 10.8, -0.6, s * 8.4, 8, -2, 2.2, WHITE, M.Fabric)
		k.stick(s * 8.4, 8, -2, s * 8.8, 7, -3.4, 2, WHITE, M.Fabric)
		k.tube(s * 8.8, 7, -3.4, 2.6, 0.8, RED, nil, 50)
		k.group("hand" .. side, "arm" .. side, s * 8.8, 6.6, -4, { { "sway", "z", 0.14, 2.1, s } })
		k.ball(s * 8.8, 6.4, -4.4, 2.3, SKIN)
		for i = -1, 1 do
			k.egg(s * 8.8, 6.4 + i * 0.7, -5.5, 1.8, 0.75, 0.9, SKIN)
		end
	end)
	k.use("handR") -- половник
	k.stick(8.8, 4, -5, 9, 14, -5.6, 0.6, STEEL, M.Metal)
	k.egg(9, 15.2, -6.2, 3.8, 2.6, 3.8, STEEL, M.Metal)
	k.lamp(k.egg(9, 15.9, -6.2, 3.1, 1.6, 3.1, SOUP, M.Neon))
	k.ball(9.6, 16.6, -6.6, 1, GREEN)
	k.use("handL") -- сковорода с яичницей
	k.stick(-8.8, 5, -5, -9, 10, -5.2, 0.8, DARK)
	k.disc(-9.2, 13, -5.4, 6, 0.8, DARK, M.Metal)
	k.disc(-9.2, 13, -5.9, 5, 0.3, rgb(84, 88, 110), M.Metal)
	k.egg(-9.4, 13.1, -6.1, 3.6, 3.1, 0.5, WHITE)
	k.ball(-9.2, 13.3, -6.2, 1.3, YELLOW)
end
