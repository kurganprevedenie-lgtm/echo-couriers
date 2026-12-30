-- Мелочи пола и стен (klarik9107): где лежат рисунки на дороге, что растёт у края и что стоит у стен. Без Roblox API.
-- Тест tests/decor.luau. Модели src/client/DecorModels.luau, показывает src/client/DecorView.client.luau. Всё не твёрдое и не на пути.
local Level = require("./Level") :: any
local Items = require("./Items")
local Doorstep = require("./Doorstep")
local Festive = require("./Festive")
local Waters = require("./Waters")
local Track = (require("./AtticData") :: any).track

export type Spot = { x: number, z: number, yaw: number, n: number, nook: boolean? } -- n: порядковый номер, по нему вид предмета
export type Known = { ways: { any }, roads: { Spot }, edges: { Spot }, walls: { Spot } }
local Decor = { known = {} :: { [string]: Known },  ROADS = 44, EDGES = 60, WALLS = 34, NOOKS = 9 }

local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end
local function clear(list: { any }, x: number, z: number, gap: number): boolean
	for _, p in list do
		if math.abs(p.x - x) < gap and math.abs(p.z - z) < gap and far(p.x, p.z, x, z) < gap then
			return false
		end
	end
	return true
end

-- Дороги всех поездок точками через два studs. rest: передышка между путями, чтобы игра не замирала.
function Decor.ways(rest: (() -> ())?): { { x: number, z: number, yaw: number } }
	local list = {}
	for _, r in Level.routes do
		for _, leg in { { r.sx, r.sz, r.cx, r.cz }, { r.cx, r.cz, r.gx, r.gz } } do
			local path = Items.path(leg[1], leg[2], leg[3], leg[4])
			for i = 1, #path do
				local a, b = path[math.max(i - 2, 1)], path[math.min(i + 2, #path)]
				table.insert(list, { x = path[i][1], z = path[i][2], yaw = math.atan2(-(b[1] - a[1]), -(b[2] - a[2])) })
			end
			if rest then
				rest()
			end
		end
	end
	return list
end

local function points(): { { x: number, z: number } }
	local list = {}
	for _, r in Level.routes do
		table.insert(list, { x = r.sx, z = r.sz })
		table.insert(list, { x = r.cx, z = r.cz })
		table.insert(list, { x = r.gx, z = r.gz })
	end
	return list
end

-- Поезд, ледокол и самолёты ездят по расписанию: там ничего не ставим. Часы карты сразу возвращаем.
local sweptId, swept = "", {} :: { any }
local function moving(x: number, z: number): boolean
	if sweptId ~= Level.id then
		sweptId = Level.id
		swept = {}
		local clock, seen = Level.clock, {}
		for t = 0, 60, 0.5 do
			Level.tick(t)
			for _, w in Level.moving do
				local k = `{w.x // 2} {w.z // 2}`
				if not seen[k] then
					seen[k] = true
					table.insert(swept, { x = w.x, z = w.z, w = w.w / 2 + 3, d = w.d / 2 + 3 })
				end
			end
		end
		Level.tick(clock)
		if sweptId == "attic" then -- игрушечный поезд стеной не считается, рельсы берём из данных карты
			for i, a in Track do
				local b = Track[i % #Track + 1]
				local steps = math.max(math.ceil(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) / 3), 1)
				for n = 1, steps do
					table.insert(swept, { x = a[1] + (b[1] - a[1]) * n / steps, z = a[2] + (b[2] - a[2]) * n / steps, w = 5, d = 5 })
				end
			end
		end
	end
	for _, w in swept do
		if math.abs(x - w.x) < w.w and math.abs(z - w.z) < w.d then
			return true
		end
	end
	return false
end
Decor.moving = moving

-- Рисунки прямо на дороге: стрелки, люки, колеи.
function Decor.roads(ways: { any }): { Spot }
	local list, keep = {}, points()
	local step = math.max(#ways // (Decor.ROADS * 3), 1)
	for i = 7, #ways, step do
		local p = ways[i]
		if #list < Decor.ROADS and clear(list, p.x, p.z, 15) and clear(keep, p.x, p.z, 8) and not Level.blocked(p.x, p.z, 1.6) and not moving(p.x, p.z) and not Level.floating(p.x, p.z) and Level.terrainAt(p.x, p.z) ~= "ice" then
			table.insert(list, { x = p.x, z = p.z, yaw = p.yaw, n = #list + 1 })
		end
	end
	return list
end

-- Край дороги: трава, ракушки, крошки. От самого пути не ближе пяти studs.
function Decor.edges(ways: { any }): { Spot }
	local list, keep = {}, points()
	local step = math.max(#ways // (Decor.EDGES * 4), 1)
	for i = 3, #ways, step do
		local p = ways[i]
		for _, side in { 1, -1 } do
			local out = 6 + i % 3 * 1.3
			local x, z = p.x + math.cos(p.yaw) * out * side, p.z - math.sin(p.yaw) * out * side
			if #list < Decor.EDGES and math.max(math.abs(x), math.abs(z)) < Level.size / 2 - 4 and not Level.blocked(x, z, 1.3) and not moving(x, z) and clear(list, x, z, 8) and clear(keep, x, z, 7) and clear(ways, x, z, 5) and not Level.floating(x, z) and Level.terrainAt(x, z) ~= "ice" then
				table.insert(list, { x = x, z = z, yaw = p.yaw, n = #list + 1 })
			end
		end
	end
	return list
end

-- У стен: бочки, горшки, поленницы. Окошко (nook) только там, где его лицо видно камере с юга.
function Decor.walls(ways: { any }, rest: (() -> ())?): { Spot }
	local list: { Spot }, keep = {}, points()
	for i in Level.routes do
		local d = Doorstep.find(Level, i)
		table.insert(keep, { x = d.doorX, z = d.doorZ })
		table.insert(keep, { x = d.x, z = d.z })
	end
	for _, s in Festive.spots(Level) do
		table.insert(keep, { x = s.x, z = s.z })
	end
	if rest then
		rest()
	end
	local water = Waters.of(Level.id)
	local half, all = Level.size / 2 - 4, {}
	local side = math.floor(half)
	for a = 0, side do
		for b = 0, side do
			local x, z = a * 2 - half, b * 2 - half
			if not Level.blocked(x, z, 0.9) and Level.blocked(x, z, 2) and #Waters.near(water, x, z, 4) == 0 and not moving(x, z) then
				table.insert(all, { x = x, z = z, order = (a * 37 + b * 101) % 997 })
			end
		end
		if rest and a % 12 == 0 then
			rest()
		end
	end
	table.sort(all, function(p, q)
		return p.order < q.order or p.order == q.order and p.x * 1000 + p.z < q.x * 1000 + q.z
	end)
	local gap = math.min(13 * Level.size / 204, 17)
	local nooks = 0
	for _, wanted in { true, false } do -- сначала окошки: для них мест меньше
		for _, p in all do
			if #list >= Decor.WALLS or wanted and nooks >= Decor.NOOKS then
				break
			end
			if clear(list, p.x, p.z, if wanted then gap * 1.6 else gap) and clear(keep, p.x, p.z, 7.5) and clear(ways, p.x, p.z, 3.1) then
				local fx, fz = 0, 0
				for m = 0, 15 do
					local t = m * math.pi / 8
					if not Level.blocked(p.x + math.cos(t) * 2.8, p.z + math.sin(t) * 2.8, 0.4) then
						fx += math.cos(t)
						fz += math.sin(t)
					end
				end
				local long = math.sqrt(fx * fx + fz * fz)
				local south = long > 0.5 and fz / long > 0.7
				if long > 0.5 and (south or not wanted) then
					nooks += if wanted then 1 else 0
					table.insert(list, { x = p.x, z = p.z, yaw = math.atan2(-fx, -fz), n = #list + 1, nook = wanted })
				end
			end
		end
	end
	-- Стен мало: окошки ставим отдельными будками в стороне от дороги.
	for _, p in Decor.edges(ways) do
		if nooks >= 4 then
			break
		end
		if clear(list, p.x, p.z, 24) and clear(keep, p.x, p.z, 9) and clear(ways, p.x, p.z, 5.6) and not Level.blocked(p.x, p.z, 2.4) and not moving(p.x, p.z) and #Waters.near(water, p.x, p.z, 4) == 0 then
			nooks += 1
			table.insert(list, { x = p.x, z = p.z, yaw = math.pi, n = #list + 1, nook = true })
		end
	end
	return list
end

-- Всё сразу и один раз на карту: считать дорого, а нужно и мелочам, и зверям.
function Decor.all(rest: (() -> ())?): Known
	local id = Level.id
	if not Decor.known[id] then
		local ways = Decor.ways(rest)
		Decor.known[id] = { ways = ways, roads = Decor.roads(ways), edges = Decor.edges(ways), walls = Decor.walls(ways, rest) }
	end
	return Decor.known[id]
end

return Decor
