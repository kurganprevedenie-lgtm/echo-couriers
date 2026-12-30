-- Вид карты «Шахта самоцветов» (klarik9107): мастерские с кристаллами, круглые скалы, геоды, своды и подземная река.
-- Только внешний вид: стены и маршруты в src/shared/Mine.luau. Всё, что движется, в MineLife.luau.
-- Работает, только когда выбрана карта "mine".
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("MineData")) :: any
local Mine = require(Shared:WaitForChild("Mine")) :: any
local MapKit = require(script.Parent:WaitForChild("MapKit"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))
local MineLife = require(script.Parent:WaitForChild("MineLife"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local PI = math.pi

-- Под землёй темно, но дорогу и эхо должно быть видно всегда.
MapLight.add("mine", {
	ClockTime = 0,
	Brightness = 2.2,
	Ambient = rgb(150, 150, 184),
	OutdoorAmbient = rgb(128, 134, 172),
})

local ROCK = { rgb(65, 71, 92), rgb(60, 65, 87), rgb(80, 82, 103), rgb(72, 70, 96) }
local GEMS = { rgb(150, 92, 226), rgb(64, 200, 140), rgb(232, 84, 108), rgb(236, 180, 84), rgb(120, 214, 232), rgb(84, 150, 240) }

MapKit.map("mine", "Mine", function(kit)
	local make = kit.make

	-- Кристалл: брусок и скошенная вершина. base: где растёт и куда смотрит.
	local function crystal(base: CFrame, tall: number, wide: number, color: Color3, neon: boolean?)
		local material = if neon then M.Neon else M.SmoothPlastic
		make("Block", V(wide, tall * 0.65, wide), base * at(0, tall * 0.325, 0), color, material)
		for _, s in { 0, PI } do
			make("Wedge", V(wide, tall * 0.35, wide / 2), base * at(0, tall * 0.825, 0) * turn(0, s, 0) * at(0, 0, -wide / 4), color:Lerp(Color3.new(1, 1, 1), if s == 0 then 0.3 else 0.12), material)
		end
	end

	-- Круглая скала: повёрнутые бруски дают почти круг, сверху уступ поменьше и сдвинут набок.
	local function boulder(x: number, z: number, radius: number, seed: number)
		local color = ROCK[seed % #ROCK + 1]
		local tall = 3.4 + (seed * 7 % 5) * 0.5 + radius * 0.12
		for layer = 0, 1 do
			local r = radius * (1 - layer * 0.34)
			local low = if layer == 0 then -1 else tall * 0.8
			local high = tall * (1 + layer * 0.7)
			local spot = at(x + layer * math.cos(seed * 2) * radius * 0.16, 0, z + layer * math.sin(seed * 2) * radius * 0.16)
			for n = 0, 3 do -- 16 углов
				make("Block", V(r * 1.41, high + n * 0.05 - low, r * 1.41), spot * at(0, (high + n * 0.05 + low) / 2, 0) * turn(0, n * PI / 8 + seed, 0), color:Lerp(rgb(120, 112, 148), layer * 0.2), M.Slate)
			end
		end
		return tall * 1.7
	end

	-- Геода: каменная дуга снаружи, кристаллы внутри смотрят к середине.
	local function geode(c: any, seed: number)
		local color = GEMS[seed % #GEMS + 1]
		local steps = math.ceil((c.to - c.from) / 15)
		for n = 0, steps do
			local a = math.rad(c.from + (c.to - c.from) * n / steps)
			local place = at(c.x + math.cos(a) * c.r, 0, c.z + math.sin(a) * c.r) * turn(0, -a, 0)
			local tall = 4.2 + 2.6 * math.sin(n / steps * PI) + n % 2 * 0.4
			make("Block", V(c.t * 1.9, tall + 1, c.r * 0.3), place * at(0, tall / 2 - 0.5, 0), ROCK[n % #ROCK + 1], M.Slate)
			make("Block", V(c.t * 0.5, tall * 0.8, c.r * 0.28), place * at(-c.t * 0.86, tall * 0.4, 0), color:Lerp(rgb(40, 36, 60), 0.55))
			if n > 0 and n < steps then
				for k = 0, 2 do
					crystal(place * at(-c.t * 0.9, tall * (0.2 + k * 0.27), (k - 1) * 0.9) * turn(0, 0, 1.05 + k * 0.12), 2 + (n * 3 + k * 2) % 4 * 0.35, 0.75, color:Lerp(rgb(255, 255, 255), (n + k) % 3 * 0.14), (n + k) % 4 == 0)
				end
			end
		end
	end

	-- Дно пещеры до горизонта
	for x = -1, 1 do
		for z = -1, 1 do
			make("Block", V(700, 2, 700), at(x * 700, -17, z * 700), rgb(34, 34, 49))
		end
	end
	kit.roads(Data.roads, rgb(117, 113, 132))
	kit.load(Data, Shared:WaitForChild("MineParts"))

	for n, c in Mine.curves do
		if c.r > 0 then
			geode(c, n)
		else
			local top = boulder(c.x, c.z, c.t, n)
			-- Кристаллы растут на уступах со стороны карты
			local inside = math.atan2(-c.z, -c.x)
			local color = GEMS[n % #GEMS + 1]
			for k = -1, 1 do
				local a = inside + k * 0.55
				local far = c.t * (0.6 + 0.1 * math.abs(k))
				crystal(at(c.x + math.cos(a) * far, top * 0.5, c.z + math.sin(a) * far) * turn(math.sin(a) * 0.3, 0, -math.cos(a) * 0.3), 3.4 - math.abs(k) * 0.9 + c.t * 0.08, 1.1, color:Lerp(rgb(255, 255, 255), k * 0.1 + 0.1))
			end
		end
	end

	-- Своды: вокруг карты каменные столбы, сверху и снизу сужаются к середине.
	for n = 0, 27 do
		local a = n / 28 * PI * 2
		local far = 158 + n * 37 % 5 * 9
		local x, z = math.cos(a) * far, math.sin(a) * far
		if z > 60 then
			continue -- с этой стороны камера
		end
		local wide = 15 + n * 13 % 4 * 3
		for k, look in { { 1, -16, 12 }, { 0.72, 10, 30 }, { 0.5, 28, 46 }, { 0.74, 44, 62 }, { 1.1, 60, 82 } } do
			make("Block", V(wide * look[1], look[3] - look[2], wide * look[1]), at(x, (look[2] + look[3]) / 2, z) * turn(0, a + k * 0.5, 0), ROCK[(n + k) % #ROCK + 1]:Lerp(rgb(30, 30, 46), 0.35), M.Slate)
		end
		if n % 3 == 0 then
			crystal(at(x * 0.93, -14, z * 0.93) * turn(0, a, 0.12), 24 + n % 4 * 5, 6, GEMS[n % #GEMS + 1]:Lerp(rgb(30, 30, 46), 0.25))
		end
	end

	MineLife.build(kit, crystal)
end)
