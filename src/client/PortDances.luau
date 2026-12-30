-- Выступления жителей «Ледяного порта»: кто скользит, кто марширует, кто катится. Toy (extra): мяч, луч и пингвинёнок.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Докер Ластик: въезжает на животе, вскакивает и пританцовывает вразвалку с ящиком.
	shows.lastik = {
		beat = 0.42,
		sounds = { { 0.2, "whoosh", 0.12, 1.1 }, { 1.7, "wings", 0.16, 1.3 }, { 3.6, "bell", 0.14, 1.2 } },
		colors = { rgb(255, 160, 70), rgb(255, 215, 90), rgb(120, 200, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local flat = 1 - ramp(t, 0.8, 1.3) -- лежит на животе
			local live = ramp(t, 1.3, 1.6)
			local sway = math.sin(b * PI) * live
			local wide = bump(t, 3.4, 5)
			return {
				root = move(16 * (1 - e) + sway * 0.7, flat * 0.9 + hop(b) * 0.35 * live + bump(t, 0.8, 1.4) * 1.4, 0)
					* turn(0, (1 - ramp(t, 0.9, 1.4)) * PI / 2 + wide * math.sin(t * 5) * 0.3, sway * 0.18) * turn(-flat * 1.35, 0, 0),
				head = turn(-flat * -0.5, 0, -sway * 0.2),
				armL = turn(0, 0, -flat * 0.8 - (0.3 * hop(b) + wide * 0.8) * live),
				armR = turn(wide * 0.6 + 0.2 * hop(b) * live, 0, 0),
			}
		end,
	}

	-- Тюлень Шлёп: приползает, крутит мяч на носу, подбрасывает его и ловит.
	shows.shlyop = {
		beat = 0.46,
		sounds = { { 0.3, "slime", 0.1, 1.2 }, { 2.1, "spring", 0.14, 1.4 }, { 3.1, "thud", 0.2, 1.6 }, { 4.1, "spring", 0.14, 1.6 }, { 5, "bell", 0.16, 1.4 } },
		colors = { rgb(230, 90, 90), rgb(255, 255, 255), rgb(255, 210, 90) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.3)
			local up = bump(t, 2, 3.1) + bump(t, 4, 5) * 1.3
			local clap = live * math.max(math.sin(b * PI * 2), 0)
			return {
				root = move(-14 * (1 - e), (1 - e) * math.abs(math.sin(t * 9)) * 0.7 + hop(b) * 0.18 * live, 0)
					* turn(-up * 0.12, -(1 - e) * PI / 2 + math.sin(b * PI / 2) * 0.2 * live, 0),
				head = turn(up * 0.14, 0, math.sin(b * PI) * 0.08 * live),
				armL = turn(0, 0, -clap * 0.7),
				armR = turn(0, 0, clap * 0.7),
				extra = move(0, up * 2.6, 0) * turn(0, t * 5, 0.25),
			}
		end,
	}

	-- Капитан Сосулька: держит шаг, словно палуба качается, смотрит в трубу и командует «полный вперёд».
	shows.sosulka = {
		beat = 0.6,
		sounds = { { 0.3, "cane", 0.12, 0.9 }, { 0.8, "cane", 0.12, 1 }, { 3.7, "shipHorn", 0.09, 1.3 } },
		colors = { rgb(150, 220, 255), rgb(255, 255, 255), rgb(255, 210, 110) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local deck = math.sin(t * 1.9) * (0.08 + 0.06 * e)
			local look = ramp(t, 1.5, 1.9) * (1 - ramp(t, 3.2, 3.5))
			local go = ramp(t, 3.5, 3.8)
			return {
				root = move(14 * (1 - e) + math.sin(t * 1.9) * 0.5 * e, math.abs(math.sin(t * 8)) * 0.25 * (1 - e) + hop(b) * 0.4 * go, 0)
					* turn(0, (1 - e) * PI / 2 + math.sin((t - 1.5) * 1.8) * 0.7 * look, deck),
				head = turn(0, 0, -deck * 1.4),
				armL = turn(go * (0.4 + 0.3 * hop(b)), 0, -look * 0.5),
				armR = turn(look * 0.75 + go * (1.1 + math.sin(b * PI) * 0.25), 0, 0),
			}
		end,
	}

	-- Боцман Пломбир: топает, свистит, садится в присядку и машет носками, как флажками.
	shows.plombir = {
		beat = 0.55,
		sounds = { { 0.5, "thud", 0.22, 0.7 }, { 1.6, "beep", 0.07, 1.8 }, { 3.2, "thud", 0.2, 0.8 }, { 4.3, "thud", 0.2, 0.85 } },
		colors = { rgb(255, 255, 255), rgb(100, 165, 235), rgb(235, 90, 90) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1.1), ramp(t, 1.1, 1.4)
			local squat = ramp(t, 2.8, 3.1) * (1 - ramp(t, 5, 5.3))
			local side = math.sin(b * PI) * live
			return {
				root = move(-15 * (1 - e) + side * 0.9, math.abs(math.sin(t * 7)) * 0.4 * (1 - e) + hop(b) * (0.25 + squat * 0.9) * live, 0)
					* turn(0, -(1 - e) * PI / 2 + squat * math.sin(b * PI) * 0.4, side * 0.1),
				head = turn(bump(t, 1.4, 2.3) * 0.2, side * 0.15, 0),
				armL = turn(squat * 0.9, 0, -live * hop(b) * 0.5),
				armR = turn(live * (0.9 + math.sin(b * PI * 2) * 0.45), 0, live * math.cos(b * PI) * 0.3),
				shake = bump(t, 0.5, 0.9) * 0.4,
			}
		end,
	}

	-- Маячник Мигалыч: идёт на цыпочках с фонарём, поднимает его, и луч на голове кружится всё быстрее.
	shows.migalych = {
		beat = 0.5,
		sounds = { { 1.4, "chimes", 0.13, 0.9 }, { 3, "spark", 0.05, 1.2 }, { 3.6, "chimes", 0.13, 1.2 } },
		colors = { rgb(255, 230, 140), rgb(235, 90, 85), rgb(120, 215, 215) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1.3), ramp(t, 1.3, 1.6)
			local shine = ramp(t, 2.9, 3.4)
			local sway = math.sin(b * PI) * live
			return {
				root = move(13 * (1 - e) + sway * 0.4, math.abs(math.sin(t * 6)) * 0.3 * (1 - e) + hop(b) * 0.55 * shine, 0)
					* turn(0, (1 - e) * PI / 2 + ramp(t, 3.4, 4.6) * PI * 2, sway * 0.1),
				head = turn(0, math.sin(t * 2.2) * 0.35 * (1 - shine), sway * 0.08),
				armL = turn(shine * (1 + 0.4 * hop(b)), 0, 0),
				armR = turn(live * 0.35 + shine * 0.9, 0, sway * 0.12),
				extra = turn(0, t * (1.5 + shine * 5), 0),
			}
		end,
	}

	-- Почтальон Рогач: скачет, бьёт чечётку, ноги разъезжаются на льду, но открытка цела.
	shows.rogach = {
		beat = 0.32,
		sounds = { { 0.3, "bikeBell", 0.1, 1.1 }, { 1.4, "cane", 0.1, 1.6 }, { 1.9, "cane", 0.1, 1.7 }, { 3.2, "whoosh", 0.12, 1.3 }, { 4.5, "envelope", 0.2, 1 } },
		colors = { rgb(230, 80, 80), rgb(255, 245, 225), rgb(110, 175, 240) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local slip = bump(t, 3, 4.3)
			local tap = hop(b) * live * (1 - slip)
			return {
				root = move(16 * (1 - e) + math.sin(b * PI / 2) * 0.5 * live + math.sin(t * 6) * slip * 1.3, math.abs(math.sin(t * 8)) * 1.2 * (1 - e) + tap * 0.3 + bump(t, 4.4, 5) * 1.6, 0)
					* turn(0, (1 - e) * PI / 2 + slip * math.sin(t * 6) * 0.5, math.sin(t * 11) * 0.28 * slip),
				head = turn(tap * 0.1, math.sin(b * PI / 2) * 0.2 * live, -math.sin(t * 11) * 0.3 * slip),
				armL = turn(slip * 1.4 * math.sin(t * 14), 0, -slip * 0.9),
				armR = turn(ramp(t, 4.4, 4.8) * 1.5 + slip * 0.8, 0, slip * 0.7),
			}
		end,
	}

	-- Моржиха Глыба: выплывает королевой, чистит бивни щёткой и кружится.
	shows.morzhiha = {
		beat = 0.75,
		sounds = { { 0.4, "thud", 0.24, 0.55 }, { 1.7, "brush", 0.16, 1.1 }, { 2.4, "brush", 0.16, 1.2 }, { 4, "chimes", 0.14, 0.85 } },
		colors = { rgb(225, 85, 130), rgb(255, 255, 255), rgb(255, 210, 100) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local scrub = ramp(t, 1.5, 1.8) * (1 - ramp(t, 3.3, 3.6))
			local spin = ramp(t, 3.6, 5)
			local sway = math.sin(b * PI) * e
			return {
				root = move(-15 * (1 - e) + sway * 0.7, hop(b) * 0.28 * e, 0) * turn(0, -(1 - e) * PI / 2 + spin * PI * 2, sway * 0.07),
				head = turn(-scrub * 0.1, scrub * math.sin(t * 9) * 0.12, sway * 0.06),
				armL = turn(0, 0, -hop(b) * 0.4 * (1 - scrub)),
				armR = turn(scrub * (0.35 + math.sin(t * 16) * 0.14), scrub * 0.45, bump(t, 3.6, 5) * 0.4),
				shake = bump(t, 0.4, 0.9) * 0.5,
			}
		end,
	}

	-- Айсберг Лёва: медленно всплывает снизу, переворачивается и подбрасывает пингвинёнка.
	shows.aisberg = {
		beat = 0.8,
		sounds = { { 0.1, "bubbles", 0.18, 0.8 }, { 1.2, "water", 0.12, 0.8 }, { 2.6, "chimes", 0.13, 0.75 }, { 4.2, "spring", 0.13, 1.5 } },
		colors = { rgb(170, 230, 255), rgb(255, 255, 255), rgb(150, 100, 80) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.5)
			local roll = ramp(t, 2.3, 3.7)
			local toss = bump(t, 4, 5.2)
			local rock = math.sin(t * 1.7) * 0.09 * e
			return {
				root = move(math.sin(t * 0.9) * 0.6 * e, -7 * (1 - e) + math.sin(t * 2.1) * 0.15 * e + bump(t, 2.3, 3.7) * 1.4, 0)
					* turn(0, (1 - e) * PI + roll * PI * 2, rock),
				head = turn(toss * 0.12, 0, -rock * 0.8),
				armL = turn(toss * 1.2, 0, -0.25 * hop(b) * e),
				armR = turn(0.25 * hop(b) * e, 0, 0),
				extra = move(0, toss * 2.8, 0) * turn(0, ramp(t, 4, 5.2) * PI * 4, 0),
			}
		end,
	}

	return shows
end
