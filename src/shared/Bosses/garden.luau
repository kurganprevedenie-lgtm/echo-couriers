-- Графиня Хрум: росянка о трёх головах в резном горшке, с юбкой из листьев и шипастыми лозами.
return function(k)
	local M, rgb = k.M, k.rgb
	local LEAF, DEEP, LIME, VINE = rgb(92, 184, 72), rgb(38, 116, 64), rgb(176, 226, 84), rgb(66, 146, 70)
	local PINK, ROSE, WINE, GUM = rgb(255, 122, 168), rgb(228, 56, 118), rgb(124, 24, 74), rgb(255, 186, 202)
	local POT, RIM, GOLD, SOIL, CREAM = rgb(206, 104, 66), rgb(232, 140, 88), rgb(255, 208, 84), rgb(82, 54, 44), rgb(255, 246, 222)

	k.group("base", nil, 0, 0, 0)
	k.tube(0, 0.5, 0, 9, 1, RIM)
	k.tube(0, 1.6, 0, 8, 1.4, POT)
	k.tube(0, 2.9, 0, 9.2, 1.4, POT)
	k.tube(0, 4.2, 0, 10.4, 1.4, POT)
	k.tube(0, 5.3, 0, 11.8, 1.2, RIM)
	k.tube(0, 5.95, 0, 10.6, 0.3, SOIL, M.Ground)
	k.ring(12, 5.05, function(i, x, z, a) -- роспись горшка
		k.egg(x, 3.6, z, 1, 1.5, 0.4, if i % 2 == 0 then GOLD else CREAM, nil, 0, a)
		k.ball(x * 1.17, 5.3, z * 1.17, 0.55, GOLD, M.Metal)
	end)
	k.hoop(0, 2.2, 0, 4.4, 0.35, GOLD, M.Metal, 16)
	k.ring(9, 4.3, function(i, x, z) -- камешки и ростки
		k.egg(x, 6.2, z, 1.2, 0.8, 1, if i % 2 == 0 then rgb(170, 160, 150) else rgb(140, 132, 128), M.Slate)
	end)
	k.ring(5, 3.6, function(_, x, z)
		k.stick(x, 6, z, x * 1.1, 7.5, z * 1.1, 0.22, LIME)
		k.egg(x * 1.2, 7.6, z * 1.2, 0.9, 0.35, 0.6, LIME)
	end, 20)

	k.ring(10, 1, function(i, x, z, a) -- листья-юбка, каждый качается
		k.group("leaf" .. i, "base", x * 2.6, 6.4, z * 2.6, { { "sway", if math.abs(x) > math.abs(z) then "z" else "x", 0.09, 1.4, i } })
		local long = if i % 2 == 0 then 1 else 0.8
		k.horn({ { x * 2.4, 6.2, z * 2.4 }, { x * 4.6 * long, 8.2, z * 4.6 * long }, { x * 7.2 * long, 7.6, z * 7.2 * long }, { x * 9 * long, 5.4, z * 9 * long } }, 0.8, 0.4, DEEP)
		k.egg(x * 5.1 * long, 8.25, z * 5.1 * long, 3, 0.4, 3.8, LEAF, M.Grass, -8, a)
		k.egg(x * 7.6 * long, 7.3, z * 7.6 * long, 2.4, 0.36, 3.4, if i % 2 == 0 then LEAF else LIME, M.Grass, 34, a)
	end)

	k.group("body", "base", 0, 6, 0, { { "sway", "z", 0.05, 1.1 }, { "sway", "x", 0.03, 1.7 } })
	k.horn({ { 0, 6, 0.6 }, { 0.9, 9, 1 }, { -0.5, 12, 1.2 }, { 0, 14.6, 0.6 } }, 3.2, 2.4, VINE, nil, LEAF)
	for i = 0, 9 do -- шипы на стебле
		local a = i * 137
		local x, z = math.sin(math.rad(a)), math.cos(math.rad(a))
		k.stick(x * 1.1, 7 + i * 0.75, 0.9 + z * 1.1, x * 2.3, 7.5 + i * 0.75, 0.9 + z * 2.3, 0.4, CREAM)
	end
	k.lamp(k.ball(0, 9.4, -0.5, 1.8, rgb(255, 120, 190), M.Neon)) -- сердце в стебле
	k.hoop(0, 9.4, -0.9, 1.05, 0.3, DEEP, nil, 8, true)

	k.group("collar", "body", 0, 14, 0.4, { { "sway", "y", 0.05, 1.2 } }, 1) -- броня 1: воротник из шипов и лепестков
	k.ring(12, 1, function(i, x, z, a)
		k.egg(x * 3.1, 13.7, 0.4 + z * 3.1, 1.7, 0.4, 3.2, if i % 2 == 0 then ROSE else PINK, nil, 18, a)
		k.stick(x * 3.8, 13.2, 0.4 + z * 3.8, x * 5.2, 12.5, 0.4 + z * 5.2, 0.42, GOLD, M.Metal)
	end)
	k.hoop(0, 13.9, 0.4, 1.9, 0.55, GOLD, M.Metal, 12)

	-- Голова-ловушка: середина, размах s, наклон
	local function head(name: string, jaw: string, x, y, z, s, lash, turn)
		k.use(name)
		k.egg(x, y + 1.1 * s, z - 0.6 * s, 7.4 * s, 4.6 * s, 6.6 * s, LEAF) -- верхняя половина
		k.egg(x, y + 0.75 * s, z - 0.9 * s, 6.7 * s, 3.5 * s, 6.2 * s, ROSE)
		k.egg(x, y + 0.45 * s, z - 0.6 * s, 5.4 * s, 2.6 * s, 5.2 * s, WINE)
		for i = 1, lash do -- ресницы-шипы
			local a = math.rad(-78 + (i - 1) * 156 / (lash - 1))
			local ax, az = math.sin(a), -math.cos(a)
			k.stick(x + ax * 3.4 * s, y + 0.5 * s, z - 0.6 * s + az * 3.1 * s, x + ax * 4.3 * s, y - 0.7 * s, z - 0.6 * s + az * 4 * s, 0.4 * s, CREAM)
		end
		k.both(function(e)
			k.eye(x + e * 1.5 * s, y + 2.9 * s, z - 2.7 * s, 1.7 * s, e, DEEP, 24)
			k.ball(x + e * 2.7 * s, y + 1.8 * s, z - 2.6 * s, 0.7 * s, PINK)
		end)
		for i = 1, 6 do -- веснушки
			local a = i * 60
			k.egg(x + math.sin(math.rad(a)) * 1.9 * s, y + 3 * s, z + math.cos(math.rad(a)) * 1.4 * s + 0.2 * s, 0.8 * s, 0.5 * s, 0.8 * s, LIME)
		end
		k.group(jaw, name, x, y, z + 2 * s, { { "jaw", nil, 0.62 } })
		k.egg(x, y - 1 * s, z - 0.6 * s, 7 * s, 3.8 * s, 6.3 * s, LEAF)
		k.egg(x, y - 0.6 * s, z - 0.9 * s, 6.3 * s, 2.9 * s, 5.9 * s, ROSE)
		k.egg(x, y - 0.1 * s, z - 0.7 * s, 5 * s, 2 * s, 4.8 * s, WINE)
		k.egg(x, y + 0.15 * s, z - 1.6 * s, 2.4 * s, 1 * s, 3.6 * s, GUM)
		for i = 1, lash - 1 do
			local a = math.rad(-70 + (i - 1) * 140 / (lash - 2))
			local ax, az = math.sin(a), -math.cos(a)
			k.stick(x + ax * 3.2 * s, y - 0.3 * s, z - 0.6 * s + az * 2.9 * s, x + ax * 3.9 * s, y + 0.9 * s, z - 0.6 * s + az * 3.6 * s, 0.38 * s, CREAM)
		end
	end
	k.group("head", "body", 0, 14.6, 0.6, { { "look" } })
	head("head", "jaw", 0, 17.4, 0, 1.12, 9)
	k.group("crown", "head", 0, 21.6, 0, { { "sway", "z", 0.05, 2 } }, 2) -- броня 2: корона-цветок
	k.ring(8, 1, function(i, x, z, a)
		k.egg(x * 1.9, 22, 0.4 + z * 1.9, 1.5, 3.1, 0.6, if i % 2 == 0 then PINK else ROSE, nil, -24, a)
		k.ball(x * 1.4, 21.4, 0.4 + z * 1.4, 0.6, GOLD, M.Metal)
	end)
	k.lamp(k.ball(0, 22.4, 0.4, 1.9, GOLD, M.Neon))
	k.ring(5, 0.7, function(_, x, z)
		k.stick(x, 22.6, 0.4 + z, x * 1.6, 24.6, 0.4 + z * 1.6, 0.2, LIME)
		k.ball(x * 1.6, 24.7, 0.4 + z * 1.6, 0.5, GOLD, M.Neon)
	end)
	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 1, 10, 0.8, { { "arm", nil, 0.7, s }, { "sway", "z", 0.1, 1.5, s } })
		k.horn({ { s * 1, 9.6, 0.8 }, { s * 4.2, 10.4, 0.6 }, { s * 6.8, 12.6, 0 }, { s * 7.6, 14.6, -0.6 } }, 1.5, 1.1, VINE, nil, LEAF)
		k.stick(s * 4.6, 11, 0.6, s * 5, 12.4, 0.8, 0.36, CREAM)
		k.stick(s * 6.6, 12, 0.2, s * 7.9, 11.6, 0.3, 0.36, CREAM)
		k.egg(s * 5.6, 11, 1.4, 1.4, 0.3, 2.4, LIME, M.Grass, -30, s * 30)
		k.group("hand" .. side, "arm" .. side, s * 7.6, 14.6, -0.6, { { "sway", "y", 0.3, 1.2, s }, { "sway", "x", 0.12, 2.3, s } })
		head("hand" .. side, "bite" .. side, s * 7.7, 15.6, -1.6, 0.62, 7)
		-- вьющиеся лозы
		k.group("vine" .. side, "base", s * 3, 6, -1, { { "sway", "y", 0.25, 1.1, s }, { "sway", "z", 0.1, 1.7 } })
		k.horn({ { s * 2.6, 6, -2 }, { s * 5, 8.4, -4.4 }, { s * 7.6, 6.6, -6 }, { s * 9, 8.2, -6.8 }, { s * 8.2, 9.8, -7 }, { s * 7.2, 9, -7 } }, 1, 0.45, VINE, nil, LIME)
		k.egg(s * 6.6, 7.8, -5.4, 1.2, 0.3, 2.2, LEAF, M.Grass, 0, s * 40)
	end)
end
