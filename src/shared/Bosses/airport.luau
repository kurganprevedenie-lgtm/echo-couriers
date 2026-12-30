-- Кондор Форсаж: пассажирский самолёт, который решил, что он птица. Турбины, крылья-перья, лапы-шасси.
return function(k)
	local M, rgb = k.M, k.rgb
	local WHITE, GREY, STEEL, DARK = rgb(246, 248, 255), rgb(188, 200, 220), rgb(130, 142, 168), rgb(44, 50, 72)
	local RED, ORANGE, BLUE, SKY, FIRE = rgb(236, 68, 58), rgb(255, 150, 48), rgb(44, 104, 200), rgb(140, 220, 255), rgb(90, 200, 255)

	k.group("base", nil, 0, 0, 0)
	k.both(function(s) -- лапы-шасси
		k.group("leg" .. s, "base", s * 2.6, 6, 0.6, { { "sway", "x", 0.05, 1.7, s * 1.5 } })
		k.stick(s * 2.2, 7, 1, s * 3, 3.4, 1.6, 1.4, ORANGE)
		k.stick(s * 3, 3.4, 1.6, s * 3.2, 1.2, 0, 1.1, STEEL, M.Metal)
		k.ball(s * 3, 3.4, 1.6, 1.7, DARK)
		k.both(function(e)
			k.tube(s * 3.2 + e * 1, 1.4, 0, 2.8, 1, DARK, M.Slate, 0, 0, 90)
			k.tube(s * 3.2 + e * 1.2, 1.4, 0, 1.4, 0.9, WHITE, M.Metal, 0, 0, 90)
		end)
		for i = -1, 1 do -- когти
			k.horn({ { s * 3.2 + i * 0.9, 1.3, -1.4 }, { s * 3.2 + i * 1.5, 1, -2.9 }, { s * 3.2 + i * 1.6, 0.3, -3.6 } }, 0.8, 0.35, ORANGE)
		end
	end)

	k.group("body", "base", 0, 7, 0, { { "bob", 2, 0.32 }, { "sway", "z", 0.05, 1.3 } })
	k.egg(0, 9.4, 1, 8.6, 9.6, 10.6, WHITE)
	k.egg(0, 9, -1.4, 7.2, 8, 7, rgb(255, 236, 214))
	k.hoop(0, 10.4, 1, 4.35, 0.5, BLUE, nil, 18)
	k.hoop(0, 9.6, 1, 4.4, 0.35, RED, nil, 18)
	k.both(function(s)
		for i = -1, 2 do -- иллюминаторы
			k.egg(s * (4.1 - math.abs(i - 0.5) * 0.25), 11.4, 1 + i * 1.5, 0.6, 1.1, 0.9, SKY, M.Neon)
		end
	end)
	k.disc(0, 9, -4.6, 4.4, 0.8, DARK, M.Metal) -- турбина-сердце
	k.lamp(k.disc(0, 9, -4.9, 3.4, 0.3, FIRE, M.Neon))
	k.group("heart", "body", 0, 9, -5, { { "spin", "z", 6 } })
	for i = 0, 3 do
		k.box(0, 9, -5.1, 0.6, 3.6, 0.2, WHITE, M.Metal, 0, 24, i * 45)
	end
	k.lamp(k.ball(0, 9, -5.3, 1.1, ORANGE, M.Neon))
	k.group("plate", "body", 0, 9, -5, nil, 1) -- броня 1: кожух турбины с крыльями пилота
	k.hoop(0, 9, -5.4, 2.5, 0.9, STEEL, M.Metal, 14, true)
	k.disc(0, 9, -5.5, 4.4, 0.4, BLUE, M.Metal)
	k.ball(0, 9, -5.8, 1.6, rgb(255, 208, 80), M.Metal)
	k.both(function(s)
		for i = 0, 2 do
			k.egg(s * (1.8 + i * 0.3), 9.7 - i * 0.7, -5.9, 3 - i * 0.6, 0.6, 0.4, rgb(255, 208, 80), M.Metal, 0, 0, s * (18 - i * 10))
		end
	end)
	k.group("tail", "body", 0, 10, 6, { { "sway", "x", 0.08, 1.8 }, { "sway", "y", 0.08, 1.3 } })
	k.stick(0, 10, 5, 0, 12, 8.6, 3.2, WHITE)
	k.box(0, 15.4, 9.4, 0.8, 6, 3.6, RED, nil, 18)
	k.box(0, 15.4, 9.4, 0.9, 1.2, 3.7, WHITE, nil, 18)
	for i = -2, 2 do
		k.egg(i * 1.8, 11.6 + math.abs(i) * 0.3, 10.6 - math.abs(i) * 0.4, 1.6, 0.5, 5, if i % 2 == 0 then BLUE else RED, nil, 18, -i * 16)
	end

	k.group("neck", "body", 0, 13, -1.4, { { "sway", "x", 0.06, 1.6 } })
	k.stick(0, 12.4, -1, 0, 16, -2.6, 3.6, WHITE)
	k.ring(11, 2.3, function(i, x, z) -- пуховый воротник
		k.ball(x, 13.4, -1.3 + z, 1.7, if i % 2 == 0 then WHITE else GREY)
	end)
	k.group("head", "neck", 0, 16.4, -2.6, { { "look" } })
	k.egg(0, 18.6, -2.8, 6.8, 6.2, 6.8, WHITE)
	k.box(0, 19.6, -5.4, 5.2, 0.3, 1.2, DARK)
	k.both(function(s)
		k.eye(s * 1.6, 19.2, -5.5, 2.1, s, RED, 26)
		k.egg(s * 2.9, 17.2, -4.8, 1.3, 0.9, 0.8, rgb(255, 140, 120))
		k.egg(s * 3.2, 18.6, -2.6, 0.8, 3.4, 3, BLUE)
	end)
	k.horn({ { 0, 17.8, -5.6 }, { 0, 17.4, -7.8 }, { 0, 16.4, -9.2 }, { 0, 15.3, -9.4 } }, 2.4, 0.7, ORANGE)
	k.both(function(s)
		k.egg(s * 0.75, 18.4, -6.9, 0.3, 0.4, 0.8, DARK)
	end)
	k.group("jaw", "head", 0, 16.6, -4.6, { { "jaw", nil, 0.5 } })
	k.horn({ { 0, 16.2, -5 }, { 0, 15.6, -6.8 }, { 0, 15.3, -7.8 } }, 1.7, 0.8, rgb(232, 110, 40))
	k.egg(0, 16.3, -6.2, 1, 0.4, 2, RED)
	k.group("cap", "head", 0, 21, -2.8, { { "sway", "z", 0.05, 2.1 } }, 2) -- броня 2: шлем лётчика с очками и гребнем
	k.egg(0, 20.6, -2.4, 7, 3.6, 6.6, rgb(124, 78, 52))
	k.both(function(s)
		k.hoop(s * 1.5, 21.4, -5.2, 1.15, 0.45, rgb(255, 208, 80), M.Metal, 10, true)
		k.disc(s * 1.5, 21.4, -5.1, 2, 0.3, SKY, M.Glass)
		k.egg(s * 3.4, 18.4, -1.6, 0.9, 4, 2.4, rgb(124, 78, 52))
	end)
	for i = 0, 4 do -- гребень из закрылков
		k.box(0, 22.8 + math.sin(i * 0.8) * 0.9, -4 + i * 1.3, 0.6, 3 - i * 0.2, 1.3, if i % 2 == 0 then RED else ORANGE, nil, 24 + i * 12)
	end

	k.both(function(s) -- крылья с перьями-закрылками и турбинами
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 3.8, 12, 0.6, { { "arm", nil, 0.6, s }, { "sway", "z", 0.16 * s, 2, 0 } })
		k.box(s * 6.6, 12.8, 0.4, 6.4, 0.9, 4, WHITE, nil, 0, -s * 8, s * 14)
		k.box(s * 6.6, 13, -1.8, 6.4, 1, 0.7, RED, nil, 0, -s * 8, s * 14)
		for i = 0, 3 do
			k.egg(s * (4.6 + i * 1.5), 12 + i * 0.36, 3, 1.7, 0.5, 4.2, if i % 2 == 0 then BLUE else GREY, nil, -14, s * 6)
		end
		k.tube(s * 6.4, 11, -0.6, 2.9, 4.4, STEEL, M.Metal, 90) -- турбина
		k.disc(s * 6.4, 11, -2.9, 3.1, 0.5, WHITE, M.Metal)
		k.disc(s * 6.4, 11, -3.05, 2.4, 0.4, DARK, M.Metal)
		k.lamp(k.disc(s * 6.4, 11, 1.8, 2.1, 0.5, ORANGE, M.Neon))
		k.group("fan" .. side, "arm" .. side, s * 6.4, 11, -3.2, { { "spin", "z", 11 * s } })
		for i = 0, 2 do
			k.box(s * 6.4, 11, -3.3, 0.45, 2.3, 0.2, GREY, M.Metal, 0, 24, i * 60)
		end
		k.ball(s * 6.4, 11, -3.4, 0.8, RED)
		k.group("hand" .. side, "arm" .. side, s * 9.6, 13.6, 0.2, { { "sway", "z", 0.22 * s, 2, -0.8 } })
		k.box(s * 11.6, 14.6, 0.4, 4.6, 0.7, 3, WHITE, nil, 0, -s * 14, s * 28)
		for i = 0, 4 do -- маховые перья
			k.egg(s * (11 + i * 0.95), 14.4 + i * 0.5, 2.6 - i * 0.5, 1.5, 0.45, 5, if i % 2 == 0 then RED else BLUE, nil, -10, s * (16 + i * 17), 0)
		end
		k.lamp(k.ball(s * 13.8, 15.8, -0.4, 0.9, if s > 0 then rgb(80, 255, 140) else rgb(255, 70, 70), M.Neon))
	end)
end
