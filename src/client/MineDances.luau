-- Выступления самоцветов «Шахты» (klarik9107). Каждый двигается по-своему.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Аметист, самый большой: важно выходит, медленно поворачивается гранями к свету и любуется собой.
	shows.mine_ametist = {
		beat = 0.8,
		sounds = { { 0.4, "thud", 0.2, 0.6 }, { 1, "thud", 0.2, 0.55 }, { 2, "chimes", 0.2, 0.8 }, { 4.4, "chimes", 0.2, 1.1 } },
		colors = { rgb(170, 110, 240), rgb(230, 200, 255), rgb(120, 170, 255) },
		dance = function(t, b)
			local e = math.clamp(t / 1.4, 0, 1)
			local stomp = hop(t * 1.7) * (if e < 1 then 1 else 0)
			local pose = ramp(t, 1.7, 2.4)
			local spin = ramp(t, 2.2, 4.4)
			local proud = bump(t, 4.4, 5.8)
			return {
				root = move(-13 * (1 - e), stomp * 0.25, 0) * turn(0, -(1 - ramp(t, 1.1, 1.5)) * PI / 2 + spin * PI * 2, math.sin(b * PI) * 0.03),
				head = turn(-proud * 0.18, math.sin(t * 1.3) * 0.25 * pose, 0),
				armL = turn(pose * (0.5 + 0.2 * math.sin(b * PI)), 0, 0),
				armR = turn(pose * 0.9 + proud * 1.3, 0, proud * 0.3),
				shake = if e < 1 then bump((t * 1.7) % 1, 0, 0.3) * 0.25 else 0,
			}
		end,
	}

	-- Изумруд Резец: точит воздух, как на станке, и крутится волчком.
	shows.mine_izumrud = {
		beat = 0.5,
		sounds = { { 1.3, "ratchet", 0.16, 1 }, { 2.1, "ratchet", 0.16, 1.2 }, { 3.2, "spark", 0.16, 1 }, { 4.2, "bell", 0.16, 1.1 } },
		colors = { rgb(70, 220, 150), rgb(210, 255, 220), rgb(255, 214, 110) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local work = ramp(t, 1.1, 1.4) * (1 - ramp(t, 3, 3.2))
			local top = ramp(t, 3.1, 4.3)
			local bow = bump(t, 4.5, 5.6)
			return {
				root = move(14 * (1 - e), hop(if t < 1 then t * 3 else b) * 0.3 + bump(t, 3.1, 4.3) * 1.2, 0) * turn(-bow * 0.35, (1 - e) * PI / 2 + top * PI * 8, 0),
				head = turn(work * 0.2 - bow * 0.2, work * math.sin(b * PI) * 0.15, 0),
				armL = turn(work * 1.2, 0, work * 0.2),
				armR = turn(work * (1.2 + 0.35 * math.sin(t * 16)) + bump(t, 3.1, 4.3) * 1, 0, work * math.sin(t * 16) * 0.15),
			}
		end,
	}

	-- Рубин Искорка: чихает. Долго собирается, чихает и отлетает назад в туче блёсток.
	shows.mine_rubin = {
		beat = 0.42,
		sounds = { { 0.2, "spark", 0.1, 1.3 }, { 1.6, "spring", 0.12, 0.7 }, { 3, "boom", 0.16, 1.6 }, { 3.2, "crackle", 0.1, 1 }, { 4.5, "chimes", 0.18, 1.2 } },
		colors = { rgb(255, 96, 120), rgb(255, 214, 220), rgb(255, 190, 90) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local tickle = ramp(t, 1.3, 2.9) * (1 - ramp(t, 2.95, 3.05))
			local sneeze = bump(t, 2.95, 3.5)
			local back = bump(t, 3, 4.2)
			local party = ramp(t, 4.2, 4.5)
			return {
				root = move(-14 * (1 - e), hop(if t < 1 then t * 4 else b) * 0.55 * (1 - tickle) * (1 - sneeze) + back * 0.8, back * 3)
					* turn(tickle * 0.18 - sneeze * 0.45, -(1 - e) * PI / 2 + party * math.sin(b * PI / 2) * 0.5, tickle * math.sin(t * 30) * 0.03),
				head = turn(tickle * 0.45 - sneeze * 0.7, 0, 0),
				armL = turn(0, 0, tickle * 0.3 - party * hop(b) * 0.35),
				armR = turn(0, 0, -tickle * 0.3 + party * hop(b + 0.5) * 0.35),
				shake = sneeze * 0.7,
			}
		end,
	}

	-- Пиритка, мелкая хитрюга: крадётся на цыпочках, трясёт сундучок и радостно скачет.
	shows.mine_pirit = {
		beat = 0.32,
		sounds = { { 1.6, "ratchet", 0.14, 1.4 }, { 2.4, "ratchet", 0.14, 1.6 }, { 3.3, "chimes", 0.2, 1.4 }, { 4, "spring", 0.14, 1.3 } },
		colors = { rgb(255, 200, 80), rgb(255, 240, 180), rgb(220, 140, 60) },
		groups = { Prop = "prop" },
		dance = function(t, b)
			local k = math.clamp(t / 1.4, 0, 1)
			local e = (math.floor(k * 5) + ramp(k * 5 % 1, 0.2, 0.8)) / 5 -- короткие шажки с остановками
			local shakeBox = ramp(t, 1.6, 1.8) * (1 - ramp(t, 3, 3.2))
			local joy = ramp(t, 3.2, 3.4)
			return {
				root = move(14 * (1 - e), joy * hop(b) * 1.5 + (1 - ramp(t, 1.3, 1.5)) * (0.27 + hop(k * 5) * 0.2), 0)
					* turn((1 - ramp(t, 1.3, 1.5)) * -0.2, (1 - ramp(t, 1.2, 1.5)) * PI / 2 + joy * ramp(t, 3.6, 4.4) * PI * 4, 0),
				head = turn(0, (1 - ramp(t, 1.2, 1.5)) * math.sin(t * 6) * 0.5, shakeBox * 0.25),
				armL = turn(joy * hop(b) * 1.8, 0, 0),
				prop = move(shakeBox * math.sin(t * 34) * 0.18, joy * hop(b) * 0.7, 0) * turn(0, 0, shakeBox * math.sin(t * 34) * 0.12),
			}
		end,
	}

	-- Опал Капля: дракончик зевает, засыпает на лету и просыпается от собственного храпа.
	shows.mine_opal = {
		beat = 0.6,
		sounds = { { 0.2, "wings", 0.14, 1.3 }, { 2, "purr", 0.2, 0.8 }, { 3.7, "spring", 0.14, 1.4 }, { 4, "wings", 0.16, 1.5 } },
		colors = { rgb(190, 240, 255), rgb(255, 200, 230), rgb(200, 255, 220) },
		groups = { Prop = "prop" },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local doze = ramp(t, 1.7, 2.6) * (1 - ramp(t, 3.6, 3.75))
			local wake = ramp(t, 3.65, 3.85)
			local loop = ramp(t, 4, 5.2)
			local air = (0.9 + math.sin(t * 2.6) * 0.25) * (1 - doze * 0.85) + bump(t, 3.65, 4.1) * 1.2
			local flap = math.sin(t * (if wake > 0 then 20 else 13)) * 0.7 * (1 - doze)
			return {
				root = move(15 * (1 - e) + math.sin(loop * PI * 2) * 2.2, air + (1 - math.cos(loop * PI * 2)) * 0.7, 0)
					* turn(-doze * 0.25, (1 - e) * PI / 2 - loop * PI * 2, doze * math.sin(t * 1.4) * 0.08),
				head = turn(-doze * 0.4 + bump(t, 1.2, 1.8) * 0.45, 0, doze * 0.2),
				wingL = turn(0, 0, flap - doze * 0.5),
				wingR = turn(0, 0, -flap + doze * 0.5),
				prop = move(0, doze * 0.12 * math.sin(t * 3), 0),
			}
		end,
	}

	-- Сапфир Спектр: раскладывает свет. Плавно водит руками и ловит радугу.
	shows.mine_sapfir = {
		beat = 0.7,
		sounds = { { 0.9, "pearl", 0.2, 0.9 }, { 2, "chimes", 0.14, 1 }, { 2.7, "chimes", 0.14, 1.2 }, { 3.4, "chimes", 0.16, 1.45 }, { 4.6, "pearl", 0.2, 1.2 } },
		colors = { rgb(96, 170, 255), rgb(190, 130, 255), rgb(255, 230, 130) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local wave = ramp(t, 1.3, 1.7) * (1 - ramp(t, 4.3, 4.6))
			local reach = bump(t, 4.3, 5.8)
			return {
				root = move(-14 * (1 - e) + math.sin(b * PI / 2) * 1.5 * wave, 0.1 + math.abs(math.sin(b * PI / 2)) * 0.2, 0)
					* turn(0, -(1 - e) * PI * 1.5 + math.sin(b * PI / 2) * 0.5 * wave, math.sin(b * PI / 2) * 0.07 * wave),
				head = turn(reach * 0.3, 0, -math.sin(b * PI / 2) * 0.16 * wave),
				armL = turn(wave * (1 + 0.7 * math.sin(b * PI)) + reach * 2, 0, 0),
				armR = turn(wave * (1 - 0.7 * math.sin(b * PI)) + reach * 2, 0, 0),
			}
		end,
	}

	-- Янтарь Жук: жужжит, пишет в воздухе восьмёрку и замирает, как на портрете.
	shows.mine_yantar = {
		beat = 0.36,
		sounds = { { 0, "bee", 0.2, 0.9 }, { 1.4, "bee", 0.18, 1.1 }, { 3.7, "page", 0.24, 1 }, { 4.4, "bell", 0.16, 1.3 } },
		colors = { rgb(255, 170, 70), rgb(255, 224, 150), rgb(200, 110, 50) },
		groups = { Prop = "prop" },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local fly = 1 - ramp(t, 3.3, 3.7)
			local a = ramp(t, 1, 3.4) * PI * 4
			local still = ramp(t, 3.7, 3.8) * (1 - ramp(t, 4.7, 4.8))
			local party = ramp(t, 4.8, 5)
			local buzz = math.sin(t * 60) * 0.5 * fly
			return {
				root = move(15 * (1 - e) + math.sin(a / 2) * 3.4, 1.3 * fly + math.sin(a) * 0.9 * fly + party * hop(b) * 0.9, 0)
					* turn(0, (1 - e) * PI / 2 - math.sin(a / 2) * 0.4, math.cos(a / 2) * 0.2 * fly * e + still * 0.12),
				head = turn(0, still * 0.25, party * math.sin(b * PI) * 0.15),
				wingL = turn(0, 0, -0.5 * fly + buzz),
				wingR = turn(0, 0, 0.5 * fly - buzz),
				armL = turn(party * hop(b) * 1.4, 0, 0),
				armR = turn(party * hop(b) * 1.4, 0, 0),
			}
		end,
	}

	-- Малахит Кольцо: катится по сцене колесом, меряет шагами круг и машет на прощание.
	shows.mine_malahit = {
		beat = 0.45,
		sounds = { { 0.1, "rake", 0.12, 1.2 }, { 1.3, "thud", 0.2, 0.9 }, { 2, "cane", 0.14, 1.2 }, { 2.9, "cane", 0.14, 1.3 }, { 4.3, "bell", 0.18, 0.9 } },
		colors = { rgb(70, 200, 170), rgb(180, 250, 220), rgb(255, 210, 120) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local walk = ramp(t, 1.6, 4)
			local live = bump(t, 1.5, 4.1)
			local a = walk * PI * 2
			local wave = ramp(t, 4.2, 4.5)
			return {
				root = move(-15 * (1 - e) + math.sin(a) * 2.6, hop(b) * 0.35 * math.min(live * 3, 1) + math.abs(math.sin((1 - e) * PI * 4)) * 1.2, (1 - math.cos(a)) * 1.3)
					* turn(0, -a, 0) * move(0, 3, 0) * turn(0, 0, (1 - e) * PI * 4) * move(0, -3, 0),
				head = turn(-0.15 * live, 0, wave * math.sin(b * PI) * 0.12),
				armL = turn(math.sin(t * 8) * 0.6 * live, 0, 0),
				armR = turn(-math.sin(t * 8) * 0.6 * live + wave * 2.4, 0, wave * math.sin(t * 8) * 0.35),
			}
		end,
	}

	return shows
end
