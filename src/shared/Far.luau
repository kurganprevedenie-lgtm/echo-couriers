-- Дали за краем карты (klarik9107): станции, высотки, айсберги, острова. Только вид: на дорогу не заходят. Без Roblox API, тест tests/far.luau.
-- Рисует src/client/FarView.client.luau, модели в FarModels.luau.
-- side: сторона карты. along: место вдоль края, -1..1. out: сколько studs за край. go: ходит вдоль края туда и обратно {studs, секунд, 1 если от края вдаль}. still: не разворачивается.
-- Из машины видно примерно 48 studs за северным краем, 45 за боковыми и 20 за южным: дальше ставить незачем.
export type Item = { kind: string, side: string, along: number, out: number, size: number, y: number?, yaw: number?, go: { number }?, small: boolean?, still: boolean? }
local Far = {}

-- Половина ширины модели при size = 1. Стенд run.py far сверяет с настоящим размером.
Far.REACH = {
	station = 11, beacon = 2, tug = 5, nebula = 16,
	tower = 9, block = 8, chimney = 4,
	hill = 16, greenhouse = 9, pump = 5,
	ruin = 8, vent = 4, whale = 9, wreck = 10,
	mill = 7, grove = 9, steamer = 8, chapel = 6,
	mouse = 5, yarn = 5, moonlight = 9, stool = 6,
	horse = 7, chess = 3, lantern = 3,
	tier = 14, wheel = 7, gems = 6,
	peak = 24, gondola = 4, watch = 4,
	berg = 9, floe = 5, ship = 9,
	isle = 10, sail = 4, smoker = 15,
	city = 10, hangar = 9, road = 34, radar = 5,
	earth = 14, dome = 8, rocket = 4, rover = 4,
}

local function i(kind: string, side: string, along: number, out: number, size: number, more: { [string]: any }?): Item
	local item: any = { kind = kind, side = side, along = along, out = out, size = size }
	for name, value in more or {} do
		item[name] = value
	end
	return item
end

