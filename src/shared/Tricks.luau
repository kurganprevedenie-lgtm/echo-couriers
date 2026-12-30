-- Трюк «Впритирку»: проехал рядом со своим эхом и не задел. Без Roblox API, тест tests/tricks.luau.
-- Здесь только счёт для показа. Сколько монет дать на самом деле, решает сервер (PetRules.trickCoins).
local Config = require("./Config")

type Pass = { near: boolean, spoiled: boolean, front: boolean, readyAt: number }
export type Tricks = { passes: { [any]: Pass }, combo: number, comboUntil: number, points: number, count: number }

local Tricks = {
	NEAR = 1.7, -- ближе этого между корпусами: впритирку, studs
	AWAY = 2.6, -- отъехал дальше: трюк засчитан
	MIN_SPEED = 12, -- стоя на месте трюк не сделать
	WAIT = 2, -- одно и то же эхо снова считается через столько секунд
	COMBO_TIME = 5, -- следующий трюк успел за это время: серия
	COMBO_MAX = 5,
	COINS = 2, -- за трюк, умножается на серию
}

function Tricks.new(): Tricks
	return { passes = {}, combo = 0, comboUntil = 0, points = 0, count = 0 }
end

-- Просвет между двумя корпусами. Меньше нуля: пересеклись.
function Tricks.gap(ax: number, az: number, ayaw: number, bx: number, bz: number, byaw: number): number
	local halfW, halfL = Config.RobotWidth / 2, Config.RobotLength / 2
	local best = -math.huge
	for _, yaw in { ayaw, ayaw + math.pi / 2, byaw, byaw + math.pi / 2 } do
		local nx, nz = -math.sin(yaw), -math.cos(yaw)
		local reach = 0
		for _, other in { ayaw, byaw } do
			reach += halfL * math.abs(math.cos(yaw - other)) + halfW * math.abs(math.sin(yaw - other))
		end
		best = math.max(best, math.abs((ax - bx) * nx + (az - bz) * nz) - reach)
	end
	return best
end

-- Один шаг для одного эха. me и echo: { x, z, yaw }. Возвращает трюк или nil.
-- front: проскочил прямо перед носом у эха.
function Tricks.step(t: Tricks, key: any, me: any, speed: number, echo: any, hit: boolean, clock: number): { combo: number, coins: number, front: boolean }?
	local pass = t.passes[key]
	if not pass then
		pass = { near = false, spoiled = false, front = false, readyAt = 0 }
		t.passes[key] = pass
	end
	local gap = Tricks.gap(me.x, me.z, me.yaw, echo.x, echo.z, echo.yaw)
	if hit or gap <= 0 then
		pass.spoiled = true -- задел или проехал насквозь: это не трюк
	elseif gap < Tricks.NEAR and speed >= Tricks.MIN_SPEED then
		pass.near = true
		local ahead = (me.x - echo.x) * -math.sin(echo.yaw) + (me.z - echo.z) * -math.cos(echo.yaw)
		pass.front = pass.front or ahead > Config.RobotLength
	end
	if gap < Tricks.AWAY then
		return nil
	end
	local done = pass.near and not pass.spoiled and clock >= pass.readyAt
	local front = pass.front
	pass.near, pass.spoiled, pass.front = false, false, false
	if not done then
		return nil
	end
	pass.readyAt = clock + Tricks.WAIT
	t.combo = if clock <= t.comboUntil then math.min(t.combo + 1, Tricks.COMBO_MAX) else 1
	t.comboUntil = clock + Tricks.COMBO_TIME
	local coins = Tricks.COINS * t.combo
	t.points += coins
	t.count += 1
	return { combo = t.combo, coins = coins, front = front }
end

-- Врезался: серия кончилась, заработанное остаётся.
function Tricks.crash(t: Tricks)
	t.combo, t.comboUntil = 0, 0
end

return Tricks
