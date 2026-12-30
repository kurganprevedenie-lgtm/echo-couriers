-- Предметы, которыми побеждают боссов (klarik9107): ящик, вентиль, кактус, шляпы и другие. Правила в BossWays.
-- Всё зелёное вокруг предмета значит «сюда можно и нужно».
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(Shared:WaitForChild("BossKit"))
local Rules = require(Shared:WaitForChild("BossRules"))
local Effects = require(script.Parent:WaitForChild("Effects"))

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local pi, sin, cos, clamp = math.pi, math.sin, math.cos, math.clamp
local GREEN, GOLD, WHITE, DARK, RED = rgb(96, 255, 176), rgb(255, 206, 78), rgb(255, 250, 240), rgb(44, 40, 60), rgb(255, 74, 92)
local WOOD, STEEL, LAVA = rgb(196, 140, 84), rgb(150, 162, 186), rgb(255, 120, 32)
local FLOOR = 0.42

local BossThings = {}

-- Модели. Стоят на y = 0, смотрят в сторону -Z.
local MODELS: { [string]: (any, any) -> () } = {
	crate = function(k)
		k.group("body", nil, 0, 0, 0)
		k.box(0, 1.8, 0, 3.4, 3.4, 3.4, WOOD)
		k.both(function(s)
			k.box(s * 1.4, 1.8, 0, 0.5, 3.6, 3.6, STEEL, k.M.Metal)
			k.box(0, 1.8, s * 1.75, 3.3, 0.5, 0.2, rgb(150, 100, 58), nil, 0, 0, 42)
			k.box(s * 1.75, 1.8, 0, 0.2, 0.9, 0.9, RED)
		end)
		k.box(0, 3.6, 0, 3.6, 0.3, 0.7, STEEL, k.M.Metal)
		k.hoop(0, 4.2, 0, 0.7, 0.32, GOLD, k.M.Metal, 8, true)
	end,
	valve = function(k)
		k.group("pipe", nil, 0, 0, 0)
		k.disc(0, 0.5, 0, 4.4, 0.8, rgb(120, 84, 50), k.M.Metal, 90)
		k.tube(0, 1.7, 0, 1.8, 2.6, rgb(222, 166, 72), k.M.Metal)
		k.tube(0, 1.2, 0, 2.5, 0.5, rgb(170, 118, 48), k.M.Metal)
		k.group("wheel", nil, 0, 3.4, 0)
		for i = 0, 11 do
			local a = i * pi / 6
			k.box(sin(a) * 2.7, 3.4, cos(a) * 2.7, 1.6, 0.6, 0.6, RED, nil, 0, i * 30)
		end
		for i = 0, 3 do
			k.box(sin(i * pi / 2) * 1.3, 3.4, cos(i * pi / 2) * 1.3, 0.45, 0.4, 2.6, rgb(200, 40, 60), nil, 0, i * 90)
		end
		k.ball(0, 3.6, 0, 1.3, GOLD)
	end,
	cactus = function(k)
		k.group("pot", nil, 0, 0, 0)
		k.tube(0, 0.8, 0, 3, 1.6, rgb(214, 108, 66))
		k.tube(0, 1.7, 0, 3.5, 0.5, rgb(236, 138, 90))
		k.group("body", nil, 0, 1.8, 0, { { "sway", "z", 0.07, 2 } })
		k.egg(0, 4, 0, 2.4, 5.4, 2.4, rgb(72, 176, 92))
		for i = 0, 5 do
			local a = i * pi / 3
			k.egg(sin(a) * 0.85, 4, cos(a) * 0.85, 0.7, 4.8, 0.7, rgb(110, 208, 110))
			for j = 0, 2 do
				k.stick(sin(a) * 1.1, 2.8 + j * 1.2, cos(a) * 1.1, sin(a) * 1.7, 3 + j * 1.2, cos(a) * 1.7, 0.14, WHITE)
			end
		end
		k.both(function(s)
			k.egg(s * 1.7, 3.8, 0, 1.6, 0.9, 0.9, rgb(72, 176, 92))
			k.egg(s * 2.3, 4.6, 0, 0.9, 2.2, 0.9, rgb(72, 176, 92))
			k.ball(s * 0.45, 4.6, -1.15, 0.45, DARK)
		end)
		k.egg(0, 4, -1.2, 0.7, 0.3, 0.3, DARK)
		for i = 0, 4 do
			k.egg(sin(i * 1.257) * 0.6, 6.8, cos(i * 1.257) * 0.6, 0.8, 0.5, 0.8, rgb(255, 110, 180))
		end
		k.ball(0, 6.9, 0, 0.6, GOLD)
	end,
	lamp = function(k)
		k.group("body", nil, 0, 0, 0, { { "sway", "z", 0.05, 1.6 } })
		k.disc(0, 0.4, 0, 3.4, 0.7, rgb(40, 60, 110), nil, 90)
		k.tube(0, 2.2, 0, 0.6, 3.4, rgb(90, 120, 170), k.M.Metal)
		k.both(function(s)
			k.stick(s * 1.3, 0.6, 0, s * 0.2, 2.2, 0, 0.35, rgb(90, 120, 170), k.M.Metal)
		end)
		k.tube(0, 4, 0, 2.5, 0.4, GOLD, k.M.Metal)
		k.tube(0, 7, 0, 2.5, 0.4, GOLD, k.M.Metal)
		k.egg(0, 7.4, 0, 1.9, 1.2, 1.9, GOLD, k.M.Metal)
		for i = 0, 3 do
			local a = i * pi / 2 + pi / 4
			k.tube(sin(a) * 1.15, 5.5, cos(a) * 1.15, 0.22, 2.9, GOLD, k.M.Metal)
		end
		k.group("light", nil, 0, 5.5, 0)
		k.ball(0, 5.5, 0, 2.2, rgb(70, 90, 140), k.M.Neon)
		for n = 1, 4 do -- сколько огоньков над фонарём, такой он по счёту
			k.group("n" .. n, nil, 0, 9.2, 0)
			for i = 1, n do
				k.ball((i - (n + 1) / 2) * 1.5, 9.2, 0, 1.15, GOLD, k.M.Neon)
			end
		end
	end,
	crows = function(k)
		for i = 1, 6 do
			local a = i * pi / 3
			local r = if i % 2 == 0 then 2.8 else 1.6
			local x, z = sin(a) * r, cos(a) * r
			local name = "c" .. i
			k.group(name, nil, x, 0, z)
			k.egg(x, 1.2, z, 1.2, 1.2, 2, rgb(48, 46, 68))
			k.ball(x, 2, z - 0.9, 1, rgb(60, 58, 84))
			k.box(x, 1.9, z - 1.6, 0.3, 0.3, 0.8, GOLD)
			k.ball(x + 0.32, 2.2, z - 1.22, 0.3, rgb(255, 236, 120), k.M.Neon)
			k.ball(x - 0.32, 2.2, z - 1.22, 0.3, rgb(255, 236, 120), k.M.Neon)
			k.box(x, 1.2, z + 1.2, 0.8, 0.2, 1, rgb(38, 36, 54))
			for s = -1, 1, 2 do
				k.group(name .. s, name, x + s * 0.4, 1.5, z)
				k.box(x + s * 1.2, 1.5, z + 0.1, 1.7, 0.18, 1.3, rgb(38, 36, 54))
			end
		end
	end,
	tomato = function(k)
		k.group("body", nil, 0, 1.9, 0)
		k.egg(0, 1.9, 0, 3.9, 3.5, 3.9, rgb(236, 58, 48))
		for i = 0, 2 do
			k.egg(0, 1.9, 0, 4.1, 3.3, 2.2, rgb(246, 84, 60), nil, 0, i * 60)
		end
		for i = 0, 4 do
			local a = i * 1.257
			k.egg(sin(a) * 0.8, 3.65, cos(a) * 0.8, 0.6, 0.3, 1.6, rgb(84, 176, 76), nil, 0, i * 72)
		end
		k.tube(0, 3.9, 0, 0.35, 0.8, rgb(84, 140, 60))
		k.egg(-0.9, 2.7, -1.45, 0.8, 0.6, 0.4, WHITE)
	end,
	hour = function(k)
		k.group("marks", nil, 0, 0, 0)
		for i = 0, 11 do
			local a = i * pi / 6
			k.box(sin(a) * 5.2, 0.6, cos(a) * 5.2, if i % 3 == 0 then 0.8 else 0.4, 0.4, 1.3, GOLD, k.M.Neon, 0, i * 30)
		end
		k.group("bell", nil, 0, 7, 0, { { "sway", "z", 0.25, 5 } })
		k.egg(0, 6.2, 0, 2.2, 2.6, 2.2, GOLD, k.M.Metal)
		k.disc(0, 5.2, 0, 2.9, 0.4, rgb(226, 160, 50), k.M.Metal, 90)
		k.ball(0, 4.8, 0, 0.8, rgb(150, 100, 40), k.M.Metal)
	end,
	hand = function(k, t)
		k.group("body", nil, 0, 0, 0)
		local long = t.r - 9
		k.box(0, 1.6, -(9 + long / 2), 1, 0.7, long, rgb(255, 216, 120), k.M.Metal)
		k.box(0, 2, -(9 + long / 2), 0.4, 0.3, long, rgb(170, 120, 255), k.M.Neon)
		k.gem(0, 1.7, -t.r, 3, 5, GOLD, -90)
		k.hoop(0, 1.7, -22, 2, 0.6, GOLD, k.M.Metal, 12)
	end,
	gem = function(k)
		k.group("body", nil, 0, 0, 0)
		k.egg(0, 0.5, 0, 5, 1.8, 5, rgb(84, 78, 108), k.M.Slate)
		local colors = { rgb(178, 84, 255), rgb(76, 214, 255), rgb(255, 118, 214) }
		k.gem(0, 0.4, 0, 2, 6.4, colors[2])
		for i = 0, 5 do
			local a = i * pi / 3
			k.gem(sin(a) * 1.4, 0.4, cos(a) * 1.4, 1.1, 3 + i % 3, colors[i % 3 + 1], cos(a) * 26, 0, -sin(a) * 26)
		end
	end,
	drum = function(k)
		k.group("body", nil, 0, 0, 0)
		k.disc(0, 0.35, 0, 11.4, 0.5, rgb(150, 60, 50), nil, 90)
		k.disc(0, 0.5, 0, 10, 0.5, rgb(246, 226, 186), nil, 90)
		k.disc(0, 0.6, 0, 4, 0.5, rgb(200, 70, 54), nil, 90)
		for i = 0, 11 do
			local a = i * pi / 6
			k.box(sin(a) * 5.7, 0.7, cos(a) * 5.7, 1, 0.9, 0.5, if i % 2 == 0 then GOLD else rgb(60, 150, 140), nil, 0, i * 30)
		end
		for s = -1, 1, 2 do
			k.group("stick" .. s, nil, s * 7, 3.4, 0)
			k.stick(s * 7, 3.4, 0, s * 3.2, 4.6, 0, 0.5, WOOD)
			k.ball(s * 3.2, 4.6, 0, 1.3, WHITE)
		end
		k.group("lights", nil, 0, 0, 0)
		for i = 0, 11 do
			local a = i * pi / 6 + pi / 12
			k.ball(sin(a) * 6.3, 0.8, cos(a) * 6.3, 0.8, DARK, k.M.Neon)
		end
	end,
	post = function(k)
		k.group("body", nil, 0, 0, 0)
		k.disc(0, 0.4, 0, 3.4, 0.6, rgb(60, 76, 110), k.M.Metal, 90)
		k.tube(0, 1.9, 0, 1.8, 3, RED, k.M.Metal)
		k.tube(0, 2.4, 0, 1.95, 0.6, WHITE)
		k.egg(0, 3.6, 0, 2.8, 1.1, 2.8, rgb(60, 76, 110), k.M.Metal)
		for i = 0, 2 do
			k.hoop(0, 0.9 + i * 0.35, 0, 1.35 - i * 0.12, 0.4, rgb(232, 200, 140), nil, 12)
		end
	end,
	vent = function(k)
		k.group("body", nil, 0, 0, 0)
		for i = 0, 8 do
			local a = i * 2 * pi / 9
			k.egg(sin(a) * 2.6, 0.7, cos(a) * 2.6, 2.6, 2.4 + i % 3 * 0.4, 2.2, if i % 2 == 0 then rgb(74, 60, 66) else rgb(96, 76, 78), k.M.Slate)
		end
		k.group("lava", nil, 0, 0, 0)
		k.disc(0, 0.6, 0, 4.4, 0.6, LAVA, k.M.Neon, 90)
		k.disc(0, 0.7, 0, 2.6, 0.6, GOLD, k.M.Neon, 90)
		k.group("cork", nil, 0, 0, 0)
		k.tube(0, 1.8, 0, 3.8, 2, rgb(150, 160, 150), k.M.Slate)
		k.disc(0, 2.9, 0, 4.4, 0.5, GREEN, nil, 90)
	end,
	runner = function(k)
		k.group("body", nil, 0, 1.4, 0)
		k.box(0, 3, 0, 3.8, 3, 1.8, rgb(232, 84, 120))
		k.both(function(s)
			k.box(s * 1.2, 3, 0, 0.45, 3.1, 1.9, rgb(120, 60, 40))
			k.box(s * 1.2, 3.2, -1, 0.7, 0.5, 0.2, GOLD, k.M.Metal)
			k.ball(s * 0.55, 3.5, -0.95, 0.95, WHITE)
			k.ball(s * 0.5, 3.45, -1.35, 0.45, DARK)
			k.box(s * 0.6, 4.75, 0, 0.3, 0.6, 0.4, DARK)
		end)
		k.box(0, 5.1, 0, 1.5, 0.3, 0.4, DARK)
		k.egg(0, 2.4, -0.95, 0.8, 0.6, 0.3, DARK)
		k.box(1, 2.1, -0.95, 0.9, 0.7, 0.1, rgb(80, 180, 240), nil, 0, 0, 14)
		for s = -1, 1, 2 do
			k.group("leg" .. s, "body", s * 0.9, 1.6, 0)
			k.tube(s * 0.9, 0.9, 0, 0.4, 1.4, DARK)
			k.egg(s * 0.9, 0.25, -0.3, 0.8, 0.5, 1.3, WHITE)
		end
	end,
	hat = function(k)
		k.group("rabbit", nil, 0, 0, 0)
		k.egg(0, 1.2, 0, 2, 2.4, 1.8, WHITE)
		k.ball(0, 2.8, -0.2, 1.7, WHITE)
		k.both(function(s)
			k.egg(s * 0.45, 4.4, 0, 0.55, 2.2, 0.4, WHITE, nil, 0, 0, -s * 8)
			k.egg(s * 0.45, 4.4, -0.16, 0.28, 1.6, 0.2, rgb(255, 160, 190), nil, 0, 0, -s * 8)
			k.ball(s * 0.36, 3, -0.95, 0.3, DARK)
		end)
		k.ball(0, 2.7, -1.05, 0.3, rgb(255, 120, 160))
		k.group("hat", nil, 0, 0, 0)
		k.disc(0, 0.35, 0, 7, 0.5, rgb(52, 40, 96), nil, 90)
		k.tube(0, 2.9, 0, 4.4, 5, rgb(66, 50, 122))
		k.disc(0, 5.5, 0, 4.8, 0.4, rgb(84, 64, 150), nil, 90)
		k.tube(0, 1.3, 0, 4.6, 1.1, RED)
		k.gem(0, 1, -2.4, 1, 0.8, GOLD)
	end,
}
-- Что улетает в босса само, остальное лопается на месте.
local THROWN = { crate = true, valve = true, crows = true, tomato = true, gem = true, runner = true, hat = true }

