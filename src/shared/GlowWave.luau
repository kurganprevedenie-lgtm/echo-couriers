-- Волна света по карте после доставки (klarik9107): когда и насколько вспыхнет кристалл или окно. Новых деталей не ставит.
-- Без Roblox API, тест tests/glowwave.luau.
local GlowWave = {}

GlowWave.maps = { abyss = "Abyss", mine = "Mine" } :: { [string]: string } -- карта и её папка в workspace
GlowWave.REACH = 120 -- дальше волна не бежит
GlowWave.SPEED = 70 -- studs в секунду
GlowWave.FADE = 0.9 -- столько секунд гаснет одна деталь
GlowWave.gems = { mine = true } :: { [string]: boolean } -- тут вспыхивают и цветные камни, которые сами не светятся
GlowWave.MOST = 700 -- больше деталей за раз не красим
GlowWave.STEPS = 5 -- ступеней яркости: деталь меняет цвет только несколько раз, а не каждый кадр
GlowWave.LONG = GlowWave.REACH / GlowWave.SPEED + GlowWave.FADE

-- Насколько посветлела деталь в gap studs от машины через age секунд. 0: свой цвет. calm: спокойный режим.
function GlowWave.level(gap: number, age: number, calm: boolean): number
	local late = age - gap / GlowWave.SPEED
	if gap > GlowWave.REACH or late < 0 or late >= GlowWave.FADE then
		return 0
	end
	local power = (1 - late / GlowWave.FADE) * (1 - 0.6 * gap / GlowWave.REACH) * (if calm then 0.3 else 0.75)
	return math.ceil(power * GlowWave.STEPS) / GlowWave.STEPS * (if calm then 0.5 else 1)
end

-- Самоцвет: яркий цвет и не больше кристалла. Серые скалы, дерево и полы мастерских не вспыхивают. r, g, b от 0 до 1.
function GlowWave.gem(r: number, g: number, b: number, most: number): boolean
	local high, low = math.max(r, g, b), math.min(r, g, b)
	return most < 13 and high > 0.4 and high - low > 0.25
end

return GlowWave
