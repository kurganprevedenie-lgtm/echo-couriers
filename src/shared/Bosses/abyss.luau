-- Адмирал Клякса: осьминог в медном водолазном шлеме и адмиральской треуголке.
return function(k)
	local M, rgb = k.M, k.rgb
	local SKIN, DEEP, PALE = rgb(122, 78, 214), rgb(78, 44, 152), rgb(206, 166, 255)
	local BRASS, DARK, SHINE = rgb(232, 160, 70), rgb(148, 88, 40), rgb(255, 220, 140)
	local AQUA, GLASS, NAVY, WHITE, RED = rgb(80, 240, 230), rgb(130, 220, 240), rgb(28, 40, 88), rgb(250, 250, 255), rgb(232, 66, 88)

	k.group("base", nil, 0, 0, 0)
	k.egg(0, 1.4, 0, 9, 2.8, 9, DEEP)
	for i = 1, 8 do -- щупальца: два сустава, присоски снизу
		local a = math.rad((i - 0.5) * 45)
		local x, z = math.sin(a), math.cos(a)
		local up = if i % 2 == 0 then 1 else 0
		k.group("t" .. i, "base", x * 3, 2.4, z * 3, { { "sway", "y", 0.13, 1.5, i }, { "sway", if math.abs(x) > math.abs(z) then "z" else "x", 0.07, 1.9, i * 1.7 } })
		k.horn({ { x * 2.4, 3, z * 2.4 }, { x * 5, 2.3 + up, z * 5 }, { x * 7.6, 1.6 + up * 1.6, z * 7.6 } }, 2.5, 2, SKIN)
		for j = 0, 3 do
			k.ball(x * (4 + j * 1.1), 3.3 + up * (0.4 + j * 0.3) - j * 0.2, z * (4 + j * 1.1), 0.7, if j % 2 == 0 then PALE else AQUA)
		end
		k.group("u" .. i, "t" .. i, x * 7.6, 1.6 + up * 1.6, z * 7.6, { { "sway", "y", 0.35, 1.5, i - 0.8 }, { "sway", if math.abs(x) > math.abs(z) then "z" else "x", 0.16, 1.9, i } })
		local sx, sz = -z, x
		k.horn({ { x * 7.6, 1.6 + up * 1.6, z * 7.6 }, { x * 9.6, 1.4 + up * 3, z * 9.6 }, { x * 10.9 + sx * 1.2, 2.2 + up * 3.4, z * 10.9 + sz * 1.2 }, { x * 10.4 + sx * 2.6, 3.6 + up * 3.2, z * 10.4 + sz * 2.6 }, { x * 9.4 + sx * 2.4, 3.9 + up * 3, z * 9.4 + sz * 2.4 } }, 1.7, 0.6, SKIN, nil, PALE)
		k.ball(x * 8.8, 2.4 + up * 2.4, z * 8.8, 0.6, AQUA)
	end

	k.group("body", "base", 0, 4, 0, { { "bob", 1.4, 0.35 }, { "sway", "z", 0.05, 0.9 } })
	k.egg(0, 6, 0, 8.4, 7, 7.8, SKIN)
	k.egg(0, 5.4, -1.6, 6, 5, 5.4, PALE)
	k.lamp(k.egg(0, 5.6, -3.9, 2.8, 2.8, 1.2, AQUA, M.Neon))
	k.group("heart", "body", 0, 5.6, -4, { { "beat", nil, 0.3 } })
	k.lamp(k.ball(0, 5.6, -4.3, 1.6, rgb(230, 255, 255), M.Neon))

	k.group("coat", "body", 0, 7, -3, nil, 1) -- броня 1: мундир с якорем
	k.both(function(s)
		k.egg(s * 2.2, 5.8, -3.1, 4, 6.2, 2.6, NAVY, nil, 0, -s * 24)
		k.box(s * 0.5, 5.9, -4.5, 0.4, 5, 0.4, SHINE, M.Metal, 0, 0, s * 4)
		for i = 0, 2 do
			k.ball(s * 1.5, 4.2 + i * 1.5, -4.5, 0.65, SHINE, M.Metal)
		end
		k.egg(s * 4.3, 8.7, -0.6, 3.2, 1.2, 3.4, SHINE, M.Metal, 0, 0, -s * 16) -- эполеты
		for i = -2, 2 do
			k.stick(s * 5.4, 8.2, -0.6 + i * 0.6, s * 5.8, 6.9, -0.6 + i * 0.6, 0.3, SHINE, M.Metal)
		end
	end)
	k.hoop(0, 7.7, -4.9, 0.5, 0.3, SHINE, M.Metal, 8, true)
	k.box(0, 6, -4.95, 0.5, 3, 0.4, SHINE, M.Metal)
	k.box(0, 6.8, -4.95, 1.9, 0.4, 0.4, SHINE, M.Metal)
	k.both(function(s)
		k.stick(0, 4.6, -4.95, s * 1.4, 5.4, -4.95, 0.45, SHINE, M.Metal)
	end)

	k.group("head", "body", 0, 9.6, 0, { { "look" } })
	k.tube(0, 9.7, 0, 9, 1.2, DARK, M.Metal) -- ворот шлема
	k.ring(12, 4.2, function(_, x, z)
		k.ball(x, 10.4, z, 0.7, SHINE, M.Metal)
	end)
	k.egg(0, 14.4, 0.4, 11, 10.2, 10, BRASS, M.Metal)
	k.egg(0, 14.4, -0.6, 8.6, 8, 9, DEEP)
	k.egg(0, 14.6, -1, 7.8, 7, 8.6, SKIN)
	k.hoop(0, 14.4, -3.7, 3.95, 1, DARK, M.Metal, 18, true)
	k.hoop(0, 14.4, -4.1, 3.75, 0.5, SHINE, M.Metal, 18, true)
	k.ring(8, 3.95, function(_, x, y)
		k.ball(x, 14.4 + y, -4.2, 0.75, SHINE, M.Metal)
	end, 22)
	k.both(function(s)
		k.eye(s * 1.6, 15.7, -4.5, 2.3, s, NAVY, 24)
		k.ball(s * 2.7, 13.9, -4.4, 0.9, rgb(255, 130, 190))
		k.disc(s * 5.4, 14.6, 0.4, 3.2, 0.9, DARK, M.Metal, 0, 90) -- боковые иллюминаторы
		k.disc(s * 5.75, 14.6, 0.4, 2.3, 0.6, GLASS, M.Neon, 0, 90)
		k.box(s * 6.05, 14.6, 0.4, 0.2, 2.6, 0.25, DARK, M.Metal)
		k.box(s * 6.05, 14.6, 0.4, 0.2, 0.25, 2.6, DARK, M.Metal)
		-- шланги
		k.horn({ { s * 2.6, 17.4, 4.4 }, { s * 4, 18.4, 6 }, { s * 4.2, 14.6, 7 }, { s * 3, 10, 6 }, { s * 1.6, 8, 3.8 } }, 1, 1, rgb(52, 60, 84), nil, AQUA)
	end)
	k.egg(0, 12.6, -4.5, 3.6, 1.8, 1.4, rgb(48, 20, 80))
	k.teeth(5, 2.6, 13.3, -5, 0.55, -1)
	k.group("jaw", "head", 0, 12.4, -2, { { "jaw", nil, 0.34 } })
	k.egg(0, 11.8, -4.4, 3.8, 1.3, 1.8, PALE)
	k.teeth(4, 2, 12.2, -5.1, 0.5, 1)
	for i = -2, 2 do -- борода из щупалец
		k.horn({ { i * 0.8, 11.6, -4.9 }, { i * 1.05, 10.4, -5.4 }, { i * 1.2, 9.5 + math.abs(i) * 0.3, -5.1 } }, 0.75, 0.4, SKIN, nil, PALE)
	end

	k.group("hat", "head", 0, 19, 0.4, { { "sway", "z", 0.06, 1.9 } }, 2) -- броня 2: треуголка, перископ и прожектор
	k.egg(0, 19.6, 0.4, 7.4, 2.8, 6.6, NAVY)
	k.egg(0, 20.6, -1.6, 10, 4.2, 1.5, NAVY, nil, 8)
	k.egg(0, 20.2, 2.4, 9, 3.4, 1.4, NAVY, nil, -8)
	k.horn({ { -4.9, 20.4, -1.8 }, { -3, 22, -2 }, { 0, 22.8, -2 }, { 3, 22, -2 }, { 4.9, 20.4, -1.8 } }, 0.5, 0.5, SHINE, M.Metal)
	k.disc(0, 20.9, -2.5, 1.9, 0.4, SHINE, M.Metal)
	k.lamp(k.ball(0, 20.9, -2.8, 1, RED, M.Neon))
	k.tube(3.2, 22.6, 1.4, 0.9, 5, BRASS, M.Metal)
	k.stick(3.2, 25, 1.8, 3.2, 25, -0.4, 1.2, BRASS, M.Metal)
	k.lamp(k.disc(3.2, 25, -0.5, 0.9, 0.2, AQUA, M.Neon))
	k.horn({ { -3, 21.4, 0.6 }, { -4.2, 23.6, 1.4 }, { -6, 24.6, 2 }, { -7.4, 23.8, 2.4 } }, 1.5, 0.6, WHITE, nil, RED) -- перо
	k.group("lamp", "head", 0, 18.6, -4, { { "sway", "x", 0.14, 1.6 }, { "sway", "z", 0.16, 1.2 } }) -- удочка
	k.horn({ { 0, 19, -2.8 }, { 0, 20.4, -5.4 }, { 0, 19.6, -7.6 } }, 0.5, 0.35, DEEP)
	k.lamp(k.ball(0, 18.7, -8, 1.6, rgb(255, 250, 160), M.Neon))
	k.hoop(0, 18.7, -8, 0.95, 0.2, BRASS, M.Metal, 8)

	k.both(function(s) -- две руки-щупальца с рубильником и подзорной трубой
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 3.8, 7.4, -0.6, { { "arm", nil, 1.7, s }, { "sway", "z", 0.12, 1.6, s } })
		k.horn({ { s * 3.4, 7.2, -0.6 }, { s * 6.2, 7.6, -1.4 }, { s * 8.6, 9.8, -2.4 }, { s * 9.4, 12.4, -3 } }, 2, 1.3, SKIN)
		for i = 0, 2 do
			k.ball(s * (6.4 + i * 1.2), 8.8 + i * 1.3, -2.4 - i * 0.4, 0.7, AQUA)
		end
		k.group("hand" .. side, "arm" .. side, s * 9.4, 12.4, -3, { { "sway", "z", 0.18, 2.1, s } })
		k.horn({ { s * 9.4, 12.4, -3 }, { s * 10.4, 13.6, -3.2 }, { s * 9.8, 14.8, -3.4 }, { s * 8.6, 14.4, -3.4 } }, 1.2, 0.7, SKIN, nil, PALE)
	end)
	k.use("handR")
	k.box(9.6, 14, -4, 2.2, 3, 0.9, rgb(70, 78, 104), M.Metal)
	k.lamp(k.ball(9, 13.2, -4.6, 0.6, AQUA, M.Neon))
	k.lamp(k.ball(10.2, 13.2, -4.6, 0.6, RED, M.Neon))
	k.stick(9.6, 14.4, -4.4, 9.6, 17.2, -5.4, 0.45, WHITE, M.Metal)
	k.ball(9.6, 17.4, -5.5, 1.2, RED)
	k.use("handL")
	k.stick(-9.4, 13.6, -2.6, -9.4, 14.2, -5.2, 1.7, BRASS, M.Metal)
	k.stick(-9.4, 14.2, -5.2, -9.4, 14.7, -7.4, 1.3, SHINE, M.Metal)
	k.lamp(k.disc(-9.4, 14.7, -7.5, 1.1, 0.2, AQUA, M.Neon, 12))
end
