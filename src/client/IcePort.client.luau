-- Вид карты «Ледяной порт»: снег, лёд, канал с водой, мосты, маяк, склады и ледокол. Всё из простых деталей.
-- Только внешний вид: стены, лёд и расписание ледокола в src/shared/IcePort.luau, поэтому картинка и удары совпадают.
-- Работает, только когда выбрана карта "iceport". Карта меняется на ходу: Main ставит миру атрибут Level.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Port = require(Shared:WaitForChild("IcePort"))
local Level = require(Shared:WaitForChild("Level")) :: any
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local MapLight = require(script.Parent:WaitForChild("MapLight"))

local M = Enum.Material
local rgb, V, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local UP = turn(0, 0, pi / 2)
local SNOW, SHADE, ICE, WATER = rgb(188, 204, 230), rgb(170, 188, 218), rgb(112, 196, 228), rgb(30, 78, 120)
local CAP = rgb(232, 240, 250) -- снег на крышах светлее снега на земле
local ROAD, STONE, DARK = rgb(112, 126, 160), rgb(104, 116, 146), rgb(52, 62, 92)
local RED, YELLOW, TEAL, WHITE = rgb(222, 84, 76), rgb(255, 200, 84), rgb(66, 160, 170), rgb(250, 252, 255)
local WOOD, LAMP = rgb(158, 112, 82), rgb(255, 220, 140)
local random = Random.new(4)

-- Полярный вечер: розовое небо, холодный мягкий свет.
MapLight.add("iceport", {
	ClockTime = 6.4,
	Brightness = 2.2,
	Ambient = rgb(150, 160, 196),
	OutdoorAmbient = rgb(160, 170, 204),
})

local port = Instance.new("Folder")
port.Name = "IcePort"
local count = 0

local function add(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?, see: number?): Part
	local p = Instance.new("Part")
	if shape == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif shape == "Wedge" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Parent = p
	else
		p.Shape = (Enum.PartType :: any)[shape]
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, place, color, material or M.SmoothPlastic, see or 0
	p.CastShadow = size.Y > 1 and size.Magnitude > 5 and material ~= M.Neon
	p.Parent = port
	count += 1
	if count % 400 == 0 then
		task.wait() -- строим частями, чтобы игра не замирала
	end
	return p
end
local function box(x, y, z, w, h, d, color, material: Enum.Material?, yaw: number?): Part
	return add("Block", at(x, y, z) * turn(0, yaw or 0, 0), V(w, h, d), color, material)
end
local function up(x, y0, z, h, d, color, material: Enum.Material?): Part
	return add("Cylinder", at(x, y0 + h / 2, z) * UP, V(h, d, d), color, material)
end
local function egg(x, y, z, w, h, d, color, material: Enum.Material?): Part
	return add("Egg", at(x, y, z), V(w, h, d), color, material)
end

-- Земля -------------------------------------------------------------------------
local function ground()
	box(0, -0.5, -72, 270, 1, 126, SNOW, M.Snow)
	box(0, -0.5, 72, 270, 1, 126, SNOW, M.Snow)
	box(0, -1.4, 0, 270, 1, 22, WATER)
	-- Набережная из камня по обе стороны канала
	for _, s in { -1, 1 } do
		box(0, 0.06, s * 15.5, 264, 0.12, 9, ROAD, M.Cobblestone)
	end
	-- Расчищенные дороги: по краям порта и между домами
	for _, s in { -1, 1 } do
		box(0, 0.03, s * 121.5, 240, 0.08, 12, ROAD, M.Cobblestone)
		box(0, 0.045, s * 80, 252, 0.08, 9, ROAD, M.Cobblestone)
		for _, x in { -122, -29.5, 29.5, 122 } do
			box(x, 0.02, s * 72, 10, 0.07, 100, ROAD, M.Cobblestone)
		end
	end
	-- Каток и наледи: тёмный край, светлая середина и белые росчерки
	for i, o in Port.ice do
		local lift = i * 0.004
		local function plate(k: number, y: number, color: Color3, material: Enum.Material)
			add("Egg", at(o.x, y + lift, o.z), V(o.rx * 2 * k, 0.12, o.rz * 2 * k), color, material)
		end
		plate(1, 0.1, rgb(70, 146, 198), M.SmoothPlastic)
		plate(0.93, 0.13, ICE, M.Ice)
		for j = 1, 7 do
			local a, r = j * 2.4, 0.2 + j * 0.085
			add("Egg", at(o.x + math.cos(a) * o.rx * r, 0.2 + lift, o.z + math.sin(a) * o.rz * r) * turn(0, a * 1.7, 0), V(0.3, 0.06, 3 + j % 3 * 1.6), WHITE)
		end
	end
	-- Старт и точки доставки видны и без этого, но сугробы у забора делают край понятным
	for i = -10, 10 do
		for _, s in { -1, 1 } do
			egg(i * 13 + s, 0.6, s * 136, 15, 5 + i % 3, 8, if i % 2 == 0 then SNOW else SHADE)
			egg(s * 136, 0.6, i * 13 - s, 8, 5 + i % 3, 15, if i % 2 == 0 then SNOW else SHADE)
		end
	end
	-- Низкий забор по краю: красно-белый, как полосатый буй
	for _, s in { -1, 1 } do
		for i = -11, 11 do
			local c = if i % 2 == 0 then RED else WHITE
			box(i * 11.6, 1.1, s * 133, 11.6, 2.2, 1.6, c)
			box(s * 133, 1.1, i * 11.6, 1.6, 2.2, 11.6, c)
		end
	end
