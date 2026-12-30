-- Как машина радуется после доставки: пять танцев, у каждого персонажа и у каждой купленной машины свой.
-- Без Roblox API, тест tests/cheers.luau. Крутится машина всегда (Config.CheerSpin), здесь только прыжки и наклоны.
local Cheers = {}

local sin, cos, abs, pi = math.sin, math.cos, math.abs, math.pi

-- t: секунды радости. Возвращает высоту прыжка, наклон вперёд и вбок.
Cheers.styles = {
	function(t) return abs(sin(t * 6)) * 1.5, 0, 0 end, -- прыжки на месте
	function(t) return abs(sin(t * 5)) * 0.7, 0, sin(t * 5) * 0.34 end, -- маятник: с колеса на колесо
	function(t) return abs(sin(t * 4)) * 1, cos(t * 8) * 0.24, 0 end, -- кивает носом
	function(t) -- два маленьких и один большой
		local k = t * 1.5 % 1
		local part = k * 4 % 1
		return if k < 0.5 then sin(part * pi) * 0.7 else sin((k - 0.5) * 2 * pi) * 2.6, 0, 0
	end,
	function(t) return 0.45 + sin(t * 3) * 0.2, sin(t * 7) * 0.22, cos(t * 7) * 0.22 end, -- волчок
} :: { (number) -> (number, number, number) }

-- Свой танец по имени: у одного и того же персонажа всегда одинаковый.
function Cheers.of(name: string?): number
	local sum = 0
	for i = 1, #(name or "") do
		sum = (sum * 7 + string.byte(name :: string, i)) % 1009
	end
	return sum % #Cheers.styles + 1
end

-- Начинается с земли и плавно: первые доли секунды танец разгоняется.
function Cheers.pose(style: number, t: number): (number, number, number)
	local up, pitch, roll = Cheers.styles[style](t)
	local k = math.clamp(t / 0.25, 0, 1)
	return up * k, pitch * k, roll * k
end

return Cheers
