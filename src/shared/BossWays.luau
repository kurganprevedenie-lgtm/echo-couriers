-- Как победить босса: у каждого своя механика (klarik9107). Без Roblox API, тест tests/boss.luau.
-- Предметы механики лежат в f.things, картинку им рисует BossThings.luau. Удар по боссу: Rules.hit.
local Rules = require("./BossRules")
local Level = require("./Level")

type Fight = Rules.Fight
local far, put, drop, hit, note = Rules.far, Rules.put, Rules.drop, Rules.hit, Rules.note
local pi, sin, cos = math.pi, math.sin, math.cos

local BossWays: { [string]: any } = {}

local function count(f: Fight, kind: string): number
	local n = 0
	for _, t in f.things do
		n += if t.kind == kind then 1 else 0
	end
	return n
end
local function nearest(f: Fight, kind: string, x: number, z: number, test: ((any) -> boolean)?): any
	local best, value = nil, math.huge
	for _, t in f.things do
		local d = far(t.x, t.z, x, z)
		if t.kind == kind and d < value and (not test or test(t)) then
			best, value = t, d
		end
	end
	return best, value
end
local function turnTo(a: number, b: number): number
	return (b - a + pi) % (2 * pi) - pi
end
-- Чуть подправить полёт в сторону босса: ребёнку достаточно попасть примерно.
local function help(f: Fight, x: number, z: number, angle: number, within: number, power: number): number
	local want = math.atan2(f.arena.x - x, f.arena.z - z)
	local off = turnTo(angle, want)
	return if math.abs(off) < within then angle + off * power else angle
end
local function rain(f: Fight, body: any, n: number)
	for i = 1, n do
		local c = if i == 1 then { x = body.x, z = body.z } else Rules.cell(f)
		Rules.extra(f, "rain", c.x, c.z, 5, 1.3, i * 0.15)
	end
end

-- 1. Док. Зацепи ящик. Когда магнит включится, ящик сам прилетит крану в лоб. Без ящика магнит тянет тебя.
BossWays.dock = {
	need = 3,
	step = function(f, body, dt)
		local w = f.w
		w.t = (w.t or 0) + dt
		local long = 3.4 + 3.2
		local t = w.t % long
		local warn, on = t > 3.4 and t < 4.2, t >= 4.2
		if warn and not w.warned then
			note(f, "magnetWarn")
		elseif on and not w.pulling then
			note(f, "magnetOn")
		end
		w.warned, w.pulling = warn, on
		local magnet = nearest(f, "magnet", f.arena.x, f.arena.z) or put(f, "magnet", f.arena.x, f.arena.z, 34)
		magnet.on, magnet.u = on, if warn then (t - 3.4) / 0.8 elseif on then 1 else 0
		if count(f, "crate") < 3 then
			local c = Rules.spot(f, body.x, body.z, 12, 13)
			put(f, "crate", c.x, c.z, 4.6)
		end
		local crate = w.crate
		if not crate then
			local c, d = nearest(f, "crate", body.x, body.z)
			if c and d < c.r then
				w.crate, crate = c, c
				c.on = true
				note(f, "grab", c.x, c.z)
			end
		end
		if crate then -- едет сзади на крюке
			local bx, bz = body.x + sin(body.yaw) * 4.4, body.z + cos(body.yaw) * 4.4
			local k = 1 - math.exp(-12 * dt)
			crate.x += (bx - crate.x) * k
			crate.z += (bz - crate.z) * k
			crate.yaw = body.yaw
			if on then
				hit(f, crate.x, crate.z)
				drop(f, crate)
				w.crate = nil
			end
		elseif on then
			local d = math.max(far(body.x, body.z, f.arena.x, f.arena.z), 0.1)
			local x, z = body.x + (f.arena.x - body.x) / d * 9 * dt, body.z + (f.arena.z - body.z) / d * 9 * dt
			if d > Rules.BODY + 4 and not Level.blocked(x, z, 2.2) then
				body.x, body.z = x, z
			end
		end
	end,
	goal = function(f, body)
		local c = nearest(f, "crate", body.x, body.z)
		if f.w.crate or not c then
			return f.arena.start.x, f.arena.start.z
		end
		return c.x, c.z
	end,
}

