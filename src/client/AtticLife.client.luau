-- Живые мелочи комнаты вокруг «Чердака после полуночи» (klarik9107): лунный луч, игрушки следят за машиной,
-- звёзды-наклейки на стропилах и будильник. Только картинка.
-- Саму комнату собирает maps/attic/room.py, мышек и самолётики на карте делает MapLife.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapKit = require(script.Parent:WaitForChild("MapKit"))
local ShiftClock = require(Shared:WaitForChild("ShiftClock"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx")) :: any

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local INK, BRASS, CREAM, RED = rgb(34, 28, 42), rgb(214, 166, 90), rgb(240, 224, 194), rgb(196, 74, 68)

-- Звон: полторы секунды в полную силу, потом стихает.
local function smoothEnd(since: number): number
	local k = math.clamp((since - 1.5) / 0.7, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Игрушка: детали в её осях, лицом в +Z местных осей. Зрачки поворачиваются к машине.
type Look = { white: CFrame, r: number, part: BasePart, spark: BasePart }
local function eyes(kit: MapKit.Kit, place: CFrame, x: number, y: number, z: number, r: number): { Look }
	local list = {}
	for _, s in { -1, 1 } do
		local white = place * at(s * x, y, z)
		kit.make("Ball", V(r * 2, r * 2, r * 2), white, rgb(250, 248, 240))
		table.insert(list, {
			white = white,
			r = r,
			part = kit.make("Ball", V(r, r, r) * 1.15, white, INK),
			spark = kit.make("Ball", V(r, r, r) * 0.36, white, rgb(255, 255, 255), M.Neon),
		})
	end
	return list
end

local function bear(kit: MapKit.Kit, place: CFrame): { Look } -- мишка в кресле
	local fur, pale, dark = rgb(176, 118, 82), rgb(232, 196, 150), rgb(134, 84, 62)
	local function egg(x, y, z, sx, sy, sz, c, r: CFrame?)
		kit.make("Egg", V(sx, sy, sz), place * at(x, y, z) * (r or at()), c, M.Fabric)
	end
	egg(0, 9, 0, 21, 23, 18, fur)
	egg(0, 8, 6, 14, 16, 9, pale)
	egg(0, 25, 1, 19, 17, 17, fur)
	egg(0, 22.4, 9, 10, 8, 8, pale)
	kit.make("Egg", V(3.6, 2.6, 2.4), place * at(0, 24.6, 13), INK)
	kit.make("Block", V(5.6, 0.7, 0.7), place * at(0, 20.6, 12.4), dark)
	for _, s in { -1, 1 } do
		egg(s * 8, 32.6, 0, 7.6, 7.6, 4.6, fur)
		egg(s * 8, 32.4, 1.6, 4.6, 4.6, 2.6, pale)
		egg(s * 11, 11, 5, 7, 16, 7.6, fur, turn(-0.7, 0, s * 0.3))
		egg(s * 7, 1, 12, 9, 8.6, 17, fur)
		egg(s * 7, 1.2, 20.4, 6.4, 6.4, 1.8, pale)
		egg(s * 3.6, 16.4, 9, 7, 5, 3, RED, turn(0, 0, s * 0.35))
	end
	kit.make("Ball", V(2.8, 2.8, 2.8), place * at(0, 16.4, 10), BRASS)
	kit.make("Block", V(5, 5, 0.6), place * at(-6, 5, 10.4) * turn(0.2, -0.4, 0.2), rgb(98, 146, 150), M.Fabric)
	return eyes(kit, place, 4.2, 27.6, 8, 1.9)
end

local function bunny(kit: MapKit.Kit, place: CFrame): { Look } -- носочный кролик на стопке книг
	local sock, stripe = rgb(150, 176, 206), rgb(244, 236, 224)
	for i = 0, 4 do
		kit.make("Egg", V(12.6 - i * 0.5, 5, 11 - i * 0.4), place * at(0, 2.2 + i * 2.7, 0), if i % 2 == 0 then sock else stripe, M.Fabric)
	end
	kit.make("Egg", V(13, 12, 11.6), place * at(0, 19, 0), sock, M.Fabric)
	kit.make("Egg", V(6.4, 4.6, 4), place * at(0, 16.6, 4.6), stripe, M.Fabric)
	kit.make("Egg", V(2.4, 1.7, 1.6), place * at(0, 18, 6.6), rgb(236, 128, 140))
	for _, s in { -1, 1 } do
		local ear = if s < 0 then turn(0, 0, 0.16) else turn(0, 0, -0.9)
		kit.make("Egg", V(4.4, 15, 2.8), place * at(s * 3.4, 23.4, 0) * ear * at(0, 6, 0), sock, M.Fabric)
		kit.make("Egg", V(2.4, 11, 1.6), place * at(s * 3.4, 23.4, 0.9) * ear * at(0, 6, 0), rgb(240, 180, 184), M.Fabric)
		kit.make("Egg", V(4, 9, 4), place * at(s * 6.4, 9, 2.6) * turn(-0.6, 0, s * 0.4), sock, M.Fabric)
		kit.make("Egg", V(5, 3.6, 8), place * at(s * 3.6, 1.4, 5), stripe, M.Fabric)
	end
	return eyes(kit, place, 3.2, 20.6, 4.4, 1.6)
end

local function matryoshka(kit: MapKit.Kit, place: CFrame, size: number, shawl: Color3): { Look }
	local function egg(x, y, z, sx, sy, sz, c)
		kit.make("Egg", V(sx, sy, sz) * size, place * at(x * size, y * size, z * size), c)
	end
	kit.make("Cylinder", V(1.4, 11, 11) * size, place * at(0, 0.7 * size, 0) * turn(0, 0, math.pi / 2), INK)
	egg(0, 9, 0, 17, 20, 16, shawl)
	egg(0, 8, 2.4, 13, 15, 13.4, CREAM)
	egg(0, 20, 0, 12.6, 13, 12, shawl)
	egg(0, 20, 2.6, 9.4, 9.6, 8.6, rgb(250, 214, 182))
	egg(0, 23.6, 3.4, 8.4, 3.6, 6.6, rgb(120, 72, 52))
	egg(0, 17.4, 6.7, 2.2, 1, 0.8, RED)
	for i = 0, 4 do
		local a = i * math.pi * 2 / 5
		egg(math.cos(a) * 2.3, 9 + math.sin(a) * 2.3, 8.9 - math.abs(math.sin(a)) * 0.3, 2.6, 2.6, 1, RED)
	end
	egg(0, 9, 9.3, 2, 2, 1, BRASS)
	for _, s in { -1, 1 } do
		egg(s * 3.4, 18.4, 6, 1.9, 1.3, 0.8, rgb(244, 140, 130))
		egg(s * 2.6, 13.6, 5.8, 5, 2.4, 2.6, shawl)
	end
	return eyes(kit, place, 2 * size, 20.4 * size, 6 * size, 1.15 * size)
end

MapKit.map("attic", "AtticLife", function(kit)
	local player = Players.LocalPlayer
	local function calm(): boolean
		return player ~= nil and player:GetAttribute("Calm") == true
	end

	-- Лунный луч из круглого окна на пол и пылинки в нём.
	local from, to = V(6, 74, -208), V(-14, -10, -112)
	local beam = CFrame.lookAt((from + to) / 2, to) * turn(0, math.pi / 2, 0)
	local long = (to - from).Magnitude
	for i = 1, 3 do
		local ray = kit.make("Cylinder", V(long, 20 + i * 20, 20 + i * 20), beam, rgb(186, 206, 255), M.Neon, 0.95)
		ray.CastShadow = false
	end
	local random = Random.new(8)
	for n = 1, 26 do
		local wide = 1.2 * random:NextNumber(0.5, 1)
		local mote = kit.make("Ball", V(wide, wide, wide), beam, rgb(226, 234, 255), M.Neon)
		local along, a, far = random:NextNumber(), random:NextNumber(0, 6.28), random:NextNumber(4, 30)
		kit.live(function(t)
			local k = (along + t * 0.02) % 1
			local spin = a + t * 0.12
			mote.CFrame = beam * at((k - 0.5) * long, math.cos(spin) * far + math.sin(t * 0.7 + n), math.sin(spin) * far)
			local size = wide * math.max(math.sin(k * math.pi), 0.05) -- у краёв луча пылинка мельчает, а не прозрачнеет
			mote.Size = V(size, size, size)
		end, 2)
	end

	-- Игрушки не шевелятся, но зрачки поворачиваются за машиной. Отвернулся, и они уже смотрят в другую сторону.
	local all: { Look } = {}
	for _, list in {
		bear(kit, at(158, 20, 16) * turn(0, math.rad(-78), 0)),
		bunny(kit, at(-160, 26.4, -34) * turn(0, math.rad(62), 0)),
		matryoshka(kit, at(-118, -13.4, -152) * turn(0, math.rad(34), 0), 1.5, RED),
		matryoshka(kit, at(-91, -13.4, -142) * turn(0, math.rad(28), 0), 1.05, rgb(74, 128, 130)),
		matryoshka(kit, at(-72, -13.4, -132) * turn(0, math.rad(22), 0), 0.72, rgb(222, 164, 84)),
	} do
		for _, look in list do
			table.insert(all, look)
		end
	end
	local target = V(0, 0, 60)
	kit.live(function(_, dt, robots)
		-- Смотрим на того, кто едет быстрее всех. Все стоят: взгляд остаётся на месте.
		local best, fast = nil, 4
		for _, robot in robots do
			if robot.speed.Magnitude > fast then
				best, fast = robot, robot.speed.Magnitude
			end
		end
		if best then
			target = target:Lerp(best.at, 1 - math.exp(-dt * 5))
		end
		for _, look in all do
			local way = look.white:PointToObjectSpace(target)
			-- Зрачок не уходит за край глаза.
			local ahead = V(math.clamp(way.X / math.max(way.Z, 1), -0.8, 0.8), math.clamp(way.Y / math.max(way.Z, 1), -0.7, 0.7), 1).Unit
			look.part.CFrame = look.white * at(ahead * look.r * 0.62)
			look.spark.CFrame = look.white * at(ahead * look.r * 0.98 + V(-0.22, 0.26, 0.12) * look.r)
		end
	end)

	-- Звёзды-наклейки на стропилах: каждая тихо разгорается и гаснет.
	local COLORS = { rgb(214, 255, 176), rgb(176, 236, 255), rgb(255, 236, 170) }
	for _, s in { -1, 1 } do
		for k = 0, 5 do
			local face = at(s * 268, 46, -196 + k * 72) * turn(0, 0, math.rad(s * 24)) * at(-s * 4.7, 0, 0) * turn(0, -s * math.pi / 2, 0)
			for i = 1, 3 do
				local n = k * 3 + i + s
				local star = face * at(math.sin(n * 2.3) * 1.8, -34 + i * 26 + math.sin(n * 1.7) * 7, 0) * turn(0, 0, n)
				local rays = {}
				for r = 0, 2 do
					rays[r + 1] = kit.make("Block", V(1.3, 6, 0.3 + r * 0.02), star * turn(0, 0, r * math.pi / 3), COLORS[n % 3 + 1], M.Neon)
				end
				local before = -1
				kit.live(function(t)
					local glow = if calm() then 0.35 else 0.35 + math.sin(t * 0.7 + n * 1.9) * 0.3
					if math.abs(glow - before) > 0.02 then
						before = glow
						for _, ray in rays do
							ray.Color = COLORS[n % 3 + 1]:Lerp(rgb(72, 60, 84), glow) -- гаснет в цвет дерева: сто прозрачных лучей телефону тяжело
						end
					end
				end, 2)
			end
		end
	end

	-- Будильник на чемоданах: стрелки показывают ход смены, на последней поездке он звенит.
	local home = at(158, 52, -128) * turn(0, math.rad(-22), 0)
	local pieces: { { part: BasePart, rest: CFrame } } = {}
	local function piece(shape: string, size: Vector3, rest: CFrame, color: Color3, material: Enum.Material?): BasePart
		local p = kit.make(shape, size, home * rest, color, material)
		table.insert(pieces, { part = p, rest = rest })
		return p
	end
	local flat = turn(0, math.pi / 2, 0)
	piece("Cylinder", V(9, 27, 27), at(0, 18, 0) * flat, rgb(84, 148, 150), M.Metal)
	piece("Cylinder", V(9.8, 23, 23), at(0, 18, 0) * flat, CREAM)
	for i = 0, 11 do
		piece("Block", V(0.9, if i % 3 == 0 then 3 else 1.6, 0.5), at(0, 18, 5) * turn(0, 0, -i * math.pi / 6) * at(0, 9, 0), INK)
	end
	for _, s in { -1, 1 } do
		piece("Egg", V(11, 7, 9), at(s * 7.6, 33, 0) * turn(0, 0, -s * 0.5), BRASS, M.Metal)
		piece("Block", V(2, 6, 2), at(s * 6, 29, 0) * turn(0, 0, -s * 0.5), BRASS, M.Metal)
		piece("Block", V(2.6, 9, 2.6), at(s * 8, 4, 0) * turn(0, 0, s * 0.45), BRASS, M.Metal)
	end
	local hammer = kit.make("Ball", V(3.6, 3.6, 3.6), home * at(0, 35, 0), RED)
	local hour = kit.make("Block", V(1.7, 6, 0.5), home, INK)
	local minute = kit.make("Block", V(1.2, 9, 0.5), home, INK)
	local shift, rang, wasLast, moved = 0, -100, false, true
	kit.live(function(t, dt, robots)
		local trips = #Level.routes
		shift += (ShiftClock.progress(#robots, trips) - shift) * (1 - math.exp(-dt * 0.8))
		local last = ShiftClock.last(#robots, trips)
		if last and not wasLast then
			rang = t
			SoundFx.cue("bikeBell", 0.16, 1.25, 1.2)
		end
		wasLast = last
		local ringing = 1 - smoothEnd(t - rang)
		local shake = if ringing > 0 and not calm() then math.sin(t * 60) * 0.05 * ringing else 0
		local pose = home * turn(0, 0, shake)
		if ringing > 0 or moved then
			moved = ringing > 0
			for _, p in pieces do
				p.part.CFrame = pose * p.rest
			end
			hammer.CFrame = pose * at(if calm() then 0 else math.sin(t * 40) * 3 * ringing, 35, 0)
		end
		local h, m = ShiftClock.hands(shift)
		hour.CFrame = pose * at(0, 18, 5.4) * turn(0, 0, -h) * at(0, 2.4, 0)
		minute.CFrame = pose * at(0, 18, 5.7) * turn(0, 0, -m) * at(0, 3.8, 0)
	end)
end)
