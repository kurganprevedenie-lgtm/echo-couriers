-- Чем персонажи отличаются за рулём: большие тяжёлые и медленные, маленькие быстрые и вёрткие.
-- Числа умножаются на общие из Config.luau. Без Roblox API.
-- speed: наибольшая скорость, start: разгон, turn: поворот, size: рост персонажа на карте.
export type Ride = { speed: number, start: number, turn: number, size: number }

local function ride(speed: number, start: number, turn: number, size: number): Ride
	return { speed = speed, start = start, turn = turn, size = size }
end

local Riders = {}

-- Чем меньше персонаж, тем он быстрее. Исключения по характеру подписаны отдельно.
local bolt = ride(1.18, 1.35, 1.15, 0.75) -- молния
local quick = ride(1.09, 1.15, 1.08, 0.88) -- шустрый
local usual = ride(1, 1, 1, 1) -- обычный
local heavy = ride(0.9, 0.82, 0.95, 1.12) -- увалень
local slow = ride(0.8, 0.68, 0.9, 1.25) -- тихоход
local rides: { [string]: Ride } = {
	-- «Док 7»
	polkilo = bolt,
	bip3 = quick,
	nol = quick,
	kvant = usual,
	shpulya = usual,
	foton = heavy,
	rezistor = heavy,
	gaika = slow,
	-- «Москва»
	anya = quick,
	plie = quick,
	eduard = ride(1.05, 1.1, 1, 1), -- деловой, всегда спешит
	tonya = usual,
	metelkin = usual,
	lusya = heavy,
	sputnik = ride(1, 1, 1, 1.12), -- космонавт: большой, но в невесомости не тормозит
	gena = ride(1.15, 1.2, 1, 1), -- таксист: роста обычного, а гоняет как молния
	-- «Садовый квартал»
	zhuzha = bolt,
	gnom = quick,
	ezh = usual,
	krot = usual,
	leikin = heavy,
	senya = heavy,
	tykva = slow,
	ulita = ride(0.8, 0.68, 0.9, 0.9), -- улитка: маленькая, но тихоход
	-- «Abyss 8»
	klesh = quick,
	manta = quick,
	lumen = usual,
	aqua = usual,
	mayak = usual,
	baty = heavy,
	naut = heavy,
	okto = slow,
	-- «Деревня»
	village_rooster = bolt,
	village_post = quick,
	village_egg = usual,
	village_bread = usual,
	village_honey = usual,
	village_milk = heavy,
	village_tools = heavy,
	village_jam = heavy,
	village_courier = usual,
	-- «Ночная кухня»
	kit_okto = bolt,
	kit_naut = bolt,
	kit_lumen = quick,
	kit_mayak = quick,
	kit_baty = usual,
	kit_aqua = usual,
	kit_manta = usual,
	kit_klesh = slow,
	-- «Шахта самоцветов»
	mine_opal = bolt,
	mine_pirit = quick,
	mine_yantar = quick,
	mine_rubin = usual,
	mine_malahit = usual,
	mine_izumrud = heavy,
	mine_sapfir = heavy,
	mine_ametist = slow,
	-- «Аул над облаками»
	aul_leila = bolt, -- курьер
	aul_timur = quick, -- велосипедист
	aul_amina = usual,
	aul_madina = usual,
	aul_ruslan = heavy,
	aul_rashid = heavy, -- круглый, как самовар
	aul_murad = slow, -- в бурке и папахе
	aul_zara = slow, -- бабушка не торопится
	-- «Чердак после полуночи»
	attic_utka = bolt,
	attic_zayac = quick,
	attic_lira = quick,
	attic_knop = usual,
	attic_kubik = usual,
	attic_tim = heavy,
	attic_uh = heavy,
	attic_kit = slow,
	-- «Ледяной порт»
	lastik = quick,
	shlyop = bolt, -- на льду тюлень дома
	sosulka = usual,
	migalych = usual,
	rogach = ride(1.1, 1.1, 0.95, 1.1), -- олень длинноногий и быстрый
	plombir = heavy,
	morzhiha = slow,
	aisberg = slow,
	-- «Остров Вулкан»
	zharik = quick,
	perchik = bolt,
	pemza = slow,
	kokos = quick,
	tihonya = slow,
	magma = usual,
	kapi = usual,
	dinya = heavy,
	tumba = heavy,
	-- «Птичий аэропорт»
	pelikan = heavy,
	kolibri = bolt,
	strizh = bolt,
	straus = quick,
	pavlin = usual,
	aist = usual,
	kivi = quick,
	flamingo = usual,
	dodo = slow,
	kondor = heavy,
	-- «Луна-парк на Луне»
	lunik = quick,
	popkorn = usual,
	kassir = usual,
	vata = quick,
	kometych = slow,
	zhongler = quick,
	silach = bolt,
	gadalka = usual,
	tuzik = quick,
	mim = usual,
	fotograf = usual,
	direktor = heavy,
}

function Riders.get(id: string?): Ride
	return id and rides[id] or usual
end

function Riders.has(id: string): boolean
	return rides[id] ~= nil
end

return Riders
