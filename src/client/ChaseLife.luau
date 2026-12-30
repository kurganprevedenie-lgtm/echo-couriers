-- Жизнь города «Облавы» (klarik9107): плакаты, маячки, ставни и сирены с ростом тревоги, прожекторы на крышах,
-- болельщики, огненный след рывка, клетка с протоколом при поимке и салют в финале. Только картинка.
-- Где и когда, решает src/shared/ChaseShow.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local Show = require(Shared:WaitForChild("ChaseShow"))
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local ChaseView = require(script.Parent:WaitForChild("ChaseView"))

local M = Enum.Material
local rgb, V, move, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local UP = turn(0, 0, math.pi / 2)
local WHITE, INK, GOLD, RED, BLUE = rgb(250, 252, 255), rgb(26, 32, 52), rgb(255, 206, 78), rgb(240, 74, 70), rgb(90, 160, 255)
local FIRE = { rgb(255, 236, 130), rgb(255, 170, 60), rgb(255, 104, 50) }
local PIVOTS = { spin = V(0, 0, 0), head = V(0, 0, 0), arms = V(0, 1.7, 0) }
local NEAR = 78 -- дальше от камеры ничего не видно

local ChaseLife = {}
export type Look = {
	focus: Vector3, place: CFrame, alert: number, sold: number, dash: boolean, caught: boolean, ending: string?, danger: number, dt: number,
}

-- Вещи улицы. Стоят у стены, лицом к камере (+Z), начало на дороге у самой стены.
local THINGS = {
	poster = function(k, n) -- «разыскивается»: улыбка робота на бумаге
		k.box(0, 3, 0, 3.4, 4, 0.16, rgb(255, 240, 206), turn(0, 0, (n % 3 - 1) * 0.05))
		k.box(0, 4.55, 0.1, 2.8, 0.45, 0.1, RED)
		k.box(0, 3, 0.12, 1.9, 1.5, 0.12, rgb(255, 150, 70))
		k.both(function(s) k.egg(s * 0.45, 3.2, 0.2, 0.42, 0.5, 0.1, INK) k.egg(s * 1.5, 4.8, 0.12, 0.25, 0.25, 0.2, GOLD) end)
		k.box(0, 2.6, 0.2, 0.8, 0.14, 0.08, INK) k.box(0, 1.6, 0.1, 2.2, 0.3, 0.1, INK)
	end,
	shutter = function(k) -- лавка опустила ставни
		for i = 0, 5 do k.box(0, 0.5 + i * 0.7, 0, 6.4, 0.6, 0.3, if i % 2 == 0 then rgb(150, 160, 182) else rgb(124, 134, 158)) end
		k.box(0, 4.6, 0.1, 7, 0.7, 0.6, INK)
		for i = -2, 2 do k.box(i * 1.3, 4.6, 0.42, 0.7, 0.5, 0.1, GOLD, turn(0, 0, 0.5)) end
		k.egg(0, 0.6, 0.35, 0.6, 0.6, 0.3, GOLD)
	end,
	beacon = function(k) -- маячок на краю крыши
		k.up(0, 0.2, 0, 0.4, 2.2, INK)
		k.egg(0, 0.9, 0, 1.5, 1.7, 1.5, RED, nil, M.Neon)
		k.g("spin")
		k.both(function(s) k.box(s * 1.3, 0.9, 0, 1.4, 0.5, 0.5, if s > 0 then rgb(255, 200, 190) else BLUE, nil, M.Neon) end)
	end,
	siren = function(k) -- громкоговорители
		k.up(0, 1.4, 0, 2.8, 0.3, INK)
		k.both(function(s)
			k.tube(s * 0.9, 2.7, 0.3, 1, 0.8, 0.8, rgb(206, 212, 226), turn(0, s * -0.6, 0))
			k.tube(s * 1.5, 2.7, 0.7, 0.4, 1.8, 1.8, GOLD, turn(0, s * -0.6, 0))
		end)
		k.egg(0, 3.3, 0, 0.7, 0.7, 0.7, RED, nil, M.Neon)
	end,
}

