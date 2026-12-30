-- Крыльцо у двери (klarik9107): где стоят окно, ящик и питомец, как распахивается дверь, как получатель ждёт и радуется.
-- Без Roblox API, тест tests/porch.luau. Рисует src/client/PorchView.luau, зовёт его Doorstep.luau. На езду не влияет.
local Porch = { BORED = 6, FLAG = 0.5 } -- через сколько секунд ожидания начинает ходить, за сколько поднимается флажок

export type Joy = { up: number, spin: number, lean: number, side: number, arms: number, wave: number }

local sin, cos, abs, pi = math.sin, math.cos, math.abs, math.pi

-- С какой стороны от двери стоит двор: с противоположной от получателя. 1 или -1 по оси X двери.
function Porch.side(spot: any): number
	local dx, dz = spot.x - spot.doorX, spot.z - spot.doorZ
	return if dx * cos(spot.doorYaw) - dz * sin(spot.doorYaw) > 0 then -1 else 1
end

-- Дверь распахивается с размахом, чуть перелетает и успокаивается. t: секунды, возвращает 0..1,2.
function Porch.open(t: number): number
	return if t <= 0 then 0 else 1 - math.exp(-6 * t) * cos(11 * t)
end

-- Флажок почтового ящика: 0 лежит, 1 стоит.
function Porch.flag(t: number): number
	local k = math.clamp(t / Porch.FLAG, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Долго ждёт: ходит туда-сюда. Возвращает шаг вбок, сторону взгляда и скорость шага (0 стоит).
function Porch.pace(t: number): (number, number, number)
	local k = (t - Porch.BORED) * 1.1
	if k <= 0 then
		return 0, 0, 0
	end
	local grow = math.min(k / 2, 1)
	return sin(k) * 1.1 * grow, (if cos(k) > 0 then 1 else -1) * math.min(abs(cos(k)) * 2, 1) * 1.1 * grow, abs(cos(k)) * grow
end

-- Радость у каждого своя, у одного и того же персонажа всегда одинаковая.
Porch.joys = {
	function(t) return { up = abs(sin(t * 9)) * 1.1, spin = sin(t * 5) * 0.35, lean = 0, side = 0, arms = 2.5, wave = 0 } end, -- прыгает
	function(t) return { up = abs(sin(t * 6)) * 0.5, spin = t * 7, lean = 0, side = 0, arms = 1.6, wave = 0 } end, -- кружится
	function(t) return { up = 0, spin = 0, lean = -abs(sin(t * 3.2)) * 0.5, side = 0, arms = 0.4, wave = 0 } end, -- благодарно кланяется
	function(t) return { up = abs(sin(t * 8)) * 0.3, spin = 0, lean = 0, side = sin(t * 8) * 0.28, arms = 2.2, wave = sin(t * 16) * 0.4 } end, -- пританцовывает
	function(t) return { up = abs(sin(t * 4)) * 2.2, spin = 0, lean = sin(t * 8) * 0.12, side = 0, arms = 2.8, wave = 0 } end, -- высоко подпрыгивает
	function(t) return { up = abs(sin(t * 14)) * 0.25, spin = sin(t * 14) * 0.2, lean = -0.1, side = 0, arms = 2, wave = sin(t * 20) * 0.5 } end, -- топает и хлопает
} :: { (number) -> Joy }

function Porch.style(id: string): number
	local n = 0
	for i = 1, #id do
		n = (n * 13 + string.byte(id, i)) % 9973
	end
	return n % #Porch.joys + 1
end

-- Питомец у двери: бежит навстречу машине, но на дорогу не выходит. gap: сколько до машины. Возвращает 0..1.
function Porch.greet(gap: number): number
	return math.clamp((40 - gap) / 18, 0, 1)
end

return Porch
