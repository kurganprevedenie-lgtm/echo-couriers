-- Комната сундука у каждой карты своя: предметы по бокам и сзади. Строится один раз, потом прячется.
-- Середину (|x| меньше 11) не занимаем: там сундук, питомец и концовки.
local M = Enum.Material
local rgb = Color3.fromRGB
local at, turn, V = CFrame.new, CFrame.Angles, Vector3.new
local pi = math.pi
local UP, FACE = turn(0, 0, pi / 2), turn(0, pi / 2, 0)

local PetDecor = {}

local function kit(folder: Instance, base: CFrame)
	local k = {}
	local function add(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, see: number?): Part
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape == "Egg" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		else
			p.Shape = (Enum.PartType :: any)[shape]
		end
		p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, base * place, color, material or M.SmoothPlastic, see or 0
		p.Parent = folder
		return p
	end
	function k.box(place, size, color, material: Enum.Material?) return add("Block", place, size, color, material) end
	function k.egg(place, size, color, material: Enum.Material?, see: number?) return add("Egg", place, size, color, material, see) end
	function k.up(x, y, z, h, d, color, material: Enum.Material?) return add("Cylinder", at(x, y, z) * UP, V(h, d, d), color, material) end
	function k.disc(place, d, color, material: Enum.Material?) return add("Cylinder", place * FACE, V(0.4, d, d), color, material) end
	function k.both(f: (number) -> ()) f(-1) f(1) end
	return k
end

local FLOOR = -1.1
local rooms: { [string]: (any) -> () } = {}

function rooms.dock(k)
	local steel, cyan, orange = rgb(110, 128, 176), rgb(90, 220, 255), rgb(255, 154, 53)
	k.both(function(s)
		for i = 0, 1 do -- баки с топливом
			k.up(s * (14 + i * 6), FLOOR + 4, 14 + i * 3, 8, 4.4, steel)
			k.egg(at(s * (14 + i * 6), FLOOR + 8, 14 + i * 3), V(4.4, 2.4, 4.4), rgb(236, 240, 250))
			k.up(s * (14 + i * 6), FLOOR + 5, 14 + i * 3, 0.7, 4.6, if i == 0 then cyan else orange, M.Neon)
		end
		k.box(at(s * 13, FLOOR + 1.3, 8) * turn(0, s * 0.3, 0), V(2.6, 2.6, 2.6), rgb(214, 160, 100))
		k.box(at(s * 13, FLOOR + 1.3, 8) * turn(0, s * 0.3, 0), V(0.5, 2.66, 2.66), cyan)
	end)
	k.disc(at(-15, 12.5, 25), 9, rgb(255, 150, 96)) -- планеты вдали
	k.box(at(-15, 12.5, 24.6) * turn(0, 0, 0.3), V(15, 0.8, 0.3), rgb(255, 214, 150))
	k.disc(at(16, 14, 25), 5, rgb(130, 220, 235))
end
function rooms.moscow(k)
	local snow, red, gold = rgb(246, 250, 255), rgb(196, 62, 60), rgb(255, 205, 90)
	k.both(function(s)
		for i = 0, 1 do -- терема с куполами
			local x, z, h = s * (14 + i * 6.5), 16 + i * 3, 9 - i * 2.4
			k.box(at(x, FLOOR + h / 2, z), V(4.6, h, 4.6), if i == 0 then red else rgb(232, 214, 180))
			k.box(at(x, FLOOR + h * 0.6, z - 2.35), V(1.2, 1.9, 0.1), rgb(255, 224, 140), M.Neon)
			k.up(x, FLOOR + h + 0.6, z, 1.4, 3, rgb(250, 240, 220))
			k.egg(at(x, FLOOR + h + 3, z), V(4.6, 4.8, 4.6), if (i + s) % 2 == 0 then rgb(70, 150, 140) else rgb(80, 110, 200))
			k.egg(at(x, FLOOR + h + 5.8, z), V(0.8, 2, 0.8), gold, M.Metal)
		end
		k.egg(at(s * 13, FLOOR, 9), V(7, 2.4, 5), snow) -- сугроб
		k.egg(at(s * 18.5, FLOOR, 11), V(8, 3, 6), snow)
	end)
	k.egg(at(-13, FLOOR + 1.6, 8), V(2.4, 2.2, 2.4), snow) -- снеговик
	k.egg(at(-13, FLOOR + 3.2, 8), V(1.7, 1.6, 1.7), snow)
	k.egg(at(-13, FLOOR + 3.2, 7), V(0.24, 0.24, 0.9), rgb(255, 140, 50))
	k.both(function(s) k.egg(at(-13 + s * 0.3, FLOOR + 3.5, 7.25), V(0.2, 0.22, 0.12), rgb(34, 34, 46)) end)
