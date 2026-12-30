-- Господин Полночь: напольные часы в цилиндре на шести латунных паучьих лапах, с маятником и кукушкой.
return function(k)
	local M, rgb = k.M, k.rgb
	local WOOD, DARK, RUBY = rgb(134, 76, 62), rgb(78, 42, 52), rgb(170, 100, 74)
	local BRASS, GOLD, SHINE = rgb(200, 146, 62), rgb(255, 200, 84), rgb(255, 232, 160)
	local FACE, NIGHT, VIOLET, WHITE = rgb(255, 244, 214), rgb(40, 30, 72), rgb(150, 104, 255), rgb(255, 255, 255)

	local function cog(x, y, z, d, color, face) -- шестерёнка лицом к игроку
		k.disc(x, y, z, d, 0.4, color, M.Metal)
		for i = 0, 7 do
			local a = i * math.pi / 4
			k.box(x + math.sin(a) * d * 0.52, y + math.cos(a) * d * 0.52, z, d * 0.2, d * 0.22, 0.4, color, M.Metal, 0, 0, -i * 45)
		end
		k.disc(x, y, z - 0.12, d * 0.4, 0.4, face or DARK, M.Metal)
	end

	k.group("base", nil, 0, 0, 0)
	k.egg(0, 5, 0.6, 6.4, 3.6, 6.4, DARK, M.Metal)
	k.hoop(0, 5, 0.6, 3.2, 0.7, GOLD, M.Metal, 14)
	for i = 1, 6 do -- лапы: колено выше корпуса
		local a = math.rad(({ 35, 90, 145, 215, 270, 325 })[i])
		local x, z = math.sin(a), math.cos(a)
		k.group("leg" .. i, "base", x * 2.6, 5, z * 2.6 + 0.6, { { "sway", "y", 0.07, 2.4, i * 2 }, { "sway", if math.abs(x) > math.abs(z) then "z" else "x", 0.05, 2.4, i * 3 } })
		k.ball(x * 3.2, 5.2, 0.6 + z * 3.2, 1.7, GOLD, M.Metal)
		k.stick(x * 3.2, 5.2, 0.6 + z * 3.2, x * 7, 8.6, 0.6 + z * 7, 1, BRASS, M.Metal)
		k.stick(x * 3.6, 4.6, 0.6 + z * 3.6, x * 6.8, 7.4, 0.6 + z * 6.8, 0.4, SHINE, M.Metal)
		k.ball(x * 7, 8.6, 0.6 + z * 7, 1.6, DARK, M.Metal)
		k.hoop(x * 7, 8.6, 0.6 + z * 7, 0.9, 0.3, GOLD, M.Metal, 8)
		k.stick(x * 7, 8.6, 0.6 + z * 7, x * 9.4, 0.8, 0.6 + z * 9.4, 0.8, BRASS, M.Metal)
		k.stick(x * 8.8, 2.8, 0.6 + z * 8.8, x * 9.5, 0.2, 0.6 + z * 9.5, 1.1, DARK, M.Metal)
		k.ball(x * 9.5, 0.4, 0.6 + z * 9.5, 1, GOLD, M.Metal)
	end

	k.group("body", "base", 0, 5, 0.6, { { "sway", "z", 0.06, 1.57 }, { "bob", 3.1, 0.14 } })
	k.box(0, 6.4, 0.4, 7.4, 1.4, 5.8, DARK, M.Wood)
	k.box(0, 7.4, 0.4, 6.8, 0.6, 5.3, GOLD, M.Metal)
	k.box(0, 11, 0.8, 5.8, 7, 4.4, WOOD, M.Wood)
	k.both(function(s)
		k.box(s * 2.7, 11, -1.5, 0.9, 7, 0.7, RUBY, M.Wood)
		k.horn({ { s * 3.2, 8, -1.5 }, { s * 3.4, 9.6, -1.6 }, { s * 3.1, 11, -1.6 }, { s * 3.4, 12.4, -1.6 }, { s * 3.2, 14, -1.5 } }, 0.7, 0.7, GOLD, M.Metal, BRASS)
		cog(s * 3.3, 9.2, 1.4, 2.4, BRASS, GOLD)
	end)
	k.box(0, 11, -1.2, 4.4, 6.6, 0.3, NIGHT)
	k.lamp(k.egg(0, 11.8, -1.4, 3.2, 3.6, 0.3, VIOLET, M.Neon))
	for i, q in { { -1.4, 13.4 }, { 1.5, 12.9 }, { -1.6, 9.2 }, { 1.4, 9.4 } } do
		k.ball(q[1], q[2], -1.4, 0.3 + i % 2 * 0.12, SHINE, M.Neon)
	end
	k.group("heart", "body", 0, 14, -1.7, { { "sway", "z", 0.42, 3.14 } }) -- маятник
	k.stick(0, 14, -1.7, 0, 9.4, -1.7, 0.3, GOLD, M.Metal)
	k.disc(0, 9.2, -1.8, 2.1, 0.4, GOLD, M.Metal)
	k.lamp(k.disc(0, 9.2, -2, 1.4, 0.3, SHINE, M.Neon))
	k.group("door", "body", 0, 11, -2, nil, 1) -- броня 1: дверца с шестернями и замком
	k.box(0, 11, -2.6, 5, 7, 0.5, RUBY, M.Wood)
	k.both(function(s)
		k.box(s * 2.4, 11, -2.7, 0.5, 7.2, 0.6, GOLD, M.Metal)
		k.box(0, 11 + s * 3.4, -2.7, 5.2, 0.5, 0.6, GOLD, M.Metal)
	end)
	cog(-0.9, 12.4, -3, 2.6, GOLD, DARK)
	cog(1.2, 10.8, -3, 2, BRASS, GOLD)
	cog(-0.6, 9.2, -3, 1.7, SHINE, DARK)
	k.box(1.5, 8.6, -3.1, 1, 1.2, 0.5, DARK, M.Metal)
	k.ball(1.5, 8.7, -3.4, 0.4, SHINE, M.Metal)

	k.group("head", "body", 0, 14.4, 0.4, { { "look" } })
	k.box(0, 14.8, 0.4, 6.4, 0.8, 5, GOLD, M.Metal)
	k.box(0, 18.4, 0.6, 7.8, 6.6, 4.8, WOOD, M.Wood)
	k.disc(0, 18.4, -1.9, 7.2, 0.6, GOLD, M.Metal)
	k.disc(0, 18.4, -2.2, 6.4, 0.4, FACE)
	for i = 0, 11 do -- цифры-метки
		local a = i * math.pi / 6
		k.box(math.sin(a) * 2.75, 18.4 + math.cos(a) * 2.75, -2.45, if i % 3 == 0 then 0.42 else 0.24, if i % 3 == 0 then 0.9 else 0.5, 0.2, DARK, nil, 0, 0, -i * 30)
	end
	k.both(function(s)
		k.eye(s * 1.35, 19.1, -2.6, 1.85, s, DARK, 24)
		k.horn({ { s * 3.9, 15.4, -1.4 }, { s * 4.8, 16.4, -1.4 }, { s * 4.4, 17.8, -1.4 }, { s * 4.9, 19.4, -1.4 }, { s * 4, 21.4, -1.4 } }, 0.8, 0.8, GOLD, M.Metal, BRASS)
		k.ball(s * 2.5, 17.3, -2.5, 0.9, rgb(255, 150, 130))
	end)
	k.group("hand1", "head", 0, 18.3, -2.8, { { "spin", "z", -1.4 } }) -- стрелки: они же нос и усы
	k.stick(0, 18.3, -2.9, 0, 20.9, -2.9, 0.28, DARK, M.Metal)
	k.ball(0, 20.9, -2.9, 0.55, DARK, M.Metal)
	k.group("hand2", "head", 0, 18.3, -2.8, { { "spin", "z", -0.24 } })
	k.stick(0, 18.3, -2.75, 1.5, 17.7, -2.75, 0.36, rgb(200, 50, 60), M.Metal)
	k.use("head")
	k.ball(0, 18.3, -3.1, 1, GOLD, M.Metal)
	k.both(function(s) -- усы
		k.horn({ { s * 0.3, 17.1, -3 }, { s * 1.4, 16.8, -3 }, { s * 2.6, 17.2, -2.9 }, { s * 3, 17.9, -2.8 } }, 0.65, 0.3, DARK)
	end)
	k.box(0, 15.9, -2.5, 3, 0.9, 0.4, rgb(60, 20, 40))
	k.teeth(5, 2.3, 16.3, -2.75, 0.5, -1, SHINE)
	k.group("jaw", "head", 0, 15.8, -0.6, { { "jaw", nil, 0.34 } })
	k.box(0, 15.3, -2.2, 3.8, 0.8, 1.6, RUBY, M.Wood)
	k.teeth(4, 1.8, 15.7, -2.9, 0.45, 1, SHINE)

	k.group("hat", "head", 0, 21.8, 0.6, { { "sway", "z", 0.05, 1.57, 1 } }, 2) -- броня 2: цилиндр с кукушкой
	k.wedge(-2.1, 22.5, 0.6, 4.8, 1.6, 4.2, DARK, M.Wood, 0, -90)
	k.wedge(2.1, 22.5, 0.6, 4.8, 1.6, 4.2, DARK, M.Wood, 0, 90)
	k.tube(0, 23.2, 0.6, 7.4, 0.5, NIGHT)
	k.tube(0, 25.2, 0.6, 4.8, 3.8, NIGHT)
	k.tube(0, 27.2, 0.6, 5.2, 0.4, NIGHT)
	k.tube(0, 24, 0.6, 5, 0.9, VIOLET)
	k.disc(0, 25.3, -1.8, 1.7, 0.4, GOLD, M.Metal)
	k.group("cuckoo", "hat", 0, 25.3, -1.6, { { "beat", nil, 1.6 } })
	k.ball(0, 25.4, -1.8, 1.3, rgb(90, 200, 255))
	k.stick(0, 25.3, -2.3, 0, 25.2, -3, 0.35, GOLD)
	k.both(function(s)
		k.ball(s * 0.35, 25.7, -2.35, 0.25, DARK)
		k.egg(s * 0.7, 25.3, -1.5, 0.3, 0.7, 1, rgb(60, 150, 220))
	end)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 3.2, 13, -0.2, { { "arm", nil, 2, s }, { "sway", "x", 0.1, 1.57, s } })
		k.ball(s * 3.6, 13, -0.4, 2, GOLD, M.Metal)
		k.stick(s * 3.8, 13, -0.4, s * 6.8, 10.8, -2, 0.9, BRASS, M.Metal)
		k.ball(s * 6.8, 10.8, -2, 1.4, DARK, M.Metal)
		k.stick(s * 6.8, 10.8, -2, s * 7.6, 12.8, -4.8, 0.8, BRASS, M.Metal)
		k.group("hand" .. side, "arm" .. side, s * 7.6, 12.8, -4.8, { { "sway", "z", 0.16, 2, s } })
		k.ball(s * 7.6, 13, -5, 1.7, WHITE)
		for i = -1, 1 do
			k.egg(s * 7.6 + i * 0.6, 14, -5.2, 0.55, 1.5, 0.6, WHITE)
		end
	end)
	k.use("handR") -- трость с шестернёй
	k.stick(7.6, 3.6, -5.6, 7.6, 17, -5.6, 0.5, DARK, M.Wood)
	cog(7.6, 18.2, -5.6, 3, GOLD, VIOLET)
	k.lamp(k.ball(7.6, 18.2, -6, 1, VIOLET, M.Neon))
	k.use("handL") -- карманные часы на цепочке
	for i = 0, 3 do
		k.ball(-7.8, 11.8 - i * 0.7, -5.2, 0.45, GOLD, M.Metal)
	end
	k.disc(-7.8, 8, -5.2, 2.6, 0.7, GOLD, M.Metal)
	k.disc(-7.8, 8, -5.5, 2, 0.4, FACE)
	k.stick(-7.8, 8, -5.8, -7.8, 8.8, -5.8, 0.18, DARK)
	k.stick(-7.8, 8, -5.8, -7.2, 7.8, -5.8, 0.18, DARK)
end
