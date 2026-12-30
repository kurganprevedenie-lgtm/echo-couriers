-- Появления боссов (klarik9107): у каждого своё, 4 секунды. Каждая функция готовит декорации и возвращает
-- update(t): где сейчас босс. nil: босса ещё не видно. Декорации убирает BossMode.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(Shared:WaitForChild("BossKit"))

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local rgb = Color3.fromRGB
local M = Enum.Material
local STILL = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 }

local function part(t: number, from: number, to: number): number -- доля пути от from до to
	return clamp((t - from) / (to - from), 0, 1)
end
local function smooth(u: number): number
	return u * u * (3 - 2 * u)
end
local function out(u: number): number -- быстро и мягкая остановка
	return 1 - (1 - u) ^ 3
end
local function spring(u: number): number -- проскакивает и возвращается
	return 1 + 2.7 * (u - 1) ^ 3 + 1.7 * (u - 1) ^ 2
end

local BossEntry = {}
BossEntry.TIME = 4

-- c: arena, base (место босса лицом к камере), rig, colors a b dust, fx, sound(имя, громкость, скорость), burst(место, цвет, сколько)
-- prop(make): декорация из BossKit. put(prop, место). once(имя): true один раз.
local ENTRY: { [string]: (any) -> (t: number) -> CFrame? } = {}

-- Док: груз на тросе. Контейнер опускается, стенки падают наружу, внутри кран.
ENTRY.cable = function(c)
	local box = c.prop(function(k)
		k.group("top", nil, 0, 0, 0)
		k.stick(0, 26, 0, 0, 120, 0, 0.7, rgb(60, 64, 84), M.Metal)
		k.both(function(s)
			k.stick(s * 9, 24.6, -7, 0, 33, 0, 0.5, rgb(60, 64, 84), M.Metal)
			k.stick(s * 9, 24.6, 7, 0, 33, 0, 0.5, rgb(60, 64, 84), M.Metal)
		end)
		k.box(0, 24.8, 0, 20.4, 1, 16.4, rgb(40, 108, 150), M.Metal)
		for i = 1, 4 do
			local side = i % 2 == 0
			k.group("w" .. i, nil, 0, 0, 0)
			local a = i * 90
			local r, wide = if side then 8 else 10, if side then 20 else 16
			local dx, dz = sin(math.rad(a)), cos(math.rad(a))
			k.box(dx * r, 12.2, dz * r, wide, 24.2, 0.7, rgb(46, 128, 176), M.Metal, 0, a)
			for j = -3, 3 do
				k.box(dx * (r + 0.45) + dz * j * wide / 7.6, 12.2, dz * (r + 0.45) - dx * j * wide / 7.6, 0.9, 23, 0.5, rgb(36, 100, 144), M.Metal, 0, a)
			end
			k.box(dx * (r + 0.8), 12, dz * (r + 0.8), 9, 5, 0.3, rgb(255, 208, 60), nil, 0, a)
			k.box(dx * (r + 1), 12, dz * (r + 1), 6.4, 2.4, 0.3, rgb(44, 48, 66), nil, 0, a)
		end
	end)
	return function(t)
		local fall = part(t, 0, 1.5)
		local y = 90 * (1 - fall * fall)
		local swing = sin(t * 5) * 0.06 * (1 - fall)
		if fall >= 1 and c.once("land") then
			c.fx.impact(c.arena.x, c.arena.z, 15)
			c.fx.jolt(1.6)
			c.sound("boom", 0.7, 0.7)
			c.sound("pan", 0.5, 0.4)
		end
		if t > 1.7 and t < 2.4 then
			y += math.abs(sin(t * 22)) * 0.5
			if c.once("knock") then
				c.sound("ratchet", 0.6, 0.7)
			end
		end
		local open = part(t, 2.4, 2.95)
		if open >= 1 and c.once("open") then
			c.fx.impact(c.arena.x, c.arena.z, 24)
			c.fx.jolt(1.4)
			c.sound("boom", 0.6, 1)
		end
		local sink = part(t, 3.3, 3.9) * 3
		for i = 1, 4 do -- стенка падает вокруг нижнего ребра
			local a = math.rad(i * 90)
			local r = if i % 2 == 0 then 8 else 10
			local hinge = C(sin(a) * r, 0.4, cos(a) * r) * A(0, a, 0)
			box.by["w" .. i].extra = C(0, -sink, 0) * hinge * A(open * open * pi / 2, 0, 0) * hinge:Inverse()
		end
		box.by.top.extra = C(0, out(part(t, 2.3, 3.4)) * 95, 0)
		c.put(box, c.base * C(0, y, 0) * A(0, 0, swing))
		return if t > 2.2 then c.base else nil
	end
end

