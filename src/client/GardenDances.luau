-- Выступления персонажей на карте «Садовый квартал». На «Доке 7» другие, они в Dances.luau.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Бип-3 развешивает гирлянду: тянется на цыпочках влево и вправо, потом любуется и качается.
	shows.bip3 = {
		beat = 0.6,
		sounds = { { 1.5, "chimes", 0.14, 1.1 }, { 2.9, "chimes", 0.14, 1.25 }, { 4.4, "chimes", 0.14, 0.95 } },
		colors = { rgb(255, 214, 120), rgb(255, 170, 90), rgb(255, 240, 190) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local left, right = bump(t, 1.2, 2.5), bump(t, 2.6, 3.9)
			local admire = ramp(t, 4, 4.4)
			local reach = left + right
			local up = turn(reach * 1.3 + admire * 0.25 * hop(b), 0, 0)
			return {
				root = move(-15 * (1 - e) - left * 3 + right * 3, math.abs(math.sin(t * 8)) * 0.35 * (1 - e) + reach * 0.9, 0)
					* turn(0, -(1 - e) * PI / 2 + left * 0.5 - right * 0.5, (left - right) * 0.22 + admire * math.sin(b * PI) * 0.1),
				head = turn(reach * 0.3 + admire * 0.2, 0, admire * math.sin(b * PI) * 0.18),
				armL = up,
				armR = up,
				prop = up,
			}
		end,
	}

	-- Тётя Гайка помешивает суп по большому кругу, пробует и довольна.
	shows.gaika = {
		beat = 0.55,
		sounds = { { 1.3, "spoonB", 0.18, 0.95 }, { 2, "spoonB", 0.18, 1 }, { 3.2, "spoonA", 0.2, 1.1 } },
		colors = { rgb(255, 150, 110), rgb(255, 235, 200), rgb(250, 190, 90) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local stir = ramp(t, 1, 1.3) * (1 - ramp(t, 2.9, 3.1))
			local taste = bump(t, 3, 4)
			local happy = ramp(t, 4, 4.3)
			return {
				root = move(15 * (1 - e) + math.sin(b * PI) * happy * 1.2, math.abs(math.sin(t * 7)) * 0.2 * (1 - e) + happy * hop(b) * 0.7, stir * math.sin(t * 6) * 0.3)
					* turn(-stir * 0.12, (1 - e) * PI / 2 + math.sin(b * PI / 2) * happy * 0.5, math.sin(t * 6) * 0.06 * stir),
				head = turn(taste * 0.4 - stir * 0.2, 0, happy * math.sin(b * PI) * 0.2),
				armL = turn(0.35 * stir + happy * 0.9 * hop(b), 0, -happy * 0.4),
				armR = turn(stir * (0.6 + math.cos(t * 6) * 0.35) + taste * 1.5 + happy * 0.9 * hop(b + 0.5), stir * math.sin(t * 6) * 0.45, happy * 0.4),
			}
		end,
	}

	-- Модуль Квант: коробка тянет его гулять то в одну, то в другую сторону, он её укачивает.
	shows.kvant = {
		beat = 0.8,
		sounds = { { 0.8, "purr", 0.18, 1.35 }, { 3.7, "purr", 0.2, 1.1 } },
		colors = { rgb(200, 150, 255), rgb(255, 170, 220), rgb(170, 190, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local a, c = bump(t, 1, 2.1), bump(t, 2.1, 3.3)
			local pull = a - c
			local calm = ramp(t, 3.4, 3.8)
			local rock = calm * math.sin(b * PI)
			local hold = move(0, 0, -(a + c) * 0.5) * turn((a + c) * 0.35 + calm * 0.2, 0, rock * 0.25)
			return {
				root = move(-13 * (1 - e) + pull * 5 + rock * 0.5, math.abs(math.sin(t * 13)) * 0.3 * (a + c), 0)
					* turn(-(a + c) * 0.2, -(1 - e) * PI / 2 - pull * 0.9, rock * 0.1),
				head = turn(-calm * 0.3 + (a + c) * 0.25, 0, rock * 0.15),
				armL = hold,
				armR = hold,
				prop = hold,
				lid = turn((a + c) * 0.5 + calm * 0.12 * hop(b), 0, 0),
				peek = move(0, (a + c) * 0.5, 0),
			}
		end,
	}

	-- Полкило прикатывается кувырком и сажает болт, как дерево: замах, удар, утоптал землю.
	shows.polkilo = {
		beat = 0.4,
		sounds = { { 2.55, "thud", 0.28, 0.6 }, { 3.9, "ratchet", 0.12, 1 }, { 4.9, "ratchet", 0.12, 1.1 } },
		colors = { rgb(200, 235, 120), rgb(255, 225, 130), rgb(150, 210, 140) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local swing = ramp(t, 1.5, 2.2) * (1 - ramp(t, 2.4, 2.55))
			local plant = ramp(t, 2.4, 2.55) * (1 - ramp(t, 3, 3.4))
			local stamp = ramp(t, 3.4, 3.7)
			local hold = turn(swing * 1.7 - plant * 0.45 + stamp * 0.2 * hop(b), 0, 0)
			return {
				-- Катится через голову: крутим вокруг середины тела.
				root = move(15 * (1 - e) + stamp * math.sin(b * PI / 2) * 1.5, bump(t, 1.5, 2.5) * 1.2 + stamp * hop(b) * 0.8, 0)
					* turn(-plant * 0.3, stamp * b * PI / 4, 0)
					* move(0, 3, 0) * turn(0, 0, -(1 - e) * PI * 4) * move(0, -3, 0),
				head = turn(swing * 0.3 - plant * 0.3, 0, stamp * math.sin(b * PI) * 0.12),
				armL = hold,
				armR = hold,
				prop = hold,
				shake = bump(t, 2.5, 2.9) * 0.7,
			}
		end,
	}

	-- Шпуля прыгает через свой кабель, как через скакалку, и один раз спотыкается.
	shows.shpulya = {
		beat = 0.5,
		sounds = { { 1, "reel", 0.13, 1.2 }, { 3.5, "spring", 0.1, 1.1 }, { 4.6, "reel", 0.13, 1.3 } },
		colors = { rgb(255, 180, 120), rgb(170, 230, 230), rgb(255, 225, 150) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local jump = ramp(t, 0.9, 1.2) * (1 - ramp(t, 3.3, 3.5)) + ramp(t, 4.3, 4.6)
			local trip = bump(t, 3.4, 4.4)
			local wrist = math.cos(b * PI * 2) * 0.35 * jump
			return {
				root = move(15 * (1 - e), hop(b) * 1.5 * jump + math.abs(math.sin(t * 9)) * 0.4 * (1 - e), -trip * 1.6)
					* turn(-trip * 0.75, (1 - e) * PI / 2, trip * math.sin(t * 17) * 0.08),
				head = turn(trip * 0.5, 0, trip * math.sin(t * 14) * 0.15),
				armL = turn(wrist + trip * 1.2, 0, -0.55 * jump - trip * 0.8),
				armR = turn(wrist + trip * 1.2, 0, 0.55 * jump + trip * 0.8),
				cable = move(0, math.sin(b * PI * 2) * 0.9 * jump, 0) * turn(math.sin(b * PI * 2) * 0.35 * jump, 0, 0),
			}
		end,
	}

	-- Фотон Петрович отгоняет газетой пчелу: следит, хлоп, хлоп, оборот и поправил осанку.
	shows.foton = {
		beat = 0.5,
		sounds = { { 1.7, "newspaper", 0.2, 1.15 }, { 2.6, "newspaper", 0.2, 1.25 }, { 3.6, "newspaper", 0.22, 1.05 } },
		colors = { rgb(255, 225, 140), rgb(255, 250, 235), rgb(170, 200, 255) },
		dance = function(t)
			local e = ramp(t, 0, 1.1)
			local hunt = ramp(t, 1.1, 1.4) * (1 - ramp(t, 4.4, 4.7))
			local bee = math.sin(t * 3.4) * hunt
			local swat = bump(t, 1.5, 1.9) + bump(t, 2.4, 2.8) + bump(t, 3.4, 3.9) * 1.2
			local spin = ramp(t, 3.4, 4.2)
			local proud = ramp(t, 4.7, 5.1)
			return {
				root = move(-14 * (1 - e) + bee * 1.8, math.abs(math.sin(t * 6)) * 0.12 * (1 - e) + swat * 0.7, 0)
					* turn(-swat * 0.15 + proud * 0.08, -(1 - e) * PI / 2 + bee * 0.4 + spin * PI * 2, 0),
				head = turn(0.15 * hunt + proud * 0.12, bee * 0.7, math.sin(t * 8) * 0.06 * hunt),
				armL = turn(0, 0, -hunt * 0.4),
				armR = turn(hunt * 0.7 + swat * 1.3 + proud * 0.3, swat * 0.4, hunt * 0.2),
			}
		end,
	}

	-- Бабуля Резистор танцует с кактусом вальс: плывёт по кругу и в конце кланяется.
	shows.rezistor = {
		beat = 0.7,
		sounds = { { 1.2, "chimes", 0.1, 0.8 }, { 3, "chimes", 0.1, 0.9 }, { 5, "spring", 0.08, 1.2 } },
		colors = { rgb(255, 170, 190), rgb(170, 230, 160), rgb(255, 240, 190) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local waltz = ramp(t, 1, 1.4) * (1 - ramp(t, 4.4, 4.8))
			local a = ramp(t, 1, 4.8) * PI * 4
			local bow = bump(t, 4.8, 5.9)
			local hold = turn(0.25 * waltz + math.sin(b * PI) * 0.12 * waltz - bow * 0.2, 0, math.sin(b * PI) * 0.1 * waltz)
			return {
				root = move(14 * (1 - e) + math.sin(a) * 3 * waltz, hop(b) * 0.35 * waltz, (1 - math.cos(a)) * 1.1 * waltz)
					* turn(-bow * 0.45, (1 - e) * PI / 2 + a, math.sin(b * PI) * 0.1 * waltz),
				head = turn(-bow * 0.2, 0, math.sin(b * PI) * 0.18 * waltz),
				armL = hold,
				armR = hold,
				prop = hold,
			}
		end,
	}

	-- Стажёр Ноль идёт, уткнувшись в инструкцию, спотыкается, кувырок вперёд и честь отдал.
	shows.nol = {
		beat = 0.45,
		sounds = { { 0.5, "page", 0.22, 0.95 }, { 1.2, "page", 0.22, 1.05 }, { 2.75, "thud", 0.14, 1.1 }, { 3.6, "beep", 0.08, 1.1 } },
		colors = { rgb(170, 225, 255), rgb(255, 190, 150), rgb(210, 255, 210) },
		dance = function(t, b)
			local walk = math.clamp(t / 1.9, 0, 1)
			local face = ramp(t, 1.6, 1.9)
			local read = 1 - ramp(t, 1.7, 1.9)
			local roll = ramp(t, 1.9, 2.8)
			local attention = ramp(t, 3.2, 3.5)
			local party = ramp(t, 4.5, 4.8)
			local hold = turn(read * 0.55 + bump(t, 1.9, 2.8) * 0.8 + attention * 1.5 * (1 - party) + party * hop(b), 0, 0)
			return {
				root = move(-15 * (1 - walk), math.abs(math.sin(t * 8)) * 0.25 * (1 - walk) + bump(t, 1.9, 2.8) * 1.4 + party * hop(b) * 0.7, bump(t, 1.9, 3.3) * 1.5)
					* turn(0, -(1 - face) * PI / 2, party * math.sin(b * PI) * 0.12)
					* move(0, 3, 0) * turn(-roll * PI * 2, 0, 0) * move(0, -3, 0),
				head = turn(-read * 0.4 + attention * 0.15, 0, math.sin(t * 20) * bump(t, 2.8, 3.3) * 0.2),
				armL = hold,
				armR = hold,
				prop = hold,
				shake = bump(t, 2.7, 3) * 0.4,
			}
		end,
	}

	return shows
end