end
function rooms.garden(k)
	local leaf, stem = rgb(96, 180, 86), rgb(70, 140, 66)
	k.both(function(s)
		for i = 0, 2 do -- огромные цветы
			local x, z, h = s * (12.5 + i * 4.6), 10 + i * 4, 7 + i * 2.4
			k.up(x, FLOOR + h / 2, z, h, 0.6, stem)
			k.egg(at(x + s * 1, FLOOR + h * 0.45, z) * turn(0, 0, s * 0.5), V(2.6, 0.4, 1.2), leaf)
			local c = ({ rgb(255, 130, 175), rgb(255, 214, 100), rgb(170, 150, 255) })[i + 1]
			for j = 0, 5 do
				local a = j * pi / 3
				k.egg(at(x + math.cos(a) * 1.3, FLOOR + h + math.sin(a) * 1.3, z), V(1.7, 1.7, 0.6), c)
			end
			k.egg(at(x, FLOOR + h, z - 0.3), V(1.6, 1.6, 0.7), rgb(255, 240, 170))
		end
		k.egg(at(s * 19, FLOOR + 1, 20), V(12, 7, 6), leaf)
		k.egg(at(s * 27, FLOOR + 1, 21), V(12, 9, 6), stem)
	end)
end
function rooms.abyss(k)
	local coral, sand = { rgb(255, 120, 140), rgb(255, 180, 110), rgb(190, 120, 235) }, rgb(210, 190, 150)
	k.both(function(s)
		for i = 0, 2 do -- кораллы из веточек
			local x, z, c = s * (12.5 + i * 4.8), 9 + i * 4.5, coral[(i + s) % 3 + 1]
			for j = -2, 2 do
				k.egg(at(x + j * 0.9, FLOOR + 2.4 + (2 - math.abs(j)) * 0.9, z) * turn(0, 0, -j * 0.3), V(0.9, 5.4 - math.abs(j), 0.9), c)
				k.egg(at(x + j * 1.7, FLOOR + 5 + (2 - math.abs(j)) * 1.1, z), V(0.8, 0.8, 0.8), rgb(255, 236, 190), M.Neon)
			end
			k.egg(at(x, FLOOR, z), V(6, 1.6, 4), sand)
		end
		for i = 0, 3 do -- водоросли
			k.egg(at(s * (21 + i * 1.4), FLOOR + 5 + i % 2 * 2, 20) * turn(0, 0, (i % 2 - 0.5) * 0.3), V(0.9, 12, 0.5), rgb(60, 170, 120))
		end
	end)
	for i = 1, 9 do -- пузыри
		k.egg(at((i * 7.3 % 44) - 22, i * 2.3, 24 + i % 3), V(1, 1, 1) * (0.7 + i % 3 * 0.5), rgb(150, 236, 255), M.Glass, 0.45)
	end
end
function rooms.village(k)
	local hay, wood = rgb(236, 200, 104), rgb(150, 100, 64)
	k.both(function(s)
		for i = 0, 2 do -- стога
			k.box(at(s * (13 + i * 4.4), FLOOR + 1.6, 10 + i * 2) * turn(0, s * 0.2, 0), V(4, 3.2, 3), hay)
			k.box(at(s * (13 + i * 4.4), FLOOR + 1.6, 10 + i * 2) * turn(0, s * 0.2, 0), V(0.4, 3.3, 3.1), wood)
		end
		k.box(at(s * 15, FLOOR + 4.6, 11.2) * turn(0, s * -0.15, 0), V(4, 2.8, 3), hay)
		for i = -1, 2 do -- забор
			k.box(at(s * (18 + i * 3), FLOOR + 2, 20), V(1, 5, 0.4), wood)
		end
		k.box(at(s * 19.5, FLOOR + 2.6, 19.7), V(13, 0.7, 0.3), wood)
	end)
	k.disc(at(15.5, 12.5, 24), 7, rgb(255, 214, 110), M.Neon) -- закатное солнце
	k.both(function(s) -- подсолнухи
		k.up(s * 12.3, FLOOR + 4, 14, 8, 0.4, rgb(90, 150, 70))
		for j = 0, 7 do
			k.egg(at(s * 12.3 + math.cos(j * pi / 4) * 1.2, FLOOR + 8.3 + math.sin(j * pi / 4) * 1.2, 14), V(1.1, 1.1, 0.4), rgb(255, 200, 60))
		end
		k.egg(at(s * 12.3, FLOOR + 8.3, 13.7), V(1.7, 1.7, 0.6), rgb(110, 70, 46))
	end)
