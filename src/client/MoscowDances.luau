-- Выступления персонажей карты «Москва». Инструменты (ramp, bump и остальные) приходят из Dances.luau.
-- extra: одна особая деталь персонажа (голубь, руль, спутник), крутится вокруг своей середины.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Баба Люся семенит с авоськой, голубь взлетает, делает круг над ней и садится обратно.
	shows.lusya = {
		beat = 0.6,
		sounds = { { 0.9, "wings", 0.35, 1 }, { 3.7, "coo", 0.6, 1 } },
		colors = { rgb(255, 160, 60), rgb(255, 215, 120), rgb(170, 200, 230) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local fly = ramp(t, 1.4, 2) * (1 - ramp(t, 3.5, 4.1))
			local a = ramp(t, 1.4, 4.1) * PI * 4
			local happy = ramp(t, 4.1, 4.4)
			local sway = math.sin(b * PI)
			return {
				root = move(14 * (1 - e) + happy * sway * 0.6, math.abs(math.sin(t * 11)) * 0.25 * (1 - e) + happy * hop(b) * 0.35, 0)
					* turn(0, (1 - e) * PI / 2 + fly * math.sin(a / 2) * 0.35, (1 - e) * math.sin(t * 11) * 0.08 + happy * sway * 0.1),
				-- Провожает голубя взглядом.
				head = turn(fly * 0.35, fly * math.sin(a) * 0.5, happy * sway * 0.12),
				armL = turn(fly * 1.1 + happy * 0.5 * hop(b), 0, -fly * 0.4),
				armR = turn(math.sin(t * 5) * 0.12, 0, 0.1 + happy * 0.15 * sway),
				extra = move(fly * (1.9 + math.cos(a) * 3), fly * (2.4 + math.sin(t * 9) * 0.3) + happy * hop(b) * 0.15, fly * math.sin(a) * 2.6)
					* turn(0, -a, math.sin(t * 22) * 0.35 * fly),
			}
		end,
	}

	-- Дворник Метёлкин метёт площадь широкими взмахами, потом кружится с метлой.
	shows.metelkin = {
		beat = 0.55,
		sounds = { { 0.9, "rake", 0.25, 1 }, { 3.5, "brush", 0.18, 0.9 }, { 4.6, "brush", 0.18, 1.05 } },
		colors = { rgb(236, 170, 60), rgb(220, 105, 50), rgb(120, 170, 110) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local sweep = 1 - ramp(t, 3.1, 3.4)
			local s = math.sin(t * 5.5)
			local spin = ramp(t, 3.4, 4.5)
			local proud = ramp(t, 4.5, 4.8)
			return {
				root = move(-14 * (1 - e) + sweep * e * math.sin((t - 1.1) * 2.9) * 2, proud * hop(b) * 0.5, 0)
					* turn(-0.14 * sweep, -(1 - e) * PI / 3 + s * 0.3 * sweep + spin * PI * 4, math.sin(spin * PI) * 0.15),
				head = turn(-0.25 * sweep + proud * 0.15, -s * 0.2 * sweep, proud * math.sin(b * PI) * 0.15),
				armL = turn(sweep * (0.4 + s * 0.3) + proud * 0.3, 0, -math.sin(spin * PI) * 1.1),
				armR = turn(-sweep * 0.15 + proud * 0.35 * hop(b), s * 0.45 * sweep, s * 0.2 * sweep + math.sin(spin * PI) * 0.5),
			}
		end,
	}

	-- Студентка Аня опаздывает: вбегает, книги вылетают из рук, ловит их и прыгает от счастья.
	shows.anya = {
		beat = 0.42,
		sounds = { { 1.3, "bookPages", 0.4, 1.1 }, { 2.55, "bookCatch", 0.18, 1 }, { 4.2, "bookPages", 0.35, 1.25 } },
		colors = { rgb(255, 130, 150), rgb(120, 180, 255), rgb(255, 220, 120) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local slip = ramp(t, 0.9, 1.2) * (1 - ramp(t, 2.4, 2.6))
			local toss = bump(t, 1.2, 2.55)
			local catch = bump(t, 2.5, 3)
			local joy = ramp(t, 3, 3.3)
			local reach = turn(slip * (0.6 + math.sin(t * 16) * 0.25) - catch * 0.2 + joy * hop(b) * 0.9, 0, 0)
			return {
				root = move(15 * (1 - e) + slip * math.sin(t * 9) * 0.9 + joy * math.sin(b * PI / 2) * 1.6, math.abs(math.sin(t * 15)) * 0.5 * (1 - e) - catch * 0.1 + joy * hop(b) * 1.3, -slip * 0.5)
					* turn(-(1 - e) * 0.2 - catch * 0.18, (1 - e) * PI / 2 + joy * math.sin(b * PI / 2) * 0.4, slip * math.sin(t * 9) * 0.15),
				head = turn(toss * 0.55 - catch * 0.3, 0, joy * math.sin(b * PI) * 0.2),
				armL = reach,
				armR = reach,
				prop = if joy > 0 then reach else move(math.sin(toss * PI) * 0.4, toss * 4.6, -toss * 0.4) * turn(toss * 1.2, 0, toss * 0.6),
			}
		end,
	}

	-- Эдуард из Сити входит широким шагом, смотрит на часы, делает глоток и уезжает лунной походкой.
	shows.eduard = {
		beat = 0.5,
		sounds = { { 1.95, "cup", 0.35, 1 }, { 3, "cup", 0.35, 0.85 } },
		colors = { rgb(120, 170, 220), rgb(225, 230, 240), rgb(240, 190, 90) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local watch = bump(t, 1, 1.9)
			local sip = ramp(t, 1.9, 2.3) * (1 - ramp(t, 2.8, 3.1))
			local glide = ramp(t, 3.2, 3.5)
			local slide = math.sin(math.max(t - 3.2, 0) * 2.2) * 3
			return {
				root = move(-15 * (1 - e) + slide, math.abs(math.sin(t * 8)) * 0.18 * (1 - e) + glide * hop(b) * 0.08, 0)
					* turn(sip * 0.14, -(1 - e) * PI / 2 + glide * math.cos(math.max(t - 3.2, 0) * 2.2) * 1.1, 0),
				head = turn(sip * 0.4 - watch * 0.35, watch * 0.4, glide * hop(b) * 0.1),
				armL = turn(watch * 1.5 + glide * math.sin(b * PI) * 0.35, 0, watch * 0.35),
				armR = turn(sip * 0.6 + glide * 0.1, -sip * 0.35, sip * -0.15),
			}
		end,
	}

	-- Балерина Плие выплывает на носочках, крутит фуэте, прыгает и делает поклон.
	shows.plie = {
		beat = 0.7,
		sounds = { { 0.6, "musicBox", 0.18, 1 }, { 3.2, "musicBox", 0.18, 1.12 } },
		colors = { rgb(255, 180, 215), rgb(255, 235, 245), rgb(200, 180, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local spin = ramp(t, 1.3, 3)
			local spinning = math.sin(spin * PI)
			local leap = bump(t, 3.1, 4)
			local side = ramp(t, 3.1, 4)
			local bow = bump(t, 4.2, 5.6)
			return {
				root = move(13 * (1 - e) + spinning * 0.4 - math.sin(side * PI) * 2.5, 0.25 * (1 - bow) + leap * 2.6, -bow * 0.6)
					* turn(-bow * 0.4, (1 - e) * PI / 2 + spin * PI * 8 + side * PI * 2, leap * 0.25 + math.sin(t * 5) * 0.05 * (1 - e)),
				head = turn(spinning * 0.15 - bow * 0.35, 0, leap * 0.2),
				armL = turn(spinning * 0.8, 0, -leap * 0.9 - bow * 0.8),
				armR = turn(-bow * 0.3, 0, leap * 0.35 - bow * 0.5),
			}
		end,
	}

	-- Таксист Гена въезжает с воображаемым такси: рулит, входит в занос, сигналит и кивает в такт.
	shows.gena = {
		beat = 0.45,
		sounds = { { 0.3, "motor", 0.1, 1.1 }, { 2.75, "horn", 0.07, 1 }, { 3.15, "horn", 0.07, 1 } },
		colors = { rgb(255, 210, 60), rgb(60, 60, 70), rgb(255, 255, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local drive = 1 - ramp(t, 2.5, 2.7)
			local steer = math.sin(t * 3.6) * drive
			local drift = ramp(t, 1.2, 2.5)
			local honk = bump(t, 2.7, 2.95) + bump(t, 3.1, 3.35)
			local groove = ramp(t, 3.5, 3.8)
			local sway = math.sin(b * PI)
			local hold = turn(steer * 0.08 + groove * 0.3 * hop(b), 0, 0)
			return {
				root = move(-15 * (1 - e) + math.sin(drift * PI * 2) * 2.2 + groove * sway * 0.9, math.abs(math.sin(t * 20)) * 0.07 * drive + groove * hop(b) * 0.5, -honk * 0.4)
					* turn(-honk * 0.12, -(1 - e) * PI / 2 + drift * PI * 2, steer * 0.16 + groove * sway * 0.12),
				head = turn(-honk * 0.2 + groove * 0.25 * hop(b), -steer * 0.3, groove * sway * 0.1),
				armL = hold * turn(steer * 0.3, 0, 0),
				armR = hold * turn(-steer * 0.3, 0, 0),
				prop = hold,
				extra = turn(0, 0, steer * 1.6 + groove * sway * 0.7),
				shake = honk * 0.12,
			}
		end,
	}

	-- Тоня из метро марширует, поднимает жезл, машет фонарём проходящему поезду и отдаёт честь.
	shows.tonya = {
		beat = 0.5,
		sounds = { { 1, "subwayDoor", 0.4, 1 }, { 2.4, "subway", 0.22, 1 } },
		colors = { rgb(230, 70, 70), rgb(255, 240, 220), rgb(90, 140, 220) },
		groups = { Bulbs_Neon = "armL" }, -- лампа её фонаря
		dance = function(t, b)
			local e = math.clamp(t / 1.1, 0, 1)
			local march = 1 - ramp(t, 1, 1.2)
			local signal = ramp(t, 1.2, 1.4) * (1 - ramp(t, 2.3, 2.5))
			local train = ramp(t, 2.4, 2.7) * (1 - ramp(t, 4.2, 4.5))
			local salute = ramp(t, 4.5, 4.7)
			local pass = ramp(t, 2.5, 4.2) -- поезд едет слева направо
			return {
				root = move(15 * (1 - e), math.abs(math.sin(t * 9)) * 0.4 * march + bump(t, 4.45, 4.75) * 0.6, 0)
					* turn(0, (1 - e) * PI / 2 * march, signal * math.sin(b * PI) * 0.05),
				head = turn(salute * 0.12, train * (0.9 - pass * 1.8), 0),
				armL = turn(math.sin(t * 9) * 0.6 * march + train * 1.3, 0, -train * (0.35 + math.sin(t * 7) * 0.45)),
				armR = turn(signal * 0.45 * hop(b) - train * 0.9 + salute * 0.25, 0, salute * -0.2),
				shake = train * 0.08,
			}
		end,
	}

	-- Космонавт Спутник мягко опускается сверху, спутник летает вокруг него, в конце прыжки как на Луне.
	shows.sputnik = {
		beat = 1.1,
		sounds = { { 1.6, "sputnik", 0.07, 0.8 }, { 4, "sputnik", 0.07, 1 } },
		colors = { rgb(120, 200, 255), rgb(255, 255, 255), rgb(255, 140, 80) },
		dance = function(t, b)
			local land = ramp(t, 0, 1.5)
			local squash = bump(t, 1.4, 1.9)
			local orbit = ramp(t, 1.8, 2.3) * (1 - ramp(t, 4, 4.5))
			local a = ramp(t, 1.8, 4.5) * PI * 4
			local moon = ramp(t, 2.2, 2.6)
			return {
				root = move(moon * math.sin(b * PI / 2) * 1.6, (1 - land) * 13 - squash * 0.15 + moon * hop(b) * 1.7, 0)
					* turn(-squash * 0.15, (1 - land) * PI * 1.5 + orbit * math.sin(a) * 0.25, math.sin(t * 2.4) * 0.12 * (1 - squash)),
				head = turn(orbit * 0.2, -orbit * math.sin(a) * 0.45, 0),
				armL = turn(0, 0, -(1 - land) * 0.6 - moon * hop(b) * 0.4),
				armR = turn((1 - land) * 0.5 + moon * hop(b) * 0.5, 0, (1 - land) * 0.4 + orbit * 0.3),
				extra = move(orbit * (-2.4 + math.cos(a) * 3.6), orbit * (0.6 + math.sin(a * 0.5) * 0.8), orbit * math.sin(a) * 3.4) * turn(0, t * 3, 0),
			}
		end,
	}

	return shows
end
