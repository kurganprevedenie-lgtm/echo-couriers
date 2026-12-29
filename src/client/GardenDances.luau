-- Выступления персонажей карты «Садовый квартал». Модели собраны в src/shared/GardenCharacter.luau.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Лейкин обходит грядку, поливает слева и справа, потом крутит лейку и приподнимает шляпу.
	shows.leikin = {
		beat = 0.55,
		groups = { Can = "armR" },
		sounds = { { 1.4, "water", 0.5, 1.05 }, { 2.9, "water", 0.5, 1.15 }, { 4.6, "bikeBell", 0.16, 1 } },
		colors = { rgb(120, 210, 255), rgb(255, 230, 130), rgb(150, 230, 140) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local a, c = bump(t, 1.2, 2.6), bump(t, 2.7, 4.1)
			local bow = bump(t, 4.4, 5.3)
			return {
				root = move(-14 * (1 - e) - a * 2.4 + c * 2.4, math.abs(math.sin(t * 8)) * 0.3 * (1 - e) + (a + c) * 0.15 * hop(b), 0)
					* turn(-(a + c) * 0.16 - bow * 0.3, -(1 - e) * PI / 2 + a * 0.7 - c * 0.7, math.sin(b * PI) * 0.05),
				head = turn(-(a + c) * 0.18 + bow * 0.35, 0, math.sin(b * PI) * 0.1),
				armL = turn((a + c) * 0.5, 0, -bow * 1.7),
				armR = turn((a + c) * (0.55 + 0.12 * math.sin(t * 10)), (a - c) * 0.2, bow * 0.5),
			}
		end,
	}

	-- Тётя Тыква важно вплывает, подбрасывает пирог, ловит и трясёт боками.
	shows.tykva = {
		beat = 0.45,
		groups = { Pie = "extra" },
		sounds = { { 1.5, "spring", 0.09, 0.9 }, { 2.5, "pan", 0.12, 1.15 }, { 3.5, "spoonB", 0.16, 1 }, { 4.4, "spoonA", 0.16, 1.1 } },
		colors = { rgb(255, 160, 70), rgb(255, 220, 130), rgb(214, 90, 60) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local toss = bump(t, 1.5, 2.5)
			local party = ramp(t, 2.8, 3.1)
			local sway = math.sin(b * PI) * party
			local up = turn(toss * 0.7 + party * 0.12 * hop(b), 0, 0)
			return {
				root = move(15 * (1 - e) + sway * 1.3, hop(b) * 0.3 * party + math.abs(math.sin(t * 6)) * 0.15 * (1 - e), 0)
					* turn(0, (1 - e) * PI / 2 + sway * 0.5, sway * 0.17),
				head = turn(toss * 0.5, 0, -sway * 0.25),
				armL = up,
				armR = up,
				extra = move(0, toss * 3.6 + party * 0.1 * hop(b), 0) * turn(0, ramp(t, 1.5, 2.5) * PI * 2, 0),
				shake = bump(t, 2.5, 2.8) * 0.3,
			}
		end,
	}

	-- Пчела Жужа летает восьмёркой, зависает и раздаёт мёд.
	shows.zhuzha = {
		beat = 0.4,
		groups = { Honey = "prop" },
		sounds = { { 0.1, "bee", 0.3, 1.15 }, { 2.6, "bee", 0.22, 1.35 }, { 4.7, "chimes", 0.1, 1.3 } },
		colors = { rgb(255, 210, 70), rgb(255, 170, 40), rgb(255, 245, 190) },
		dance = function(t, b)
			local fly = 1 - ramp(t, 3.7, 4.6)
			local a = t * 2.1
			local flap = math.sin(t * 55) * 0.55
			local give = bump(t, 4.6, 5.8)
			local hold = move(0, 0, -give * 0.5) * turn(give * 0.4, 0, 0)
			return {
				root = move(math.sin(a) * 6.5 * fly, 0.15 + (2 + math.sin(a * 2) * 1.6) * fly, math.cos(a) * 1.5 * fly)
					* turn(0, -math.cos(a) * 0.9 * fly, math.cos(a) * -0.35 * fly),
				head = turn(0.1, 0, math.sin(b * PI) * 0.18),
				armL = hold,
				armR = hold,
				prop = hold,
				wingL = turn(0, flap, 0),
				wingR = turn(0, -flap, 0),
			}
		end,
	}

	-- Гном Редис тянет редиску, она выскакивает, и он отлетает. Потом поднимает её, как кубок.
	shows.gnom = {
		beat = 0.38,
		groups = { Radish = "armR" },
		sounds = { { 1.1, "dig", 0.35, 1.2 }, { 2.5, "spring", 0.14, 1.2 }, { 3.2, "leaves", 0.35, 1.2 }, { 4.2, "chimes", 0.12, 1.1 } },
		colors = { rgb(255, 90, 140), rgb(255, 255, 255), rgb(120, 220, 110) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local pull = ramp(t, 1, 1.3) * (1 - ramp(t, 2.4, 2.5))
			local tug = pull * math.sin(t * 13)
			local roll = ramp(t, 2.5, 3.3)
			local cup = ramp(t, 3.7, 4.1)
			return {
				root = move(-14 * (1 - e) - tug * 0.25, hop(t * 3.4) * 0.6 * (1 - e) + bump(t, 2.5, 3.3) * 2.6 + cup * hop(b) * 0.8, bump(t, 2.5, 3.6) * 2)
					* turn(pull * 0.35, -(1 - e) * PI / 2 + cup * math.sin(b * PI / 2) * 0.6, tug * 0.06)
					* move(0, 2.4, 0) * turn(roll * PI * 2, 0, 0) * move(0, -2.4, 0),
				head = turn(-pull * 0.3 + cup * 0.2, 0, cup * math.sin(b * PI) * 0.15),
				armL = turn(-pull * 0.8 + cup * 0.9, 0, -cup * 0.4 * hop(b)),
				armR = turn(-pull * 0.8 + cup * 1.1, 0, 0),
				shake = bump(t, 3.3, 3.6) * 0.5,
			}
		end,
	}

	-- Улита газует на месте, медленно ползёт, а потом проносится пулей и финиширует юзом.
	shows.ulita = {
		beat = 0.6,
		groups = { Letter = "armR", Shell = "cable" },
		sounds = { { 0.2, "slime", 0.4, 0.9 }, { 1.3, "slime", 0.4, 1.1 }, { 2.7, "whoosh", 0.22, 1.2 }, { 4.2, "bikeBell", 0.16, 1.15 } },
		colors = { rgb(255, 120, 130), rgb(255, 255, 255), rgb(255, 214, 120) },
		dance = function(t, b)
			-- Ползёт еле-еле, исчезает за краем и вылетает с другой стороны.
			local x = if t < 2.6 then -8 + t * 1.5 elseif t < 3 then -4.1 + 24 * ((t - 2.6) / 0.4) ^ 2 else -20 + 20 * ramp(t, 3, 3.9)
			local rush = ramp(t, 2.3, 2.6) * (1 - ramp(t, 3.7, 4.1))
			local proud = ramp(t, 4.1, 4.5)
			return {
				root = move(x, proud * hop(b) * 0.3, 0) * turn(-rush * 0.12, -PI / 2 * (1 - ramp(t, 3.6, 4.2)) + ramp(t, 3.6, 4.2) * 0.45, proud * math.sin(b * PI) * 0.06),
				head = turn(rush * 0.35 + math.sin(t * 5) * 0.06, 0, proud * math.sin(b * PI) * 0.2),
				armL = turn(proud * 1.2 * hop(b), 0, 0),
				armR = turn(proud * 1.4 + rush * 0.4, 0, 0),
				cable = move(0, math.abs(math.sin(t * 26)) * 0.12 * (1 - proud), 0),
			}
		end,
	}

	-- Подсолнух Сеня вырастает из земли, поворачивается за солнцем и подбрасывает семечки.
	shows.senya = {
		beat = 0.7,
		groups = { Seeds = "armL" },
		sounds = { { 0.1, "leaves", 0.35, 0.9 }, { 2, "chimes", 0.1, 0.9 }, { 3.8, "seeds", 0.4, 1 }, { 5, "seeds", 0.3, 1.15 } },
		colors = { rgb(255, 214, 60), rgb(255, 170, 50), rgb(120, 200, 90) },
		dance = function(t, b)
			local grow = ramp(t, 0, 1.3)
			local sun = math.sin(math.clamp((t - 1.4) / 2.2, 0, 1) * PI * 2)
			local toss = bump(t, 3.6, 4.3) + bump(t, 4.8, 5.5)
			local sway = math.sin(b * PI)
			return {
				root = move(0, -7 * (1 - grow) + bump(t, 1.1, 1.5) * 0.7 + toss * 0.5, 0) * turn(0, (1 - grow) * PI * 3 + sun * 0.5, sway * 0.09),
				head = turn(0.25 * math.abs(sun) + toss * 0.3, sun * 0.6, -sway * 0.16),
				armL = turn(toss * 1.7, 0, -0.2 * hop(b)),
				armR = turn(0.3 * hop(b), 0, 0.5 * hop(b)),
			}
		end,
	}

	-- Ёж Колючкин прикатывается клубком, разворачивается, жонглирует яблоком и смущается.
	shows.ezh = {
		beat = 0.42,
		groups = { Snack = "extra" },
		sounds = { { 0.1, "leaves", 0.4, 1.3 }, { 1.7, "cup", 0.14, 1.2 }, { 2.6, "cup", 0.14, 1.3 }, { 3.5, "cup", 0.14, 1.4 } },
		colors = { rgb(255, 90, 80), rgb(170, 220, 90), rgb(255, 200, 130) },
		dance = function(t, b)
			local e = math.clamp(t / 1.2, 0, 1)
			local juggle = bump(t, 1.6, 2.4) + bump(t, 2.5, 3.3) + bump(t, 3.4, 4.2)
			local shy = ramp(t, 4.5, 4.9)
			return {
				root = move(16 * (1 - e), bump(t, 1.1, 1.6) * 1, 0)
					* turn(0, shy * 0.4, shy * math.sin(b * PI) * 0.1)
					* move(0, 2, 0) * turn(0, 0, (1 - e) * PI * 6) * move(0, -2, 0),
				head = turn(juggle * 0.4 - shy * 0.25, 0, shy * 0.2),
				armL = turn(shy * 1.3, shy * -0.4, 0),
				armR = turn(juggle * 0.8 + shy * 1.1, shy * 0.4, 0),
				extra = move(0, juggle * 3 + shy * 0.6, 0) * turn(t * 4 * math.min(juggle, 1), 0, 0),
			}
		end,
	}

	-- Крот Фонарёв вылезает из-под земли спиной к нам, ищет нас фонарём, находит и радуется.
	shows.krot = {
		beat = 0.5,
		groups = { Lantern = "armR" },
		sounds = { { 0.1, "dig", 0.4, 1 }, { 1.4, "dig", 0.3, 1.25 }, { 3.3, "beep", 0.07, 1.2 }, { 4.2, "chimes", 0.1, 0.75 } },
		colors = { rgb(255, 220, 110), rgb(170, 140, 230), rgb(255, 160, 170) },
		dance = function(t, b)
			local rise = ramp(t, 0.2, 0.9) * 0.55 + ramp(t, 1.3, 1.8) * 0.45
			local look = math.sin((t - 1.8) * 3) * ramp(t, 1.8, 2) * (1 - ramp(t, 3, 3.2))
			local found = ramp(t, 3, 3.5)
			local joy = ramp(t, 3.6, 3.9)
			return {
				root = move(joy * math.sin(b * PI) * 0.9, -6.6 * (1 - rise) + bump(t, 3.1, 3.7) * 1.4 + joy * hop(b) * 0.7, 0)
					* turn(0, PI * (1 - found) + look * 0.5, math.sin(t * 24) * 0.05 * (1 - rise) + joy * math.sin(b * PI) * 0.12),
				head = turn(look * 0.1, look * 0.6, joy * math.sin(b * PI) * 0.15),
				armL = turn(joy * 1.6 * hop(b), 0, -joy * 0.4),
				armR = turn((1 - joy) * 0.9 * ramp(t, 1.6, 1.9) + joy * 1.3 * hop(b), look * 0.4, joy * 0.3),
				shake = bump(t, 0.2, 0.9) * 0.4,
			}
		end,
	}

	return shows
end