local SHIRTS = { rgb(255, 140, 90), rgb(110, 200, 255), rgb(150, 226, 130), rgb(255, 206, 90), rgb(214, 150, 255), rgb(255, 150, 190) }
-- Болельщик смотрит в -Z. Руки подняты и опущены отдельными группами.
local function fan(n: number)
	return function(k)
		local shirt = SHIRTS[n % #SHIRTS + 1]
		k.egg(0, 1.1, 0, 1.7, 2, 1.5, shirt) k.egg(0, 2.5, 0, 1.5, 1.4, 1.4, if n % 3 == 0 then rgb(255, 224, 190) elseif n % 3 == 1 then rgb(196, 214, 230) else rgb(222, 176, 130))
		k.both(function(s) k.egg(s * 0.32, 2.6, -0.62, 0.26, 0.36, 0.16, INK) k.egg(s * 0.45, 0.2, -0.15, 0.6, 0.4, 0.9, INK) end)
		k.egg(0, 2.25, -0.68, 0.4, 0.2, 0.12, RED)
		if n % 2 == 0 then k.up(0, 3.1, 0, 0.3, 1.5, shirt) k.box(0, 3, -0.8, 1, 0.12, 0.6, shirt) else k.egg(0, 3.1, 0.1, 1.3, 0.6, 1.2, rgb(110, 74, 56)) end
		k.g("arms")
		k.both(function(s) k.egg(s * 0.95, 2.3, -0.1, 0.42, 1.5, 0.42, shirt, turn(0, 0, s * -0.25)) end)
		if n % 3 == 0 then k.up(1.15, 3.7, -0.1, 1.8, 0.12, INK) k.box(1.85, 4.2, -0.1, 1.3, 0.8, 0.1, shirt) end
	end
end

function ChaseLife.new(world: Instance): { update: (Look) -> (), clear: () -> () }
	local folder = Instance.new("Folder")
	folder.Name = "ChaseLife"
	folder.Parent = world
	local function part(shape: string, size: Vector3, color: Color3, alpha: number, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material or M.Neon
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		return p
	end
	local function height(s: Show.Spot): number
		return ChaseView.districts[Chase.district(s.i, s.j)].height
	end
	local function shadowless(body: PetModel.Body): PetModel.Body
		for _, p in body.model:GetDescendants() do
			if p:IsA("BasePart") then
				p.CastShadow = false
			end
		end
		return body
	end

	local pace, clock, joy, sold = Pace.new(), 0, 99, 0
	local grown: { [number]: number } = {}
	-- Модели собираем, когда до места впервые доехали: старт раунда не дёргается.
	local built: { [string]: PetModel.Body } = {}
	local fresh = 0
	local function body(id: string, make: () -> PetModel.Body): PetModel.Body?
		if not built[id] then
			if fresh >= 2 then
				return nil
			end
			fresh += 1
			built[id] = shadowless(make())
			built[id].pivots = PIVOTS
		end
		return built[id]
	end

	local spots, lamps, fans = Show.spots(), Show.lamps(), Show.fans()

	local beams = {}
	for n = 1, 3 do
		beams[n] = { ray = part("Cylinder", V(20, 2.6, 2.6), rgb(255, 246, 210), 0.86), spot = part("Cylinder", V(0.06, 15, 15), rgb(255, 238, 180), 0.8) }
	end

	-- Огонь рывка: язычки лежат на дороге там, где проехал робот, и дуга за спиной.
	type Flame = { part: Part, at: Vector3, age: number, big: number }
	local flames: { Flame } = {}
	for n = 1, 36 do
		flames[n] = { part = part("Ball", V(1, 1, 1), FIRE[n % 3 + 1], 0.1), at = V(0, 0, 0), age = 9, big = 1 }
	end
	local nextFlame, dropAt = 0, 0
	local arc = {}
	for n = 1, 7 do
		arc[n] = part("Ball", V(1, 1, 1), FIRE[math.abs(n - 4) % 3 + 1], 0.15)
	end

	-- Клетка с протоколом.
	local cage = shadowless(PetModel.make("Cage", function(k)
		for n = 0, 9 do
			local a = n * math.pi / 5
			k.up(math.cos(a) * 3, 2.2, math.sin(a) * 3, 4.4, 0.22, GOLD)
			k.box(math.cos(a) * 1.55, 5, math.sin(a) * 1.55, 3.4, 0.22, 0.22, GOLD, turn(0, -a, 0) * turn(0, 0, -0.42))
		end
		k.up(0, 0.15, 0, 0.3, 6.4, rgb(214, 160, 50)) k.up(0, 4.4, 0, 0.26, 6.3, rgb(214, 160, 50))
		k.egg(0, 6, 0, 1, 1, 1, RED) k.egg(0, 6.9, 0, 0.5, 0.9, 0.5, GOLD)
	end, 1.3))
	local post = part("Block", V(0.2, 0.2, 0.2), GOLD, 1)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(11, 3.6)
	gui.MaxDistance = 200
	gui.Parent = post
	local ticket = Instance.new("TextLabel")
	ticket.Size = UDim2.fromScale(1, 1)
	ticket.BackgroundColor3, ticket.TextColor3 = rgb(255, 244, 214), INK
	ticket.Font, ticket.TextScaled, ticket.Rotation = Enum.Font.GothamBlack, true, -4
	ticket.Parent = gui
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.12, 0)
	round.Parent = ticket
	local cageAge, cageAt, tickets = -1, V(0, 0, 0), 0

	-- Салют: три ракеты по 14 искр.
	local rockets = {}
	for n = 1, 3 do
		rockets[n] = {}
		for q = 1, 14 do
			rockets[n][q] = part("Ball", V(1, 1, 1), ({ GOLD, rgb(120, 220, 255), rgb(255, 130, 150), rgb(150, 235, 150) })[(n + q % 2) % 4 + 1], 0)
		end
	end
	local winAge = 0

	local function clear()
		joy, sold, cageAge, winAge = 99, 0, -1, 0
		table.clear(grown)
		cage.model.Parent, post.Parent = nil, nil
		for _, f in flames do
			f.age, f.part.Parent = 9, nil
		end
		for _, list in rockets do
			for _, p in list do
				p.Parent = nil
			end
		end
	end

	local frame = 0
	return {
		clear = clear,
		update = function(look: Look)
			local dt = math.min(look.dt, 0.1)
			local quiet, weak = calm(), Pace.feed(pace, look.dt)
			clock += dt
			joy += dt
			frame += 1
			fresh = 0
			if look.sold > sold then
				joy = 0
			end
			sold = look.sold
			local near = if weak then NEAR * 0.7 else NEAR
			local function close(s: Show.Spot, more: number): boolean
				return math.abs(s.x - look.focus.X) < near + more and math.abs(s.z - look.focus.Z) < near + more
			end

			-- Улица готовится к погоне.
			for _, s in spots do
				local on = look.alert >= s.from and look.ending ~= "win" and close(s, 0) and not (weak and s.n % 2 == 0)
				local thing = if on then body("t" .. s.n, function()
					return PetModel.make("Alert", function(k)
						(THINGS :: any)[s.kind](k, s.n)
					end)
				end) else built["t" .. s.n]
				if thing then
					local was = grown[s.n] or 0
					grown[s.n] = math.clamp(was + dt * (if on then 2.6 else -4), 0, 1)
					local k = grown[s.n]
					thing.model.Parent = if k > 0 then folder else nil
					-- Стоящие вещи не трогаем: двигаем, только пока растут или крутятся.
					if k > 0 and (k ~= was or s.kind == "beacon") then
						local roof = s.kind == "beacon" or s.kind == "siren"
						local base = move(s.x, if roof then height({ i = s.i, j = s.j - 1 } :: any) else 0, s.z - (if roof then 9.2 else 7.7))
						local pop = k * (1 + 0.5 * math.sin(k * math.pi))
						PetModel.place(thing, base, { spin = turn(0, clock * (if quiet then 0.8 else 4) + s.n, 0) }, pop)
					end
				end
			end

			-- Прожекторы: светят три ближних к камере.
			local best = {}
			if look.alert >= 3 and look.ending ~= "win" then
				for _, s in lamps do
					if close(s, 0) then
						table.insert(best, s)
					end
				end
				table.sort(best, function(a, b)
					local p, q = (a.x - look.focus.X) ^ 2 + (a.z - look.focus.Z) ^ 2, (b.x - look.focus.X) ^ 2 + (b.z - look.focus.Z) ^ 2
					return p < q or p == q and a.n < b.n
				end)
			end
			for n, beam in beams do
				local s = best[n]
				local lamp = if s then body("l" .. s.n, function()
					return PetModel.make("Lamp", function(k)
						k.up(0, 0.6, 0, 1.2, 2.4, INK)
						k.g("head")
						k.egg(0, 2, 0, 2.6, 2.4, 2.6, rgb(120, 130, 160)) k.tube(1.3, 2, 0, 0.8, 2.6, 2.6, GOLD) k.tube(1.75, 2, 0, 0.12, 2.1, 2.1, rgb(255, 250, 220), nil, M.Neon)
					end)
				end) else nil
				local shine = lamp ~= nil and not (weak and n > 1)
				beam.ray.Parent, beam.spot.Parent = if shine then folder else nil, if shine then folder else nil
				if lamp and s then
					local dx, dz = Show.sweep(s.n, clock, quiet)
					local top = height(s)
					local yaw = math.atan2(-dz, dx)
					lamp.model.Parent = folder
					PetModel.place(lamp, move(s.x, top, s.z), { head = turn(0, yaw, 0) })
					local from, to = V(s.x, top + 2, s.z), V(s.x + dx, 0.2, s.z + dz)
					local far = (to - from).Magnitude
					beam.ray.Size = V(far, 2.6, 2.6)
					beam.ray.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to) * turn(0, math.pi / 2, 0)
					beam.spot.CFrame = move(to.X, 0.16, to.Z) * UP
				end
			end
			for _, s in lamps do
				local lamp = built["l" .. s.n]
				if lamp and not (best[1] == s or best[2] == s or best[3] == s) then
					lamp.model.Parent = nil
				end
			end

			-- Болельщики: группа из трёх, на слабом телефоне по одному.
			for _, s in fans do
				local seen = close(s, 0)
				local far = math.sqrt((s.x - look.place.X) ^ 2 + (s.z - look.place.Z) ^ 2)
				local mood = Show.mood(look.ending, look.caught, look.danger, far, joy)
				for q = 1, 3 do
					local id = "f" .. s.n .. "_" .. q
					local on = seen and not (weak and q > 1)
					local who = if on then body(id, function()
						return PetModel.make("Fan", fan(s.n * 3 + q), 1.3)
					end) else built[id]
					if who then
						local born = who.model.Parent == nil
						who.model.Parent = if on then folder else nil
						-- Кто просто стоит, шевелится через кадр.
						if on and (born or mood ~= "idle" and mood ~= "sad" or (frame + q) % 3 == 0) then
							local y, arm = Show.fan(mood, clock, s.n * 3 + q, quiet)
							local x, z = s.x + (q - 2) * 4.7, s.z + 5
							local face = math.atan2(-(look.place.X - x), -(look.place.Z - z))
							local tilt = if mood == "sad" then turn(-0.22, 0, 0) else CFrame.identity
							local hands = if mood == "fear" then move(0, 0.35, -0.75) * turn(0.5, 0, 0) else move(0, -1.1 + arm * 1.5, 0)
							PetModel.place(who, move(x, height(s) + y, z) * turn(0, face, 0) * tilt, { arms = hands })
						end
					end
				end
			end

			-- Рывок: по два язычка огня под колёсами и дуга за роботом.
			local flat = move(look.place.X, 0, look.place.Z) * look.place.Rotation
			if look.dash and clock >= dropAt then
				dropAt = clock + (if weak then 0.07 else 0.035)
				for s = -1, 1, 2 do
					nextFlame = nextFlame % #flames + 1
					local f = flames[nextFlame]
					f.at, f.age, f.big = (flat * move(s * 1.1, 0.4, 1.8)).Position, 0, 2.1 + 0.6 * math.sin(nextFlame * 2.3)
				end
			end
			for _, f in flames do
				if f.age < 9 then
					f.age += dt
					local k = Show.flame(f.age)
					if k <= 0 and f.age > 0.1 then
						f.age, f.part.Parent = 9, nil
					else
						f.part.Parent = folder
						f.part.Size = Vector3.one * math.max(f.big * k, 0.05)
						f.part.CFrame = move(f.at + V(0, k * 0.5 + f.age * 1.6, 0))
					end
				end
			end
			for n, p in arc do
				p.Parent = if look.dash then folder else nil
				if look.dash then
					local a = (n - 4) * 0.36
					local lick = if quiet then 1 else 0.8 + 0.35 * math.sin(clock * 30 + n * 2)
					p.Size = Vector3.one * (2.3 - math.abs(n - 4) * 0.36) * lick
					p.CFrame = flat * move(math.sin(a) * 3.1, 0.9, 0.6 + math.cos(a) * 2.4)
				end
			end

			-- Поймали: клетка, протокол и никакой тряски.
			local held = look.caught or look.ending == "lose"
			if held and cageAge < 0 then
				cageAge, cageAt = 0, V(look.place.X, 0, look.place.Z)
				tickets = tickets % #Show.TICKETS + 1
				ticket.Text = Show.TICKETS[tickets]
			elseif not held and cageAge >= 0 then
				cageAge = -1
				cage.model.Parent, post.Parent = nil, nil
			end
			if held then
				cageAge += dt
				local y = if quiet then 0 else Show.cage(cageAge)
				cage.model.Parent = folder
				PetModel.place(cage, move(cageAt + V(0, y, 0)), {})
				post.Parent = if look.caught and cageAge > 0.2 then folder else nil
				post.CFrame = move(cageAt + V(0, 12.5, 0))
			end

			-- Победа: салют над складом.
			winAge = if look.ending == "win" then winAge + dt else 0
			for n, list in rockets do
				local x, y, z, open = nil, nil, nil, nil
				if winAge > 0 and not (weak and n > 1) then
					x, y, z, open = Show.salute(n - 1, winAge)
				end
				for q, p in list do
					p.Parent = if x and (q == 1 or (open :: number) > 0) then folder else nil
					if x and p.Parent then
						local a, up = q * 2.4, (q - 7.5) / 7
						local side = math.sqrt(math.max(1 - up * up, 0))
						local wide = (open :: number) * (if quiet then 4.5 else 8)
						p.Size = Vector3.one * math.max(if open == 0 then 0.8 else 1.9 * (1 - (open :: number) ^ 3), 0.05)
						p.CFrame = move(look.place.X + x + math.cos(a) * side * wide, (y :: number) + up * wide, look.place.Z + (z :: number) + math.sin(a) * side * wide)
					end
				end
			end
		end,
	}
end

return ChaseLife
