-- Живой город «Облавы»: фонари, разметка, вывески, кран, вентиляторы, гирлянды, светлячки, свет тревоги и прожекторы.
-- Файл графики (klarik9107). Дома и крыши строит ChaseView, правила лежат в src/shared/Chase.luau.
-- Всё стоит в кварталах 4 на 4 клетки. Дальний квартал убирается из мира, чтобы игра не тормозила.
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local Places = require(Shared:WaitForChild("ChasePlaces"))

local rgb = Color3.fromRGB
local M = Enum.Material
local V = Vector3.new
local UP = CFrame.Angles(0, 0, math.pi / 2)
local N, CELL, HALF = Chase.N, Chase.CELL, Chase.SIZE / 2
local BLOCK = 4 -- клеток в квартале
local SHOW, HIDE = 170, 200 -- на таком расстоянии квартал появляется и исчезает: разница, чтобы не мигал на границе

local ChaseCity = {}

export type City = {
	at: (number, number) -> Folder, -- квартал, где стоит точка
	decorate: () -> (),
	light: ({ number }) -> (), -- общий свет раунда, его ставит погода
	update: (Vector3, number, number) -> (), -- куда смотрит камера, тревога, секунды кадра
}

function ChaseCity.new(world: Instance): City
	type Quarter = { folder: Folder, x: number, z: number, shown: boolean, live: { (number) -> () } }
	local quarters: { [number]: Quarter } = {}
	local function quarter(x: number, z: number): Quarter
		local i, j = Chase.cell(x, z)
		local a, b = math.clamp(i, 0, N - 1) // BLOCK, math.clamp(j, 0, N - 1) // BLOCK
		local id = b * 100 + a
		local q = quarters[id]
		if not q then
			local folder = Instance.new("Folder")
			folder.Name = "Quarter"
			folder.Parent = world
			local x0, z0 = Chase.world(a * BLOCK, b * BLOCK)
			local side = (BLOCK - 1) * CELL / 2
			q = { folder = folder, x = x0 + side, z = z0 + side, shown = true, live = {} }
			quarters[id] = q
		end
		return q
	end

	local function part(parent: Instance, shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?, alpha: number?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size, p.CFrame, p.Color = size, place, color
		p.Material, p.Transparency = material or M.SmoothPlastic, alpha or 0
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = parent
		return p
	end

	-- Цвета фонаря каждого района: порт, рынок, завод, парк.
	local LAMP = { rgb(150, 225, 255), rgb(255, 196, 110), rgb(255, 226, 120), rgb(190, 255, 170) }
	local LINE = { rgb(120, 180, 200), rgb(196, 130, 96), rgb(214, 170, 60), rgb(168, 156, 112) }

	local function lamp(x: number, z: number, sx: number, sz: number, color: Color3)
		local q = quarter(x, z)
		local px, pz = x + sx * 7.2, z + sz * 7.2 -- у самого угла стены, не на дороге
		part(q.folder, "Cylinder", V(8, 0.5, 0.5), CFrame.new(px, 4, pz) * UP, rgb(40, 46, 66))
		part(q.folder, "Ball", V(1.7, 1.7, 1.7), CFrame.new(px, 8.3, pz), color, M.Neon)
		-- Пятно света на полу вместо настоящей лампы: телефону так легче.
		part(q.folder, "Cylinder", V(0.06, 11, 11), CFrame.new(x + sx * 3, 0.07, z + sz * 3) * UP, color, M.Neon, 0.86)
	end

	local function markings(i: number, j: number, x: number, z: number, along: number)
		local n = Chase.district(i, j)
		local q = quarter(x, z)
		local base = CFrame.new(x, 0.05, z) * CFrame.Angles(0, along, 0)
		if n == 1 then -- порт: длинный пунктир
			part(q.folder, "Block", V(0.6, 0.06, 6), base, LINE[n])
		elseif n == 2 then -- рынок: ромбы из цветной плитки
			for _, s in { -4, 4 } do
				part(q.folder, "Block", V(1.6, 0.06, 1.6), base * CFrame.new(0, 0, s) * CFrame.Angles(0, math.pi / 4, 0), if (i + j + s // 4) % 2 == 0 then LINE[n] else rgb(120, 150, 140))
			end
		elseif n == 3 then -- завод: косые полосы у края
			for _, s in { -1, 1 } do
				part(q.folder, "Block", V(0.7, 0.06, 13), base * CFrame.new(s * 6.6, 0, 0), LINE[n])
			end
		else -- парк: камешки тропинки
			for s = -1, 1 do
				part(q.folder, "Cylinder", V(0.06, 2 + (i + s) % 2 * 0.6, 2 + (i + s) % 2 * 0.6), base * CFrame.new((j + s) % 3 - 1, 0, s * 4.6) * UP, LINE[n], M.Slate)
			end
		end
	end

	-- Название района лежит на дороге, читается с камеры.
	local function title(x: number, z: number, text: string, color: Color3)
		local p = part(quarter(x, z).folder, "Block", V(5, 0.05, 15), CFrame.new(x, 0.12, z) * CFrame.Angles(0, -math.pi / 2, 0), color) -- у верхней грани текст идёт вдоль Z
		p.Transparency = 1
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Top
		gui.CanvasSize = Vector2.new(600, 200)
		gui.LightInfluence = 0
		gui.Parent = p
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font, label.TextScaled, label.Text, label.TextColor3, label.TextTransparency = Enum.Font.GothamBlack, true, text, color, 0.15
		label.Parent = gui
	end

	-- Гирлянда поперёк улицы: лампочки висят дугой и мигают по очереди.
	local COLORS = { rgb(255, 120, 100), rgb(255, 214, 90), rgb(120, 220, 160), rgb(130, 180, 255) }
	local function garland(x: number, z: number, along: number)
		local q = quarter(x, z)
		local base = CFrame.new(x, 0, z) * CFrame.Angles(0, along, 0)
		local bulbs = {}
		for n = 0, 6 do
			local side = (n - 3) * 2.5
			bulbs[n + 1] = part(q.folder, "Ball", V(0.9, 0.9, 0.9), base * CFrame.new(side, 5.2 + (side / 7.5) ^ 2 * 1.6, 0), COLORS[n % 4 + 1], M.Neon)
		end
		table.insert(q.live, function(t)
			for n, bulb in bulbs do
				local side = (n - 4) * 2.5
				bulb.CFrame = base * CFrame.new(side, 5.2 + (side / 7.5) ^ 2 * 1.6, 0.35 * math.sin(t * 1.7 + side * 0.2))
				bulb.Transparency = 0.3 - 0.3 * math.sin(t * 2.4 + n * 1.6)
			end
		end)
	end

	-- Кран стоит за краем порта и носит контейнер. Дорогу не закрывает.
	local function crane()
		local x, z = Chase.world(8, 0)
		local q = quarter(x, z)
		z -= CELL * 1.3
		local yellow, steel = rgb(255, 190, 60), rgb(70, 78, 104)
		for _, sx in { -26, 26 } do
			for _, sz in { -5, 5 } do
				part(q.folder, "Block", V(1.6, 18, 1.6), CFrame.new(x + sx, 9, z + sz), yellow)
			end
			part(q.folder, "Block", V(2, 1.4, 12), CFrame.new(x + sx, 1, z), steel)
		end
		for _, sz in { -5, 5 } do
			part(q.folder, "Block", V(56, 1.6, 1.6), CFrame.new(x, 18.4, z + sz), yellow)
		end
		for n = 0, 3 do
			part(q.folder, "Block", V(9, 5, 5), CFrame.new(x - 18 + n * 12, 2.5, z), ({ rgb(206, 98, 66), rgb(48, 124, 152), rgb(84, 150, 126), rgb(214, 160, 62) })[n + 1])
		end
		local cart = part(q.folder, "Block", V(6, 2, 11), CFrame.new(x, 19.8, z), steel)
		local rope = part(q.folder, "Block", V(0.4, 8, 0.4), CFrame.new(x, 14, z), rgb(30, 34, 50))
		local load = part(q.folder, "Block", V(9, 4.6, 5), CFrame.new(x, 9, z), rgb(232, 110, 80))
		table.insert(q.live, function(t)
			local at = x + math.sin(t * 0.35) * 19
			local deep = 8 + math.cos(t * 0.7) * 1.6
			cart.CFrame = CFrame.new(at, 19.8, z)
			rope.Size = V(0.4, deep, 0.4)
			rope.CFrame = CFrame.new(at, 18.8 - deep / 2, z)
			load.CFrame = CFrame.new(at, 18.8 - deep - 2.3, z) * CFrame.Angles(0, 0, 0.06 * math.cos(t * 0.35))
		end)
	end

	local function fireflies(x: number, z: number)
		local q = quarter(x, z)
		local flies = {}
		for n = 1, 4 do
			flies[n] = part(q.folder, "Ball", V(0.45, 0.45, 0.45), CFrame.new(x, 3, z), rgb(220, 255, 130), M.Neon)
		end
		table.insert(q.live, function(t)
			for n, fly in flies do
				local a = t * (0.3 + n * 0.07) + n * 2.1
				fly.CFrame = CFrame.new(x + math.cos(a) * (3 + n), 6.4 + math.sin(t * 0.9 + n) * 1.2, z + math.sin(a * 1.3) * (3 + n))
				fly.Transparency = 0.5 - 0.5 * math.sin(t * 2 + n * 1.9)
			end
		end)
	end

	-- Крыши поставил ChaseView. Лопасти и кроны он назвал по именам, здесь они оживают.
	local function wake(q: Quarter)
		local fans, trees, pipes = {}, {}, {}
		for _, p in q.folder:GetChildren() do
			if p.Name == "Fan" then
				table.insert(fans, { p, (p :: Part).CFrame })
			elseif p.Name == "Tree" then
				table.insert(trees, { p, (p :: Part).CFrame })
			elseif p.Name == "Pipe" and #pipes < 2 then
				table.insert(pipes, p)
				local smoke = Instance.new("ParticleEmitter")
				smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
				smoke.Color = ColorSequence.new(rgb(150, 146, 166), rgb(210, 208, 222))
				smoke.Size = NumberSequence.new(2, 6)
				smoke.Transparency = NumberSequence.new(0.55, 1)
				smoke.Lifetime = NumberRange.new(1.6, 2.4)
				smoke.Speed = NumberRange.new(4, 6)
				smoke.EmissionDirection = Enum.NormalId.Right -- у цилиндра стоя это вверх
				smoke.Rate = 4
				smoke.Parent = p
			end
		end
		if #fans > 0 or #trees > 0 then
			table.insert(q.live, function(t)
				for n, fan in fans do
					(fan[1] :: any).CFrame = CFrame.new(fan[2].Position) * CFrame.Angles(0, t * 2.6, 0) * fan[2].Rotation
				end
				for n, tree in trees do
					(tree[1] :: any).CFrame = tree[2] * CFrame.new(0.3 * math.sin(t * 1.1 + n), 0, 0.2 * math.cos(t * 0.9 + n))
				end
			end)
		end
	end

	-- Прожекторы тревоги: четыре круга света ходят по улицам.
	local beams = {}
	for n = 1, 4 do
		beams[n] = part(world, "Cylinder", V(0.08, 26, 26), CFrame.new(0, 0.14, 0) * UP, rgb(255, 120, 100), M.Neon, 0.8)
		beams[n].Parent = nil
	end

	local calm, angry = rgb(205, 206, 226), rgb(236, 176, 176)
	local tint, fresh = 0, true
	local shift = 0

	return {
		at = function(x, z)
			return quarter(x, z).folder
		end,
		decorate = function()
			local lamps, garlands, flies = 0, 0, 0
			for _, c in Chase.cells() do
				local i, j = c[1], c[2]
				if Chase.depot(i, j) or i == 0 or i == N - 1 or Places.at(i, j) then
					continue
				end
				local x, z = Chase.world(i, j)
				local we, ns = Chase.open(i - 1, j) and Chase.open(i + 1, j), Chase.open(i, j - 1) and Chase.open(i, j + 1)
				local ways = #Chase.neighbors(i, j)
				local n = Chase.district(i, j)
				if ways >= 3 then
					-- Фонарь в углу, где сходятся стены: сначала ищем такой угол.
					for _, corner in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
						if not Chase.open(i + corner[1], j + corner[2]) and (i * 3 + j) % 2 == 0 then
							lamp(x, z, corner[1], corner[2], LAMP[n])
							lamps += 1
							break
						end
					end
				elseif ways == 2 and (we or ns) then
					markings(i, j, x, z, if we then math.pi / 2 else 0)
					if n == 2 and (i * 5 + j * 3) % 4 == 0 and garlands < 14 then
						garlands += 1
						garland(x, z, if we then math.pi / 2 else 0)
					end
				end
				if n == 4 and (i * 7 + j) % 9 == 0 and flies < 10 then
					flies += 1
					fireflies(x, z)
				end
			end
			-- Вывески: на площади каждого района и на въезде со стороны склада.
			local names = { "ПОРТ", "РЫНОК", "ЗАВОД", "ПАРК" }
			for n, spot in { { 5, 5 }, { N - 6, 5 }, { 5, N - 6 }, { N - 6, N - 6 } } do
				local x, z = Chase.world(spot[1], spot[2])
				title(x, z + 5, names[n], LAMP[n])
				-- Ближайшая к складу свободная клетка района, где улица идёт поперёк экрана.
				local best, far = nil, math.huge
				for _, c in Chase.cells() do
					local d = math.abs(c[1] - N // 2) + math.abs(c[2] - N // 2)
					if Chase.district(c[1], c[2]) == n and not Chase.depot(c[1], c[2]) and not Places.at(c[1], c[2]) and d > 3 and d < far and Chase.open(c[1] - 1, c[2]) and Chase.open(c[1] + 1, c[2]) then
						best, far = c, d
					end
				end
				if best then
					local bx, bz = Chase.world(best[1], best[2])
					title(bx, bz + 5, names[n], LAMP[n])
				end
			end
			crane()
			for _, q in quarters do
				wake(q)
			end
		end,
		light = function(c)
			calm, fresh = rgb(c[1], c[2], c[3]), true
		end,
		update = function(focus, alert, dt)
			local t = os.clock()
			for _, q in quarters do
				local far = math.max(math.abs(q.x - focus.X), math.abs(q.z - focus.Z))
				if q.shown and far > HIDE then
					q.shown = false
					q.folder.Parent = nil
				elseif not q.shown and far < SHOW then
					q.shown = true
					q.folder.Parent = world
				end
				if q.shown then
					for _, move in q.live do
						move(t)
					end
				end
			end
			-- Свет теплеет и краснеет с тревогой. Плавно и слабо: дорогу должно быть видно всегда.
			local want = (alert - 1) / 4
			if fresh or math.abs(want - tint) > 0.002 then
				fresh = false
				tint += (want - tint) * math.min(dt * 1.5, 1)
				local color = calm:Lerp(angry, tint)
				Lighting.Ambient, Lighting.OutdoorAmbient = color, color
			end
			shift += dt * 0.25
			for n, beam in beams do
				beam.Parent = if alert >= 4 then world else nil
				if alert >= 4 then
					local a = shift * (if n % 2 == 0 then 1 else -1) + n * math.pi / 2
					beam.CFrame = CFrame.new(math.cos(a) * HALF * 0.62, 0.14, math.sin(a * 1.4) * HALF * 0.62) * UP
				end
			end
		end,
	}
end

return ChaseCity
