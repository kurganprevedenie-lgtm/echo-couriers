-- Выступления жителей «Аула над облаками» (klarik9107). У каждого своё дело и свой характер.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Лейла: влетает бегом, тормозит юзом, смотрит в карту и показывает «туда!».
	shows.aul_leila = {
		beat = 0.36,
		sounds = { { 0, "whoosh", 0.16, 1.2 }, { 0.8, "spring", 0.14, 1.2 }, { 1.7, "page", 0.2, 1.2 }, { 3.2, "bikeBell", 0.18, 1 }, { 4.2, "bikeBell", 0.16, 1.6 } },
		colors = { rgb(255, 204, 60), rgb(40, 180, 180), rgb(236, 80, 74) },
		dance = function(t, b)
			local e = 1 - (1 - math.clamp(t / 0.9, 0, 1)) ^ 2
			local slide = bump(t, 0.6, 1.3)
			local map = ramp(t, 1.5, 1.8) * (1 - ramp(t, 2.9, 3.1))
			local point = ramp(t, 3.1, 3.3)
			return {
				root = move(-16 * (1 - e), (if t < 0.7 then hop(t * 7) * 0.5 else 0) + slide * 0.35 + point * hop(b) * 0.7, 0)
					* turn(0, -(1 - ramp(t, 0.7, 1.2)) * PI / 2 + map * math.sin(t * 5) * 0.6, slide * 0.35),
				head = turn(-map * 0.35, map * math.sin(t * 9) * 0.3, 0),
				armL = turn(map * 0.5 + point * hop(b) * 0.5, 0, 0),
				armR = turn(point * (0.5 + 0.3 * math.sin(b * PI)), 0, point * 0.15),
			}
		end,
	}

	-- Тимур: колесо укатывается, он ловит его прыжком и качает насосом, пока сам не подпрыгнет.
	shows.aul_timur = {
		beat = 0.4,
		sounds = { { 0.3, "thud", 0.18, 0.9 }, { 1.7, "suction", 0.14, 1.2 }, { 2.3, "suction", 0.14, 1.35 }, { 2.9, "suction", 0.14, 1.5 }, { 3.6, "spring", 0.18, 0.9 }, { 4.3, "bell", 0.18, 1.1 } },
		colors = { rgb(60, 130, 200), rgb(240, 130, 60), rgb(250, 240, 214) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local pump = ramp(t, 1.4, 1.6) * (1 - ramp(t, 3.4, 3.5))
			local work = math.abs(math.sin((t - 1.4) * PI / 0.6)) * pump
			local pop = bump(t, 3.5, 4.2)
			local party = ramp(t, 4.2, 4.4)
			return {
				root = move(14 * (1 - e), hop(t * 2.6) * 0.5 * (1 - e) + work * 0.08 + pop * 3 + party * hop(b) * 0.8, 0)
					* turn(-work * 0.16, (1 - e) * PI / 2 + ramp(t, 3.5, 4.2) * PI * 2, party * math.sin(b * PI) * 0.1),
				head = turn(-work * 0.15 + pop * 0.3, 0, 0),
				armL = turn(work * 0.55, 0, 0),
				armR = turn(party * hop(b) * 0.7, 0, 0),
			}
		end,
	}

	-- Амина: несёт башню лепёшек, она кренится всё сильнее, но пекарь не роняет ни одной.
	shows.aul_amina = {
		beat = 0.5,
		sounds = { { 0.5, "whoosh", 0.14, 1.2 }, { 1.9, "spring", 0.1, 0.8 }, { 2.7, "spring", 0.1, 1 }, { 3.7, "chimes", 0.18, 1.1 }, { 4.6, "bell", 0.16, 1.3 } },
		colors = { rgb(214, 70, 80), rgb(255, 214, 130), rgb(255, 250, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local risk = bump(t, 1.4, 3.7)
			local sway = math.sin(t * 4.2) * risk
			local party = ramp(t, 3.8, 4.1)
			return {
				root = move(-13 * (1 - e) + sway * 1.6, hop(t * 2.8) * 0.25 * (1 - e) + party * hop(b) * 0.7, 0)
					* turn(0, -(1 - e) * PI / 2 + party * ramp(t, 4.2, 5.2) * PI * 2, -sway * 0.12),
				head = turn(risk * 0.25, 0, sway * 0.2),
				prop = move(0, party * hop(b) * 0.35, 0) * turn(math.cos(t * 5) * risk * 0.08, 0, sway * 0.2),
			}
		end,
	}

	-- Мурад: идёт не спеша, примеряет камень, пристукивает и важно кивает: стоять будет триста лет.
	shows.aul_murad = {
		beat = 0.7,
		sounds = { { 0.5, "thud", 0.16, 0.7 }, { 1.2, "thud", 0.16, 0.65 }, { 2.2, "cane", 0.2, 0.9 }, { 2.7, "cane", 0.2, 1 }, { 3.2, "cane", 0.2, 1.15 }, { 4.2, "bell", 0.18, 0.8 } },
		colors = { rgb(214, 196, 160), rgb(150, 70, 60), rgb(255, 210, 110) },
		dance = function(t, b)
			local e = math.clamp(t / 1.5, 0, 1)
			local knock = ramp(t, 1.9, 2.1) * (1 - ramp(t, 3.4, 3.6))
			local hit = math.max(0, math.sin((t - 2) * PI * 4)) * knock
			local nod = ramp(t, 3.7, 4)
			return {
				root = move(-12 * (1 - e), hop(t * 1.4) * 0.16 * (if e < 1 then 1 else 0), 0) * turn(0, -(1 - ramp(t, 1.2, 1.7)) * PI / 2 + nod * math.sin(b * PI / 2) * 0.3, math.sin(t * 4.4) * 0.05 * (1 - e)),
				head = turn(-knock * 0.25 - nod * hop(b) * 0.3, knock * 0.2, 0),
				armL = turn(knock * 0.25, 0, knock * 0.2),
				armR = turn(-hit * 0.6 + nod * hop(b) * 0.5, 0, -knock * 0.3),
				shake = hit * 0.08,
			}
		end,
	}

	-- Бабушка Зара: ковыляет с палочкой, находит абрикос, а потом как пустится в пляс!
	shows.aul_zara = {
		beat = 0.34,
		sounds = { { 0.3, "cane", 0.14, 1.1 }, { 0.8, "cane", 0.14, 1.1 }, { 1.3, "cane", 0.14, 1.1 }, { 2.6, "chimes", 0.16, 1.3 }, { 3.2, "spring", 0.16, 1.3 }, { 4.6, "bell", 0.18, 1.4 } },
		colors = { rgb(255, 164, 70), rgb(96, 170, 100), rgb(240, 110, 140) },
		dance = function(t, b)
			local k = math.clamp(t / 1.7, 0, 1)
			local e = (math.floor(k * 4) + ramp(k * 4 % 1, 0.2, 0.9)) / 4
			local find = bump(t, 1.8, 3.1)
			local party = ramp(t, 3.1, 3.3)
			return {
				root = move(12 * (1 - e) + party * math.sin(b * PI / 2) * 1.8, party * hop(b) * 1.1 + 0.5 * (1 - party), 0)
					* turn(-0.2 * (1 - party), (1 - ramp(t, 1.5, 1.8)) * PI / 2 + ramp(t, 3.3, 4.1) * PI * 2 - ramp(t, 4.4, 5.2) * PI * 2, party * math.sin(b * PI) * 0.12),
				head = turn(find * 0.2, find * math.sin(t * 6) * 0.35, party * math.sin(b * PI) * 0.15),
				armL = turn(party * hop(b) * 0.8, 0, 0),
				armR = turn(find * 0.35 + party * hop(b + 0.5) * 0.6, 0, 0),
			}
		end,
	}

	-- Руслан: жонглёр с огромным ключом: крутит им, как палочкой, и поднимает шину, как гирю.
	shows.aul_ruslan = {
		beat = 0.44,
		sounds = { { 0.6, "thud", 0.2, 0.8 }, { 1.4, "ratchet", 0.16, 1 }, { 2.1, "ratchet", 0.16, 1.2 }, { 3, "thud", 0.18, 1 }, { 3.5, "thud", 0.18, 1.1 }, { 4.5, "bell", 0.18, 1 } },
		colors = { rgb(226, 70, 56), rgb(200, 210, 222), rgb(255, 200, 70) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local twirl = ramp(t, 1.2, 2.5)
			local lift = ramp(t, 2.8, 3) * (1 - ramp(t, 4.2, 4.4))
			local reps = math.abs(math.sin((t - 2.8) * PI / 0.5)) * lift
			local flex = ramp(t, 4.4, 4.6)
			return {
				root = move(15 * (1 - e), bump(t, 0.4, 0.95) * 1.6 - reps * 0.18 + flex * hop(b) * 0.7, 0) * turn(0, (1 - e) * PI / 2 + twirl * PI * 2, flex * math.sin(b * PI) * 0.09),
				head = turn(reps * 0.18, flex * math.sin(b * PI) * 0.25, 0),
				armL = turn(reps * 1.1 + flex * 0.3, 0, 0),
				armR = turn(bump(t, 1.2, 2.5) * 0.6, 0, -flex * hop(b) * 0.25),
				shake = bump(t, 0.9, 1.15) * 0.3,
			}
		end,
	}

	-- Дядя Рашид: разводит руками, кланяется гостям и плывёт по кругу с подносом, не пролив ни капли.
	shows.aul_rashid = {
		beat = 0.55,
		sounds = { { 0.4, "whoosh", 0.14, 0.9 }, { 1.6, "bell", 0.18, 0.9 }, { 2.7, "cup", 0.12, 1.2 }, { 4.6, "chimes", 0.18, 1 } },
		colors = { rgb(50, 100, 190), rgb(255, 206, 90), rgb(255, 250, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local bow = bump(t, 1.4, 2.5)
			local walk = ramp(t, 2.6, 4.5)
			local a = walk * PI * 2
			local laugh = ramp(t, 4.6, 4.8)
			return {
				root = move(-13 * (1 - e) + math.sin(a) * 2.6, hop(b) * 0.14 * bump(t, 2.5, 4.6) + laugh * math.abs(math.sin(t * 13)) * 0.14, (1 - math.cos(a)) * 1.2)
					* turn(-bow * 0.3, -(1 - e) * PI / 2 - a, 0),
				head = turn(-bow * 0.15 + laugh * 0.22, 0, laugh * math.sin(t * 13) * 0.05),
				armL = turn(bow * 0.3, 0, math.sin(a) * 0.12),
				armR = turn(0, 0, bow * 0.45 + laugh * math.sin(b * PI) * 0.2),
			}
		end,
	}

	-- Мадина: мешает в казане по кругу, пробует, зажмуривается и кружится с поварёшкой.
	shows.aul_madina = {
		beat = 0.45,
		sounds = { { 0.4, "whoosh", 0.14, 1.2 }, { 1.5, "bubbles", 0.18, 1 }, { 2.4, "bubbles", 0.18, 1.2 }, { 3.3, "chimes", 0.18, 1.3 }, { 4.2, "bell", 0.18, 1.2 } },
		colors = { rgb(30, 180, 156), rgb(240, 96, 80), rgb(255, 214, 100) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local stir = ramp(t, 1.3, 1.5) * (1 - ramp(t, 2.8, 3))
			local taste = bump(t, 2.9, 3.7)
			local spin = ramp(t, 3.7, 4.7)
			local party = ramp(t, 3.7, 3.9)
			return {
				root = move(14 * (1 - e), hop(t * 3) * 0.3 * (1 - e) + party * hop(b) * 0.7, 0) * turn(stir * math.sin(t * 7) * 0.05, (1 - e) * PI / 2 + spin * PI * 4, stir * math.cos(t * 7) * 0.05),
				head = turn(taste * 0.3 - stir * 0.2, 0, taste * 0.2),
				armL = turn(party * hop(b) * 0.4, 0, 0),
				armR = turn(stir * (0.3 + math.sin(t * 7) * 0.18) + taste * 0.4, 0, stir * math.cos(t * 7) * 0.18),
			}
		end,
	}

	return shows
end
