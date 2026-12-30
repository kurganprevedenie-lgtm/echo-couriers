-- Запуск из папки проекта: luau tests/logic.luau
-- Только одна карта: luau tests/logic.luau -a moscow. Так карты можно проверять одновременно.
-- С правилом «Смены дня»: luau tests/logic.luau -a moscow ice
local only, twist = ...
local Recording = require("../src/shared/Recording")
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Riders = require("../src/shared/Riders")
local Twist = require("../src/shared/Twist")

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

local function routesOk()
	-- У каждого персонажа своё имя файла и фраза для сцены.
	local ids = {}
	for _, r in Level.routes do
		assert(r.id and (not ids[r.id] or Level.id == "dock"), r.name .. ": id повторяется или его нет") -- на «Доке 7» персонажи возвращаются
		assert(r.after and r.after ~= "", r.name .. ": нет фразы для сцены")
		assert(Riders.has(r.id), r.name .. ": нет в Riders.luau, как он ездит")
		ids[r.id] = true
	end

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
end

-- Езда: разгон до предела, тормоз до нуля, отскок в лоб, скольжение вдоль стены.
local dt = 1 / 60
local body = { x = 0, z = 90, yaw = 0, speed = 0 }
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

-- Отпустили газ: робот плавно останавливается и стоит.
body = { x = 0, z = 90, yaw = 0, speed = Config.Speed }
Driving.step(body, 0, false, dt, true)
assert(body.speed > 0 and body.speed < Config.Speed, "без газа робот должен замедляться плавно")
for _ = 1, 120 do
	Driving.step(body, 0, false, dt, true)
end
near(body.speed, 0)

body = { x = 0, z = -86, yaw = 0, speed = Config.Speed }
local bounced = false
for _ = 1, 60 do
	Driving.step(body, 0, false, dt)
	bounced = bounced or body.speed < 0
	assert(not Level.blocked(body.x, body.z, Config.Radius), "робот внутри стены")
end
assert(bounced, "нет отскока")

-- С каждым ударом робот медленнее и сам уже не разгоняется.
body = { x = 0, z = -86, yaw = 0, speed = Config.Speed }
local crashed = false
for _ = 1, 60 do
	crashed = Driving.step(body, 0, false, dt) or crashed
