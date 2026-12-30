-- Всё, что летает в битве с боссом (klarik9107): метки на полу, снаряды, лучи, кольца, заряды. Правила в BossRules.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared:WaitForChild("BossRules"))
local Shots = require(script.Parent:WaitForChild("BossShots"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local FLOOR = 0.42 -- метки чуть выше дорог и ковриков
local GREEN = Color3.fromRGB(96, 255, 176) -- всё зелёное помогает
local SEGMENTS = 40

local BossFx = {}

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

function BossFx.new(parent: Instance, arena: Rules.Arena, boss: any): any
	local folder = Instance.new("Folder")
	folder.Name = "BossFx"
	folder.Parent = parent
	local colorA, colorB, dust = rgb(boss.a), rgb(boss.b), rgb(boss.dust)
	local fx: any = { folder = folder, shake = 0, flinch = 0 }
	local views: { [number]: any } = {} -- атаки по номеру
	local bolts: { any } = {}
	local time = 0

	local function part(shape: string, size: Vector3, at: CFrame, color: Color3, alpha: number, material: Enum.Material?): Part
		local p = Instance.new("Part")
		if shape == "Ball" then
			p.Shape = Enum.PartType.Ball
		elseif shape == "Cylinder" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Name = "BossFx"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size, p.CFrame, p.Color, p.Transparency, p.Material = size, at, color, alpha, material or Enum.Material.Neon
		p.Parent = folder
		return p
	end
	fx.part = part
	local UP = A(0, 0, pi / 2)
	local function disc(x: number, z: number, r: number, color: Color3, alpha: number, y: number?): Part
		return part("Cylinder", V(0.12, r * 2, r * 2), C(x, y or FLOOR, z) * UP, color, alpha)
	end
	fx.disc = disc
	local function strip(angle: number, from: number, to: number, wide: number, color: Color3, alpha: number, y: number, high: number): Part
		local mid = (from + to) / 2
		return part("Block", V(wide, high, to - from), C(arena.x + sin(angle) * mid, y, arena.z + cos(angle) * mid) * A(0, angle, 0), color, alpha)
	end
	local function lay(p: Part, angle: number, from: number, to: number, y: number)
		local mid = (from + to) / 2
		p.CFrame = C(arena.x + sin(angle) * mid, y, arena.z + cos(angle) * mid) * A(0, angle, 0)
	end
	local function fade(p: Part, seconds: number, goal: { [string]: any })
		TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
		Debris:AddItem(p, seconds + 0.05)
	end

	function fx.jolt(power: number)
		if not calm() then
			fx.shake = math.max(fx.shake, power)
		end
	end
	-- Кольцо по полу и облачка пыли.
	function fx.impact(x: number, z: number, r: number, color: Color3?)
		local ring = disc(x, z, r * 0.4, color or colorB, 0.35, FLOOR + 0.1)
		fade(ring, 0.45, { Size = V(0.12, r * 2.7, r * 2.7), Transparency = 1 })
		for i = 1, 6 do
			local a = i * pi / 3 + x
			local puff = part("Ball", V(1, 1, 1), C(x + sin(a) * r * 0.4, 0.8, z + cos(a) * r * 0.4), dust, 0.15, Enum.Material.SmoothPlastic)
			fade(puff, 0.5, { Size = V(1, 1, 1) * (r * 0.42), Position = V(x + sin(a) * r * 0.95, 1.5, z + cos(a) * r * 0.95), Transparency = 1 })
		end
	end
	-- Волна от рёва.
	function fx.roar(y: number)
		for i = 0, 2 do
			task.delay(i * 0.16, function()
				if folder.Parent then
					local ring = disc(arena.x, arena.z, 8, if i == 1 then colorB else colorA, 0.5, y + i * 0.3)
					fade(ring, 0.8, { Size = V(0.12, 110, 110), Transparency = 1 })
				end
			end)
		end
	end

	local make: { [string]: (any, any) -> () } = {}
	local function drop(v: any, a: any, size: number)
		v.outer = disc(a.x, a.z, a.r, colorA, 0.62)
		v.inner = disc(a.x, a.z, 0.4, colorB, 0.42, FLOOR + 0.06)
		v.cross = part("Block", V(a.r * 1.5, 0.1, 0.5), C(a.x, FLOOR + 0.12, a.z) * A(0, pi / 4, 0), colorB, 0.3)
		v.cross2 = part("Block", V(a.r * 1.5, 0.1, 0.5), C(a.x, FLOOR + 0.12, a.z) * A(0, -pi / 4, 0), colorB, 0.3)
		v.shot = Shots.new(boss.shot, size)
		v.turn = a.id * 1.3
	end
	make.slam = function(v, a)
		drop(v, a, 2.1)
	end
	make.rain = function(v, a)
		drop(v, a, 1.4)
	end
	make.pool = function(v, a)
		drop(v, a, 1.6)
	end
	make.beam = function(v, a)
		v.line = strip(a.angle, 6, a.r, a.wide * 2, colorA, 0.65, FLOOR, 0.1)
		v.core = strip(a.angle, 6, a.r, 0.5, colorB, 0.2, FLOOR + 0.08, 0.1)
	end
	make.sweep = make.beam
	make.wave = function(v, a)
		v.inner = disc(arena.x, arena.z, 9, colorA, 0.55)
		v.marks = {}
		for _, gap in a.gaps do -- зелёная дорожка: здесь пройдёшь
			for i = 1, 5 do
				local r = 10 + i * 6
				table.insert(v.marks, disc(arena.x + sin(gap) * r, arena.z + cos(gap) * r, 1 + i * 0.28, GREEN, 0.4))
			end
		end
	end
	make.roll = function(v, a)
		v.line = strip(a.angle, 8, arena.r, 3.6, colorA, 0.72, FLOOR, 0.1)
		v.shot = Shots.new(boss.shot, 1.15)
	end
	make.hunt = function(v, a)
		v.outer = disc(a.x, a.z, 3.2, colorA, 0.4)
		v.shot = Shots.new(boss.shot, 1.1, true)
	end

	local function destroy(v: any)
		for _, thing in v do
			if typeof(thing) == "Instance" then
				thing:Destroy()
			elseif type(thing) == "table" then
				if thing.model then
					thing.model:Destroy()
				else
					for _, p in thing do
						p:Destroy()
					end
				end
			end
		end
	end

	function fx.attack(a: any)
		local v: any = {}
		make[a.kind](v, a)
		if v.shot then
			Shots.put(v.shot, C(a.x, -60, a.z))
			v.shot.model.Parent = folder
		end
		views[a.id] = { view = v, attack = a }
	end
	function fx.strike(a: any)
		local entry = views[a.id]
		if not entry then
			return
		end
		local v = entry.view
		if a.kind == "slam" or a.kind == "rain" or a.kind == "pool" then
			fx.impact(a.x, a.z, a.r)
			fx.jolt(if a.kind == "slam" then 0.9 else 0.4)
			for _, name in { "outer", "inner", "cross", "cross2" } do
				v[name]:Destroy()
				v[name] = nil
			end
			if a.kind == "pool" then
				v.outer = disc(a.x, a.z, a.r, colorA, 0.2)
				v.inner = disc(a.x, a.z, a.r * 0.7, colorB, 0.35, FLOOR + 0.06)
				v.bubbles = {}
				for i = 1, 5 do
					table.insert(v.bubbles, part("Ball", V(1, 1, 1) * (0.7 + i * 0.14), C(a.x, FLOOR, a.z), colorB, 0.15))
				end
				v.shot.model:Destroy()
				v.shot = nil
			end
		elseif a.kind == "beam" or a.kind == "sweep" then
			destroy(v)
			table.clear(v)
			v.line = strip(a.angle, 5, a.r, a.wide * 2, colorA, 0.35, 1.7, 2.6)
			v.core = strip(a.angle, 5, a.r, a.wide * 0.9, Color3.new(1, 1, 1), 0.05, 1.7, 2.9)
			v.glow = strip(a.angle, 5, a.r, a.wide * 3, colorB, 0.7, FLOOR, 0.1)
			fx.jolt(0.6)
		elseif a.kind == "wave" then
			v.inner:Destroy()
			v.inner = nil
			v.wall = {}
			for i = 1, SEGMENTS do
				local angle = i * 2 * pi / SEGMENTS
				local open = false
				for _, gap in a.gaps do
					open = open or math.abs((angle - gap + pi) % (2 * pi) - pi) < a.wide
				end
				if not open then
					local p = part("Block", V(1, 1.8, 1.2), C(arena.x, 1.2, arena.z), if i % 2 == 0 then colorA else colorB, 0.1)
					p:SetAttribute("Angle", angle)
					table.insert(v.wall, p)
				end
			end
			fx.jolt(0.8)
		elseif a.kind == "roll" then
			fx.jolt(0.3)
		end
	end
	function fx.gone(a: any)
		local entry = views[a.id]
		views[a.id] = nil
		if not entry then
			return
		end
		if a.kind == "hunt" or a.kind == "roll" then
			local x, z = Rules.at(a, a.till)
			if a.kind == "hunt" then
				x, z = a.x, a.z
			end
			Effects.pop(folder, V(x, 1, z), colorA)
		end
		destroy(entry.view)
	end

	-- Заряд летит в босса. from: откуда, seconds: сколько летит, big: заряд игрока, иначе маленький от эхо.
	function fx.bolt(from: Vector3, seconds: number, big: boolean)
		local size = if big then 2.6 else 1.3
		local list = {}
		for i = 0, if big then 4 else 2 do
			table.insert(list, part("Ball", V(1, 1, 1) * size * (1 - i * 0.17), C(from), if i == 0 then Color3.new(1, 1, 1) else GREEN, i * 0.16))
		end
		table.insert(bolts, { list = list, from = from, born = time, time = seconds, side = (#bolts % 2 * 2 - 1) * (if big then 5 else 9), big = big })
	end

	function fx.update(dt: number, clock: number, target: Vector3)
		time += dt
		fx.shake *= math.exp(-6 * dt)
		fx.flinch *= math.exp(-5 * dt)
		local blink = 0.5 + 0.5 * sin(time * 16)
		for _, entry in views do
			local v, a = entry.view, entry.attack
			local warm = math.clamp((clock - a.born) / math.max(a.hit - a.born, 0.01), 0, 1)
			local before = clock < a.hit
			if a.kind == "slam" or a.kind == "rain" or a.kind == "pool" then
				if before then
					v.inner.Size = V(0.12, 1, 1) + V(0, 1, 1) * (a.r * 2 - 1) * warm
					v.outer.Transparency = if clock < a.born then 1 else 0.5 + blink * 0.2
					local hidden = if clock < a.born then 1 else 0.3
					v.inner.Transparency, v.cross.Transparency, v.cross2.Transparency = hidden, hidden, hidden
					local left = a.hit - clock
					local y = if left < 0.6 then 1.6 + (left / 0.6) * 46 else -60
					Shots.put(v.shot, C(a.x, y, a.z) * A(left * 7, v.turn, left * 4))
				elseif v.shot then
					local done = math.clamp((clock - a.hit) / (a.till - a.hit), 0, 1)
					Shots.put(v.shot, C(a.x, 1.6 - done * 5, a.z) * A(0, v.turn, 0))
				elseif v.bubbles then
					local last = math.clamp((a.till - clock) / 0.6, 0, 1)
					v.outer.Size = V(0.12, a.r * 2, a.r * 2) * V(1, last, last) + V(0, 0.1, 0.1)
					v.inner.Size = V(0.12, a.r * 1.4, a.r * 1.4) * V(1, last, last) + V(0, 0.1, 0.1)
					for i, p in v.bubbles do
						local u = (time * 0.7 + i * 0.37) % 1
						local b = i * 2.4
						p.Position = V(a.x + sin(b) * a.r * 0.6, FLOOR + u * 2.2, a.z + cos(b) * a.r * 0.6)
						p.Transparency = 0.15 + u * 0.85
					end
				end
			elseif a.kind == "beam" or a.kind == "sweep" then
				local angle = Rules.beam(a, clock)
				if before then
					v.line.Transparency = 0.5 + blink * 0.25
					v.core.Size = V(0.4 + warm * a.wide * 1.6, 0.1, v.core.Size.Z)
					if a.spin ~= 0 then -- стрелка, куда поедет луч
						lay(v.core, angle + a.spin * (time * 0.8 % 0.35), 6, a.r, FLOOR + 0.08)
					end
				else
					lay(v.line, angle, 5, a.r, 1.7)
					lay(v.core, angle, 5, a.r, 1.7)
					lay(v.glow, angle, 5, a.r, FLOOR)
					local thin = math.clamp((a.till - clock) / 0.18, 0.05, 1)
					v.core.Size = V(a.wide * (0.75 + blink * 0.3) * thin, 2.9 * thin, v.core.Size.Z)
					v.line.Size = V(a.wide * 2 * thin, 2.6 * thin, v.line.Size.Z)
				end
			elseif a.kind == "wave" then
				if before then
					v.inner.Size = V(0.12, 8 + warm * 14, 8 + warm * 14)
				elseif v.wall then
					local r = Rules.ring(a, clock)
					local long = 2 * pi * r / SEGMENTS + 0.15
					for _, p in v.wall do
						local angle = p:GetAttribute("Angle")
						p.Size = V(long, 1.8, 1.2)
						p.CFrame = C(arena.x + sin(angle) * r, 1.2 + sin(angle * 6 + time * 12) * 0.25, arena.z + cos(angle) * r) * A(0, angle, 0)
					end
				end
				for i, p in v.marks do
					p.Transparency = 0.25 + 0.5 * ((time * 2 - i * 0.2) % 1)
				end
			elseif a.kind == "roll" then
				local x, z = Rules.at(a, clock)
				local gone = Rules.far(x, z, arena.x, arena.z) > arena.r
				local grow = if before then warm else 1
				local travelled = if before then 0 else (clock - a.hit) * 14 / 2.3
				v.line.Transparency = if before then 0.55 + blink * 0.2 else 0.85
				Shots.put(v.shot, C(x, if gone then -60 else 2.4 * grow, z) * A(0, a.angle, 0) * A(travelled, 0, 0))
			elseif a.kind == "hunt" then
				local hop = math.abs(sin(time * 9))
				local face = math.atan2(a.x - target.X, a.z - target.Z)
				v.outer.Position = V(a.x, FLOOR, a.z)
				Shots.put(v.shot, C(a.x, (if before then -3 + warm * 5.4 else 2.4) + hop * 1.3, a.z) * A(-0.1 - hop * 0.15, face, sin(time * 9) * 0.1))
			end
		end
		local to = V(arena.x, 10, arena.z)
		for i = #bolts, 1, -1 do
			local b = bolts[i]
			local u = (time - b.born) / b.time
			if u >= 1.08 then
				for _, p in b.list do
					p:Destroy()
				end
				table.remove(bolts, i)
				if b.big then
					fx.flinch = 1
					Effects.pop(folder, to + (target - to).Unit * 5, GREEN)
					Effects.burst(folder, to + (target - to).Unit * 5, { Color = colorB, Material = Enum.Material.Neon }, 7)
					fx.jolt(0.5)
				end
			else
				local along = to - b.from
				local side = V(along.Z, 0, -along.X).Unit * b.side
				for j, p in b.list do
					local w = math.clamp(u - (j - 1) * 0.06, 0, 1)
					p.Position = b.from + along * (w * w) + side * sin(w * pi) + V(0, sin(w * pi) * 7, 0)
				end
			end
		end
	end

	function fx.clear()
		for id, entry in views do
			destroy(entry.view)
			views[id] = nil
		end
		for _, b in bolts do
			for _, p in b.list do
				p:Destroy()
			end
		end
		table.clear(bolts)
	end
	function fx.destroy()
		fx.clear()
		folder:Destroy()
	end
	return fx
end

return BossFx
