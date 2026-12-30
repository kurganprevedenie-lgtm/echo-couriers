-- Друзодон: каменный дракон, заросший кристаллами. Грудь светится, крылья из самоцветных пластин.
return function(k)
	local M, rgb = k.M, k.rgb
	local ROCK, DARK, PALE = rgb(92, 84, 118), rgb(58, 52, 80), rgb(146, 136, 170)
	local VIOLET, PINK, CYAN, MINT, GOLD = rgb(178, 84, 255), rgb(255, 118, 214), rgb(76, 214, 255), rgb(92, 255, 206), rgb(255, 204, 92)
	local CREAM = rgb(250, 240, 226)
	local GEMS = { VIOLET, CYAN, PINK, MINT }
	local gem = k.gem

	k.group("base", nil, 0, 0, 0)
	k.both(function(s) -- задние лапы и хвост
		k.egg(s * 4, 3.4, 2.6, 5, 6.6, 6.4, ROCK, M.Slate)
		k.egg(s * 4.6, 1, -0.6, 3.8, 2, 5, DARK, M.Slate)
		for i = -1, 1 do
			k.horn({ { s * 4.6 + i * 1.2, 0.8, -2.6 }, { s * 4.6 + i * 1.3, 0.7, -3.9 } }, 0.9, 0.35, CREAM)
		end
		k.box(s * 5.9, 4.6, 2.4, 0.9, 3, 3.2, PALE, M.Slate, 10, 0, s * 12)
		gem(s * 6, 5, 3.4, 0.9, 2.6, GEMS[2 + s], 10, 0, -s * 50)
	end)
	k.group("tail1", "base", 0, 3, 5, { { "sway", "y", 0.16, 1.2 } })
	k.egg(0, 2.8, 7, 4.6, 4.2, 5.6, ROCK, M.Slate)
	gem(0, 4.4, 7, 1, 2.6, VIOLET, -20)
	k.group("tail2", "tail1", 0, 2.4, 9.2, { { "sway", "y", 0.22, 1.2, -0.7 } })
	k.egg(0, 2.2, 11, 3.2, 3, 5, DARK, M.Slate)
	gem(0, 3.2, 10.6, 0.8, 2, CYAN, -20)
	k.group("tail3", "tail2", 0, 2, 13, { { "sway", "y", 0.3, 1.2, -1.4 } })
	k.egg(0, 1.9, 14, 2.2, 2, 3.4, ROCK, M.Slate)
	k.ring(5, 0.8, function(i, x, z, a)
		gem(x, 1.9 + z, 15.4, 0.8, 2.8, GEMS[i % 4 + 1], 90 + z * 40, x * -40)
	end)

	k.group("body", "base", 0, 5, 1, { { "bob", 1.7, 0.18 }, { "sway", "z", 0.025, 1.1 } })
	k.egg(0, 7.6, 1, 9.6, 9.8, 9, ROCK, M.Slate)
	k.egg(0, 10.6, 0.2, 7.6, 6.6, 6.8, ROCK, M.Slate)
	for i = 0, 4 do -- пластины брюха
		k.egg(0, 4.6 + i * 1.6, -2.75 - math.sin(i * 0.8) * 0.75, 5.4 - math.abs(i - 1.6) * 0.6, 1.7, 1.9, if i % 2 == 0 then PALE else rgb(170, 160, 196), M.Slate)
	end
	k.lamp(k.egg(0, 9.6, -2.7, 3.6, 3.6, 2, CYAN, M.Neon)) -- сердце-кристалл
	k.group("heart", "body", 0, 9.6, -3, { { "beat", nil, 0.3 }, { "spin", "z", 0.7 } })
	k.lamp(k.box(0, 9.6, -3.6, 1.7, 1.7, 1, rgb(220, 255, 255), M.Neon, 0, 0, 45))
	k.lamp(k.box(0, 9.6, -3.5, 1.7, 1.7, 1, MINT, M.Neon))

	k.group("chest", "body", 0, 9.6, -3, nil, 1) -- броня 1: каменный нагрудник с самоцветами
	k.both(function(s)
		k.box(s * 1.7, 9.7, -3.7, 3.3, 4.6, 1, DARK, M.Slate, 8, -s * 24, s * 6)
		k.box(s * 1.8, 11.6, -3.8, 3, 0.5, 1.1, GOLD, M.Metal, 8, -s * 24, s * 6)
		k.box(s * 1.8, 7.8, -3.9, 2.8, 0.5, 1.1, GOLD, M.Metal, 8, -s * 24, s * 6)
		gem(s * 2.4, 9.9, -4, 0.9, 2.2, GEMS[3 + s], -70, 0, s * -30)
		gem(s * 1.3, 8.8, -4.2, 0.7, 1.7, GEMS[3 - s], -76, 0, s * 26)
	end)
	k.ball(0, 9.7, -4.7, 1.7, GOLD, M.Metal)
	k.lamp(k.ball(0, 9.7, -5.1, 1.2, PINK, M.Neon))

	k.group("ridge", "body", 0, 12, 4, { { "sway", "x", 0.02, 3 } }, 2) -- броня 2: гребень на спине
	for i = 0, 5 do
		local y, z = 13.6 - i * 1.5, 3.2 + i * 0.95 - (if i > 3 then 0.6 else 0)
		gem(0, y, z, 1.7 - i * 0.12, 5.4 - i * 0.5, GEMS[i % 4 + 1], 34 + i * 9)
		k.both(function(s)
			gem(s * 1.7, y - 0.6, z - 0.3, 1, 3.2 - i * 0.25, GEMS[(i + 2) % 4 + 1], 32 + i * 9, 0, -s * 24)
		end)
	end

	k.group("neck", "body", 0, 12.6, -0.8, { { "sway", "x", 0.05, 1.5 } })
	k.egg(0, 13.8, -1.4, 4.8, 5, 5, ROCK, M.Slate)
	k.egg(0, 13.2, -3, 3.4, 3.4, 2.2, PALE, M.Slate)
	k.group("head", "neck", 0, 15.6, -1.6, { { "look" } })
	k.egg(0, 17.4, -1.4, 6.8, 5.4, 6.2, ROCK, M.Slate)
	k.egg(0, 16.5, -5, 5, 3, 5, PALE, M.Slate) -- морда
	k.egg(0, 17.6, -5.6, 3.8, 1.4, 3.6, ROCK, M.Slate)
	k.both(function(s)
		k.eye(s * 1.9, 18.2, -3.9, 2.1, s, DARK, 24)
		k.egg(s * 0.9, 17.5, -7.2, 0.7, 0.5, 0.5, DARK) -- ноздри
		k.horn({ { s * 2, 19.4, -0.6 }, { s * 3.2, 21.6, 0.4 }, { s * 3.4, 23.6, 2 }, { s * 2.6, 24.9, 3.4 } }, 1.7, 0.6, GOLD, M.Metal, CREAM) -- рога
		gem(s * 3, 17.6, 0.2, 1, 3, GEMS[2 + s], 30, 0, -s * 66)
		gem(s * 2.7, 16.4, 0.8, 0.8, 2.4, GEMS[3 + s], 40, 0, -s * 82)
		k.box(s * 2.6, 16.6, -3.6, 0.8, 1.4, 2.6, DARK, M.Slate, 0, s * 12)
	end)
	gem(0, 19.6, -1.8, 1.4, 3.6, VIOLET, 10)
	gem(0.9, 19.4, -0.6, 0.9, 2.4, PINK, 16, 0, -16)
	gem(-0.9, 19.4, -0.6, 0.9, 2.4, CYAN, 16, 0, 16)
	k.egg(0, 15.6, -4.6, 4, 1.4, 4.6, rgb(70, 26, 70))
	k.teeth(7, 4, 15.6, -7, 0.85, -1, CYAN, 1.6)
	k.group("jaw", "head", 0, 15.4, -2.4, { { "jaw", nil, 0.5 } })
	k.egg(0, 14.4, -4.6, 4.4, 1.7, 5, ROCK, M.Slate)
	k.egg(0, 14.9, -4.8, 3.2, 0.9, 3.8, rgb(226, 90, 150))
	k.teeth(6, 3.5, 14.8, -6.6, 0.75, 1, CYAN, 1.5)
	gem(0, 13.4, -6.2, 0.8, 1.8, MINT, 200)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 4.4, 10.6, -0.6, { { "arm", nil, 1.9, s }, { "sway", "x", 0.08, 1.5, s } })
		k.egg(s * 5, 10.4, -0.6, 3.8, 3.8, 4, ROCK, M.Slate)
		k.stick(s * 5.4, 9.8, -1, s * 7, 6.6, -3, 2.3, DARK, M.Slate)
		gem(s * 5.8, 11.6, -0.4, 1.2, 3.4, GEMS[2 + s], 0, 0, -s * 30)
		gem(s * 5, 12, 0.4, 0.8, 2.4, GEMS[3 + s], 14, 0, -s * 10)
		k.group("hand" .. side, "arm" .. side, s * 7, 6.4, -3.2, { { "sway", "z", 0.1, 2, s } })
		k.egg(s * 7.1, 5.6, -3.6, 3.2, 3, 3.4, ROCK, M.Slate)
		for i = -1, 1 do
			k.horn({ { s * 7.1 + i * 1, 5, -4.8 }, { s * 7.1 + i * 1.2, 3.9, -5.9 }, { s * 7.1 + i * 1.1, 3, -5.8 } }, 0.95, 0.4, CYAN, M.Glass)
		end
		-- крыло: рука и пластины самоцветов
		k.group("wing" .. side, "body", s * 3, 12, 3, { { "sway", "z", 0.18, 1.9 * s, 0 }, { "sway", "y", 0.08, 1.9 } })
		k.horn({ { s * 2.6, 12, 3 }, { s * 6.4, 16.8, 4.6 }, { s * 11, 18.4, 5.4 }, { s * 14, 16.6, 5.8 } }, 1.4, 0.6, DARK, M.Slate)
		for i = 0, 4 do
			local u = i / 4
			local x, y = s * (5.4 + u * 7.4), 14.2 - u * 0.4 + math.sin(u * 3) * 1.6
			k.box(x, y, 4.6 + u * 1, 2, 5.6 - u * 1.6, 0.4, GEMS[i % 4 + 1], M.Glass, 6, s * -10, s * (10 + u * 26))
			k.box(x, y - 2.9 + u * 0.8, 4.6 + u * 1, 1.35, 1.35, 0.38, GEMS[i % 4 + 1], M.Glass, 6, s * -10, 45 + s * (10 + u * 26))
			k.stick(s * (6.4 + u * 6.4), 17 + math.sin(u * 3) * 0.9, 4.8 + u, x, y - 2, 4.7 + u, 0.34, GOLD, M.Metal)
		end
	end)
end
