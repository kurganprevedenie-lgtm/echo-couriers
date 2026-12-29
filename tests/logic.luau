-- Запуск из папки проекта: luau tests/logic.luau
local Recording = require("../src/shared/Recording")
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")

local function near(a, b)
	assert(math.abs(a - b) < 1e-6, `{a} ~= {b}`)
end

local f = {}
Recording.add(f, 0, 0, 0, 3)
Recording.add(f, 1, 10, 20, -3)
Recording.add(f, 2, 20, 20, -3)
local x, z, yaw = Recording.sample(f, 0.5)
near(x, 5)
near(z, 10)
near(yaw, math.pi) -- поворот по короткой дуге
near((Recording.sample(f, -1)), 0)
near((Recording.sample(f, 1)), 10)
near((Recording.sample(f, 99)), 20)

-- Каждый маршрут должен быть проходимым (поиск в ширину по сетке).
for _, r in Level.routes do
	assert(not Level.blocked(r.sx, r.sz, Config.Radius), r.name .. ": старт в стене")
	local seen, queue, head, found = {}, { { r.sx, r.sz } }, 1, false
	while head <= #queue and not found do
		local cx, cz = queue[head][1], queue[head][2]
		head += 1
		found = math.sqrt((cx - r.gx) ^ 2 + (cz - r.gz) ^ 2) < Config.GoalRadius
		for _, d in { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } } do
			local nx, nz = cx + d[1], cz + d[2]
			local key = nx .. "," .. nz
			if not seen[key] and not Level.blocked(nx, nz, Config.Radius) then
				seen[key] = true
				table.insert(queue, { nx, nz })
			end
		end
	end
	assert(found, r.name .. ": до цели не доехать")
end
-- Езда: разгон до предела, тормоз до нуля, отскок в лоб, скольжение вдоль стены.
local dt = 1 / 60
local body = { x = 0, z = 52, yaw = 0, speed = 0 }
Driving.step(body, 0, false, dt)
assert(body.speed > 0 and body.speed < Config.Speed, "разгон должен быть плавным")
for _ = 1, 75 do
	Driving.step(body, 0, false, dt)
end
near(body.speed, Config.Speed)
local before = body.z
for _ = 1, 60 do
	Driving.step(body, 0, true, dt)
end
near(body.speed, 0)
assert(body.z < before and body.z > before - 12, "тормозной путь")

body = { x = 0, z = -50, yaw = 0, speed = Config.Speed }
local bounced = false
for _ = 1, 60 do
	Driving.step(body, 0, false, dt)
	bounced = bounced or body.speed < 0
	assert(not Level.blocked(body.x, body.z, Config.Radius), "робот внутри стены")
end
assert(bounced, "нет отскока")

body = { x = 57.5, z = 40, yaw = -0.3, speed = Config.Speed }
for _ = 1, 60 do
	Driving.step(body, 0, false, dt)
	assert(body.speed > 0, "вскользь отскока быть не должно")
end
assert(body.z < 30, "робот должен скользить вдоль стены")

-- Робот не прилипает: без руля сам уходит от стены под любым углом удара и из угла карты.
for degrees = -60, 60, 5 do
	body = { x = 0, z = 20, yaw = math.rad(degrees) * 0.3, speed = Config.Speed }
	for _ = 1, 180 do
		Driving.step(body, 0, false, dt)
	end
	assert(body.z < 5 or math.abs(body.x) > 7, `прилип к блоку, угол {degrees * 0.3}`)
end
for degrees = 0, 355, 5 do
	body = { x = -57, z = -57, yaw = math.rad(degrees), speed = 0 }
	for _ = 1, 180 do
		Driving.step(body, 0, false, dt)
	end
	assert(math.sqrt((body.x + 57) ^ 2 + (body.z + 57) ^ 2) > 15, `застрял в углу карты, угол {degrees}`)
end

-- Случайная езда не заводит робота в стену даже при низком FPS.
math.randomseed(7)
body = { x = 0, z = 52, yaw = 0, speed = 0 }
for _ = 1, 20000 do
	Driving.step(body, math.random(-1, 1), math.random() < 0.1, 0.1)
	assert(not Level.blocked(body.x, body.z, Config.Radius), "робот внутри стены")
