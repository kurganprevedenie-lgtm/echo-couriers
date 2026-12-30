-- Царь-Самовар: золотой самовар в шапке-куполе, с усами из пара, баранками на груди и чайником на макушке.
return function(k)
	local M, rgb = k.M, k.rgb
	local GOLD, DEEP, LIGHT = rgb(255, 196, 64), rgb(214, 140, 36), rgb(255, 228, 140)
	local RED, WINE, BLUE, WHITE, BLACK = rgb(222, 48, 48), rgb(140, 24, 40), rgb(48, 98, 204), rgb(255, 250, 240), rgb(34, 28, 36)
	local GREEN, BUN, STEAM = rgb(56, 160, 96), rgb(222, 158, 88), rgb(240, 246, 255)
	-- цветок хохломы из трёх лепестков
	local function flower(x, y, z, s, color)
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			k.egg(x + math.sin(a) * 0.5 * s, y + math.cos(a) * 0.5 * s, z, 0.62 * s, 0.62 * s, 0.3, color)
		end
		k.ball(x, y, z - 0.1, 0.5 * s, LIGHT)
	end

	k.group("base", nil, 0, 0, 0)
	k.box(0, 1.9, 0, 9.4, 0.9, 9.4, DEEP, M.Metal)
	k.box(0, 2.6, 0, 8.4, 0.7, 8.4, GOLD, M.Metal)
	for _, c in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do -- львиные лапы
		k.egg(c[1] * 4.1, 1.5, c[2] * 4.1, 2.8, 3, 2.8, GOLD, M.Metal)
		k.egg(c[1] * 4.5, 0.6, c[2] * 4.5 - 0.5, 2.8, 1.3, 3, DEEP, M.Metal)
		for i = -1, 1 do
			k.ball(c[1] * 4.5 + i * 0.8, 0.45, c[2] * 4.5 - 1.8, 0.85, LIGHT, M.Metal)
		end
	end
	for i = -3, 3 do
		k.ball(i * 1.2, 1.9, -4.75, 0.6, if i % 2 == 0 then RED else BLUE)
	end
	k.tube(0, 3.4, 0, 5.6, 1.2, DEEP, M.Metal)
	k.tube(0, 4.2, 0, 4.2, 1.2, GOLD, M.Metal)

	k.group("body", "base", 0, 4.6, 0, { { "sway", "z", 0.04, 1.8 }, { "bob", 3.4, 0.12 } })
	k.egg(0, 9.6, 0, 11.4, 10.8, 10.6, GOLD, M.Metal)
	k.tube(0, 5.2, 0, 6.6, 1.2, DEEP, M.Metal)
	k.tube(0, 13.9, 0, 8.4, 1, DEEP, M.Metal)
	k.tube(0, 14.6, 0, 9.2, 0.7, LIGHT, M.Metal)
	k.ring(14, 1, function(i, x, z, a) -- грани на боках
		if z > -0.75 then
			k.egg(x * 5.1, 9.2, z * 4.8, 1.5, 7, 0.9, if i % 2 == 0 then LIGHT else DEEP, M.Metal, 0, a)
		end
	end)
	k.both(function(s) -- роспись по бокам
		k.egg(s * 3.6, 6.9, -3.5, 1.9, 1.9, 1.2, RED, nil, 20, -s * 42)
		flower(s * 3.7, 7, -4.2, 1, WHITE)
		k.egg(s * 2.3, 6.2, -4.05, 1.5, 0.6, 0.4, GREEN, nil, 0, 0, s * 30)
		k.both(function(e)
			k.ball(s * 5.3, 9.4 + e * 3, -1.4, 0.7, RED)
		end)
	end)
	-- топка в животе
	k.disc(0, 7.3, -4.6, 3.6, 0.8, BLACK, M.Metal, -14)
	k.lamp(k.disc(0, 7.3, -4.95, 2.9, 0.4, rgb(255, 110, 30), M.Neon, -14))
	k.group("heart", "body", 0, 7.3, -5, { { "beat", nil, 0.3 } })
	k.lamp(k.egg(0, 7.1, -5.1, 1.5, 2, 0.7, rgb(255, 226, 90), M.Neon))
	for i = -1, 1 do
		k.box(i * 0.75, 7.3, -5.5, 0.2, 2.8, 0.2, BLACK, M.Metal)
	end

	k.group("bib", "body", 0, 8, -5, nil, 1) -- броня 1: поднос-щит с хохломой и связка баранок
	k.disc(0, 7.2, -5.9, 5.6, 0.45, BLACK, nil, -8)
	k.hoop(0, 7.2, -6.1, 2.75, 0.4, RED, nil, 16, true)
	flower(0, 7.3, -6.3, 1.7, RED)
	k.both(function(s)
		flower(s * 1.5, 6.1, -6.2, 0.8, LIGHT)
		k.egg(s * 1.4, 8.5, -6.2, 1.5, 0.55, 0.3, GREEN, nil, 0, 0, s * 40)
		k.egg(s * 1.7, 7.4, -6.2, 1.2, 0.5, 0.3, GOLD, nil, 0, 0, -s * 20)
	end)
	for i = -3, 3 do
		local x, y = i * 1.25, 9.9 + math.abs(i) ^ 1.6 * 0.24
		k.hoop(x, y, -5.7 + math.abs(i) * 0.42, 0.58, 0.46, BUN, nil, 7, true)
		k.ball(x + 0.3, y + 0.55, -6 + math.abs(i) * 0.42, 0.2, WHITE)
	end

	-- лицо на верхней половине
	k.group("head", "body", 0, 14, 0, { { "look" } })
	k.tube(0, 15.3, 0, 7.6, 1.4, GOLD, M.Metal)
	k.egg(0, 17, 0, 8.2, 6, 7.8, GOLD, M.Metal)
	k.both(function(s)
		k.eye(s * 1.7, 18, -3.3, 2.2, s, WINE, 24)
		k.ball(s * 3.1, 16.3, -2.9, 1.3, rgb(255, 120, 96))
		-- усы-завитки
		k.horn({ { s * 0.5, 16.1, -4.3 }, { s * 2, 15.5, -4.5 }, { s * 3.6, 15.9, -4.1 }, { s * 4.7, 17, -3.6 }, { s * 4.4, 17.9, -3.6 } }, 1.2, 0.5, STEAM)
	end)
	-- нос-краник
	k.stick(0, 16.8, -3.6, 0, 16.7, -5.8, 1.1, DEEP, M.Metal)
	k.stick(0, 16.9, -5.7, 0, 15.8, -6.2, 0.9, GOLD, M.Metal)
	k.group("valve", "head", 0, 17.4, -5.2, { { "sway", "y", 0.7, 2.2 } })
	k.tube(0, 17.6, -5.2, 0.4, 0.9, DEEP, M.Metal)
	k.box(0, 18.1, -5.2, 2, 0.4, 0.4, RED)
	k.both(function(s)
		k.ball(s * 1, 18.1, -5.2, 0.65, LIGHT, M.Metal)
	end)
	k.use("head")
	k.egg(0, 15, -3.2, 3.8, 1.8, 1.6, BLACK)
	k.teeth(5, 2.6, 15.6, -3.9, 0.55, -1, LIGHT)
	k.group("jaw", "head", 0, 14.8, -1.2, { { "jaw", nil, 0.4 } })
	k.egg(0, 14.1, -2.8, 4.6, 1.5, 3, DEEP, M.Metal)
	k.teeth(4, 2, 14.6, -3.8, 0.5, 1, LIGHT)
	k.both(function(s) -- бакенбарды из пара
		k.ball(s * 3.4, 14.6, -1.2, 1.5, STEAM)
		k.ball(s * 2.5, 13.9, -2.4, 1.3, STEAM)
	end)
	k.ball(0, 13.5, -3.3, 1.4, STEAM)

	k.group("hat", "head", 0, 19.4, 0, { { "sway", "z", 0.05, 2.4 } }, 2) -- броня 2: купол с заварочным чайником
	k.tube(0, 19.7, 0, 7.6, 1.1, WINE)
	k.ring(12, 3.75, function(i, x, z)
		k.ball(x, 19.7, z, 0.75, if i % 2 == 0 then WHITE else GOLD, M.Metal)
	end)
	k.egg(0, 21.4, 0, 7, 4.4, 7, RED)
	k.ring(8, 1, function(i, x, z, a) -- дольки купола
		k.egg(x * 2.9, 21.4, z * 2.9, 1.1, 3.9, 1.5, if i % 2 == 0 then WHITE else BLUE, nil, -16, a)
	end)
	k.egg(0, 23.5, 0, 2.6, 2.4, 2.6, RED)
	k.tube(0, 24.5, 0, 1.1, 0.8, GOLD, M.Metal)
	k.egg(0, 25.6, 0, 2.8, 2, 2.6, WHITE) -- чайничек
	k.horn({ { 1.2, 25.4, 0 }, { 2, 25.8, 0 }, { 2.3, 26.5, 0 } }, 0.6, 0.4, WHITE)
	k.hoop(-1.5, 25.6, 0, 0.6, 0.3, BLUE, nil, 7, true)
	k.tube(0, 26.6, 0, 1.2, 0.3, BLUE)
	k.ball(0, 27, 0, 0.6, GOLD, M.Metal)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 5.2, 12, 0, { { "arm", nil, 2, s }, { "sway", "x", 0.1, 1.6, s } })
		k.ball(s * 5.6, 12, 0, 2.6, DEEP, M.Metal)
		k.horn({ { s * 6, 12, 0 }, { s * 8, 11, -0.4 }, { s * 8.8, 8.8, -1.4 }, { s * 8.6, 7, -2.6 } }, 1.5, 1.2, GOLD, M.Metal, LIGHT)
		k.tube(s * 8.6, 7.1, -2.6, 2.3, 0.9, RED, nil, 30)
		k.group("hand" .. side, "arm" .. side, s * 8.6, 6.4, -3, { { "sway", "z", 0.14, 1.9, s } })
		k.egg(s * 8.6, 6, -3.2, 2.6, 2.3, 2.6, WHITE)
		for i = -1, 1 do
			k.egg(s * 8.6 + i * 0.85, 5.3, -4.3, 0.85, 1, 1.4, WHITE)
		end
		k.egg(s * 7.4, 6, -3.9, 0.9, 1.2, 0.9, WHITE)
	end)
	k.use("handR") -- половник
	k.stick(8.6, 5.6, -3.6, 9.4, 13, -5.6, 0.5, DEEP, M.Metal)
	k.egg(9.5, 13.8, -6.1, 3, 1.8, 3, GOLD, M.Metal)
	k.lamp(k.egg(9.5, 14.3, -6.1, 2.4, 0.9, 2.4, rgb(255, 130, 40), M.Neon))
	k.use("handL") -- чашка с блюдцем
	k.tube(-8.6, 7.3, -4.4, 3.4, 0.3, WHITE)
	k.tube(-8.6, 8.2, -4.4, 2.3, 1.6, WHITE)
	k.hoop(-8.6, 8.4, -4.4, 1.14, 0.25, BLUE, nil, 10)
	k.hoop(-10, 8.2, -4.4, 0.5, 0.28, WHITE, nil, 7, true)
	k.lamp(k.tube(-8.6, 8.95, -4.4, 1.9, 0.2, rgb(255, 130, 40), M.Neon))
	for i = 0, 2 do -- пар
		k.group("steam" .. i, "body", 0, 15, 3, { { "sway", "z", 0.2, 1.5, i * 2 }, { "bob", 2.2, 0.4, i } })
		k.ball((i - 1) * 2.6, 17 + i % 2, 4.2, 2.1, STEAM)
		k.ball((i - 1) * 3.2, 19 + i % 2, 4.8, 1.6, STEAM)
		k.ball((i - 1) * 3, 20.6 + i % 2, 5, 1.1, STEAM)
	end
end