end

-- Канал: льдины у стенок, мосты и проход ледокола ---------------------------------
local function canal()
	for _, w in Port.walls do
		if w.z == 0 and w.d == 20 then
			-- Полынья ниже берега, бортик показывает, где край
			box(w.x, -0.2, 0, w.w, 0.5, 20, WATER)
			box(w.x, -0.05, 0, w.w - 3, 0.5, 15, rgb(44, 112, 154))
			for _, s in { -1, 1 } do
				box(w.x, 0.5, s * 9.6, w.w, 1, 0.8, STONE, M.Concrete)
				box(w.x, 1.05, s * 9.6, w.w, 0.14, 0.9, SNOW)
				local edge = w.x + s * (w.w / 2 - 0.4)
				if math.abs(edge) > 20 and math.abs(edge) < 110 then
					box(edge, 0.5, 0, 0.8, 1, 20, STONE, M.Concrete)
				elseif math.abs(edge) < 20 then -- у прохода бортика нет: здесь плывёт ледокол
					box(edge, 0.1, 0, 0.8, 0.12, 18, YELLOW)
				end
			end
			for i = 1, math.floor(w.w / 6) do -- льдины
				local x, z, d = w.x - w.w / 2 + i * 5.6, random:NextNumber(-6, 6), random:NextNumber(2.5, 4.5)
				if x < w.x + w.w / 2 - 3 then
					egg(x, 0.24, z, d * 1.4, 0.6, d, WHITE)
					egg(x + 0.2, 0.14, z + 0.3, d * 1.6, 0.5, d * 1.2, rgb(176, 222, 242))
				end
			end
		end
	end
	-- Мосты по краям: доски, перила и красные столбики
	for _, s in { -1, 1 } do
		for i = -5, 5 do
			box(s * 96, 0.05, i * 2, 20, 0.12, 1.86, if i % 2 == 0 then WOOD else rgb(176, 128, 94), M.WoodPlanks)
		end
		for _, side in { -1, 1 } do
			box(s * 96 + side * 10.3, 1.7, 0, 0.5, 0.4, 21, RED)
			for i = -1, 1 do
				up(s * 96 + side * 10.3, 0, i * 9.6, 2.6, 0.9, WHITE)
				egg(s * 96 + side * 10.3, 2.8, i * 9.6, 1.1, 0.7, 1.1, SNOW)
			end
		end
	end
	-- Проход посередине: лёд, по нему ходит ледокол. Полосы по краям берега: здесь ждать.
	box(0, 0.02, 0, 28, 0.1, 21, rgb(126, 196, 230), M.Ice)
	for i = -3, 3 do
		add("Egg", at(i * 3.6, 0.1, math.sin(i * 2) * 6) * turn(0, i, 0), V(0.3, 0.06, 4), WHITE)
	end
	for _, s in { -1, 1 } do
		for i = -6, 6 do
			box(i * 2.1, 0.16, s * 11.6, 1.05, 0.08, 1.2, YELLOW)
		end
	end
