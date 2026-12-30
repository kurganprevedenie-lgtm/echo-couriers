-- Выступления жителей «Острова Вулкан»: у каждого своё движение и характер.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Саламандра Жарик: вбегает, пробует перец, краснеет, прыгает, как на горячем песке.
	shows.zharik = {
		beat = 0.4,
		sounds = { { 0.3, "whoosh", 0.12, 1.2 }, { 1.7, "spoonA", 0.16, 1.1 }, { 2.9, "spring", 0.16, 1.2 }, { 4.6, "pan", 0.1, 1.1 } },
		colors = { rgb(255, 120, 50), rgb(255, 210, 90), rgb(110, 200, 110) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local taste = ramp(t, 1.4, 1.7) * (1 - ramp(t, 2.6, 2.8))
			local hot = ramp(t, 2.8, 3) * (1 - ramp(t, 4.8, 5.1))
			local quick = math.abs(math.sin(t * 11)) * hot
			return {
				root = move(-15 * (1 - e) + math.sin(t * 5) * hot * 1.4, math.abs(math.sin(t * 9)) * 0.5 * (1 - e) + quick * 1.2 + hop(b) * 0.25 * live, 0)
					* turn(0, -(1 - e) * PI / 2 + ramp(t, 3, 4.6) * PI * 2, math.sin(b * PI) * 0.1 * live),
				head = turn(taste * -0.25 + quick * 0.2, 0, math.sin(t * 24) * 0.08 * hot),
				armL = turn(quick * 1.6, 0, -hot * 0.6),
				armR = turn(taste * 1.1 + quick * 1.4, 0, -taste * 0.4 + hot * 0.4),
			}
		end,
	}

	-- Попугай Перчик: слетает сверху, кивает в такт будильнику и всё повторяет дважды.
	shows.perchik = {
		beat = 0.36,
		sounds = { { 0.2, "wings", 0.2, 1.2 }, { 1.4, "bikeBell", 0.12, 1.2 }, { 2.2, "bikeBell", 0.12, 1.2 }, { 3.8, "wings", 0.18, 1.3 } },
		colors = { rgb(230, 80, 70), rgb(90, 150, 230), rgb(255, 212, 90) },
		dance = function(t, b)
			local fall, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local ring = math.max(bump(t, 1.4, 1.9), bump(t, 2.2, 2.7))
			local fly = bump(t, 3.6, 5.2)
			local flap = (1 - fall + fly) * math.sin(t * 17)
			return {
				root = move(11 * (1 - fall) + math.sin(t * 3) * fly * 2, 8 * (1 - fall) + fly * 2.8 + hop(b) * 0.3 * live, 0)
					* turn(0, (1 - fall) * 0.9 + fly * math.sin(t * 3) * 0.5, math.sin(b * PI) * 0.1 * live + ring * math.sin(t * 45) * 0.07),
				head = turn(-0.3 * hop(b) * live, math.floor(t * 1.6) % 2 * 0.5 * live - 0.25 * live, 0),
				armL = turn(0, 0, -(1 - fall + fly) * 0.9 - flap * 0.7),
				armR = turn(0, 0, (1 - fall + fly) * 0.9 + flap * 0.7),
			}
		end,
	}

	-- Черепаха Пемза: идёт еле-еле, потом прячется в панцирь и крутится волчком. Вот это скорость!
	shows.pemza = {
		beat = 0.7,
		sounds = { { 0.5, "thud", 0.18, 0.7 }, { 1.2, "thud", 0.18, 0.75 }, { 2.4, "ratchet", 0.12, 0.9 }, { 2.9, "whoosh", 0.16, 0.9 } },
		colors = { rgb(130, 190, 120), rgb(255, 150, 190), rgb(230, 80, 70) },
		dance = function(t, b)
			local e = math.clamp(t / 1.9, 0, 1)
			local crouch = ramp(t, 2.2, 2.6) * (1 - ramp(t, 4.6, 4.9))
			local spin = ramp(t, 2.6, 4.6)
			return {
				root = move(-9 * (1 - e) + math.sin(spin * PI * 2) * 2.4, math.abs(math.sin(t * 4)) * 0.18 * (1 - ramp(t, 1.8, 2)) + bump(t, 4.8, 5.4) * 1.1, 0)
					* turn(0, -(1 - ramp(t, 1.6, 2)) * PI / 2 + spin * PI * 10, math.sin(t * 4) * 0.07 * (1 - crouch)),
				head = move(0, -crouch * 1.3, crouch * 0.6),
				armL = move(crouch * 0.6, 0, 0) * turn(ramp(t, 4.9, 5.2) * 2, 0, 0),
				armR = move(-crouch * 0.6, 0, 0) * turn(ramp(t, 4.9, 5.2) * 2, 0, 0),
			}
		end,
	}

	-- Краб Кокос: бегает только боком, щёлкает клешнями над головой.
	shows.kokos = {
		beat = 0.34,
		sounds = { { 0.4, "claws", 0.18, 1.1 }, { 1.6, "claws", 0.18, 1.3 }, { 2.4, "claws", 0.18, 1.2 }, { 3.8, "claws", 0.18, 1.4 } },
		colors = { rgb(240, 100, 80), rgb(255, 250, 235), rgb(110, 190, 100) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1), ramp(t, 1, 1.2)
			local run = math.sin((t - 1) * 2.4) * live
			local clap = live * hop(b)
			return {
				root = move(16 * (1 - e) + run * 3, math.abs(math.sin(t * 16)) * 0.22, 0) * turn(0, 0, -run * 0.12 + math.sin(t * 16) * 0.04),
				head = turn(0, 0, math.sin(b * PI) * 0.12 * live),
				armL = turn(0, 0, -live * 0.5 + clap * 0.75),
				armR = turn(0, 0, live * 0.5 - clap * 0.75),
			}
		end,
	}

	-- Ленивец Тихоня: выходит сонный, засыпает стоя, падает вперёд и просыпается в последний миг.
	shows.tihonya = {
		beat = 1,
		sounds = { { 1.5, "purr", 0.18, 0.8 }, { 3.5, "whoosh", 0.12, 0.8 }, { 3.9, "bell", 0.16, 1.3 } },
		colors = { rgb(130, 155, 220), rgb(255, 212, 100), rgb(255, 175, 195) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local tip = ramp(t, 2, 3.7) * (1 - ramp(t, 3.8, 4))
			local wake = bump(t, 3.8, 4.6)
			local calm = 1 - wake
			return {
				root = move(-13 * (1 - e), math.abs(math.sin(t * 4)) * 0.2 * (1 - e) + wake * 1.6, 0) * turn(-tip * 0.75, -(1 - e) * PI / 2, math.sin(t * 1.4) * 0.09 * calm),
				head = turn(-tip * 0.35, 0, math.sin(t * 1.1) * 0.14 * calm),
				armL = turn(wake * 2.2, 0, -0.15 * hop(b)),
				armR = turn(tip * 0.4 + wake * 0.8 + ramp(t, 4.6, 5) * 0.5, 0, 0),
			}
		end,
	}

	-- Профессор Магма: ходит туда-сюда, мерит температуру, поднимает палец: «Эврика!»
	shows.magma = {
		beat = 0.5,
		sounds = { { 0.8, "pages", 0.14, 1.1 }, { 2.6, "beep", 0.08, 1.4 }, { 3.5, "chimes", 0.15, 1.1 } },
		colors = { rgb(255, 130, 60), rgb(250, 250, 255), rgb(150, 110, 200) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local walk = ramp(t, 0.9, 1.1) * (1 - ramp(t, 2.6, 2.9))
			local aha = ramp(t, 3.3, 3.5)
			return {
				root = move(14 * (1 - e) + math.sin((t - 0.9) * 3.6) * 2.4 * walk, math.abs(math.sin(t * 8)) * 0.22 * (walk + 1 - e) + bump(t, 3.3, 3.9) * 1.8 + hop(b) * 0.3 * aha, 0)
					* turn(0, (1 - e) * PI / 2 - math.cos((t - 0.9) * 3.6) * 1.1 * walk, 0),
				head = turn(walk * 0.18 - bump(t, 2.8, 3.3) * 0.2, 0, math.sin(b * PI) * 0.12 * aha),
				armL = turn(aha * 2.5, 0, -aha * 0.2),
				armR = turn(bump(t, 2.5, 3.4) * 0.9 + aha * 0.4 * hop(b), 0, 0),
			}
		end,
	}

	-- Капибара Нега: самая спокойная на свете. Плавно качается, мандарин не падает, уточка кивает.
	shows.kapi = {
		beat = 0.9,
		sounds = { { 0.4, "water", 0.12, 0.9 }, { 1.8, "bubbles", 0.14, 1 }, { 3.6, "chimes", 0.12, 0.8 } },
		colors = { rgb(255, 160, 70), rgb(110, 220, 215), rgb(255, 214, 90) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.5)
			local sway = math.sin(b * PI / 2) * e
			local wide = ramp(t, 3.4, 4) * (1 - ramp(t, 5.2, 5.6))
			return {
				root = move(-15 * (1 - e) + sway * 1.4, 0.05 + math.sin(t * 2.4) * 0.05, 0) * turn(0, -(1 - e) * PI / 2 + sway * 0.35, sway * 0.1),
				head = turn(-0.05, 0, -sway * 0.1), -- голова ровно: на ней мандарин
				armL = turn(wide * 0.4, 0, -wide * 1.1 - 0.1 * e),
				armR = turn(math.max(math.sin(b * PI * 2), 0) * 0.25 * e, 0, wide * 0.6),
			}
		end,
	}

	-- Динозаврик Диня: топает так, что всё трясётся, рычит, а получается писк. Качает яйцо.
	shows.dinya = {
		beat = 0.6,
		sounds = { { 0.3, "thud", 0.24, 0.6 }, { 0.8, "thud", 0.24, 0.65 }, { 1.3, "thud", 0.24, 0.6 }, { 2.4, "horn", 0.08, 1.9 }, { 4.2, "chimes", 0.14, 1.3 } },
		colors = { rgb(120, 205, 115), rgb(255, 155, 70), rgb(255, 245, 190) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.4)
			local roar = ramp(t, 1.9, 2.3) * (1 - ramp(t, 3, 3.2))
			local rock = ramp(t, 3.4, 3.8)
			return {
				root = move(15 * (1 - e), math.abs(math.sin(t * 6.3)) * 0.6 * (1 - e) + hop(b) * 0.4 * rock, -roar * 0.8)
					* turn(roar * 0.18, (1 - e) * PI / 2, math.sin(b * PI) * 0.12 * rock),
				head = turn(roar * 0.45, 0, math.sin(t * 30) * 0.05 * roar - math.sin(b * PI) * 0.12 * rock),
				armL = turn(roar * 1.3 + rock * 0.5, 0, -roar * 0.4),
				armR = turn(rock * (0.35 + math.sin(b * PI) * 0.2), 0, 0),
				shake = math.max(bump(t, 0.3, 0.6), bump(t, 0.8, 1.1), bump(t, 1.3, 1.6)) * 0.5,
			}
		end,
	}

	-- Идол Тумба: вырастает из-под земли, скачет столбом, и три лица танцуют вразнобой.
	shows.tumba = {
		beat = 0.55,
		sounds = { { 0.2, "dig", 0.2, 0.8 }, { 1.7, "thud", 0.24, 0.7 }, { 2.8, "thud", 0.24, 0.75 }, { 3.9, "thud", 0.24, 0.8 }, { 4.8, "bell", 0.16, 0.8 } },
		colors = { rgb(255, 212, 90), rgb(70, 185, 178), rgb(230, 85, 75) },
		dance = function(t, b)
			local e, live = ramp(t, 0, 1.4), ramp(t, 1.4, 1.6)
			local jump = hop(b) * live
			return {
				root = move(math.sin(b * PI / 2) * 1.1 * live, -8 * (1 - e) + jump * 1.1, 0) * turn(0, (1 - e) * PI * 2, math.sin(b * PI) * 0.09 * live),
				head = move(0, jump * 0.35, 0) * turn(0, math.sin(b * PI / 2) * 0.7 * live, 0),
				armL = turn(jump * 1.5, 0, -jump * 0.5),
				armR = turn(jump * 0.7, 0, jump * 0.4),
				shake = bump(t % (0.55 * 2), 0, 0.2) * 0.3 * live,
			}
		end,
	}

	return shows
end
