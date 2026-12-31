-- Прогулки жителей (klarik9107): кто гуляет по карте, где и как. Без Roblox API, тест tests/strolls.luau.
-- Гуляют те, кому посылку ещё не привезли: пришла их очередь, и они ждут уже у своей двери. Поэтому никто не раздваивается.
-- Гуляют в стороне от дорог. Вид рисует src/client/Strollers.client.luau.
local Level = require("./Level")
local Quiet = require("./QuietPlace")
local BossPlace = require("./BossPlace")
local BossRules = require("./BossRules")

local Strolls = { COUNT = 4, SPEED = 5.2, SCARE = 8 } -- сколько гуляющих, как быстро идут, с какого расстояния отпрыгивают от машины

export type Point = { x: number, z: number }
export type Car = { x: number, z: number, speed: number }
export type Home = { points: { Point }, links: { { number } } } -- links: куда можно пойти от каждой точки
export type Walker = {
	home: Home, at: number, to: number, x: number, z: number, yaw: number, rest: number, -- rest: сколько ещё стоит
	pace: number, phase: number, power: number, jump: number, seed: number, mode: string,
}

local function far(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Места прогулок: каждое из нескольких точек, между которыми видна прямая дорожка.
function Strolls.homes(count: number): { Home }
	local cells = Quiet.cells(1.7, 5)
	local open: { [number]: boolean } = {}
	local function key(x: number, z: number): number
		return math.floor(x / Quiet.CELL + 0.5) * 1000 + math.floor(z / Quiet.CELL + 0.5)
	end
	local friend, sign = BossPlace.friend(), BossPlace.sign(BossRules.arena()) -- босс-друг и трещина в полу
	local free = {}
	for _, c in cells do
		if c.point >= 8 and (not friend or far(c, friend) >= 9) and (not sign or far(c, sign) >= 8) then
			open[key(c.x, c.z)] = true
			table.insert(free, c)
		end
	end
	local function clear(a: Point, b: Point): boolean
		local steps = math.ceil(far(a, b) / 1.5)
		for i = 0, steps do
			local x, z = a.x + (b.x - a.x) * i / steps, a.z + (b.z - a.z) * i / steps
			if not open[key(x, z)] or Level.blocked(x, z, 1.4) then
				return false
			end
		end
		return true
	end
	-- Сначала те места, что ближе к дороге: там их видно.
	table.sort(free, function(a, b)
		local va, vb = math.abs(a.road - 7) + math.sqrt(a.x ^ 2 + a.z ^ 2) * 0.03, math.abs(b.road - 7) + math.sqrt(b.x ^ 2 + b.z ^ 2) * 0.03
		return if va ~= vb then va < vb elseif a.x ~= b.x then a.x < b.x else a.z < b.z
	end)
	local homes: { Home } = {}
	for _, apart in { 46, 30, 20 } do -- лучше подальше друг от друга, но если тесно, то поближе
		for _, c in free do
			if #homes >= count then
				return homes
			end
			local alone = true
			for _, h in homes do
				alone = alone and far(h.points[1], c) >= apart
			end
			if not alone then
				continue
			end
			local points: { Point } = { { x = c.x, z = c.z } }
			for _, d in free do
				local space = far(d, c)
				if space >= 6 and space <= 15 and #points < 6 then
					local new = true
					for i = 2, #points do
						new = new and far(points[i], d) >= 6
					end
					if new and clear(points[1], d) then
						table.insert(points, { x = d.x, z = d.z })
					end
				end
			end
			if #points >= 3 then
				local links = {}
				for i, a in points do
					links[i] = {}
					for j, b in points do
						if i ~= j and clear(a, b) then
							table.insert(links[i], j)
						end
					end
				end
				table.insert(homes, { points = points, links = links })
			end
		end
	end
	return homes
end

-- Кто сейчас гуляет: будущие получатели, начиная с послезавтрашнего. trip: номер поездки сейчас.
function Strolls.who(trip: number, count: number): { string }
	local busy: { [string]: boolean } = {}
	for i = 1, math.min(trip, #Level.routes) do
		busy[Level.routes[i].id] = true
	end
	if Level.firstRider then
		busy[Level.firstRider] = true
	end
	local list = {}
	for i = trip + 1, #Level.routes do
		local id = Level.routes[i].id
		if not busy[id] and #list < count then
			busy[id] = true
			table.insert(list, id)
		end
	end
	return list
end

function Strolls.new(home: Home, seed: number, pace: number): Walker
	local p = home.points[1]
	return { home = home, at = 1, to = 1, x = p.x, z = p.z, yaw = math.pi, rest = 0.5 + seed % 3, pace = pace, phase = seed, power = 0, jump = 0, seed = seed, mode = "rest" }
end

local function turn(from: number, to: number, k: number): number
	return from + ((to - from + math.pi) % (2 * math.pi) - math.pi) * k
end

-- car: где машина игрока и как быстро едет, или nil. Стоящей машины не боятся. random: 0..1.
-- mode: walk идёт, rest стоит и смотрит по сторонам, wave машет машине, scare подпрыгнул.
function Strolls.step(w: Walker, dt: number, car: Car?, random: () -> number)
	local d = if car then far(w :: any, car :: any) else math.huge
	w.jump = math.max(w.jump - dt * 1.7, 0)
	if car and car.speed > 6 and d < Strolls.SCARE and w.jump == 0 then
		w.jump = 1
		w.rest = math.max(w.rest, 1.2)
	end
	local goal = w.home.points[w.to]
	local left = far(w :: any, goal)
	local moving = w.rest <= 0 and left > 0.05
	if moving then
		local step = math.min(Strolls.SPEED * w.pace * dt, left)
		w.x += (goal.x - w.x) / left * step
		w.z += (goal.z - w.z) / left * step
		w.phase += step * 1.35 / w.pace -- маленькие семенят
		w.yaw = turn(w.yaw, math.atan2(-(goal.x - w.x), -(goal.z - w.z)), 1 - math.exp(-7 * dt))
		if left - step <= 0.05 then
			w.at = w.to
			w.rest = 2.5 + random() * 5 -- есть время заняться делом: Chores.luau
		end
	else
		w.rest -= dt
		if car and d < 26 then
			w.yaw = turn(w.yaw, math.atan2(-(car.x - w.x), -(car.z - w.z)), 1 - math.exp(-6 * dt))
		end
		if w.rest <= 0 then
			local links = w.home.links[w.at]
			w.to = if #links > 0 then links[math.clamp(math.floor(random() * #links) + 1, 1, #links)] else 1
		end
	end
	w.power += ((if moving then 1 else 0) - w.power) * (1 - math.exp(-9 * dt))
	w.mode = if w.jump > 0 then "scare" elseif moving then "walk" elseif d < 26 then "wave" else "rest"
end

return Strolls