end

-- Дома. Крыша со снегом в своей стене, вывески смотрят на камеру (к +Z) -----------------
local function snowRoof(x, y, z, w, d, color)
	box(x, y + 0.4, z, w + 1, 0.8, d + 1, color)
	for i = 1, math.floor(w / 4) do -- доски крыши
		box(x - w / 2 + i * 4 - 1, y + 0.84, z, 0.3, 0.14, d + 1, color:Lerp(Color3.new(), 0.18))
	end
	for i = -1, 1 do
		egg(x + i * w * 0.3, y + 0.8, z - d * 0.2 + i * d * 0.06, w * 0.36, 1.7, d * 0.5, CAP)
	end
	for i = 0, math.floor(w / 3) do -- сосульки
		egg(x - w / 2 + 1 + i * 3, y - 0.2 - i % 3 * 0.2, z + d / 2 + 0.3, 0.5, 1.4 + i % 3 * 0.5, 0.5, rgb(190, 232, 250))
	end
end
local function windows(x, y, z, w, n)
	for i = 1, n do
		local wx = x - w / 2 + (i - 0.5) * w / n
		box(wx, y, z + 0.1, 2.6, 2.4, 0.3, WHITE)
		box(wx, y, z + 0.22, 2, 1.8, 0.3, LAMP, M.Neon)
	end
end
local function wallOf(i: number)
	local w = Port.walls[8 + i]
	return w.x, w.z, w.w, w.d
end
local function container(x, y, z, w, d, color)
	box(x, y + 1.6, z, w, 3.2, d, color)
	for i = 1, math.floor(w / 1.6) do
		box(x - w / 2 + i * 1.6 - 0.6, y + 1.6, z, 0.3, 2.7, d + 0.2, color:Lerp(Color3.new(), 0.14))
	end
end
local function fishSign(x, y, z, k, color)
	egg(x, y, z, 3.4 * k, 1.8 * k, 0.4, color)
	add("Egg", at(x + 1.9 * k, y + 0.5 * k, z) * turn(0, 0, 0.7), V(1.5 * k, 0.7 * k, 0.35), color)
	add("Egg", at(x + 1.9 * k, y - 0.5 * k, z) * turn(0, 0, -0.7), V(1.5 * k, 0.7 * k, 0.35), color)
	egg(x - 1 * k, y + 0.2 * k, z + 0.2, 0.4 * k, 0.4 * k, 0.2, DARK)
end

