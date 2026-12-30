-- Лужи после дождя (klarik9107): где лежат и сколько сохнут. Только вид, на езду не влияют. Без Roblox API, тест tests/puddles.luau.
-- Рисует src/client/MapWet.client.luau.
local Level = require("./Level")
local Puddles = { COUNT = 14, GROW = 9, DRY = 45 } -- GROW и DRY: за сколько секунд набираются и высыхают

export type Puddle = { x: number, z: number, wide: number, deep: number, yaw: number }

-- Лежат вдоль поездок: между стартом, кружком и дверью, чтобы игрок по ним проезжал.
function Puddles.places(count: number): { Puddle }
	local list: { Puddle } = {}
	local n = 0
	for try = 1, 600 do
		if #list == count then
			break
		end
		n += 1
		local r = Level.routes[n % #Level.routes + 1]
		local first = n % 2 == 0
		local ax, az = if first then r.sx else r.cx, if first then r.sz else r.cz
		local bx, bz = if first then r.cx else r.gx, if first then r.cz else r.gz
		local k = 0.15 + (n * 0.618 % 1) * 0.7
		local x = ax + (bx - ax) * k + ((n * 0.382 % 1) - 0.5) * 14
		local z = az + (bz - az) * k + ((n * 0.271 % 1) - 0.5) * 14
		local wide, deep = 5.5 + try % 4 * 0.9, 3.6 + try % 3 * 0.8
		-- Не под стеной, не на грязи, не на яме и не под кружком, стартом или дверью.
		local kind = Level.terrainAt(x, z) -- яму и грязь не прячем: они тормозят
		local ok = not Level.blocked(x, z, wide / 2 + 0.6) and kind ~= "mud" and kind ~= "pothole"
		for _, p in Level.routes do
			for _, q in { { p.sx, p.sz }, { p.cx, p.cz }, { p.gx, p.gz } } do
				ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 49
			end
		end
		for _, p in list do
			ok = ok and (p.x - x) ^ 2 + (p.z - z) ^ 2 > 144
		end
		if ok then
			table.insert(list, { x = x, z = z, wide = wide, deep = deep, yaw = n * 1.1 % math.pi })
		end
	end
	return list
end

-- Машина в луже? size: насколько лужа сейчас большая, 0..1.
function Puddles.inside(p: Puddle, x: number, z: number, size: number): boolean
	local r = (p.wide + p.deep) / 4 * size + 1
	return size > 0.3 and (p.x - x) ^ 2 + (p.z - z) ^ 2 < r * r
end

function Puddles.step(wet: number, rain: boolean, dt: number): number
	return math.clamp(wet + (if rain then dt / Puddles.GROW else -dt / Puddles.DRY), 0, 1)
end

return Puddles
