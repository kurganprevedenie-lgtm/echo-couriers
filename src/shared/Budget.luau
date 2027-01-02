-- Сколько украшений можно (klarik9107): пределы карты и что убрать на слабом телефоне. Без Roblox API, тест tests/budget.luau.
-- Вес карт меряет python3 tests/stand/run.py weight, GitHub проверяет его на каждый Pull Request.
export type Weight = { part: number, moved: number, shadow: number, glass: number, light: number, emit: number }

local Budget = {}

-- Пределы одной карты во время езды. moved: сколько деталей двигается за кадр. Новая карта обязана уложиться.
Budget.MAP = { part = 7400, moved = 900, shadow = 1700, glass = 130, light = 26, emit = 26 } :: Weight

-- Доли папок украшений: сколько деталей может быть у каждой.
Budget.PARTS = { NatureView = 1700, CloakView = 130, WaterView = 160, OceanView = 100, AirView = 6, GroundView = 1, LitterView = 260, Decor = 1100, Wild = 300, Traffic = 280, Far = 340, Strollers = 950, Festive = 700, MapWeather = 120, ParcelLife = 80, Lamps = 260, Wind = 270, SkyShade = 50, Heaps = 280, Streak = 50, Guards = 160, StartGate = 45, CarPower = 60, RoadMagic = 150, Comics = 110, LastTrip = 125, HouseEyes = 50, DashFx = 45, Herd = 220, Monuments = 170 } :: { [string]: number }

-- Слабый телефон: сколько ближайших огней, источников частиц и прозрачных деталей оставить.
Budget.WEAK = { light = 6, emit = 6, glass = 40 }

-- Что вышло за предел. Пустой список: всё хорошо.
function Budget.over(w: Weight, folders: { [string]: number }): { string }
	local bad = {}
	for key, limit in Budget.MAP :: any do
		local have = (w :: any)[key] or 0
		if have > limit then
			table.insert(bad, `{key} {have} > {limit}`)
		end
	end
	for name, limit in Budget.PARTS do
		if (folders[name] or 0) > limit then
			table.insert(bad, `{name}: {folders[name]} > {limit}`)
		end
	end
	table.sort(bad)
	return bad
end

-- Какие вещи оставить: gaps, расстояния до камеры. Возвращает список «оставить» по номерам: ближайшие count штук.
function Budget.keep(gaps: { number }, count: number): { [number]: boolean }
	local order = {}
	for i in gaps do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return if gaps[a] == gaps[b] then a < b else gaps[a] < gaps[b]
	end)
	local kept = {}
	for i = 1, math.min(count, #order) do
		kept[order[i]] = true
	end
	return kept
end

return Budget
