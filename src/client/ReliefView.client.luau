-- Рельеф за краем карты (klarik9107): настоящий Terrain из формулы в src/shared/Relief.luau. Травы, скалы и песок на склонах
-- Roblox сам кладёт с трёх сторон (трипланарно). На дорогу, дома и предметы вдали не заходит: всё, что уже стоит, обходим.
-- В меню и на арене босса рельефа нет. Terrain больше никто в игре не трогает.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Relief = require(Shared:WaitForChild("Relief"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local C = Relief.CELL
local SLAB = 8 -- столбцов за один кадр, чтобы телефон не дёргался
-- Это летает, ездит и мигает: обходить не нужно. Дороги транспорта и «Дали» учтены в Relief.keep.
local SKIP = { MapWeather = true, WaterView = true, OceanView = true, AirView = true, Far = true, Traffic = true, Wild = true, Strollers = true, Guide = true, Robot = true, SkinCar = true, SkyShade = true }

local shown, ticket = "", 0
local filled: any = nil -- что уже насыпано

local function clear(land: any)
	if filled then
		land:FillRegion(filled, C, Enum.Material.Air)
		filled = nil
	end
end

-- Всё, что стоит за краем карты у самой земли: деревья, заборы, дома, трибуны.
local function around(land: Relief.Land, half: number, late: () -> boolean): { { number } }?
	local boxes, count = {}, 0
	for _, top in workspace:GetChildren() do
		if SKIP[top.Name] or top:IsA("Terrain") then
			continue
		end
		for _, d in top:GetDescendants() do
			count += 1
			if count % 900 == 0 and late() then
				return nil
			end
			if not d:IsA("BasePart") or d.Transparency >= 1 then
				continue
			end
			local p, s = d.Position, d.Size
			if Relief.edge(land, half, p.X, p.Z) < 0 or math.max(s.X, s.Y, s.Z) > 45 then
				continue -- на карте или сама земля
			end
			local _, _, _, a, b, c, e, f, g, i, j, k = d.CFrame:GetComponents()
			local w = (math.abs(a) * s.X + math.abs(b) * s.Y + math.abs(c) * s.Z) / 2
			local h = (math.abs(e) * s.X + math.abs(f) * s.Y + math.abs(g) * s.Z) / 2
			local l = (math.abs(i) * s.X + math.abs(j) * s.Y + math.abs(k) * s.Z) / 2
			if p.Y + h > land.ground + 0.3 and p.Y - h < land.ground + 14 then
				table.insert(boxes, { p.X, p.Z, w, l })
			end
		end
	end
	return boxes
end

local function build(land: any, id: string)
	ticket += 1
	local mine = ticket
	local function late(): boolean
		task.wait()
		return mine ~= ticket
	end
	clear(land)
	local kind = Relief.maps[id]
	if not kind then
		return
	end
	task.wait(1.5) -- пусть остальные файлы сначала расставят своё
	if mine ~= ticket then
		return
	end
	local half = Level.size / 2
	local boxes = around(kind, half, late)
	if not boxes or late() then
		return
	end
	local field = Relief.field(id, half, boxes)
	if late() then
		return
	end
	local n, reach = field.n, field.reach
	local high = table.create(n * n, 0)
	for i = 0, n - 1 do
		for j = 0, n - 1 do
			local at = i * n + j + 1
			high[at] = Relief.height(kind, half, i * C - reach, j * C - reach, field.gap[at])
		end
		if i % 6 == 5 and late() then
			return
		end
	end
	for name, color in kind.colors do
		land:SetMaterialColor((Enum.Material :: any)[name], Color3.fromRGB(color[1], color[2], color[3]))
	end
	local low = math.floor((kind.ground - 5) / C) * C
	local tall = math.ceil((kind.ground + kind.high - low) / C) + 1
	local west, south = -reach - C / 2, -reach - C / 2
	-- Воксель стоит на узлах через 4 studs, поэтому сетку сдвигаем на целое число клеток.
	west, south = math.floor(west / C) * C, math.floor(south / C) * C
	filled = Region3.new(Vector3.new(west, low, south), Vector3.new(west + n * C, low + tall * C, south + n * C))
	local AIR = Enum.Material.Air
	for from = 0, n - 1, SLAB do
		local wide = math.min(SLAB, n - from)
		local materials, full = table.create(wide), table.create(wide)
		for i = 1, wide do
			local mx, fx = table.create(tall), table.create(tall)
			for y = 1, tall do
				mx[y], fx[y] = table.create(n, AIR), table.create(n, 0)
			end
			local a = from + i - 1
			for j = 0, n - 1 do
				local at = a * n + j + 1
				if Relief.edge(kind, half, a * C - reach, j * C - reach) < C or Relief.left(kind, half, a * C - reach, j * C - reach) < 0 then
					continue
				end
				local h = high[at]
				local east, next = high[math.min(a + 1, n - 1) * n + j + 1], high[a * n + math.min(j + 1, n - 1) + 1]
				local slope = math.sqrt((east - h) ^ 2 + (next - h) ^ 2) / C
				local what = (Enum.Material :: any)[Relief.material(kind, slope, h / kind.high, Level.id, a * C - reach, j * C - reach)]
				local top = kind.ground - Relief.SKIRT + h * (1 + Relief.SKIRT / kind.high)
				for y = 1, tall do
					local k = math.clamp((top - (low + (y - 1) * C)) / C, 0, 1)
					if k <= 0 then
						break
					end
					mx[y][j + 1], fx[y][j + 1] = what, k
				end
			end
			materials[i], full[i] = mx, fx
		end
		land:WriteVoxels(Region3.new(Vector3.new(west + from * C, low, south), Vector3.new(west + (from + wide) * C, low + tall * C, south + n * C)), C, materials, full)
		if late() then
			return
		end
	end
	world:SetAttribute("Relief", id)
end

local land = workspace:FindFirstChildOfClass("Terrain") :: any
if land then
	local function check()
		local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
		local want = if hide then "" else Level.id
		if want == shown then
			return
		end
		shown = want
		world:SetAttribute("Relief", nil)
		task.spawn(build, land, want)
	end
	local wait = 0
	game:GetService("RunService").RenderStepped:Connect(function(dt)
		wait -= dt
		if wait <= 0 then
			wait = 0.25
			check()
		end
	end)
end