local beam: { Part } = {}
local function houses()
	-- Маяк: главное место порта, виден отовсюду
	local x, z = wallOf(1)
	box(x, 1.5, z, 18, 3, 18, STONE, M.Cobblestone)
	box(x, 3.2, z, 18.6, 0.6, 18.6, SNOW)
	for i = 0, 4 do
		up(x, 3.3 + i * 3.4, z, 3.4, 11.4 - i * 1.1, if i % 2 == 0 then RED else WHITE)
	end
	up(x, 20.2, z, 0.8, 9.6, DARK)
	up(x, 21, z, 3, 4.6, LAMP, M.Neon)
	up(x, 24, z, 0.8, 7, RED)
	egg(x, 25, z, 6.4, 3, 6.4, RED)
	egg(x, 26.4, z, 3.6, 1.2, 3.6, SNOW)
	box(x, 5.2, z + 5.8, 2.6, 4, 0.6, WOOD, M.Wood)
	for i = 1, 2 do -- лучи: короткие и прозрачные, дорогу не закрывают
		beam[i] = add("Wedge", at(x, 22.5, z), V(2.6, 0.2, 26), rgb(255, 240, 190), M.Neon, 0.82)
		beam[i].CastShadow = false
	end

	-- Склад льда: синий ангар с голубыми кубами
	local w, d
	x, z, w, d = wallOf(2)
	box(x, 3.5, z, w, 7, d, rgb(88, 132, 188))
	snowRoof(x, 7, z, w, d, rgb(58, 92, 146))
	box(x, 3, z + d / 2 + 0.1, 14, 6, 0.4, rgb(64, 100, 152))
	for i = -1, 1 do
		box(x + i * 4.4, 1.5, z + d / 2 - 0.4, 3, 3, 1.6, rgb(170, 230, 250), M.Ice)
	end
	box(x, 8.6, z + d / 2 - 1, 3, 3, 3, rgb(186, 238, 252), M.Ice, 0.5)

	-- Рыбный рынок: полосатый навес, прилавки и большая рыба на крыше
	x, z, w, d = wallOf(3)
	box(x, 3, z - 2, w, 6, d - 4, rgb(240, 214, 176))
	snowRoof(x, 6, z - 2, w, d - 4, rgb(214, 128, 82))
	for i = 0, 8 do
		add("Block", at(x - w / 2 + 2 + i * 4, 5, z + d / 2 - 2.4) * turn(0.35, 0, 0), V(4, 0.4, 5.4), if i % 2 == 0 then RED else WHITE)
	end
	for i = -1, 1 do
		box(x + i * 11, 1.1, z + d / 2 - 1.6, 8, 2.2, 2.6, WOOD, M.Wood)
		for j = -1, 1 do
			fishSign(x + i * 11 + j * 2.4, 2.5, z + d / 2 - 1.5, 0.55, ({ rgb(120, 190, 230), rgb(255, 160, 120), rgb(180, 200, 220) })[j + 2])
		end
	end
	fishSign(x, 9.8, z, 3, rgb(90, 176, 214))

	-- Верфь: лодка на подпорках внутри навеса
	x, z, w, d = wallOf(4)
	box(x, 2.6, z - 3, w, 5.2, d - 6, TEAL)
	snowRoof(x, 5.2, z - 3, w, d - 6, rgb(44, 118, 128))
	egg(x, 2.8, z + d / 2 - 2.6, 26, 3.6, 5, RED)
	egg(x, 3.8, z + d / 2 - 2.6, 24, 2.4, 4.2, WHITE)
	box(x + 3, 5, z + d / 2 - 2.8, 7, 2.4, 3, WHITE)
	box(x + 3, 6.3, z + d / 2 - 2.8, 7.6, 0.5, 3.5, YELLOW)

	-- Ледяная гостиница: купола-иглу
	x, z, w, d = wallOf(5)
	box(x, 0.8, z, w, 1.6, d, rgb(186, 214, 236))
	for i = -1, 1 do
		local r = if i == 0 then 16 else 12.5
		egg(x + i * 13.6, 1.4, z - 1, r, r * 0.95, r, if i == 0 then WHITE else rgb(222, 238, 250), M.Ice)
		egg(x + i * 13.6, 1.9, z + r / 2 - 1.6, 5, 5.4, 4, rgb(196, 226, 244))
		egg(x + i * 13.6, 1.9, z + r / 2 - 0.1, 3, 3.8, 1.6, LAMP, M.Neon)
	end

	-- Почта: оранжевый домик с конвертом
	x, z, w, d = wallOf(6)
	box(x, 3.5, z, w, 7, d, rgb(238, 150, 88))
	snowRoof(x, 7, z, w, d, rgb(206, 104, 60))
	windows(x, 3.4, z + d / 2, w, 4)
	box(x, 9.8, z + d / 2 - 2, 8, 5, 0.6, WHITE)
	add("Block", at(x - 2, 10.8, z + d / 2 - 1.6) * turn(0, 0, -0.6), V(4.8, 0.4, 0.4), RED)
	add("Block", at(x + 2, 10.8, z + d / 2 - 1.6) * turn(0, 0, 0.6), V(4.8, 0.4, 0.4), RED)

	-- Мастерская саней
	x, z, w, d = wallOf(7)
	box(x, 3.4, z, w, 6.8, d, rgb(176, 96, 96))
	snowRoof(x, 6.8, z, w, d, rgb(128, 66, 78))
	windows(x, 3.4, z + d / 2, w, 6)
	up(x - 12, 7, z - 4, 5, 3, rgb(130, 90, 90), M.Brick)
	egg(x - 12, 12.2, z - 4, 3.4, 1.2, 3.4, SNOW)

	-- Контейнеры лесенкой
	x, z, w, d = wallOf(8)
	local colors = { RED, TEAL, YELLOW, rgb(96, 132, 200), rgb(238, 150, 88) }
	for i = 0, 3 do
		container(x - w / 2 + 5.5 + i * 11, 0, z, 10.6, d, colors[i + 1])
	end
	for i = 0, 2 do
		container(x - w / 2 + 11 + i * 11, 3.2, z, 10.6, d - 3, colors[(i + 2) % 5 + 1])
	end
	container(x, 6.4, z, 10.6, d - 6, colors[5])
	box(x, 9.75, z, 11, 0.3, d - 5.6, SNOW)

	-- Столовая: красная крыша, чашка с паром
	x, z, w, d = wallOf(9)
	box(x, 3.4, z, w, 6.8, d, rgb(250, 226, 190))
	snowRoof(x, 6.8, z, w, d, rgb(196, 74, 72))
	windows(x, 3.4, z + d / 2, w, 7)
	up(x, 8, z + 3, 4, 5.4, RED)
	up(x, 12, z + 3, 0.2, 4.6, rgb(120, 74, 54))
	egg(x + 3.4, 10, z + 3, 2.4, 2.6, 0.8, RED)

	-- Домик смотрителя с флажками
	x, z, w, d = wallOf(10)
	box(x, 2.8, z, w, 5.6, d, rgb(110, 150, 200))
	snowRoof(x, 5.6, z, w, d, rgb(96, 84, 160))
	windows(x, 2.8, z + d / 2, w, 5)
	up(x, 6, z, 8, 0.5, WHITE)
	box(x + 2.4, 12.6, z, 4.4, 2.6, 0.2, RED)
