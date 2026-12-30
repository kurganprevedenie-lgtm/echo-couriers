-- Чем кидаются боссы (klarik9107): маленькие модели, у каждой карты своя. Поля shot в BossList.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local BossKit = require(Shared:WaitForChild("BossKit"))

local rgb = Color3.fromRGB
local WHITE, DARK = rgb(255, 250, 240), rgb(44, 40, 60)
local SHOTS: { [string]: (any) -> () } = {
	gear = function(k)
		k.disc(0, 0, 0, 3.4, 1, rgb(255, 176, 48), k.M.Metal)
		for i = 0, 7 do
			local a = i * math.pi / 4
			k.box(math.sin(a) * 1.9, math.cos(a) * 1.9, 0, 0.8, 0.9, 0.95, rgb(226, 140, 40), k.M.Metal, 0, 0, -i * 45)
		end
		k.disc(0, 0, 0, 1.4, 1.2, DARK, k.M.Metal)
	end,
	bagel = function(k)
		k.hoop(0, 0, 0, 1.45, 1.4, rgb(222, 156, 84), nil, 10, true)
		for i = 0, 5 do
			k.ball(math.sin(i) * 1.45, math.cos(i) * 1.45, -0.62, 0.32, WHITE)
		end
	end,
	seed = function(k)
		k.egg(0, 0, 0, 3.2, 4.2, 3.2, rgb(150, 96, 60))
		k.egg(0, 0.2, -0.3, 1, 3.8, 2.8, rgb(206, 150, 90))
		k.egg(0.7, 2.3, 0, 1.8, 0.5, 0.9, rgb(130, 220, 80), nil, 0, 0, 24)
		k.egg(-0.7, 2.3, 0, 1.8, 0.5, 0.9, rgb(92, 184, 72), nil, 0, 0, -24)
	end,
	ink = function(k)
		k.ball(0, 0, 0, 3.6, rgb(64, 36, 130))
		k.ball(0.8, 0.9, -0.9, 1.4, rgb(120, 80, 220))
		for i = 0, 4 do
			local a = i * math.pi * 0.4
			k.ball(math.sin(a) * 1.8, math.cos(a) * 1.8, 0.2, 1.1, rgb(80, 235, 230))
		end
	end,
	pumpkin = function(k)
		for i = 0, 3 do
			k.egg(0, 0, 0, 2.8, 3.6, 4.4, if i % 2 == 0 then rgb(255, 138, 36) else rgb(222, 100, 28), nil, 0, i * 45)
		end
		k.tube(0, 2, 0, 0.6, 1.2, rgb(98, 150, 70), nil, 0, 0, 14)
		k.box(0, -0.6, -2.05, 1.8, 0.5, 0.4, rgb(255, 220, 80), k.M.Neon)
	end,
	meat = function(k) -- фрикаделька на вилке
		k.ball(0, 0, 0, 3.6, rgb(170, 92, 60))
		k.ball(0.8, 0.8, -0.8, 1.6, rgb(206, 124, 78))
		k.egg(0, 1.4, 0, 3, 1.3, 3, rgb(232, 66, 46))
		k.egg(0.3, 2, -0.4, 1.1, 0.4, 0.7, rgb(92, 176, 78), nil, 0, 30, 14)
	end,
	cog = function(k)
		k.tube(0, 0, 0, 3, 3.2, rgb(255, 205, 90), k.M.Metal, 0, 0, 90)
		for i = 0, 5 do
			k.box(0, math.sin(i * math.pi / 3) * 1.7, math.cos(i * math.pi / 3) * 1.7, 2, 0.8, 0.8, rgb(200, 146, 62), k.M.Metal, -i * 60)
		end
		k.tube(0, 0, 0, 1.4, 3.5, rgb(150, 110, 255), k.M.Neon, 0, 0, 90)
	end,
	crystal = function(k)
		k.ball(0, 0, 0, 2.4, rgb(92, 84, 118), k.M.Slate)
		local colors = { rgb(178, 84, 255), rgb(76, 214, 255), rgb(255, 118, 214) }
		for i, q in { { 0, 0 }, { 180, 0 }, { 90, 0 }, { -90, 0 }, { 0, 90 }, { 0, -90 } } do
			k.gem(0, 0, 0, 1.1, 2.5, colors[i % 3 + 1], q[1], 0, q[2])
		end
	end,
	rock = function(k)
		k.box(0, 0, 0, 3, 2.8, 3, rgb(142, 132, 124), k.M.Slate, 14, 20, 8)
		k.box(0, 0, 0, 2.8, 3, 2.9, rgb(184, 172, 158), k.M.Slate, 50, 40, 20)
		k.box(0.4, 0.8, -1.5, 0.4, 1.6, 0.5, rgb(255, 140, 50), k.M.Neon, 0, 0, 30)
		k.egg(0, 1.7, 0, 2.6, 0.7, 2.4, rgb(118, 158, 74), k.M.Grass)
	end,
	ice = function(k)
		k.ball(0, 0, 0, 3.7, rgb(250, 253, 255), k.M.Snow)
		k.ball(-0.7, 0.8, -0.8, 1.8, rgb(196, 244, 255))
		for i = 0, 3 do
			k.gem(0, 0, 0, 0.9, 2.6, rgb(120, 220, 255), i * 90 + 45, 0, 20)
		end
	end,
	lava = function(k)
		k.ball(0, 0, 0, 3.2, rgb(255, 110, 24), k.M.Neon)
		for i = 0, 6 do
			local a, b = i * 2.4, math.acos(1 - 2 * (i + 0.5) / 7)
			k.box(math.sin(b) * math.cos(a) * 1.4, math.cos(b) * 1.4, math.sin(b) * math.sin(a) * 1.4, 1.5, 1.4, 1.5, rgb(74, 56, 64), k.M.Slate, i * 40, i * 60, 0)
		end
	end,
	bag = function(k) -- чемодан
		k.box(0, 0, 0, 3.8, 2.8, 1.6, rgb(255, 90, 70))
		k.both(function(s)
			k.box(s * 1.1, 0, 0, 0.5, 2.9, 1.7, rgb(124, 78, 52))
		end)
		k.hoop(0, 1.6, 0, 0.6, 0.3, DARK, nil, 6, true)
		k.box(0.2, 0.3, -0.85, 1.2, 0.9, 0.1, rgb(90, 200, 255), nil, 0, 0, 12)
	end,
	star = function(k)
		for i = 0, 2 do
			k.box(0, 0, 0, 2.7, 2.7, 0.9, if i % 2 == 0 then rgb(255, 225, 90) else rgb(255, 90, 200), k.M.Neon, 0, 0, i * 30)
		end
		k.ball(0, 0, 0, 2, rgb(255, 252, 230))
	end,
}

local BossShots = {}

-- size: во сколько раз крупнее. eyes: с глазами, для тех, кто гонится.
function BossShots.new(kind: string, size: number, eyes: boolean?): any
	local rig: any = BossKit.build("Shot", function(k)
		k.group("all", nil, 0, 0, 0)
		SHOTS[kind](k)
		if eyes then
			k.both(function(s)
				k.eye(s * 0.75, 0.6, -1.9, 1.2, s, DARK, 24)
				k.egg(s * 1, -1.9, -0.4, 1.1, 0.8, 1.7, DARK)
			end)
			k.egg(0, -0.7, -1.9, 1.2, 0.6, 0.5, rgb(90, 20, 40))
		end
	end)
	for _, g in rig.groups do
		for i, p in g.parts do
			p.Size *= size
			g.offsets[i] = CFrame.new(g.offsets[i].Position * (size - 1)) * g.offsets[i]
			p.CastShadow = false
		end
	end
	return rig
end

local CALM = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 }
function BossShots.put(rig: any, at: CFrame)
	BossKit.pose(rig, at, CALM)
end

return BossShots
