-- Живые мелочи «Аула над облаками» (klarik9107): облака, дым, флаги, ковры, овцы, орёл, речка, окна к вечеру, самовар и ворота.
-- Только картинка: никто не мешает ехать и ничего не решает в игре.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Aul = require(Shared:WaitForChild("Aul")) :: any
local Level = require(Shared:WaitForChild("Level")) :: any
local PetModel = require(Shared:WaitForChild("PetModel"))
local Beasts = require(script.Parent:WaitForChild("Beasts"))
local MapKit = require(script.Parent:WaitForChild("MapKit"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local PI = math.pi
local UP = turn(0, 0, PI / 2)
local WHITE, WOOD, BRASS, STONE = rgb(250, 250, 255), rgb(134, 90, 60), rgb(236, 176, 84), rgb(206, 182, 146)

local AulLife = {}

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Дым из трубы: три клуба по очереди поднимаются и тают.
function AulLife.smoke(kit: MapKit.Kit, place: CFrame, n: number)
	for k = 0, 2 do
		local puff = kit.make("Egg", V(1, 1, 1), place, rgb(236, 232, 238))
		puff.CastShadow = false
		kit.live(function(t)
			local a = (t * 0.22 + k / 3 + n * 0.17) % 1
			local size = (0.9 + a * 2.4) * (1 - a ^ 5) -- тает, уменьшаясь: прозрачный дым телефону дорог
			puff.Size = V(size, size * 0.8, size)
			puff.CFrame = place * at(a * a * 4 + math.sin(t + k) * 0.2, a * 7, 0)
		end, 2, place.Position, 5)
	end
end

-- Флажок на башне: четыре куска ткани, волна бежит от древка.
function AulLife.flag(kit: MapKit.Kit, place: CFrame, seed: number)
	kit.make("Block", V(0.3, 5, 0.3), place * at(0, 2, 0), WOOD, M.Wood)
	kit.make("Ball", V(0.7, 0.7, 0.7), place * at(0, 4.7, 0), BRASS, M.Metal)
	local cloth = {}
	for k = 1, 4 do
		cloth[k] = kit.make("Block", V(1.2, 2.2 - k * 0.3, 0.14), place, if k % 2 == 0 then rgb(250, 206, 92) else rgb(214, 66, 62), M.Fabric)
	end
	kit.live(function(t)
		local joint = place * at(0.1, 3.4, 0) * turn(0, 0.3 + math.sin(t * 0.4 + seed) * 0.3, 0)
		for k, part in cloth do
			joint *= turn(0, math.sin(t * 4.4 - k * 1.1 + seed) * 0.28, 0)
			part.CFrame = joint * at(0.6, 0, 0)
			joint *= at(1.15, 0, 0)
		end
	end, 1, place.Position, 5)
end

-- Облака ниже аула: медленно плывут и возвращаются с другой стороны.
local function clouds(kit: MapKit.Kit)
	local random = Random.new(77)
	for n = 1, 34 do
		local wide = random:NextNumber(26, 52)
		local x, y, z = random:NextNumber(-170, 170), random:NextNumber(-40, -25), -150 + n * 8.6
		local puffs = {}
		for k = 0, 2 do
			local size = wide * (1 - k * 0.26)
			local puff = kit.make("Egg", V(size, size * 0.3, size * 0.62), at(x, y, z), WHITE:Lerp(rgb(255, 214, 196), k * 0.28)) -- непрозрачные: стекло и дым на телефоне дорогие
			puffs[k + 1] = { part = puff, off = V((k - 0.6) * wide * 0.36, k * wide * 0.05, (k % 2 - 0.5) * wide * 0.2) }
		end
		local speed = random:NextNumber(0.8, 2)
		kit.live(function(t)
			local now = (x + t * speed + 190) % 380 - 190
			for _, p in puffs do
				p.part.CFrame = at(now + p.off.X, y + p.off.Y + math.sin(t * 0.3 + n) * 0.5, z + p.off.Z)
			end
		end, 3)
	end
end

-- Ковры сушатся на верёвках и качаются от ветра. Каждый: два куска, нижний отстаёт.
local function rugs(kit: MapKit.Kit)
	local COLORS = { { rgb(176, 48, 56), rgb(246, 206, 120) }, { rgb(38, 96, 130), rgb(240, 226, 196) }, { rgb(120, 52, 96), rgb(250, 178, 92) } }
	for n, line in { { -59, 56, -47, 56.6 }, { -94, 15.6, -94, 27 }, { -28, -36, -28, -48 }, { 92, -48, 92, -36 } } do
		local a, b = V(line[1], 6, line[2]), V(line[3], 6, line[4])
		for _, p in { a, b } do
			kit.make("Block", V(0.4, 6.4, 0.4), at(p.X, 3.2, p.Z), WOOD, M.Wood)
		end
		kit.make("Block", V(0.12, 0.12, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(226, 210, 180))
		for k = 1, 2 do
			local place = CFrame.lookAt(a:Lerp(b, k / 2 - 0.25), b) * turn(0, PI / 2, 0)
			local color = COLORS[(n + k) % 3 + 1]
			local parts = {}
			for half = 0, 1 do
				parts[half * 3 + 1] = { half, at(0, -1, 0), kit.make("Block", V(4, 2.05, 0.16), place, color[1], M.Fabric) }
				parts[half * 3 + 2] = { half, at(0, -1, 0) * turn(0, 0, PI / 4), kit.make("Block", V(1.1, 1.1, 0.24), place, color[2], M.Fabric) }
				parts[half * 3 + 3] = { half, at(0, if half == 0 then -0.3 else -1.8, 0), kit.make("Block", V(4, 0.24, 0.24), place, color[2], M.Fabric) }
			end
			kit.live(function(t)
				local wind = math.sin(t * 1.5 + n * 2 + k * 0.7) * 0.16 + 0.12
				local top = place * turn(wind, 0, 0)
				local low = top * at(0, -2, 0) * turn(wind * 0.8 + math.sin(t * 2.6 + k) * 0.1, 0, 0)
				for _, p in parts do
					p[3].CFrame = (if p[1] == 0 then top else low) * p[2]
				end
			end, 1, place.Position, 4)
		end
	end
end

-- Овцы пасутся и отбегают от машины, потом возвращаются на своё место.
local function sheep(kit: MapKit.Kit)
	for n, home in { { -50, 86 }, { -44, 88 }, { -38, 86 }, { 54, 86 }, { -36, -38 }, { -31, -40 }, { -40, -36 }, { 85, -46 }, { 71, -36 }, { -86, 24 }, { 20, -1 } } do
		local parts: { { any } } = {}
		local function part(shape: string, size: Vector3, place: CFrame, color: Color3, head: boolean?)
			table.insert(parts, { kit.make(shape, size, place, color), place, head or false })
		end
		local wool = if n % 5 == 0 then rgb(92, 78, 82) else rgb(250, 244, 232)
		local face = if n % 5 == 0 then rgb(236, 222, 206) else rgb(80, 66, 72)
		part("Egg", V(2, 1.7, 2.6), at(0, 1.5, 0), wool)
		for k = 0, 4 do
			local a = k / 5 * PI * 2
			part("Ball", V(1.1, 1.1, 1.1), at(math.cos(a) * 0.7, 1.9, math.sin(a) * 0.95), wool)
		end
		for _, x in { -0.5, 0.5 } do
			for _, z in { -0.8, 0.8 } do
				part("Block", V(0.32, 0.9, 0.32), at(x, 0.45, z), face)
			end
			part("Egg", V(0.7, 0.3, 0.4), at(x * 1.3, 2.1, -1.6) * turn(0, 0, x * 0.6), face, true)
			part("Ball", V(0.24, 0.24, 0.24), at(x * 0.5, 2.1, -2.1), WHITE, true)
		end
		part("Egg", V(0.9, 0.9, 1.2), at(0, 1.9, -1.6), face, true)
		part("Ball", V(0.9, 0.9, 0.9), at(0, 2.4, -1.3), wool, true)

		local skin: any = PetModel.make("Sheep", function() end, 1) -- руно и копыта из Fauna, как будут готовы
		skin.model.Parent = parts[1][1].Parent
		Beasts.dress(skin, "sheep", if n % 5 == 0 then 2 else 1, function()
			for _, p in parts do p[1]:Destroy() end
			table.clear(parts)
		end)

		local spot, look, fear = V(home[1], 0, home[2]), n * 1.7, 0
		local base = spot
		kit.live(function(t, dt, robots)
			local push = Vector3.zero
			for _, robot in robots do
				local away = V(spot.X - robot.at.X, 0, spot.Z - robot.at.Z)
				if away.Magnitude < 11 and away.Magnitude > 0.1 and robot.speed.Magnitude > 3 then
					push += away.Unit * (11 - away.Magnitude)
				end
			end
			local want = Vector3.zero
			if push.Magnitude > 0.5 then
				fear = 1.6
				want = push.Unit * 15
			else
				fear -= dt
				local back = base - spot
				if fear < 0 and back.Magnitude > 0.6 then
					want = back.Unit * 3
				end
			end
			if want.Magnitude > 0 then
				local after = spot + want * dt
				if not Level.blocked(after.X, after.Z, 2) then
					spot = after
				end
				local turnTo = math.atan2(-want.X, -want.Z)
				look += ((turnTo - look + PI) % (PI * 2) - PI) * math.min(dt * 8, 1)
			end
			local run = want.Magnitude / 15
			local jump = math.abs(math.sin(t * 12 + n)) * 0.7 * run
			local eat = if run > 0 then 0 else math.max(0, math.sin(t * 0.7 + n * 2)) * 0.5
			local body = at(spot.X, jump, spot.Z) * turn(0, look, 0) * turn(math.sin(t * 12 + n) * 0.14 * run, 0, 0)
			if skin.real then
				PetModel.place(skin, body, { head = turn(-eat * 2.1 + math.sin(t * 5) * 0.03 * eat, math.sin(t * 0.6 + n) * 0.4 * (1 - eat * 2), 0) })
			end
			for _, p in parts do
				p[1].CFrame = body * (if p[3] then at(0, 1.6, -1) * turn(-eat, 0, 0) * at(0, -1.6, 1) else CFrame.identity) * p[2]
			end
		end)
	end
end

-- Орёл кружит над башней: то машет, то парит.
local function eagle(kit: MapKit.Kit)
	local parts: { { any } } = {}
	local function part(shape: string, size: Vector3, place: CFrame, color: Color3, wing: number)
		table.insert(parts, { kit.make(shape, size, place, color), place, wing })
	end
	local brown, dark = rgb(128, 84, 56), rgb(86, 58, 48)
	part("Egg", V(1.3, 1.2, 3), CFrame.identity, brown, 0)
	part("Egg", V(1, 1, 1.1), at(0, 0.3, -1.7), WHITE, 0)
	part("Wedge", V(0.4, 0.5, 0.8), at(0, 0.2, -2.4) * turn(0, 0, 0), BRASS, 0)
	part("Block", V(1.7, 0.16, 1.4), at(0, 0, 1.9), WHITE, 0)
	for _, s in { -1, 1 } do
		part("Block", V(3, 0.2, 1.7), at(s * 1.9, 0.2, 0), brown, s)
		part("Block", V(2.2, 0.18, 1.3), at(s * 4.3, 0.2, 0.2), dark, s)
		for k = 0, 2 do
			part("Block", V(1.2, 0.12, 0.34), at(s * 5.7, 0.2, -0.2 + k * 0.45) * turn(0, -s * (k - 1) * 0.2, 0), dark, s)
		end
	end
	local skin: any = PetModel.make("Eagle", function() end, 1)
	skin.model.Parent = parts[1][1].Parent
	Beasts.dress(skin, "flyer", 5, function()
		for _, p in parts do p[1]:Destroy() end
		table.clear(parts)
	end)
	local center = Aul.round[1]
	kit.live(function(t)
		local a = t * 0.34
		local flap = math.max(0, math.sin(t * 0.5)) * math.sin(t * 7) * 0.5 + 0.12
		local place = at(center.x + math.cos(a) * 22, 25 + math.sin(t * 0.6) * 2, center.z - 4 + math.sin(a) * 15) * turn(0, -a + PI, 0) * turn(0, 0, 0.3)
		if skin.real then
			PetModel.place(skin, place, { wingL = turn(0, 0, -flap), wingR = turn(0, 0, flap) })
		end
		for _, p in parts do
			p[1].CFrame = place * turn(0, 0, p[3] * flap) * p[2]
		end
	end)
end

-- Горная речка: падает с гор, бежит под мостом и срывается в облака.
local function river(kit: MapKit.Kit)
	local WATER, FOAM = rgb(86, 178, 222), rgb(226, 246, 255)
	local function middle(z: number): number
		return math.sin(z * 0.085) * 8
	end
	for z = -84, -18, 4 do
		local a, b = V(middle(z), -11.2, z), V(middle(z + 4), -11.2, z + 4)
		kit.make("Block", V(9, 0.3, (b - a).Magnitude + 1.4), CFrame.lookAt((a + b) / 2, b), WATER, M.Glass)
		for _, s in { -1, 1 } do
			kit.make("Egg", V(2.4, 1.6, 2.2), at(middle(z) + s * (5 + z % 3 * 0.3), -11.2, z + s), rgb(146, 140, 146), M.Slate)
		end
	end
	for n = 0, 13 do -- гребешки
		local foam = kit.make("Egg", V(1.8, 0.24, 0.6), at(0, -11, 0), FOAM, M.Neon)
		kit.live(function(t)
			local z = -86 + (t * 9 + n * 5) % 70
			foam.CFrame = at(middle(z) + math.sin(n * 2.3) * 3, -10.98, z) * turn(0, math.cos(z * 0.085) * 0.6, 0)
		end, 1, V(0, -11, -51), 36)
	end
	-- Водопады: сверху в ущелье и дальше вниз, в облака
	for n, fall in { { middle(-85), -86, -11, 30 }, { middle(-13), -13.4, -40, 29 } } do
		kit.make("Block", V(8, fall[4], 0.8), at(fall[1], fall[3] + fall[4] / 2, fall[2]), WATER, M.Glass, 0.1)
		for k = 0, 5 do
			local drop = kit.make("Block", V(0.8, 5, 0.3), at(0, 0, 0), FOAM, M.Neon)
			kit.live(function(t)
				local a = (t * 0.9 + k * 0.37) % 1
				drop.CFrame = at(fall[1] - 3 + k * 1.2, fall[3] + fall[4] * (1 - a), fall[2] + 0.5)
				drop.Color = FOAM:Lerp(WATER, math.abs(a - 0.5) * 1.8) -- у краёв сливается с водой
			end, 1, V(fall[1], fall[3] + fall[4] / 2, fall[2]), 16)
		end
		for k = 0, 3 do
			local mist = kit.make("Egg", V(5, 2.4, 3), at(fall[1] - 4 + k * 2.6, fall[3] + 0.6, fall[2] + 1.6), rgb(226, 242, 250))
			mist.CastShadow = false
			kit.live(function(t)
				mist.Size = V(5, 2.4, 3) * (1 + math.sin(t * 2.2 + k * 1.7 + n) * 0.16)
			end, 2, mist.Position, 4)
		end
	end
	-- Скала, с которой льётся верхний водопад
	for n = -2, 2 do
		kit.make("Block", V(11, 34 - math.abs(n) * 3, 14), at(middle(-85) + n * 10, 3 - math.abs(n) * 1.5, -94 - n % 2 * 2) * turn(0, n * 0.12, 0), if n % 2 == 0 then rgb(118, 110, 116) else rgb(132, 122, 122), M.Slate)
		if n ~= 0 then
			kit.make("Block", V(11.6, 1.2, 14.6), at(middle(-85) + n * 10, 20.4 - math.abs(n) * 3, -94 - n % 2 * 2) * turn(0, n * 0.12, 0), rgb(126, 168, 92), M.Grass)
		end
	end
end

-- К вечеру в ауле зажигают окна: чем дальше смена, тем больше огней.
local function evening(kit: MapKit.Kit, windows: { any })
	local lit = -1
	kit.live(function(_, _, robots)
		local want = math.floor(#windows * math.clamp((#robots - 2) / 5, 0, 1))
		if want ~= lit then
			lit = want
			for n, pane in windows do
				local on = (n * 7 % #windows) < want
				pane.Color = if on then rgb(255, 208, 116) else rgb(110, 150, 180)
				pane.Material = if on then M.Neon else M.SmoothPlastic
			end
		end
	end, 10)
end

-- Чай на крыше гостевого дома: ковёр, подушки, столик и самовар с паром.
local function samovar(kit: MapKit.Kit)
	local house = Aul.houses[3]
	local base = at(house.x + 3, 9.7, house.z)
	kit.make("Block", V(11, 0.2, 8), base, rgb(168, 44, 58), M.Fabric)
	kit.make("Block", V(9.6, 0.22, 6.6), base, rgb(240, 200, 116), M.Fabric)
	kit.make("Block", V(8.8, 0.24, 5.8), base, rgb(60, 92, 130), M.Fabric)
	kit.make("Cylinder", V(0.4, 4.4, 4.4), base * at(0, 1.1, 0) * UP, WOOD, M.Wood)
	kit.make("Cylinder", V(1, 1.4, 1.4), base * at(0, 0.5, 0) * UP, WOOD, M.Wood)
	for n = 0, 4 do
		local a = n / 5 * PI * 2 + 0.3
		kit.make("Egg", V(2, 0.8, 2), base * at(math.cos(a) * 3.9, 0.5, math.sin(a) * 2.9), ({ rgb(230, 90, 80), rgb(70, 160, 150), rgb(250, 190, 90), rgb(150, 90, 160), rgb(90, 140, 210) })[n + 1], M.Fabric)
		kit.make("Cylinder", V(0.5, 0.5, 0.5), base * at(math.cos(a) * 1.6, 1.5, math.sin(a) * 1.6) * UP, rgb(214, 110, 50), M.Glass)
	end
	kit.make("Egg", V(1.9, 2.2, 1.9), base * at(0, 2.5, 0), BRASS, M.Metal)
	kit.make("Cylinder", V(0.5, 1.4, 1.4), base * at(0, 1.5, 0) * UP, BRASS, M.Metal)
	kit.make("Cylinder", V(0.5, 1.1, 1.1), base * at(0, 3.6, 0) * UP, BRASS, M.Metal)
	kit.make("Egg", V(1, 0.9, 1), base * at(0, 4.2, 0), rgb(214, 74, 66))
	kit.make("Block", V(0.3, 0.3, 0.9), base * at(0, 2, 1.2), BRASS, M.Metal)
	for _, s in { -1, 1 } do
		kit.make("Block", V(0.6, 0.24, 0.24), base * at(s * 1.1, 2.8, 0), WOOD, M.Wood)
	end
	AulLife.smoke(kit, base * at(0, 4.8, 0), 3)
end

-- Каменные ворота на въезде: створки открываются, когда открылась карта, с арки взлетают голуби.
local function gate(kit: MapKit.Kit)
	for _, s in { -1, 1 } do
		kit.make("Block", V(3.4, 11, 4), at(s * 9.4, 5.5, 97), STONE, M.Brick)
		kit.make("Block", V(4.2, 1, 4.8), at(s * 9.4, 11.4, 97), rgb(226, 208, 176), M.Slate)
		kit.make("Wedge", V(3.4, 2.6, 2.4), at(s * 9.4, 13.2, 98.2) * turn(0, PI, 0), rgb(118, 110, 116), M.Slate)
		kit.make("Wedge", V(3.4, 2.6, 2.4), at(s * 9.4, 13.2, 95.8), rgb(118, 110, 116), M.Slate)
	end
	for n = -3, 3 do
		local a = n / 3 * 1.1
		kit.make("Block", V(3.6, 2.6, 3.4 + n % 2 * 0.1), at(math.sin(a) * 8.6, 6.4 + math.cos(a) * 4.8, 97) * turn(0, 0, -a), if n % 2 == 0 then STONE else rgb(190, 164, 130), M.Brick)
	end
	kit.make("Block", V(16, 0.6, 22), at(0, -0.3, 106), rgb(204, 186, 154), M.Cobblestone)
	local doors = {}
	for _, s in { -1, 1 } do
		doors[s] = {}
		for k = 0, 2 do
			table.insert(doors[s], { kit.make("Block", V(2.4, 8 + k * 0.5, 0.5), at(0, 0, 0), WOOD:Lerp(rgb(170, 84, 60), k * 0.2), M.WoodPlanks), at(-s * (1.3 + k * 2.4), 4 + k * 0.25, 0) })
		end
		table.insert(doors[s], { kit.make("Block", V(7, 0.5, 0.7), at(0, 0, 0), rgb(84, 80, 92), M.Metal), at(-s * 3.7, 2.4, 0) })
		table.insert(doors[s], { kit.make("Block", V(7, 0.5, 0.7), at(0, 0, 0), rgb(84, 80, 92), M.Metal), at(-s * 3.7, 6.2, 0) })
	end
	local doves = {}
	for n = 1, 6 do
		local dove = { body = kit.make("Egg", V(0.8, 0.8, 1.4), at(0, 0, 0), WHITE), wings = {} :: any, home = V(-7.5 + n * 2.2, 12.2 - math.abs(n - 3.5) * 0.5, 96) }
		for _, s in { -1, 1 } do
			dove.wings[s] = kit.make("Block", V(1.3, 0.12, 0.8), at(0, 0, 0), rgb(226, 232, 244))
		end
		doves[n] = dove
	end
	local start, still = 99, false
	kit.shown(function()
		start, still = 0, false
	end)
	kit.live(function(t, dt)
		if still then
			return -- ворота открыты, голуби сели
		end
		start += dt
		still = start > 12
		local open = smooth((start - 0.3) / 1.6)
		for s, door in doors do
			local hinge = at(s * 7.6, 0, 96.4) * turn(0, -s * open * 1.75, 0)
			for _, p in door do
				p[1].CFrame = hinge * p[2]
			end
		end
		for n, dove in doves do
			local a = math.clamp((start - 0.6 - n * 0.12) / 9, 0, 1) -- круг над площадью и обратно на арку
			local away = math.sin(a * PI)
			local round = a * PI * 4 + n * 0.5
			local fly = if a > 0 and a < 1 then 1 else 0
			local place = at(dove.home + V(math.sin(round) * 26 * away, 13 * away, -30 * away + math.cos(round) * 14 * away)) * turn(0, round * fly + PI, 0)
			dove.body.CFrame = place
			for _, s in { -1, 1 } do
				dove.wings[s].CFrame = place * turn(0, 0, s * (if fly > 0 then math.sin(t * 18 + n) * 0.8 else -1.1)) * at(s * 0.8, 0.1, 0)
			end
		end
	end)
end

function AulLife.build(kit: MapKit.Kit, windows: { any })
	clouds(kit)
	rugs(kit)
	sheep(kit)
	eagle(kit)
	river(kit)
	evening(kit, windows)
	samovar(kit)
	gate(kit)
end

return AulLife