-- Москва: огромная матрёшка раскрывается, из неё поднимается самовар в вихре баранок и снега.
ENTRY.whirl = function(c)
	local RED, GOLD, CREAM = rgb(222, 48, 56), rgb(255, 204, 80), rgb(255, 236, 212)
	local doll = c.prop(function(k)
		k.group("low", nil, 0, 0, 0)
		k.egg(0, 6, 0, 21, 17, 21, RED)
		k.tube(0, 0.8, 0, 14, 1.6, GOLD)
		k.tube(0, 9.6, 0, 20, 1.4, GOLD)
		for i = 0, 4 do -- цветок на животе
			local a = i * pi * 0.4
			k.egg(sin(a) * 2.2, 5.6 + cos(a) * 2.2, -9.9, 2.6, 2.6, 1, CREAM)
		end
		k.ball(0, 5.6, -10.4, 2, GOLD)
		k.group("up", nil, 0, 10, 0)
		k.tube(0, 11, 0, 20.2, 1.6, GOLD)
		k.egg(0, 13, 0, 19.6, 14, 19.6, RED)
		k.egg(0, 21.6, 0, 14, 14, 13.4, RED)
		k.egg(0, 21.4, -2.4, 10, 10, 10, CREAM)
		k.both(function(s)
			k.egg(s * 2.2, 22.4, -7.2, 1.4, 1.8, 0.6, rgb(40, 32, 60))
			k.ball(s * 3.4, 20.2, -6.4, 2, rgb(255, 130, 130))
			k.egg(s * 2, 25, -5.8, 4.4, 2, 2.4, rgb(150, 92, 50), nil, 0, 0, -s * 24)
		end)
		k.egg(0, 19.2, -7, 2, 0.9, 0.7, RED)
		k.ring(8, 1, function(i, x, z)
			k.ball(x * 9.8, 14, z * 9.8, 1.8, if i % 2 == 0 then GOLD else CREAM)
		end)
	end)
	local storm = c.prop(function(k)
		k.group("ring", nil, 0, 0, 0)
		for i = 1, 34 do
			local a, r, y = i * 2.4, 13 + i % 5 * 1.3, i * 0.95
			if i % 4 == 0 then
				k.hoop(sin(a) * r, y, cos(a) * r, 0.9, 0.7, rgb(222, 158, 88), nil, 7, true)
			else
				k.ball(sin(a) * r, y, cos(a) * r, 0.7 + i % 3 * 0.35, rgb(245, 250, 255))
			end
		end
	end)
	return function(t)
		local up = spring(part(t, 0, 0.9))
		local wobble = sin(t * 24) * 0.05 * part(t, 1.1, 1.6) * (1 - part(t, 1.9, 2.1))
		if t > 0.7 and c.once("land") then
			c.sound("bell", 0.5, 0.6)
			c.fx.impact(c.arena.x, c.arena.z, 14)
			c.fx.jolt(0.8)
		end
		if t > 1.2 and c.once("rattle") then
			c.sound("cup", 0.6, 0.7)
		end
		if t > 1.95 and c.once("open") then
			c.sound("burner", 0.7, 0.8)
			c.sound("musicBox", 0.5, 0.8)
			c.fx.jolt(1)
			c.burst(V(0, 12, 0), GOLD, 14)
		end
		local lid = part(t, 1.95, 3)
		doll.by.up.extra = C(lid * 34, out(lid) * 26 - lid * lid * 8, lid * 14) * A(lid * 1.4, lid * 3, -lid * 2.4)
		doll.by.low.extra = C(0, -part(t, 2.8, 3.6) * 20, 0)
		c.put(doll, c.base * C(0, -30 + 30 * up, 0) * A(wobble, 0, wobble))
		c.put(storm, c.base * C(0, 1 - (1 - part(t, 1, 1.8)) * 50 - part(t, 3.2, 4) * 50, 0) * A(0, t * 3.4, 0))
		return if t > 1.9 then c.base * C(0, -14 + 14 * out(part(t, 2, 3.4)), 0) * A(0, (1 - out(part(t, 2, 3.6))) * 6.3, 0) else nil
	end
end

-- Сад: росток, лозы по кругу, бутон с лепестками, в нём росянка.
ENTRY.grow = function(c)
	local bud = c.prop(function(k)
		k.group("soil", nil, 0, 0, 0)
		k.tube(0, 0.5, 0, 22, 0.5, rgb(92, 62, 48), M.Ground)
		for i = 1, 10 do
			local a = i * pi / 5
			k.egg(sin(a) * 11, 0.5, cos(a) * 11, 3.6, 2.2, 3, rgb(112, 76, 56), M.Ground)
		end
		for i = 1, 8 do
			local a = i * pi / 4
			k.group("p" .. i, nil, sin(a) * 4, 0, cos(a) * 4)
			k.egg(sin(a) * 6.4, 12, cos(a) * 6.4, 10, 27, 2.4, if i % 2 == 0 then rgb(228, 56, 118) else rgb(255, 122, 168), nil, 0, i * 45)
			k.egg(sin(a) * 7.4, 6, cos(a) * 7.4, 7, 14, 2, rgb(92, 184, 72), nil, 0, i * 45)
		end
	end)
	local vines = c.prop(function(k)
		for i = 1, 7 do
			local a = i * pi * 2 / 7
			local x, z = sin(a), cos(a)
			k.group("v" .. i, nil, x * 17, 0, z * 17)
			k.horn({ { x * 17, 0, z * 17 }, { x * 18, 4, z * 18 }, { x * 16, 8, z * 16 }, { x * 13, 10.6, z * 13 }, { x * 12.4, 8.6, z * 12.4 } }, 1.7, 0.6, rgb(66, 146, 70), nil, rgb(92, 184, 72))
			k.egg(x * 18.4, 5, z * 18.4, 3.4, 0.5, 1.8, rgb(176, 226, 84), nil, 0, i * 51, 20)
		end
	end)
	return function(t)
		local rise = spring(part(t, 0.5, 1.7))
		if c.once("start") then
			c.sound("dig", 0.7, 0.6)
		end
		if t > 0.5 and c.once("rise") then
			c.sound("leaves", 0.7, 0.7)
			c.fx.jolt(0.9)
			c.fx.impact(c.arena.x, c.arena.z, 14, rgb(120, 200, 80))
		end
		for i = 1, 7 do
			local u = spring(part(t, 0.1 + i * 0.12, 0.7 + i * 0.12))
			vines.by["v" .. i].extra = C(0, -12 * (1 - u) - part(t, 3.3, 3.9) * 13, 0) * A(0, sin(t * 3 + i) * 0.2, 0)
		end
		local open = out(part(t, 2.2, 3.1))
		if open > 0 and c.once("open") then
			c.sound("slime", 0.7, 0.6)
			c.burst(V(0, 14, 0), rgb(255, 122, 168), 16)
		end
		for i = 1, 8 do
			local a = i * pi / 4
			local turn = C(0, 0, 0) * A(0, a, 0) * A(0.26 * (1 - open) * -1 + open * 1.32, 0, 0) * A(0, -a, 0)
			bud.by["p" .. i].extra = C(0, -30 * (1 - rise) - part(t, 3.3, 3.9) * 6, 0) * turn
		end
		bud.by.soil.extra = C(0, -2 * (1 - part(t, 0, 0.4)) - part(t, 3.4, 4) * 2, 0)
		c.put(bud, c.base * A(0, sin(t * 26) * 0.03 * part(t, 1.7, 2.1) * (1 - open), 0))
		c.put(vines, c.base)
		return if t > 1.7 then c.base * C(0, -9 * (1 - spring(part(t, 2.1, 3))), 0) else nil
	end