-- 2. Москва. Объезжай вентиль по кругу: полный круг закручивает его, самовар свистит и теряет пар.
BossWays.moscow = {
	need = 2,
	pace = 1.15,
	step = function(f, body, dt)
		if count(f, "valve") < 2 then
			local best, value = nil, -math.huge -- вентиль ставим там, где вокруг просторно
			for _ = 1, 24 do
				local c = Rules.spot(f, body.x, body.z, 14, 26, 18, 38)
				local v = 0
				for i = 0, 11 do
					local x, z = c.x + sin(i * pi / 6) * 8, c.z + cos(i * pi / 6) * 8
					v += if Level.blocked(x, z, 2.2) or far(x, z, f.arena.x, f.arena.z) > f.arena.r - 2 then 0 else 1
				end
				if v > value then
					best, value = c, v
				end
			end
			put(f, "valve", best.x, best.z, 15)
		end
		for _, t in table.clone(f.things) do
			local d = far(t.x, t.z, body.x, body.z)
			if d < t.r and d > 1.5 then
				local a = math.atan2(body.x - t.x, body.z - t.z)
				if t.data.last then
					t.data.sum = (t.data.sum or 0) + turnTo(t.data.last, a)
				end
				t.data.last = a
				t.on = true
			else
				t.data.last, t.on = nil, false
			end
			local before = t.u
			t.u = math.min(math.abs(t.data.sum or 0) / (2 * pi), 1)
			t.yaw = t.data.sum or 0
			if math.floor(t.u * 4) > math.floor(before * 4) then
				note(f, "ratchet", t.x, t.z)
			end
			if t.u >= 1 then
				hit(f, t.x, t.z)
				drop(f, t)
			end
		end
	end,
	goal = function(f, body)
		local t, d = nearest(f, "valve", body.x, body.z)
		if not t then
			return nil
		end
		if d > 14 then
			return t.x, t.z
		end
		local way = if (t.data.sum or 0) < 0 then -1 else 1
		local a = math.atan2(body.x - t.x, body.z - t.z) + way * 0.9
		return t.x + sin(a) * 7.5, t.z + cos(a) * 7.5
	end,
}

-- 3. Сад. Голова кусает туда, где ты стоишь. Встань у кактуса и вовремя уезжай: цапнет кактус.
BossWays.garden = {
	need = 3,
	pace = 1.7,
	step = function(f, body, dt)
		local w = f.w
		if count(f, "cactus") < 3 and f.clock > (w.next or 0) then
			local c = Rules.spot(f, body.x, body.z, 8, 15, 14, 40)
			put(f, "cactus", c.x, c.z, 3)
		end
		w.bite = (w.bite or 2.4) - dt
		if w.bite <= 0 then
			w.bite = 3.4 - f.phase * 0.3
			local a = Rules.extra(f, "slam", body.x, body.z, 6.5, 1.15)
			w.mine = a.id
			note(f, "bite")
		end
	end,
	strike = function(f, a)
		if a.kind ~= "slam" then
			return
		end
		for _, t in table.clone(f.things) do
			if t.kind == "cactus" and far(a.x, a.z, t.x, t.z) < a.r + 3 then
				hit(f, t.x, t.z)
				drop(f, t)
				f.w.next = f.clock + 1
				note(f, "ouch", t.x, t.z)
				return
			end
		end
	end,
	goal = function(f, body)
		local t = nearest(f, "cactus", body.x, body.z)
		if t then
			return t.x, t.z
		end
		return nil
	end,
}

