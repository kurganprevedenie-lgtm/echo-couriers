-- Как живёт утка (klarik9107): плывёт с разгоном и плавным поворотом, останавливается, чистит перья, кормится головой вниз, машет крыльями, дремлет.
-- Утята плывут за мамой цепочкой. Без Roblox API, тест tests/ducks.luau. Рисует src/client/WaterView.client.luau.
local Ducks = {}
local sin, cos, pi, abs, min, max = math.sin, math.cos, math.pi, math.abs, math.min, math.max

export type Pond = { x: number, z: number, w: number, d: number, round: boolean?, core: number? }
export type Duck = { x: number, z: number, yaw: number, speed: number, turn: number, state: string, left: number, age: number, tx: number, tz: number, seed: number, dice: number, paddle: number, next: number, blink: number, mother: Duck?, lag: number, kids: { Duck } }
export type Pose = { pitch: number, roll: number, bob: number, headYaw: number, headPitch: number, headRoll: number, wing: number, tail: number, legA: number, legB: number, blink: boolean, ripple: number }

local function rnd(d: Duck): number
	d.dice = d.dice * 48271 % 2147483647
	return d.dice / 2147483647
end
-- Точка в воде, не у самого берега.
local function aim(d: Duck, p: Pond)
	if p.round then
		local low, high = p.core or 0, max(p.w / 2 - 2.6, 0.4)
		local a, r = rnd(d) * 2 * pi, min(low, high) + math.sqrt(rnd(d)) * max(high - low, 0)
		d.tx, d.tz = p.x + cos(a) * r, p.z + sin(a) * r
	else
		d.tx = p.x + (rnd(d) * 2 - 1) * min(max(p.w / 2 - 2.6, 0.3), 11)
		d.tz = p.z + (rnd(d) * 2 - 1) * min(max(p.d / 2 - 2.2, 0.3), 11)
	end
end
local hold: (Duck, Pond) -> ()
function Ducks.new(seed: number, p: Pond, mother: Duck?, lag: number?): Duck
	local d: Duck = { x = p.x, z = p.z, yaw = seed * 1.7 % 6.28, speed = 0, turn = 0, state = "swim", left = 4, age = 0, tx = p.x, tz = p.z, seed = seed, dice = seed * 7919 + 17, paddle = seed, next = 2, blink = 2, mother = mother, lag = lag or 0, kids = {} }
	aim(d, p)
	d.x, d.z = d.tx, d.tz
	if mother then
		table.insert(mother.kids, d)
		d.x, d.z = mother.x - cos(mother.yaw) * d.lag, mother.z + sin(mother.yaw) * d.lag
	end
	aim(d, p)
	hold(d, p)
	return d
end
Ducks.time = { swim = 9, rest = 4, preen = 5, dabble = 3.6, flap = 1.7 }
local AFTER = { "rest", "preen", "dabble", "flap", "rest", "dabble" }

-- Держит утку в воде.
hold = function(d: Duck, p: Pond)
	if p.round then
		local dx, dz = d.x - p.x, d.z - p.z
		local l, r = math.sqrt(dx * dx + dz * dz), max(p.w / 2 - 1.7, 0.5)
		if l > r then
			d.x, d.z = p.x + dx / l * r, p.z + dz / l * r
		end
	else
		local a, b = max(p.w / 2 - 1.7, 0.3), max(p.d / 2 - 1.4, 0.3)
		d.x, d.z = math.clamp(d.x, p.x - a, p.x + a), math.clamp(d.z, p.z - b, p.z + b)
	end
end
-- Расходится с соседями и с тем, что стоит посреди пруда (core: радиус): мягко отплывает, а не прыгает.
local function part(d: Duck, p: Pond, dt: number)
	local px, pz = 0, 0
	local function from(x: number, z: number, gap: number, most: number)
		local dx, dz = d.x - x, d.z - z
		local l = math.sqrt(dx * dx + dz * dz)
		if l < gap then
			if l < 0.01 then
				dx, dz, l = cos(d.seed), sin(d.seed), 1
			end
			local k = min((gap - l) * 3.4, most)
			px += dx / l * k
			pz += dz / l * k
		end
	end
	if p.core then
		from(p.x, p.z, p.core, 4.2)
	end
	if d.mother then
		from(d.mother.x, d.mother.z, 1.5, 1.2)
		for _, kid in d.mother.kids do
			if kid ~= d then from(kid.x, kid.z, 0.85, 1.2) end
		end
	end
	local l = math.sqrt(px * px + pz * pz)
	if l > 0 then
		local k = min(l, 4.2) / l * dt
		d.x += px * k
		d.z += pz * k
	end