-- ground: на какой высоте за краем земля или вода. y у предмета: выше неё.
Far.maps = {
	dock = { ground = -14, items = {
		i("nebula", "N", 0.5, 44, 1.2, { y = -10 }), i("station", "N", 0.12, 40, 1), i("station", "E", -0.35, 32, 0.9, { y = 4 }), i("station", "W", 0.5, 32, 0.8),
		i("nebula", "E", 0.35, 34, 1, { y = -10 }), i("tug", "N", 0.7, 27, 0.8, { y = 8, go = { 26, 19 } }), i("tug", "W", 0.05, 20, 0.8, { y = 4, go = { 26, 16 } }),
		i("beacon", "N", -0.08, 27, 1, { small = true }), i("beacon", "E", 0.02, 18, 1, { small = true }), i("beacon", "S", -0.4, 12, 1, { small = true }), i("beacon", "S", 0.45, 14, 1, { small = true }),
	} },
	moscow = { ground = 0.6, items = { -- ставим в просветы между домами из MoscowMesh
		i("tower", "W", -0.28, 38, 1.1), i("tower", "E", 0.2, 34, 1), i("block", "N", 0.58, 20, 1), i("block", "W", 0.8, 24, 1), i("chimney", "N", 0.78, 22, 1), i("chimney", "E", 0.38, 30, 0.9), i("tower", "N", 0.95, 26, 0.7),
	} },
	garden = { ground = -0.4, items = {
		i("hill", "N", -0.72, 46, 0.9), i("hill", "N", 0.05, 48, 0.9), i("hill", "N", 0.8, 46, 0.9), i("hill", "W", 0.25, 44, 0.9), i("hill", "E", -0.2, 44, 0.9),
		i("greenhouse", "N", -0.3, 40, 0.9), i("greenhouse", "E", 0.7, 30, 1), i("greenhouse", "W", -0.7, 30, 1),
		i("pump", "N", 0.4, 38, 1.1), i("pump", "W", 0.85, 14, 1, { small = true }), i("pump", "E", -0.85, 14, 1, { small = true }),
	} },
	abyss = { ground = -6.5, items = {
		i("ruin", "N", -0.55, 36, 1.1), i("ruin", "N", 0.3, 44, 1.2), i("ruin", "W", 0.25, 34, 1.1), i("ruin", "E", -0.8, 32, 1),
		i("wreck", "N", 0.85, 42, 1.1, { yaw = 0.4 }), i("wreck", "W", -0.25, 40, 1, { yaw = -0.6 }),
		i("vent", "N", -0.15, 32, 1), i("vent", "W", 0.75, 24, 1), i("vent", "E", 0.9, 30, 1), i("vent", "N", 0.55, 28, 0.8, { small = true }),
		i("whale", "N", 0, 46, 1, { y = 14, go = { 60, 34 } }),
	} },
	village = { ground = -0.4, items = {
		i("mill", "N", 0.45, 40, 1.1), i("mill", "E", -0.35, 34, 1), i("mill", "W", 0.55, 36, 1),
		i("grove", "N", -0.85, 44, 1), i("grove", "N", 0.2, 46, 1), i("grove", "E", 0.05, 30, 1), i("grove", "W", 0.85, 26, 1), i("grove", "S", -0.45, 14, 0.7, { small = true }), i("grove", "S", 0.95, 14, 0.7, { small = true }),
		i("chapel", "N", -0.55, 42, 1), i("steamer", "N", -0.088, 27, 0.8, { go = { 17, 22, 1 } }),
	} },
	kitchen = { ground = -88, items = { -- пол далеко внизу, всё огромное
		i("yarn", "W", -0.55, 62, 2.4), i("yarn", "W", -0.1, 78, 1.8), i("stool", "E", -0.5, 64, 3.4),
		i("moonlight", "E", 0.5, 74, 2.6, { y = 0.3 }), i("moonlight", "W", 0.55, 62, 2.2, { y = 0.3 }), i("mouse", "W", 0.2, 56, 2.4, { go = { 60, 11 } }),
	} },
	attic = { ground = -13.7, items = {
		i("moonlight", "N", 0.35, 28, 1.5, { y = 0.3 }), i("moonlight", "E", -0.55, 34, 1.4, { y = 0.3 }), i("horse", "E", -0.1, 24, 1.2, { yaw = -0.7 }), i("horse", "W", 0.25, 22, 1.1, { yaw = 0.7 }),
		i("chess", "N", -0.35, 20, 1.3), i("chess", "N", -0.22, 26, 1.5), i("chess", "N", -0.09, 20, 1.2), i("lantern", "N", 0.72, 24, 1.4), i("lantern", "W", -0.75, 20, 1.2), i("lantern", "E", 0.75, 20, 1.2, { small = true }),
	} },
	mine = { ground = -16, items = {
		i("tier", "S", -0.4, 26, 0.9), i("tier", "S", 0.45, 26, 0.9), i("tier", "E", -0.45, 26, 1), i("tier", "N", 0.1, 38, 1), i("tier", "W", 0.05, 34, 1),
		i("wheel", "E", 0.5, 28, 1.3, { yaw = -0.6 }), i("wheel", "W", 0.55, 38, 1.3, { yaw = 0.6 }),
		i("gems", "N", 0.5, 38, 1.3), i("gems", "S", 0.02, 22, 0.8), i("gems", "W", 0.9, 30, 1.2), i("gems", "E", 0.9, 32, 1.2, { small = true }),
	} },
	aul = { ground = -61, items = { -- у высоких гор видны снежные вершины, поэтому они могут стоять далеко
		i("peak", "N", -0.55, 138, 1.7), i("peak", "N", 0.5, 142, 1.9), i("peak", "W", -0.3, 146, 1.7), i("peak", "E", 0.1, 148, 1.8), i("watch", "W", 0.95, 40, 1.4), i("watch", "E", 0.98, 44, 1.4),
		i("gondola", "W", 0.35, 20, 1.1, { y = 62, go = { 40, 30 }, still = true }), i("gondola", "E", -0.1, 26, 1, { y = 64, go = { 50, 34 }, still = true }),
	} },
	iceport = { ground = -1.8, items = {
		i("berg", "N", -0.7, 38, 1.2), i("berg", "N", 0.25, 46, 1.5), i("berg", "N", 0.85, 38, 1), i("berg", "W", -0.7, 32, 1.1), i("berg", "W", 0.55, 36, 1.2), i("berg", "E", -0.35, 34, 1.2), i("berg", "E", 0.72, 30, 1),
		i("ship", "N", -0.2, 30, 0.9, { go = { 40, 32 } }), i("whale", "W", -0.1, 28, 0.9, { y = -1.5, go = { 26, 22 } }),
		i("floe", "N", 0.55, 26, 1), i("floe", "E", 0.2, 24, 1), i("floe", "W", 0.2, 20, 0.9), i("floe", "S", -0.25, 14, 0.9, { small = true }), i("floe", "S", 0.3, 14, 0.9, { small = true }),
	} },
	volcano = { ground = -0.9, items = {
		i("smoker", "N", 0.1, 48, 0.9), i("isle", "N", -0.5, 40, 1), i("isle", "N", 0.6, 40, 1), i("isle", "W", -0.5, 34, 1), i("isle", "W", 0.5, 36, 1.1), i("isle", "E", -0.2, 34, 1), i("isle", "E", 0.7, 32, 1),
		i("sail", "N", -0.18, 30, 1.2, { go = { 30, 24 } }), i("sail", "W", 0, 30, 1, { go = { 34, 20 } }), i("sail", "E", 0.3, 26, 1, { go = { 26, 18 } }), i("sail", "S", 0.05, 16, 0.8, { go = { 24, 20 }, small = true }),
	} },
	airport = { ground = -1.1, items = {
		i("city", "N", -0.5, 48, 1), i("city", "N", -0.1, 48, 1.1), i("city", "N", 0.4, 48, 1), i("city", "W", -0.4, 38, 1), i("city", "E", 0.5, 38, 1),
		i("road", "N", -0.3, 33, 1), i("road", "N", 0.3, 33, 1),
		i("hangar", "W", 0.25, 32, 1.1, { yaw = 0.6 }), i("hangar", "E", -0.35, 32, 1.1, { yaw = -0.6 }), i("radar", "N", 0.15, 46, 1), i("radar", "W", -0.1, 24, 1), i("radar", "E", 0.1, 24, 1, { small = true }),
		i("grove", "S", -0.3, 14, 0.7, { small = true }), i("grove", "S", 0.4, 14, 0.7, { small = true }),
	} },
	lunapark = { ground = -1.1, items = {
		i("earth", "N", 0, 46, 0.8, { y = 6 }), i("dome", "N", -0.35, 40, 1.2), i("dome", "N", 0.42, 40, 1.1), i("dome", "W", 0.1, 30, 1.1), i("dome", "E", -0.2, 32, 1.1),
		i("rocket", "N", 0.17, 36, 1.2), i("rocket", "W", -0.5, 26, 1.1), i("rocket", "E", 0.4, 28, 1.1),
		i("rover", "N", -0.15, 20, 1, { go = { 40, 26 } }), i("rover", "W", 0.45, 20, 1, { go = { 34, 22 } }), i("rover", "E", 0.05, 18, 0.9, { go = { 26, 20 } }),
	} },
} :: { [string]: { ground: number, items: { Item } } }