end
-- Эхо твёрдое: с любой стороны и под любым углом удар срабатывает, сквозь проехать нельзя.
for from = 0, 345, 15 do
	for eyaw = 0, 345, 15 do
		local a, e = math.rad(from), math.rad(eyaw)
		local cx, cz = 0, 50 -- свободное место у нижней стены
		body = { x = cx + math.sin(a) * 6.5, z = cz + math.cos(a) * 6.5, yaw = a, speed = Config.Speed }
		if not Level.blocked(body.x, body.z, Config.Radius) then
			local hit = false
			for _ = 1, 20 do
				Driving.step(body, 0, false, Config.MaxStep)
				if Driving.hitEcho(body, cx, cz, e) then
					hit = true
					assert(not Driving.hitEcho({ x = body.x, z = body.z, yaw = body.yaw, speed = 0 }, cx, cz, e), "робот остался внутри эха")
				end
			end
			assert(hit, `удар не сработал: {from}, {eyaw}`)
			assert((body.x - cx) * math.sin(a) + (body.z - cz) * math.cos(a) > 0, `проехал насквозь: {from}, {eyaw}`)
		end
	end
end
assert(not Driving.hitEcho({ x = 0, z = 50, yaw = 0, speed = 10 }, 4.3, 50, 0), "удар без касания")

-- Встречное эхо не тащит робота перед собой через всю карту.
for _, offset in { -1.5, 0, 1.5 } do
	body = { x = offset, z = 52, yaw = 0, speed = 0 }
	local ez = 30
	for _ = 1, 60 do
		ez += Config.Speed * Config.MaxStep
		Driving.step(body, 0, false, Config.MaxStep)
		Driving.hitEcho(body, 0, math.min(ez, 58), math.pi)
	end
	assert(math.abs(body.x) > 3, `эхо не отбросило робота вбок, смещение {offset}`)
end

-- Робот-водитель проезжает всю смену по настоящей физике и не объезжает эхо.
local function clear(ax, az, bx, bz)
	local steps = math.max(1, math.ceil(math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)))
	for i = 0, steps do
		if Level.blocked(ax + (bx - ax) * i / steps, az + (bz - az) * i / steps, Config.Radius + 1) then
			return false
		end
	end
	return true
end

-- Путь ищем от цели к старту, тогда список сразу идёт от старта к цели.
local function findPath(r)
	local queue, head, seen = { { x = r.gx, z = r.gz } }, 1, {}
	while head <= #queue do
		local node = queue[head]
		head += 1
		if math.abs(node.x - r.sx) <= 2 and math.abs(node.z - r.sz) <= 2 then
			local path = {}
			while node do
				table.insert(path, node)
				node = node.from
			end
			return path
		end
		for _, d in { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { 2, -2 }, { -2, 2 }, { -2, -2 } } do
			local nx, nz = node.x + d[1], node.z + d[2]
			local key = nx .. "," .. nz
			if not seen[key] and not Level.blocked(nx, nz, Config.Radius + 1) then
				seen[key] = true
				table.insert(queue, { x = nx, z = nz, from = node })
			end
		end
	end
	error(r.name .. ": нет пути")
end

local echoes, battery = {}, Config.Battery
for index, r in Level.routes do
	local path = findPath(r)
	local car = { x = r.sx, z = r.sz, yaw = r.yaw, speed = 0 }
	local rec, clock, hitUntil, hits = {}, 0, 0, 0
	repeat
		local target = path[1]
		for i = #path, 1, -1 do
			if clear(car.x, car.z, path[i].x, path[i].z) then
				target = path[i]
				break
			end
		end
		local want = math.atan2(car.x - target.x, car.z - target.z)
		local diff = (want - car.yaw + math.pi) % (2 * math.pi) - math.pi
		Driving.step(car, diff / (Config.TurnSpeed * dt), math.abs(diff) > 1 and car.speed > 8, dt)
		clock += dt
		Recording.add(rec, clock, car.x, car.z, car.yaw)
		for _, echo in echoes do
			if Recording.active(echo.rec, clock) then
				local ex, ez, eyaw = Recording.sample(echo.rec, clock)
				if Driving.hitEcho(car, ex, ez, eyaw) and clock >= echo.hitUntil then
					hits += 1
					battery -= Config.HitCost
					echo.hitUntil = clock + Config.HitCooldown
				end
			end
		end
		assert(clock < 20, r.name .. ": робот-водитель не доехал за 20 секунд")
	until math.sqrt((r.gx - car.x) ^ 2 + (r.gz - car.z) ^ 2) < Config.GoalRadius
	battery -= clock
	assert(battery > 0, r.name .. ": не хватило заряда")
	battery += Config.DeliveryBonus
	table.insert(echoes, { rec = rec, hitUntil = 0 })
	for _, echo in echoes do
		echo.hitUntil = 0
	end
	print(string.format("  %d. %s: %.1f с, ударов об эхо: %d, заряд %.0f", index, r.name, clock, hits, battery))
end
print("OK: запись, маршруты, езда и вся смена")
