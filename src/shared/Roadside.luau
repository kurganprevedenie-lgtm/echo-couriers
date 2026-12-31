-- Свободные места у обочин (klarik9107): общий расчёт для фонариков, вертушек и всего, что ставим рядом с дорогой. Без Roblox API.
-- Не в стене, не на пути машин и поезда, не у старта, кружка и двери, не вплотную к другим мелочам карты.
local Level = require("./Level") :: any
local Decor = require("./Decor")
local Doorstep = require("./Doorstep")
local Festive = require("./Festive")

export type Spot = { x: number, z: number, yaw: number, n: number }
-- out: сколько от середины дороги, gap: между соседями, body: место под сам предмет, road: ближе к дороге нельзя, mates: что ещё обойти.
export type Wish = { max: number, out: number, gap: number, body: number, road: number, mates: { any }?, apart: number? }
local Roadside = {}

local function near(list: { any }, x: number, z: number, gap: number): boolean
	for _, p in list do
		if (p.x - x) ^ 2 + (p.z - z) ^ 2 < gap * gap then
			return true
		end
	end
	return false
end

local function busy(): { any }
	local keep = {}
	for i, r in Level.routes do
		for _, p in { { r.sx, r.sz }, { r.cx, r.cz }, { r.gx, r.gz } } do
			table.insert(keep, { x = p[1], z = p[2] })
		end
		local d = Doorstep.find(Level, i)
		table.insert(keep, { x = d.doorX, z = d.doorZ })
		table.insert(keep, { x = d.x, z = d.z })
	end
	for _, s in Festive.spots(Level) do
		table.insert(keep, { x = s.x, z = s.z })
	end
	return keep
end

-- Проверка одного места: свободно ли там. Список занятого считается один раз.
function Roadside.tester(known: Decor.Known, wish: { body: number, road: number, mates: { any }?, apart: number? }): (number, number) -> boolean
	local keep, mates, apart = busy(), wish.mates or {}, wish.apart or 0
	local half = Level.size / 2 - 4
	return function(x, z)
		return math.max(math.abs(x), math.abs(z)) < half and not near(mates, x, z, apart) and not Level.blocked(x, z, wish.body)
			and not near(keep, x, z, 6.5) and not near(known.edges, x, z, 4) and not near(known.walls, x, z, 4) and not near(known.ways, x, z, wish.road)
			and not Decor.moving(x, z) and not Level.floating(x, z) and Level.terrainAt(x, z) ~= "ice"
	end
end

-- Один и тот же список просят несколько файлов: считаем его один раз на карту.
function Roadside.once<T>(count: (Decor.Known) -> T): (Decor.Known) -> T
	local done: { [any]: T } = setmetatable({}, { __mode = "k" }) :: any
	return function(known)
		local list = done[known]
		if not list then
			list = count(known)
			done[known] = list
		end
		return list
	end
end

-- known: места мелочей карты (Decor.all). Из всех подходящих берём ровно по всей карте.
function Roadside.pick(known: Decor.Known, wish: Wish): { Spot }
	local free = Roadside.tester(known, wish)
	local all: { Spot } = {}
	for i = 2, #known.ways, 2 do
		local p = known.ways[i]
		for _, side in { 1, -1 } do
			local x, z = p.x + math.cos(p.yaw) * wish.out * side, p.z - math.sin(p.yaw) * wish.out * side
			if not near(all, x, z, wish.gap) and free(x, z) then
				table.insert(all, { x = x, z = z, yaw = p.yaw, n = 0 })
			end
		end
	end
	local list = {}
	local count = math.min(#all, wish.max)
	for i = 1, count do
		local s = all[math.floor((i - 1) * #all / count) + 1]
		s.n = i
		table.insert(list, s)
	end
	return list
end

return Roadside
