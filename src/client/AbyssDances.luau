-- Выступления персонажей карты «Abyss 8». Под водой всё плавно: подплывают, парят, качаются.
-- Инструменты (ramp, bump и остальные) приходят из Dances.luau. extra: жемчужина Наута.
local PI = math.pi

return function(kit)
	local move, turn, ramp, bump, hop, rgb = kit.move, kit.turn, kit.ramp, kit.bump, kit.hop, kit.rgb
	local shows = {}

	-- Бати, старый смотритель: ковыляет с тростью, стучит ею, вглядывается вдаль и довольно качает бородой.
	shows.baty = {
		beat = 0.8,
		sounds = { { 1.45, "cane", 0.2, 0.9 }, { 2.1, "cane", 0.2, 0.9 } },
		colors = { rgb(60, 170, 160), rgb(232, 165, 72), rgb(150, 230, 220) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local tap = bump(t, 1.2, 1.55) + bump(t, 1.85, 2.2)
			local look = ramp(t, 2.4, 2.8) * (1 - ramp(t, 4, 4.3))
			local glad = ramp(t, 4.3, 4.6)
			return {
				root = move(13 * (1 - e), math.abs(math.sin(t * 5)) * 0.25 * (1 - e) + glad * hop(b) * 0.4, -look * 0.8)
					* turn(-look * 0.12, (1 - e) * PI / 2 + look * math.sin((t - 2.4) * 2.4) * 0.6, (1 - e) * math.sin(t * 5) * 0.12 + glad * math.sin(b * PI) * 0.08),
				head = turn(look * -0.1 + glad * 0.15 * hop(b), look * math.sin((t - 2.4) * 2.4) * 0.35, glad * math.sin(b * PI) * 0.15),
				armL = turn(look * 1.1 + glad * 0.4 * hop(b), 0, -look * 0.2),
				armR = turn(tap * 0.6, 0, 0),
			}
		end,
	}

	-- Клёш-8 бегает боком, как краб, щёлкает клешнями и пляшет вприсядку.
	shows.klesh = {
		beat = 0.36,
		sounds = { { 1.2, "claws", 0.2, 1.2 }, { 3.3, "claws", 0.2, 1.35 } },
		colors = { rgb(230, 80, 70), rgb(255, 190, 110), rgb(120, 220, 230) },
		dance = function(t, b)
			local e = ramp(t, 0, 0.9)
			local dash = ramp(t, 0.9, 1.1) * (1 - ramp(t, 3, 3.3))
			local squat = ramp(t, 3.3, 3.6)
			local snap = math.sin(b * PI)
			local side = math.sin((t - 1) * 3)
			return {
				root = move(-15 * (1 - e) + dash * side * 3.6, math.abs(math.sin(t * 18)) * 0.2 * (1 - squat) + squat * hop(b) * 1.1, 0)
					* turn(0, squat * math.sin(b * PI / 2) * 0.5, math.sin(t * 18) * 0.05 * (1 - squat) + squat * snap * 0.12),
				head = turn(0, -dash * side * 0.35, snap * 0.14),
				armL = turn(0.35 * hop(b), 0, -(0.25 + 0.45 * hop(b + 0.5)) * (dash + squat)),
				armR = turn(0.35 * hop(b + 0.5), 0, (0.25 + 0.45 * hop(b)) * (dash + squat)),
			}
		end,
	}

	-- Люмен крадётся в темноте, фонарик искрит, и он подпрыгивает, а потом светит всем по очереди.
	shows.lumen = {
		beat = 0.55,
		sounds = { { 2.1, "spark", 0.1, 1 }, { 2.6, "spark", 0.1, 1.2 } },
		colors = { rgb(255, 240, 150), rgb(200, 190, 60), rgb(120, 230, 240) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.9)
			local start = bump(t, 2.05, 2.6) + bump(t, 2.55, 3)
			local shine = ramp(t, 3.1, 3.5)
			local sweep = math.sin((t - 3.1) * 2.2) * shine
			return {
				root = move(14 * (1 - e) + sweep * 1.2, math.abs(math.sin(t * 6)) * 0.3 * (1 - e) + start * 1.4 + shine * hop(b) * 0.35, 0)
					* turn(-(1 - e) * 0.2, (1 - e) * PI / 2.4 - sweep * 0.5, math.sin(t * 40) * 0.05 * start),
				head = turn(-(1 - e) * 0.15 + start * 0.3 - shine * 0.15, -sweep * 0.45, sweep * 0.1),
				armL = turn(start * 1.2 + shine * 0.5 * hop(b), 0, -start * 0.6),
				armR = turn(start * 1.2 + (1 - e) * 0.5, 0, start * 0.6 + shine * 0.3 * hop(b + 0.5)),
			}
		end,
	}

	-- Манта вплывает по дуге с письмом, делает мёртвую петлю и отдаёт честь, как почтальон.
	shows.manta = {
		beat = 0.6,
		sounds = { { 2, "envelope", 0.9, 1 } },
		colors = { rgb(70, 110, 230), rgb(180, 230, 230), rgb(232, 165, 72) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.3)
			local loop = ramp(t, 1.3, 2.8)
			local flying = 1 - ramp(t, 2.7, 3)
			local give = bump(t, 3, 4.2)
			local salute = ramp(t, 4.3, 4.6)
			local flap = math.sin(t * 7)
			return {
				root = move(-15 * (1 - e) + math.sin(loop * PI * 2) * 2.4, (1 - e) * 4 + math.sin(loop * PI) * 2 + 0.3 * flying + salute * hop(b) * 0.3, -give * 1.2)
					* turn(-give * 0.18, -(1 - e) * PI / 2, (1 - e) * 0.35)
					* move(0, 3, 0) * turn(0, 0, loop * PI * 2) * move(0, -3, 0),
				head = turn(-give * 0.2, 0, salute * math.sin(b * PI) * 0.12),
				armL = turn(give * 1.1, 0, -flying * (0.5 + flap * 0.45)),
				armR = turn(give * 1.1 + salute * 2, 0, flying * (0.5 + flap * 0.45) - salute * 0.35),
			}
		end,
	}

	-- Окто крутится юлой на щупальцах, машет ими сразу всеми и шлёпает присосками по полу.
	shows.okto = {
		beat = 0.5,
		sounds = { { 2.6, "suction", 0.25, 1 }, { 3.1, "suction", 0.25, 1.15 }, { 3.6, "suction", 0.25, 0.9 }, { 4.1, "suction", 0.25, 1.1 } },
		colors = { rgb(170, 90, 200), rgb(255, 170, 210), rgb(210, 200, 90) },
		dance = function(t, b)
			local e = ramp(t, 0, 1)
			local spin = ramp(t, 0.8, 2.5)
			local whirl = math.sin(spin * PI)
			local slap = ramp(t, 2.5, 2.7)
			local wave = math.sin(t * 6)
			return {
				root = move(13 * (1 - e) + slap * math.sin(b * PI / 2) * 1.2, (1 - e) * 1.5 + whirl * 1.6 + slap * hop(b) * 0.6, 0)
					* turn(0, (1 - e) * PI / 3 + spin * PI * 6, slap * math.sin(b * PI) * 0.1),
				head = turn(0, 0, wave * 0.05 + slap * math.sin(b * PI) * 0.12),
				armL = turn(0, 0, -whirl * 0.5 - slap * hop(b) * 0.45 + wave * 0.06),
				armR = turn(0, 0, whirl * 0.5 + slap * hop(b + 0.5) * 0.45 + wave * 0.06),
			}
		end,
	}

	-- Наут подбрасывает жемчужину, она облетает раковину, и он прячет её обратно.
	shows.naut = {
		beat = 0.65,
		sounds = { { 1.3, "pearl", 1, 1 }, { 3.4, "pearl", 1, 1.25 } },
		colors = { rgb(255, 245, 225), rgb(180, 120, 70), rgb(90, 190, 200) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.2)
			local out = ramp(t, 1.4, 1.9) * (1 - ramp(t, 3.3, 3.8))
			local a = ramp(t, 1.4, 3.8) * PI * 2
			local hug = ramp(t, 3.8, 4.1)
			local lift = turn(out * 1.1 + hug * 0.15 * hop(b), 0, 0)
			return {
				root = move(-14 * (1 - e) + hug * math.sin(b * PI) * 0.7, math.sin(t * 3) * 0.15 + 0.2 + hug * hop(b) * 0.5, 0)
					* turn(0, -(1 - e) * PI / 2 + hug * math.sin(b * PI / 2) * 0.4, (1 - e) * math.sin(t * 6) * 0.1),
				head = turn(out * 0.2, math.sin(a) * out * 0.3, hug * math.sin(b * PI) * 0.12),
				armL = lift,
				armR = lift,
				extra = move(out * math.sin(a) * 4.2, out * (3.4 + math.sin(a * 2) * 0.8) + hug * hop(b) * 0.1, out * (1 - math.cos(a)) * 1.6),
			}
		end,
	}

	-- Аква поливает риф из фонаря с пузырьками и кружится вместе с ними.
	shows.aqua = {
		beat = 0.6,
		sounds = { { 1.3, "bubbles", 0.3, 1 }, { 3.6, "bubbles", 0.3, 1.2 } },
		colors = { rgb(110, 230, 190), rgb(255, 130, 140), rgb(190, 250, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 1.1)
			local pour = ramp(t, 1.1, 1.4) * (1 - ramp(t, 3, 3.3))
			local side = math.sin((t - 1.1) * 3.2) * pour
			local spin = ramp(t, 3.3, 4.6)
			local float = math.sin(spin * PI)
			return {
				root = move(14 * (1 - e) + side * 2, math.sin(t * 2.6) * 0.15 + 0.2 + float * 2.4 + ramp(t, 4.6, 4.8) * hop(b) * 0.4, 0)
					* turn(-pour * 0.12, (1 - e) * PI / 2 - side * 0.35 + spin * PI * 4, side * 0.1),
				head = turn(-pour * 0.2, side * 0.2, math.sin(b * PI) * 0.08),
				armL = turn(float * 0.6, 0, -float * 0.9 - pour * 0.2),
				armR = turn(pour * (0.6 + math.sin(t * 9) * 0.15) + float * 0.6, 0, float * 0.9 + side * 0.3),
			}
		end,
	}

	-- Маяк опускается сверху толчками, как медуза, и медленно поворачивает свет по кругу.
	shows.mayak = {
		beat = 1,
		sounds = { { 1.9, "shipHorn", 0.1, 0.9 } },
		colors = { rgb(255, 245, 190), rgb(90, 110, 230), rgb(130, 220, 255) },
		dance = function(t, b)
			local e = ramp(t, 0, 2)
			local pulse = math.sin(t * 3.4)
			local beam = ramp(t, 2, 4.8)
			return {
				root = move((1 - e) * 5, (1 - e) * 10 + 0.8 + pulse * 0.45, 0) * turn(0, beam * PI * 2 + (1 - e) * 0.8, math.sin(t * 1.7) * 0.08),
				armL = turn(math.sin(t * 3.4 - 0.9) * 0.12, 0, -0.12 + math.sin(t * 3.4 - 0.6) * 0.2),
				armR = turn(math.sin(t * 3.4 - 0.9) * 0.12, 0, 0.12 - math.sin(t * 3.4 - 0.6) * 0.2),
			}
		end,
	}

	return shows
end