end
assert(crashed, "удар в стену должен засчитаться")
assert(#Config.CrashSpeed == Config.MaxCrashes - 1, "нужна скорость для каждого удара до взрыва")
local slower = 1
for count, share in Config.CrashSpeed do
	assert(share < slower, "с каждым ударом робот должен ехать медленнее")
	slower = share
	body = { x = 0, z = 90, yaw = math.pi / 2, speed = 0, crashes = count }
	for _ = 1, 600 do
		body.x = 0
		Driving.step(body, 0, false, dt)
	end
	near(body.speed, Config.Speed * share)
end

local function cellsOk()
	-- Кружок с секундами: не в стене, не на старте и не на финише, а у стены и с небольшим крюком.
	for _, r in Level.routes do
		local function dist(ax, az, bx, bz)
			return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
		end
		assert(not Level.blocked(r.cx, r.cz, Config.Radius + 1), r.name .. ": кружок в стене")
		local first, second = dist(r.sx, r.sz, r.cx, r.cz), dist(r.cx, r.cz, r.gx, r.gz)
		assert(first > 15 and second > 15, r.name .. ": кружок слишком близко к старту или финишу")
		assert(first + second < dist(r.sx, r.sz, r.gx, r.gz) * (if Level.bonus > Config.CellBonus then 1.6 else 1.4), -- больше секунд, больше крюк
			 r.name .. ": слишком большой крюк за кружком")
		assert(Level.blocked(r.cx, r.cz, 6), r.name .. ": кружок должен быть у стены")
	end
end

body = { x = 97.5, z = 75, yaw = -0.3, speed = Config.Speed }
for _ = 1, 60 do
	Driving.step(body, 0, false, dt)
	assert(body.speed > 0, "вскользь отскока быть не должно")
end
assert(body.z < 65, "робот должен скользить вдоль стены")

-- Робот не прилипает: без руля сам уходит от стены под любым углом удара и из угла карты.
for degrees = -60, 60, 5 do
	body = { x = 0, z = 22, yaw = math.rad(degrees) * 0.3, speed = Config.Speed }
	for _ = 1, 180 do
		Driving.step(body, 0, false, dt)
	end
	assert(body.z < 8 or math.abs(body.x) > 10, `прилип к блоку, угол {degrees * 0.3}`)
end
for degrees = 0, 355, 5 do
	body = { x = -97, z = -97, yaw = math.rad(degrees), speed = 0 }
	for _ = 1, 180 do
		Driving.step(body, 0, false, dt)
	end
	assert(math.sqrt((body.x + 97) ^ 2 + (body.z + 97) ^ 2) > 15, `застрял в углу карты, угол {degrees}`)
end

-- Случайная езда не заводит робота в стену даже при низком FPS.
local function randomDriveOk()
	math.randomseed(7)
	local r = Level.routes[1]
	body = { x = r.sx, z = r.sz, yaw = r.yaw, speed = 0 }
	for _ = 1, 20000 do
		Driving.step(body, math.random(-1, 1), math.random() < 0.1, 0.1)
		assert(not Level.blocked(body.x, body.z, Config.Radius), "робот внутри стены")
	end
end

-- Эхо твёрдое: с любой стороны и под любым углом удар срабатывает, сквозь проехать нельзя.
for from = 0, 345, 15 do
	for eyaw = 0, 345, 15 do
		local a, e = math.rad(from), math.rad(eyaw)
		local cx, cz = 0, 75 -- свободное место у нижней стены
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
assert(not Driving.hitEcho({ x = 0, z = 75, yaw = 0, speed = 10 }, 4.3, 75, 0), "удар без касания")

-- Встречное эхо не тащит робота перед собой через всю карту.
for _, offset in { -1.5, 0, 1.5 } do
	body = { x = offset, z = 77, yaw = 0, speed = 0 }
	local ez = 55
	for _ = 1, 60 do
		ez += Config.Speed * Config.MaxStep
		Driving.step(body, 0, false, Config.MaxStep)
		Driving.hitEcho(body, 0, math.min(ez, 83), math.pi)
	end
	assert(math.abs(body.x) > 3, `эхо не отбросило робота вбок, смещение {offset}`)
end

local function shiftOk()
	-- Робот-водитель проезжает всю смену по настоящей физике и не объезжает едущие эхо.
	-- Доехавшие роботы стоят у своих финишей, их надо объезжать.
	local parkedSpots = {}
	local function obstructed(x, z)
		for _, spot in parkedSpots do
			if (x - spot.x) ^ 2 + (z - spot.z) ^ 2 < 36 then
				return true
			end
		end
		return Level.blocked(x, z, Config.Radius + 1)
	end

	local function clear(ax, az, bx, bz)
		local steps = math.max(1, math.ceil(math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)))
		for i = 0, steps do
			if obstructed(ax + (bx - ax) * i / steps, az + (bz - az) * i / steps) then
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
				if not seen[key] and not obstructed(nx, nz) then
					seen[key] = true
					table.insert(queue, { x = nx, z = nz, from = node })
				end
			end
		end
		error(r.name .. ": нет пути")
	end

	-- Водитель едет через кружок к цели.
	local function planPath(r)
		local path = findPath({ name = r.name, sx = r.sx, sz = r.sz, gx = r.cx, gz = r.cz })
		local stops = { #path }
		for _, node in findPath({ name = r.name, sx = r.cx, sz = r.cz, gx = r.gx, gz = r.gz }) do
			table.insert(path, node)
		end
		table.insert(stops, #path)
		return path, stops
	end

	local echoes, battery = {}, Level.battery
	for index, r in Level.routes do
		Level.tick(0)
		local path, stops = planPath(r)
		local cellTaken = false
		local car = { x = r.sx, z = r.sz, yaw = r.yaw, speed = 0, ride = Riders.get(Level.rider(index)) }
		local rec, clock, hits, seenIndex = {}, 0, 0, 1
		local crashes = 0
		repeat
			-- Если путь временно не виден, едем к прежней точке, а не назад к старту.
			-- Дальше ближайшей остановки не заглядываем, чтобы не проехать мимо батарейки.
			local stop = path[stops[1]]
			if #stops > 1 and (stop.x - car.x) ^ 2 + (stop.z - car.z) ^ 2 < Config.CellRadius ^ 2 then
				table.remove(stops, 1)
			end
			for i = stops[1], seenIndex, -1 do
				if clear(car.x, car.z, path[i].x, path[i].z) then
					seenIndex = i
					break
				end
			end
			local target = path[seenIndex]
			if math.sqrt((target.x - car.x) ^ 2 + (target.z - car.z) ^ 2) < 3 then
				seenIndex = math.min(seenIndex + 1, #path)
			end
			local want = math.atan2(car.x - target.x, car.z - target.z)
			local diff = (want - car.yaw + math.pi) % (2 * math.pi) - math.pi
			Level.tick(clock)
			-- Ледокол в проходе или вот-вот придёт: водитель ждёт на берегу.
			local wait = false
			for _, later in if Level.maps[Level.id].moving then { 0, 0.5, 1, 1.5 } else {} do
				for _, w in Level.maps[Level.id].moving(clock + later) do
					local ahead = 9 + later * 6
					local px, pz = car.x - math.sin(car.yaw) * ahead, car.z - math.cos(car.yaw) * ahead
					wait = wait or (math.abs(px - w.x) < w.w / 2 + 3 and math.abs(pz - w.z) < w.d / 2 + 3 and not Level.maps[Level.id].crossing(car.x, car.z))
				end
			end
			if Driving.step(car, diff / (Config.TurnSpeed * dt), wait or (math.abs(diff) > 1 and car.speed > 8), dt) then
				crashes += 1
				car.crashes = hits + crashes
			end
			if not cellTaken and math.sqrt((r.cx - car.x) ^ 2 + (r.cz - car.z) ^ 2) < Config.CellRadius then
				cellTaken = true
				battery += Level.bonus
			end
			clock += dt
			Recording.add(rec, clock, car.x, car.z, car.yaw)
			for _, echo in echoes do
				local ex, ez, eyaw = Twist.sample(Level.twist, echo.rec, clock)
				local parked = not Recording.active(echo.rec, clock)
				if parked then
					eyaw += (clock - echo.rec[#echo.rec].t) * Config.CheerSpin
				end
				if Driving.hitEcho(car, ex, ez, eyaw) and not parked and clock >= echo.hitUntil then
					hits += 1
					car.crashes = hits + crashes
					battery -= Config.HitCost
					echo.hitUntil = clock + Config.HitCooldown
				end
			end
			assert(clock < 30, r.name .. ": робот-водитель не доехал за 30 секунд")
		until math.sqrt((r.gx - car.x) ^ 2 + (r.gz - car.z) ^ 2) < Config.GoalRadius
		assert(hits + crashes < Config.MaxCrashes, r.name .. ": водитель взорвался")
		battery -= clock
		assert(battery > 0, r.name .. ": не хватило заряда")
		table.insert(parkedSpots, { x = car.x, z = car.z })
		table.insert(echoes, { rec = rec, hitUntil = 0 })
		for _, echo in echoes do
			echo.hitUntil = 0
		end
		print(string.format("  %d. %s: %.1f с, ударов об эхо: %d, о стены: %d, кружок: %s, заряд %.0f", index, r.name, clock, hits, crashes, if cellTaken then "да" else "нет", battery))
	end
	assert(Level.twist or battery >= 8, `слишком трудно: в конце смены у водителя осталось {battery // 1} с`)
end

-- Круглые стены: робот не проезжает насквозь и не прилипает, под каким бы углом ни ударился.
Level.select("garden")
for degrees = 0, 355, 5 do
	body = { x = -83, z = 14, yaw = math.rad(degrees), speed = Config.Speed }
	local travelled = 0
	for _ = 1, 360 do
		local px, pz = body.x, body.z
		Driving.step(body, 0, false, dt)
		travelled += math.sqrt((body.x - px) ^ 2 + (body.z - pz) ^ 2)
		assert(not Level.blocked(body.x, body.z, Config.Radius - 0.05), "робот внутри круглой стены")
	end
	assert(travelled > 60, `прилип к круглой стене, угол {degrees}`)
end
Level.select("dock")

-- Езду проверили на «Доке 7», а маршруты, кружки и целую смену проверяем на каждой карте.
assert(only == nil or Level.maps[only], "нет такой карты")
for _, id in Level.ids do
	if only and id ~= only then
		continue
	end
	Level.select(id)
	print(id .. ":")
	if twist then
		Level.twist = twist
		shiftOk()
		continue
	end
	routesOk()
	cellsOk()
	randomDriveOk()
	shiftOk()
end
-- «Следующий уровень» обходит все карты по кругу.
Level.select("dock")
for i = 1, #Level.ids do
	local id = Level.next()
	assert(id == Level.ids[i % #Level.ids + 1], "не та следующая карта")
	Level.select(id)
end
assert(Level.id == "dock", "после последней карты снова первая")
print("OK: запись, маршруты, езда и вся смена")
print(require("./race"))
