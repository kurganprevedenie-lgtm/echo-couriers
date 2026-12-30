-- Битва с боссом на вид (klarik9107): поза ожидания у каждого босса, победный кадр, следы на полу. Без Roblox API, тест tests/bossshow.luau.
-- Показывает src/client/BossExtras.luau. На правила битвы не влияет.
local BossShow = { MARKS = 18, FADE = 14 }
local sin, abs, max = math.sin, math.abs, math.max

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
BossShow.smooth = smooth

-- Чем занят босс между атаками. t: секунды. Возвращает кивок, взгляд вбок, подскок, наклон вбок, поворот.
local idle: { [string]: (number) -> (number, number, number, number, number) } = {
	dock = function(t) return max(sin(t * 1.4), 0) * -0.12, sin(t * 0.7) * 0.25, abs(sin(t * 2.8)) * 0.25, 0, 0 end, -- переступает, как погрузчик
	moscow = function(t) return 0, 0, 0, sin(t * 1.3) * 0.07, sin(t * 0.65) * 0.1 end, -- раскачивается в хороводе
	garden = function(t) return sin(t * 0.9) * 0.1, sin(t * 0.45) * 0.3, 0, sin(t * 0.9) * 0.05, 0 end, -- нюхает цветы
	abyss = function(t) return 0, sin(t * 0.8) * 0.2, sin(t * 1.1) * 0.7 + 0.7, sin(t * 0.8) * 0.06, 0 end, -- качается на волне
	village = function(t) return max(sin(t * 3), 0) * -0.16, 0, 0, 0, sin(t * 0.6) * 0.12 end, -- клюёт носом
	kitchen = function(t) return 0, 0, abs(sin(t * 2.2)) * 0.45, sin(t * 2.2) * 0.05, 0 end, -- пыхтит, как кастрюля
	attic = function(t) local k = math.floor(t * 1.5) % 4 return 0, (k - 1.5) * 0.18, 0, 0, (k - 1.5) * 0.05 end, -- поворачивается рывками, как заводной
	mine = function(t) return 0, sin(t * 0.5) * 0.15, max(sin(t * 1.6), 0) ^ 6 * 0.8, 0, 0 end, -- топает
	aul = function(t) return 0, 0, abs(sin(t * 1.9)) * 0.3, sin(t * 0.95) * 0.08, 0 end, -- разминает плечи
	iceport = function(t) return sin(t * 8) * 0.02, sin(t * 0.6) * 0.25, 0, sin(t * 11) * 0.012, 0 end, -- ёжится
	volcano = function(t) return -0.05 + sin(t * 1.2) * 0.09, 0, sin(t * 1.2) * 0.25 + 0.25, 0, sin(t * 0.4) * 0.12 end, -- дышит жаром
	airport = function(t) return 0, sin(t * 1.1) * 0.35, max(sin(t * 1.1), 0) * 0.35, 0, 0 end, -- крутит головой, ищет рейс
	lunapark = function(t) return 0, 0, abs(sin(t * 1.6)) * 0.8, sin(t * 1.6) * 0.07, sin(t * 0.8) * 0.15 end, -- пританцовывает
}
BossShow.idles = idle
function BossShow.idle(id: string, t: number): (number, number, number, number, number)
	local f = idle[id]
	if f then
		return f(t)
	end
	return 0, 0, 0, 0, 0
end

-- Крупный план в финале: 0 общий вид, 1 лицо. t: секунды финала (он длится 10,5).
function BossShow.close(t: number): number
	return smooth((t - 7) / 0.8) * (1 - smooth((t - 9) / 0.7))
end

-- Босс отряхивается от дождя и снега: раз в 7 секунд. 0..1
function BossShow.shake(t: number): number
	local k = t % 7
	return if k < 0.9 then sin(k / 0.9 * math.pi) else 0
end

-- Видимость следа удара: сразу полная, потом тает.
function BossShow.mark(age: number): number
	return 1 - smooth((age - BossShow.FADE * 0.5) / (BossShow.FADE * 0.5))
end

return BossShow
