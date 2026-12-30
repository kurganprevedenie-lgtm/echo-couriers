-- Концовки эпических питомцев: у каждого за спиной вырастает своё. Главные концовки легендарных в PetRoom.luau, здесь по две добавки к ним (MORE).
-- Каждая строит детали и возвращает функцию кадра. t: секунды с начала концовки.
local rgb = Color3.fromRGB
local at, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local pi, sin, cos = math.pi, math.sin, math.cos
local UP, FACE = turn(0, 0, pi / 2), turn(0, pi / 2, 0)

local function rise(t: number, from: number, long: number): number -- от 0 до 1 с перелётом
	local k = math.clamp((t - from) / long, 0, 1) - 1
	return 1 + 2.4 * k ^ 3 + 1.4 * k ^ 2
end

-- part(parent, форма, размер, место, цвет, неон, прозрачность), BASE: пол под питомцем
return function(part, BASE: CFrame): ({ [string]: (Instance) -> (number) -> () }, { [string]: (Instance) -> (number) -> () })
	local F = {}
	local AWAY = BASE * at(0, -80, 0)

	-- Кот Неоник: ночной город вырастает по столбику, окна мигают.
	function F.neonik(parent)
		local bars = {}
		for i = 1, 11 do
			local c = ({ rgb(255, 80, 200), rgb(80, 240, 255), rgb(190, 255, 90) })[i % 3 + 1]
			bars[i] = { part(parent, "box", V(1.4, 1, 1), AWAY, rgb(34, 30, 78)), part(parent, "box", V(1.5, 0.25, 1.1), AWAY, c, true), 3 + (i * 37 % 5) + (6 - math.abs(i - 6)) * 0.5 }
		end
		return function(t)
			for i, b in bars do
				local h = math.max(b[3] * rise(t, i * 0.06, 0.5) + sin(t * 5 + i) * 0.25, 0.1)
				b[1].Size = V(1.4, h, 1)
				b[1].CFrame = BASE * at((i - 6) * 1.6, h / 2, 6)
				b[2].CFrame = BASE * at((i - 6) * 1.6, h + 0.12, 6)
			end
		end
	end
	-- Ёж Метеорчик: метеоры падают с хвостами.
	function F.meteor(parent)
		local rocks, tails = {}, {}
		for i = 1, 7 do
			rocks[i] = part(parent, "ball", V(1, 1, 1) * (0.8 + i % 3 * 0.35), AWAY, rgb(110, 84, 92))
			tails[i] = part(parent, "box", V(0.5, 3.6, 0.3), AWAY, if i % 2 == 0 then rgb(255, 150, 50) else rgb(255, 210, 90), true, 0.2)
		end
		return function(t)
			for i, p in rocks do
				local k = (t * 0.75 + i * 0.37) % 1
				local place = BASE * at((i * 0.618 % 1 - 0.5) * 15 + 3 - k * 4, 12 * (1 - k), 5 + i % 3) * turn(0, 0, -0.32)
				p.CFrame, tails[i].CFrame = place, place * at(0, 2.2, 0)
			end
		end
	end
	-- Мишка Ушанка: огромная снежинка кружится за спиной.
	function F.mishka(parent)
		local arms = {}
		for i = 1, 6 do
			arms[i] = { part(parent, "box", V(0.4, 5, 0.3), AWAY, rgb(220, 244, 255), true), part(parent, "box", V(0.3, 1.8, 0.3), AWAY, rgb(170, 220, 255), true), part(parent, "box", V(0.3, 1.8, 0.3), AWAY, rgb(170, 220, 255), true) }
		end
		return function(t)
			local grow = rise(t, 0, 0.8)
			for i, a in arms do
				local place = BASE * at(0, 3.6, 5) * turn(0, 0, i * pi / 3 + t * 0.4)
				a[1].CFrame = place * at(0, 2.5 * grow, 0)
				a[2].CFrame = place * at(0.55, 3.9 * grow, 0) * turn(0, 0, -0.8)
				a[3].CFrame = place * at(-0.55, 3.9 * grow, 0) * turn(0, 0, 0.8)
			end
		end
	end
	-- Кот Машинист: по рельсам за спиной катится состав.
	function F.mashinist(parent)
		local rail = part(parent, "box", V(26, 0.25, 0.4), BASE * at(0, 0.4, 6), rgb(170, 178, 196))
		local cars = {}
		for i = 1, 4 do
			local c = ({ rgb(220, 70, 64), rgb(64, 130, 210), rgb(250, 190, 80), rgb(90, 180, 120) })[i]
			cars[i] = { part(parent, "box", V(3.4, 2.4, 1.6), AWAY, c), part(parent, "box", V(2.4, 0.9, 0.1), AWAY, rgb(255, 236, 170), true), part(parent, "tube", V(0.3, 1.1, 1.1), AWAY, rgb(40, 44, 60)), part(parent, "tube", V(0.3, 1.1, 1.1), AWAY, rgb(40, 44, 60)) }
		end
		return function(t)
			rail.CFrame = BASE * at(0, 0.4, 6)
			for i, c in cars do
				local x = (t * 5 + i * -4) % 30 - 15
				local shown = math.abs(x) < 12
				local place = if shown then BASE * at(-x, 2.2 + sin(t * 18 + i) * 0.05, 6) else AWAY
				c[1].CFrame, c[2].CFrame = place, place * at(0, 0.35, -0.85)
				for j = 3, 4 do c[j].CFrame = place * at((j - 3.5) * 2.2, -1.25, -0.8) * FACE end
			end
		end
	end
	-- Кактусёнок: поднимается солнце, вокруг вырастают кактусы с цветами.
	function F.kaktus(parent)
		local sun = part(parent, "tube", V(0.2, 6, 6), AWAY, rgb(255, 190, 70), true, 0.1)
		local bodies = {}
		for i = 1, 6 do
			bodies[i] = { part(parent, "tube", V(1, 1.2, 1.2), AWAY, rgb(80, 170, 100)), part(parent, "ball", V(0.9, 0.9, 0.9), AWAY, rgb(255, 110, 160)) }
		end
		return function(t)
			sun.CFrame = BASE * at(0, -3 + 7.4 * rise(t, 0.2, 1.2), 7) * FACE
			for i, b in bodies do
				local h = math.max((2.4 + i % 3) * rise(t, 0.2 + i * 0.14, 0.6), 0.1)
				local x = (if i % 2 == 0 then 1 else -1) * (3.4 + i * 0.75)
				b[1].Size = V(h, 1.2, 1.2)
				b[1].CFrame = BASE * at(x, h / 2, 5) * turn(0, 0, sin(t * 3 + i) * 0.05) * UP
				b[2].CFrame = BASE * at(x, h + 0.2, 5)
			end
		end
	end
	-- Лисичка Роза: за спиной распускается роза в три круга лепестков.
	function F.roza(parent)
		local petals = {}
		for i = 1, 18 do
			petals[i] = part(parent, "ball", V(2, 2, 2), AWAY, ({ rgb(255, 90, 140), rgb(255, 140, 175), rgb(255, 190, 205) })[(i - 1) // 6 + 1])
		end
		return function(t)
			for i, p in petals do
				local tier = (i - 1) // 6
				local open = rise(t, tier * 0.35, 0.8)
				local a, r = i * pi / 3 + tier * 0.5 + t * 0.2 * (if tier == 1 then -1 else 1), (1.4 + tier * 1.5) * open
				local d = (1.7 + tier * 0.4) * math.clamp(open, 0.1, 1.2)
				p.Size = V(d, d, d)
				p.CFrame = BASE * at(cos(a) * r, 3.4 + sin(a) * r, 5 + tier * 0.8)
			end
		end
	end
	-- Осьминожка Чернилка: щупальца поднимаются из пола и качаются.
	function F.chernilka(parent)
		local arms = {}
		for i = 1, 6 do
			arms[i] = {}
			for j = 1, 6 do arms[i][j] = part(parent, "ball", V(1, 1, 1) * (1.7 - j * 0.2), AWAY, if j % 2 == 0 then rgb(150, 100, 220) else rgb(110, 66, 180)) end
		end
		return function(t)
			for i, arm in arms do
				local grow, x = rise(t, i * 0.1, 0.8), (i - 3.5) * 2.7
				for j, p in arm do
					p.CFrame = BASE * at(x + sin(t * 2.2 + i + j * 0.5) * j * 0.22, (j * 1.05 - 0.6) * grow - 1 * (1 - grow), 5.5 + i % 2)
				end
			end
		end
	end
	-- Удильщик Огонёк: сверху спускаются фонарики и зажигаются по одному.
	function F.ogonyok(parent)
		local bulbs = {}
		for i = 1, 9 do bulbs[i] = { part(parent, "box", V(0.08, 8, 0.08), AWAY, rgb(60, 80, 120)), part(parent, "ball", V(1.1, 1.1, 1.1), AWAY, rgb(60, 80, 120)) } end
		return function(t)
			for i, b in bulbs do
				local y = 5.4 + sin(i * 2.1) * 1.5 + 7 * (1 - rise(t, i * 0.05, 0.7))
				local place = BASE * at((i - 5) * 1.8, y + 8, 5) * turn(0, 0, sin(t * 1.6 + i) * 0.05)
				b[1].CFrame, b[2].CFrame = place * at(0, -4, 0), place * at(0, -8, 0)
				local lit = t > 0.8 + i * 0.16
				b[2].Color = if lit then ({ rgb(120, 255, 230), rgb(255, 240, 150), rgb(255, 160, 220) })[i % 3 + 1] else rgb(60, 80, 120)
				b[2].Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
	end
	-- Жеребёнок Ветерок: крутится мельница.
	function F.veterok(parent)
		local tower = part(parent, "tube", V(5, 2.4, 2.4), AWAY, rgb(236, 220, 190))
		local hub = part(parent, "ball", V(1.2, 1.2, 1.2), AWAY, rgb(200, 84, 64))
		local blades = {}
		for i = 1, 4 do blades[i] = { part(parent, "box", V(0.3, 4.6, 0.2), AWAY, rgb(150, 100, 64)), part(parent, "box", V(1.3, 3.6, 0.1), AWAY, rgb(255, 250, 238)) } end
		return function(t)
			local grow = rise(t, 0, 0.8)
			local h = 5 * math.max(grow, 0.05)
			tower.Size = V(h, 2.4, 2.4)
			tower.CFrame = BASE * at(0, h / 2, 7) * UP
			hub.CFrame = BASE * at(0, h, 5.6)
			for i, b in blades do
				local place = BASE * at(0, h, 5.5) * turn(0, 0, i * pi / 2 + t * 1.8)
				b[1].CFrame, b[2].CFrame = place * at(0, 2.3 * grow, 0), place * at(0.75, 2.7 * grow, 0.05)
			end
		end
	end
	-- Сова Амбарная: восходит луна, вокруг загораются звёзды.
	function F.uhu(parent)
		local moon = part(parent, "tube", V(0.2, 6.4, 6.4), AWAY, rgb(255, 244, 200), true, 0.12)
		local stars = {}
		for i = 1, 10 do stars[i] = { part(parent, "box", V(1, 0.28, 0.2), AWAY, rgb(255, 236, 140), true), part(parent, "box", V(0.28, 1, 0.2), AWAY, rgb(255, 236, 140), true) } end
		return function(t)
			moon.CFrame = BASE * at(0, -4 + 8.2 * rise(t, 0, 1.2), 7) * FACE
			for i, s in stars do
				local a = pi * (i - 1) / 9
				local on = rise(t, 0.6 + i * 0.12, 0.4)
				local place = if on > 0.05 then BASE * at(cos(a) * 6.4, 2.6 + sin(a) * 5, 6.4) * turn(0, 0, sin(t * 2 + i) * 0.4) else AWAY
				s[1].CFrame, s[2].CFrame = place, place
			end
		end
	end
	-- Пончик Глазурь: огромный пончик крутится за спиной, посыпка блестит.
	function F.glazur(parent)
		local dough, bits = {}, {}
		for i = 1, 16 do
			dough[i] = { part(parent, "ball", V(2.5, 2.5, 2.5), AWAY, rgb(226, 162, 96)), part(parent, "ball", V(2.2, 2.2, 2.2), AWAY, rgb(255, 130, 185)) }
			bits[i] = part(parent, "box", V(0.24, 0.9, 0.24), AWAY, ({ rgb(110, 225, 255), rgb(255, 236, 110), rgb(160, 255, 160) })[i % 3 + 1], true)
		end
		return function(t)
			local r = 4 * rise(t, 0, 0.9)
			for i, d in dough do
				local a = i * pi / 8 + t * 0.35
				d[1].CFrame, d[2].CFrame = BASE * at(cos(a) * r, 3.6 + sin(a) * r, 7), BASE * at(cos(a) * r, 3.6 + sin(a) * r, 6.6)
				bits[i].CFrame = BASE * at(cos(a + 0.2) * r, 3.6 + sin(a + 0.2) * r + 0.3 * sin(i), 5.4) * turn(0, 0, i * 1.7)
			end
		end
	end
	-- Перчинка Жгучка: огненный круг на полу, языки то выше, то ниже.
	function F.zhguchka(parent)
		local fire = {}
		for i = 1, 14 do fire[i] = { part(parent, "box", V(0.8, 1, 0.8), AWAY, rgb(255, 110, 40), true, 0.15), part(parent, "box", V(0.45, 1, 0.45), AWAY, rgb(255, 226, 110), true, 0.05) } end
		return function(t)
			for i, f in fire do
				local a = i * pi / 7
				local h = math.max((1.6 + sin(t * 7 + i * 2.1) * 0.7) * rise(t, i * 0.05, 0.4), 0.1)
				local place = BASE * at(cos(a) * 4.4, 0, sin(a) * 3.4 + 1.4) * turn(0, t + i, 0)
				f[1].Size, f[2].Size = V(0.8, h, 0.8), V(0.45, h * 1.35, 0.45)
				f[1].CFrame, f[2].CFrame = place * at(0, h / 2, 0), place * at(0, h * 0.68, 0)
			end
		end
	end
	-- Шкатулка Динь: клавиши играют волной, над ними пружинят ноты.
	function F.din(parent)
		local keys, notes = {}, {}
		for i = 1, 12 do keys[i] = part(parent, "box", V(1, 3.4, 0.6), AWAY, if i % 3 == 0 then rgb(48, 40, 66) else rgb(255, 248, 232)) end
		for i = 1, 5 do
			local c = ({ rgb(255, 214, 110), rgb(255, 150, 190), rgb(150, 220, 255) })[i % 3 + 1]
			notes[i] = { part(parent, "ball", V(0.9, 0.9, 0.9), AWAY, c, true), part(parent, "box", V(0.18, 1.8, 0.18), AWAY, c, true) }
		end
		return function(t)
			for i, p in keys do
				local press = math.max(sin(t * 5 - i * 0.7), 0) * 0.7
				p.CFrame = BASE * at((i - 6.5) * 1.12, 1.6 * rise(t, i * 0.05, 0.5) - 1.8 * (1 - rise(t, i * 0.05, 0.5)) + press, 6)
			end
			for i, n in notes do
				local place = if t > 0.7 then BASE * at((i - 3) * 2.7, 5.2 + math.abs(sin(t * 2.5 - i * 0.7)) * 1.6, 5.8) else AWAY
				n[1].CFrame, n[2].CFrame = place, place * at(0.36, 0.95, 0)
			end
		end
	end
	-- Лошадка Качалка: над ней раскрывается полосатый шатёр карусели, по кругу едут цветные лошадки-шары.
	function F.igogosha(parent)
		local roof, poles, seats = {}, {}, {}
		for i = 1, 12 do roof[i] = part(parent, "box", V(3.2, 0.3, 5.6), AWAY, if i % 2 == 0 then rgb(236, 92, 84) else rgb(255, 246, 226)) end
		for i = 1, 6 do
			poles[i] = part(parent, "tube", V(4.8, 0.22, 0.22), AWAY, rgb(244, 196, 100))
			seats[i] = part(parent, "ball", V(1.3, 1.3, 1.3), AWAY, ({ rgb(120, 200, 235), rgb(255, 170, 200), rgb(150, 220, 150) })[i % 3 + 1])
		end
		local ball = part(parent, "ball", V(1.2, 1.2, 1.2), AWAY, rgb(255, 214, 110), true)
		return function(t)
			local grow, home = rise(t, 0, 0.8), BASE * at(0, 0, 4)
			ball.CFrame = home * at(0, 6.9 * grow, 0)
			for i, p in roof do
				p.CFrame = home * at(0, 6.5 * grow, 0) * turn(0, i * pi / 6 + t * 0.6, 0) * turn(0.42, 0, 0) * at(0, 0, -2.8 * math.max(grow, 0.1))
			end
			for i, p in poles do
				local a = i * pi / 3 - t * 0.6
				local spot = home * at(cos(a) * 4.7, 0, sin(a) * 4.7)
				p.CFrame = spot * at(0, 4.8 * grow - 2.4, 0) * UP
				seats[i].CFrame = spot * at(0, (2.2 + sin(t * 3 + i * 2) * 0.8) * grow, 0)
			end
		end
	end
	-- Нарвал Дзынь: из-под воды один за другим выныривают поющие кристаллы, между ними бьют фонтанчики.
	function F.narval(parent)
		local gems, jets = {}, {}
		for i = 1, 9 do gems[i] = part(parent, "box", V(1.2, 4.6 - math.abs(i - 5) * 0.5, 1.2), AWAY, ({ rgb(150, 235, 255), rgb(190, 170, 255), rgb(150, 255, 220) })[i % 3 + 1], false, 0.1) end
		for i = 1, 12 do jets[i] = part(parent, "ball", V(0.6, 0.6, 0.6), AWAY, rgb(190, 235, 255)) end
		return function(t)
			for i, p in gems do
				local grow = rise(t, i * 0.09, 0.6)
				local sing = math.max(sin(t * 4 - i * 0.8), 0) * 0.9
				p.CFrame = if grow > 0.02 then BASE * at((i - 5) * 2, 4.6 * grow - 3 + sing + math.abs(i - 5) * 0.3, 6) * turn(0, pi / 4 + t * 0.4, (i - 5) * -0.09) else AWAY
			end
			for i, p in jets do
				local k = (t * 0.7 + i * 0.618) % 1
				local side = if i % 2 == 0 then 1 else -1
				p.CFrame = if t > 0.6 then BASE * at(side * (6.5 + k * 2.4), 20 * k * (1 - k) - 0.6, 4) else AWAY
			end
		end
	end
	-- Мамонтёнок Мороз: сзади встают снежные горы, по ним катятся снежки и растут.
	function F.mamont(parent)
		local hills, balls = {}, {}
		for i = 1, 3 do
			hills[i] = {}
			for j = 1, 4 do hills[i][j] = part(parent, "tube", V(1.8, 1, 1), AWAY, if j > 2 then rgb(248, 252, 255) else rgb(150 + j * 12, 180 + j * 12, 226)) end
		end
		for i = 1, 5 do balls[i] = part(parent, "ball", V(1, 1, 1), AWAY, if i % 2 == 0 then rgb(214, 232, 250) else rgb(255, 255, 255)) end
		return function(t)
			for i, hill in hills do
				local up, tall = rise(t, i * 0.14, 0.8), if i == 2 then 1.25 else 0.95
				for j, p in hill do
					local d = (8 - j * 1.75) * tall
					p.Size = V(1.8 * tall, d, d)
					p.CFrame = BASE * at((i - 2) * 6.6, (j - 0.5) * 1.8 * tall - 9 * (1 - up) - 1, 9) * UP
				end
			end
			for i, p in balls do
				local k = (t * 0.45 + i * 0.2) % 1
				local side = if i % 2 == 0 then 1 else -1
				local d = 0.6 + k * 1.5
				p.Size = V(d, d, d)
				p.CFrame = if t > 1 then BASE * at(side * (1 + k * 8.5), 8.5 * (1 - k) + math.abs(sin(k * pi * 4)) * 0.9 - 0.6 + d / 2, 6.6 - k * 3) * turn(0, 0, -side * k * 9) else AWAY
			end
		end
	end
	-- Кот Магмур: из пола вырастают огненные когти-столбы, между ними по кругу бегут кошачьи следы.
	function F.magmur(parent)
		local claws, paws = {}, {}
		for i = 1, 8 do
			claws[i] = {}
			for j = 1, 4 do claws[i][j] = part(parent, "ball", V(1.7 - j * 0.3, 1.7 - j * 0.3, 1.7 - j * 0.3), AWAY, if j == 4 then rgb(255, 226, 120) else (if (i + j) % 2 == 0 then rgb(255, 110, 40) else rgb(255, 160, 56)), true) end
		end
		for i = 1, 6 do
			paws[i] = {}
			for j = 1, 4 do paws[i][j] = part(parent, "tube", V(0.1, if j == 1 then 0.9 else 0.42, if j == 1 then 0.9 else 0.42), AWAY, rgb(255, 180, 80), true) end
		end
		return function(t)
			for i, claw in claws do
				local up = rise(t, i * 0.07, 0.6) * (1 + sin(t * 5 + i) * 0.12)
				local a = pi * (i - 0.5) / 8
				for j, p in claw do
					p.CFrame = if up > 0.02 then BASE * at(cos(a) * (8.4 - j * 0.35), (j * 1.35 - 0.8) * up - 0.4, 3 + sin(a) * 4) else AWAY
				end
			end
			for i, paw in paws do
				local a = i * pi / 3 + math.floor(t * 4) / 4 * 0.8
				local spot = BASE * at(cos(a) * 4, 0.12, sin(a) * 4) * turn(0, -a, 0)
				for j, p in paw do
					p.CFrame = if t > 0.6 then spot * (if j == 1 then at(0, 0, 0) else at((j - 3) * 0.42, 0, -0.62)) * UP else AWAY
				end
			end
		end
	end
	-- Трицератопс Топа: за спиной вырастают папоротники, и раскрывается огромный веер-воротник с шипами.
	function F.topa(parent)
		local fan, ferns = {}, {}
		for i = 1, 9 do fan[i] = { part(parent, "box", V(1.9, 5, 0.4), AWAY, ({ rgb(255, 170, 90), rgb(110, 200, 170), rgb(255, 214, 110) })[i % 3 + 1]), part(parent, "ball", V(1.1, 1.1, 1.1), AWAY, rgb(255, 250, 232)) } end
		for i = 1, 6 do
			ferns[i] = {}
			for j = 1, 5 do ferns[i][j] = part(parent, "box", V(2.3 - j * 0.3, 0.3, 0.8), AWAY, if j % 2 == 0 then rgb(80, 170, 96) else rgb(112, 200, 110)) end
		end
		return function(t)
			for i, f in fan do
				local open = rise(t, 0.2, 0.9)
				local spot = BASE * at(0, 2, 6.5) * turn(0, 0, (i - 5) * 0.34 * open + sin(t * 2) * 0.04)
				f[1].CFrame = if open > 0.05 then spot * at(0, 4.4 * open, (i % 2) * 0.1) else AWAY
				f[2].CFrame = if open > 0.05 then spot * at(0, 7.1 * open, 0) else AWAY
			end
			for i, fern in ferns do
				local side = if i % 2 == 0 then 1 else -1
				local up = rise(t, 0.5 + i * 0.1, 0.7)
				for j, p in fern do
					p.CFrame = if up > 0.05 then BASE * at(side * (7.4 + i // 2 * 0.9), (j * 1.1 - 1) * up, 5 - i // 2 * 1.4) * turn(0, 0, sin(t * 1.8 + i + j * 0.3) * 0.14) else AWAY
				end
			end
		end
	end
	-- Самолётик Ас: дымом рисует в небе большое сердце и пролетает сквозь него.
	function F.samolet(parent)
		local puffs = {}
		for i = 1, 26 do puffs[i] = part(parent, "ball", V(1.1, 1.1, 1.1), AWAY, if i % 2 == 0 then rgb(255, 140, 160) else rgb(255, 250, 250), false, 0.05) end
		local body = { part(parent, "box", V(2.6, 0.8, 0.8), AWAY, rgb(255, 208, 84)), part(parent, "box", V(0.8, 0.16, 3.4), AWAY, rgb(232, 88, 80)), part(parent, "box", V(0.5, 1, 0.14), AWAY, rgb(232, 88, 80)) }
		local function heart(k: number): Vector3
			local a = k * 2 * pi
			return V(16 * sin(a) ^ 3 * 0.42, 5.4 + (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * 0.34, 6)
		end
		return function(t)
			local k = math.min(t * 0.55, 1)
			for i, p in puffs do
				local mine = i / 26
				local beat = 1 + math.max(sin(t * 5), 0) * 0.12 * (if k >= 1 then 1 else 0)
				p.Size = V(1.1, 1.1, 1.1) * beat
				p.CFrame = if mine <= k then BASE * at(heart(mine)) else AWAY
			end
			local here, ahead
			if k < 1 then here, ahead = heart(k), heart(k + 0.01) else
				local u = (t * 0.4) % 1
				here = V(-13 + u * 26, 5 + sin(u * pi) * 1.4, 4.6)
				ahead = here + V(1, cos(u * pi) * 0.3, 0)
			end
			local base = BASE * at(here) * turn(0, 0, math.atan2(ahead.Y - here.Y, ahead.X - here.X))
			body[1].CFrame, body[2].CFrame, body[3].CFrame = base, base * at(0.2, 0, 0), base * at(-1.1, 0.6, 0)
		end
	end
	-- Тучка Грозик: идёт дождик, потом выходит радуга с облаками по краям.
	function F.grozik(parent)
		local bows, drops, clouds = {}, {}, {}
		local colors = { rgb(255, 100, 100), rgb(255, 180, 80), rgb(255, 232, 110), rgb(120, 220, 140), rgb(110, 180, 255) }
		for i, c in colors do
			bows[i] = {}
			for j = 1, 11 do bows[i][j] = part(parent, "box", V(2.5 - i * 0.2, 0.62, 0.4), AWAY, c) end
		end
		for i = 1, 14 do drops[i] = part(parent, "ball", V(0.34, 0.34, 0.34), AWAY, rgb(120, 200, 255), true) end
		for i = 1, 6 do clouds[i] = part(parent, "ball", V(3, 3, 3) * (if i % 3 == 0 then 1.2 else 0.9), AWAY, rgb(250, 252, 255)) end
		return function(t)
			for i, bow in bows do
				for j, p in bow do
					local a = pi - (j - 0.5) / 11 * pi
					local r = 8.4 - i * 0.62
					p.CFrame = if t > 0.4 + j * 0.09 then BASE * at(cos(a) * r, sin(a) * r - 0.2, 7 + i * 0.05) * turn(0, 0, a + pi / 2) else AWAY
				end
			end
			for i, p in drops do
				local k = (t * 0.9 + i * 0.618) % 1
				p.CFrame = BASE * at((i * 0.382 % 1 - 0.5) * 13, 9 * (1 - k), 4.6 + i % 3 * 0.5)
			end
			for i, p in clouds do
				local side = if i > 3 then 1 else -1
				p.CFrame = BASE * at(side * 7.6 + (i % 3 - 1) * 1.7, 0.2 + (if i % 3 == 0 then 0.8 else 0) + sin(t * 2 + i) * 0.15, 6) 
			end
		end
	end
	-- Кот Космонавт: за спиной встаёт Луна с кошачьей лапкой, вокруг неё облетают две ракеты.
	function F.astrokot(parent)
		local moon = part(parent, "ball", V(9, 9, 9), AWAY, rgb(236, 232, 214))
		local pads, ships, flames = {}, {}, {}
		for i = 1, 4 do pads[i] = part(parent, "ball", V(1, 1, 1) * (if i == 1 then 3 else 1.4), AWAY, rgb(190, 182, 206)) end
		for i = 1, 2 do ships[i] = { part(parent, "box", V(1.9, 0.8, 0.8), AWAY, rgb(250, 250, 255)), part(parent, "box", V(0.7, 0.6, 0.6), AWAY, rgb(240, 92, 110)), part(parent, "box", V(0.6, 1.7, 0.2), AWAY, rgb(96, 150, 240)) } end
		for i = 1, 10 do flames[i] = part(parent, "ball", V(1, 1, 1) * (0.8 - i % 5 * 0.12), AWAY, if i % 2 == 0 then rgb(255, 214, 100) else rgb(255, 140, 60), true, 0.1) end
		return function(t)
			local up = rise(t, 0, 0.9)
			local center = V(0, -3 + 7.6 * up, 8.6)
			moon.CFrame = BASE * at(center)
			for i, p in pads do
				local x, y = if i == 1 then 0 else (i - 3) * 1.7, if i == 1 then -0.8 else (if i == 3 then 2 else 1.3)
				p.CFrame = BASE * at(center + V(x, y, -(if i == 1 then 3.3 else 3.7) + math.abs(x) * 0.4))
			end
			for i, s in ships do
				local a = t * 2 + i * pi
				local spot = if t > 0.7 then BASE * at(center + V(cos(a) * 7, sin(a) * 2.6, sin(a) * 1.5 - 2.6)) * turn(0, 0, math.atan2(cos(a) * 2.6, -sin(a) * 7)) else AWAY
				s[1].CFrame, s[2].CFrame, s[3].CFrame = spot, spot * at(1.2, 0, 0), spot * at(-0.7, 0, 0)
				for j = 1, 5 do
					local b = a - 0.16 - j * 0.09
					flames[(i - 1) * 5 + j].CFrame = if t > 0.7 then BASE * at(center + V(cos(b) * 7, sin(b) * 2.6, sin(b) * 1.5 - 2.6)) else AWAY
				end
			end
		end
	end
	-- Панда Сатурна: вокруг неё раскручивается кольцо из драгоценных льдинок, сверху загорается созвездие-панда.
	function F.saturna(parent)
		local ice, stars, lines = {}, {}, {}
		for i = 1, 30 do ice[i] = part(parent, "box", V(1, 0.4, 0.7) * (0.7 + i % 3 * 0.25), AWAY, ({ rgb(255, 212, 110), rgb(255, 150, 190), rgb(190, 170, 255) })[i % 3 + 1], i % 5 == 0) end
		local face = { { -3, 8.4 }, { -1.9, 10.2 }, { -0.8, 9.2 }, { 0.8, 9.2 }, { 1.9, 10.2 }, { 3, 8.4 }, { 2.2, 6.2 }, { 0, 5.4 }, { -2.2, 6.2 } }
		for i = 1, 9 do stars[i] = part(parent, "ball", V(0.6, 0.6, 0.6), AWAY, rgb(255, 244, 190), true) end
		for i = 1, 9 do lines[i] = part(parent, "box", V(0.1, 0.1, 1), AWAY, rgb(170, 200, 255), true, 0.3) end
		return function(t)
			local wide = 7.6 * rise(t, 0, 1)
			for i, p in ice do
				local a = i / 30 * 2 * pi + t * 0.9
				local r = wide + i % 3 * 0.7
				p.CFrame = BASE * at(cos(a) * r, 2.4 + cos(a) * 1.7, sin(a) * r * 0.55 + 3) * turn(0, -a, 0.2)
			end
			for i, p in stars do
				local on = t > 0.6 + i * 0.12
				p.Size = V(0.6, 0.6, 0.6) * (1 + sin(t * 6 + i) * 0.25)
				p.CFrame = if on then BASE * at(face[i][1] * 1.3, face[i][2], 8) else AWAY
				local n = face[i % 9 + 1]
				if t > 0.72 + i * 0.12 then
					local a, b = (BASE * at(face[i][1] * 1.3, face[i][2], 8)).Position, (BASE * at(n[1] * 1.3, n[2], 8)).Position
					lines[i].Size = V(0.1, 0.1, (b - a).Magnitude)
					lines[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				else
					lines[i].CFrame = AWAY
				end
			end
		end
	end

	-- Добавки к концовкам легендарных
	local L = {}
	local WHITE = rgb(255, 255, 255)
	-- Летят вверх и начинают снова: пузыри, искры, шарики.
	local function floats(parent, n: number, size: number, colors: { Color3 }, neon: boolean, pace: number)
		local list = {}
		for i = 1, n do
			local d = size * (0.7 + i % 3 * 0.3)
			list[i] = part(parent, "ball", V(d, d, d), AWAY, colors[i % #colors + 1], neon, if neon then 0.15 else 0)
		end
		return function(t: number)
			for i, p in list do
				local k = (t * pace * (0.8 + i % 4 * 0.12) + i * 0.618) % 1
				p.CFrame = if t * pace * 1.4 > i / n * 0.6 then BASE * at(((i * 0.754) % 1 - 0.5) * 20 + sin(t * 1.5 + i) * 0.7, k * 12 - 0.8, 5 + i % 4 * 1.4) else AWAY
			end
		end
	end
	-- Звездорык: созвездие льва загорается звезда за звездой, и мигают дальние звёзды.
	function L.zvezdoryk(parent)
		local spots = { { -7, 4 }, { -5.6, 6.6 }, { -3, 7.8 }, { -0.4, 6.8 }, { 3.2, 7.4 }, { 6, 5.8 }, { 7.4, 8.4 } }
		local dots, lines, sky = {}, {}, floats(parent, 14, 0.24, { WHITE, rgb(200, 180, 255) }, true, 0.12)
		for i, p in spots do
			dots[i] = part(parent, "ball", V(0.7, 0.7, 0.7), AWAY, rgb(255, 240, 170), true)
			local q = spots[i + 1]
			if q then
				local dx, dy = q[1] - p[1], q[2] - p[2]
				lines[i] = { part(parent, "box", V(math.sqrt(dx * dx + dy * dy) - 0.6, 0.1, 0.1), AWAY, rgb(190, 170, 255), true, 0.3), at((p[1] + q[1]) / 2, (p[2] + q[2]) / 2, 9) * turn(0, 0, math.atan2(dy, dx)) }
			end
		end
		return function(t)
			sky(t)
			for i, p in spots do
				local on = t > 0.4 + i * 0.25
				dots[i].CFrame = if on then BASE * at(p[1], p[2], 9) else AWAY
				if lines[i] then lines[i][1].CFrame = if t > 0.6 + i * 0.25 then BASE * lines[i][2] else AWAY end
			end
		end
	end
	-- Жар-птица: огненные крылья во всю сцену и искры вверх.
	function L.zharptica(parent)
		local plumes, embers = {}, floats(parent, 16, 0.3, { rgb(255, 220, 90), rgb(255, 130, 40) }, true, 0.4)
		for i = 1, 14 do plumes[i] = part(parent, "box", V(0.9, 1, 0.2), AWAY, ({ rgb(255, 90, 40), rgb(255, 170, 50), rgb(255, 226, 110) })[i % 3 + 1], true, 0.15) end
		return function(t)
			embers(t)
			for i, p in plumes do
				local side, j = if i % 2 == 0 then 1 else -1, (i + 1) // 2
				local long = math.max((3 + j * 0.55) * rise(t, 0.2 + j * 0.08, 0.6), 0.05)
				p.Size = V(0.9, long, 0.2)
				p.CFrame = BASE * at(side * 1.6, 3, 7) * turn(0, 0, side * (-0.35 - j * 0.2 + sin(t * 3 - j * 0.3) * 0.12)) * at(0, 3.4 + long / 2, 0)
			end
		end
	end
	-- Цветорог: по кругу вырастают цветы, над ними летят мыльные пузыри.
	function L.cvetorog(parent)
		local flowers, soap = {}, floats(parent, 12, 0.7, { rgb(190, 235, 255), rgb(255, 205, 235) }, false, 0.16)
		for i = 1, 10 do
			local petals = {}
			for j = 1, 5 do petals[j] = part(parent, "ball", V(0.62, 0.62, 0.62), AWAY, ({ rgb(255, 130, 180), rgb(255, 214, 100), rgb(160, 150, 255) })[i % 3 + 1]) end
			flowers[i] = { part(parent, "tube", V(1.4, 0.16, 0.16), AWAY, rgb(90, 180, 90)), part(parent, "ball", V(0.6, 0.6, 0.6), AWAY, rgb(255, 240, 160)), petals }
		end
		return function(t)
			soap(t)
			for i, f in flowers do
				local up, a = rise(t, 0.2 + i * 0.1, 0.5), pi * (i - 0.5) / 10
				local spot = if up > 0.02 then BASE * at(cos(a) * 5.6, 1.5 * up, sin(a) * 4.4) * turn(0, 0, sin(t * 2 + i) * 0.08) else AWAY
				f[1].CFrame, f[2].CFrame = spot * at(0, -0.7, 0) * UP, spot * at(0, 0, -0.2)
				for j, p in f[3] do p.CFrame = spot * at(cos(j * 1.257 + t) * 0.52, sin(j * 1.257 + t) * 0.52, 0) end
			end
		end
	end
	-- Левиафанчик: рыбки выпрыгивают дугой, вокруг поднимаются пузыри.
	function L.leviafan(parent)
		local fish, air = {}, floats(parent, 18, 0.5, { rgb(180, 245, 255), rgb(120, 220, 240) }, false, 0.28)
		for i = 1, 5 do
			local c = ({ rgb(255, 170, 70), rgb(255, 120, 150), rgb(255, 226, 100) })[i % 3 + 1]
			fish[i] = { part(parent, "ball", V(1, 1, 1), AWAY, c), part(parent, "box", V(0.7, 0.9, 0.2), AWAY, c) }
		end
		return function(t)
			air(t)
			for i, f in fish do
				local k = (t * 0.55 + i * 0.37) % 1
				local spot = BASE * at(-9 + k * 18, sin(k * pi) * 6.5 - 1.5, 6 + i % 2 * 1.5) * turn(0, 0, cos(k * pi) * 1.1)
				f[1].CFrame, f[2].CFrame = spot, spot * at(-0.75, 0, 0) * turn(0, 0, sin(t * 12 + i) * 0.4)
			end
		end
	end
	-- Горыныч: за спиной вырастают вулканы, по бокам горка сокровищ.
	function L.gorynych(parent)
		local hills, gold, ash = {}, {}, floats(parent, 14, 0.36, { rgb(255, 150, 50), rgb(255, 90, 40) }, true, 0.35)
		for i = 1, 3 do
			hills[i] = {}
			for j = 1, 5 do hills[i][j] = part(parent, "tube", V(1.3, 1, 1), AWAY, if j == 5 then rgb(255, 130, 40) else rgb(92 - j * 6, 66 - j * 4, 80 - j * 4), j == 5) end
		end
		for i = 1, 16 do gold[i] = part(parent, "tube", V(0.22, 1, 1), AWAY, rgb(255, 205, 80)) end
		return function(t)
			ash(t)
			for i, hill in hills do
				local up, tall = rise(t, i * 0.15, 0.9), if i == 2 then 1.35 else 1
				for j, p in hill do
					local d = (6.6 - j * 1.1) * tall
					p.Size = V(1.3 * tall, d, d)
					p.CFrame = BASE * at((i - 2) * 7, (j - 0.5) * 1.3 * tall - 8 * (1 - up) - 0.8, 11) * UP
				end
			end
			for i, p in gold do
				local side = if i % 2 == 0 then 1 else -1
				local fall = math.clamp((t - 0.5 - i * 0.07) * 2.4, 0, 1)
				p.CFrame = if fall > 0 then BASE * at(side * (4.6 + i * 0.73 % 2), 9 * (1 - fall * fall) - 0.9 + i // 6 * 0.3, 1.5 + i * 0.41 % 2) * turn(0.2, i, 0.15) * UP else AWAY
			end
		end
	end
	-- Тортозавр: взлетают воздушные шары, по бокам падают подарки с бантами.
	function L.tortozavr(parent)
		local balls, gifts = {}, {}
		for i = 1, 8 do balls[i] = { part(parent, "ball", V(1.7, 1.7, 1.7), AWAY, ({ rgb(255, 110, 130), rgb(110, 200, 255), rgb(255, 220, 100), rgb(160, 230, 150) })[i % 4 + 1]), part(parent, "box", V(0.06, 2.6, 0.06), AWAY, WHITE) } end
		for i = 1, 6 do
			local c = ({ rgb(120, 190, 255), rgb(255, 150, 190), rgb(255, 220, 120) })[i % 3 + 1]
			gifts[i] = { part(parent, "box", V(1.5, 1.3, 1.5), AWAY, c), part(parent, "box", V(0.3, 1.34, 1.54), AWAY, WHITE), part(parent, "ball", V(0.5, 0.5, 0.5), AWAY, rgb(255, 90, 110)) }
		end
		return function(t)
			for i, b in balls do
				local side = if i % 2 == 0 then 1 else -1
				local y = -3 + 9 * rise(t, 0.3 + i * 0.12, 1.4) + sin(t * 1.4 + i) * 0.5
				local spot = BASE * at(side * (6.2 + i * 0.5) + sin(t + i) * 0.4, y + i % 3 * 0.9, 6)
				b[1].CFrame, b[2].CFrame = spot, spot * at(0, -2.1, 0)
			end
			for i, g in gifts do
				local side = if i % 2 == 0 then 1 else -1
				local fall = math.clamp((t - 0.6 - i * 0.18) * 2, 0, 1)
				local bounce = if fall >= 1 then math.abs(sin((t - 1.1 - i * 0.18) * 5)) * math.max(0.8 - (t - 1.1 - i * 0.18), 0) else 0
				local spot = if fall > 0 then BASE * at(side * (4.4 + (i // 2) * 0.8), 10 * (1 - fall * fall) - 0.2 + bounce, 3 - i // 2 * 1.6) * turn(0, i * 0.7, 0) else AWAY
				g[1].CFrame, g[2].CFrame, g[3].CFrame = spot, spot, spot * at(0, 0.85, 0)
			end
		end
	end
	-- Грифон Полночь: качаются два маятника, по кругу плывут бумажные звёзды.
	function L.grifon(parent)
		local swings, stars = {}, {}
		for i = 1, 2 do swings[i] = { part(parent, "box", V(0.22, 5.4, 0.2), AWAY, rgb(214, 160, 84)), part(parent, "tube", V(0.4, 2, 2), AWAY, rgb(255, 214, 120)) } end
		for i = 1, 10 do stars[i] = { part(parent, "box", V(1, 0.3, 0.16), AWAY, rgb(255, 240, 170), true), part(parent, "box", V(0.3, 1, 0.16), AWAY, rgb(255, 240, 170), true) } end
		return function(t)
			for i, s in swings do
				local grow = rise(t, 0.2, 0.7)
				local spot = BASE * at((i - 1.5) * 17, 8.6, 7) * turn(0, 0, sin(t * pi) * 0.42)
				s[1].CFrame = if grow > 0.05 then spot * at(0, -2.7, 0) else AWAY
				s[2].CFrame = if grow > 0.05 then spot * at(0, -5.4, -0.1) * FACE else AWAY
			end
			for i, s in stars do
				local a = i * pi / 5 + t * 0.4
				local spot = if t > 0.5 + i * 0.1 then BASE * at(cos(a) * 6.8, 0.6 + sin(t * 2 + i) * 0.5, sin(a) * 4 + 1.5) * turn(0, 0, t + i) else AWAY
				s[1].CFrame, s[2].CFrame = spot, spot
			end
		end
	end
	-- Олень Аврора: огромная снежинка раскрывается по лучу, вокруг медленно падает снег.
	function L.avrora(parent)
		local arms, flakes = {}, {}
		for i = 1, 6 do arms[i] = { part(parent, "box", V(0.35, 4.2, 0.2), AWAY, rgb(225, 250, 255), true), part(parent, "box", V(0.25, 1.5, 0.2), AWAY, rgb(150, 240, 230), true), part(parent, "box", V(0.25, 1.5, 0.2), AWAY, rgb(150, 240, 230), true) } end
		for i = 1, 16 do flakes[i] = part(parent, "ball", V(0.3, 0.3, 0.3), AWAY, WHITE, true) end
		return function(t)
			for i, a in arms do
				local grow = rise(t, 2 + i * 0.12, 0.5)
				local place = BASE * at(0, 5.6, 6) * turn(0, 0, i * pi / 3 + t * 0.25)
				a[1].CFrame = if grow > 0.05 then place * at(0, 2.1 * grow, 0) else AWAY
				a[2].CFrame = if grow > 0.05 then place * at(0.5, 3.1 * grow, 0) * turn(0, 0, -0.8) else AWAY
				a[3].CFrame = if grow > 0.05 then place * at(-0.5, 3.1 * grow, 0) * turn(0, 0, 0.8) else AWAY
			end
			for i, p in flakes do
				local k = (t * 0.16 + i * 0.618) % 1
				p.CFrame = BASE * at(((i * 0.754) % 1 - 0.5) * 22 + sin(t + i) * 0.8, 13 * (1 - k) - 0.5, 2 + i % 5)
			end
		end
	end
	-- Тирекс Вулкаша: по бокам встают пальмы, над полом летят угольки.
	function L.vulkasha(parent)
		local palms, sparks = {}, floats(parent, 16, 0.32, { rgb(255, 196, 80), rgb(255, 110, 50) }, true, 0.32)
		for i = 1, 2 do
			palms[i] = { trunk = {}, leaves = {} }
			for j = 1, 4 do palms[i].trunk[j] = part(parent, "tube", V(1.7, 0.9 - j * 0.09, 0.9 - j * 0.09), AWAY, if j % 2 == 0 then rgb(160, 110, 74) else rgb(180, 128, 86)) end
			for j = 1, 6 do palms[i].leaves[j] = part(parent, "box", V(1, 0.2, 3.4), AWAY, if j % 2 == 0 then rgb(76, 160, 90) else rgb(108, 190, 104)) end
		end
		return function(t)
			sparks(t)
			for i, p in palms do
				local side = i * 2 - 3
				local up = rise(t, 0.3 + i * 0.2, 0.8)
				local sway = sin(t * 1.6 + i) * 0.05
				local base = BASE * at(side * 8.4, -1, 4.5) * turn(0, 0, sway - side * 0.08)
				for j, trunk in p.trunk do trunk.CFrame = if up > 0.05 then base * at(0, (j * 1.6 - 0.8) * up, 0) * UP else AWAY end
				for j, leaf in p.leaves do leaf.CFrame = if up > 0.05 then base * at(0, 6.6 * up, 0) * turn(0, j * pi / 3, 0) * turn(-0.4, 0, 0) * at(0, 0.1, -1.6) else AWAY end
			end
		end
	end
	-- Орёл Турбин: по небу шарят два прожектора, вверх уходят воздушные шарики.
	function L.turbin(parent)
		local beams, balloons = {}, {}
		for i = 1, 2 do beams[i] = { part(parent, "box", V(0.9, 17, 0.2), AWAY, rgb(200, 236, 255), true, 0.72), part(parent, "tube", V(1, 1.8, 1.8), AWAY, rgb(70, 84, 130)) } end
		for i = 1, 9 do balloons[i] = { part(parent, "ball", V(1.3, 1.3, 1.3), AWAY, ({ rgb(255, 100, 100), rgb(255, 210, 90), rgb(100, 200, 255) })[i % 3 + 1]), part(parent, "box", V(0.06, 1.3, 0.06), AWAY, rgb(250, 250, 255)) } end
		return function(t)
			for i, b in beams do
				local side = i * 2 - 3
				local spot = BASE * at(side * 8.6, 0.2, 9.6) * turn(0, 0, sin(t * 1.3 + i * 2) * 0.35 - side * -0.18)
				b[1].CFrame, b[2].CFrame = spot * at(0, 9, 0), spot * UP
			end
			for i, b in balloons do
				local k = (t * 0.16 + i * 0.618) % 1
				local side = if i % 2 == 0 then 1 else -1
				local spot = BASE * at(side * (6 + i % 4) + sin(t * 1.4 + i) * 0.4, k * 15 - 1, 3 + i % 3)
				b[1].CFrame, b[2].CFrame = spot, spot * at(0, -1.2, 0)
			end
		end
	end
	-- Слон Галактион: по бокам бьют фонтаны попкорна, над ареной качаются гирлянды флажков.
	function L.galaktion(parent)
		local corn, flags = {}, {}
		for i = 1, 20 do corn[i] = part(parent, "ball", V(0.62, 0.55, 0.62), AWAY, if i % 3 == 0 then rgb(255, 222, 130) else rgb(255, 250, 240)) end
		for i = 1, 15 do flags[i] = part(parent, "box", V(0.8, 1, 0.1), AWAY, ({ rgb(255, 212, 92), rgb(110, 224, 196), rgb(255, 146, 196), rgb(96, 170, 255) })[i % 4 + 1]) end
		return function(t)
			for i, p in corn do
				local side = if i % 2 == 0 then 1 else -1
				local k = (t * 0.7 + i * 0.618) % 1
				local a = i * 2.4
				p.CFrame = if t > 0.4 then BASE * at(side * 8 + cos(a) * k * 2, 12 * k * (1 - k) * 1.6 - 0.4, 4 + sin(a) * k * 1.6) * turn(k * 6, a, 0) else AWAY
			end
			for i, p in flags do
				local x = (i - 8) * 1.25
				local grow = rise(t, 1.6 + i * 0.05, 0.4)
				p.CFrame = if grow > 0.05 then BASE * at(x, 9.8 + (x / 9) ^ 2 * 2 + sin(t * 2 + i * 0.5) * 0.2, 4.4) * turn(sin(t * 3 + i) * 0.3, 0, 0) else AWAY
			end
		end
	end
	return F, L
end
