-- Из чего сделана деталь (klarik9107): по старому материалу, цвету, размеру и форме решает, какой PBR-материал ей дать.
-- Без Roblox API, тест tests/surface.luau. Сами материалы в PbrMaps.luau, надевает src/client/SurfaceView.client.luau.
local Config = require("./EnvironmentConfig")
local Surface = {}

-- Что на картах особенного. light: светлые некрашеные вещи. ground: большая ровная земля из гладкого пластика. leaf: есть ли листва.
export type Map = { light: string, ground: string, leaf: boolean }
Surface.maps = {
	dock = { light = "metal", ground = "concrete", leaf = false },
	moscow = { light = "plaster", ground = "asphalt", leaf = true },
	garden = { light = "plaster", ground = "grass", leaf = true },
	abyss = { light = "metal", ground = "sand", leaf = false },
	village = { light = "plaster", ground = "grass", leaf = true },
	kitchen = { light = "paint", ground = "paint", leaf = false },
	attic = { light = "plaster", ground = "wood", leaf = false },
	mine = { light = "rock", ground = "rock", leaf = false },
	aul = { light = "plaster", ground = "grass", leaf = true },
	iceport = { light = "snow", ground = "snow", leaf = true },
	volcano = { light = "plaster", ground = "sand", leaf = true },
	airport = { light = "concrete", ground = "concrete", leaf = true },
	lunapark = { light = "paint", ground = "concrete", leaf = false },
} :: { [string]: Map }

-- Старые материалы движка: вместо них свои, с износом.
local SAME: { [string]: string } = {
	Wood = "wood", WoodPlanks = "planks", Slate = "rock", Rock = "rock", Basalt = "rock", Granite = "rock", Concrete = "concrete", Asphalt = "asphalt",
	Cobblestone = "paving", Pavement = "paving", Pebble = "paving", Metal = "metal", CorrodedMetal = "metal", LeafyGrass = "foliage", Grass = "grass", Ground = "soil", Mud = "soil",
	Sand = "sand", Snow = "snow", Fabric = "fabric", Plaster = "plaster",
}
-- Во сколько раз осветлить краску: картинка самого материала тёмная.
Surface.LIFT = { foliage = 1.3, soil = 1.15, grass = 1.12, rock = 1.18, wood = 1.12 } :: { [string]: number }
local SMOOTH = { SmoothPlastic = true, Plastic = true }

local function hsv(r: number, g: number, b: number): (number, number, number)
	local top, low = math.max(r, g, b), math.min(r, g, b)
	local d = top - low
	if d <= 0 then
		return 0, 0, top
	end
	local h = if top == r then ((g - b) / d) % 6 elseif top == g then (b - r) / d + 2 else (r - g) / d + 4
	return h / 6, d / top, top
end
Surface.hsv = hsv

-- toy: это украшение, зверёк или машинка, а не земля и дома карты: листвы и снега на них не бывает. nil: не трогать.
function Surface.pick(id: string, material: string, r: number, g: number, b: number, x: number, y: number, z: number, round: boolean, toy: boolean): string?
	local map = Surface.maps[id]
	local long = math.max(x, y, z)
	if not map or long < 0.7 then
		return nil -- такую мелочь с высоты не разглядеть
	end
	local same = SAME[material]
	if same then
		return same
	elseif not SMOOTH[material] then
		return nil
	end
	local h, s, v = hsv(r, g, b)
	local flat = y < 2.2 and math.min(x, z) > 30
	if flat and not toy then
		return map.ground
	end
	local green = h > 0.2 and h < 0.45 and s > 0.25
	if green and map.leaf and not toy and round and long > 2.4 and v < 0.85 then
		return "foliage"
	end
	local brown = h > 0.02 and h < 0.13 and s > 0.28 and s < 0.72 and v > 0.18 and v < 0.78
	if brown and not (round and toy) then
		return "wood"
	end
	if s < 0.2 then
		if v > 0.78 then
			return if toy then "paint" else map.light
		end
		if r > b + 0.06 then
			return if toy then "paint" else map.light -- тёплый серый: плитка, камень, штукатурка, но не железо
		end
		local thin = math.min(x, y, z) < long * 0.12
		return if toy or thin then "metal" elseif round then "rock" else "concrete"
	end
	return "paint"
end

-- Небольшая разница в оттенке у одинаковых вещей. Место одно и то же, значит и оттенок тот же. Возвращает новый цвет.
function Surface.tint(r: number, g: number, b: number, x: number, z: number, n: number): (number, number, number)
	local k = Config.Variety
	local a = (math.noise(x * 0.31 + 0.5, z * 0.31 + 0.5, Config.Seed + n * 0.37) * 1.4)
	local warm = math.noise(x * 0.17 - 4.5, z * 0.17 + 8.5, Config.Seed) * 1.2
	local light = 1 + math.clamp(a, -1, 1) * 0.07 * k
	warm = math.clamp(warm, -1, 1) * 0.022 * k
	return math.clamp(r * light + warm, 0, 1), math.clamp(g * light, 0, 1), math.clamp(b * light - warm, 0, 1)
end

-- Какие материалы нужны карте раньше всего: сначала то, чего на экране больше.
function Surface.order(area: { [string]: number }): { string }
	local list = {}
	for name in area do
		table.insert(list, name)
	end
	table.sort(list, function(a, b)
		return if area[a] == area[b] then a < b else area[a] > area[b]
	end)
	return list
end

return Surface
