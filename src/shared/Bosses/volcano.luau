-- Магмозавр: черепаха с настоящим вулканом вместо панциря, лава течёт по трещинам, на склонах пальмы.
return function(k)
	local M, rgb = k.M, k.rgb
	local SKIN, DEEP, BELLY = rgb(74, 150, 122), rgb(44, 98, 92), rgb(240, 214, 150)
	local ROCK, DARK, ASH = rgb(98, 74, 82), rgb(60, 46, 58), rgb(140, 112, 112)
	local LAVA, HOT, RED = rgb(255, 104, 24), rgb(255, 214, 80), rgb(224, 48, 32)
	local PALM, WOOD, CREAM = rgb(96, 190, 86), rgb(150, 104, 66), rgb(255, 246, 224)

	k.group("base", nil, 0, 0, 0)
	k.both(function(s)
		for _, e in { -1, 1 } do -- лапы
			k.group("leg" .. s .. e, "base", s * 5.2, 5, e * 4 + 0.6, { { "sway", "x", 0.06, 1.6, s * e } })
			k.egg(s * 5.8, 3.6, e * 4.4 + 0.6, 4.6, 6.6, 4.6, SKIN)
			k.egg(s * 6.2, 1, e * 4.6 - 0.2, 4.6, 2.2, 5.4, DEEP)
			for i = -1, 1 do
				k.egg(s * 6.2 + i * 1.3, 0.7, e * 4.6 - 2.8, 1.1, 1.2, 1.4, CREAM)
			end
			for i = 0, 2 do
				k.egg(s * 7.8, 4.6 - i * 1.1, e * 4.4 + (i - 1) * 0.9 + 0.6, 0.6, 1, 1, DEEP)
			end
		end
	end)
	k.group("tail", "base", 0, 4, 6, { { "sway", "y", 0.3, 2 } })
	k.horn({ { 0, 4.4, 6 }, { 0, 3.6, 8.6 }, { 0, 3.8, 10.6 } }, 2.4, 1.3, SKIN, nil, DEEP)
	k.lamp(k.egg(0, 4.4, 11.4, 1.6, 2.2, 1.6, LAVA, M.Neon))

	k.group("body", "base", 0, 5, 0.6, { { "bob", 1.5, 0.22 }, { "sway", "z", 0.03, 1 } })
	k.egg(0, 5.4, 0.6, 13, 5.6, 13, SKIN)
	k.egg(0, 5, -0.8, 11, 4.4, 11, BELLY)
	k.tube(0, 7, 0.8, 14.4, 1.4, DARK, M.Slate)
	k.ring(14, 7, function(i, x, z, a) -- кромка панциря
		k.egg(x, 7, 0.8 + z, 2.6, 1.8, 2, if i % 2 == 0 then ASH else ROCK, M.Slate, 0, a)
	end)
	for i = 0, 5 do -- вулкан ступенями
		k.tube(0, 8.3 + i * 1.5, 0.8, 13 - i * 1.7, 1.7, if i % 2 == 0 then ROCK else DARK, M.Slate, 0, i * 20)
	end
	k.tube(0, 17.2, 0.8, 5, 1.2, ASH, M.Slate)
	k.lamp(k.tube(0, 17.7, 0.8, 3.9, 0.4, LAVA, M.Neon))
	k.ring(9, 2.3, function(i, x, z)
		k.box(x, 17.8, 0.8 + z, 1.2, 1 + i % 3 * 0.5, 1.2, if i % 2 == 0 then ROCK else ASH, M.Slate, 0, i * 40)
	end)
	k.ring(6, 1, function(i, x, z) -- реки лавы
		local list = {}
		for j = 0, 5 do
			local r = 2 + j * 0.92
			local bend = math.sin(j * 1.9 + i) * 0.5
			table.insert(list, { x * r - z * bend, 17.5 - j * 1.55, 0.8 + z * r + x * bend })
		end
		k.horn(list, 0.9, 1.3, LAVA, M.Neon, rgb(255, 148, 40))
	end, 30)
	for _, q in { { 5, 11.4, 3.4, 1 }, { -5.2, 11.2, 2, 1.2 }, { -3.2, 13.4, 4.4, 0.8 } } do -- пальмы
		local x, y, z, s = q[1], q[2], q[3], q[4]
		k.horn({ { x, y - 1, z }, { x * 1.1, y + 1 * s, z }, { x * 1.25, y + 2.6 * s, z } }, 0.6 * s, 0.45 * s, WOOD, M.Wood)
		k.ring(6, 1.2 * s, function(_, a, b, turn)
			k.egg(x * 1.25 + a, y + 2.6 * s, z + b, 0.8 * s, 0.25, 2.6 * s, PALM, M.Grass, 22, turn)
		end)
	end
	k.lamp(k.egg(0, 8.6, -5.6, 3.4, 2.8, 1.6, LAVA, M.Neon)) -- жерло-сердце спереди
	k.group("heart", "body", 0, 8.6, -5.8, { { "beat", nil, 0.3 } })
	k.lamp(k.ball(0, 8.6, -6, 1.7, HOT, M.Neon))

	k.group("plates", "body", 0, 10, 0, nil, 1) -- броня 1: плиты панциря
	k.ring(7, 6, function(i, x, z, a)
		k.box(x, 9.4, 0.8 + z, 3.6, 3.4, 1, if i % 2 == 0 then DEEP else SKIN, M.Slate, -32, a)
		k.box(x * 1.05, 9.6, 0.8 + z * 1.05, 2.2, 2, 1, ASH, M.Slate, -32, a)
		k.gem(x * 1.08, 9.8, 0.8 + z * 1.08, 0.9, 2.2, HOT, z * 7, 0, -x * 7)
	end, 180 / 7)

	k.group("neck", "body", 0, 6, -5, { { "sway", "x", 0.05, 1.5 } })
	k.stick(0, 6, -4.6, 0, 11.4, -8, 4, SKIN)
	k.egg(0, 8.4, -7.8, 3.2, 6, 2.6, BELLY, nil, 32)
	for i = 0, 2 do
		k.box(0, 9.6 + i * 1.2, -5 - i * 0.6, 1.1, 1.1, 1.1, LAVA, M.Neon, 45, 0, 45)
	end
	k.group("head", "neck", 0, 12, -8.4, { { "look" } })
	k.egg(0, 14, -8.8, 7.4, 6.2, 7, SKIN)
	k.egg(0, 13, -11.4, 5.4, 3.4, 4.6, rgb(104, 182, 144)) -- клюв-морда
	k.both(function(s)
		k.eye(s * 1.9, 15.4, -11.4, 2.2, s, DEEP, 24)
		k.ball(s * 0.9, 13.9, -13.5, 0.5, DARK)
		k.ball(s * 3.1, 13.2, -10.6, 1.2, rgb(255, 150, 90))
		for i = 0, 2 do
			k.egg(s * (3.2 - i * 0.2), 15 + i * 0.9, -8.6 + i * 1.1, 1, 1.2, 1.2, DEEP)
		end
	end)
	k.egg(0, 11.9, -11.4, 4.4, 1.4, 3.8, rgb(110, 26, 30))
	k.teeth(5, 3.2, 12.2, -13, 0.75, -1, CREAM, 1.2)
	k.group("jaw", "head", 0, 12, -8.8, { { "jaw", nil, 0.5 } })
	k.egg(0, 11, -11, 4.8, 1.9, 4.6, SKIN)
	k.lamp(k.egg(0, 11.6, -11.4, 3, 0.8, 3, LAVA, M.Neon))
	k.teeth(4, 2.8, 11.6, -12.8, 0.65, 1, CREAM, 1.2)
	k.group("horns", "head", 0, 16.6, -8.6, { { "sway", "z", 0.03, 2 } }, 2) -- броня 2: каменный шлем с рогами
	k.egg(0, 16.4, -8.4, 7.2, 3, 6, DARK, M.Slate)
	k.box(0, 16.4, -11.4, 4.6, 1, 1, ASH, M.Slate, 16)
	k.lamp(k.box(0, 17, -11.6, 1.2, 1.2, 0.6, HOT, M.Neon, 16, 0, 45))
	k.both(function(s)
		k.horn({ { s * 2.6, 17, -8.6 }, { s * 4.6, 18.6, -9 }, { s * 5.4, 20.6, -10 }, { s * 4.8, 22.2, -11 } }, 1.7, 0.6, ASH, M.Slate, LAVA)
	end)
	k.gem(0, 17.2, -8.4, 1.4, 3, HOT, 12)

	k.both(function(s) -- передние ласты-кулаки
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 5.4, 7, -5, { { "arm", nil, 1.5, s }, { "sway", "z", 0.1, 1.6, s } })
		k.stick(s * 5, 7, -5, s * 8.8, 8, -7.4, 2.6, SKIN)
		k.group("hand" .. side, "arm" .. side, s * 8.8, 8, -7.4, { { "sway", "x", 0.14, 1.9, s } })
		k.egg(s * 9.6, 8.6, -8.2, 4, 4, 3.8, DARK, M.Slate)
		k.lamp(k.ball(s * 9.6, 8.8, -9.6, 1.8, LAVA, M.Neon))
		for i = -1, 1 do
			k.box(s * 9.6 + i * 1.2, 10.2, -9.2, 1, 1.2, 1.2, ASH, M.Slate, 20)
		end
	end)
	k.group("smoke", "body", 0, 19, 0.8, { { "bob", 1.8, 0.4 }, { "sway", "z", 0.1, 1.2 } })
	for i = 0, 4 do
		k.ball(math.sin(i * 2) * 1.3, 19.6 + i * 1.2, 0.8 + math.cos(i * 2) * 1.1, 2.6 - i * 0.25, if i % 2 == 0 then rgb(120, 108, 120) else rgb(160, 146, 154))
	end
end