local function hide(group: any, alpha: number)
	for _, p in group.parts do
		p.Transparency = alpha
	end
end
local function paint(group: any, color: Color3)
	for _, p in group.parts do
		p.Color = color
	end
end

-- Движение: v вид, t предмет, time часы, grow 0..1 рост при появлении. Возвращает место модели.
local MOVES: { [string]: (any, any, number, any) -> CFrame? } = {
	crate = function(_, t, time)
		return C(t.x, if t.on then 0.8 + sin(time * 9) * 0.25 else 0, t.z) * A(0, t.yaw, if t.on then sin(time * 7) * 0.08 else 0)
	end,
	valve = function(v, t)
		v.rig.by.wheel.extra = A(0, t.yaw, 0) + V(0, -t.u * 1.2, 0)
		for i, p in v.dots do
			p.Color = if i <= t.u * #v.dots then GREEN else DARK
		end
		return C(t.x, 0, t.z)
	end,
	lamp = function(v, t)
		paint(v.rig.by.light, if t.on then rgb(120, 255, 236) else rgb(60, 78, 126))
		v.ring.Color = if t.on then GOLD else GREEN
		for n = 1, 4 do
			hide(v.rig.by["n" .. n], if t.data.number == n then 0 else 1)
		end
		return C(t.x, 0, t.z)
	end,
	crows = function(v, t, time)
		for i = 1, 6 do
			local flap = if t.on then sin(time * 22 + i) * 0.9 else 0.15
			for s = -1, 1, 2 do
				v.rig.by["c" .. i .. s].extra = if t.on then A(0, 0, s * flap) else A(0, 0, -s * 1.1)
			end
			local peck = math.max(sin(time * 3 + i * 2), 0) * 0.5
			v.rig.by["c" .. i].extra = if t.on then C(0, sin(time * 6 + i) * 0.6, 0) else A(-peck, if t.on then 0 else i * 1.9, 0)
		end
		return C(t.x, t.y, t.z) * A(0, t.yaw + (if t.on then pi else 0), 0)
	end,
	tomato = function(v, t)
		if math.abs(t.vx) + math.abs(t.vz) > 0.1 then
			v.way = V(t.vz, 0, -t.vx).Unit
		end
		if v.way then
			v.rig.by.body.extra = CFrame.fromAxisAngle(v.way, t.y / 1.9)
		end
		return C(t.x, 0, t.z)
	end,
	hour = function(v, t)
		v.fill.Size = V(0.12, 1, 1) + V(0, 1, 1) * t.r * 1.9 * t.u
		v.ring.Transparency = if t.on then 0.35 else 0.6
		return C(t.x, 0, t.z)
	end,
	hand = function(_, t)
		return C(t.x, 0, t.z) * A(0, t.yaw + pi, 0)
	end,
	gem = function(v, t, time)
		v.jolt = if t.on then math.max((v.jolt or 1) - 0.04, 0) else 1
		return C(t.x + (if t.on then sin(time * 60) * 0.3 * v.jolt else 0), 0, t.z)
	end,
	drum = function(v, t, time)
		for s = -1, 1, 2 do
			v.rig.by["stick" .. s].extra = A(0, 0, if t.on then s * (0.35 + 0.45 * sin(time * 14 + s)) else 0)
		end
		for i, p in v.rig.by.lights.parts do
			p.Color = if i <= t.u * 12 then GREEN else DARK
		end
		return C(t.x, if t.on then math.abs(sin(time * 14)) * 0.12 else 0, t.z)
	end,
	post = function(v, t)
		if t.on and t.data.x then
			local from, to = V(t.x, 2.4, t.z), V(t.data.x, 1.8, t.data.z)
			local long = (to - from).Magnitude
			v.rope.Size = V(0.5, 0.5, math.max(long, 0.1))
			if long > 0.1 then
				v.rope.CFrame = CFrame.lookAt((from + to) / 2, to)
			end
			v.rope.Transparency = 0
			v.rope.Color = GREEN:Lerp(RED, clamp(1.4 - t.u * 2, 0, 1)) -- краснеет: скоро лопнет
		else
			v.rope.Transparency = 1
		end
		return C(t.x, 0, t.z)
	end,
	vent = function(v, t, time)
		v.plug = clamp((v.plug or 0) + (if t.on then 0.12 else -1), 0, 1)
		hide(v.rig.by.cork, if t.on then 0 else 1)
		v.rig.by.cork.extra = C(0, (1 - v.plug) * 9, 0)
		v.rig.by.lava.extra = C(0, if t.on then -0.5 else t.u * 1.9 + sin(time * 8) * 0.12 * t.u, 0)
		v.ring.Transparency = if t.on then 1 else 0.6
		return C(t.x, 0, t.z)
	end,
	runner = function(v, t, time)
		for s = -1, 1, 2 do
			v.rig.by["leg" .. s].extra = if t.on then A(-1.4, 0, 0) else A(sin(time * 24) * 0.9 * s, 0, 0)
		end
		local hop = if t.on then -1 + sin(time * 12) * 0.12 else math.abs(sin(time * 24)) * 0.5
		return C(t.x, hop, t.z) * A(if t.on then 0 else -0.18, t.yaw + pi, if t.on then 0 else sin(time * 24) * 0.08)
	end,
	hat = function(v, t, time)
		hide(v.rig.by.rabbit, if t.data.rabbit and t.u > 0.02 then 0 else 1)
		v.rig.by.hat.extra = C(0, t.u * 5.5, 0) * A(t.u * 0.35, 0, 0)
		v.ring.Transparency = if t.on then 0.4 + 0.2 * sin(time * 8) else 1
		return C(t.x, t.y, t.z)
	end,
}

