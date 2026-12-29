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

-- Удар в лоб: робот дымится, едет медленнее, потом приходит в себя.
body = { x = 0, z = -86, yaw = 0, speed = Config.Speed }
local crashed = false
for _ = 1, 60 do
	crashed = Driving.step(body, 0, false, dt) or crashed
end
assert(crashed and body.smoke > 0, "после удара в стену робот должен дымиться")
body = { x = 0, z = 90, yaw = math.pi / 2, speed = 0, smoke = Config.SmokeTime }
for _ = 1, 75 do
	Driving.step(body, 0, false, dt)
end
near(body.speed, Config.Speed * Config.SmokeSpeed)
body.x = 0
for _ = 1, 170 do
	body.x = 0
	Driving.step(body, 0, false, dt)
end
near(body.speed, Config.Speed)

-- Ящики стоят не в стенах и не на старте или финише, ломаются один раз.
for i, crate in Level.crates do
	assert(not Level.blocked(crate.x, crate.z, Config.CrateSize / 2), "ящик в стене")
	assert(Level.touchedCrate(crate.x, crate.z, 1, Config.CrateSize, {}) == i)
	assert(Level.touchedCrate(crate.x, crate.z, 1, Config.CrateSize, { [i] = true }) == nil)
end
for _, r in Level.routes do
	assert(not Level.touchedCrate(r.sx, r.sz, 4, Config.CrateSize, {}), r.name .. ": ящик на старте")
	assert(not Level.touchedCrate(r.gx, r.gz, 4, Config.CrateSize, {}), r.name .. ": ящик на финише")
end

-- Батарейки можно взять: они не в стенах, не на старте и берутся один раз.
for i, cell in Level.cells do
	assert(not Level.blocked(cell.x, cell.z, Config.Radius + 1), "батарейка в стене")
	assert(not Level.touchedCrate(cell.x, cell.z, 2, Config.CrateSize, {}), "батарейка в ящике")
	assert(Level.touchedCell(cell.x, cell.z, 1, {}) == i)
	assert(Level.touchedCell(cell.x, cell.z, 1, { [i] = true }) == nil)
	for _, r in Level.routes do
		assert((r.sx - cell.x) ^ 2 + (r.sz - cell.z) ^ 2 > Config.CellRadius ^ 2, "батарейка на старте")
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
math.randomseed(7)
body = { x = 0, z = 90, yaw = 0, speed = 0 }
for _ = 1, 20000 do
	Driving.step(body, math.random(-1, 1), math.random() < 0.1, 0.1)
	assert(not Level.blocked(body.x, body.z, Config.Radius), "робот внутри стены")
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

-- По дороге водитель заезжает максимум за двумя батарейками, если крюк небольшой.
local function planPath(r, taken)
	local function dist(ax, az, bx, bz)
		return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
	end
	local x, z, path, stops, used = r.sx, r.sz, {}, {}, {}
	for _ = 1, 2 do
		local best, bestDetour = nil, 22
		for i, cell in Level.cells do
			local detour = dist(x, z, cell.x, cell.z) + dist(cell.x, cell.z, r.gx, r.gz) - dist(x, z, r.gx, r.gz)
			if not taken[i] and not used[i] and detour < bestDetour then
				best, bestDetour = i, detour
			end
		end
		if not best then
			break
		end
		used[best] = true
		local cell = Level.cells[best]
		for _, node in findPath({ name = r.name, sx = x, sz = z, gx = cell.x, gz = cell.z }) do
			table.insert(path, node)
		end
		table.insert(stops, #path)
		x, z = cell.x, cell.z
	end
	for _, node in findPath({ name = r.name, sx = x, sz = z, gx = r.gx, gz = r.gz }) do
		table.insert(path, node)
	end
	table.insert(stops, #path)
	return path, stops
end

local echoes, battery, taken = {}, Config.Battery, {}
for index, r in Level.routes do
	local path, stops = planPath(r, taken)
	local cellsTaken = 0
	local car = { x = r.sx, z = r.sz, yaw = r.yaw, speed = 0 }
	local rec, clock, hits, seenIndex = {}, 0, 0, 1
	local broken, crashes = {}, 0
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
		if Driving.step(car, diff / (Config.TurnSpeed * dt), math.abs(diff) > 1 and car.speed > 8, dt) then
			crashes += 1
		end
		local cell = Level.touchedCell(car.x, car.z, Config.CellRadius, taken)
		if cell then
			taken[cell] = true
			cellsTaken += 1
			battery += Config.CellBonus
		end
		local crate = Level.touchedCrate(car.x, car.z, Config.Radius, Config.CrateSize, broken)
		if crate then
			broken[crate] = true
			car.speed *= Config.CrateSlow
		end
		clock += dt
		Recording.add(rec, clock, car.x, car.z, car.yaw)
		for _, echo in echoes do
			local ex, ez, eyaw = Recording.sample(echo.rec, clock)
			local parked = not Recording.active(echo.rec, clock)
			if parked then
				eyaw += (clock - echo.rec[#echo.rec].t) * Config.CheerSpin
			else
				local hit = Level.touchedCrate(ex, ez, Config.Radius, Config.CrateSize, broken)
				if hit then
					broken[hit] = true
				end
			end
			do
				if Driving.hitEcho(car, ex, ez, eyaw) and not parked and clock >= echo.hitUntil then
					hits += 1
					battery -= Config.HitCost
					echo.hitUntil = clock + Config.HitCooldown
				end
			end
		end
		assert(clock < 30, r.name .. ": робот-водитель не доехал за 30 секунд")
	until math.sqrt((r.gx - car.x) ^ 2 + (r.gz - car.z) ^ 2) < Config.GoalRadius
	battery -= clock
	assert(battery > 0, r.name .. ": не хватило заряда")
	table.insert(echoes, { rec = rec, hitUntil = 0 })
	for _, echo in echoes do
		echo.hitUntil = 0
	end
	print(string.format("  %d. %s: %.1f с, ударов об эхо: %d, о стены: %d, батареек: %d, заряд %.0f", index, r.name, clock, hits, crashes, cellsTaken, battery))
end
print("OK: запись, маршруты, езда и вся смена")
