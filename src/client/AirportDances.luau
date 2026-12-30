-- Выступления жителей «Птичьего аэропорта»: у каждого своё движение и характер.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Пеликан Багаж: вваливается вразвалку, ловит чемодан клювом, раздувается и довольно хлопает крыльями.
	shows.pelikan = {
		beat = 0.6,
		sounds = { { 0.4, "thud", 0.2, 0.8 }, { 1, "thud", 0.2, 0.85 }, { 2.3, "suction", 0.2, 0.9 }, { 3.6, "wings", 0.18, 0.8 } },
		colors = { rgb(255, 156, 70), rgb(250, 248, 242), rgb(92, 158, 232) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1.3), ramp(t, 3, 3.3)
			local gulp = bump(t, 1.8, 2.8)
			local flap = live * math.sin(t * 12)
			return {
				root = move(-15 * (1 - e), math.abs(math.sin(t * 6)) * 0.4 * (1 - e) + hop(b) * 0.5 * live, 0) * turn(0, -(1 - e) * PI / 2, math.sin(t * 6) * 0.14 * (1 - e) + math.sin(b * PI) * 0.1 * live),
				head = turn(gulp * 0.7 - live * 0.1 * hop(b), 0, math.sin(t * 26) * 0.06 * bump(t, 2.5, 3.1)),
				armL = turn(0, 0, -live * 0.7 - flap * 0.35),
				armR = turn(0, 0, live * 0.5 + flap * 0.3),
			}
		end,
	}

	-- Стюардесса Колибри: порхает восьмёркой так быстро, что крылья не видно, и не проливает ни капли.
	shows.kolibri = {
		beat = 0.3,
		sounds = { { 0.2, "wings", 0.16, 1.5 }, { 1.6, "chimes", 0.12, 1.4 }, { 3.2, "wings", 0.16, 1.6 }, { 4.6, "cup", 0.16, 1.2 } },
		colors = { rgb(60, 200, 165), rgb(255, 146, 178), rgb(255, 210, 90) },
		dance = function(t, b)
			local e, land = ramp(t, 0, 0.9), ramp(t, 4.4, 5)
			local fly = 1 - land
			local a = (t - 0.9) * 2.2 * ramp(t, 0.9, 1.2)
			return {
				root = move(13 * (1 - e) + math.sin(a) * 4.4 * fly, (1.6 + 4 * (1 - e) + math.sin(a * 2) * 0.9) * fly + hop(b) * 0.4 * land, math.sin(a * 2) * 1.2 * fly) * turn(0, math.cos(a) * -0.4 * fly, math.cos(a) * -0.22 * fly),
				head = turn(0, math.sin(b * PI) * 0.15 * land, math.sin(a) * 0.1),
				armL = turn(0, 0, (-0.6 + math.sin(t * 52) * 0.55) * fly),
				armR = turn(0, 0, 0.15 * fly), -- в этом крыле поднос
			}
		end,
	}

	-- Диспетчер Стриж: сигналит крыльями «ко мне, ко мне», смотрит в бинокль, находит самолёт у себя за спиной.
	shows.strizh = {
		beat = 0.45,
		sounds = { { 0.8, "beep", 0.08, 1.2 }, { 1.7, "beep", 0.08, 1.2 }, { 3.7, "partyHorn", 0.07, 1.3 }, { 4.4, "wings", 0.16, 1.2 } },
		colors = { rgb(90, 120, 210), rgb(230, 84, 78), rgb(255, 208, 84) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.8)
			local signal = ramp(t, 0.8, 1) * (1 - ramp(t, 2.2, 2.4))
			local seek = ramp(t, 2.3, 2.6) * (1 - ramp(t, 3.4, 3.6))
			local found = ramp(t, 3.7, 3.9)
			return {
				root = move(-13 * (1 - e), 3 * (1 - e) + bump(t, 3.7, 4.3) * 2 + hop(b) * 0.5 * found, 0) * turn(0, -(1 - e) * 1.1 + ramp(t, 3.4, 3.7) * PI * 2 + math.sin(b * PI) * 0.15 * found, 0),
				head = turn(seek * 0.1, math.sin(t * 5) * 0.75 * seek, math.sin(b * PI) * 0.12 * found),
				armL = turn(0, 0, -signal * (1.5 + math.sin(t * 9) * 0.5) - found * 1.2 * hop(b)),
				armR = turn(seek * 1.9 + found * 0.8 * hop(b), 0, signal * (1.2 + math.sin(t * 9) * 0.4)),
			}
		end,
	}

	-- Страус Разбег: носится туда-сюда всё быстрее, раскидывает крылья и подпрыгивает. Почти полетел!
	shows.straus = {
		beat = 0.32,
		sounds = { { 0.3, "thruster", 0.1, 1.2 }, { 1.6, "whoosh", 0.16, 1 }, { 2.8, "whoosh", 0.16, 1.2 }, { 4, "spring", 0.18, 0.9 }, { 5, "thud", 0.2, 0.9 } },
		colors = { rgb(230, 84, 78), rgb(255, 208, 84), rgb(110, 180, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.7)
			local run = ramp(t, 0.7, 0.9) * (1 - ramp(t, 3.7, 3.9))
			local a = (t - 0.7) * 2.6
			local jump = bump(t, 3.9, 5.1)
			local wide = run + jump
			return {
				root = move(-17 * (1 - e) + math.sin(a) * 5.5 * run, math.abs(math.sin(t * 13)) * 0.45 * (run + 1 - e) + jump * 4.6, 0)
					* turn(-0.12 * run, (-math.cos(a) * 1.35) * run - (1 - e) * PI / 2, math.sin(t * 13) * 0.05),
				head = turn(math.sin(t * 13) * 0.16 * run - jump * 0.3, 0, 0),
				armL = turn(0, 0, -wide * 1.1 - math.sin(t * 18) * 0.4 * jump),
				armR = turn(0, 0, wide * 1 + math.sin(t * 18) * 0.4 * jump),
				shake = bump(t, 5, 5.3) * 0.3,
			}
		end,
	}

	-- Павлин Паспорт: важно выходит, строго сверяет фото и с размаху ставит печать. Одобрено!
	shows.pavlin = {
		beat = 0.55,
		sounds = { { 1.7, "pages", 0.14, 1 }, { 3.1, "thud", 0.24, 1.1 }, { 3.9, "chimes", 0.14, 1 } },
		colors = { rgb(70, 190, 140), rgb(60, 120, 210), rgb(255, 208, 84) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local check = ramp(t, 1.5, 1.8) * (1 - ramp(t, 2.6, 2.8))
			local up, hit = ramp(t, 2.6, 2.95) * (1 - ramp(t, 3, 3.1)), bump(t, 3.05, 3.5)
			local proud = ramp(t, 3.7, 4)
			return {
				root = move(14 * (1 - e), math.abs(math.sin(t * 5)) * 0.25 * (1 - e) + hop(b) * 0.35 * proud, 0) * turn(0, (1 - e) * 1.2 + math.sin(b * PI / 2) * 0.35 * proud, 0),
				head = turn(check * 0.3 - proud * 0.15, check * math.sin(t * 6) * 0.35, 0),
				armL = turn(check * 0.8 + hit * 0.5, 0, 0),
				armR = turn(up * 2.4 + hit * 0.4, 0, -hit * 0.5 + proud * 0.3 * hop(b)),
				shake = bump(t, 3.05, 3.3) * 0.3,
			}
		end,
	}

	-- Капитан Аист: чеканит шаг, отдаёт честь и медленно кланяется, а потом не удержался и закружился.
	shows.aist = {
		beat = 0.5,
		sounds = { { 0.4, "cane", 0.16, 1 }, { 0.9, "cane", 0.16, 1 }, { 1.4, "cane", 0.16, 1 }, { 2.2, "bell", 0.14, 1.1 }, { 4.2, "wings", 0.18, 0.9 } },
		colors = { rgb(70, 100, 180), rgb(250, 248, 242), rgb(230, 84, 78) },
		dance = function(t, b)
			local e = math.clamp(t / 1.7, 0, 1)
			local salute = ramp(t, 1.9, 2.1) * (1 - ramp(t, 2.9, 3.1))
			local bow = bump(t, 3, 4)
			local spin = ramp(t, 4.1, 5.2)
			return {
				root = move(-13 * (1 - e), math.abs(math.sin(t * 6.3)) * 0.3 * (1 - ramp(t, 1.6, 1.8)) + hop(b) * 0.4 * spin, 0) * turn(-bow * 0.4, -(1 - ramp(t, 1.5, 1.8)) * PI / 2 + spin * PI * 4, 0),
				head = turn(-bow * 0.35, 0, math.sin(b * PI) * 0.1 * spin),
				armL = turn(0, 0, -salute * 2.3 - bump(t, 4.1, 5.4) * 1.2),
				armR = turn(math.sin(t * 6.3) * 0.5 * (1 - ramp(t, 1.6, 1.8)), 0, bump(t, 4.1, 5.4) * 0.8),
			}
		end,
	}

	-- Механик Киви: заводит крылья на пружинках, они жужжат, он взлетает на полметра, шлёпается и очень рад.
	shows.kivi = {
		beat = 0.36,
		sounds = { { 1, "ratchet", 0.14, 1.1 }, { 2.4, "thruster", 0.09, 1.5 }, { 3.9, "slime", 0.16, 1.1 }, { 4.6, "bikeBell", 0.12, 1.2 } },
		colors = { rgb(255, 208, 84), rgb(92, 158, 232), rgb(230, 84, 78) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.8)
			local wind = ramp(t, 0.9, 1.1) * (1 - ramp(t, 2, 2.2))
			local fly = bump(t, 2.2, 3.9)
			local joy = ramp(t, 4.4, 4.6)
			local buzz = math.sin(t * 44) * 0.5 * ramp(t, 2.1, 2.3) * (1 - ramp(t, 3.7, 3.9))
			local flat = bump(t, 3.85, 4.4)
			return {
				root = move(12 * (1 - e) + math.sin(t * 7) * 0.5 * fly, hop(b) * 0.6 * (joy + 1 - e) + fly * 2.6 - flat * 0.5, 0) * turn(-flat * 0.5, math.sin(t * 4) * 0.4 * fly + joy * math.sin(b * PI) * 0.3, math.sin(t * 9) * 0.15 * fly),
				head = turn(wind * 0.3, math.sin(t * 14) * 0.2 * wind, 0),
				armL = turn(wind * math.sin(t * 14) * 0.6, 0, -buzz - joy * hop(b) * 0.6),
				armR = turn(wind * math.cos(t * 14) * 0.6, 0, buzz + joy * hop(b) * 0.6),
			}
		end,
	}

	-- Фламинго Йога: стоит на одной ноге, тянется влево и вправо, почти падает, но ловит равновесие.
	shows.flamingo = {
		beat = 1,
		sounds = { { 0.6, "chimes", 0.12, 0.8 }, { 2.9, "whoosh", 0.1, 0.8 }, { 4.2, "bell", 0.12, 1.2 } },
		colors = { rgb(255, 150, 180), rgb(110, 210, 180), rgb(170, 150, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local calm = ramp(t, 1.2, 1.5)
			local wobble = ramp(t, 2.7, 3) * (1 - ramp(t, 3.9, 4.2))
			local sway = math.sin((t - 1.2) * 1.7) * calm * (1 - wobble)
			return {
				root = move(-13 * (1 - e), hop(t / 0.3) * 0.9 * (1 - e), 0) * turn(0, -(1 - e) * 0.8, sway * 0.25 + math.sin(t * 9) * 0.3 * wobble),
				head = turn(-0.08 * calm, 0, -sway * 0.35 - math.sin(t * 9) * 0.2 * wobble),
				armL = turn(0, 0, -calm * (1.1 + sway * 0.5) - math.sin(t * 16) * 0.5 * wobble),
				armR = turn(0, 0, calm * (0.9 - sway * 0.5) + math.sin(t * 16) * 0.5 * wobble),
			}
		end,
	}

	-- Турист Додо: семенит мимо, спохватывается, возвращается, машет билетом и фотографирует всех подряд.
	shows.dodo = {
		beat = 0.5,
		sounds = { { 0.3, "thud", 0.14, 1.1 }, { 1.4, "ratchet", 0.1, 1.2 }, { 3, "beep", 0.08, 1 }, { 3.9, "beep", 0.08, 1.1 }, { 4.8, "applause", 0.08, 1.1 } },
		colors = { rgb(80, 200, 200), rgb(255, 208, 84), rgb(250, 230, 180) },
		dance = function(t, b)
			local past = ramp(t, 0, 1.3)
			local back = ramp(t, 1.5, 2.3)
			local walk = (1 - ramp(t, 1.2, 1.35)) + ramp(t, 1.5, 1.6) * (1 - ramp(t, 2.2, 2.3))
			local click = math.max(bump(t, 2.9, 3.3), bump(t, 3.8, 4.2))
			local joy = ramp(t, 4.5, 4.8)
			return {
				root = move(-15 + past * 20 - back * 5, math.abs(math.sin(t * 9)) * 0.4 * walk + hop(b) * 0.6 * joy, 0)
					* turn(click * 0.12, -PI / 2 + ramp(t, 1.4, 1.6) * PI - ramp(t, 2.1, 2.4) * PI / 2 + (ramp(t, 3.3, 3.6) - ramp(t, 4.2, 4.5)) * 0.6, math.sin(t * 9) * 0.1 * walk),
				head = turn(click * -0.25, 0, math.sin(b * PI) * 0.12 * joy),
				armL = turn(click * 1.2, 0, -joy * hop(b) * 0.9),
				armR = turn(joy * (1.6 + math.sin(t * 14) * 0.3), 0, 0.2 * joy),
			}
		end,
	}

	-- Кондор Громила: грозно приземляется, все дрожат, а он качает мишку и вытирает слезинку.
	shows.kondor = {
		beat = 0.8,
		sounds = { { 0.2, "wings", 0.2, 0.7 }, { 0.95, "thud", 0.28, 0.6 }, { 2.6, "musicBox", 0.14, 1 }, { 4.7, "purr", 0.14, 0.8 } },
		colors = { rgb(90, 86, 120), rgb(230, 84, 78), rgb(220, 170, 110) },
		dance = function(t, b)
			local fall = math.clamp(t / 0.95, 0, 1) ^ 2
			local wide = 1 - ramp(t, 1.5, 2)
			local rock = ramp(t, 2.3, 2.7)
			local tear = bump(t, 4.2, 5.2)
			return {
				root = move(0, 13 * (1 - fall) - bump(t, 0.95, 1.4) * 0.5, 0) * turn(0, 0, math.sin(b * PI) * 0.13 * rock),
				head = turn(-bump(t, 1, 1.8) * 0.2 - rock * 0.18, rock * -0.35, math.sin(b * PI) * 0.1 * rock),
				armL = turn(tear * 2, 0, -wide * (1 + math.sin(t * 14) * 0.4 * (1 - fall)) + tear * 0.4),
				armR = turn(rock * (0.7 + math.sin(b * PI) * 0.15), 0, wide * (1 + math.sin(t * 14) * 0.4 * (1 - fall)) - rock * 0.2),
				shake = bump(t, 0.95, 1.3) * 0.6,
			}
		end,
	}

	return shows
end