end

-- Мелочи у стен: бочки, ящики, ёлки, причальные тумбы, гирлянды фонарей ------------------
local function corner(x, z)
	for _, r in Level.routesOf("iceport") do
		for _, p in { { r.sx, r.sz }, { r.gx, r.gz }, { r.cx, r.cz } } do
			if (p[1] - x) ^ 2 + (p[2] - z) ^ 2 < 150 then
				return false
			end
		end
	end
	return true
end
local lamps: { Part } = {}
local function details()
	for _, s in { -1, 1 } do
		-- Огни прохода: загораются за секунду до ледокола
		for _, x in { -13, 13 } do
			up(x + math.sign(x) * 1.6, 0, s * 9.6, 4.6, 0.7, DARK)
			table.insert(lamps, egg(x + math.sign(x) * 1.6, 5.4, s * 9.6, 2, 2, 2, rgb(110, 60, 66)))
		end
		for i = -5, 5 do -- тумбы на набережной, прямо на бортике
			if math.abs(i) > 1 and math.abs(i) ~= 5 then
				up(i * 17.4, 1, s * 9.6, 0.9, 1.6, RED)
			end
		end
	end
	for i, w in Port.walls do
		if i > 8 then
			for k, side in { -1, 1 } do
				local x, z = w.x + side * (w.w / 2 - 0.6), w.z + w.d / 2 + 0.6
				if corner(x, z) then
					if (i + k) % 3 == 0 then
						up(x, 0, z, 2.2, 1.7, TEAL)
						up(x, 2.2, z, 0.2, 1.5, SNOW)
					elseif (i + k) % 3 == 1 then
						box(x, 0.9, z, 1.8, 1.8, 1.8, WOOD, M.WoodPlanks, 0.2)
						box(x, 1.9, z, 1.8, 0.2, 1.8, SNOW, nil, 0.2)
					else
						egg(x, 0.8, z, 2.4, 1.8, 2, SNOW) -- снежок
					end
				end
			end
		end
	end
	-- Ёлки за забором и айсберги в море
	for i = 1, 26 do
		local a = i / 26 * pi * 2 + 0.1
		local x, z = math.cos(a), math.sin(a)
		local k = 148 / math.max(math.abs(x), math.abs(z))
		x, z = x * k, z * k
		if math.abs(z) < 24 then
			continue
		end
		if i % 3 == 0 then
			egg(x, 3, z, 15, 17, 13, rgb(196, 226, 244), M.Ice)
			egg(x + 5, 2, z + 2, 10, 11, 10, WHITE)
		else
			up(x, 0, z, 3, 1.4, WOOD, M.Wood)
			for j = 0, 2 do
				egg(x, 4 + j * 3, z, 8.4 - j * 2.2, 5, 8.4 - j * 2.2, rgb(54, 122, 108))
				egg(x, 5.4 + j * 3, z, 6.2 - j * 1.8, 2.6, 6.2 - j * 1.8, SNOW)
			end
		end
	end
	box(0, -2.2, 0, 700, 1, 700, rgb(58, 118, 160)) -- море вокруг