end
-- fear: 0 спокойно, 1 рядом машина: уплывает быстрее.
function Ducks.step(d: Duck, p: Pond, dt: number, fear: number)
	d.age += dt
	d.left -= dt
	d.blink -= dt
	if d.blink < -0.14 then
		d.blink = 1.6 + rnd(d) * 4
	end
	local want, quick = 0, 0
	local m = d.mother
	if m then
		d.tx, d.tz = m.x - cos(m.yaw) * d.lag + sin(d.age * 0.9 + d.seed) * 0.25, m.z + sin(m.yaw) * d.lag + cos(d.age * 0.8 + d.seed) * 0.25
	elseif d.state ~= "swim" and fear > 0.4 and d.left > 1 then
		d.left = 1 -- испугалась: бросает дело, но без рывка
	elseif d.left <= 0 then
		if d.state == "swim" then
			d.state = AFTER[math.floor(rnd(d) * #AFTER) + 1]
		else
			d.state = "swim"
			aim(d, p)
		end
		d.left = Ducks.time[d.state] * (0.7 + rnd(d) * 0.6)
		d.age = 0
	end
	local dx, dz = d.tx - d.x, d.tz - d.z
	local far = math.sqrt(dx * dx + dz * dz)
	if m then
		quick = math.clamp((far - 0.15) * 1.6, 0, 3.4)
	elseif d.state == "swim" then
		if far < 1 then
			aim(d, p)
		end
		quick = (1.25 + d.seed % 3 * 0.2) * (1 + fear * 1.3)
	end
	if quick > 0.05 then
		want = (math.atan2(-dz, dx) - d.yaw + pi) % (2 * pi) - pi
	end
	-- Поворачивает сама себя, не рывком: угловая скорость тоже с инерцией.
	d.turn += (math.clamp(want * 1.5, -1.5, 1.5) * min(quick, 1) - d.turn) * min(dt * 2.6, 1)
	d.yaw += d.turn * dt
	quick *= max(cos(want), 0.25)
	d.speed += (quick - d.speed) * min(dt * (if quick > d.speed then 1.3 else 0.75), 1) -- по воде скользит дольше, чем разгоняется
	d.x += cos(d.yaw) * d.speed * dt
	d.z -= sin(d.yaw) * d.speed * dt
	d.paddle += dt * (1.6 + d.speed * 3.4)
	part(d, p, dt)
	hold(d, p)
end

local function ease(t: number, long: number, edge: number): number -- вошёл, побыл, вышел
	local k = math.clamp(min(t, long - t) / edge, 0, 1)
	return k * k * (3 - 2 * k)
end
function Ducks.pose(d: Duck): Pose
	local t, n = d.age, d.seed
	local total = d.age + max(d.left, 0)
	local look = sin(d.paddle * 0.13 + n * 2) * 0.35 + sin(d.paddle * 0.31 + n) * 0.2
	local o: Pose = { pitch = sin(d.paddle * 0.5) * 0.025 + d.speed * 0.03, roll = sin(d.paddle) * 0.035 + d.turn * -0.07, bob = sin(d.paddle * 0.5 + n) * 0.035, headYaw = look * (1 - min(d.speed * 0.3, 0.7)) + d.turn * 0.35,
		headPitch = sin(d.paddle * 2) * min(d.speed, 1.5) * 0.045, headRoll = 0, wing = 0, tail = sin(d.paddle * 0.9) * 0.1, legA = sin(d.paddle * 2) * 0.75, legB = -sin(d.paddle * 2) * 0.75, blink = d.blink < 0, ripple = d.speed }
	if d.mother then
		return o
	end
	if d.state == "preen" then -- голова назад к крылу, мелко перебирает перья
		local k = ease(t, total, 0.8)
		local side = if n % 2 == 0 then 1 else -1
		o.headYaw = o.headYaw * (1 - k) + side * k * (2.1 + sin(t * 2) * 0.2)
		o.headPitch -= k * (0.35 + abs(sin(t * 11)) * 0.12)
		o.wing = k * 0.12
	elseif d.state == "dabble" then -- кормится: хвост вверх, лапы гребут
		local k = ease(t, total, 0.7)
		o.pitch -= k * 1.28
		o.bob -= k * 0.16
		o.headPitch -= k * 0.5
		o.headYaw *= 1 - k
		o.tail = k * sin(t * 13) * 0.35 + o.tail * (1 - k)
		o.legA, o.legB = o.legA + k * sin(t * 12) * 0.5, o.legB - k * sin(t * 12) * 0.5
		o.ripple = max(o.ripple, k * 1.6)
	elseif d.state == "flap" then -- привстала и бьёт крыльями
		local k = ease(t, total, 0.35)
		o.pitch += k * 0.5
		o.bob += k * 0.16
		o.headPitch -= k * 0.3
		o.wing = k * (0.85 + sin(t * 24) * 0.75)
		o.ripple = max(o.ripple, k * 2.4)
	elseif d.state == "rest" then -- дремлет, изредка встряхивает хвостом
		local k = ease(t, total, 1)
		o.headPitch -= k * 0.16
		o.blink = o.blink or k > 0.9 and sin(t * 0.9 + n) > 0.1
		o.tail += k * max(sin(t * 1.3 + n) - 0.8, 0) * 5 * sin(t * 26) * 0.4
	end
	return o
end

return Ducks
