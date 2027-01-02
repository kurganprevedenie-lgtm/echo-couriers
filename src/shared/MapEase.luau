-- Когда детали карты нужна тень (klarik9107). Тени дорогие для телефона, а многие никто не видит.
-- Без Roblox API, тест tests/mapease.luau.
local MapEase = {}

local EDGE = 130 -- дальше ездить нельзя, там только горы и облака
local LOW = -4 -- ниже дороги: скалы под площадками
local THIN = 0.8 -- прутья, провода, рейки: тень тоньше пикселя
local SPECK = 0.22 -- из машины это меньше четырёх точек экрана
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

-- То же для готовой детали: высоту с учётом поворота считает сама. size: Vector3, place: CFrame.
function MapEase.cast(size: any, place: any, neon: boolean, alpha: number): boolean
	local at = place.Position
	local most = math.max(size.X, size.Y, size.Z)
	if size.X + size.Y + size.Z - most - math.min(size.X, size.Y, size.Z) < THIN then
		return false
	end
	local tall = math.abs(place.RightVector.Y) * size.X + math.abs(place.UpVector.Y) * size.Y + math.abs(place.LookVector.Y) * size.Z
	return MapEase.shadow(at.X, at.Y, at.Z, tall, most, neon, alpha)
end

-- Пылинка: деталь прохожего, которой из машины не разглядеть. most: самая длинная сторона.
function MapEase.speck(most: number): boolean
	return most < SPECK
end

return MapEase