end
function rooms.kitchen(k)
	local cream, pink, choco = rgb(255, 246, 228), rgb(255, 140, 185), rgb(120, 74, 52)
	k.both(function(s)
		for i = 0, 1 do -- капкейки
			local x, z, d = s * (13.5 + i * 7), 10 + i * 6, 5 + i * 1.6
			k.up(x, FLOOR + 1.6, z, 3.2, d * 0.8, if i == 0 then rgb(110, 190, 220) else choco)
			for j = 0, 2 do k.egg(at(x, FLOOR + 3.6 + j * 1.3, z), V(d - j * 1.5, 2, d - j * 1.5), if j % 2 == 0 then pink else cream) end
			k.egg(at(x, FLOOR + 7.4, z), V(1.3, 1.3, 1.3), rgb(230, 50, 70))
		end
		for i = 0, 1 do -- леденцы
			local x, h = s * (17 + i * 6.5), 9 + i * 3
			k.up(x, FLOOR + h / 2, 21, h, 0.5, cream)
			k.disc(at(x, FLOOR + h, 21), 5, if i == 0 then rgb(255, 110, 130) else rgb(120, 210, 180))
			k.disc(at(x, FLOOR + h, 20.8), 3.4, cream)
			k.disc(at(x, FLOOR + h, 20.6), 1.8, if i == 0 then rgb(255, 110, 130) else rgb(120, 210, 180))
		end
	end)
end
function rooms.attic(k)
	local cream, colors = rgb(250, 232, 196), { rgb(214, 84, 78), rgb(80, 165, 160), rgb(244, 196, 100) }
	local function cube(x, y, z, d, c, a)
		k.box(at(x, y, z) * turn(0, a, 0), V(d, d, d), c)
		k.box(at(x, y, z) * turn(0, a, 0), V(d * 0.7, d * 0.7, d + 0.1), cream)
		k.disc(at(x, y, z) * turn(0, a, 0) * at(0, 0, -d / 2 + 0.1), d * 0.44, c)
	end
	k.both(function(s)
		cube(s * 13, FLOOR + 1.8, 10, 3.6, colors[1], s * 0.3)
		cube(s * 17.4, FLOOR + 1.8, 11.5, 3.6, colors[2], s * -0.2)
		cube(s * 15, FLOOR + 5.2, 10.8, 3.2, colors[3], s * 0.1)
		k.box(at(s * 21, FLOOR + 4, 19), V(7, 1.8, 5), rgb(110, 74, 116)) -- книги
		k.box(at(s * 21.4, FLOOR + 2.2, 19), V(7.6, 1.8, 5.4), colors[2])
		k.box(at(s * 20.8, FLOOR + 0.5, 19), V(8, 1.7, 5.6), colors[1])
	end)
	k.disc(at(-14, 12.5, 25), 10, rgb(156, 110, 82)) -- круглое окно с месяцем
	k.disc(at(-14, 12.5, 24.7), 8.8, rgb(34, 48, 100))
	k.disc(at(-13, 13.6, 24.4), 3.8, rgb(220, 232, 255), M.Neon)
	k.disc(at(-12, 14.2, 24.1), 3.3, rgb(34, 48, 100))
	for i = -6, 6 do -- гирлянда
		k.egg(at(i * 3.4, 13.4 + (i / 6) ^ 2 * 3, 26), V(0.8, 1.1, 0.8), ({ rgb(255, 216, 140), rgb(240, 130, 110), rgb(130, 200, 190) })[i % 3 + 1], M.Neon)
	end