end

-- Бездна: чёрная вода, вокруг встают щупальца, потом столб воды и сам адмирал.
ENTRY.tentacles = function(c)
	local arms = c.prop(function(k)
		for i = 1, 8 do
			local a = i * pi / 4
			local x, z = sin(a), cos(a)
			k.group("t" .. i, nil, x * 19, 0, z * 19)
			k.horn({ { x * 19, -4, z * 19 }, { x * 20, 5, z * 20 }, { x * 18.6, 11, z * 18.6 }, { x * 15, 15.4, z * 15 }, { x * 11.6, 14.6, z * 11.6 }, { x * 11.4, 12.4, z * 11.4 } }, 3, 1, rgb(122, 78, 214), nil, rgb(98, 58, 184))
			for j = 0, 3 do
				k.ball(x * (18.4 - j * 0.3), 3 + j * 3, z * (18.4 - j * 0.3), 1.2, rgb(80, 240, 230))
			end
		end
	end)
	local pool = c.fx.disc(c.arena.x, c.arena.z, 1, rgb(26, 14, 62), 0, 0.36)
	pool.Material = M.SmoothPlastic
	local swirl = c.fx.disc(c.arena.x, c.arena.z, 1, rgb(80, 235, 230), 0.6, 0.4)
	local jet = c.fx.part("Cylinder", V(1, 1, 1), C(c.arena.x, -40, c.arena.z), rgb(150, 240, 255), 0.35, M.SmoothPlastic)
	c.keep(pool)
	c.keep(swirl)
	c.keep(jet)
	return function(t)
		local wide = out(part(t, 0, 1)) * 44 * (1 - part(t, 3.4, 4))
		pool.Size = V(0.12, wide + 0.1, wide + 0.1)
		local pulse = (t * 1.4) % 1
		swirl.Size = V(0.12, wide * pulse + 0.1, wide * pulse + 0.1)
		swirl.Transparency = 0.4 + pulse * 0.6
		if c.once("start") then
			c.sound("bubbles", 0.7, 0.6)
		end
		for i = 1, 8 do
			local from = 0.4 + (i * 3 % 8) * 0.14
			local u = spring(part(t, from, from + 0.6))
			if u > 0.5 and c.once("arm" .. i) then
				c.fx.jolt(0.5)
				c.fx.impact(c.arena.x + sin(i * pi / 4 + c.yaw) * 19, c.arena.z + cos(i * pi / 4 + c.yaw) * 19, 4, rgb(80, 235, 230))
				c.sound("suction", 0.3, 0.7)
			end
			arms.by["t" .. i].extra = C(0, -22 * (1 - u) - part(t, 3.2, 3.8) * 24, 0) * A(0, sin(t * 4 + i) * 0.35, 0)
		end
		c.put(arms, c.base)
		local up = part(t, 2, 3)
		if up > 0 and c.once("jet") then
			c.sound("shipHorn", 0.5, 0.6)
			c.sound("water", 0.6, 0.6)
			c.fx.jolt(1.5)
			c.burst(V(0, 6, 0), rgb(150, 240, 255), 18)
		end
		local high = sin(clamp(part(t, 1.95, 3.2), 0, 1) * pi) * 44 + 0.1
		jet.Size = V(high, 15, 15)
		jet.CFrame = C(c.arena.x, high / 2 - 0.5, c.arena.z) * A(0, 0, pi / 2)
		return if t > 1.95 then c.base * C(0, -30 + 30 * out(up) + sin(up * pi) * 9, 0) * A(0, (1 - out(up)) * 5, 0) else nil
	end
end

