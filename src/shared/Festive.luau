-- Праздник у дома (klarik9107): адрес, куда привезли посылку, до конца смены стоит украшенным. Без Roblox API, тест tests/festive.luau.
-- Рисует src/client/Festive.client.luau. Украшение прижато к стене в стороне от дороги, езду не меняет.
local Doorstep = require("./Doorstep")

local Festive = { REACH = 62, BULB = 5.5, HIGH = 8.5, MAX = 90 } -- до какого соседа тянется гирлянда, шаг лампочек, высота, сколько лампочек на карте

export type Spot = { x: number, z: number, yaw: number, trip: number } -- trip: после какой поездки появляется
export type Bulb = { x: number, y: number, z: number, trip: number, order: number }

local TONES = { { 255, 122, 110 }, { 255, 178, 74 }, { 255, 224, 96 }, { 126, 214, 120 }, { 86, 208, 200 }, { 104, 172, 255 }, { 176, 136, 250 }, { 255, 142, 198 } }

-- У каждого персонажа свой цвет украшения, всегда один и тот же.
function Festive.tone(id: string): { number }
	local n = 0
	for i = 1, #id do
		n = (n * 31 + string.byte(id, i)) % 9973
	end
	return TONES[n % #TONES + 1]
end

local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- Место у стены рядом с дверью: машина туда не заезжает, старт, кружки и двери не закрыты.
function Festive.spots(Level: any): { Spot }
	local list: { Spot } = {}
	for trip in Level.routes do
		local door = Doorstep.find(Level, trip)
		local best: Spot?, score = nil, math.huge
		for ring = 0, 18, 1.5 do
			for n = 0, 15 do
				local a = n * math.pi / 8
				local x, z = door.doorX + math.cos(a) * ring, door.doorZ + math.sin(a) * ring
				if Level.blocked(x, z, 1.1) or not Level.blocked(x, z, 2.4) then
					continue
				end
				local ok = true
				for _, r in Level.routes do
					ok = ok and far(x, z, r.sx, r.sz) > 6 and far(x, z, r.gx, r.gz) > 5 and far(x, z, r.cx, r.cz) > 5
				end
				for _, s in list do
					ok = ok and far(x, z, s.x, s.z) > 7
				end
				-- Южнее дома украшение видно лучше: камера смотрит с юга.
				local value = ring + (if Level.blocked(x, z + 3, 0.5) then 6 else 0)
				if ok and value < score then
					-- Лицом от стены.
					local fx, fz = 0, 0
					for m = 0, 15 do
						local b = m * math.pi / 8
						if not Level.blocked(x + math.cos(b) * 3.2, z + math.sin(b) * 3.2, 0.4) then
							fx += math.cos(b)
							fz += math.sin(b)
						end
					end
					best, score = { x = x, z = z, yaw = if fx * fx + fz * fz > 0.01 then math.atan2(-fx, -fz) else math.pi, trip = trip }, value
				end
			end
		end
		if best then
			table.insert(list, best)
		end
	end
	return list
end

-- Гирлянда: каждый новый дом соединяется с ближайшим из уже украшенных.
function Festive.bulbs(spots: { Spot }, size: number): { Bulb }
	local reach = Festive.REACH * size / 204 -- на больших картах дома дальше друг от друга
	local list: { Bulb } = {}
	for i = 2, #spots do
		local a, near, best = spots[i], nil :: Spot?, reach
		for j = 1, i - 1 do
			local d = far(a.x, a.z, spots[j].x, spots[j].z)
			if d < best then
				near, best = spots[j], d
			end
		end
		if not near then
			continue
		end
		local count = math.floor(best / Festive.BULB)
		if #list + count > Festive.MAX then
			break
		end
		for n = 1, count do
			local k = n / (count + 1)
			-- Провисает посередине, но машины и дома остаются ниже.
			table.insert(list, { x = near.x + (a.x - near.x) * k, y = Festive.HIGH - math.sin(k * math.pi) * 1.8, z = near.z + (a.z - near.z) * k, trip = a.trip, order = n })
		end
	end
	return list
end

-- Рост украшения: 0 нет, 1 стоит. Чуть перелетает и возвращается.
function Festive.grow(age: number): number
	if age <= 0 then
		return 0
	elseif age >= 0.9 then
		return 1
	end
	local k = age / 0.9
	return 1 - math.cos(k * math.pi * 2.5) * (1 - k) ^ 1.6
end

return Festive
