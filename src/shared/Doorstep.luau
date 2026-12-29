-- Где стоит дверь и где ждёт получатель у точки доставки. Рядом есть стена: дверь прямо в ней.
-- Без Roblox API, тест tests/doorstep.luau. Рисует src/client/Doorstep.luau. На езду не влияет.
export type Spot = { doorX: number, doorZ: number, doorYaw: number, x: number, z: number, yaw: number, wall: boolean }

local Doorstep = {}

-- Камера смотрит с юга, поэтому дверь ставим на севере, западе или востоке: оттуда видно её лицо.
local SIDES = { { 0, -1, 1 }, { -1, 0, 0 }, { 1, 0, 0 }, { -0.7, -0.7, 0.6 }, { 0.7, -0.7, 0.6 } }
local NEAR, FAR, FREE = 5, 10, 8 -- ближе и дальше дверь в стене не ставим, без стены стоит на этом расстоянии

local function near(ax: number, az: number, bx: number, bz: number, distance: number): boolean
	return (ax - bx) ^ 2 + (az - bz) ^ 2 < distance * distance
end

-- Level: модуль карт, уже выбрана нужная. index: номер поездки.
function Doorstep.find(Level: any, index: number): Spot
	local route = Level.routes[index]
	local gx, gz = route.gx, route.gz
	local way = math.max(math.sqrt((route.sx - gx) ^ 2 + (route.sz - gz) ^ 2), 1)
	local best, bestScore: Spot?, number = nil, -math.huge
	for _, side in SIDES do
		local dx, dz, score = side[1], side[2], side[3]
		local wall: number? = nil
		for d = 3, FAR, 0.25 do
			if Level.blocked(gx + dx * d, gz + dz * d, 0.1) then
				wall = d
				break
			end
		end
		if wall and wall < NEAR then
			score -= 4 -- тесно
		elseif wall and dx * dz == 0 then
			score += 2
		end
		local far = if wall then math.max(wall - 0.2, 3.5) else FREE
		-- Не на пути, по которому приедет машина, и не на чужом старте или финише.
		score -= math.max((dx * (route.sx - gx) + dz * (route.sz - gz)) / way, 0) * 2.5
		local doorX, doorZ = gx + dx * far, gz + dz * far
		for i, other in Level.routes do
			if i ~= index and (near(doorX, doorZ, other.gx, other.gz, 8) or near(doorX, doorZ, other.sx, other.sz, 8)) then
				score -= 1.5
			end
		end
		-- Получатель рядом с дверью, с той стороны, где свободно.
		for _, hand in { 1, -1 } do
			local out = math.max(math.min(far - 1.8, 6), 4.4)
			local x, z = gx + dx * out - dz * 3 * hand, gz + dz * out + dx * 3 * hand
			local fits = not Level.blocked(x, z, 1.4)
			local total = score - (if fits then 0 else 6) - (if hand == 1 then 0 else 0.1)
			if total > bestScore then
				bestScore = total
				best = {
					doorX = doorX, doorZ = doorZ, doorYaw = math.atan2(dx, dz),
					x = x, z = z, yaw = math.atan2(x - gx, z - gz), wall = wall ~= nil,
				}
			end
		end
	end
	return best :: Spot
end

return Doorstep
