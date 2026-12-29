-- Концовки эпических питомцев: у каждого за спиной вырастает своё. Поменьше, чем у легендарных (те в PetRoom.luau).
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
return function(part, BASE: CFrame): { [string]: (Instance) -> (number) -> () }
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
	return F
end