-- 4. Бездна. Клякса гасит фонари по одному. Запомни порядок и проедь по ним так же.
BossWays.abyss = {
	need = 2,
	pace = 2.0,
	step = function(f, body, dt)
		local w = f.w
		if not w.order then
			for _, t in table.clone(f.things) do
				drop(f, t)
			end
			w.order, w.step, w.show, w.wait = {}, 1, 0, 0
			for i = 1, 4 do
				local c = Rules.spot(f, body.x, body.z, 7, 19, 14, 40)
				put(f, "lamp", c.x, c.z, 4.6, { index = i })
			end
			local pool = { 1, 2, 3, 4 }
			for i = 1, math.min(f.phase + 1, 4) do
				table.insert(w.order, table.remove(pool, math.clamp(math.floor(f.random() * #pool) + 1, 1, #pool)))
			end
		end
		local lamps = {}
		for _, t in f.things do
			lamps[t.data.index] = t
		end
		w.quiet = w.show ~= nil -- пока показывает, не нападает
		if w.show then -- показывает порядок
			local before = math.floor(w.show / 0.75)
			w.show += dt
			local now = math.floor(w.show / 0.75)
			for i, t in lamps do
				t.on = w.order[now] == i and w.show % 0.75 < 0.55
				t.data.number = if w.order[now] == i then now else 0
			end
			if now ~= before and w.order[now] then
				note(f, "lamp" .. now, lamps[w.order[now]].x, lamps[w.order[now]].z)
			end
			if now > #w.order then
				w.show, w.step, w.wait = nil, 1, 0
				for _, t in lamps do
					t.on, t.data.number = false, 0
				end
				note(f, "lampGo")
			end
			return
		end
		w.wait += dt
		local inside = nil
		for i, t in lamps do
			if far(t.x, t.z, body.x, body.z) < t.r then
				inside = i
			end
		end
		if inside and inside ~= w.inside and not lamps[inside].on then
			if inside == w.order[w.step] then
				lamps[inside].on = true
				lamps[inside].data.number = w.step
				note(f, "lamp" .. w.step, lamps[inside].x, lamps[inside].z)
				w.step += 1
				w.wait = 0
				if w.step > #w.order then
					hit(f, body.x, body.z)
					w.order = nil
				end
			else
				note(f, "wrong", lamps[inside].x, lamps[inside].z)
				rain(f, body, 4)
				w.show, w.step = -0.6, 1
				for _, t in lamps do
					t.on, t.data.number = false, 0
				end
			end
		end
		w.inside = inside
		if w.wait > 9 then -- забыл: покажем ещё раз
			w.show = 0
		end
	end,
	goal = function(f, body)
		local w = f.w
		if w.order and not w.show then
			for _, t in f.things do
				if t.data.index == w.order[w.step] then
					return t.x, t.z
				end
			end
		end
		return nil
	end,
}

-- 5. Деревня. Вороны взлетают прочь от машины. Заедь сзади и спугни стаю на пугало.
BossWays.village = {
	need = 3,
	pace = 1.35,
	step = function(f, body, dt)
		local w = f.w
		if count(f, "crows") < 3 and f.clock > (w.next or 0) then
			local c = Rules.spot(f, body.x, body.z, 15, 15, 14, 30)
			put(f, "crows", c.x, c.z, 6.5)
		end
		for _, t in table.clone(f.things) do
			local d = far(t.x, t.z, body.x, body.z)
			if not t.on and d < t.r and f.clock - t.born > 0.6 then
				local a = math.atan2(t.x - body.x, t.z - body.z)
				a = help(f, t.x, t.z, a, 1.55, 0.92)
				t.on, t.vx, t.vz, t.yaw = true, sin(a) * 30, cos(a) * 30, a
				note(f, "caw", t.x, t.z)
			end
			if t.on then
				t.x += t.vx * dt
				t.z += t.vz * dt
				t.y = math.min(t.y + 9 * dt, 7)
				for _, o in f.attacks do -- стая сметает помощников пугала
					if o.kind == "hunt" and far(o.x, o.z, t.x, t.z) < 7 then
						o.till = math.min(o.till, f.clock)
					end
				end
				local middle = far(t.x, t.z, f.arena.x, f.arena.z)
				if middle < Rules.BODY then
					hit(f, t.x, t.z)
					drop(f, t)
					w.next = f.clock + 0.8
				elseif middle > f.arena.r + 6 then
					drop(f, t)
					w.next = f.clock + 0.8
				end
			end
		end
	end,
	goal = function(f, body)
		local t = nearest(f, "crows", body.x, body.z, function(o)
			return not o.on
		end)
		if not t then
			return nil
		end
		-- Сначала на дальнюю от босса сторону, потом к стае.
		local a = math.atan2(t.x - f.arena.x, t.z - f.arena.z)
		local here = math.atan2(body.x - t.x, body.z - t.z)
		if math.abs(turnTo(a, here)) < 1.2 then
			return t.x, t.z
		end
		a = here + math.clamp(turnTo(here, a), -0.9, 0.9)
		return t.x + sin(a) * 10.5, t.z + cos(a) * 10.5
	end,
}

-- 6. Кухня. Помидор катится, если его толкнуть машиной. Закати его в кастрюлю.
BossWays.kitchen = {
	need = 3,
	pace = 1.35,
	step = function(f, body, dt)
		local w = f.w
		if count(f, "tomato") < 2 and f.clock > (w.next or 0) then
			local c = Rules.spot(f, body.x, body.z, 12, 18, 17, 32)
			put(f, "tomato", c.x, c.z, 5.2)
		end
		for _, t in table.clone(f.things) do
			local d = far(t.x, t.z, body.x, body.z)
			if d < t.r and f.clock > (t.data.free or 0) then
				local a = help(f, t.x, t.z, math.atan2(t.x - body.x, t.z - body.z), 1.2, 0.7)
				local power = math.max(body.speed, 14) * 1.5
				t.vx, t.vz = sin(a) * power, cos(a) * power
				t.data.free, t.data.touched = f.clock + 0.35, f.clock
				note(f, "kick", t.x, t.z)
			end
			local speed = math.sqrt(t.vx ^ 2 + t.vz ^ 2)
			if speed > 0.1 then
				local x, z = t.x + t.vx * dt, t.z + t.vz * dt
				if Level.blocked(x, t.z, 1.6) then
					t.vx = -t.vx * 0.7
					x = t.x
				end
				if Level.blocked(x, z, 1.6) then
					t.vz = -t.vz * 0.7
					z = t.z
				end
				local middle = far(x, z, f.arena.x, f.arena.z)
				if middle > f.arena.r - 2 then -- край арены: катится обратно к середине
					t.vx, t.vz = (f.arena.x - x) / middle * speed * 0.6, (f.arena.z - z) / middle * speed * 0.6
				end
				t.x, t.z = x, z
				t.y += speed * dt -- сколько прокатился: по этому числу его крутит картинка
				local slow = math.max(speed - 11 * dt, 0) / speed
				t.vx *= slow
				t.vz *= slow
			end
			if far(t.x, t.z, f.arena.x, f.arena.z) < Rules.BODY + 2.5 then
				hit(f, t.x, t.z)
				drop(f, t)
				w.next = f.clock + 0.8
			elseif t.data.touched and speed < 0.2 and f.clock - t.data.touched > 7 then
				drop(f, t) -- застрял в углу
			end
		end
	end,
	goal = function(f, body)
		local t = nearest(f, "tomato", body.x, body.z)
		if not t then
			return nil
		end
		local a = math.atan2(t.x - f.arena.x, t.z - f.arena.z)
		if math.abs(turnTo(a, math.atan2(body.x - t.x, body.z - t.z))) < 1.1 then
			return t.x, t.z
		end
		return t.x + sin(a) * 8, t.z + cos(a) * 8
	end,
}

-- 7. Чердак. Стрелка идёт по кругу к светящемуся часу. Будь на нём в ту секунду, когда она придёт.
BossWays.attic = {
	need = 3,
	pace = 1.8,
	step = function(f, body, dt)
		local w = f.w
		if not w.spot then
			local c = Rules.spot(f, body.x, body.z, 14, 0, 14, 36)
			w.spot = put(f, "hour", c.x, c.z, 6)
			w.time = 5.6 - f.phase * 0.5
			w.left = w.time
			w.aim = math.atan2(c.x - f.arena.x, c.z - f.arena.z)
			w.hand = put(f, "hand", f.arena.x, f.arena.z, f.arena.r)
		end
		local before = math.ceil(w.left)
		w.left -= dt
		if math.ceil(w.left) ~= before and w.left > 0 then
			note(f, "tick")
		end
		w.spot.u = math.clamp(1 - w.left / w.time, 0, 1)
		w.spot.on = far(w.spot.x, w.spot.z, body.x, body.z) < w.spot.r
		w.hand.yaw = w.aim - math.max(w.left, 0) / w.time * 2 * pi
		if w.left <= 0 then
			if w.spot.on then
				hit(f, w.spot.x, w.spot.z)
			else
				note(f, "miss", w.spot.x, w.spot.z)
			end
			drop(f, w.spot)
			drop(f, w.hand)
			w.spot = nil
		end
	end,
	goal = function(f)
		if f.w.spot then
			return f.w.spot.x, f.w.spot.z
		end
		return nil
	end,
}

-- 8. Шахта. Кристаллы крепкие: разбивает их только рывок. Осколок летит в дракона.
BossWays.mine = {
	need = 3,
	pace = 1.35,
	step = function(f, body)
		local w = f.w
		if count(f, "gem") < 3 and f.clock > (w.next or 0) then
			local c = Rules.spot(f, body.x, body.z, 14, 15, 14, 40)
			put(f, "gem", c.x, c.z, 4.8)
		end
		for _, t in table.clone(f.things) do
			if far(t.x, t.z, body.x, body.z) < t.r then
				if (body.dashRemaining or 0) > 0 then
					hit(f, t.x, t.z)
					body.dashReadyAt = 0 -- осколок сразу заряжает новый рывок
					drop(f, t)
					w.next = f.clock + 0.7
				elseif not t.on then
					t.on = true
					body.speed *= 0.35
					note(f, "clink", t.x, t.z)
				end
			elseif far(t.x, t.z, body.x, body.z) > t.r + 2 then
				t.on = false
			end
		end
	end,
	goal = function(f, body)
		local t, d = nearest(f, "gem", body.x, body.z)
		if not t then
			return nil
		end
		return t.x, t.z, d < t.r or d < 11 and math.abs(turnTo(body.yaw + pi, math.atan2(t.x - body.x, t.z - body.z))) < 0.35
	end,
}

-- 9. Аул. Встань на барабан и держись, пока он не сыграет. Дэв пустится в пляс и сам себя стукнет.
BossWays.aul = {
	need = 2,
	pace = 1.15,
	step = function(f, body, dt)
		if count(f, "drum") < 2 then
			local c = Rules.spot(f, body.x, body.z, 14, 20, 14, 36)
			put(f, "drum", c.x, c.z, 6.5)
		end
		for _, t in table.clone(f.things) do
			t.on = far(t.x, t.z, body.x, body.z) < t.r
			local before = math.floor(t.u * 5)
			t.u = math.clamp(t.u + (if t.on then dt / 2.2 else -dt / 12), 0, 1)
			if math.floor(t.u * 5) > before then
				note(f, "drum", t.x, t.z)
			end
			if t.u >= 1 then
				hit(f, t.x, t.z)
				drop(f, t)
			end
		end
	end,
	goal = function(f, body)
		local t, d = nearest(f, "drum", body.x, body.z)
		if not t then
			return nil
		end
		return t.x, t.z, false, d < 5
	end,
}

-- 10. Порт. Возьми верёвку у столбика и проедь так, чтобы она задела моржа.
BossWays.iceport = {
	need = 2,
	step = function(f, body, dt)
		local w = f.w
		if count(f, "post") < 3 then
			local c = Rules.spot(f, body.x, body.z, 10, 18, 14, 36)
			put(f, "post", c.x, c.z, 4.6)
		end
		if not w.post then
			local t, d = nearest(f, "post", body.x, body.z)
			if t and d < t.r then
				w.post, w.left = t, 9
				t.on = true
				note(f, "rope", t.x, t.z)
			end
			return
		end
		local t = w.post
		w.left -= dt
		t.u = math.max(w.left / 9, 0)
		t.data.x, t.data.z = body.x, body.z
		-- Расстояние от босса до натянутой верёвки.
		local dx, dz = body.x - t.x, body.z - t.z
		local long = math.max(dx * dx + dz * dz, 0.1)
		local u = math.clamp(((f.arena.x - t.x) * dx + (f.arena.z - t.z) * dz) / long, 0, 1)
		if far(t.x + dx * u, t.z + dz * u, f.arena.x, f.arena.z) < Rules.BODY - 0.5 then
			hit(f, body.x, body.z)
			drop(f, t)
			w.post = nil
		elseif w.left <= 0 then
			t.on = false
			w.post = nil
			drop(f, t)
			note(f, "snap", t.x, t.z)
		end
	end,
	goal = function(f, body)
		local t = f.w.post
		if not t then
			t = nearest(f, "post", body.x, body.z)
			if not t then
				return nil
			end
			return t.x, t.z
		end
		-- На другую сторону от босса, объезжая его.
		local here = math.atan2(body.x - f.arena.x, body.z - f.arena.z)
		local want = math.atan2(f.arena.x - t.x, f.arena.z - t.z)
		local a = here + math.clamp(turnTo(here, want), -0.7, 0.7)
		return f.arena.x + sin(a) * 19, f.arena.z + cos(a) * 19
	end,
}

-- 11. Вулкан. Открылись кратеры: заткни все, пока лава не дошла доверху. Не успел: дождь из лавы.
BossWays.volcano = {
	need = 2,
	step = function(f, body, dt)
		local w = f.w
		if not w.left then
			w.count = if f.phase == 3 then 4 else 3
			for _ = 1, w.count do
				local c = Rules.spot(f, body.x, body.z, 9, 15, 13, 38)
				put(f, "vent", c.x, c.z, 4.8)
			end
			w.time = 12
			w.left = w.time
			note(f, "vents")
		end
		w.left -= dt
		local open = 0
		for _, t in f.things do
			if not t.on then
				t.u = math.clamp(1 - w.left / w.time, 0, 1)
				if far(t.x, t.z, body.x, body.z) < t.r then
					t.on = true
					note(f, "plug", t.x, t.z)
				else
					open += 1
				end
			end
		end
		if open == 0 or w.left <= 0 then
			if open == 0 then
				hit(f, body.x, body.z)
			else
				note(f, "wrong")
				for _, t in f.things do
					if not t.on then
						Rules.extra(f, "pool", t.x, t.z, 6, 0.8)
					end
				end
				rain(f, body, 4)
			end
			for _, t in table.clone(f.things) do
				drop(f, t)
			end
			w.left = nil
		end
	end,
	goal = function(f, body)
		local t = nearest(f, "vent", body.x, body.z, function(o)
			return not o.on
		end)
		if t then
			return t.x, t.z
		end
		return nil
	end,
}

-- 12. Аэропорт. Чемодан удирает. Догони его, и он влетит кондору в турбину.
BossWays.airport = {
	need = 2,
	step = function(f, body, dt)
		local w = f.w
		if count(f, "runner") < 1 and f.clock > (w.next or 0) then
			local c = Rules.spot(f, body.x, body.z, 18, 0, 13, 40)
			put(f, "runner", c.x, c.z, 5, { tx = c.x, tz = c.z, breath = 5 })
		end
		if not w.map then
			w.map = {}
			for _, c in f.arena.cells do
				w.map[c.x * 4096 + c.z] = true
			end
		end
		for _, t in table.clone(f.things) do
			local q = t.data
			q.breath -= dt
			t.on = q.breath < 0 -- запыхался и сидит
			if q.breath < -1.3 then
				q.breath = 4.5
			end
			local d = far(t.x, t.z, body.x, body.z)
			if d < t.r then
				hit(f, t.x, t.z)
				drop(f, t)
				w.next = f.clock + 0.8
				note(f, "caught", t.x, t.z)
			elseif not t.on then
				local step = far(q.tx, q.tz, t.x, t.z)
				if step < 0.5 then -- следующая клетка: подальше от машины и туда, где просторно
					local best, value = nil, -math.huge
					for a = -1, 1 do
						for b = -1, 1 do
							local x, z = q.tx + a * 3, q.tz + b * 3
							if (a ~= 0 or b ~= 0) and w.map[x * 4096 + z] and w.map[(q.tx + a * 3) * 4096 + q.tz] and w.map[q.tx * 4096 + z] then
								local v = far(x, z, body.x, body.z)
								for c = -1, 1 do
									for e = -1, 1 do
										v += if w.map[(x + c * 3) * 4096 + z + e * 3] then 0.35 else 0
									end
								end
								v += (a * t.vx + b * t.vz) * 0.9 -- любит бежать прямо
								if v > value then
									best, value = { x, z, a, b }, v
								end
							end
						end
					end
					if best then
						q.tx, q.tz, t.vx, t.vz = best[1], best[2], best[3], best[4]
					end
					step = math.max(far(q.tx, q.tz, t.x, t.z), 0.01)
				end
				local go = math.min((17 + f.phase * 2) * dt, step)
				t.yaw = math.atan2(q.tx - t.x, q.tz - t.z)
				t.x += (q.tx - t.x) / step * go
				t.z += (q.tz - t.z) / step * go
			end
		end
	end,
	goal = function(f, body)
		local t = nearest(f, "runner", body.x, body.z)
		if t then
			return t.x, t.z
		end
		return nil
	end,
}

-- 13. Луна-парк. Кролик под одной из трёх шляп. Следи за ней и въезжай в нужную. Ошибся: хлопушка.
BossWays.lunapark = {
	need = 2,
	pace = 1.15,
	step = function(f, body, dt)
		local w = f.w
		if not w.hats then
			w.hats, w.t, w.swaps = {}, 0, {}
			w.places = {}
			for i = 1, 3 do
				local c = Rules.spot(f, body.x, body.z, 10, 17, 14, 34)
				w.places[i] = c
				w.hats[i] = put(f, "hat", c.x, c.z, 4.8, { place = i })
			end
			w.right = math.clamp(math.floor(f.random() * 3) + 1, 1, 3)
			for i = 1, f.phase + 2 do
				local a = math.clamp(math.floor(f.random() * 3) + 1, 1, 3)
				w.swaps[i] = { a, a % 3 + 1 }
			end
			w.done = 0
			w.hats[w.right].data.rabbit = true
			note(f, "rabbit", w.hats[w.right].x, w.hats[w.right].z)
		end
		w.t += dt
		local SHOW, SWAP = 1.7, 0.95 - f.phase * 0.09
		local stage = math.floor((w.t - SHOW) / SWAP) + 1
		for _, h in w.hats do
			h.u = if w.t < SHOW then math.clamp(math.min(w.t * 4, (SHOW - w.t) * 4), 0, 1) else 0
			h.y = 0
		end
		if w.t < SHOW then
			return
		end
		while w.done < math.min(stage - 1, #w.swaps) do -- обмен закончен
			w.done += 1
			local s = w.swaps[w.done]
			for _, h in w.hats do
				if h.data.place == s[1] then
					h.data.next = s[2]
				elseif h.data.place == s[2] then
					h.data.next = s[1]
				end
			end
			for _, h in w.hats do
				h.data.place = h.data.next or h.data.place
				h.data.next = nil
				h.x, h.z = w.places[h.data.place].x, w.places[h.data.place].z
			end
			note(f, "swap")
		end
		local s = w.swaps[stage]
		if s then
			local u = ((w.t - SHOW) / SWAP) % 1
			u = u * u * (3 - 2 * u)
			for _, h in w.hats do
				local other = if h.data.place == s[1] then s[2] elseif h.data.place == s[2] then s[1] else nil
				if other then
					local from, to = w.places[h.data.place], w.places[other]
					local side = sin(u * pi) * 5 * (if h.data.place == s[1] then 1 else -1)
					local d = math.max(far(from.x, from.z, to.x, to.z), 0.1)
					h.x = from.x + (to.x - from.x) * u + (to.z - from.z) / d * side
					h.z = from.z + (to.z - from.z) * u - (to.x - from.x) / d * side
					h.y = sin(u * pi) * 4
				end
			end
			return
		end
		for _, h in w.hats do
			h.on = true -- можно выбирать
		end
		if not w.ready2 then
			w.ready2 = true
			note(f, "choose")
		end
		for _, h in w.hats do
			if far(h.x, h.z, body.x, body.z) < h.r then
				if h.data.rabbit then
					hit(f, h.x, h.z)
					note(f, "found", h.x, h.z)
				else
					note(f, "wrong", h.x, h.z)
					rain(f, body, 3)
				end
				for _, o in w.hats do
					drop(f, o)
				end
				w.hats, w.ready2 = nil, nil
				return
			end
		end
	end,
	goal = function(f)
		local w = f.w
		if w.hats and w.ready2 then
			local h = w.hats[w.right]
			return h.x, h.z
		end
		return nil
	end,
}

-- Что показывать стрелкой: где секрет, там стрелки нет.
BossWays.secret = { abyss = true, lunapark = true }

return BossWays
