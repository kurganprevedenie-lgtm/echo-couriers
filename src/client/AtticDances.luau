-- Выступления игрушек карты «Чердак после полуночи». Каждая двигается по-своему: на пружине, на носочке, строевым шагом.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau. extra: хвост кита и заводной ключ утки.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Заяц Пружин: скачет, как на пружине, и в конце прыгает выше всех с сальто.
	shows.attic_zayac = {
		beat = 0.4,
		sounds = { { 0.2, "spring", 0.18, 1.1 }, { 1.4, "ratchet", 0.12, 1.2 }, { 3.3, "spring", 0.22, 0.9 } },
		colors = { rgb(70, 190, 150), rgb(255, 190, 90), rgb(255, 170, 190) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local wind = bump(t, 1.2, 2.8) -- заводит ключик
			local crouch = bump(t, 2.8, 3.3)
			local fly = bump(t, 3.3, 4.5)
			local jump = hop(if t < 1 then t * 3 else b) * (1 - wind) * (1 - crouch) * (if t > 3.2 and t < 4.6 then 0 else 1)
			return {
				root = move(-14 * (1 - e), jump * 1.3 + fly * 4.5 - crouch * 0.1, 0)
					* turn(0, -(1 - e) * PI / 2 + math.sin(b * PI / 2) * 0.25 * live, 0)
					* move(0, 3 * fly, 0) * turn(-ramp(t, 3.4, 4.4) * PI * 2, 0, 0) * move(0, -3 * fly, 0),
				head = turn(crouch * 0.3 - fly * 0.2, 0, math.sin(b * PI) * 0.12 * live),
				armL = turn(0.5 * live + wind * 0.5, 0, wind * math.sin(t * 14) * 0.25),
				armR = turn(0.3 * hop(b) * live + fly * 1.6, 0, 0),
			}
		end,
	}

	-- Балерина Лира: выплывает на носочке, делает фуэте, как фигурка в шкатулке, и кланяется.
	shows.attic_lira = {
		beat = 0.7,
		sounds = { { 0.9, "musicBox", 0.3, 1 }, { 4.7, "chimes", 0.14, 1.1 } },
		colors = { rgb(255, 170, 200), rgb(255, 235, 215), rgb(200, 150, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local spin = ramp(t, 1.4, 4.3)
			local bow = bump(t, 4.6, 5.8)
			local sway = math.sin(b * PI) * ramp(t, 1.2, 1.5)
			return {
				root = move(14 * (1 - e) + math.sin(spin * PI * 2) * 1.4, 0.12 + bump(t, 1.4, 4.3) * 0.35 + bow * 0.25, (math.cos(spin * PI * 2) - 1) * 0.6)
					* turn(-bow * 0.4, (1 - e) * PI * 2 + spin * PI * 10, sway * 0.05),
				head = turn(-bow * 0.3, 0, sway * 0.12),
				armL = turn(0, 0, bow * 0.5 - bump(t, 1.4, 4.3) * 0.35),
				armR = turn(0, 0, bump(t, 1.4, 4.3) * 0.35 - bow * 0.5),
			}
		end,
	}

	-- Кит Лоскут: плывёт по воздуху, ныряет, выныривает и хлопает хвостом.
	shows.attic_kit = {
		beat = 0.9,
		sounds = { { 1.6, "whoosh", 0.12, 0.7 }, { 3, "thud", 0.25, 0.55 }, { 4.2, "chimes", 0.14, 0.8 } },
		colors = { rgb(110, 190, 200), rgb(240, 225, 190), rgb(120, 150, 240) },
		groups = { Tail = "extra" },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local leap = bump(t, 1.6, 3)
			local roll = ramp(t, 3.4, 4.6)
			local slope = math.cos(math.clamp((t - 1.6) / 1.4, 0, 1) * PI) * bump(t, 1.5, 3.1)
			local float = 0.35 + math.sin(t * 2.2) * 0.25
			return {
				root = move(15 * (1 - e), float * (1 - bump(t, 2.8, 3.2)) + leap * 3.2 + bump(t, 3.4, 4.6) * 1.2, 0)
					* turn(slope * 0.45, (1 - e) * PI / 2 + math.sin(b * PI / 2) * 0.3 * e, 0)
					* move(0, 2.4, 0) * turn(0, 0, roll * PI * 2) * move(0, -2.4, 0),
				wingL = turn(0, 0, math.sin(t * 4) * 0.3),
				wingR = turn(0, 0, -math.sin(t * 4) * 0.3),
				extra = turn(math.sin(t * 5) * 0.4, 0, 0),
				shake = bump(t, 3, 3.4) * 0.6,
			}
		end,
	}

	-- Щелкунчик Тим: марширует, отдаёт честь и щёлкает зубами на каждую долю.
	shows.attic_tim = {
		beat = 0.5,
		sounds = { { 0.3, "cane", 0.14, 0.8 }, { 0.7, "cane", 0.14, 0.85 }, { 2.1, "claws", 0.18, 0.8 }, { 3.6, "claws", 0.18, 0.9 } },
		colors = { rgb(220, 70, 60), rgb(255, 205, 100), rgb(90, 110, 190) },
		dance = function(t, b)
			local e, live = math.clamp(t / 1.1, 0, 1), ramp(t, 1.1, 1.3)
			local step = math.sin(t * 9) * (1 - live)
			local salute = ramp(t, 1.5, 1.8) * (1 - ramp(t, 2.8, 3.1))
			local party = ramp(t, 3.1, 3.4)
			-- Повороты строго по четверти
			local since = math.max(t - 3.4, 0)
			local yaw = math.min(math.floor(since / 0.5) + ramp(since % 0.5, 0, 0.18), 4) * PI / 2
			return {
				root = move(-14 * (1 - e), math.abs(step) * 0.35 + party * hop(b) * 0.5, 0)
					* turn(0, yaw - (1 - live) * PI / 2, step * 0.06),
				head = turn(-0.16 * hop(b) * live, 0, 0),
				armL = turn(step * 0.9 + party * hop(b) * 1.2, 0, 0),
				armR = turn(-step * 0.9 + salute * 2.5 + party * hop(b + 0.5) * 1.2, 0, -salute * 0.35),
			}
		end,
	}

	-- Утка Фитиль: её заводят, она вразвалку носится по кругу всё быстрее, пока завод не кончится.
	shows.attic_utka = {
		beat = 0.3,
		sounds = { { 1, "ratchet", 0.16, 1 }, { 1.5, "ratchet", 0.16, 1.15 }, { 2.2, "wings", 0.16, 1.2 }, { 5, "spring", 0.16, 0.7 } },
		colors = { rgb(255, 215, 70), rgb(255, 140, 60), rgb(130, 210, 255) },
		groups = { Key = "extra" },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local wound = ramp(t, 0.9, 1.9)
			local run = ramp(t, 2, 4.8)
			local live = bump(t, 1.9, 5)
			local a = run * PI * 6
			local tired = ramp(t, 4.9, 5.3)
			return {
				root = move(15 * (1 - e) + math.sin(a) * 2.6, hop(b) * 0.3 * (if e < 1 then 1 else live) + bump(t, 5.2, 5.6) * 0.7, (1 - math.cos(a)) * 1.2)
					* turn(tired * -0.12, (1 - e) * PI / 2 - a, math.sin(b * PI) * 0.16 * math.max(1 - e, live)),
				head = turn(tired * -0.2, math.sin(t * 9) * 0.12 * live, 0),
				wingL = turn(0, 0, -hop(b) * 0.7 * live),
				wingR = turn(0, 0, hop(b) * 0.7 * live),
				extra = turn(0, 0, wound * PI * 4 - run * PI * 12),
			}
		end,
	}

	-- Солдатик Кноп: вбегает с флажком, машет им во все стороны и прыгает «звёздочкой».
	shows.attic_knop = {
		beat = 0.45,
		sounds = { { 1.2, "beep", 0.1, 1.3 }, { 2.2, "whoosh", 0.1, 1.3 }, { 3.6, "bell", 0.16, 1.2 } },
		colors = { rgb(120, 190, 90), rgb(255, 130, 60), rgb(255, 235, 170) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 0.9), ramp(t, 0.9, 1.2)
			local wave = ramp(t, 1.2, 1.5) * (1 - ramp(t, 3.2, 3.5))
			local star = ramp(t, 3.5, 3.7)
			local open = hop(b)
			return {
				root = move(-15 * (1 - e) + math.sin(b * PI / 2) * wave, hop(if t < 1 then t * 4 else b) * (0.4 + star * 0.9), 0)
					* turn(0, -(1 - e) * PI / 2 + math.sin(b * PI / 2) * 0.35 * wave, math.sin(b * PI) * 0.06 * live),
				head = turn(0, math.sin(b * PI / 2) * 0.4 * wave, 0),
				armL = turn(0, 0, -star * open * 0.6),
				armR = turn(wave * 1.2, 0, wave * math.sin(t * 7) * 0.7 + star * open * 0.8),
			}
		end,
	}

	-- Клоун Кубик: вкатывается колесом, жонглирует руками и трясёт головой, как на пружинке.
	shows.attic_kubik = {
		beat = 0.36,
		sounds = { { 0.9, "spring", 0.2, 1.3 }, { 2, "horn", 0.12, 1.5 }, { 3.6, "spring", 0.2, 1 }, { 4.6, "horn", 0.12, 1.3 } },
		colors = { rgb(90, 160, 240), rgb(255, 90, 90), rgb(255, 210, 90) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local since = math.max(t - 1, 0) % 1.3 -- голова качается и затихает, потом снова
			local bob = math.exp(-since * 2.4) * math.sin(since * 16) * live
			local juggle = live * (1 - ramp(t, 3.3, 3.6))
			local flip = ramp(t, 3.6, 4.5)
			local edge = math.abs(math.sin((1 - e) * PI * 4)) -- на ребре кубик выше, иначе угол уходит в пол
			return {
				root = move(14 * (1 - e) + math.sin(b * PI / 2) * 0.9 * juggle, edge * 0.9 + hop(b) * 0.45 * live + bump(t, 3.6, 4.5) * 2.6, 0)
					* move(0, 3, 0) * turn(0, 0, (1 - e) * -PI * 2 + flip * PI * 2) * move(0, -3, 0),
				head = move(0, math.max(bob, 0) * 0.5, 0) * turn(bob * 0.2, 0, bob * 0.35),
				armL = turn(juggle * (0.7 + 0.6 * math.sin(t * 11)) + ramp(t, 4.5, 4.7) * 1.6, 0, 0),
				armR = turn(juggle * (0.7 - 0.6 * math.sin(t * 11)) + ramp(t, 4.5, 4.7) * 1.6, 0, 0),
			}
		end,
	}

	-- Часовой Ух: качается, как маятник, тикает и ровно в полночь ухает, распахнув крылья.
	shows.attic_uh = {
		beat = 0.5,
		sounds = { { 1.2, "cane", 0.12, 1.5 }, { 1.7, "cane", 0.12, 1.3 }, { 2.2, "cane", 0.12, 1.5 }, { 2.7, "cane", 0.12, 1.3 }, { 3.4, "bell", 0.3, 0.6 }, { 4.2, "wings", 0.18, 0.8 } },
		colors = { rgb(120, 130, 220), rgb(255, 205, 120), rgb(190, 130, 90) },
		dance = function(t, b)
			local fall = ramp(t, 0, 1) -- слетает сверху
			local tick = math.sin(b * PI) * ramp(t, 1.1, 1.3) * (1 - ramp(t, 3.1, 3.3))
			local wide = bump(t, 3.3, 5.6)
			local flap = (1 - fall) * math.sin(t * 16) * 0.5 + wide * 0.25 * math.sin(t * 14)
			return {
				root = move(-9 * (1 - fall), 9 * (1 - fall) + wide * 1.6, 0) * turn(0, -(1 - fall) * 0.8, tick * 0.2),
				head = turn(0, ramp(t, 3.7, 4) * (1 - ramp(t, 5, 5.3)) * math.sin((t - 3.7) * 3) * 0.9, -tick * 0.3),
				armL = turn(0, 0, -(1 - fall) * 0.9 - wide * 1 + flap),
				armR = turn(0, 0, (1 - fall) * 0.9 + wide * 1 - flap),
				shake = bump(t, 3.4, 3.8) * 0.5,
			}
		end,
	}

	return shows
end