end

-- Ледокол: нос смотрит туда, куда плывёт (к проходу), длина и ширина как у движущейся стены ------------
type Piece = { part: Part, rest: CFrame }
local ship: { Piece } = {}
local function buildShip()
	local first = port:GetChildren()
	local seen = {}
	for _, p in first do
		seen[p] = true
	end
	local L, W = Port.SHIP.length, Port.SHIP.width
	box(-2, 1.6, 0, L - 8, 3.6, W - 1, RED)
	box(-2, 3.7, 0, L - 7, 0.7, W, WHITE)
	egg(L / 2 - 6, 1.7, 0, 12, 4.4, W - 1, RED) -- нос
	egg(L / 2 - 6, 3.6, 0, 12, 1, W, WHITE)
	box(-4, 6, 0, 13, 4, W - 4, WHITE)
	box(-4, 6.6, 0, 13.2, 1.3, W - 3.8, rgb(120, 220, 250), M.Neon)
	box(-4, 8.3, 0, 14, 0.7, W - 3, YELLOW)
	up(-7, 8.6, 0, 3.6, 3.4, RED)
	up(-7, 11, 0, 0.9, 3.6, DARK)
	up(0.4, 8.6, 0, 5, 0.4, WHITE)
	egg(0.4, 14, 0, 1.2, 1.2, 1.2, LAMP, M.Neon)
	for _, s in { -1, 1 } do -- весёлое лицо на рубке: малышам не страшно
		egg(2.7, 6.7, s * 2.4, 0.5, 2, 1.7, WHITE)
		egg(3, 6.6, s * 2.3, 0.4, 1.2, 1, DARK)
		for i = -1, 1 do
			add("Cylinder", at(-4 + i * 5, 2.6, s * (W / 2 - 0.45)) * turn(0, pi / 2, 0), V(0.5, 1.5, 1.5), YELLOW)
		end
	end
	for i = -1, 1 do
		egg(L / 2 - 1.2 - math.abs(i) * 0.8, 0.5, i * 4.6, 3, 1.2, 3.4, WHITE) -- пена у носа
	end
	for _, p in port:GetChildren() do
		if not seen[p] and p:IsA("Part") then
			table.insert(ship, { part = p, rest = p.CFrame })
		end
	end
end

-- Кадр: ледокол стоит там же, где его твёрдая стена, лампы горят по расписанию, луч маяка кружится.
local lit = false
local clock = 0
local function step(dt: number)
	clock += dt
	local wall = Level.moving[1]
	if wall and ship[1] then
		local parts, frames = {}, {}
		local base = at(wall.x, math.sin(clock * 1.6) * 0.12, wall.z) * turn(0, 0, math.sin(clock * 1.1) * 0.015)
		for i, piece in ship do
			parts[i], frames[i] = piece.part, base * piece.rest
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local want = Port.warning(Level.clock or 0) and (clock * 3 % 1 < 0.6)
	if want ~= lit then
		lit = want
		for _, p in lamps do
			p.Color = if lit then rgb(255, 170, 60) else rgb(110, 60, 66)
			p.Material = if lit then M.Neon else M.SmoothPlastic
		end
	end
	for i, p in beam do
		p.CFrame = at(0, 22.5, -62) * turn(0, clock * 0.5 + i * pi, 0) * at(0, 0, -15)
	end
end

-- Собираем один раз, при первом заходе на карту, потом только прячем и показываем.
local built, moving = false, nil
local function refresh()
	local here = Level.id == "iceport"
	port.Parent = if here then workspace else nil
	if here and not built then
		built = true
		task.spawn(function()
			ground()
			canal()
			buildShip()
			houses()
			details()
		end)
	end
	if here and not moving then
		moving = RunService.RenderStepped:Connect(step)
	elseif not here and moving then
		(moving :: any):Disconnect()
		moving = nil
	end
end

-- Коробки стен и старый пол не видны: вместо них дома и снег.
local function hide(child: Instance)
	if Level.id == "iceport" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
for _, child in world:GetChildren() do
	hide(child)
end
