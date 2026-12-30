-- Морж Ледобой: механический морж-капитан на льдине, с ледяными бивнями, якорем и трубой на спине.
return function(k)
	local M, rgb = k.M, k.rgb
	local FUR, DEEP, BELLY = rgb(122, 110, 142), rgb(80, 72, 106), rgb(206, 190, 206)
	local ICE, FROST, SNOW = rgb(120, 220, 255), rgb(196, 244, 255), rgb(250, 253, 255)
	local NAVY, GOLD, RED, STEEL, DARK = rgb(34, 58, 112), rgb(255, 204, 88), rgb(230, 66, 60), rgb(170, 186, 208), rgb(48, 52, 72)

	k.group("base", nil, 0, 0, 0, { { "sway", "z", 0.025, 1.1 } })
	k.tube(0, 0.8, 0, 14, 1.6, ICE, M.Ice)
	k.tube(0, 1.7, 0, 13.2, 0.4, SNOW, M.Snow)
	k.ring(11, 6.3, function(i, x, z, a)
		k.gem(x, 0.6, z, 1.5 + i % 3 * 0.4, 2.4 + i % 4 * 0.7, if i % 2 == 0 then ICE else FROST, -z * 5, 0, -x * 5)
	end)
	k.group("tail", "base", 0, 2.4, 4.6, { { "sway", "x", 0.12, 1.8 }, { "sway", "y", 0.1, 1.2 } })
	k.egg(0, 2.8, 5.4, 6, 3.6, 5.6, FUR)
	k.both(function(s)
		k.egg(s * 2.4, 3, 9, 3.6, 0.9, 5, DEEP, nil, -14, s * 34)
		for i = -1, 1 do
			k.egg(s * 3.4 + i * 0.9, 3.7, 10.8, 0.6, 0.6, 2.6, FUR, nil, -14, s * 34 + i * 10)
		end
	end)

	k.group("body", "base", 0, 3, 0, { { "bob", 1.6, 0.2 }, { "sway", "z", 0.04, 1.1, 1 } })
	k.egg(0, 6.6, 1, 12.6, 10.4, 11.4, FUR)
	k.egg(0, 10, 0, 10.4, 8.6, 9, FUR)
	k.egg(0, 6.4, -2.4, 9.4, 8.4, 6.6, BELLY)
	k.both(function(s) -- складки
		k.egg(s * 4.6, 4, -2.4, 4, 4, 4.4, DEEP)
		k.horn({ { s * 1, 3, -5.5 }, { s * 3, 3.3, -5.2 }, { s * 4.4, 4.3, -4.2 } }, 0.3, 0.3, DEEP)
	end)
	k.disc(0, 7.8, -5.1, 4.4, 0.8, STEEL, M.Metal, -6) -- ледяное ядро
	k.lamp(k.disc(0, 7.8, -5.45, 3.6, 0.4, ICE, M.Neon, -6))
	k.group("heart", "body", 0, 7.8, -5.5, { { "beat", nil, 0.3 }, { "spin", "z", 0.8 } })
	for i = 0, 2 do -- снежинка
		k.lamp(k.box(0, 7.8, -5.9, 0.4, 2.9, 0.4, SNOW, M.Neon, 0, 0, i * 60))
	end
	k.group("coat", "body", 0, 8, -5, nil, 1) -- броня 1: капитанский китель
	k.both(function(s)
		k.egg(s * 2.6, 7.7, -4.6, 5, 7.4, 3.6, NAVY, nil, 0, -s * 22)
		for i = 0, 2 do
			k.ball(s * 1.3, 5.9 + i * 1.7, -6.3, 0.8, GOLD, M.Metal)
		end
		k.box(s * 3.7, 6.2, -5.9, 1.6, 0.4, 0.4, GOLD, M.Metal, 0, -s * 26)
	end)
	k.stick(0, 10.9, -6.2, 0, 7.4, -6.6, 0.5, GOLD, M.Metal) -- якорь
	k.hoop(0, 11.2, -6.2, 0.5, 0.25, GOLD, M.Metal, 8, true)
	k.box(0, 10.2, -6.4, 2, 0.4, 0.4, GOLD, M.Metal)
	k.horn({ { -1.5, 8.5, -6.6 }, { -1, 7.6, -6.7 }, { 0, 7.3, -6.7 }, { 1, 7.6, -6.7 }, { 1.5, 8.5, -6.6 } }, 0.45, 0.45, GOLD, M.Metal)

	k.group("stack", "body", 0, 11, 4.4, { { "sway", "x", 0.03, 3 } }) -- труба ледокола
	k.tube(0, 13.6, 4.6, 3.4, 5.4, RED, nil, -10)
	k.tube(0, 14.4, 4.5, 3.5, 1.2, SNOW, nil, -10)
	k.tube(0, 16.5, 4.1, 3.8, 0.7, DARK, nil, -10)
	k.both(function(s)
		k.tube(s * 2.8, 12.4, 4.4, 1, 3.6, STEEL, M.Metal, -10)
		k.stick(s * 2.8, 14.2, 4, s * 2.8, 14.6, 2.8, 1.3, STEEL, M.Metal)
	end)

	k.group("head", "body", 0, 13, -1.4, { { "look" } })
	k.egg(0, 16.2, -1.4, 9, 7.6, 8, FUR)
	k.both(function(s)
		k.eye(s * 2, 17.9, -4.7, 2.2, s, DEEP, 24)
		k.egg(s * 1.5, 15, -5.2, 3.6, 3, 2.8, BELLY) -- щёки
		for i = 0, 5 do -- точки усов
			k.ball(s * (0.9 + i % 3 * 0.8), 15.6 - math.floor(i / 3) * 0.9, -6.6 + i % 3 * 0.12, 0.28, DEEP)
		end
		for i = 0, 3 do -- усы-щётка
			k.horn({ { s * 1.6, 15 - i * 0.35, -6.2 }, { s * 3.8, 14.4 - i * 0.7, -6.4 }, { s * 5.4, 14 - i * 1.1, -5.6 } }, 0.5, 0.25, SNOW)
		end
		k.horn({ { s * 1.4, 14, -5.8 }, { s * 1.6, 11.6, -6.6 }, { s * 1.5, 9.4, -7 }, { s * 1.2, 7.8, -6.8 } }, 1.3, 0.5, FROST, M.Ice, SNOW) -- бивни
		k.tube(s * 1.45, 13.2, -6.1, 1.6, 0.6, GOLD, M.Metal, 18)
		k.ball(s * 4.1, 16.4, -0.6, 1.5, DEEP)
	end)
	k.egg(0, 16.4, -6.4, 2, 1.3, 1.3, DARK)
	k.egg(0, 13.6, -4.8, 2.8, 1.6, 1.8, rgb(84, 30, 56))
	k.group("jaw", "head", 0, 13.6, -2, { { "jaw", nil, 0.4 } })
	k.egg(0, 12.7, -4, 4, 1.7, 3.6, FUR)
	k.egg(0, 13.2, -4.6, 2, 0.7, 2, rgb(255, 130, 150))
	k.group("cap", "head", 0, 19.4, -1, { { "sway", "z", 0.05, 1.9 } }, 2) -- броня 2: капитанская фуражка во льду
	k.tube(0, 19.9, -1.2, 7.6, 1.2, NAVY, nil, 6)
	k.tube(0, 21, -1.3, 8.8, 1.4, SNOW, nil, 6)
	k.egg(0, 21.7, -1.3, 8.4, 1.7, 8.4, SNOW)
	k.box(0, 19.4, -5.4, 5.4, 0.4, 2.2, DARK, nil, 18)
	k.disc(0, 20.9, -5.8, 2, 0.4, GOLD, M.Metal, 6)
	k.lamp(k.ball(0, 20.9, -6.1, 1.1, ICE, M.Neon))
	k.ring(7, 3, function(i, x, z)
		k.gem(x, 21.4, -0.8 + z, 1, 2 + i % 3 * 0.8, if i % 2 == 0 then ICE else FROST, z * 6, 0, -x * 6)
	end)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 5, 10, -1, { { "arm", nil, 1.9, s }, { "sway", "z", 0.12, 1.7, s } })
		k.egg(s * 6.2, 8.8, -1.6, 4.2, 5.6, 4.4, FUR, nil, 14, 0, s * 26)
		k.tube(s * 7.2, 6.9, -2.4, 4, 1, NAVY, nil, 24, 0, s * 24)
		k.tube(s * 7.2, 7.4, -2.2, 4.1, 0.35, GOLD, M.Metal, 24, 0, s * 24)
		k.group("hand" .. side, "arm" .. side, s * 7.6, 6, -3, { { "sway", "x", 0.16, 2, s } })
		k.egg(s * 8, 4.8, -4, 3.6, 1.8, 5.2, DEEP, nil, 24, -s * 10)
		for i = -1, 1 do
			k.egg(s * 8.2 + i * 1.1, 3.8, -6.2, 1, 0.8, 1.6, SNOW, nil, 20)
		end
	end)
	k.use("handR") -- багор
	k.stick(9, 1.6, -5.4, 9.8, 16, -5, 0.55, rgb(150, 104, 66), M.Wood)
	k.stick(9.8, 16, -5, 9.9, 18.6, -5, 0.6, STEEL, M.Metal)
	k.horn({ { 9.8, 16.4, -5 }, { 11, 16.8, -5 }, { 11.6, 15.8, -5 }, { 11, 14.9, -5 } }, 0.55, 0.35, STEEL, M.Metal)
	k.use("handL") -- цепь
	for i = 0, 5 do
		k.hoop(-9 - i * 0.3, 4 - i * 0.55, -6 - i * 0.2, 0.5, 0.26, STEEL, M.Metal, 6, i % 2 == 0)
	end
end
