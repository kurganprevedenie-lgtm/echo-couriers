-- Красота битвы с боссом (klarik9107): следы ударов, погода на боссе, позы ожидания, знак фазы, лучи у подарка.
-- Зовёт BossMode.luau, числа в src/shared/BossShow.luau. Всё лежит в папке битвы и уходит вместе с ней.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Show = require(Shared:WaitForChild("BossShow"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local M = Enum.Material
local AWAY = C(0, -90, 0)

-- Чем остаётся след удара на каждой карте
local MARKS: { [string]: { Color3 } } = {
	dock = { rgb(36, 40, 62), rgb(255, 154, 53) }, moscow = { rgb(240, 246, 255), rgb(190, 206, 232) }, garden = { rgb(120, 84, 58), rgb(255, 160, 200) },
	abyss = { rgb(20, 52, 72), rgb(110, 240, 220) }, village = { rgb(96, 68, 46), rgb(170, 130, 80) }, kitchen = { rgb(226, 90, 76), rgb(255, 200, 130) },
	attic = { rgb(70, 54, 66), rgb(210, 190, 160) }, mine = { rgb(46, 40, 62), rgb(180, 120, 245) }, aul = { rgb(116, 104, 88), rgb(200, 180, 150) },
	iceport = { rgb(150, 200, 235), rgb(240, 250, 255) }, volcano = { rgb(52, 40, 46), rgb(255, 120, 50) }, airport = { rgb(60, 64, 80), rgb(240, 206, 110) },
	lunapark = { rgb(90, 80, 120), rgb(255, 146, 196) },
}

local BossExtras = {}
export type Extras = { event: (any) -> (), update: (number) -> CFrame }

function BossExtras.new(r: any): Extras
	local folder = Instance.new("Folder")
	folder.Name = "Extras"
	folder.Parent = r.folder
	local fall = r.given.world:GetAttribute("Fall") -- погода карты в ту минуту, когда пришёл босс
	local tones = MARKS[Level.id] or MARKS.dock
	local a = rgb(r.boss.a[1], r.boss.a[2], r.boss.a[3])
	local b = rgb(r.boss.b[1], r.boss.b[2], r.boss.b[3])
	local function part(shape: string, size: Vector3, color: Color3, see: number, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size, p.Color, p.Transparency, p.Material, p.CFrame = size, color, see, material or M.SmoothPlastic, AWAY
		p.Parent = folder
		return p
	end

	-- Следы: пятно и четыре осколка. Старые переезжают на новое место, лишних деталей не бывает.
	local marks: { any } = {}
	local nextMark, clock, idle = 0, 0, 0
	local function mark(x: number, z: number, size: number)
		nextMark = nextMark % (if r.weak then 6 else Show.MARKS) + 1
		local m = marks[nextMark]
		if not m then
			m = { spot = part("Cylinder", V(0.1, 1, 1), tones[1], 1), bits = {} }
			for i = 1, 4 do
				m.bits[i] = part("Block", V(0.9, 0.12, 0.3), tones[2], 1)
			end
			marks[nextMark] = m
		end
		m.age = 0
		size = math.min(size, 5)
		m.spot.Size = V(0.1, size * 1.5, size * 1.5)
		m.spot.CFrame = C(x, 0.2 + nextMark * 0.004, z) * A(0, 0, pi / 2)
		for i, q in m.bits do
			local w = i * pi / 2 + nextMark
			q.CFrame = C(x + cos(w) * size * 0.8, 0.3, z + sin(w) * size * 0.8) * A(0, -w + 0.4, 0)
		end
	end

	-- Капли или снежинки на боссе
	local drops = {}
	if fall then
		for i = 1, 10 do
			drops[i] = part("Ball", V(1, 1, 1) * (if fall == "snow" then 0.55 else 0.35), if fall == "snow" then rgb(250, 252, 255) else rgb(160, 215, 250), 1)
		end
	end
	-- Знак фазы: во второй вокруг босса кружат осколки, в третьей поднимаются искры и дышит кольцо
	local shards, sparks = {}, {}
	for i = 1, 6 do
		shards[i] = part("Block", V(0.9, 1.7, 0.35), if i % 2 == 0 then a else b, 1, M.Neon)
	end
	for i = 1, 8 do
		sparks[i] = part("Ball", V(0.5, 0.5, 0.5), if i % 2 == 0 then a else rgb(255, 230, 150), 1, M.Neon)
	end
	local ring = part("Cylinder", V(0.12, 20, 20), a, 1, M.Neon)
	local rays = {}

	local self = {}
	function self.event(e: any)
		if e.kind == "strike" then
			local s = e.attack
			if s.x and s.r and (s.kind == "slam" or s.kind == "rain") then
				mark(s.x, s.z, s.r)
			elseif (s.kind == "beam" or s.kind == "sweep") and s.angle then
				for far = 11, 23, 6 do
					mark(r.arena.x + sin(s.angle) * far, r.arena.z + cos(s.angle) * far, 1.6)
				end
			end
		elseif e.kind == "hurt" then
			mark(e.x, e.z, 1.5)
		end
	end

	function self.update(dt: number): CFrame
		clock += dt
		local stage, t = r.stage, r.since
		local fight = stage == "fight" or stage == "break"
		local phase = if r.fight then r.fight.phase else 1
		local quiet = calm()
		for _, m in marks do
			m.age += dt
			local see = 1 - Show.mark(m.age) * 0.75
			if stage == "won" then
				see = math.max(see, Show.smooth(t / 4)) -- после победы пол чистый
			end
			m.spot.Transparency = see
			for _, q in m.bits do
				q.Transparency = if r.weak then 1 else see
			end
		end

		local extra = CFrame.identity
		-- Поза ожидания: только когда не замахивается
		local rest = if stage == "fight" and r.time > r.windAt + 0.6 and (r.dance or 0) <= 0 then 1 else 0
		idle += (rest - idle) * (1 - math.exp(-4 * dt))
		if idle > 0.01 then
			local nod, look, up, tilt, turn = Show.idle(Level.id, clock)
			r.pose.nod += nod * idle
			r.pose.look += look * idle * 0.6
			extra *= C(0, up * idle, 0) * A(0, turn * idle, tilt * idle)
		end
		-- Погода: ежится под каплями и раз в несколько секунд отряхивается
		if fall and #drops > 0 then
			local active = fight and not r.weak
			local k = if active then Show.shake(clock) else 0
			if k > 0 and not quiet then
				extra *= A(0, sin(clock * 26) * 0.07 * k, sin(clock * 23) * 0.035 * k)
			end
			local u = clock % 7 / 0.9
			for i, p in drops do
				if not active then
					p.Transparency = 1
				elseif u < 1.6 then -- брызги разлетаются
					local w = i * 0.63
					local far = 5 + u * 9
					p.CFrame = C(r.arena.x + cos(w) * far, math.max(17 + i % 3 * 2 + u * 7 - u * u * 13, 0.3), r.arena.z + sin(w) * far)
					p.Transparency = math.clamp(u - 0.6, 0, 1)
				else -- копятся на макушке и стекают
					local v = (clock * (if fall == "snow" then 0.12 else 0.5) + i * 0.1) % 1
					local w = i * 2.4
					p.CFrame = C(r.arena.x + cos(w) * (2.5 + v * 3.5), 21 - v * v * 15, r.arena.z + sin(w) * (2.5 + v * 3.5))
					p.Transparency = 0.1 + v * 0.7
				end
			end
		end
		-- Знак фазы
		local two = fight and phase == 2
		for i, p in shards do
			local show = two and not (r.weak and i % 2 == 0)
			p.Transparency = if show then 0.15 else 1
			if show then
				local w = clock * 0.9 + i * pi / 3
				p.CFrame = C(r.arena.x + cos(w) * 11, 8 + sin(clock * 1.7 + i) * 1.6, r.arena.z + sin(w) * 11) * A(0.4, -w, clock + i)
			end
		end
		local three = fight and phase >= 3
		for i, p in sparks do
			local show = three and not (r.weak and i % 2 == 0)
			local v = (clock * 0.45 + i / 8) % 1
			p.Transparency = if show then 0.1 + v * 0.9 else 1
			if show then
				local w = i * 2.4 + v * 1.5
				p.CFrame = C(r.arena.x + cos(w) * (9.5 - v * 2), 0.6 + v * 19, r.arena.z + sin(w) * (9.5 - v * 2))
			end
		end
		ring.Transparency = if three then (if quiet then 0.6 else 0.6 + sin(clock * 2.2) * 0.12) else 1
		if three then
			local wide = 20 + (if quiet then 0 else sin(clock * 2.2) * 0.8)
			ring.Size = V(0.12, wide, wide)
			ring.CFrame = C(r.arena.x, 0.32, r.arena.z) * A(0, 0, pi / 2)
		end
		-- Подарок: за ним раскрываются лучи, вокруг летает лента
		if stage == "won" and r.gift then
			if #rays == 0 then
				for i = 1, 8 do
					rays[i] = part("Block", V(0.5, 1, 0.1), if i % 2 == 0 then rgb(255, 226, 140) else a:Lerp(Color3.new(1, 1, 1), 0.4), 0.45, M.Neon)
				end
			end
			local u = Show.smooth((t - 5.6) / 0.7) * (1 - Show.close(t))
			local base = C(r.arena.x, 0, r.arena.z) * A(0, r.yaw, 0) * V(0, 0, -14) + V(0, 8.5, 0)
			local face = CFrame.lookAt(base, r.eye or base + V(0, 0, 1))
			for i, p in rays do
				p.Transparency = if u < 0.02 or r.weak and i % 2 == 0 then 1 else 1 - u * 0.5
				p.Size = V(0.95, math.max(6 * u, 0.05), 0.1)
				p.CFrame = face * C(0, 0, 2.6) * A(0, 0, i * pi / 4 + clock * (if quiet then 0.1 else 0.35)) * C(0, 3.6 + 2.5 * u, 0)
			end
		end
		return extra
	end
	return self
end

return BossExtras
