-- Живые мелочи комнаты вокруг «Ночной кухни» (klarik9107): лунный свет на столе, стенные часы и кот.
-- Только картинка. Саму комнату собирает maps/night-kitchen/room.py, мотыльков и муравьёв на столе делает MapLife.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapKit = require(script.Parent:WaitForChild("MapKit"))
local ShiftClock = require(Shared:WaitForChild("ShiftClock"))

local rgb = Color3.fromRGB
local V, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local INK, MOON = rgb(36, 30, 44), rgb(176, 200, 255)

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

MapKit.map("kitchen", "KitchenLife", function(kit)
	local player = Players.LocalPlayer

	-- Свет из окна: четыре бледных квадрата. За смену луна проходит по небу, и они переползают через стол.
	local panes = {}
	for i = 0, 3 do
		local pane = kit.make("Block", V(19, 0.04, 23), at(0, 0.34 + i * 0.002, 0), MOON, M.Neon, 0.9)
		panes[i + 1] = { part = pane, off = V((i % 2 - 0.5) * 21, 0, (i // 2 - 0.5) * 25) }
	end
	local shift = 0
	kit.live(function(t, dt, robots)
		shift += (ShiftClock.progress(#robots, #Level.routes) - shift) * (1 - math.exp(-dt * 0.5))
		local x = -52 + shift * 104
		for _, p in panes do
			local skew = (p.off.Z + 12.5) * (0.5 - shift) * 0.5 -- лучи расходятся от окна
			p.part.CFrame = at(x + p.off.X + skew, p.part.Position.Y, -38 + p.off.Z) * turn(0, (shift - 0.5) * 0.5, 0)
		end
	end)

	-- Часы: смена идёт с десяти вечера до шести утра.
	local face = at(-243.2, 50, -60) * turn(0, math.pi / 2, 0)
	local hour = kit.make("Block", V(2.6, 11, 0.8), face, INK)
	local minute = kit.make("Block", V(1.8, 16, 0.8), face, INK)
	local second = kit.make("Block", V(0.7, 17, 0.6), face, rgb(214, 74, 66))
	kit.make("Cylinder", V(1.6, 4, 4), face * at(0, 0, 0.6) * turn(0, math.pi / 2, 0), rgb(206, 160, 88), M.Metal)
	for i = 0, 11 do
		local long = i % 3 == 0
		kit.make("Block", V(if long then 1.8 else 1, if long then 4 else 2.4, 0.5), face * turn(0, 0, -i * math.pi / 6) * at(0, 16.4, 0), INK)
	end
	kit.live(function(t)
		local h, m = ShiftClock.hands(shift)
		hour.CFrame = face * turn(0, 0, -h) * at(0, 4.2, 0)
		minute.CFrame = face * turn(0, 0, -m) * at(0, 6.4, 0.2)
		local tick = math.floor(t)
		second.CFrame = face * turn(0, 0, -(tick - 1 + smooth((t - tick) * 7)) * math.pi / 30) * at(0, 6, 0.4)
	end)

	-- Кот спит на стуле. Авария рядом: приоткрывает один глаз, смотрит на виновника и засыпает снова.
	local eye = at(148, -22.4, 28.7) * turn(math.rad(-20), 0, 0)
	local ball = kit.make("Egg", V(6, 4.6, 2.4), eye, rgb(196, 224, 96))
	local pupil = kit.make("Egg", V(1.8, 3.8, 1), eye, INK)
	local spark = kit.make("Egg", V(0.9, 0.9, 0.6), eye, rgb(255, 255, 255), M.Neon)
	local belly = kit.make("Egg", V(27, 10, 27), at(150, -26, 2), rgb(226, 142, 74))
	local woke, look = -100, 0
	kit.live(function(t, _, robots)
		for _, robot in robots do
			if robot.crashed and (robot.at - V(150, 0, 4)).Magnitude < 100 then
				if t - woke > 3 then
					woke = t
				end
				look = math.clamp((robot.at.Z - 4) / 60, -1, 1)
			end
		end
		local since = t - woke
		local open = smooth(since / 0.25) * (1 - smooth((since - 2.4) / 0.6))
		local hidden = if open < 0.04 then 1 else 0
		ball.Transparency, pupil.Transparency, spark.Transparency = hidden, hidden, hidden
		if hidden == 0 then
			ball.Size = V(6, 4.6 * open, 2.4)
			pupil.Size = V(1.8, 3.8 * open, 1)
			pupil.CFrame = eye * at(-1 + look * 0.5, 0, 1)
			spark.CFrame = eye * at(-1.6 + look * 0.5, 0.8 * open, 1.5)
		end
		local breath = if player and player:GetAttribute("Calm") then 0 else math.sin(t * 1.3)
		belly.Size = V(27 + breath * 0.5, 10 + breath * 1.6, 27 + breath * 0.5)
	end)
end)
