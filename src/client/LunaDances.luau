-- Выступления жителей «Луна-парка»: притяжение слабое, поэтому прыжки высокие и медленные.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}
	-- Медленный лунный прыжок: вверх и вниз по дуге
	local function leap(t: number, from: number, long: number, high: number): number
		local k = math.clamp((t - from) / long, 0, 1)
		return 4 * k * (1 - k) * high
	end

	-- Кролик Луник: три длинных прыжка через всю сцену, хрустит морковкой, а она улетает.
	shows.lunik = {
		beat = 0.6,
		sounds = { { 0.1, "spring", 0.14, 0.8 }, { 1, "spring", 0.14, 0.9 }, { 1.9, "spring", 0.14, 1 }, { 3.3, "spoonA", 0.16, 1.2 }, { 4.2, "spring", 0.16, 0.7 } },
		colors = { rgb(255, 156, 76), rgb(250, 248, 252), rgb(110, 200, 120) },
		dance = function(t, b)
			local e = math.clamp(t / 2.7, 0, 1)
			local bite = bump(t, 3, 3.7)
			local chase = leap(t, 4.1, 1.5, 5)
			return {
				root = move(-14 * (1 - e), leap(t, 0, 0.9, 4) + leap(t, 0.9, 0.9, 3.4) + leap(t, 1.8, 0.9, 2.6) + chase, 0) * turn(-chase * 0.04, -(1 - ramp(t, 2.3, 2.8)) * PI / 2, 0),
				head = turn(bite * 0.3 - chase * 0.06, 0, math.sin(b * PI) * 0.08 * ramp(t, 3, 3.2)),
				armL = turn(chase * 0.5, 0, 0),
				armR = turn(bite * 1.1 + chase * 0.55, 0, -bite * 0.5),
			}
		end,
	}

	-- Дядя Попкорн: подпрыгивает всё чаще, как зёрнышко на сковородке, и наконец «хлоп!»
	shows.popkorn = {
		beat = 0.4,
		sounds = { { 1.2, "crackle", 0.1, 1.4 }, { 2.2, "crackle", 0.12, 1.6 }, { 3.4, "partyHorn", 0.07, 1.1 }, { 4.4, "seeds", 0.16, 1.1 } },
		colors = { rgb(255, 246, 214), rgb(255, 212, 92), rgb(236, 84, 100) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local heat = ramp(t, 1, 3.3) * (1 - ramp(t, 3.3, 3.4))
			local pop = leap(t, 3.4, 1.3, 5.4)
			local shakeIt = ramp(t, 4.7, 4.9)
			return {
				root = move(14 * (1 - e) + math.sin(t * 31) * 0.12 * heat, math.abs(math.sin(t * 9 * (1 + heat))) * 0.7 * heat + pop, 0) * turn(0, (1 - e) * PI / 2 + ramp(t, 3.4, 4.7) * PI * 4, math.sin(t * 23) * 0.08 * heat),
				head = move(0, bump(t, 3.4, 4.2) * 0.8, 0) * turn(0, 0, math.sin(b * PI) * 0.1 * shakeIt),
				armL = turn(0, 0, -pop * 0.35 - heat * 0.4),
				armR = turn(shakeIt * (1.2 + math.sin(t * 22) * 0.3), 0, pop * 0.3 + heat * 0.4),
			}
		end,
	}

	-- Кассир Трёхглаз: отрывает билеты, кланяется каждому, хоть зритель и один.
	shows.kassir = {
		beat = 0.5,
		sounds = { { 1.2, "ratchet", 0.12, 1.3 }, { 2.1, "ratchet", 0.12, 1.35 }, { 3, "ratchet", 0.12, 1.4 }, { 4.2, "bikeBell", 0.12, 1.1 } },
		colors = { rgb(134, 206, 116), rgb(255, 212, 92), rgb(134, 98, 214) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local tear = bump(t, 1.1, 1.7) + bump(t, 2, 2.6) + bump(t, 2.9, 3.5)
			local side = if t < 1.8 then -1 elseif t < 2.7 then 0 else 1
			local party = ramp(t, 4, 4.3)
			return {
				root = move(-13 * (1 - e), leap(t, 0, 0.9, 2) + hop(b) * 0.8 * party, 0) * turn(tear * 0.22, side * 0.45 * (1 - party) * e - (1 - e) + party * math.sin(b * PI) * 0.35, 0),
				head = turn(tear * 0.15, 0, math.sin(t * 5) * 0.12 * party),
				armL = turn(party * 2.4 * hop(b), 0, -party * 0.2),
				armR = turn(tear * 1.5 + party * 0.8 * hop(b), 0, 0),
			}
		end,
	}

	-- Принцесса Вата: плывёт в вальсе, раздувается от гордости и чуть не улетает.
	shows.vata = {
		beat = 0.75,
		sounds = { { 0.5, "musicBox", 0.13, 1.1 }, { 3.4, "whoosh", 0.1, 0.8 }, { 4.6, "chimes", 0.13, 1.2 } },
		colors = { rgb(255, 176, 214), rgb(196, 190, 255), rgb(255, 230, 150) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.6)
			local waltz = ramp(t, 1.2, 1.6) * (1 - ramp(t, 3.2, 3.5))
			local float = bump(t, 3.3, 5.1)
			return {
				root = move(13 * (1 - e) + math.sin(t * 2) * 1.8 * waltz, 0.3 + math.sin(t * 3) * 0.25 + float * 3.2, math.cos(t * 2) * 0.8 * waltz) * turn(0, t * 2.6 * (waltz + 1 - e) + (1 - waltz) * 0, math.sin(t * 2) * 0.08),
				head = turn(0, 0, math.sin(b * PI) * 0.12),
				armL = turn(0, 0, -0.5 - float * 0.8 - math.sin(t * 9) * 0.3 * float),
				armR = turn(float * 0.6, 0, 0.3 + float * 0.6),
			}
		end,
	}

	-- Дед Комета: прилетает дугой через полсцены, долго тормозит, поправляет бороду.
	shows.kometych = {
		beat = 0.8,
		sounds = { { 0.1, "rocket", 0.07, 1.3 }, { 1.3, "thud", 0.22, 0.8 }, { 2.6, "brush", 0.16, 0.9 }, { 4.2, "chimes", 0.14, 0.8 } },
		colors = { rgb(150, 206, 246), rgb(255, 212, 92), rgb(255, 150, 192) },
		dance = function(t, b)
			local fly = math.clamp(t / 1.3, 0, 1)
			local slide = ramp(t, 1.3, 2.2)
			local comb = ramp(t, 2.4, 2.7) * (1 - ramp(t, 3.9, 4.1))
			local joy = ramp(t, 4.1, 4.4)
			return {
				root = move(-19 * (1 - fly) + 3 * fly * (1 - slide), 10 * (1 - fly) ^ 1.5 + hop(b) * 1 * joy, 0) * turn(0, -(1 - slide) * PI / 2 * (1 - fly * 0.4) + joy * math.sin(b * PI / 2) * 0.4, (1 - slide) * fly * 0.25),
				head = turn(comb * -0.15, 0, math.sin(t * 7) * 0.08 * comb),
				armL = turn(joy * 1.2 * hop(b), 0, -(1 - fly) * 1.2),
				armR = turn(comb * (1.2 + math.sin(t * 7) * 0.45), 0, -comb * 0.5),
				shake = bump(t, 1.3, 1.6) * 0.4,
			}
		end,
	}

	-- Жонглёр Хоп: мячики кружат сами по себе, он сам делает сальто и успевает их догнать.
	shows.zhongler = {
		beat = 0.4,
		sounds = { { 0.2, "bikeBell", 0.1, 1.4 }, { 2.4, "whoosh", 0.13, 1 }, { 3.7, "spring", 0.16, 1.1 }, { 4.3, "applause", 0.08, 1.1 } },
		colors = { rgb(236, 84, 100), rgb(255, 212, 92), rgb(108, 216, 188) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local flip = ramp(t, 2.3, 3.7)
			local pump = math.sin(t * 9)
			return {
				root = move(-13 * (1 - e) + math.sin(t * 2.2) * 1.2 * live * (1 - bump(t, 2, 4)), leap(t, 2.3, 1.4, 5.2) + hop(b) * 0.4 * live, 0) * turn(flip * PI * 2, -(1 - e) * PI / 2, 0),
				head = turn(-0.15 * live, 0, math.sin(t * 4.5) * 0.1),
				armL = turn(pump * 0.6, 0, -0.1),
				armR = turn(-pump * 0.6, 0, 0.1),
				extra = move(0, math.sin(t * 6) * 0.4, 0) * turn(0, 0, math.sin(t * 4.5) * 0.35),
			}
		end,
	}

	-- Силач Мышонок: тужится, гантеля дрожит, раз, и он подпрыгивает вместе с ней под самый потолок.
	shows.silach = {
		beat = 0.55,
		sounds = { { 0.4, "thud", 0.2, 0.7 }, { 1, "thud", 0.2, 0.75 }, { 3.1, "spring", 0.2, 0.6 }, { 5, "thud", 0.26, 0.6 } },
		colors = { rgb(236, 84, 100), rgb(255, 212, 92), rgb(180, 190, 214) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local strain = ramp(t, 1.5, 2) * (1 - ramp(t, 3, 3.1))
			local fly = leap(t, 3.1, 1.9, 6.4)
			local press = ramp(t, 3.05, 3.2)
			return {
				root = move(12 * (1 - e) + math.sin(t * 38) * 0.08 * strain, math.abs(math.sin(t * 5)) * 0.3 * (1 - e) - strain * 0.35 + fly, 0) * turn(strain * 0.12, (1 - e) * PI / 2, math.sin(t * 5) * 0.12 * (1 - e)),
				head = turn(-strain * 0.2, 0, math.sin(t * 30) * 0.05 * strain),
				armL = turn(0, 0, -strain * 0.15),
				armR = move(0, -strain * 0.5 + press * 0.35 * hop(b), 0),
				shake = bump(t, 5, 5.4) * 0.5,
			}
		end,
	}

	-- Гадалка Звездана: парит над полом, водит руками вокруг шара, видит что-то смешное.
	shows.gadalka = {
		beat = 0.9,
		sounds = { { 0.4, "chimes", 0.13, 0.7 }, { 2.2, "pearl", 0.16, 0.9 }, { 3.8, "bell", 0.14, 1.4 } },
		colors = { rgb(150, 110, 230), rgb(150, 226, 255), rgb(255, 212, 92) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.6)
			local look = ramp(t, 1.8, 2.2) * (1 - ramp(t, 3.6, 3.8))
			local laugh = ramp(t, 3.8, 4)
			return {
				root = move(-11 * (1 - e), 0.7 + math.sin(t * 2.2) * 0.35 + bump(t, 3.7, 4.4) * 1.4, -look * 0.7) * turn(look * 0.14, (1 - e) * PI * 2, math.sin(t * 1.6) * 0.05),
				head = turn(look * 0.35 - laugh * 0.12, math.sin(t * 3) * 0.3 * look, math.sin(t * 13) * 0.05 * laugh),
				armL = turn(math.sin(t * 4) * 0.35 * look + laugh * 1.4, 0, -math.cos(t * 4) * 0.3 * look),
				armR = move(0, math.sin(t * 3) * 0.2, 0) * turn(look * 0.12, 0, 0),
			}
		end,
	}

	-- Луноход Тузик: носится кругами, буксует, принюхивается и крутит хвостом-антенной.
	shows.tuzik = {
		beat = 0.36,
		sounds = { { 0.2, "motor", 0.1, 1.5 }, { 2.2, "beep", 0.08, 1.5 }, { 2.7, "beep", 0.08, 1.7 }, { 3.6, "dig", 0.18, 1.2 }, { 4.8, "beep", 0.08, 1.9 } },
		colors = { rgb(255, 156, 76), rgb(226, 230, 244), rgb(90, 146, 236) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.8)
			local lap = ramp(t, 0.8, 2.2)
			local a = lap * PI * 2
			local dig = ramp(t, 3.4, 3.6) * (1 - ramp(t, 4.4, 4.6))
			local joy = ramp(t, 4.6, 4.8)
			return {
				root = move(-16 * (1 - e) + math.sin(a) * 3.6, math.abs(math.sin(t * 22)) * 0.1 + hop(b) * 0.9 * joy, (1 - math.cos(a)) * 1.6) * turn(-dig * 0.2, -(1 - e) * PI / 2 - a + math.sin(t * 24) * 0.12 * dig, 0),
				head = turn(bump(t, 2.3, 3.3) * 0.35 + dig * 0.35, math.sin(t * 9) * 0.35 * bump(t, 2.3, 3.3), math.sin(b * PI) * 0.18 * joy),
				armL = turn(dig * math.sin(t * 24) * 0.8, 0, 0),
				armR = turn(joy * 0.4 * hop(b), 0, 0),
			}
		end,
	}

	-- Мим Тишина: упирается в невидимую стену, тянет невидимый канат и ставит коробку. Почти без звука!
	shows.mim = {
		beat = 0.7,
		sounds = { { 2.4, "whoosh", 0.05, 1.2 }, { 4.5, "thud", 0.2, 0.6 } },
		colors = { rgb(250, 248, 252), rgb(236, 84, 100), rgb(120, 116, 150) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local wall = ramp(t, 1.1, 1.3) * (1 - ramp(t, 2.3, 2.5))
			local rope = ramp(t, 2.5, 2.7) * (1 - ramp(t, 3.9, 4.1))
			local pull = math.sin(t * 5) * rope
			local drop = bump(t, 4.2, 4.9)
			local bow = ramp(t, 5, 5.3)
			return {
				root = move(-12 * (1 - e) + pull * 0.9 + rope, 0, -wall * 0.3) * turn(bow * 0.3 - drop * 0.1, -(1 - e) * PI / 2 + rope * 0.9, pull * -0.18),
				head = turn(bow * 0.25, wall * math.sin(t * 5) * 0.4, 0),
				armL = move(0, wall * math.max(math.sin(t * 8), 0) * 0.9, 0) * turn(rope * (0.2 + pull * 0.4) + bow * 0.5, 0, -wall * 0.25 - bow * 0.8),
				armR = move(0, wall * math.max(-math.sin(t * 8), 0) * 0.9 - drop * 0.8, 0) * turn(rope * (0.2 - pull * 0.4), 0, wall * 0.25),
				shake = bump(t, 4.5, 4.8) * 0.3,
			}
		end,
	}

	-- Фотограф Вспых: скачет на треноге, прицеливается, приседает, «щёлк», и сам моргнул.
	shows.fotograf = {
		beat = 0.45,
		sounds = { { 0.3, "cane", 0.14, 1.2 }, { 0.9, "cane", 0.14, 1.25 }, { 2.3, "beep", 0.07, 1.3 }, { 2.9, "ratchet", 0.13, 1.6 }, { 4.2, "ratchet", 0.13, 1.7 } },
		colors = { rgb(255, 156, 76), rgb(140, 220, 255), rgb(255, 250, 220) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local aim = ramp(t, 1.6, 1.9) * (1 - ramp(t, 3.1, 3.3)) + ramp(t, 3.5, 3.8) * (1 - ramp(t, 4.4, 4.6))
			local snap = math.max(bump(t, 2.85, 3.15), bump(t, 4.15, 4.45))
			local joy = ramp(t, 4.7, 4.9)
			return {
				root = move(14 * (1 - e) + (if t > 3.3 then 1.4 else 0) * ramp(t, 3.3, 3.6) * (1 - joy), leap(t % 0.65, 0, 0.65, 1.4) * (1 - e) - aim * 0.2 + hop(b) * 1 * joy, -aim * 0.8 + snap * 0.5) * turn(0, (1 - e) * 0.9, 0),
				head = turn(aim * 0.12 - snap * 0.25, 0, aim * math.sin(t * 3) * 0.2 + math.sin(b * PI) * 0.14 * joy),
				armL = turn(aim * 1.2, 0, -joy * hop(b)),
				armR = turn(joy * 1.2 * hop(b), 0, 0),
			}
		end,
	}

	-- Директор Месяц: торжественно спускается с неба, стучит тростью, кланяется и раскрывает объятия всему парку.
	shows.direktor = {
		beat = 0.6,
		sounds = { { 0.3, "chimes", 0.15, 0.8 }, { 1.9, "cane", 0.2, 0.9 }, { 2.4, "cane", 0.2, 0.95 }, { 3.4, "applause", 0.1, 1 }, { 4.6, "partyHornLong", 0.06, 1 } },
		colors = { rgb(255, 234, 164), rgb(196, 56, 86), rgb(150, 230, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.7)
			local knock = bump(t, 1.7, 2.1) + bump(t, 2.2, 2.6)
			local bow = bump(t, 2.8, 4.2)
			local party = ramp(t, 4.2, 4.6)
			return {
				root = move(-2 * (1 - e), 12 * (1 - e) + hop(b) * 1.1 * party, 0) * turn(-bow * 0.35, (1 - e) * PI * 2 + party * math.sin(b * PI / 2) * 0.35, math.sin(b * PI) * 0.06 * party),
				head = turn(-bow * 0.2, 0, math.sin(b * PI) * 0.1 * party),
				armL = turn(bow * 0.9, 0, -party * (1.3 + hop(b) * 0.4) - (1 - e) * 0.8),
				armR = move(0, knock * 0.5, 0) * turn(party * 0.5, 0, party * (0.7 + hop(b) * 0.3)),
				shake = 0,
			}
		end,
	}

	return shows
end