local SIDES: { [string]: { number } } = { N = { 0, -1 }, S = { 0, 1 }, W = { -1, 0 }, E = { 1, 0 } }

-- Где стоит предмет в момент t и куда смотрит. half: половина ширины карты. face: в какую сторону едет вдоль края, 1 или -1.
function Far.place(item: Item, half: number, t: number): (number, number, number)
	local s = SIDES[item.side]
	local along, out, face = item.along * half, item.out, 0
	local go = item.go
	if go then -- туда и обратно, у концов плавно разворачивается
		local a = t / go[2] * math.pi
		if go[3] then
			out += math.sin(a) * go[1]
		else
			along += math.sin(a) * go[1]
		end
		face = math.clamp(math.cos(a) * 5, -1, 1)
	end
	local far = half + out
	return if s[1] == 0 then along else s[1] * far, if s[2] == 0 then along else s[2] * far, face
end

-- Дальние предметы чуть едут за камерой: кажутся ещё дальше. fx, fz: куда смотрит камера.
function Far.shift(item: Item, fx: number, fz: number): (number, number)
	local k = math.clamp((item.out - 30) / 20, 0, 1) * 0.05
	return if item.side == "N" or item.side == "S" then fx * k else 0, if item.side == "W" or item.side == "E" then fz * k else 0
end

return Far
