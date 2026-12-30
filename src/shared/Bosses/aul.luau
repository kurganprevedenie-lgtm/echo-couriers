-- Каменный Дэв: рогатый горный великан, на плечах сосны и снег, на поясе ковёр, в руке дубина с башней.
return function(k)
	local M, rgb = k.M, k.rgb
	local ROCK, DARK, PALE = rgb(142, 132, 124), rgb(92, 84, 86), rgb(184, 172, 158)
	local MOSS, PINE, SNOW, WOOD = rgb(118, 158, 74), rgb(44, 112, 74), rgb(248, 252, 255), rgb(122, 82, 54)
	local EMBER, RED, GOLD, NAVY, HORN = rgb(255, 140, 50), rgb(188, 44, 48), rgb(240, 190, 86), rgb(40, 58, 104), rgb(240, 222, 186)

	local function pine(x, y, z, s)
		k.tube(x, y + 0.4 * s, z, 0.5 * s, 1.2 * s, WOOD, M.Wood)
		for i = 0, 2 do
			k.tube(x, y + (1.2 + i * 0.85) * s, z, (2.4 - i * 0.7) * s, 0.75 * s, PINE, M.Grass)
			k.egg(x, y + (1.55 + i * 0.85) * s, z, (2 - i * 0.6) * s, 0.4 * s, (2 - i * 0.6) * s, SNOW)
		end
	end
	local function house(x, y, z, s) -- домик аула на плече
		k.box(x, y + 0.8 * s, z, 2.2 * s, 1.7 * s, 2 * s, PALE, M.Cobblestone)
		k.box(x, y + 1.75 * s, z, 2.5 * s, 0.3 * s, 2.3 * s, WOOD, M.Wood)
		k.box(x, y + 0.8 * s, z - 1.02 * s, 0.6 * s, 0.7 * s, 0.12, rgb(255, 214, 110), M.Neon)
	end

	k.group("base", nil, 0, 0, 0)
	k.egg(0, 0.4, 0.4, 12, 1.6, 10, DARK, M.Slate)
	k.both(function(s)
		k.group("leg" .. s, "base", s * 3, 6, 0.4, { { "sway", "x", 0.03, 1.2, s * 1.5 } })
		k.box(s * 3.2, 4, 0.5, 4, 5, 4.4, ROCK, M.Slate, 4, s * 10, s * 6)
		k.box(s * 3.3, 4.6, -1.8, 3, 2.2, 0.8, PALE, M.Slate, 8, s * 6, s * 10)
		k.box(s * 3.6, 1.2, -0.8, 4.8, 2.4, 6.4, DARK, M.Slate, 0, -s * 8)
		for i = -1, 1 do
			k.box(s * 3.9 + i * 1.5, 0.8, -4.2, 1.3, 1.5, 1.4, PALE, M.Slate, 0, i * 8)
		end
		k.egg(s * 3.6, 2.5, -0.4, 4.6, 0.6, 4.4, MOSS, M.Grass)
	end)

	k.group("body", "base", 0, 6, 0.4, { { "sway", "z", 0.035, 1 }, { "bob", 1.5, 0.16 } })
	k.egg(0, 10.4, 0.6, 12, 10, 8.4, ROCK, M.Slate)
	k.box(0, 7.4, 0.4, 8.6, 3.6, 6.8, DARK, M.Slate, 0, 0, 2)
	k.both(function(s) -- каменные плиты груди и плеч
		k.box(s * 2.5, 12.2, -2.9, 4.6, 4, 2, PALE, M.Slate, 10, -s * 14, s * 7)
		k.box(s * 5.4, 14, 0.4, 5, 3.4, 6, ROCK, M.Slate, 0, s * 8, -s * 14)
		k.egg(s * 5.2, 15.7, 0.4, 5.2, 1.4, 5.6, MOSS, M.Grass, 0, 0, -s * 14)
		k.egg(s * 4.6, 16.2, 1.4, 3.6, 1, 3.4, SNOW, nil, 0, 0, -s * 10)
		k.box(s * 4.2, 9.2, -2.6, 2.6, 2.6, 1.6, ROCK, M.Slate, 0, -s * 24, s * 12)
	end)
	pine(6.6, 15.4, 1.2, 1.15)
	pine(4.6, 15.8, 2.6, 0.9)
	pine(-4.4, 15.8, 2.8, 0.8)
	house(-6.4, 15.2, 0.6, 1.15)
	for i, q in { { -1, 8.7, -3.9, 40 }, { 0.8, 9.7, -4, -30 }, { -0.4, 13.4, -4.1, 14 }, { 1.6, 14, -3.8, -60 } } do -- светящиеся трещины
		k.lamp(k.box(q[1], q[2], q[3], 0.4, 2.1, 0.3, EMBER, M.Neon, 0, 0, q[4]))
	end
	k.lamp(k.egg(0, 11.2, -3.4, 3.2, 3.4, 1.8, EMBER, M.Neon))
	k.group("heart", "body", 0, 11.2, -3.6, { { "beat", nil, 0.35 } })
	k.lamp(k.ball(0, 11.2, -4, 1.9, rgb(255, 224, 120), M.Neon))
	k.group("belt", "body", 0, 7, 0, { { "sway", "x", 0.03, 1.6 } }) -- ковёр с узором
	k.tube(0, 7.2, 0.3, 9.8, 1, WOOD, M.Fabric)
	k.box(0, 4.8, -4.4, 4.6, 5, 0.4, RED, M.Fabric, 4)
	k.box(0, 4.8, -4.65, 3.6, 4, 0.2, NAVY, M.Fabric, 4)
	k.box(0, 4.8, -4.8, 1.8, 1.8, 0.2, GOLD, M.Fabric, 4, 0, 45)
	k.box(0, 4.8, -4.95, 1, 1, 0.2, RED, M.Fabric, 4, 0, 45)
	for i = -3, 3 do
		k.stick(i * 0.65, 2.4, -4.55, i * 0.68, 1.5, -4.6, 0.25, GOLD)
	end
	k.disc(0, 7.3, -4.8, 1.9, 0.5, GOLD, M.Metal)

	k.group("shield", "body", 0, 11, -4, nil, 1) -- броня 1: круглый щит с чеканкой
	k.disc(0, 11.3, -5, 6.6, 0.6, rgb(120, 78, 50), M.Wood)
	k.hoop(0, 11.3, -5.3, 3.2, 0.6, GOLD, M.Metal, 18, true)
	k.ring(8, 2.1, function(i, x, y, a)
		k.stick(x * 0.4, 11.3 + y * 0.4, -5.4, x * 1.25, 11.3 + y * 1.25, -5.4, 0.35, GOLD, M.Metal)
		k.ball(x * 1.0, 11.3 + y * 1.0, -5.5, 0.6, if i % 2 == 0 then RED else rgb(70, 190, 200))
	end, 22)
	k.ball(0, 11.3, -5.4, 1.9, GOLD, M.Metal)

	k.group("head", "body", 0, 15.2, -1, { { "look" } })
	k.box(0, 18, -1.2, 6.6, 5.4, 5.6, ROCK, M.Slate)
	k.egg(0, 18, -1.2, 8, 6.2, 6.4, ROCK, M.Slate)
	k.box(0, 20, -3.8, 6.2, 1.5, 1.8, DARK, M.Slate, 12)
	k.both(function(s)
		k.eye(s * 1.6, 18.5, -4.3, 1.95, s, DARK, 22)
		k.box(s * 3.7, 17.8, -1, 1.2, 1.9, 1.4, PALE, M.Slate, 0, 0, s * 14)
		k.hoop(s * 4.2, 16.6, -1, 0.5, 0.25, GOLD, M.Metal, 8, true)
	end)
	k.box(0, 17.4, -4.6, 1.7, 1.9, 1.5, PALE, M.Slate, 14)
	k.box(0, 16, -3.8, 4, 1.2, 1.2, rgb(66, 40, 40))
	k.both(function(s) -- клыки
		k.horn({ { s * 1.5, 15.9, -4.5 }, { s * 1.7, 17, -4.8 }, { s * 1.6, 17.6, -4.7 } }, 0.7, 0.3, HORN)
	end)
	k.group("jaw", "head", 0, 15.6, -1.6, { { "jaw", nil, 0.4 } })
	k.box(0, 14.9, -3, 5, 1.5, 3.4, DARK, M.Slate)
	k.teeth(5, 3, 15.6, -4.4, 0.6, 1, HORN)
	for i = -3, 3 do -- борода из мха
		k.egg(i * 0.85, 13.4 - (3 - math.abs(i)) * 0.45, -4 + math.abs(i) * 0.25, 1.4, 3.6 - math.abs(i) * 0.4, 1.3, if i % 2 == 0 then MOSS else rgb(92, 132, 62), M.Grass)
	end
	k.group("crown", "head", 0, 20.6, -0.8, { { "sway", "z", 0.03, 1.4 } }, 2) -- броня 2: папаха с рогами
	k.tube(0, 21.6, -0.8, 7.2, 2.4, rgb(70, 52, 50), M.Fabric)
	k.ring(11, 3.3, function(i, x, z)
		k.ball(x, 21.4 + i % 2 * 0.6, -0.8 + z, 1.6, if i % 2 == 0 then rgb(92, 70, 64) else rgb(70, 52, 50), M.Fabric)
	end)
	k.egg(0, 22.9, -0.8, 6.8, 1.4, 6.8, SNOW)
	k.disc(0, 21.6, -4.8, 1.7, 0.5, GOLD, M.Metal)
	k.lamp(k.ball(0, 21.6, -5.1, 0.9, EMBER, M.Neon))
	k.both(function(s) -- витые рога тура
		k.horn({ { s * 2.8, 22, -0.8 }, { s * 5, 23.8, -0.4 }, { s * 7.2, 23.6, 0.4 }, { s * 8, 21.6, 0.2 }, { s * 7, 20, -0.8 }, { s * 5.9, 20.4, -1.6 } }, 2, 0.6, HORN, nil, rgb(206, 176, 132))
	end)

	k.both(function(s)
		local side = if s > 0 then "R" else "L"
		k.group("arm" .. side, "body", s * 6.2, 13.6, 0, { { "arm", nil, 2.2, s }, { "sway", "x", 0.06, 1.3, s } })
		k.box(s * 7.2, 11.4, -0.2, 3.4, 5, 3.6, ROCK, M.Slate, 6, 0, s * 12)
		k.lamp(k.ball(s * 7.7, 8.8, -0.8, 2.4, EMBER, M.Neon))
		k.box(s * 8, 6.6, -1.8, 4, 4.4, 4, DARK, M.Slate, 24, 0, s * 4)
		k.tube(s * 8, 7.4, -1.6, 5, 1, GOLD, M.Metal, 24)
		k.group("hand" .. side, "arm" .. side, s * 8.1, 4.8, -2.8, { { "sway", "z", 0.1, 1.7, s } })
		k.box(s * 8.1, 3.9, -3.2, 4.2, 3.2, 4, PALE, M.Slate, 14, 0, s * 4)
		for i = -1, 1 do
			k.box(s * 8.1 + i * 1.3, 3, -5, 1.15, 2, 1.5, ROCK, M.Slate, 24)
		end
	end)
	k.use("handR") -- дубина-башня
	k.stick(8.1, 3.6, -6.4, 9.4, 12.4, -7.4, 1.3, WOOD, M.Wood)
	k.box(9.7, 15.2, -7.7, 4, 6.4, 4, PALE, M.Cobblestone, -6, 0, -8)
	k.box(10.1, 18.6, -8, 4.8, 0.9, 4.8, WOOD, M.Wood, -6, 0, -8)
	k.both(function(s)
		k.both(function(e)
			k.box(10.2 + s * 1.8, 19.6, -8.1 + e * 1.8, 1.2, 1.4, 1.2, PALE, M.Cobblestone, -6, 0, -8)
		end)
	end)
	k.lamp(k.box(9.7, 15.8, -9.75, 1, 1.5, 0.3, EMBER, M.Neon, -6, 0, -8))
end
