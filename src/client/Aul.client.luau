-- Вид карты «Аул над облаками» (klarik9107): террасы над пропастью, каменные дома, сторожевые башни, мосты и горы.
-- Только внешний вид: стены и маршруты в src/shared/Aul.luau, край обрыва в AulEdge.luau. Всё, что движется, в AulLife.luau.
-- Работает, только когда выбрана карта "aul".
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Edge = require(Shared:WaitForChild("AulEdge")) :: any
local Aul = require(Shared:WaitForChild("Aul")) :: any
local MapKit = require(script.Parent:WaitForChild("MapKit"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))
local AulLife = require(script.Parent:WaitForChild("AulLife"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local PI = math.pi
local UP = turn(0, 0, PI / 2)

-- Раннее утро: тёплое солнце сбоку, голубые тени.
MapLight.add("aul", {
	ClockTime = 7.1,
	Brightness = 2.6,
	Ambient = rgb(142, 140, 168),
	OutdoorAmbient = rgb(150, 150, 178),
})

local ROCK = { rgb(132, 122, 122), rgb(118, 110, 116), rgb(146, 134, 128), rgb(108, 104, 116) }
local STONE = { rgb(206, 182, 146), rgb(190, 164, 130), rgb(218, 196, 162) }
local GRASS, MEADOW, ROAD, CAP = rgb(126, 168, 92), rgb(142, 182, 100), rgb(204, 186, 154), rgb(226, 208, 176)
local WOOD, DARK, SNOW = rgb(134, 90, 60), rgb(74, 54, 50), rgb(244, 248, 255)

MapKit.map("aul", "Aul", function(kit)
	local make = kit.make
	local windows: { any } = {} -- зажигаются к вечеру: AulLife

	-- Террасы: скруглённые площадки, под ними скала уходит в облака.
	for n, a in Edge.areas do
		local x, z, w, d, r = (a[1] + a[2]) / 2, (a[3] + a[4]) / 2, a[2] - a[1], a[4] - a[3], a[5]
		local color = if n % 2 == 0 then MEADOW else GRASS
		make("Block", V(w, 3, d - r * 2), at(x, -1.5, z), color, M.Grass)
		make("Block", V(w - r * 2, 3, d), at(x, -1.51, z), color, M.Grass)
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				make("Cylinder", V(3, r * 2, r * 2), at(x + sx * (w / 2 - r), -1.52, z + sz * (d / 2 - r)) * UP, color, M.Grass)
			end
		end
		make("Block", V(w - r, 60, d - r), at(x, -32.5, z), ROCK[2], M.Slate)
	end

	-- Дороги: светлый камень, у мостов снизу арки.
	local lift = 0
	local function road(points: any, width: number, thick: number, color: Color3)
		for i, p in points do
			lift += 0.002
			make("Cylinder", V(thick, width, width), at(p[1], 0.06 + lift - thick / 2, p[2]) * UP, color, M.Cobblestone)
			local after = points[i + 1]
			if after then
				local a, b = V(p[1], 0.05 + lift - thick / 2, p[2]), V(after[1], 0.05 + lift - thick / 2, after[2])
				make("Block", V(width, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, M.Cobblestone)
			end
		end
	end
	for _, lane in Edge.lanes do
		road(lane.points, lane.width, 2, ROAD)
		if lane.kind == "bridge" then
			local first, last = lane.points[1], lane.points[#lane.points]
			for n = 1, 2 do -- опоры
				local p = lane.points[if #lane.points > 3 then n * 2 else 2]
				local along = math.atan2(last[1] - first[1], last[2] - first[2])
				if #lane.points > 3 or n == 1 then
					make("Block", V(lane.width - 2, 56, 4.4), at(p[1], -29, p[2]) * turn(0, along, 0), STONE[2], M.Brick)
					make("Block", V(lane.width - 0.6, 1.4, 6.4), at(p[1], -3.2, p[2]) * turn(0, along, 0), STONE[3], M.Brick)
				end
			end
		else
			for i = 1, #lane.points - 1 do -- скала под горной дорогой
				local p, q = lane.points[i], lane.points[i + 1]
				local low = -31 - i % 5 * 0.05
				local a, b = V(p[1], low, p[2]), V(q[1], low, q[2])
				make("Block", V(lane.width - 3, 58, (b - a).Magnitude + 4), CFrame.lookAt((a + b) / 2, b), ROCK[i % 2 + 1], M.Slate)
			end
		end
	end
	-- Тропинки по террасам к домам
	for _, path in {
		{ { 0, 95 }, { 0, 80 }, { -12, 76 }, { -30, 80 }, { -48, 78 }, { -56, 64 }, { -52, 50 } },
		{ { 0, 80 }, { 12, 79 }, { 38, 79 }, { 55, 76 }, { 57, 60 }, { 51, 50 } },
		{ { 2, 78 }, { 4, 62 }, { 12, 48 }, { -12, 52 }, { -52, 50 } },
		{ { 12, 50 }, { 34, 52 }, { 51, 50 } },
		{ { 2, 30 }, { -2, 14 }, { 13, 10 }, { 26, 2 } },
		{ { -2, 14 }, { -16, 13 }, { -24, 12 } },
		{ { -78, 26 }, { -73, 14 }, { -73, 4 }, { -68, -8 } },
		{ { -73, 14 }, { -60, 13 } },
		{ { -72, -34 }, { -70, -50 }, { -54, -57 }, { -32, -55 } },
		{ { -70, -50 }, { -74, -66 }, { -86, -64 } },
		{ { 32, -55 }, { 48, -50 }, { 67, -57 }, { 84, -58 } },
		{ { 48, -32 }, { 48, -50 } },
		{ { 80, -34 }, { 78, -46 }, { 84, -58 } },
	} do
		road(path, 6.4, 0.5, rgb(214, 198, 160))
	end

	-- Соседние камни чуть разной высоты: верхушки в одной плоскости мерцали бы.
	-- Край: камни-ограда сверху, обрыв уступами вниз. У мостов только ограда.
	local function onBridge(x: number, z: number): boolean
		for _, lane in Edge.lanes do
			if lane.kind == "bridge" then
				for i = 1, #lane.points - 1 do
					local p, q = lane.points[i], lane.points[i + 1]
					local dx, dz = q[1] - p[1], q[2] - p[2]
					local t = math.clamp(((x - p[1]) * dx + (z - p[2]) * dz) / (dx * dx + dz * dz), 0, 1)
					if (Vector2.new(x - p[1] - dx * t, z - p[2] - dz * t)).Magnitude < lane.width / 2 + 0.4 then
						return true
					end
				end
			end
		end
		return false
	end
	for n, e in Edge.edge do
		local place = at(e[1], 0, e[2]) * turn(0, e[3], 0) -- z вперёд: в пропасть
		local mix = n * 7 % 5
		if e[2] < 94 or math.abs(e[1]) > 8 then -- у ворот ограды нет
			make("Block", V(3.3, 1.3 + mix % 3 * 0.16 + n % 2 * 0.08, 0.9), place * at(0, 0.6, 0.5) * turn(0, (mix - 2) * 0.03, 0), STONE[n % 3 + 1], M.Slate)
			if n % 4 == 0 then
				make("Block", V(1.3, 2.2, 1.3), place * at(0, 1, 0.5), STONE[2], M.Slate)
				make("Block", V(1.6, 0.3, 1.6), place * at(0, 2.2, 0.5), CAP, M.Slate)
			end
		end
		if not onBridge(e[1], e[2]) then
			make("Block", V(3.6, 12 + mix, 4), place * at(0, -6.4 - mix / 2 - n % 3 * 0.05, -0.8) * turn(0, (mix - 2) * 0.07, 0), ROCK[n % 4 + 1], M.Slate)
			if n % 2 == 0 then
				local top = -5 - mix * 1.1 - n % 8 * 0.04
				make("Block", V(6.4, 46, 5), place * at(0, top - 23, 1.4 + mix * 0.3) * turn(0, (mix - 2) * 0.1, 0), ROCK[(n // 2) % 4 + 1]:Lerp(rgb(110, 116, 150), 0.18), M.Slate)
				if n % 6 == 0 then -- трава на уступе
					make("Block", V(5.6, 0.5, 4), place * at(0, top + 0.2, 1.8 + mix * 0.3) * turn(0, (mix - 2) * 0.1, 0), GRASS, M.Grass)
				end
			end
		end
	end

	-- Дома: камень, плоская крыша с бортиком, деревянный навес. front: куда смотрит дверь (1 к камере, -1 от неё).
	local function window(place: CFrame, w: number, h: number)
		make("Block", V(w + 0.6, h + 0.6, 0.3), place, WOOD, M.Wood)
		table.insert(windows, make("Block", V(w, h, 0.36), place, rgb(110, 150, 180), M.SmoothPlastic))
		make("Block", V(0.2, h, 0.42), place, WOOD, M.Wood)
	end
	for n, h in Aul.houses do
		local base = at(h.x, 0, h.z)
		local tall = if h.kind == "guest" then 9 elseif h.kind == "barn" then 7.4 else 6 + n % 3 * 0.7
		local wide, deep = h.w - 0.8, h.d - 0.8
		local color = STONE[n % 3 + 1]
		make("Block", V(h.w, 1.2, h.d), base * at(0, 0.6, 0), ROCK[3], M.Slate)
		make("Block", V(wide, tall, deep), base * at(0, tall / 2, 0), color, M.Brick)
		for _, sx in { -1, 1 } do -- тёсаные камни по углам
			for k = 0, math.floor(tall / 1.5) - 1 do
				make("Block", V(1.5 + k % 2 * 0.6, 0.9, 0.3), base * at(sx * (wide / 2 - 0.6 - k % 2 * 0.3), 1.6 + k * 1.5, deep / 2), CAP, M.Slate)
			end
		end
		-- Крыша: балки торчат из стены, бортик, утоптанная глина
		for k = 0, math.floor(wide / 2.6) do
			make("Block", V(0.5, 0.5, 1), base * at(-wide / 2 + 0.8 + k * 2.6, tall - 0.5, deep / 2 + 0.3), DARK, M.Wood)
		end
		make("Block", V(h.w + 0.8, 0.6, h.d + 0.8), base * at(0, tall + 0.2, 0), CAP, M.Slate)
		make("Block", V(h.w - 1, 0.3, h.d - 1), base * at(0, tall + 0.45, 0), rgb(196, 160, 118), M.Ground)
		for _, s in { -1, 1 } do
			make("Block", V(h.w + 0.9, 0.8, 0.6), base * at(0, tall + 0.8, s * (h.d / 2 + 0.15)), color, M.Slate)
			make("Block", V(0.6, 0.8, h.d - 0.4), base * at(s * (h.w / 2 + 0.15), tall + 0.8, 0), color, M.Slate)
		end
		-- Дверь и окна со стороны камеры
		local face = base * at(0, 0, deep / 2 + 0.05)
		local doorX = if h.kind == "garage" or h.kind == "barn" then -wide * 0.22 else 0
		local doorW = if h.kind == "garage" or h.kind == "barn" then 6 else 2.6
		make("Block", V(doorW + 0.8, 4.6, 0.4), face * at(doorX, 2.3, 0), DARK, M.Wood)
		make("Block", V(doorW, 4.2, 0.5), face * at(doorX, 2.1, 0), if h.kind == "garage" then rgb(66, 132, 140) else rgb(170, 84, 60), M.WoodPlanks)
		if h.kind == "garage" then
			for k = 1, 3 do
				make("Block", V(doorW, 0.16, 0.56), face * at(doorX, k * 1.05, 0), rgb(46, 100, 112), M.Metal)
			end
		end
		local panes: { number } = if doorW > 3 then { wide * 0.2, wide * 0.38 } elseif wide > 14 then { -wide * 0.36, -wide * 0.2, wide * 0.2, wide * 0.36 } else { -wide * 0.33, wide * 0.33 }
		for _, x in panes do
			window(face * at(x, tall * 0.55, 0), 1.7, 2)
		end
		-- Труба
		make("Block", V(1.6, 3, 1.6), base * at(-wide / 2 + 2, tall + 1.8, -deep / 2 + 2), ROCK[1], M.Brick)
		make("Block", V(2, 0.4, 2), base * at(-wide / 2 + 2, tall + 3.4, -deep / 2 + 2), CAP, M.Slate)
		AulLife.smoke(kit, base * at(-wide / 2 + 2, tall + 3.8, -deep / 2 + 2), n)

		if h.kind == "market" or h.kind == "bakery" then -- полосатый навес на крыше-террасе видно сверху
			for k = 0, 5 do
				make("Block", V(1.6, 0.2, 5), base * at(wide / 2 - 9.4 + k * 1.6, tall + 4, 0) * turn(0.2, 0, 0), if k % 2 == 0 then (if h.kind == "market" then rgb(218, 74, 64) else rgb(236, 160, 66)) else rgb(250, 240, 222), M.Fabric)
			end
			for _, sx in { -10, -1 } do
				for _, sz in { -2.2, 2.2 } do
					make("Block", V(0.3, 3.6, 0.3), base * at(wide / 2 + sx, tall + 2.2, sz), WOOD, M.Wood)
				end
			end
			for k = 0, 3 do -- на прилавке: фрукты или лепёшки
				make("Block", V(1.9, 0.9, 2.2), base * at(wide / 2 - 9 + k * 2.3, tall + 1, 0.4), WOOD, M.WoodPlanks)
				for b = 0, 3 do
					if h.kind == "market" then
						make("Ball", V(0.8, 0.8, 0.8), base * at(wide / 2 - 9.4 + k * 2.3 + b % 2 * 0.8, tall + 1.7, -0.2 + b // 2 * 0.9), ({ rgb(255, 150, 60), rgb(210, 60, 70), rgb(140, 190, 80), rgb(140, 80, 160) })[k + 1])
					else
						make("Egg", V(1.7, 0.4, 1.7), base * at(wide / 2 - 9 + k * 2.3, tall + 1.6 + b * 0.3, 0.4), rgb(236, 176 - b * 6, 100))
					end
				end
			end
		elseif h.kind == "barn" then -- сено и абрикосы сушатся на крыше
			for k = 0, 2 do
				make("Egg", V(5, 4, 5), base * at(3 + k * 3.6, tall + 1.6, -1 + k % 2 * 2), rgb(232, 196, 96), M.Grass)
			end
			for k = 0, 11 do
				make("Egg", V(1, 0.4, 1), base * at(-6 + k % 4 * 1.6, tall + 0.8, 0.4 + k // 4 * 1.5), rgb(255, 162, 64))
			end
		elseif h.kind == "garage" then -- шины и старый трактор без колёс
			for k = 0, 2 do
				make("Cylinder", V(0.8, 3, 3), base * at(wide / 2 - 3, tall + 1 + k * 0.8, 2) * UP, rgb(48, 46, 54), M.Rubber)
			end
			make("Block", V(4.6, 1.8, 2.4), base * at(-1, tall + 1.6, 0), rgb(214, 74, 56), M.Metal)
			make("Block", V(1.8, 2.4, 2.45), base * at(1.4, tall + 2.6, 0), rgb(236, 104, 70), M.Metal)
			make("Block", V(1.2, 1.1, 2.5), base * at(1.4, tall + 3, 0), rgb(150, 210, 230))
		elseif h.kind == "home" then -- лесенка и копна
			make("Egg", V(3, 2.2, 3), base * at(wide / 2 - 2.4, tall + 1, 1), rgb(232, 196, 96), M.Grass)
		end
	end

	-- Сторожевая башня: сужается кверху, балкончик с бойницами и ступенчатая крыша.
	local function tower(x: number, z: number)
		local base = at(x, 0, z)
		make("Block", V(8.4, 1.4, 8.4), base * at(0, 0.7, 0), ROCK[3], M.Slate)
		for k = 0, 3 do
			local side = 7.4 - k * 0.6
			make("Block", V(side, 3.6, side), base * at(0, 1.8 + k * 3.5, 0), STONE[k % 3 + 1], M.Brick)
		end
		for _, s in { -1, 1 } do
			window(base * at(s * 1.3, 8.4, 3.2), 0.9, 1.6)
			make("Block", V(1.4, 1.2, 0.8), base * at(s * 2, 13.2, 3.2), DARK, M.Wood)
		end
		make("Block", V(7.4, 2.6, 7.4), base * at(0, 15, 0), STONE[3], M.Brick)
		for k = 0, 3 do
			make("Block", V(7.8 - k * 2, 1.1, 7.8 - k * 2), base * at(0, 16.8 + k * 1.1, 0), if k % 2 == 0 then ROCK[2] else ROCK[4], M.Slate)
		end
		AulLife.flag(kit, base * at(0, 20.6, 0), x)
	end
	local function tree(x: number, z: number, size: number, fruit: boolean)
		local base = at(x, 0, z)
		make("Block", V(1.2 * size, 5 * size, 1.2 * size), base * at(0, 2.4 * size, 0) * turn(0, x, 0.08), rgb(122, 84, 60), M.Wood)
		for k = 0, 4 do
			local a = k * PI * 0.4 + x
			local r = if k == 4 then 0 else 1.9 * size
			make("Egg", V(4.6, 3.8, 4.6) * size, base * at(math.cos(a) * r, (5.4 + k % 2 * 0.7 + (if k == 4 then 1.5 else 0)) * size, math.sin(a) * r), rgb(96 + k * 8, 150 + k * 6, 74), M.Grass)
			if fruit then
				for f = 0, 1 do
					make("Ball", V(0.8, 0.8, 0.8), base * at(math.cos(a + f) * (r + 1.7 * size), (6 + f) * size, math.sin(a + f) * (r + 1.7 * size)), rgb(255, 156, 58))
				end
			end
		end
	end
	for _, r in Aul.round do
		if r.kind == "tower" then
			tower(r.x, r.z)
		elseif r.kind == "tree" then
			make("Cylinder", V(1, r.t * 2, r.t * 2), at(r.x, 0.5, r.z) * UP, STONE[2], M.Slate)
			tree(r.x, r.z, 1.15, true)
		else -- родник: каменная чаша
			make("Cylinder", V(1.6, 6.8, 6.8), at(r.x, 0.8, r.z) * UP, STONE[1], M.Slate)
			make("Cylinder", V(0.3, 5.6, 5.6), at(r.x, 1.6, r.z) * UP, rgb(96, 196, 224), M.Glass)
			make("Block", V(3.4, 5, 1.4), at(r.x, 2.5, r.z - 2.4), STONE[3], M.Brick)
			make("Block", V(4, 0.6, 2), at(r.x, 5.2, r.z - 2.4), CAP, M.Slate)
			make("Egg", V(0.7, 2.4, 0.7), at(r.x, 2.6, r.z - 1.3), rgb(200, 240, 255), M.Neon, 0.3)
		end
	end

	-- Цветы и кустики на траве, подальше от домов и дорог
	local random = Random.new(9107)
	for n = 1, 150 do
		local x, z = random:NextNumber(-92, 92), random:NextNumber(-80, 92)
		local inside = false
		for _, a in Edge.areas do
			inside = inside or (x > a[1] + 5 and x < a[2] - 5 and z > a[3] + 5 and z < a[4] - 5)
		end
		for _, h in Aul.houses do
			inside = inside and not (math.abs(x - h.x) < h.w / 2 + 1 and math.abs(z - h.z) < h.d / 2 + 1)
		end
		if inside then
			if n % 3 == 0 then
				for k = 0, 2 do
					make("Block", V(0.3, 0.9 + k * 0.2, 0.3), at(x + k * 0.35, 0.4, z + k % 2 * 0.3) * turn(0.15 * k, k, 0.12), rgb(104, 150, 74), M.Grass)
				end
			else
				local color = ({ rgb(250, 226, 110), rgb(246, 246, 255), rgb(206, 120, 190), rgb(240, 110, 90) })[n % 4 + 1]
				make("Egg", V(0.8, 0.3, 0.8), at(x, 0.35, z), color)
				make("Egg", V(0.35, 0.3, 0.35), at(x, 0.5, z), rgb(255, 196, 70))
			end
		end
	end

	-- Ущелье за центром: зелёный уступ, по нему бежит речка. Воду ставит AulLife.
	make("Block", V(49.8, 40, 71.8), at(0, -32, -50), ROCK[4], M.Slate)
	make("Block", V(50, 1, 72), at(0, -11.8, -50), rgb(104, 146, 88), M.Grass)
	for n, p in { { -19, -24 }, { 19, -30 }, { -20, -42 }, { 21, -76 }, { -19, -74 }, { 17, -44 } } do
		local tall = 7 + n % 3 * 2 -- ёлки
		make("Block", V(0.9, 2, 0.9), at(p[1], -10.6, p[2]), WOOD, M.Wood)
		for k = 0, 2 do
			local w = (5.4 - k * 1.5) * 0.8
			make("Block", V(w, tall * 0.26, w), at(p[1], -9.4 + (k + 0.4) * tall * 0.27, p[2]) * turn(0, k * 0.5 + n, 0), rgb(58 + k * 10, 112 + k * 12, 82), M.Grass)
		end
	end

	-- Горы вокруг: гранёные вершины, сверху снег. Со стороны камеры пусто.
	-- Треугольник из двух тонких клиньев: высота делит его на два прямоугольных.
	local function triangle(a: Vector3, b: Vector3, c: Vector3, color: Color3, material: Enum.Material)
		local ab, ac, bc = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
		if ab > ac and ab > bc then
			a, c = c, a
		elseif ac > ab and ac > bc then
			a, b = b, a
		end
		local right = (c - a):Cross(b - a).Unit
		local back = (c - b).Unit
		local up = back:Cross(right).Unit
		local tall = math.abs((b - a):Dot(up))
		make("Wedge", V(0.3, tall, math.abs((b - a):Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), color, material)
		make("Wedge", V(0.3, tall, math.abs((c - a):Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, material)
	end
	local function peak(x: number, z: number, wide: number, tall: number, seed: number, snow: number)
		local shift = random:NextNumber(-0.12, 0.12) * wide
		local top = V(x + shift, -60 + tall, z + shift)
		local cool = math.clamp((math.sqrt(x * x + z * z) - 150) / 130, 0, 0.7)
		local foot, line = {}, {}
		for k = 0, 5 do
			local a = (k + seed * 0.3) / 6 * PI * 2
			local far = wide * (0.85 + random:NextNumber() * 0.35)
			foot[k] = V(x + math.cos(a) * far, -60, z + math.sin(a) * far)
			line[k] = top:Lerp(foot[k], snow * (if k % 2 == 0 then 1.25 else 0.7)) -- снег зубцами
		end
		for k = 0, 5 do
			local n = (k + 1) % 6
			if (foot[k].Z + foot[n].Z) / 2 < z - wide * 0.55 then
				continue -- обратную сторону не видно
			end
			local color = ROCK[(k + seed) % #ROCK + 1]:Lerp(rgb(150, 162, 204), 0.2 + cool)
			triangle(line[k], line[n], foot[k], color, M.Slate)
			triangle(line[n], foot[n], foot[k], color, M.Slate)
			triangle(top, line[k], line[n], SNOW:Lerp(rgb(196, 208, 240), k % 2 * 0.4), M.Snow)
		end
	end
	for n = 0, 21 do
		local a = PI * 0.92 + n / 21 * PI * 1.16
		local far = 178 + n * 37 % 5 * 17
		peak(math.cos(a) * far * 1.12, math.sin(a) * far, 46 + n % 3 * 9, 92 + n * 29 % 6 * 12 + (if n % 5 == 2 then 34 else 0), n, 0.34)
		peak(math.cos(a + 0.07) * (far - 46) * 1.12, math.sin(a + 0.07) * (far - 46), 26 + n % 2 * 7, 50 + n * 13 % 5 * 6, n + 3, 0.12)
	end
	-- Долина внизу: голубая дымка до горизонта
	for x = -1, 1 do
		for z = -1, 1 do
			make("Block", V(700, 2, 700), at(x * 700, -62, z * 700), rgb(172, 194, 222))
		end
	end

	AulLife.build(kit, windows)
end)
