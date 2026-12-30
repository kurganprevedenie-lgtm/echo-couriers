-- Маэстро Затмение: месяц-арлекин верхом на карусели, с летающими перчатками, цилиндром и спутниками.
return function(k)
	local M, rgb = k.M, k.rgb
	local MOON, SHADE, GLOW = rgb(255, 230, 140), rgb(226, 178, 92), rgb(255, 246, 200)
	local PINK, VIOLET, NIGHT, TEAL = rgb(255, 90, 176), rgb(126, 72, 224), rgb(38, 28, 82), rgb(74, 222, 226)
	local WHITE, GOLD, RED = rgb(255, 252, 250), rgb(255, 200, 70), rgb(238, 60, 84)

	k.group("base", nil, 0, 0, 0) -- карусель
	k.tube(0, 0.7, 0, 14, 1.4, VIOLET)
	k.tube(0, 1.6, 0, 13, 0.6, GOLD, M.Metal)
	k.tube(0, 2, 0, 12, 0.4, NIGHT)
	k.ring(18, 7, function(i, x, z)
		k.lamp(k.ball(x, 0.8, z, 0.8, if i % 3 == 0 then PINK elseif i % 3 == 1 then GLOW else TEAL, M.Neon))
	end)
	k.group("ride", "base", 0, 2, 0, { { "spin", "y", 0.7 } })
	k.tube(0, 5, 0, 1.4, 6, GOLD, M.Metal)
	k.ring(6, 4.8, function(i, x, z, a) -- ракеты-лошадки
		local color = ({ PINK, TEAL, WHITE })[i % 3 + 1]
		k.tube(x, 4.8, z, 0.3, 6, GOLD, M.Metal)
		local up = 3.8 + i % 2 * 1
		k.egg(x, up, z, 1.6, 1.7, 3.2, color, nil, 0, a + 90)
		local dx, dz = math.sin(math.rad(a + 90)), math.cos(math.rad(a + 90))
		k.egg(x - dx * 1.7, up + 0.9, z - dz * 1.7, 1, 1.9, 1.1, color, nil, 0, a + 90)
		k.lamp(k.ball(x + dx * 1.7, up, z + dz * 1.7, 0.8, rgb(255, 150, 50), M.Neon))
	end)
	k.use("base")
	k.ring(16, 4.2, function(i, x, z, a) -- полосатый шатёр
		k.box(x, 8.4, z, 2.4, 0.5, 5.4, if i % 2 == 0 then RED else WHITE, M.Fabric, 14, a)
		k.egg(x * 1.62, 7.5, z * 1.62, 1.8, 1.4, 0.8, if i % 2 == 0 then RED else WHITE, M.Fabric, 0, a)
	end)
	k.tube(0, 9.2, 0, 3, 1, GOLD, M.Metal)

	k.group("body", "base", 0, 9.4, 0, { { "bob", 1.7, 0.35 }, { "sway", "z", 0.08, 1.4 } })
	k.egg(0, 11.4, 0, 6.2, 5.6, 5, VIOLET)
	k.egg(1.4, 11.4, -0.1, 3.8, 5.5, 4.9, PINK)
	for i = -1, 1 do -- ромбы
		k.box(-1.6, 11.4 + i * 1.5, -2.2 + math.abs(i) * 0.3, 0.9, 0.9, 0.4, PINK, nil, 0, 20, 45)
		k.box(1.7, 11.4 + i * 1.5, -2.2 + math.abs(i) * 0.3, 0.9, 0.9, 0.4, VIOLET, nil, 0, -20, 45)
	end
	k.lamp(k.egg(0, 11.4, -2.3, 2.2, 2.4, 1, TEAL, M.Neon))
	k.group("heart", "body", 0, 11.4, -2.5, { { "beat", nil, 0.3 }, { "spin", "z", 1.2 } })
	for i = 0, 1 do
		k.lamp(k.box(0, 11.4, -2.9, 1.3, 1.3, 0.4, WHITE, M.Neon, 0, 0, i * 45))
	end
	k.group("bow", "body", 0, 12, -2.6, nil, 1) -- броня 1: огромный бант с часами-спиралью
	k.both(function(s)
		k.egg(s * 2.1, 11.8, -3.2, 3.6, 3.4, 1.2, RED, M.Fabric, 0, s * 12, s * 12)
		k.egg(s * 2.4, 11.8, -3.6, 2, 1.8, 0.8, rgb(180, 32, 66), M.Fabric, 0, s * 12, s * 12)
		for i = 0, 2 do
			k.ball(s * (1.6 + i * 0.9), 12.9 - i % 2 * 2.1, -3.75, 0.5, WHITE)
		end
		k.egg(s * 1.2, 9.3, -3, 1.4, 3, 0.6, RED, M.Fabric, 0, 0, s * 18)
	end)
	k.disc(0, 11.8, -3.9, 2.3, 0.7, GOLD, M.Metal)
	k.lamp(k.disc(0, 11.8, -4.2, 1.6, 0.3, TEAL, M.Neon))
	k.use("body")
	k.ring(14, 1, function(i, x, z, a) -- гофрированный воротник
		k.egg(x * 2.8, 13.9, z * 2.6, 1.6, 0.7, 2.6, if i % 2 == 0 then WHITE else TEAL, M.Fabric, -10, a)
	end)

	k.group("head", "body", 0, 14.4, 0, { { "look" } })
	-- голова-месяц: круг и рог полумесяца сбоку
	k.egg(0, 18.4, 0, 8.6, 8.4, 6.6, MOON)
	k.horn({ { 1, 14.6, 0 }, { 3.6, 15.4, 0 }, { 5, 17.6, 0 }, { 5, 20.2, 0 }, { 3.8, 22.2, 0 } }, 2.6, 1.4, SHADE)
	k.horn({ { -1, 14.6, 0 }, { -3.6, 15.4, 0 }, { -5, 17.6, 0 }, { -5, 20.2, 0 }, { -3.8, 22.2, 0 } }, 2.6, 1.4, SHADE)
	for _, q in { { 2.8, 21, -2.1, 1.3 }, { -3, 20.4, -2.2, 1 }, { 3.5, 18.2, -2, 0.9 }, { -2.2, 21.8, -1.9, 0.8 } } do -- кратеры
		k.egg(q[1], q[2], q[3], q[4], q[4], 0.7, SHADE)
	end
	k.both(function(s)
		k.box(s * 1.75, 19.4, -2.85, 1.5, 4.4, 0.5, if s > 0 then PINK else VIOLET, nil, 0, -s * 14, 45) -- грим-ромб
		k.box(s * 1.75, 19.4, -2.8, 1.5, 4.4, 0.5, if s > 0 then PINK else VIOLET, nil, 0, -s * 14, -45)
		k.eye(s * 1.75, 19.4, -3.1, 2.2, s, NIGHT, 24)
		k.ball(s * 3, 17, -2.7, 1.5, RED)
	end)
	k.lamp(k.ball(0, 17.8, -3.7, 2, RED, M.Neon))
	k.horn({ { -2.6, 16.9, -3 }, { -1.4, 16, -3.3 }, { 0, 15.7, -3.4 }, { 1.4, 16, -3.3 }, { 2.6, 16.9, -3 } }, 0.7, 0.7, RED)
	k.egg(0, 15.9, -2.9, 3.8, 1.4, 1, rgb(80, 16, 56))
	k.teeth(5, 2.6, 16.1, -3.3, 0.6, -1)
	k.group("jaw", "head", 0, 15.8, -0.6, { { "jaw", nil, 0.36 } })
	k.egg(0, 14.9, -2, 4.4, 1.5, 3, MOON)
	k.teeth(4, 2, 15.4, -3.1, 0.55, 1)
	k.group("hat", "head", 0, 22.4, 0, { { "sway", "z", 0.08, 1.8 } }, 2) -- броня 2: цилиндр с кольцом и рогатый колпак
	k.tube(1, 22.8, 0, 6.8, 0.5, NIGHT, nil, 0, 0, -8)
	k.tube(1.3, 24.8, 0, 4.4, 3.6, NIGHT, nil, 0, 0, -8)
	k.tube(1.1, 23.6, 0, 4.7, 0.9, PINK, nil, 0, 0, -8)
	k.box(1.4, 25, -2.2, 1.3, 1.3, 0.4, GOLD, M.Metal, 0, 0, 0)
	k.box(1.4, 25, -2.25, 1.3, 1.3, 0.4, GOLD, M.Metal, 0, 0, 45)
	k.both(function(s)
		k.horn({ { s * 2.8, 21.8, 0.4 }, { s * 5.4, 23.6, 0.4 }, { s * 7.4, 22.8, 0.2 }, { s * 8, 20.6, 0 } }, 1.9, 0.9, if s > 0 then PINK else VIOLET, M.Fabric, if s > 0 then WHITE else TEAL)
		k.ball(s * 8, 19.8, 0, 1.3, GOLD, M.Metal)
	end)
	k.group("orbit", "body", 0, 13, 0, { { "spin", "y", 1.1 }, { "sway", "z", 0.18, 0.9 } }) -- спутники
	k.ring(5, 8.6, function(i, x, z)
		local color = ({ TEAL, PINK, GLOW, VIOLET, RED })[i]
		k.ball(x, 13 + i % 2 * 1.2, z, 1.5, color)
		if i % 2 == 0 then
			k.hoop(x, 13 + i % 2 * 1.2, z, 1.2, 0.2, GOLD, M.Metal, 8)
		else
			k.lamp(k.box(x, 14.2, z, 1.2, 1.2, 1.2, GLOW, M.Neon, 45, 0, 45))
		end
	end)

	k.both(function(s) -- летающие перчатки
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 3, 12.6, 0, { { "arm", nil, 1.3, s }, { "sway", "x", 0.12, 1.5, s } })
		for i = 0, 3 do -- рукав из колец
			k.ball(s * (3.6 + i * 1.3), 12.4 - i * 0.7, -0.5 - i * 0.6, 1.5 - i * 0.15, if i % 2 == 0 then WHITE else (if s > 0 then PINK else VIOLET))
		end
		k.group("hand" .. side, "arm" .. side, s * 9, 10.4, -3, { { "bob", 2.4, 0.4, s }, { "sway", "z", 0.2, 1.9, s } })
		k.hoop(s * 9, 9.7, -3.4, 1.3, 0.8, WHITE, nil, 9)
		k.egg(s * 9, 11, -3.6, 3.2, 3, 2.2, WHITE)
		for i = -1, 1 do
			k.egg(s * 9 + i * 1.05, 12.8 - math.abs(i) * 0.25, -3.8, 0.95, 2.2, 1, WHITE)
			k.stick(s * 9 + i * 0.6, 10.4, -4.65, s * 9 + i * 0.6, 11.6, -4.7, 0.2, NIGHT)
		end
		k.egg(s * 7.4, 11, -3.9, 1.6, 1, 1, WHITE, nil, 0, 0, -s * 30)
	end)
	k.use("handR") -- волшебная палочка со звездой
	k.stick(9, 11.4, -4.8, 10.6, 17.6, -5.8, 0.5, NIGHT)
	for i = 0, 2 do
		k.lamp(k.box(10.8, 18.4, -5.9, 1.5, 1.5, 0.5, GLOW, M.Neon, 0, 0, i * 30))
	end
	k.use("handL") -- веер карт
	for i = -1, 2 do
		k.box(-9 - i * 1, 14.8 - math.abs(i) * 0.3, -4.4 + i * 0.1, 1.7, 2.6, 0.12, WHITE, nil, 0, 0, i * 16)
		k.box(-9 - i * 1, 14.8 - math.abs(i) * 0.3, -4.5 + i * 0.1, 0.7, 0.7, 0.1, if i % 2 == 0 then RED else NIGHT, nil, 0, 0, 45 + i * 16)
	end
end
