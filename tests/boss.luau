-- Боссы. Запуск: luau -O2 --codegen tests/boss.luau. Простой водитель побеждает босса каждой карты его собственной механикой.
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Driving = require("../src/shared/Driving")
local Riders = require("../src/shared/Riders")
local Rules = require("../src/shared/BossRules")
local List = require("../src/shared/BossList")
local Ways = require("../src/shared/BossWays")

local STEP = 1 / 60
local seed = 7
local function random(): number
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end

-- Опасно ли место через t секунд.
local function danger(f, x, z, t)
	local was, bad = f.clock, 0
	f.clock = was + t
	for _, a in f.attacks do
		if a.kind == "hunt" then
			if Rules.far(a.x, a.z, x, z) < 9 then bad += 1 end
		elseif Rules.touches(f, a, x, z, 2.6) then
			bad += 1
		end
	end
	f.clock = was
	return bad
end

-- Сколько ехать по дороге от каждой клетки до цели.
local function paths(f, gx, gz)
	local index = f.index
	if not index then
		index = {}
		for _, c in f.arena.cells do index[c.x * 4096 + c.z] = true end
		f.index = index
	end
	local field, queue, head = {}, {}, 1
	local best, value = f.arena.cells[1], math.huge
	for _, c in f.arena.cells do
		local d = Rules.far(c.x, c.z, gx, gz)
		if d < value then best, value = c, d end
	end
	queue[1], field[best.x * 4096 + best.z] = best, value
	while head <= #queue do
		local c = queue[head]
		head += 1
		for _, s in { { 3, 0 }, { -3, 0 }, { 0, 3 }, { 0, -3 }, { 3, 3 }, { 3, -3 }, { -3, 3 }, { -3, -3 } } do
			local k = (c.x + s[1]) * 4096 + c.z + s[2]
			if index[k] and not field[k] then
				field[k] = field[c.x * 4096 + c.z] + 3
				table.insert(queue, { x = c.x + s[1], z = c.z + s[2] })
			end
		end
	end
	return field
end
local function road(field, x, z)
	local i, j, best = math.round(x / 3), math.round(z / 3), 200
	for a = -1, 1 do
		for b = -1, 1 do
			local d = field[(i + a) * 3 * 4096 + (j + b) * 3]
			if d then best = math.min(best, d + Rules.far(x, z, (i + a) * 3, (j + b) * 3)) end
		end
	end
	return best
end

-- Водитель смотрит на секунду вперёд и едет к цели механики. Рывок делает, только если механика просит.
local function bot(f, body)
	local gx, gz, dash, stay = f.way.goal(f, body)
	local field = nil
	if gx then
		local near = Rules.far(gx, gz, body.x, body.z) < 14 and Rules.clear(body.x, body.z, gx, gz)
		if not near then field = paths(f, gx, gz) end
	end
	local best, bestScore = 0, -math.huge
	for option = 0, 5 do
		local turn, slow = option % 3 - 1, option > 2
		local b = table.clone(body)
		local score, close = 0, 200
		for i = 1, 14 do
			b.crashes = 0
			local px, pz = b.x, b.z
			Driving.step(b, if i < 6 then turn else 0, slow and i < 6, 0.08)
			Rules.hold(f.arena, b, px, pz)
			score -= danger(f, b.x, b.z, i * 0.08) * 25
			if gx and i > 3 then
				close = math.min(close, (if field then road(field, b.x, b.z) else Rules.far(b.x, b.z, gx, gz)) + i * 0.3)
			end
		end
		score -= close + (if math.abs(b.speed) < 6 and not stay then 5 else 0)
		if stay then score -= math.abs(b.speed) * 0.5 end
		if score > bestScore then best, bestScore = option, score end
	end
	-- Деваться некуда: рывок, как советует подсказка.
	if bestScore < -20 and not gx or bestScore < -45 or danger(f, body.x, body.z, 0.12) > 0 then dash = true end
	if dash then
		body.dashTap = nil
		Driving.pressDash(body, f.clock)
		Driving.pressDash(body, f.clock)
	end
	-- Упёрся в стену: выруливает в одну сторону, пока не поедет.
	f.stuck = if math.abs(body.speed) < 7 and not stay then (f.stuck or 0) + 1 else math.max((f.stuck or 0) - 1, 0)
	if f.stuck > 6 then
		if f.stuck > 16 then f.stuck = 0 f.other = not f.other end
		return if f.other then 1 else -1, false
	end
	return best % 3 - 1, best > 2
