-- Живые мелочи «Шахты самоцветов» (klarik9107): подъёмник, река, вагонетка, летучие мыши, капли, фонари, грибы и пыль с потолка.
-- Только картинка: никто не мешает ехать и ничего не решает в игре.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Mine = require(Shared:WaitForChild("Mine")) :: any
local MapKit = require(script.Parent:WaitForChild("MapKit"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local PI = math.pi
local UP = turn(0, 0, PI / 2)
local BRASS, STEEL, DARK, WOOD = rgb(190, 132, 74), rgb(109, 132, 152), rgb(37, 47, 65), rgb(120, 84, 62)

local MineLife = {}

type Crystal = (base: CFrame, tall: number, wide: number, color: Color3, neon: boolean?) -> ()

-- Мастерские: середина, цвет камня. Порядок как в Mine.routes.
local SHOPS = {
	{ -63, -63, rgb(170, 110, 240) },
	{ 0, -65, rgb(70, 220, 150) },
	{ 64, -64, rgb(245, 96, 118) },
	{ -83, -21, rgb(245, 190, 90) },
	{ 83, 22, rgb(200, 230, 255) },
	{ -64, 62, rgb(96, 166, 250) },
	{ 64, 62, rgb(255, 150, 70) },
	{ 0, 31, rgb(90, 210, 190) },
}

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Мерцание: у каждой мастерской свой огонёк и искры, дышат вразнобой.
local function sparkle(kit: MapKit.Kit)
	for n, shop in SHOPS do
		local core = kit.make("Ball", V(1.2, 1.2, 1.2), at(shop[1], 7.5, shop[2]), shop[3], M.Neon, 0.35)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = shop[3], 26, 1, false
		light.Parent = core
		local dust = Instance.new("ParticleEmitter")
		dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		dust.Color = ColorSequence.new(shop[3], rgb(255, 255, 255))
		dust.Size = NumberSequence.new(0.5, 0)
		dust.Lifetime = NumberRange.new(1.4, 2.6)
		dust.Speed = NumberRange.new(1, 3)
		dust.SpreadAngle = Vector2.new(180, 180)
		dust.LightEmission = 0.6
		dust.Rate = 5
		dust.Parent = core
		kit.live(function(t)
			local k = 0.5 + 0.5 * math.sin(t * (0.7 + n * 0.09) + n * 1.9)
			light.Brightness = 0.5 + 0.9 * k
			core.Transparency = 0.75 - 0.5 * k
		end, 2)
	end
end

-- Река на дне провалов: течёт на юг, под мостом её не видно.
local function river(kit: MapKit.Kit)
	kit.make("Block", V(21, 0.6, 84), at(0, -7.4, 0), rgb(34, 116, 156), M.Glass, 0.1)
	kit.make("Block", V(9, 0.62, 84), at(1.5, -7.36, 0), rgb(48, 152, 186), M.Glass, 0.25)
	local glints = {}
	for n = 1, 22 do
		glints[n] = kit.make("Egg", V(0.5 + n % 3 * 0.35, 0.12, 2.6 + n % 4), CFrame.identity, rgb(170, 240, 255), M.Neon)
	end
	kit.live(function(t)
		for n, glint in glints do
			local z = (n * 17.3 + t * (6 + n % 3 * 1.6)) % 84 - 42
			glint.CFrame = at((n * 7.7) % 18 - 9 + math.sin(t * 0.8 + n) * 1.2, -7.02, z) * turn(0, math.sin(t + n) * 0.2, 0)
			glint.Color = rgb(74, 172, 206):Lerp(rgb(186, 246, 255), 0.5 + 0.5 * math.sin(t * 2.2 + n * 1.3)) -- цвет вместо прозрачности: телефону легче
		end
	end, 1, V(0, -7, 0), 44)
end

-- Рельсы идут по уступам над картой: выезд из одного туннеля, въезд в другой.
local RAIL = { { -97, 48 }, { -97, -76 }, { -92, -90 }, { -78, -97 }, { 78, -97 }, { 92, -90 }, { 97, -76 }, { 97, 48 } }
local HIGH = 10.8
local function railway(kit: MapKit.Kit, crystal: Crystal)
	local starts, total = {}, 0
	for n = 1, #RAIL - 1 do
		local a, b = V(RAIL[n][1], HIGH, RAIL[n][2]), V(RAIL[n + 1][1], HIGH, RAIL[n + 1][2])
		local long = (b - a).Magnitude
		starts[n] = { from = total, long = long, a = a, b = b }
		total += long
		local place = CFrame.lookAt((a + b) / 2, b)
		for _, s in { -1, 1 } do
			kit.make("Block", V(0.24, 0.3, long + 0.4), place * at(s * 1.1, 0, 0), STEEL, M.Metal)
		end
		for k = 0, long // 3 do
			kit.make("Block", V(3.4, 0.24, 0.7), CFrame.lookAt(a, b) * at(0, -0.26, -k * 3 - 0.8), WOOD, M.Wood)
		end
		for k = 0, long // 14 do
			for _, s in { -1, 1 } do
				kit.make("Block", V(0.7, HIGH + 1, 0.7), CFrame.lookAt(a, b) * at(s * 1.4, -HIGH / 2 - 0.6, -k * 14 - 2) * turn(0, 0, s * 0.05), WOOD, M.Wood)
			end
		end
	end
	for n, stop in { RAIL[1], RAIL[#RAIL] } do -- входы в туннели
		local x, z = stop[1], stop[2]
		kit.make("Block", V(7.4, 12, 8), at(x + (if n == 1 then -1 else 1), 9, z + 4), rgb(60, 65, 87), M.Slate)
		kit.make("Block", V(4.4, 5, 0.4), at(x, HIGH + 2.2, z), rgb(16, 16, 28))
		for _, s in { -1, 1 } do
			kit.make("Block", V(0.8, 6, 0.8), at(x + s * 2.6, HIGH + 2.6, z - 0.3), WOOD, M.Wood)
		end
		kit.make("Block", V(6.6, 0.9, 0.9), at(x, HIGH + 5.6, z - 0.3), WOOD, M.Wood)
	end

	-- Три вагонетки: в каждой свои камни
	local cars = {}
	for n = 1, 3 do
		local car = Instance.new("Model")
		car.Name = "Cart"
		local function part(shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?)
			MapKit.part(shape, size, place, color, material, 0, car)
		end
		part("Block", V(3, 0.4, 4.2), at(0, 0.9, 0), DARK, M.Metal)
		for _, s in { -1, 1 } do
			part("Block", V(0.3, 1.8, 4.2), at(s * 1.5, 1.9, 0) * turn(0, 0, -s * 0.16), BRASS, M.Metal)
			part("Block", V(3, 1.8, 0.3), at(0, 1.9, s * 2.05), BRASS, M.Metal)
			for _, z in { -1.3, 1.3 } do
				part("Cylinder", V(0.4, 1.1, 1.1), at(s * 1.2, 0.55, z), STEEL, M.Metal)
			end
		end
		for k = 1, 4 do
			local gem = SHOPS[(n * 3 + k) % #SHOPS + 1][3]
			part("Block", V(1, 1.7, 1), at(k % 2 * 1.2 - 0.6, 2.7, k // 3 * 1.7 - 0.8) * turn(0.4 * k, k, 0.5), gem)
		end
		car.WorldPivot = CFrame.identity
		car.Parent = kit.folder
		cars[n] = car
	end
	local function where(far: number): (Vector3, Vector3)
		for _, s in starts do
			if far <= s.from + s.long then
				local k = math.max(far - s.from, 0) / s.long
				return s.a:Lerp(s.b, k), (s.b - s.a).Unit
			end
		end
		local last = starts[#starts]
		return last.b, (last.b - last.a).Unit
	end
	kit.live(function(t)
		for n, car in cars do
			local far = (t * 15) % (total + 90) - (n - 1) * 5.4 -- 90 studs едут внутри горы
			local inside = far < 0 or far > total
			car.Parent = if inside then nil else kit.folder
			if not inside then
				local a, way = where(far)
				local b = where(math.min(far + 2, total))
				local look = if (b - a).Magnitude > 0.1 then b - a else way
				car:PivotTo(CFrame.lookAt(a, a + look) * at(0, 0.12 + 0.05 * math.sin(t * 21 + n), 0))
			end
		end
	end)
end

-- Летучие мыши спят на скалах. Машина рядом: разлетаются, а потом возвращаются.
local function bats(kit: MapKit.Kit)
	local flocks = { { 40, -22, 7.6 }, { -40, 21, 7 }, { -36, -94, 8 }, { 37, 95, 8 } }
	for f, spot in flocks do
		local home = V(spot[1], spot[3], spot[2])
		local list = {}
		for n = 1, 4 do
			local body = kit.make("Egg", V(0.8, 0.9, 1.2), at(home), rgb(66, 52, 86))
			local wings = {}
			for s = 1, 2 do
				wings[s] = kit.make("Block", V(1.5, 0.1, 0.9), at(home), rgb(98, 76, 124))
			end
			local eyes = kit.make("Block", V(0.5, 0.16, 0.1), at(home), rgb(255, 220, 120), M.Neon)
			list[n] = { body = body, wings = wings, eyes = eyes }
		end
		local away, wake = 0, 0 -- away: насколько улетели, wake: сколько ещё летать
		kit.live(function(t, dt, robots)
			for _, robot in robots do
				if robot.speed.Magnitude > 4 and (V(robot.at.X, 0, robot.at.Z) - V(home.X, 0, home.Z)).Magnitude < 20 then
					wake = 5
				end
			end
			wake = math.max(wake - dt, 0)
			away += ((if wake > 0 then 1 else 0) - away) * math.min(dt * (if wake > 0 then 3 else 0.9), 1)
			for n, bat in list do
				local a = t * (1.6 + n * 0.17) + n * 1.6 + f
				local sit = home + V((n - 2.5) * 1.3, 0, (n % 2) * 1.2 - 0.6)
				local fly = home + V(math.cos(a) * (6 + n * 1.4), 5 + n + math.sin(a * 1.7) * 1.4, math.sin(a) * (6 + n * 1.4))
				local place = at(sit:Lerp(fly, away)) * turn(0, -a * away + n, 0)
				local flap = if away > 0.08 then math.sin(t * 22 + n) * 0.8 else -1.15 -- сидя крылья сложены
				bat.body.CFrame = place
				bat.eyes.CFrame = place * at(0, 0.12, -0.6)
				bat.eyes.Transparency = if away > 0.08 then 0 else 1 -- во сне глаза закрыты
				for s, wing in bat.wings do
					local side = if s == 1 then -1 else 1
					wing.CFrame = place * at(side * 0.35, 0.1, 0) * turn(0, 0, side * flap) * at(side * 0.75, 0, 0)
				end
			end
		end)
	end
end

-- Капли падают с потолка в лужи, по луже идёт круг.
local function drips(kit: MapKit.Kit)
	for n, spot in { { -58, -30 }, { 52, -12 }, { -22, -14 }, { 24, 16 }, { -52, 32 }, { 52, 34 }, { -30, 88 }, { 30, -88 }, { 88, 60 }, { -88, 14 } } do
		local floor = at(spot[1], 0.2, spot[2])
		kit.make("Egg", V(5.6, 0.07, 4.2), floor * turn(0, n, 0), rgb(70, 108, 138))
		local drop = kit.make("Egg", V(0.34, 0.9, 0.34), floor, rgb(180, 235, 255), M.Neon)
		local ring = kit.make("Cylinder", V(0.04, 1, 1), floor * at(0, 0.06, 0) * UP, rgb(200, 240, 255), M.Neon, 1)
		local every = 2.2 + n * 37 % 10 * 0.17
		kit.live(function(t)
			local k = (t + n * 0.71) % every
			drop.CFrame = floor * at(0, math.max(30 - 30 * (k / 0.75) ^ 2, 0), 0)
			drop.Transparency = if k < 0.75 then 0 else 1
			local grow = (k - 0.75) / 0.8
			local open = grow > 0 and grow < 1
			ring.Transparency = if open then 0.55 + 0.45 * grow else 1
			if open then
				ring.Size = V(0.04, 0.6 + 3.2 * grow, 0.6 + 3.2 * grow)
			end
		end, 1, floor.Position + V(0, 8, 0), 12)
	end
end

-- Фонари висят на балках у мастерских и качаются от сквозняка.
local function lanterns(kit: MapKit.Kit)
	for n, spot in { { -49.5, -50.5, 1 }, { 50.5, -51.5, -1 }, { -75, -11, 1 }, { 74.5, 10, -1 }, { -51, 50.5, 1 }, { 50, 50.5, -1 }, { -14, -55.5, 1 }, { 14, -55.5, -1 } } do
		local x, z, side = spot[1], spot[2], spot[3]
		kit.make("Block", V(0.9, 10, 0.9), at(x, 5, z), WOOD, M.Wood)
		kit.make("Block", V(5, 0.7, 0.7), at(x + side * 1.8, 9.6, z), WOOD, M.Wood)
		kit.make("Block", V(2.6, 0.4, 0.4), at(x + side * 1, 8.5, z) * turn(0, 0, side * 0.8), WOOD, M.Wood)
		local hook = at(x + side * 3.8, 9.3, z)
		local rope = kit.make("Block", V(0.12, 1.6, 0.12), hook, DARK)
		local cap = kit.make("Cylinder", V(0.3, 1.5, 1.5), hook, BRASS, M.Metal)
		local glass = kit.make("Ball", V(1.2, 1.2, 1.2), hook, rgb(255, 218, 150), M.Neon)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = rgb(255, 222, 178), 25, 0.8
		light.Parent = kit.make("Block", V(0.3, 0.3, 0.3), hook, DARK) -- фонарь качается, а свет стоит: двигать свет дорого
		kit.live(function(t)
			local swing = hook * turn(0.12 * math.sin(t * 1.3 + n), 0, 0.2 * math.sin(t * 1.7 + n * 2))
			rope.CFrame = swing * at(0, -0.8, 0)
			cap.CFrame = swing * at(0, -1.6, 0) * UP
			glass.CFrame = swing * at(0, -2.2, 0)
		end, 1, hook.Position, 4)
	end
end

-- Грибы у скал: робот рядом, шляпки загораются.
local function mushrooms(kit: MapKit.Kit)
	local list = {}
	for n, c in Mine.curves do
		if c.r > 0 then
			continue
		end
		local inside = math.atan2(-c.z, -c.x)
		for _, side in { -1, 1 } do
			local a = inside + side * (0.75 + n % 3 * 0.1)
			local x, z = c.x + math.cos(a) * (c.t + 0.4), c.z + math.sin(a) * (c.t + 0.4)
			local color = SHOPS[(n + side) % #SHOPS + 1][3]
			local caps = {}
			for k = 0, 2 do
				local tall = 1.8 - k * 0.45
				local foot = at(x + math.cos(k * 2.3) * k * 0.55, 0, z + math.sin(k * 2.3) * k * 0.55)
				kit.make("Cylinder", V(tall, 0.32, 0.32), foot * at(0, tall / 2, 0) * UP, rgb(226, 220, 232))
				caps[k + 1] = kit.make("Egg", V(1.7 - k * 0.35, 0.9 - k * 0.15, 1.7 - k * 0.35), foot * at(0, tall, 0), color:Lerp(rgb(60, 60, 90), 0.55))
			end
			table.insert(list, { x = x, z = z, caps = caps, glow = 0, shown = -1, dull = color:Lerp(rgb(60, 60, 90), 0.55), bright = color })
		end
	end
	kit.live(function(_, dt, robots)
		for _, m in list do
			local want = 0
			for _, robot in robots do
				if (robot.at.X - m.x) ^ 2 + (robot.at.Z - m.z) ^ 2 < 15 ^ 2 then
					want = 1
				end
			end
			m.glow += (want - m.glow) * math.min(dt * (if want == 1 then 7 else 1.2), 1)
			if math.abs(m.glow - m.shown) > 0.02 then
				m.shown = m.glow
				for _, cap in m.caps do
					cap.Color = m.dull:Lerp(m.bright, m.glow)
					cap.Material = if m.glow > 0.25 then M.Neon else M.SmoothPlastic
				end
			end
		end
	end)
end

-- Удар о стену: с потолка сыплются пыль и камешки.
local function rubble(kit: MapKit.Kit)
	local cloud = kit.make("Block", V(7, 0.2, 7), at(0, 16, 0), DARK, nil, 1)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(rgb(150, 142, 160), rgb(112, 106, 126))
	dust.Size = NumberSequence.new(1.2, 3.6)
	dust.Transparency = NumberSequence.new(0.45, 1)
	dust.Lifetime = NumberRange.new(0.9, 1.4)
	dust.Speed = NumberRange.new(9, 14)
	dust.EmissionDirection = Enum.NormalId.Bottom
	dust.Rate, dust.Enabled = 0, false
	dust.Parent = cloud
	local stones, since, center = {}, 9, Vector3.zero
	for n = 1, 9 do
		stones[n] = kit.make("Block", Vector3.one * (0.35 + n % 3 * 0.2), at(0, -30, 0), rgb(92, 90, 112), M.Slate)
	end
	kit.live(function(_, dt, robots)
		for _, robot in robots do
			if robot.crashed and since > 1.5 then
				since, center = 0, V(robot.at.X, 0, robot.at.Z)
				cloud.CFrame = at(center + V(0, 16, 0))
				dust:Emit(24)
			end
		end
		since += dt
		if since < 2 then
			for n, stone in stones do
				local k = since * (1.1 + n % 3 * 0.18) - n * 0.03
				local a = n * 2.4
				local fall = 16 - 24 * math.max(k, 0) ^ 2
				local low = 0.2
				local x, z = math.cos(a) * (1.4 + n * 0.3), math.sin(a) * (1.4 + n * 0.3)
				stone.CFrame = at(center + V(x, if since > 1.7 then -30 else math.max(fall, low), z)) * turn(k * 5, k * 4 + n, 0)
			end
		end
	end)
end

-- Указатели стоят на скалах между дорогами: дощечка со своим камнем показывает на мастерскую.
local function signs(kit: MapKit.Kit, crystal: Crystal)
	for _, post in { { 40, -22, 8.6, { 3, 2, 5 } }, { -40, 21, 7.9, { 6, 4, 8 } } } do
		local foot = at(post[1], post[3] - 1, post[2])
		kit.make("Block", V(0.7, 10.4, 0.7), foot * at(0, 5.2, 0), WOOD, M.Wood)
		for n, shop in post[4] :: any do
			local to = SHOPS[shop]
			local look = CFrame.lookAt(foot.Position, V(to[1], foot.Position.Y, to[2])) * at(0, 10.6 - n * 2.6, -1.8)
			kit.make("Block", V(0.5, 1.6, 5), look, rgb(156, 110, 78), M.Wood)
			kit.make("Wedge", V(0.5, 1.1, 1.1), look * at(0, 0, -2.5) * turn(PI * 0.75, 0, 0), rgb(156, 110, 78), M.Wood)
			crystal(look * at(0, 0.7, 1), 1.3, 0.7, to[3], true)
		end
	end
end

-- Подъёмник привозит робота в начале карты и уезжает наверх, когда путь свободен.
local function lift(kit: MapKit.Kit)
	local cage = Instance.new("Model")
	cage.Name = "MineLift"
	local function part(size: Vector3, place: CFrame, color: Color3, material: Enum.Material?)
		return MapKit.part("Block", size, place, color, material or M.Metal, 0, cage)
	end
	part(V(14, 0.5, 13), at(0, -0.3, 0), DARK)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			part(V(0.8, 6.3, 0.8), at(sx * 6.8, 3.1, sz * 6.3), BRASS)
		end
		part(V(0.24, 0.6, 12.4), at(sx * 6.9, 2.5, 0), BRASS)
		part(V(0.24, 0.6, 12.4), at(sx * 6.9, 0.8, 0), DARK)
		part(V(1.2, 0.24, 2.4), at(sx * 5.6, 6, 1.3), rgb(113, 241, 203), M.Neon)
		part(V(14, 0.6, 1), at(0, 6.1, sx * 6.3), BRASS)
	end
	cage.WorldPivot = CFrame.identity
	local start = 99 -- сколько секунд назад карта открылась
	kit.shown(function()
		start = 0
		cage.Parent = kit.folder
	end)
	local up = 0
	kit.live(function(t, dt, robots)
		if not cage.Parent then
			return
		end
		start += dt
		local busy = false
		for _, robot in robots do
			if math.abs(robot.at.X) < 9 and math.abs(robot.at.Z - 78) < 9 then
				busy = true
			end
		end
		-- Спустился, постоял, а когда робот выехал, уехал наверх.
		if start > 3.4 and not busy then
			up += dt
		end
		local down = smooth(start / 2.4)
		local height = (1 - down) * 30 + smooth(up / 2.6) * 60
		cage:PivotTo(at(0, 0.25 + height, 78))
		if up > 2.6 then
			cage.Parent = nil
			up = 0
		end
	end)
end

function MineLife.build(kit: MapKit.Kit, crystal: Crystal)
	sparkle(kit)
	river(kit)
	railway(kit, crystal)
	bats(kit)
	drips(kit)
	lanterns(kit)
	mushrooms(kit)
	rubble(kit)
	signs(kit, crystal)
	lift(kit)
end

return MineLife
