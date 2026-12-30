-- Выступления жителей «Ночной кухни» (klarik9107). У каждого свой номер.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Усач: выходит важно, взбивает воздух венчиком и подбрасывает тост на лопатке.
	shows.kit_baty = {
		beat = 0.5,
		sounds = { { 0.4, "whoosh", 0.14, 0.9 }, { 1.4, "spoonA", 0.16, 1.2 }, { 1.9, "spoonB", 0.16, 1.2 }, { 2.4, "spoonA", 0.16, 1.4 }, { 3.2, "pan", 0.2, 1 }, { 4.4, "bell", 0.18, 1.1 } },
		colors = { rgb(255, 240, 220), rgb(236, 140, 70), rgb(226, 70, 66) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local whip = ramp(t, 1.3, 1.5) * (1 - ramp(t, 2.8, 3))
			local toss = bump(t, 3, 3.5) + bump(t, 3.7, 4.2)
			local party = ramp(t, 4.3, 4.5)
			return {
				root = move(-13 * (1 - e), hop(t * 2.2) * 0.3 * (1 - e) + party * hop(b) * 0.6, 0) * turn(0, -(1 - e) * PI / 2 + party * math.sin(b * PI / 2) * 0.4, whip * math.sin(t * 18) * 0.02),
				head = turn(whip * -0.2 + toss * 0.3, 0, math.sin(b * PI) * 0.06),
				armL = turn(whip * (0.3 + 0.18 * math.sin(t * 22)), 0, whip * math.cos(t * 22) * 0.18),
				armR = turn(toss * 0.5, 0, party * math.sin(b * PI) * 0.15),
			}
		end,
	}

	-- Жук Крышкин: рыцарь. Тяжёлые шаги, удар щитом, копьё вверх, поклон.
	shows.kit_klesh = {
		beat = 0.7,
		sounds = { { 0.3, "thud", 0.24, 0.6 }, { 0.8, "thud", 0.24, 0.55 }, { 1.3, "thud", 0.24, 0.6 }, { 2.2, "pan", 0.24, 0.7 }, { 3, "pan", 0.24, 0.8 }, { 4, "horn", 0.12, 1 } },
		colors = { rgb(70, 170, 110), rgb(230, 70, 66), rgb(255, 214, 110) },
		dance = function(t, b)
			local e = math.clamp(t / 1.6, 0, 1)
			local step = hop(t * 2) * (if e < 1 then 1 else 0)
			local bash = bump(t, 1.9, 2.5) + bump(t, 2.7, 3.3)
			local proud = ramp(t, 3.7, 4)
			return {
				root = move(13 * (1 - e), step * 0.35, bash * -1.2) * turn(-bump(t, 4.8, 5.8) * 0.3, (1 - ramp(t, 1.3, 1.8)) * PI / 2 - bash * 0.35, math.sin(t * 2 * PI) * 0.05 * (1 - e)),
				head = turn(proud * 0.12, 0, 0),
				armL = turn(bash * 0.5, 0, 0),
				armR = turn(0, 0, proud * 0.12) * move(0, proud * (0.6 + hop(b) * 0.3), 0),
				shake = bash * 0.25 + (if e < 1 then bump((t * 2) % 1, 0, 0.3) * 0.12 else 0),
			}
		end,
	}

	-- Рита: походка по подиуму, три позы под вспышки, крылья-плащ распахиваются.
	shows.kit_lumen = {
		beat = 0.5,
		sounds = { { 0.3, "cane", 0.12, 1.5 }, { 0.8, "cane", 0.12, 1.5 }, { 1.3, "cane", 0.12, 1.5 }, { 1.9, "pearl", 0.18, 1.3 }, { 2.7, "pearl", 0.18, 1.5 }, { 3.5, "wings", 0.18, 1 }, { 4.2, "applause", 0.12, 1 } },
		colors = { rgb(236, 60, 72), rgb(255, 170, 190), rgb(255, 255, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.6)
			local walk = 1 - ramp(t, 1.4, 1.7)
			local pose = ramp(t, 1.7, 1.85) - 2 * ramp(t, 2.5, 2.65) + ramp(t, 3.3, 3.45)
			local open = ramp(t, 3.4, 3.7)
			return {
				root = move(-13 * (1 - e), walk * hop(t * 2) * 0.2 + open * (0.5 + 0.25 * math.sin(t * 4)), 0) * turn(0, -(1 - ramp(t, 1.4, 1.7)) * PI / 2 + pose * 0.6 + ramp(t, 4.3, 5.2) * PI * 2, walk * math.sin(t * 2 * PI) * 0.1 + pose * 0.12),
				head = turn(0.08, -pose * 0.5, -pose * 0.18),
				armL = turn(pose * 0.25, 0, 0),
				armR = turn(open * 0.4, 0, math.abs(pose) * 0.25),
				wingL = turn(0, 0, open * (-0.5 + 0.35 * math.sin(t * 24))),
				wingR = turn(0, 0, open * (0.5 - 0.35 * math.sin(t * 24))),
			}
		end,
	}

	-- Моль Плюша: летит на свет, забывает зачем, бодает лампу, оседает и снова вяжет.
	shows.kit_manta = {
		beat = 0.55,
		sounds = { { 0, "wings", 0.16, 1 }, { 1.4, "wings", 0.16, 1.2 }, { 2.5, "bell", 0.16, 0.7 }, { 3.2, "purr", 0.16, 1 }, { 4.4, "chimes", 0.18, 1.2 } },
		colors = { rgb(214, 180, 214), rgb(255, 214, 130), rgb(250, 180, 200) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local up = ramp(t, 1.4, 2.4) * (1 - ramp(t, 2.7, 3.5))
			local bonk = bump(t, 2.45, 2.8)
			local dizzy = bump(t, 2.7, 4)
			local flap = math.sin(t * 15) * 0.45 * (1 - dizzy * 0.8)
			return {
				root = move(14 * (1 - e) + math.sin(t * 3) * 0.6, 0.8 + math.sin(t * 2.4) * 0.3 + up * 2.6 - dizzy * 0.7, 0) * turn(up * 0.15, (1 - e) * PI / 2 + dizzy * math.sin(t * 5) * 0.4, dizzy * math.sin(t * 6) * 0.14),
				head = turn(up * 0.4 - bonk * 0.5, 0, dizzy * math.sin(t * 6 + 1) * 0.25),
				wingL = turn(0, 0, flap),
				wingR = turn(0, 0, -flap),
				armL = turn(math.sin(t * 9) * 0.12 * (1 - dizzy), 0, 0),
				armR = turn(-math.sin(t * 9) * 0.12 * (1 - dizzy), 0, 0),
				prop = move(0, -up * 0.3, 0) * turn(0, 0, math.sin(t * 9) * 0.08),
				shake = bonk * 0.2,
			}
		end,
	}

	-- Муравей Крош: башня сахара кренится, он бегает под ней туда-сюда и всё-таки удерживает.
	shows.kit_okto = {
		beat = 0.3,
		sounds = { { 0.2, "whoosh", 0.14, 1.4 }, { 1.4, "spring", 0.12, 1 }, { 2, "spring", 0.12, 1.1 }, { 2.6, "spring", 0.12, 1.25 }, { 3.8, "thud", 0.18, 1.2 }, { 4.2, "bell", 0.18, 1.6 } },
		colors = { rgb(255, 255, 255), rgb(90, 170, 230), rgb(230, 110, 60) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local risk = bump(t, 1, 3.8)
			local tilt = math.sin(t * 5) * risk
			local party = ramp(t, 3.9, 4.1)
			return {
				root = move(-14 * (1 - e) + math.sin(t * 5 - 0.6) * risk * 2.4, hop(t * 6) * 0.2 * (1 - party) + party * hop(b) * 0.9, 0) * turn(0, -(1 - e) * PI / 2 - math.cos(t * 5 - 0.6) * risk * 0.7, 0),
				head = turn(0.12, 0, tilt * 0.12),
				armL = turn(0, 0, -tilt * 0.08) * move(0, party * hop(b) * 0.3, 0),
				armR = turn(0, 0, -tilt * 0.08) * move(0, party * hop(b) * 0.3, 0),
				prop = move(tilt * 0.35, party * hop(b) * 0.8, 0) * turn(0, party * t, -tilt * 0.24),
			}
		end,
	}

	-- Чешуйница Лента: подплывает кролем, ныряет, выныривает и отряхивается.
	shows.kit_naut = {
		beat = 0.42,
		sounds = { { 0, "water", 0.18, 1.2 }, { 1.6, "suction", 0.14, 0.9 }, { 2.4, "water", 0.2, 1 }, { 3.2, "bubbles", 0.18, 1.3 }, { 4.2, "bell", 0.18, 1.3 } },
		colors = { rgb(110, 200, 240), rgb(255, 214, 74), rgb(255, 255, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.5)
			local swim = 1 - ramp(t, 1.3, 1.6)
			local dive = bump(t, 1.6, 2.5)
			local dry = bump(t, 2.6, 3.7)
			local party = ramp(t, 3.8, 4)
			return {
				root = move(14 * (1 - e), 0.8 * swim + math.sin(t * 5) * 0.15 * swim + bump(t, 1.2, 1.9) * 1.8 + dive * 1.6 + bump(t, 2.3, 2.8) * 1.4 + party * hop(b) * 0.9, 0)
					* turn(-swim * 0.9 - dive * 0.9, (1 - ramp(t, 1.2, 1.6)) * PI / 2 + dry * math.sin(t * 34) * 0.2, 0),
				head = turn(swim * 0.7, dry * math.sin(t * 34 + 1) * 0.3, party * math.sin(b * PI) * 0.12),
				armL = turn(swim * math.sin(t * 8) * 1.2, 0, 0),
				armR = turn(-swim * math.sin(t * 8) * 1.2 + party * hop(b) * 0.4, 0, 0),
			}
		end,
	}

	-- Паучиха Нитка: спускается вниз головой на паутинке, переворачивается и продолжает вязать.
	shows.kit_aqua = {
		beat = 0.6,
		sounds = { { 0, "reel", 0.18, 1 }, { 1.8, "spring", 0.14, 0.9 }, { 2.5, "thud", 0.14, 1.2 }, { 3.1, "cup", 0.18, 1.1 }, { 4.3, "chimes", 0.18, 1.1 } },
		colors = { rgb(180, 110, 190), rgb(240, 100, 110), rgb(110, 200, 150) },
		dance = function(t, b)
			local down = ramp(t, 0, 1.7)
			local flip = ramp(t, 1.8, 2.5)
			local sip = bump(t, 2.8, 4)
			local party = ramp(t, 4.2, 4.4)
			local high = 15 * (1 - down) + 2.4 * (1 - flip) + bump(t, 1.8, 2.5) * 1.2
			return {
				root = move(math.sin(t * 2) * 0.5 * (1 - flip), high + party * hop(b) * 0.5, 0) * move(0, 2.4, 0) * turn(0, party * math.sin(b * PI / 2) * 0.4, PI * (1 - flip) + math.sin(t * 3) * 0.06 * (1 - flip)) * move(0, -2.4, 0),
				head = turn(-sip * 0.1, sip * 0.25, 0),
				armL = turn(sip * 0.25, 0, 0),
				armR = turn(0, 0, math.sin(t * 7) * 0.12 * (0.4 + party)),
				prop = turn(0, 0, math.sin(t * 9) * 0.06),
			}
		end,
	}

	-- Таракан Шурш: выезжает на коленях, играет соло, трясёт ирокезом и падает от собственной громкости.
	shows.kit_mayak = {
		beat = 0.33,
		sounds = { { 0, "whoosh", 0.18, 0.9 }, { 1.1, "spark", 0.16, 0.8 }, { 1.8, "spark", 0.16, 1.1 }, { 2.5, "spark", 0.16, 1.4 }, { 3.6, "boom", 0.18, 1.3 }, { 4.6, "crowd", 0.14, 1 } },
		colors = { rgb(80, 230, 170), rgb(255, 214, 90), rgb(236, 74, 78) },
		dance = function(t, b)
			local e = 1 - (1 - math.clamp(t / 1, 0, 1)) ^ 2
			local slide = 1 - ramp(t, 0.8, 1.2)
			local solo = ramp(t, 1.1, 1.3) * (1 - ramp(t, 3.4, 3.6))
			local blast = bump(t, 3.5, 4.5)
			local party = ramp(t, 4.5, 4.7)
			return {
				root = move(-16 * (1 - e), solo * hop(b) * 0.4 + party * hop(b) * 0.9 + blast * 0.8 + slide * 0.7, blast * 2) * turn(slide * 0.5 + blast * 0.5, -(1 - ramp(t, 0.6, 1.1)) * PI / 2 + solo * math.sin(b * PI / 4) * 0.5, solo * math.sin(b * PI) * 0.06),
				head = turn(-solo * hop(b) * 0.55 + blast * 0.3, 0, solo * math.sin(b * PI) * 0.12),
				armL = turn(0, 0, solo * math.sin(t * 10) * 0.12),
				armR = turn(solo * math.sin(t * 24) * 0.16, 0, 0),
				prop = turn(0, 0, solo * math.sin(b * PI) * 0.06 + party * -0.2),
				shake = blast * 0.35 + solo * 0.05,
			}
		end,
	}

	return shows
end