end
function rooms.iceport(k)
	local ice, snow, red = rgb(150, 216, 242), rgb(240, 247, 255), rgb(222, 84, 76)
	k.both(function(s)
		for i = 0, 2 do -- ледяные глыбы
			k.box(at(s * (13.5 + i * 3.6), FLOOR + 2.6 + i * 1.2, 13 + i * 3) * turn(0.05, i + 0.4, s * 0.12), V(3.2, 6 + i * 2.6, 3.2), if i % 2 == 0 then ice else rgb(196, 236, 252))
		end
		k.egg(at(s * 16, FLOOR + 0.4, 9), V(9, 3, 5), snow)
		k.up(s * 13.2, FLOOR + 1.5, 7, 3, 2.4, if s < 0 then red else rgb(66, 160, 170)) -- бочки
		k.up(s * 13.2, FLOOR + 3.1, 7, 0.3, 2.2, snow)
	end)
	for i = 0, 3 do k.up(-20, FLOOR + 1.6 + i * 3, 21, 3, 5.4 - i * 0.7, if i % 2 == 0 then red else snow) end -- маяк
	k.up(-20, FLOOR + 14.4, 21, 2, 2.4, rgb(255, 222, 150), M.Neon)
	k.egg(at(-20, FLOOR + 16, 21), V(3.8, 2, 3.8), red)
	for i = -6, 6 do -- сияние
		k.box(at(i * 3.4 + 4, 14.5 + math.sin(i * 0.8) * 1.6, 27), V(2.4, 4.4, 0.3), ({ rgb(110, 240, 190), rgb(90, 200, 240), rgb(170, 130, 240) })[i % 3 + 1], M.Neon)
	end
end
function rooms.volcano(k)
	local rock, lava, leaf = rgb(96, 80, 94), rgb(255, 116, 44), rgb(74, 156, 90)
	k.both(function(s)
		for i = 0, 4 do -- два вулкана
			k.up(s * 19, FLOOR + 1 + i * 2, 21, 2.1, 13 - i * 2.2, if i % 2 == 0 then rock else rgb(112, 92, 102))
		end
		k.up(s * 19, FLOOR + 11.2, 21, 0.5, 3.2, lava, M.Neon)
		for j = 0, 3 do k.egg(at(s * (19 - s * j * 0.4), FLOOR + 10 - j * 2.2, 18.6 - j * 1.1), V(1.3, 2.8, 1), if j % 2 == 0 then lava else rgb(255, 170, 70), M.Neon) end
		k.up(s * 13, FLOOR + 3.6, 12, 7.2, 1, rgb(160, 110, 74)) -- пальмы
		for j = 0, 6 do k.egg(at(s * 13, FLOOR + 7.3, 12) * turn(0, j * 0.9, 0) * turn(-0.4, 0, 0) * at(0, 0.1, -2), V(1.3, 0.3, 4.4), if j % 2 == 0 then leaf else rgb(108, 190, 104)) end
		for j = 0, 2 do k.egg(at(s * (12.6 + j * 1.6), FLOOR + 0.7, 8.4 + j % 2), V(1.7, 1.5, 1.7), if j == 1 then rgb(250, 190, 80) else rgb(122, 82, 56)) end -- кокосы
	end)
	k.disc(at(0, 14.5, 28), 8, rgb(255, 190, 110), M.Neon) -- закат
