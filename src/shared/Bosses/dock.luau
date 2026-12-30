-- Кран Магнус: портовый кран на гусеницах, вместо рук магнит и клешня, в животе печка, на голове кабина с фуражкой.
return function(k)
	local M, rgb = k.M, k.rgb
	local ORANGE, DARK, STEEL, SHINE = rgb(255, 150, 40), rgb(52, 58, 78), rgb(136, 148, 172), rgb(206, 216, 232)
	local BLACK, YELLOW, RED, TEAL, GLASS = rgb(30, 32, 44), rgb(255, 208, 60), rgb(226, 62, 50), rgb(46, 158, 168), rgb(150, 226, 255)
	local CREAM = rgb(250, 236, 206)

	k.group("base", nil, 0, 0, 0)
	k.both(function(s) -- гусеницы
		k.box(s * 5, 1.9, 0, 2.6, 2.4, 9, BLACK, M.Slate)
		k.both(function(e)
			k.tube(s * 5, 1.9, e * 4.5, 3.7, 2.6, BLACK, M.Slate, 0, 0, 90)
			k.tube(s * 5, 1.9, e * 4.5, 2.2, 3, STEEL, M.Metal, 0, 0, 90)
			k.tube(s * 5, 1.9, e * 4.5, 0.9, 3.3, YELLOW, nil, 0, 0, 90)
		end)
		for i = -1, 1 do
			k.tube(s * 5, 1.3, i * 1.9, 1.5, 2.9, STEEL, M.Metal, 0, 0, 90)
		end
		for i = -4, 4 do -- траки
			k.box(s * 5, 3.75, i * 1.1, 2.8, 0.35, 0.62, STEEL, M.Metal)
			k.box(s * 5, 0.12, i * 1.1, 2.8, 0.3, 0.62, STEEL, M.Metal)
		end
		k.box(s * 5, 4.15, 0, 3.1, 0.5, 8, ORANGE)
		for i = -3, 3 do
			k.box(s * 6.6, 4.15, i * 1.15, 0.14, 0.42, 0.55, if i % 2 == 0 then BLACK else YELLOW)
		end
	end)
	k.box(0, 3, 0, 8, 2, 6.5, DARK, M.DiamondPlate)
	k.tube(0, 4.4, 0, 6.6, 1.2, STEEL, M.Metal)
	k.ring(12, 3, function(_, x, z)
		k.ball(x, 4.9, z, 0.5, SHINE, M.Metal)
	end)

	k.group("body", "base", 0, 5, 0, { { "sway", "y", 0.05, 0.9 }, { "bob", 1.6, 0.12 } })
	k.tube(0, 5.6, 0, 5.4, 1, DARK)
	k.box(0, 9.4, 0.4, 9, 6.8, 7, ORANGE)
	k.box(0, 9.4, 0.4, 9.3, 0.7, 7.3, DARK)
	k.both(function(s)
		k.tube(s * 4.5, 9.4, -3.1, 1.3, 6.8, ORANGE)
		k.tube(s * 4.5, 9.4, 3.9, 1.3, 6.8, ORANGE)
		for y = 0, 1 do
			k.ball(s * 3.9, 7 + y * 4.9, -3.2, 0.5, SHINE, M.Metal)
		end
		k.box(s * 4.7, 8.6, 0.4, 0.5, 2.6, 3.6, DARK) -- решётки сбоку
		for i = -1, 1 do
			k.box(s * 5, 8.6 + i * 0.8, 0.4, 0.3, 0.3, 3.2, STEEL, M.Metal)
		end
	end)
	k.box(0, 6.3, -3.15, 8.6, 0.8, 0.3, BLACK)
	for i = -4, 4 do
		k.box(i * 0.95, 6.3, -3.33, 0.5, 0.84, 0.12, YELLOW, nil, 0, 0, 28)
	end
	-- сзади двигатель и трубы
	k.box(0, 9, 4.9, 6, 4.6, 2.6, DARK, M.DiamondPlate)
	for i = -1, 1 do
		k.tube(i * 1.8, 13, 5, 1, 4.6, STEEL, M.Metal)
		k.tube(i * 1.8, 15.3, 5, 1.35, 0.5, BLACK)
		k.hoop(i * 1.8, 11.8, 5, 0.55, 0.16, YELLOW, nil, 8)
	end
	-- печка в животе открывается под бронёй
	k.disc(0, 9.3, -3.1, 4.5, 0.5, DARK, M.Metal)
	k.lamp(k.disc(0, 9.3, -3.3, 3.6, 0.3, rgb(255, 120, 30), M.Neon))
	k.group("heart", "body", 0, 9.3, -3.3, { { "beat", nil, 0.35 } })
	k.lamp(k.ball(0, 9.3, -3.4, 1.9, rgb(255, 220, 90), M.Neon))
	k.hoop(0, 9.3, -3.7, 1.35, 0.22, BLACK, M.Metal, 10, true)
	for i = -1, 1 do
		k.box(i * 0.85, 9.3, -4, 0.2, 3.4, 0.2, BLACK, M.Metal)
	end

	k.group("plate", "body", 0, 9.3, -3.6, nil, 1) -- броня 1: дверь с эмблемой
	k.disc(0, 9.3, -4.3, 5.2, 0.5, TEAL, M.Metal)
	k.disc(0, 9.3, -4.6, 4, 0.3, CREAM)
	k.ring(10, 2.25, function(_, x, z)
		k.ball(x, 9.3 + z, -4.6, 0.42, SHINE, M.Metal)
	end)
	k.hoop(0, 9.9, -4.85, 0.85, 0.5, RED, nil, 8, true) -- магнит на эмблеме
	k.box(0, 8.8, -4.8, 2.6, 1.3, 0.3, CREAM)
	k.both(function(s)
		k.box(s * 0.85, 9, -4.9, 0.5, 1.5, 0.4, RED)
		k.box(s * 0.85, 8.2, -4.9, 0.52, 0.45, 0.44, SHINE, M.Metal)
	end)

	k.group("head", "body", 0, 13, 0, { { "look" } })
	k.tube(0, 13.2, 0, 3.2, 1.2, STEEL, M.Metal)
	k.box(0, 16.6, 0, 7, 5.4, 6, YELLOW)
	k.both(function(s)
		k.tube(s * 3.5, 16.6, -2.7, 0.9, 5.4, YELLOW)
		k.box(s * 3.6, 16.9, 0.3, 0.3, 2.8, 3.4, GLASS, M.Glass)
		k.box(s * 3.75, 16.9, 0.3, 0.2, 3.1, 0.3, DARK)
		k.tube(s * 4.1, 15.3, 1.4, 1.8, 0.9, DARK, nil, 0, 0, 90) -- уши-динамики
		k.tube(s * 4.6, 15.3, 1.4, 1.1, 0.3, STEEL, M.Metal, 0, 0, 90)
	end)
	k.box(0, 17.4, -3.05, 6.4, 2.9, 0.4, DARK)
	k.both(function(s)
		k.eye(s * 1.55, 17.4, -3.25, 2.3, s, BLACK, 22)
		k.ball(s * 2.95, 15.3, -3, 0.9, rgb(255, 140, 90))
	end)
	k.box(0, 14.9, -3.1, 5, 1.5, 0.5, BLACK)
	k.teeth(7, 4.2, 15.4, -3.3, 0.65, -1, SHINE)
	k.group("jaw", "head", 0, 14.6, -1, { { "jaw", nil, 0.42 } })
	k.box(0, 13.8, -2, 5.8, 1.1, 3.4, STEEL, M.Metal)
	k.teeth(6, 3.8, 14.3, -3.5, 0.65, 1, SHINE)
	k.box(0, 13.8, -3.75, 5.9, 0.5, 0.2, ORANGE)
	k.both(function(s)
		k.tube(s * 2.95, 14, -0.9, 1, 0.5, DARK, nil, 0, 0, 90)
	end)

	k.group("cap", "head", 0, 19.2, 0, { { "sway", "z", 0.04, 2.1 } }, 2) -- броня 2: фуражка с маяками
	k.tube(0, 19.7, 0, 7.4, 1.2, DARK)
	k.tube(0, 20.8, 0, 8.4, 1.2, TEAL)
	k.egg(0, 21.3, 0, 8.2, 1.6, 8.2, TEAL)
	k.box(0, 19.4, -4.2, 5.2, 0.4, 2.2, BLACK, nil, 14)
	k.disc(0, 20.6, -4.3, 1.7, 0.4, YELLOW, M.Metal)
	k.hoop(0, 20.6, -4.6, 0.45, 0.2, DARK, nil, 6, true)
	k.box(0, 19.75, -3.72, 5.6, 0.28, 0.2, YELLOW)
	k.both(function(s)
		k.tube(s * 2.6, 22.2, 0.6, 1.2, 0.5, DARK)
		k.lamp(k.egg(s * 2.6, 22.9, 0.6, 1.2, 1.6, 1.2, RED, M.Neon))
	end)
	k.group("siren", "cap", 0, 22, 0.6, { { "spin", "y", 7 } })
	k.both(function(s)
		k.box(s * 0.8, 22.7, 0.6, 0.9, 0.9, 0.3, rgb(255, 236, 150), M.Neon)
	end)
	k.tube(0, 22.6, 0.6, 0.5, 1.2, DARK)

	-- Правая рука: стрела с огромным магнитом
	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 5.4, 11.4, 0, { { "arm", nil, 2.1, s }, { "sway", "x", 0.07, 1.3, s } })
		k.ball(s * 5.8, 11.4, 0, 3.3, DARK)
		k.tube(s * 5.8, 11.4, 0, 2, 3.6, STEEL, M.Metal, 0, 0, 90)
		k.ball(s * 7.5, 11.4, 0, 1, YELLOW)
		k.both(function(e) -- ферма стрелы
			k.stick(s * 6.3 + e * 0.7, 11.2, -0.5, s * 8.4 + e * 0.6, 6.8, -2.6, 0.5, ORANGE)
			k.stick(s * 6.3 + e * 0.7, 11.2, 0.9, s * 8.4 + e * 0.6, 6.8, -1.2, 0.5, ORANGE)
		end)
		for i = 0, 3 do
			local u, w = i / 4, (i + 1) / 4
			local x0, y0, z0 = s * (6.3 + 2.1 * u), 11.2 - 4.4 * u, 0.2 - 2.1 * u
			k.stick(x0 - 0.7, y0, z0 - 0.7, s * (6.3 + 2.1 * w) + 0.7, 11.2 - 4.4 * w, -0.5 - 2.1 * w, 0.26, STEEL, M.Metal)
		end
		k.group("hand" .. side, "arm" .. side, s * 8.4, 6.8, -1.9, { { "sway", "z", 0.12, 1.9, s } })
		k.ball(s * 8.4, 6.8, -1.9, 2, DARK)
		k.tube(s * 8.4, 5.7, -1.9, 0.8, 1.6, STEEL, M.Metal)
	end)
	k.use("handR")
	k.tube(8.4, 4.8, -1.9, 5, 1, RED)
	k.tube(8.4, 4.1, -1.9, 5.4, 0.6, DARK, M.Metal)
	k.tube(8.4, 3.7, -1.9, 4.4, 0.4, SHINE, M.Metal)
	k.lamp(k.tube(8.4, 3.45, -1.9, 2.4, 0.2, rgb(110, 220, 255), M.Neon))
	k.ring(8, 2.5, function(_, x, z)
		k.ball(8.4 + x, 4.8, -1.9 + z, 0.5, YELLOW, M.Metal)
	end)
	k.use("handL")
	k.tube(-8.4, 4.9, -1.9, 2.4, 0.9, YELLOW)
	k.ring(3, 1, function(i, x, z, a) -- клешня
		local dx, dz = x, z
		k.stick(-8.4 + dx, 4.7, -1.9 + dz, -8.4 + dx * 2.6, 3.4, -1.9 + dz * 2.6, 0.8, STEEL, M.Metal)
		k.ball(-8.4 + dx * 2.6, 3.4, -1.9 + dz * 2.6, 0.95, DARK)
		k.stick(-8.4 + dx * 2.6, 3.4, -1.9 + dz * 2.6, -8.4 + dx * 1.2, 1.7, -1.9 + dz * 1.2, 0.7, SHINE, M.Metal)
	end, 60)
	-- антенна с флажком
	k.group("flag", "body", -3.6, 13, 3.6, { { "sway", "x", 0.12, 2.6 } })
	k.stick(-3.6, 12.8, 3.6, -4.4, 19.5, 4.6, 0.26, SHINE, M.Metal)
	k.wedge(-4.4, 18.7, 5.7, 0.16, 1.5, 2.2, RED, M.Fabric, 0, 180)
	k.ball(-4.4, 19.6, 4.6, 0.6, YELLOW, M.Neon)
end