function BossThings.new(fx: any, arena: Rules.Arena, secret: boolean): any
	local folder = fx.folder
	local self: any = {}
	local views: { [number]: any } = {}
	local thrown: { any } = {}
	local still = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 }
	local time = 0

	-- Стрелка перед машиной: куда ехать. Там, где надо думать самому, её нет.
	local arrow = {}
	for s = -1, 1, 2 do
		arrow[s] = fx.part("Block", V(0.7, 0.2, 2.6), C(0, -90, 0), GREEN, 0.15)
	end

	local function make(t: any): any
		local v: any = { thing = t, parts = {} }
		local function own(p: BasePart): BasePart
			table.insert(v.parts, p)
			return p
		end
		if t.kind == "magnet" then -- волны, бегущие к крану
			v.dash = {}
			for i = 1, 24 do
				v.dash[i] = own(fx.part("Block", V(3.4, 0.2, 0.7), C(0, -90, 0), RED, 0.2))
			end
			return v
		end
		v.rig = Kit.build("Boss_" .. t.kind, function(k)
			MODELS[t.kind](k, t)
		end)
		v.rig.model.Parent = folder
		if t.kind ~= "hand" then
			v.ring = own(fx.disc(t.x, t.z, t.r, if t.kind == "hour" then GOLD else GREEN, if t.kind == "valve" then 0.82 else 0.6))
		end
		if t.kind == "valve" then
			v.dots = {}
			for i = 1, 16 do
				local a = i * pi / 8
				v.dots[i] = own(fx.part("Ball", V(1.1, 1.1, 1.1), C(t.x + sin(a) * 5, 0.8, t.z + cos(a) * 5), DARK, 0))
			end
		elseif t.kind == "hour" then
			v.fill = own(fx.disc(t.x, t.z, 1, GREEN, 0.4, FLOOR + 0.06))
		elseif t.kind == "post" then
			v.rope = own(fx.part("Block", V(0.5, 0.5, 1), C(0, -90, 0), GREEN, 1))
		end
		return v
	end
	local function destroy(v: any)
		for _, p in v.parts do
			p:Destroy()
		end
		if v.rig then
			v.rig.model:Destroy()
		end
	end
	local function pose(v: any, at: CFrame)
		still.t = time
		Kit.pose(v.rig, at, still)
	end

	-- Механика сработала здесь: предмет летит в босса.
	function self.take(x: number, z: number)
		local best, value = nil, 3
		for _, v in views do
			local d = Rules.far(v.thing.x, v.thing.z, x, z)
			if THROWN[v.thing.kind] and d < value then
				best, value = v, d
			end
		end
		if best then
			views[best.thing.id] = nil
			for _, p in best.parts do
				p.Transparency = 1
			end
			table.insert(thrown, { view = best, from = V(best.thing.x, best.thing.y, best.thing.z), born = time })
		end
		return best ~= nil
	end

	function self.update(dt: number, f: any, body: any, active: boolean)
		time += dt
		local alive = {}
		for _, t in if f then f.things else {} do
			alive[t.id] = true
			local v = views[t.id]
			if not v then
				v = make(t)
				views[t.id] = v
			end
			if t.kind == "magnet" then
				for i, p in v.dash do
					local a = (i % 8) * pi / 4 + math.floor((i - 1) / 8) * 0.26
					local u = (time * (if t.on then 1.5 else 0.5) + math.floor((i - 1) / 8) / 3) % 1
					local r = 9 + (1 - u) * 28
					p.CFrame = C(t.x + sin(a) * r, FLOOR + 0.15, t.z + cos(a) * r) * A(0, a, 0)
					p.Transparency = if t.on then 0.15 + 0.5 * (1 - u) elseif t.u > 0 then 0.6 else 1
				end
			else
				local move = MOVES[t.kind]
				local at = if move then move(v, t, time) else C(t.x, 0, t.z)
				local age = clamp((f.clock - t.born) / 0.35, 0, 1)
				local drop = if t.kind == "hand" then 0 else (1 - age) ^ 2 * 16 -- падает сверху
				pose(v, C(0, drop, 0) * (at :: CFrame))
				if v.ring then
					v.ring.CFrame = C(t.x, FLOOR, t.z) * A(0, 0, pi / 2)
				end
			end
		end
		for id, v in views do
			if not alive[id] then
				views[id] = nil
				if v.rig and v.thing.kind ~= "hand" then
					Effects.pop(folder, V(v.thing.x, 1.5 + v.thing.y, v.thing.z), GREEN)
				end
				destroy(v)
			end
		end
		for i = #thrown, 1, -1 do
			local q = thrown[i]
			local u = (time - q.born) / Rules.FLY
			if u >= 1 then
				destroy(q.view)
				table.remove(thrown, i)
			else
				local to = V(arena.x, 12, arena.z)
				local at = q.from:Lerp(to, u * u) + V(0, sin(u * pi) * 8, 0)
				pose(q.view, C(at) * A(u * 9, u * 5, 0))
			end
		end
		local gx, gz
		if active and f and not secret then
			gx, gz = f.way.goal(f, body)
		end
		for s = -1, 1, 2 do
			if gx and Rules.far(gx, gz, body.x, body.z) > 5 then
				local a = math.atan2(gx - body.x, gz - body.z)
				local r = 5.6 + math.abs(sin(time * 5)) * 0.8
				arrow[s].CFrame = C(body.x + sin(a) * r, 0.75, body.z + cos(a) * r) * A(0, a, 0) * C(s * 0.8, 0, 0) * A(0, -s * 0.7, 0)
			else
				arrow[s].CFrame = C(0, -90, 0)
			end
		end
	end

	function self.clear()
		for id, v in views do
			destroy(v)
			views[id] = nil
		end
		for _, q in thrown do
			destroy(q.view)
		end
		table.clear(thrown)
	end
	return self
end

return BossThings
