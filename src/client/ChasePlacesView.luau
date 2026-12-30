-- Вид особых мест «Облавы»: кусты, ленты, ворота, лавки, люки, мастерская, рубильник, полосы и шлагбаумы. Файл графики (klarik9107).
-- Где они стоят и как работают: src/shared/ChasePlaces.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Places = require(Shared:WaitForChild("ChasePlaces"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local rgb = Color3.fromRGB
local M = Enum.Material
local UP = CFrame.Angles(0, 0, math.pi / 2)
local V = Vector3.new
local at = CFrame.new
local CREAM, GOLD, INK, MINT, RED = rgb(255, 241, 202), rgb(255, 206, 78), rgb(23, 30, 50), rgb(110, 240, 180), rgb(240, 80, 70)
local FAR = 150

local ChasePlacesView = {}

-- Буква и цвет на мини-карте. Остальные места видно и так.
ChasePlacesView.MARKS = {
	stall = { "Л", rgb(255, 176, 90) },
	hatch = { "О", rgb(120, 200, 255) },
	shop = { "+", rgb(130, 240, 150) },
	switch = { "!", rgb(255, 230, 110) },
} :: { [string]: { any } }

type Shown = { place: Places.Place, base: CFrame, move: (number, boolean) -> () }

function ChasePlacesView.new(world: Instance): (Places.State, Vector3) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Places"
	folder.Parent = world

	local function part(shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size, p.CFrame, p.Color, p.Material = size, place, color, material or M.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = folder
		return p
	end
	-- Вывеска над местом: смотрит на камеру.
	local function sign(base: CFrame, text: string, color: Color3, height: number)
		local post = part("Block", V(0.2, 0.2, 0.2), base * at(0, height, 0), color)
		post.Transparency = 1
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(9, 2.4)
		gui.MaxDistance = 170
		gui.Parent = post
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3, label.BackgroundTransparency = INK, 0.15
		label.TextColor3, label.Font, label.TextScaled, label.Text = color, Enum.Font.GothamBlack, true, text
		label.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.3, 0)
		corner.Parent = label
	end

	local BUILD: { [string]: (Places.Place, CFrame) -> (number, boolean) -> () } = {}

	-- Куст: можно въехать и спрятаться. Середина пониже, чтобы робота было видно игроку.
	function BUILD.bush(_, base)
		local leaves = {}
		for n = 0, 6 do
			local a = n / 7 * math.pi * 2
			local color = if n % 2 == 0 then rgb(70, 160, 90) else rgb(104, 190, 96)
			leaves[n + 1] = part("Ball", V(4.6, 4.6, 4.6), base * at(math.cos(a) * 4.6, 1 + n % 3 * 0.3, math.sin(a) * 4.6), color, M.Grass)
			part("Ball", V(0.8, 0.8, 0.8), base * at(math.cos(a) * 4.8, 3.2, math.sin(a) * 4.8), if n % 2 == 0 then rgb(255, 170, 190) else CREAM)
		end
		part("Cylinder", V(0.16, 11, 11), base * at(0, 0.1, 0) * UP, rgb(58, 128, 74), M.Grass)
		local rest = {}
		for n, leaf in leaves do
			rest[n] = leaf.CFrame
		end
		return function(t)
			for n, leaf in leaves do
				leaf.CFrame = rest[n] * at(0, 0.12 * math.sin(t * 1.6 + n), 0)
			end
		end
	end

	-- Лента: тёмное полотно и стрелки, которые едут по ходу.
	function BUILD.belt(_, base)
		part("Block", V(9, 0.16, 16), base * at(0, 0.1, 0), rgb(46, 48, 62), M.DiamondPlate)
		for _, s in { -1, 1 } do
			part("Block", V(0.7, 0.6, 16), base * at(s * 4.8, 0.3, 0), rgb(255, 200, 60))
		end
		local arrows = {}
		for n = 0, 1 do
			for _, s in { -1, 1 } do
				local p = part("Block", V(0.7, 0.08, 3), base, GOLD, M.Neon)
				table.insert(arrows, { p, n * 8, s })
			end
		end
		return function(t)
			for _, arrow in arrows do
				local z = 8 - (arrow[2] + t * Places.BELT) % 16
				arrow[1].CFrame = base * at(arrow[3] * 0.95, 0.24, z) * CFrame.Angles(0, arrow[3] * 0.75, 0)
			end
		end
	end

	-- Ворота порта: две створки уезжают в стены, лампа предупреждает.
	function BUILD.gate(place, base)
		for _, s in { -1, 1 } do
			part("Block", V(1.2, 6.4, 2.4), base * at(s * 7.4, 3.2, 0), INK)
			part("Block", V(1.4, 0.8, 2.6), base * at(s * 7.4, 5.4, 0), GOLD)
		end
		local lamps, doors = {}, {}
		for _, s in { -1, 1 } do
			table.insert(lamps, part("Ball", V(1.2, 1.2, 1.2), base * at(s * 7.4, 7, 0), MINT, M.Neon))
			local door = part("Block", V(6.8, 4, 0.8), base, rgb(206, 98, 66), M.Metal)
			local stripe = part("Block", V(6.86, 0.8, 0.9), base, CREAM)
			table.insert(doors, { door, stripe, s })
		end
		local open = 1
		return function(t)
			open += ((if place.shut then 0 else 1) - open) * 0.2
			local soon = Places.warning(place, t)
			local color = if place.shut then RED elseif soon > 0 and (calm() or math.floor(t * 8) % 2 == 0) then GOLD else MINT
			for _, lamp in lamps do
				lamp.Color = color
			end
			for _, door in doors do
				local cf = base * at(door[3] * (3.4 + open * 6.6), 2.1, 0)
				door[1].CFrame, door[2].CFrame = cf, cf
				door[1].Transparency, door[2].Transparency = if open > 0.95 then 1 else 0, if open > 0.95 then 1 else 0
			end
		end
	end

	-- Лавка: прилавок сбоку, навес и вертящийся подарок.
	function BUILD.stall(place, base)
		part("Cylinder", V(0.12, 9, 9), base * at(0, 0.12, 0) * UP, rgb(255, 176, 90))
		part("Cylinder", V(0.14, 7.6, 7.6), base * at(0, 0.13, 0) * UP, rgb(92, 62, 62))
		local side = base * at(0, 0, -6.4)
		part("Block", V(7, 2.2, 1.6), side * at(0, 1.1, 0), rgb(150, 104, 66), M.Wood)
		for n = 0, 4 do
			part("Block", V(1.5, 0.3, 2.6), side * at(-3 + n * 1.5, 4.6, 0.2) * CFrame.Angles(0.2, 0, 0), if n % 2 == 0 then rgb(226, 84, 74) else CREAM, M.Fabric)
		end
		for _, s in { -1, 1 } do
			part("Block", V(0.3, 4.6, 0.3), side * at(s * 3.4, 2.3, -0.4), INK)
			part("Ball", V(0.9, 0.9, 0.9), side * at(s * 1.8, 2.6, 0), if s < 0 then rgb(255, 150, 80) else rgb(130, 200, 100))
		end
		local gift = part("Block", V(1.4, 1.4, 1.4), side * at(0, 3, 0), rgb(150, 120, 255))
		local ribbon = part("Block", V(1.5, 1.5, 0.4), side * at(0, 3, 0), GOLD)
		sign(base, "Стой: меняю посылку на буст", rgb(255, 190, 110), 8.5)
		return function(t)
			local ready = t >= place.readyAt
			local cf = side * at(0, 3.1 + 0.2 * math.sin(t * 2), 0) * CFrame.Angles(0, t, 0)
			gift.CFrame, ribbon.CFrame = cf, cf
			gift.Transparency, ribbon.Transparency = if ready then 0 else 0.75, if ready then 0 else 0.75
		end
	end

	-- Люк: круглая крышка с кольцом, у каждой пары свой цвет.
	function BUILD.hatch(place, base)
		local color = if math.min(place.pair :: number, table.find(Places.all, place) :: number) % 2 == 0 then rgb(120, 200, 255) else rgb(255, 150, 230)
		part("Cylinder", V(0.16, 8, 8), base * at(0, 0.1, 0) * UP, rgb(58, 62, 80), M.Metal)
		local ring = part("Cylinder", V(0.2, 6.6, 6.6), base * at(0, 0.12, 0) * UP, color, M.Neon)
		part("Cylinder", V(0.24, 5.6, 5.6), base * at(0, 0.14, 0) * UP, INK)
		local dots = {}
		for n = 1, 5 do
			dots[n] = part("Ball", V(0.7, 0.7, 0.7), base, color, M.Neon)
		end
		return function(t)
			local ready = t >= place.readyAt
			ring.Transparency = if ready then 0 else 0.8
			for n, dot in dots do
				local a = t * 2 + n * math.pi * 2 / 5
				dot.Transparency = if ready then 0.2 else 1
				dot.CFrame = base * at(math.cos(a) * 2.2, 0.6 + (t * 1.5 + n * 0.4) % 2, math.sin(a) * 2.2)
			end
		end
	end

	-- Мастерская: подъёмник с большим гаечным ключом.
	function BUILD.shop(place, base)
		part("Block", V(10, 0.2, 10), base * at(0, 0.12, 0), rgb(84, 90, 108), M.DiamondPlate)
		for _, s in { -1, 1 } do
			part("Block", V(1.4, 0.4, 9), base * at(s * 2.2, 0.3, 0), GOLD)
		end
		local wrench = Instance.new("Model")
		for _, row in { { V(0.7, 3.4, 0.4), at(0, 0, 0) }, { V(0.6, 1.4, 0.4), at(-0.55, 2, 0) * CFrame.Angles(0, 0, 0.3) }, { V(0.6, 1.4, 0.4), at(0.55, 2, 0) * CFrame.Angles(0, 0, -0.3) } } do
			part("Block", row[1], row[2], MINT, M.Neon).Parent = wrench
		end
		wrench.WorldPivot = CFrame.identity
		wrench.Parent = folder
		sign(base, "Мастерская: +1 жизнь", MINT, 9.5)
		return function(t)
			wrench:PivotTo(base * at(0, 5 + 0.3 * math.sin(t * 2), 0) * CFrame.Angles(0, t * 1.2, 0))
			wrench.Parent = if place.readyAt == math.huge then nil else folder
		end
	end

	-- Рубильник: щит сбоку, ручка опускается после включения.
	function BUILD.switch(place, base)
		part("Cylinder", V(0.12, 8, 8), base * at(0, 0.12, 0) * UP, rgb(255, 230, 110))
		part("Cylinder", V(0.14, 6.8, 6.8), base * at(0, 0.13, 0) * UP, INK)
		local side = base * at(0, 0, -6.4)
		part("Block", V(5, 5, 1), side * at(0, 2.5, 0), rgb(70, 76, 104), M.Metal)
		part("Block", V(4.2, 0.5, 1.1), side * at(0, 4.4, 0), GOLD)
		local lamp = part("Ball", V(1.2, 1.2, 1.2), side * at(0, 5.6, 0), MINT, M.Neon)
		local handle = part("Block", V(0.6, 2.4, 0.6), side, RED)
		sign(base, "Рубильник: 10 с тишины", rgb(255, 230, 110), 9)
		return function(t)
			local ready = t >= place.readyAt
			lamp.Color = if ready then MINT else rgb(90, 96, 120)
			handle.CFrame = side * at(0, 2.4, 0.9) * CFrame.Angles(if ready then -0.7 else 0.9, 0, 0) * at(0, 0.8, 0)
		end
	end

	-- Полоса ускорения: стрелки бегут огоньками.
	function BUILD.pad(_, base)
		local rows = {}
		part("Block", V(7, 0.14, 11), base * at(0, 0.1, 0), rgb(34, 60, 84))
		for n = 0, 2 do
			for _, s in { -1, 1 } do
				-- Галочки в обе стороны: полоса ускоряет, куда бы робот ни ехал.
				table.insert(rows, { part("Block", V(3, 0.1, 0.7), base * at(s * 1.2, 0.2, -3.4 + n * 3.4) * CFrame.Angles(0, s * 0.5, 0), rgb(90, 230, 255), M.Neon), n })
			end
		end
		return function(t)
			for _, row in rows do
				row[1].Transparency = 0.6 - 0.55 * math.max(math.sin(t * 6 - row[2] * 1.4), 0)
			end
		end
	end

	-- Шлагбаум: полосатая стрела падает за роботом.
	function BUILD.bar(place, base)
		part("Block", V(1.6, 3.4, 1.6), base * at(-7, 1.7, 0), INK)
		local lamp = part("Ball", V(1, 1, 1), base * at(-7, 3.9, 0), GOLD, M.Neon)
		local arm = Instance.new("Model")
		for n = 0, 5 do
			part("Block", V(2.3, 0.7, 0.6), at(1.15 + n * 2.3, 0, 0), if n % 2 == 0 then RED else CREAM).Parent = arm
		end
		arm.WorldPivot = CFrame.identity
		arm.Parent = folder
		local angle = 1.3
		return function(t)
			angle += ((if place.shut then 0 else 1.3) - angle) * 0.18
			arm:PivotTo(base * at(-6.6, 2.4, 0) * CFrame.Angles(0, 0, angle))
			lamp.Color = if place.shut then RED elseif t < place.readyAt then rgb(90, 96, 120) else GOLD
		end
	end

	local shown: { Shown } = {}
	for _, place in Places.all do
		-- Улица вдоль оси Z модели. У лент ось Z смотрит назад, поэтому стрелки едут в -Z.
		local base = CFrame.new(place.x, 0, place.z)
		if place.dx ~= 0 or place.dz ~= 0 then
			base *= CFrame.Angles(0, math.atan2(-place.dx, -place.dz), 0)
		end
		table.insert(shown, { place = place, base = base, move = BUILD[place.kind](place, base) })
	end

	local ticks = 0
	return function(state: Places.State, focus: Vector3)
		ticks += 1
		for n, entry in shown do
			local near = math.abs(entry.place.x - focus.X) < FAR and math.abs(entry.place.z - focus.Z) < FAR
			-- Далёкие места двигаем изредка: только чтобы положение не отстало.
			if near or (ticks + n) % 60 == 0 then
				entry.move(state.clock, near)
			end
		end
	end
end

return ChasePlacesView