end
function rooms.airport(k)
	local white, blue, red, yellow = rgb(250, 250, 252), rgb(84, 156, 232), rgb(232, 88, 80), rgb(255, 208, 84)
	k.both(function(s)
		k.up(s * 19, FLOOR + 5, 21, 11, 4, white) -- башни диспетчеров
		for i = 0, 2 do k.up(s * 19, FLOOR + 2 + i * 3, 21, 1, 4.2, if i % 2 == 0 then red else yellow) end
		k.up(s * 19, FLOOR + 12, 21, 3.4, 6.6, rgb(160, 226, 250), M.Neon)
		k.egg(at(s * 19, FLOOR + 14.4, 21), V(8, 3.6, 8), if s < 0 then red else blue)
		for i, c in { red, yellow, blue } do -- чемоданы
			k.box(at(s * (13 + i % 2), FLOOR + 1 + (i - 1) * 1.7, 11.5) * turn(0, i * 0.3, 0), V(4 - i * 0.5, 1.6, 2), c)
			k.box(at(s * (13 + i % 2), FLOOR + 1 + (i - 1) * 1.7, 11.5) * turn(0, i * 0.3, 0), V(4.1 - i * 0.5, 0.3, 2.1), white)
		end
		for i = -1, 1 do k.egg(at(s * 9 + i * 2.2, 15.5 - math.abs(i) * 0.6, 27), V(4, 2.8, 1.6), white) end
	end)
	k.egg(at(0, 13, 28), V(12, 3.4, 3), rgb(120, 190, 240)) -- самолёт-птица вдали
	k.egg(at(-1, 13, 26.6) * turn(0, 0, 0.12), V(3, 1, 7), blue)
	k.egg(at(-5.4, 14.8, 28) * turn(0, 0, 0.5), V(1.4, 3.6, 1), red)
	k.egg(at(6.4, 12.8, 28), V(2.4, 1, 1.4), rgb(255, 154, 72))
end
function rooms.lunapark(k)
	local red, cream, violet, yellow = rgb(240, 92, 110), rgb(255, 246, 232), rgb(120, 88, 200), rgb(255, 212, 92)
	k.both(function(s)
		for i = -3, 3 do k.box(at(s * 19 + i * 1.6, FLOOR + 3.6, 19 + math.abs(i) * 0.5), V(1.62, 7.4, 0.5), if i % 2 == 0 then red else cream) end -- шатры
		for i = 0, 4 do k.up(s * 19, FLOOR + 7.8 + i * 1.1, 21, 1.15, 13 - i * 2.8, if i % 2 == 0 then cream else (if s < 0 then red else violet)) end
		k.up(s * 13, FLOOR + 0.8, 11.5, 1.6, 3.8, if s < 0 then violet else red) -- тумбы с шариками
		k.up(s * 13, FLOOR + 1.7, 11.5, 0.3, 4.2, yellow)
		for i = 0, 2 do
			k.egg(at(s * (12 + i), FLOOR + 6 + i % 2 * 1.4, 11.5), V(1.7, 2.1, 1.7), ({ yellow, rgb(110, 224, 196), rgb(255, 146, 196) })[i + 1])
			k.box(at(s * (12 + i), FLOOR + 3.4 + i % 2 * 1.4, 11.5), V(0.08, 3.4, 0.08), cream)
		end
	end)
	for i = 0, 11 do -- колесо обозрения вдали
		local a = i * pi / 6
		k.egg(at(math.cos(a) * 6.4, 14 + math.sin(a) * 6.4, 28), V(1.7, 1.7, 1), ({ red, yellow, rgb(110, 224, 196), rgb(96, 150, 240) })[i % 4 + 1], M.Neon)
	end
	k.disc(at(0, 14, 28.4), 6, rgb(255, 238, 180), M.Neon)
end
function rooms.gold(k)
	local gold, deep = rgb(255, 205, 80), rgb(224, 150, 50)
	k.both(function(s)
		k.up(s * 14, FLOOR + 6, 15, 12, 2.6, gold, M.Metal) -- колонны
		k.up(s * 14, FLOOR + 0.6, 15, 1.2, 4, deep, M.Metal)
		k.up(s * 14, FLOOR + 12.4, 15, 1.2, 4, deep, M.Metal)
		for i = 0, 15 do -- горы монет
			k.egg(at(s * (15.5 + i * 0.73 % 5), FLOOR + 0.4 + (i // 6) * 0.7, 8 + i * 1.37 % 4) * turn(0.2, i, 0.2), V(1.9, 0.4, 1.9), if i % 3 == 0 then deep else gold, M.Metal)
		end
		k.egg(at(s * 17.5, FLOOR + 2.6, 10), V(1.6, 1.9, 1.6), if s < 0 then rgb(255, 70, 110) else rgb(90, 200, 255), M.Neon)
	end)
end

-- Папка с предметами карты. id: номер сундука.
function PetDecor.new(id: string, base: CFrame): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local build = rooms[id]
	if build then
		build(kit(folder, base))
	end
	return folder
end
PetDecor.rooms = rooms

return PetDecor
