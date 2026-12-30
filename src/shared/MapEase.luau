-- Когда детали карты нужна тень (klarik9107). Тени дорогие для телефона, а многие никто не видит.
-- Без Roblox API, тест tests/mapease.luau.
local MapEase = {}

local EDGE = 130 -- дальше ездить нельзя, там только горы и облака
local LOW = -4 -- ниже дороги: скалы под площадками
local FLAT = 0.5 -- лежащее на земле тоньше этого тени не даёт

-- x, y, z: середина детали. tall: её высота в мире с учётом поворота. most: самая длинная сторона.
function MapEase.shadow(x: number, y: number, z: number, tall: number, most: number, neon: boolean, alpha: number): boolean
	if neon or alpha > 0.4 or most <= 3 then
		return false
	end
	if math.abs(x) > EDGE or math.abs(z) > EDGE then
		return false
	end
	local top = y + tall / 2
	return top > LOW and not (tall <= FLAT and top < 1)
end

return MapEase