-- Деревня: туча, стая ворон вихрем, молнии. Вихрь опускается, в нём пугало.
ENTRY.storm = function(c)
	local cloud = c.prop(function(k)
		k.group("cloud", nil, 0, 0, 0)
		for i = 1, 14 do
			local a = i * 2.4
			local r = math.sqrt(i / 14) * 17
			k.egg(sin(a) * r, 40 + i % 3 * 1.6, cos(a) * r, 13, 6.4, 13, if i % 2 == 0 then rgb(74, 70, 98) else rgb(98, 94, 124))
		end
	end)
	local crows = c.prop(function(k)
		for i = 1, 20 do
			k.group("c" .. i, nil, 0, 0, 0)
			k.egg(0, 0, 0, 1.6, 1.3, 2.6, rgb(36, 32, 48))
			k.ball(0, 0.5, -1.3, 1.1, rgb(36, 32, 48))
			k.stick(0, 0.4, -1.7, 0, 0.3, -2.5, 0.35, rgb(255, 180, 60))
			k.both(function(s)
				k.egg(s * 1.6, 0.4, 0, 2.6, 0.25, 1.4, rgb(58, 54, 80), nil, 0, 0, s * 20)
			end)
		end
	end)
	local bolts = {}
	for i = 1, 6 do
		bolts[i] = c.fx.part("Block", V(0.9, 8, 0.9), C(0, -60, 0), rgb(255, 246, 170), 0)
		c.keep(bolts[i])
	end
	local strikes = { 0.7, 1.35, 2.1 }
	return function(t)
		c.put(cloud, c.base * C(0, 40 * (1 - out(part(t, 0, 0.8))) + part(t, 3.2, 4) * 60, 0) * A(0, t * 0.6, 0))
		local spread = 5 + 15 * (1 - smooth(part(t, 0.4, 2))) + part(t, 2.3, 3.6) * 40
		for i = 1, 20 do
			local a, y = i * 0.9 + t * (4 + i % 3), 3 + i * 1.35 + part(t, 2.3, 3.6) * i
			crows.by["c" .. i].extra = C(sin(a) * spread, y + 40 * (1 - part(t, 0, 0.9)), cos(a) * spread) * A(0, a + pi / 2, sin(t * 26 + i) * 0.5)
		end
		c.put(crows, c.base * C(0, if t > 3.55 then -200 else 0, 0))
		if c.once("start") then
			c.sound("wind", 0.6, 1)
			c.sound("wings", 0.5, 0.8)
		end
		local lit = false
		for n, at in strikes do
			if t > at and t < at + 0.16 then
				lit = true
				if c.once("bolt" .. n) then
					c.sound("boom", 0.6, 0.6 + n * 0.1)
					c.fx.jolt(0.9)
					c.flash(0.5)
					local bx, bz = if n == 3 then 0 else (n * 2 - 3) * 15, if n == 3 then 0 else 6
					local x, z = bx, bz
					for i, p in bolts do
						local nx, nz = bx + sin(i * 7 + n) * 3, bz + cos(i * 5) * 2
						local from, to = c.base * V(x, 40 - (i - 1) * 6.6, z), c.base * V(nx, 40 - i * 6.6, nz)
						p.Size = V(0.9, 0.9, (from - to).Magnitude + 0.4)
						p.CFrame = CFrame.lookAt((from + to) / 2, to)
						x, z = nx, nz
					end
				end
			end
		end
		if not lit then
			for _, p in bolts do
				p.CFrame = C(0, -80, 0)
			end
		end
		if t > 2.95 and c.once("land") then
			c.fx.impact(c.arena.x, c.arena.z, 14)
			c.fx.jolt(1.2)
			c.sound("thud", 0.8, 0.6)
		end
		return if t > 2.1 then c.base * C(0, 26 * (1 - part(t, 2.1, 2.95) ^ 2), 0) * A(0, (1 - out(part(t, 2.1, 3.3))) * 12, 0) else nil
	end
end

-- Кухня: серебряный колпак. Стучит, подпрыгивает, улетает вверх вместе с паром.
ENTRY.lid = function(c)
	local STEEL, SHINE = rgb(196, 208, 226), rgb(240, 246, 255)
	local dome = c.prop(function(k)
		k.group("dome", nil, 0, 0, 0)
		k.egg(0, 0, 0, 32, 56, 32, STEEL, M.Metal)
		k.egg(-5, 10, -9, 8, 26, 10, SHINE, M.Metal, 0, 24, 10)
		k.tube(0, 0.9, 0, 34, 1.8, SHINE, M.Metal)
		k.tube(0, 28.6, 0, 3, 2.4, SHINE, M.Metal)
		k.ball(0, 31, 0, 4.4, rgb(255, 206, 78), M.Metal)
	end)
	local steam = c.prop(function(k)
		for i = 1, 12 do
			k.group("s" .. i, nil, 0, 0, 0)
			k.ball(0, 0, 0, 5 + i % 3, rgb(250, 252, 255))
		end
	end)
	return function(t)
		local fall = part(t, 0, 0.7)
		if fall >= 1 and c.once("land") then
			c.fx.impact(c.arena.x, c.arena.z, 18)
			c.fx.jolt(1.6)
			c.sound("pan", 0.8, 0.45)
			c.sound("boom", 0.5, 0.9)
		end
		local hop, tilt = 0, 0
		for i, at in { 1.15, 1.6, 2 } do
			local u = part(t, at, at + 0.28)
			if u > 0 and u < 1 then
				hop, tilt = sin(u * pi) * (1 + i * 0.7), sin(u * pi) * 0.1 * (if i % 2 == 0 then 1 else -1)
				if c.once("hop" .. i) then
					c.sound("pan", 0.6, 0.6 + i * 0.1)
					c.fx.jolt(0.5)
				end
			end
		end
		local up = part(t, 2.45, 3.3)
		if up > 0 and c.once("open") then
			c.sound("burner", 0.8, 0.8)
			c.sound("chimes", 0.5, 0.9)
			c.fx.jolt(1)
		end
		c.put(dome, c.base * C(0, 95 * (1 - fall * fall) + hop + up * up * 110, 0) * A(tilt, up * 4, tilt))
		for i = 1, 12 do
			local a = i * pi / 6
			local u = part(t, 2.45 + i % 3 * 0.1, 3.7)
			steam.by["s" .. i].extra = if u > 0 and u < 1 then C(sin(a) * (9 + u * 19), 2 + u * (14 + i % 4 * 3), cos(a) * (9 + u * 19)) else C(0, -90, 0)
		end
		c.put(steam, c.base)
		return if t > 2.3 then c.base * C(0, sin(part(t, 2.6, 3.1) * pi) * 4, 0) else nil
	end
end

