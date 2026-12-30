-- Где на карте живёт побеждённый босс и где из-под пола выглядывает будущий (klarik9107). Без Roblox API, тест tests/bossplace.luau.
-- Место считается само: босс-друг стоит в стороне от всех дорог, дверей, кружков и открыток.
local Level = require("./Level")
local Quiet = require("./QuietPlace")
local Rules = require("./BossRules")

local BossPlace = { SCALE = 0.36, BODY = 3.6, ROAD = 7 } -- размер друга, сколько места ему нужно, как далеко он от дорог

export type Spot = { x: number, z: number, yaw: number }

-- Место друга на текущей карте или nil, если всё занято дорогами.
function BossPlace.friend(): Spot?
	local best: Spot?, value = nil, -math.huge
	for _, c in Quiet.cells(BossPlace.BODY, BossPlace.ROAD) do
		local near = math.min(c.road, c.point - 4)
		-- Дальше двенадцати уже не лучше: пусть его видно с дороги. Ближе к середине карты приятнее.
		local v = -math.abs(near - 12) - math.sqrt(c.x * c.x + c.z * c.z) * 0.02
		if near >= BossPlace.ROAD and v > value then
			best, value = { x = c.x, z = c.z, yaw = math.pi }, v -- лицом к камере: она всегда с юга
		end
	end
	return best
end

-- Откуда он выглядывает до битвы: самое просторное место у середины арены.
function BossPlace.sign(arena: Rules.Arena): { x: number, z: number }
	local best, value = arena.cells[1], -math.huge
	for _, c in arena.cells do
		local v = -Rules.far(c.x, c.z, arena.x, arena.z)
		for a = 0, 7 do
			if Level.blocked(c.x + math.sin(a * math.pi / 4) * 6, c.z + math.cos(a * math.pi / 4) * 6, 0.5) then
				v -= 4
			end
		end
		if v > value then
			best, value = c, v
		end
	end
	return best
end

-- Насколько близок босс: 0 ещё рано, 3 последняя поездка.
function BossPlace.stage(done: number, total: number): number
	return math.clamp(4 - (total - done), 0, 3)
end

return BossPlace
