-- Чем персонажи отличаются за рулём: большие тяжёлые и медленные, маленькие быстрые и вёрткие.
-- Числа умножаются на общие из Config.luau. Без Roblox API.
-- speed: наибольшая скорость, start: разгон, turn: поворот, size: рост персонажа на карте.
export type Ride = { speed: number, start: number, turn: number, size: number }

local function ride(speed: number, start: number, turn: number, size: number): Ride
	return { speed = speed, start = start, turn = turn, size = size }
end

local Riders = {}

local usual = ride(1, 1, 1, 1) -- обычный курьер
local rides: { [string]: Ride } = {
	-- «Док 7»
	bip3 = ride(1.04, 1.1, 1.05, 0.92),
	gaika = ride(0.88, 0.75, 0.94, 1.14),
	kvant = ride(0.97, 0.95, 1, 1),
	polkilo = ride(1.12, 1.3, 1.12, 0.78),
	shpulya = ride(1.06, 1.1, 1.05, 0.95),
	foton = ride(0.93, 0.85, 0.97, 1.06),
	rezistor = ride(0.86, 0.75, 1, 0.98),
	nol = ride(1.08, 1.2, 1.05, 0.88),
	-- «Москва»
	lusya = ride(0.87, 0.75, 0.95, 1.08),
	metelkin = ride(0.95, 0.9, 1, 1.02),
	anya = ride(1.08, 1.15, 1.08, 0.9),
	eduard = ride(1.05, 1.1, 1, 1),
	plie = ride(1.08, 1.1, 1.15, 0.92),
	gena = ride(1.14, 1.2, 0.96, 1.04),
	tonya = ride(1, 0.95, 1, 1),
	sputnik = ride(0.9, 0.7, 0.95, 1.12),
	-- «Садовый квартал»
	leikin = ride(0.98, 1, 1, 1.02),
	tykva = ride(0.83, 0.7, 0.92, 1.2),
	zhuzha = ride(1.16, 1.4, 1.14, 0.76),
	gnom = ride(1.06, 1.2, 1.1, 0.8),
	ulita = ride(0.85, 0.65, 1.05, 0.95),
	senya = ride(0.94, 0.9, 0.96, 1.14),
	ezh = ride(1.1, 1.25, 1.08, 0.84),
	krot = ride(0.92, 0.85, 1, 1),
	-- «Abyss 8»
	baty = ride(0.86, 0.75, 0.96, 1.08),
	klesh = ride(1.06, 1.2, 1.12, 0.92),
	lumen = ride(1, 1, 1, 0.98),
	manta = ride(1.12, 1.1, 1.05, 0.92),
	okto = ride(0.88, 0.8, 0.94, 1.18),
	naut = ride(0.85, 0.75, 0.95, 1.08),
	aqua = ride(1.05, 1.1, 1.05, 0.95),
	mayak = ride(0.92, 0.85, 1, 1.12),
	-- «Деревня»
	village_courier = usual,
	village_milk = ride(0.9, 0.8, 0.95, 1.1),
	village_post = ride(1.08, 1.15, 1.08, 0.92),
	village_egg = ride(1.02, 1, 1, 1),
	village_bread = ride(0.96, 0.9, 1, 1.04),
	village_honey = ride(1.05, 1.1, 1.05, 0.94),
	village_tools = ride(0.88, 0.8, 0.95, 1.12),
	village_jam = ride(0.94, 0.9, 1.05, 0.86),
	village_rooster = ride(1.12, 1.25, 1.1, 0.84),
	-- «Ночная кухня»: рост по моделям, мелкие быстрее
	kit_baty = ride(0.98, 1, 1, 1.04),
	kit_klesh = ride(0.86, 0.75, 0.94, 1.16),
	kit_lumen = ride(1.08, 1.2, 1.1, 0.82),
	kit_manta = ride(0.92, 0.85, 1.08, 1.1),
	kit_okto = ride(1.12, 1.3, 1.12, 0.78),
	kit_naut = ride(1.1, 1.2, 1.08, 0.8),
	kit_aqua = ride(0.96, 0.95, 1.05, 0.98),
	kit_mayak = ride(1.02, 1.05, 1, 0.94),
}

function Riders.get(id: string?): Ride
	return id and rides[id] or usual
end

function Riders.has(id: string): boolean
	return rides[id] ~= nil
end

return Riders