end

local report, names = {}, {}
local only = { ... } -- show: только показать, дальше имена карт
local show = table.remove(only, 1) == "show"
for _, id in Level.ids do
	if #only > 0 and not table.find(only, id) then continue end
	Level.select(id)
	Level.tick(0)
	local boss = assert(List[id], "у карты нет босса: " .. id)
	assert(not names[boss.name], "имя повторяется")
	names[boss.name] = true
	for _, field in { "name", "title", "cry", "how", "thanks", "entry", "shot" } do
		assert(type(boss[field]) == "string" and #boss[field] > 1, id .. ": нет " .. field)
	end
	assert(#boss.plan == Rules.PHASES)
	local arena = Rules.arena()
	assert(#arena.cells >= 60, `{id}: на арене тесно, клеток {#arena.cells}`)
	for _, c in arena.cells do
		assert(not Level.blocked(c.x, c.z, Config.Radius), "клетка в стене")
	end
	assert(not Level.blocked(arena.start.x, arena.start.z, Config.Radius) and Rules.far(arena.start.x, arena.start.z, arena.x, arena.z) > 12, id .. ": старт")
	local seats = Rules.seats(arena, #Level.routes)
	assert(#seats == #Level.routes)
	local wins, time, tries = 0, 0, 12
	local blame, last = {}, 0
	for _ = 1, tries do
		local f = Rules.new(arena, boss.plan, Ways[id], nil, random)
		local body = { x = arena.start.x, z = arena.start.z, yaw = arena.yaw, speed = 0, ride = Riders.get(nil) }
		local turn, slow = 0, false
		for i = 1, 60 * 200 do
			if i % 6 == 1 and f.state == "fight" then turn, slow = bot(f, body) end
			local px, pz = body.x, body.z
			Driving.step(body, turn, slow, STEP)
			body.crashes = 0
			Rules.hold(arena, body, px, pz)
			Rules.step(f, body, STEP)
			for _, e in f.events do if e.kind == "hurt" then blame[e.attack.kind] = (blame[e.attack.kind] or 0) + 1 end end
			table.clear(f.events)
			assert(body.x == body.x and Rules.far(body.x, body.z, arena.x, arena.z) < arena.r + 3, "машина сбежала с арены")
			if f.state == "won" or f.state == "lost" then break end
		end
		last = f.phase
		if f.state == "won" then wins += 1; time += f.clock end
	end
	table.insert(report, `{id} {wins}/{tries} за {if wins > 0 then math.floor(time / wins) else 0} с, фаза {last}, клеток {#arena.cells} | {(function() local t = "" for k, v in blame do t ..= k .. " " .. v .. " " end return t end)()}`)
	if show then print(report[#report]) continue end
	assert(wins >= 5, `{id}: босс слишком трудный, побед {wins} из {tries}`)
end

-- Рывок спасает, неуязвимость после удара есть, сердец не меньше нуля.
Level.select("dock")
local arena = Rules.arena()
local f = Rules.new(arena, { { "slam" }, { "slam" }, { "slam" } }, { need = 3, step = function() end, goal = function() end }, 3, random)
local body = { x = arena.start.x, z = arena.start.z, yaw = 0, speed = 0, dashRemaining = 9 }
for _ = 1, 600 do Rules.step(f, body, STEP) end
assert(f.hearts == 3, "рывок должен спасать")
body.dashRemaining = 0
local last = -9
for _ = 1, 3000 do
	Rules.step(f, body, STEP)
	for _, e in f.events do if e.kind == "hurt" then assert(f.clock - last >= Rules.SAFE - 0.02, "два удара подряд"); last = f.clock end end
	table.clear(f.events)
end
assert(f.state == "lost" and f.hearts == 0 and #f.attacks == 0)
print("OK: боссы\n" .. table.concat(report, "\n"))