-- Чердак: часы собираются сами. Детали летят со всех сторон, на каждый удар колокола встаёт новая часть.
ENTRY.assemble = function(c)
	local groups = c.rig.groups
	local seeds = {}
	for i in groups do
		local a = i * 2.4
		seeds[i] = { x = sin(a) * (30 + i % 4 * 5), y = 10 + i % 5 * 6, z = cos(a) * (30 + i % 3 * 6), at = 0.25 + (i - 1) / #groups * 2.2 }
	end
	local clock = c.fx.disc(c.arena.x, c.arena.z, 17, rgb(255, 205, 90), 0.5, 0.4)
	local hand = c.fx.part("Block", V(1, 0.2, 15), C(0, -60, 0), rgb(60, 40, 90), 0)
	c.keep(clock)
	c.keep(hand)
	return function(t)
		for i, g in groups do
			local s = seeds[i]
			local u = part(t, s.at, s.at + 0.65)
			local w = 1 - out(u)
			-- Только у первого сустава цепочки большой путь: остальные прилетают вместе с ним и чуть со своей стороны.
			local far = if g.parent then 0.55 else 0.2
			g.extra = C(s.x * w * far, s.y * w * far, s.z * w * far) * A(w * 5, w * 7 * (if i % 2 == 0 then 1 else -1), w * 4)
		end
		for n = 0, 3 do
			if t > 0.4 + n * 0.75 and c.once("bom" .. n) then
				c.sound("bell", 0.7, 0.32 + n * 0.03)
				c.sound("ratchet", 0.4, 0.8 + n * 0.2)
				c.fx.jolt(0.6 + n * 0.2)
				c.fx.impact(c.arena.x, c.arena.z, 9 + n * 3, rgb(150, 110, 255))
			end
		end
		clock.Transparency = 0.5 + part(t, 3.2, 4) * 0.5
		hand.Transparency = part(t, 3.2, 4)
		hand.CFrame = C(c.arena.x, 0.6, c.arena.z) * A(0, -t * 7, 0) * C(0, 0, -7.5)
		return c.base * C(0, 12 * (1 - out(part(t, 0, 2.7))) * sin(t * 2) ^ 2, 0) * A(0, (1 - out(part(t, 0, 3))) * 3, 0)
	end
end

-- Шахта: из пола по кругу растут кристаллы, вспухает жеода, трескается и взрывается.
ENTRY.burst = function(c)
	local COLORS = { rgb(178, 84, 255), rgb(76, 214, 255), rgb(255, 118, 214), rgb(92, 255, 206) }
	local ring = c.prop(function(k)
		for i = 1, 14 do
			local a = i * pi / 7
			k.group("g" .. i, nil, sin(a) * 18, 0, cos(a) * 18)
			k.gem(sin(a) * 18, 0, cos(a) * 18, 2.6, 9 + i % 3 * 3, COLORS[i % 4 + 1], cos(a) * 18, 0, -sin(a) * 18)
			k.gem(sin(a + 0.16) * 17, 0, cos(a + 0.16) * 17, 1.4, 5, COLORS[(i + 1) % 4 + 1], cos(a) * -14, 0, sin(a) * 14)
		end
	end)
	local geode = c.prop(function(k)
		for i = 1, 16 do
			local b, a = math.acos(1 - 2 * (i - 0.5) / 16), i * 2.4
			local x, y, z = sin(b) * cos(a), cos(b), sin(b) * sin(a)
			k.group("s" .. i, nil, x * 9, 11 + y * 11, z * 9)
			k.egg(x * 8, 11 + y * 9.4, z * 8, 11, 10, 11, if i % 2 == 0 then rgb(92, 84, 118) else rgb(72, 66, 98), M.Slate)
			k.gem(x * 10, 11 + y * 11, z * 10, 1.4, 4.4, COLORS[i % 4 + 1], z * 80, 0, -x * 80)
		end
	end)
	return function(t)
		for i = 1, 14 do
			local from = 0.05 + i * 0.075
			local u = spring(part(t, from, from + 0.35))
			if u > 0.5 and i % 2 == 0 and c.once("g" .. i) then
				c.sound("chimes", 0.35, 0.6 + i * 0.05)
				c.fx.jolt(0.35)
			end
			ring.by["g" .. i].extra = C(0, -15 * (1 - u) - part(t, 3.4, 4) * 16, 0)
		end
		local up = spring(part(t, 0.9, 1.8))
		if up > 0.4 and c.once("up") then
			c.sound("boom", 0.6, 0.6)
			c.fx.jolt(1.1)
		end
		local tremble = part(t, 1.8, 2.5)
		local blow = part(t, 2.5, 3.6)
		if blow > 0 and c.once("blow") then
			c.sound("boom", 0.9, 0.8)
			c.sound("crackle", 0.6, 0.8)
			c.fx.jolt(2)
			c.flash(0.4)
			c.fx.impact(c.arena.x, c.arena.z, 24)
			for i = 1, 4 do
				c.burst(V(0, 6 + i * 3, 0), COLORS[i], 7)
			end
		end
		for i = 1, 16 do
			local b, a = math.acos(1 - 2 * (i - 0.5) / 16), i * 2.4
			local x, y, z = sin(b) * cos(a), cos(b), sin(b) * sin(a)
			local swell = tremble * (0.8 + sin(t * 40 + i) * 0.4) * (if blow > 0 then 0 else 1)
			geode.by["s" .. i].extra = C(x * (swell + blow * 52), (y + 0.5) * blow * 26 - blow * blow * 60 + y * swell, z * (swell + blow * 52)) * A(blow * 7 * x, blow * 5, blow * 7 * z)
		end
		c.put(geode, c.base * C(0, -34 * (1 - up) - (if blow >= 1 then 100 else 0), 0))
		c.put(ring, c.base)
		return if t > 2.3 then c.base * C(0, sin(part(t, 2.5, 3.2) * pi) * 5, 0) else nil
	end
end

-- Аул: гора вырастает из земли, с неё сыплются камни. Гора встаёт на ноги: это и есть дэв.
ENTRY.climb = function(c)
	local hill = c.prop(function(k)
		for i = 1, 22 do
			local a = i * 2.4
			local r = 3 + math.sqrt(i / 22) * 14
			local y = 19 * (1 - r / 19)
			k.group("r" .. i, nil, sin(a) * r, y, cos(a) * r)
			k.box(sin(a) * r, y, cos(a) * r, 8.6, 8 + i % 3 * 2, 8.6, if i % 2 == 0 then rgb(142, 132, 124) else rgb(108, 100, 98), M.Slate, i * 17, i * 31, i * 13)
			if i % 3 == 0 then
				k.egg(sin(a) * r, y + 4.6, cos(a) * r, 7, 2.6, 7, if y > 9 then rgb(248, 252, 255) else rgb(118, 158, 74), M.Grass)
			end
		end
	end)
	return function(t)
		local up = out(part(t, 0, 1.5))
		if c.once("start") then
			c.sound("boom", 0.7, 0.35)
			c.sound("vroom", 0.4, 0.3)
		end
		if t < 2.2 then
			c.fx.jolt(0.55)
		end
		local shed = part(t, 1.7, 3)
		if shed > 0 and c.once("shed") then
			c.sound("boom", 0.8, 0.5)
			c.fx.impact(c.arena.x, c.arena.z, 20)
		end
		for i = 1, 22 do
			local a = i * 2.4
			local u = part(shed, i % 6 * 0.09, 0.55 + i % 6 * 0.09)
			hill.by["r" .. i].extra = C(sin(a) * u * 20, sin(u * 2.4) * 7 - u * u * 34, cos(a) * u * 20) * A(u * 5 * cos(a), 0, -u * 5 * sin(a))
		end
		c.put(hill, c.base * C(sin(t * 38) * 0.18, -32 * (1 - up), 0))
		for n, at in { 2.75, 3.2 } do -- два тяжёлых шага
			if t > at and c.once("step" .. n) then
				c.fx.jolt(1.5)
				c.sound("thud", 0.9, 0.4)
				c.fx.impact(c.arena.x + (n * 2 - 3) * 4, c.arena.z, 10)
			end
		end
		return if t > 1.5 then c.base * C(0, -17 + 17 * smooth(part(t, 1.7, 2.7)), 0) * A(0.25 * (1 - smooth(part(t, 2, 3))), 0, sin(part(t, 2.5, 3.4) * pi * 2) * 0.09) else nil
	end
end

-- Порт: по льду кругами ходит плавник, лёд трескается, морж вылетает дугой и шлёпается.
ENTRY.breach = function(c)
	local ICE, SNOW = rgb(120, 220, 255), rgb(250, 253, 255)
	local fin = c.prop(function(k)
		k.group("fin", nil, 0, 0, 0)
		k.egg(0, 0.6, 0, 2.4, 3.6, 9, rgb(80, 72, 106))
		k.wedge(0, 3.6, 0.4, 0.9, 5, 5, rgb(122, 110, 142))
		k.both(function(s)
			k.gem(s * 1.8, 0, 2.6, 1.3, 3.4, ICE, 10, 0, -s * 34)
		end)
	end)
	local floes = c.prop(function(k)
		for i = 1, 12 do
			local a = i * pi / 6
			k.group("f" .. i, nil, sin(a) * 8, 0, cos(a) * 8)
			k.box(sin(a) * 7.6, 0.2, cos(a) * 7.6, 6.4, 1.4, 6.4, if i % 2 == 0 then ICE else SNOW, M.Ice, 0, i * 30 + 14)
		end
	end)
	local hole = c.fx.disc(c.arena.x, c.arena.z, 1, rgb(20, 64, 110), 0, 0.36)
	hole.Material = M.SmoothPlastic
	c.keep(hole)
	return function(t)
		local a = t * 5.2
		local r = 21 - t * 5
		local under = part(t, 1.55, 1.8)
		c.put(fin, c.base * C(sin(a) * r, -5 * under - 5 * (1 - part(t, 0, 0.3)) + (if t > 1.9 then -80 else 0), cos(a) * r) * A(0, a - pi / 2, 0))
		for i = 1, 5 do
			if t > i * 0.3 and t < 1.7 and c.once("crack" .. i) then
				c.sound("claws", 0.4, 0.5 + i * 0.06)
				c.fx.jolt(0.35)
				local at = c.base * V(sin(a) * r, 0, cos(a) * r)
				c.fx.impact(at.X, at.Z, 3.5, SNOW)
			end
		end
		local out1 = part(t, 1.95, 3)
		if out1 > 0 and c.once("break") then
			c.sound("boom", 0.8, 0.8)
			c.sound("water", 0.7, 0.6)
			c.fx.jolt(1.7)
			c.burst(V(0, 4, 0), ICE, 18)
		end
		if out1 >= 1 and c.once("land") then
			c.sound("thud", 1, 0.35)
			c.sound("shipHorn", 0.5, 0.8)
			c.fx.jolt(2)
			c.fx.impact(c.arena.x, c.arena.z, 20, SNOW)
		end
		local lift = part(t, 0.9, 1.9)
		for i = 1, 12 do
			local b = i * pi / 6
			local u = part(t, 1.95, 3)
			floes.by["f" .. i].extra = C(sin(b) * u * 26, sin(u * pi) * (10 + i % 3 * 5) - u * u * 8 + math.abs(sin(t * 20 + i)) * 0.7 * lift, cos(b) * u * 26) * A(u * 6 * cos(b), 0, -u * 6 * sin(b))
		end
		c.put(floes, c.base * C(0, if t > 3 then -60 else -1.4 + lift, 0))
		local wide = (if t > 1.95 then 26 else 0.1) * (1 - part(t, 3, 3.6))
		hole.Size = V(0.12, wide + 0.1, wide + 0.1)
		return if t > 1.95 then c.base * C(0, -30 * (1 - out1) + sin(out1 * pi) * 36, (1 - out1) * 5) * A((1 - out1) * 2.2 - sin(out1 * pi) * 0.4, 0, 0) else nil
	end
end

-- Вулкан: лужа лавы, фонтаны по кругу, панцирь вылетает волчком и останавливается.
ENTRY.erupt = function(c)
	local LAVA, HOT = rgb(255, 104, 24), rgb(255, 214, 80)
	local pool = c.fx.disc(c.arena.x, c.arena.z, 1, LAVA, 0, 0.4)
	local core = c.fx.disc(c.arena.x, c.arena.z, 1, HOT, 0.1, 0.46)
	c.keep(pool)
	c.keep(core)
	local jets = c.prop(function(k)
		for i = 1, 8 do
			local a = i * pi / 4
			k.group("j" .. i, nil, sin(a) * 17, 0, cos(a) * 17)
			k.tube(sin(a) * 17, 6, cos(a) * 17, 2.6, 13, LAVA, M.Neon)
			k.ball(sin(a) * 17, 13, cos(a) * 17, 4.4, HOT, M.Neon)
			k.ball(sin(a) * 17, 10, cos(a) * 17, 3.4, LAVA, M.Neon)
			k.egg(sin(a) * 17, 0.4, cos(a) * 17, 7, 2.6, 7, rgb(74, 56, 64), M.Slate)
		end
	end)
	return function(t)
		local wide = out(part(t, 0, 1.1)) * 30 * (1 - part(t, 3.2, 3.9)) + 0.1
		pool.Size, core.Size = V(0.12, wide, wide), V(0.12, wide * 0.66, wide * (0.66 + sin(t * 12) * 0.05))
		if c.once("start") then
			c.sound("bubbles", 0.7, 0.4)
			c.sound("burner", 0.5, 0.5)
		end
		for i = 1, 8 do
			local from = 0.35 + (i * 3 % 8) * 0.17
			local u = part(t, from, from + 1.3)
			if u > 0 and c.once("j" .. i) then
				c.sound("burner", 0.35, 0.9 + i * 0.04)
				c.fx.jolt(0.5)
			end
			jets.by["j" .. i].extra = C(0, -17 + sin(u * pi) * 17.5 + (if u > 0 and u < 1 then sin(t * 30 + i) * 0.4 else 0), 0)
		end
		c.put(jets, c.base)
		local up = part(t, 1.9, 2.9)
		if up > 0 and c.once("blow") then
			c.sound("boom", 0.9, 0.5)
			c.fx.jolt(2)
			c.flash(0.35)
			c.burst(V(0, 8, 0), LAVA, 14)
			c.burst(V(0, 8, 0), rgb(98, 74, 82), 10)
		end
		if up >= 1 and c.once("land") then
			c.sound("thud", 1, 0.4)
			c.fx.impact(c.arena.x, c.arena.z, 18)
			c.fx.jolt(1.5)
		end
		return if t > 1.85 then c.base * C(0, -26 * (1 - out(up)) + sin(up * pi) * 22, 0) * A(0, (1 - out(part(t, 1.9, 3.7))) * 22, sin(part(t, 2.9, 3.6) * pi * 3) * 0.05) else nil
	end
end

-- Аэропорт: огни полосы, два пролёта с дымом, посадка с тормозами.
ENTRY.flyby = function(c)
	local lights = c.prop(function(k)
		for i = 0, 7 do
			k.group("l" .. i, nil, 0, 0, 0)
			k.both(function(s)
				k.tube(s * 11, 0.5, i * 6 - 6, 1.6, 0.8, rgb(44, 50, 72))
				k.lamp(k.ball(s * 11, 1.2, i * 6 - 6, 1.5, if i % 2 == 0 then rgb(90, 200, 255) else rgb(255, 214, 90), M.Neon))
			end)
		end
	end)
	local puffs = c.prop(function(k)
		for i = 1, 18 do
			k.group("p" .. i, nil, 0, 0, 0)
			k.ball(0, 0, 0, 5, if i % 3 == 0 then rgb(255, 140, 120) elseif i % 3 == 1 then rgb(250, 252, 255) else rgb(140, 200, 255))
		end
	end)
	local function path(t: number): CFrame -- в координатах места босса
		if t < 1 then
			local u = t
			return C(-95 + u * 190, 26 + sin(u * pi) * 4, 20 - u * 10) * A(0, -pi / 2, 0) * A(0, 0, 0.5)
		elseif t < 2 then
			local u = t - 1
			return C(95 - u * 190, 18 + sin(u * pi) * 14, -8) * A(0, pi / 2, 0) * A(0, 0, u * pi * 2)
		end
		local u = out(part(t, 2, 3.3))
		return C(0, 44 * (1 - u) ^ 1.4, 90 * (1 - u)) * A(0.5 * sin(u * pi), 0, 0)
	end
	return function(t)
		for i = 0, 7 do
			local on = part(t, i * 0.1, i * 0.1 + 0.2)
			lights.by["l" .. i].extra = C(0, -3 * (1 - on) - part(t, 3.4, 4) * 4, 0)
		end
		c.put(lights, c.base)
		for i = 1, 18 do
			local back = t - i * 0.045
			local grow = clamp(3.4 - t, 0, 1)
			puffs.by["p" .. i].extra = if back > 0.02 and grow > 0 then path(back) * C(0, 9, 9) else C(0, -120, 0)
		end
		c.put(puffs, c.base)
		if c.once("one") then
			c.sound("rocketShip", 0.7, 1)
		end
		if t > 1 and c.once("two") then
			c.sound("whoosh", 0.8, 0.6)
			c.fx.jolt(0.8)
		end
		if t > 2.2 and c.once("three") then
			c.sound("thruster", 0.7, 0.7)
		end
		if t > 3.15 and c.once("land") then
			c.sound("claws", 0.6, 0.6)
			c.sound("thud", 0.8, 0.6)
			c.fx.jolt(1.3)
			c.fx.impact(c.arena.x, c.arena.z, 16)
		end
		return c.base * path(t)
	end
end

-- Луна-парк: занавес, луч прожектора, барабаны. Занавес падает, маэстро спускается на месяце.
ENTRY.spotlight = function(c)
	local RED, WINE, GOLD = rgb(238, 60, 84), rgb(170, 30, 60), rgb(255, 200, 70)
	local curtain = c.prop(function(k)
		for i = 1, 16 do
			local a = i * pi / 8
			k.group("c" .. i, nil, sin(a) * 15, 0, cos(a) * 15)
			k.box(sin(a) * 15, 15, cos(a) * 15, 6.6, 30, 1, if i % 2 == 0 then RED else WINE, M.Fabric, 0, i * 22.5)
			k.box(sin(a) * 15.6, 1.4, cos(a) * 15.6, 6.6, 1.6, 0.8, GOLD, nil, 0, i * 22.5)
			k.egg(sin(a) * 15.6, 29, cos(a) * 15.6, 6.6, 4, 1.4, GOLD, M.Fabric, 0, i * 22.5)
		end
		k.group("top", nil, 0, 0, 0)
		k.hoop(0, 30.5, 0, 15, 1.4, GOLD, M.Metal, 16)
		k.ring(16, 15, function(i, x, z)
			k.lamp(k.ball(x, 32, z, 1.6, if i % 2 == 0 then rgb(255, 246, 200) else rgb(255, 90, 176), M.Neon))
		end)
	end)
	local moon = c.prop(function(k)
		k.group("moon", nil, 0, 0, 0)
		k.horn({ { -13, 15, 0 }, { -12, 6, 0 }, { -7, 0, 0 }, { 0, -2.4, 0 }, { 7, 0, 0 }, { 12, 6, 0 }, { 13, 15, 0 } }, 3.6, 2, rgb(255, 230, 140), M.Neon)
		k.both(function(s)
			k.stick(s * 13, 15, 0, s * 13, 120, 0, 0.4, GOLD, M.Metal)
		end)
	end)
	local beams = {}
	for i = 1, 3 do
		beams[i] = c.fx.part("Cylinder", V(70, 5, 5), C(0, -90, 0), if i == 2 then rgb(255, 246, 200) else rgb(255, 90, 200), 0.75)
		c.keep(beams[i])
	end
	return function(t)
		for i, p in beams do
			local top = c.base * V((i - 2) * 40, 66, 10)
			local aim = c.base * V(sin(t * 3 + i * 2) * 22 * (1 - part(t, 1.2, 1.9)), 0, cos(t * 2.6 + i) * 14 * (1 - part(t, 1.2, 1.9)))
			p.Size = V((top - aim).Magnitude, 7, 7)
			p.CFrame = CFrame.lookAt((top + aim) / 2, aim) * A(0, pi / 2, 0)
			p.Transparency = 0.72 + part(t, 3.2, 4) * 0.28
		end
		if c.once("start") then
			c.sound("musicBox", 0.6, 0.7)
		end
		for i = 1, 6 do
			if t > i * 0.27 and c.once("drum" .. i) then
				c.sound("thud", 0.4 + i * 0.05, 0.9)
			end
		end
		local down = part(t, 0, 0.7)
		if down >= 1 and c.once("down") then
			c.fx.jolt(0.8)
			c.fx.impact(c.arena.x, c.arena.z, 17)
		end
		local fall = part(t, 2.1, 2.8)
		if fall > 0 and c.once("open") then
			c.sound("partyHornLong", 0.5, 0.8)
			c.sound("applause", 0.4, 1)
			for i = 1, 4 do
				c.burst(V((i - 2.5) * 6, 16, -6), ({ RED, GOLD, rgb(74, 222, 226), rgb(126, 72, 224) })[i], 8)
			end
		end
		for i = 1, 16 do
			curtain.by["c" .. i].extra = C(0, -32 * smooth(part(fall, i % 4 * 0.1, 0.7 + i % 4 * 0.1)), 0) * A(0, 0, sin(t * 6 + i) * 0.02)
		end
		curtain.by.top.extra = C(0, part(t, 2.6, 3.4) * 70, 0) * A(0, t, 0)
		c.put(curtain, c.base * C(0, 80 * (1 - out(down)), 0))
		local low = out(part(t, 2, 3.4))
		c.put(moon, c.base * C(0, 58 * (1 - low) - 2 + part(t, 3.45, 4) * 90, 2.5) * A(0, 0, sin(t * 3) * 0.06))
		return if t > 1.9 then c.base * C(0, 58 * (1 - low), 0) * A(0, 0, sin(t * 3) * 0.06 * (1 - part(t, 3.2, 3.5))) else nil
	end
end

-- Готовит появление. Возвращает update(t) и finish(). Детали босса после finish стоят на своих местах.
function BossEntry.new(kind: string, given: any): ((t: number) -> CFrame?, () -> ())
	local c = given
	local props, kept, done = {}, {}, {}
	function c.prop(make: (any) -> ()): any
		local rig = Kit.build("BossProp", make)
		Kit.pose(rig, C(0, -200, 0), STILL)
		rig.model.Parent = c.fx.folder
		table.insert(props, rig)
		return rig
	end
	function c.put(rig: any, at: CFrame)
		Kit.pose(rig, at, STILL)
	end
	function c.keep(p: Instance)
		table.insert(kept, p)
	end
	function c.once(name: string): boolean
		if done[name] then
			return false
		end
		done[name] = true
		return true
	end
	local update = ENTRY[kind](c)
	return update, function()
		for _, rig in props do
			rig.model:Destroy()
		end
		for _, p in kept do
			p:Destroy()
		end
		for _, g in c.rig.groups do
			g.extra = C()
		end
	end
end
BossEntry.has = function(kind: string): boolean
	return ENTRY[kind] ~= nil
end

return BossEntry
