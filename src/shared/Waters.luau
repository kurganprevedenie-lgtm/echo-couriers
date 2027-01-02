-- Где на картах вода и лава и как они живут (klarik9107): волны у берега, круги, прыжки рыб. Только вид. Без Roblox API, тест tests/waters.luau.
-- Рисует src/client/WaterView.client.luau. Места берём из стен карты, поэтому картинка не разойдётся с рекой.
local Level = require("./Level")
local Garden = require("./Garden")

export type Body = { kind: string, x: number, z: number, w: number, d: number, y: number, round: boolean?, core: number? } -- y: высота поверхности, core: посередине что-то стоит
local Waters = { REST = 3.4 } -- раз в сколько секунд где-то рядом прыгает рыба

-- Море вокруг острова: высота воды и сколько studs от края карты до берега.
Waters.sea = { iceport = { y = -1.1, shore = 11 }, volcano = { y = -0.75, shore = 11 } } :: { [string]: { y: number, shore: number } }
-- У какой карты кто плавает: уточки (первая селезень, вторая уточка с утятами) и кораблики.
Waters.swim = { village = { "duck", "duck", "duck", "boat" }, garden = { "duck", "duck", "boat" }, iceport = { "boat", "boat" }, mine = { "boat" } } :: { [string]: { string } }

local function river(z: number): number -- горная речка в «Ауле», как в AulLife.luau
	return math.sin(z * 0.085) * 8
end

function Waters.of(id: string): { Body }
	local list: { Body } = {}
	local function add(kind: string, x: number, z: number, w: number, d: number, y: number, round: boolean?)
		table.insert(list, { kind = kind, x = x, z = z, w = w, d = d, y = y, round = round, core = nil :: number? })
	end
	if id == "village" then
		for _, wall in Level.walls :: { any } do
			if wall.kind == "river" then
				add("water", wall.x, wall.z, wall.w, wall.d, 0.12)
			end
		end
	elseif id == "garden" then
		for _, thing in Garden.things :: { any } do
			if thing.kind == "pond" then
				local a = math.rad(thing.a)
				add("water", math.cos(a) * thing.r, math.sin(a) * thing.r, thing.t * 2 - 3, thing.t * 2 - 3, 0.78, true)
				list[#list].core = 2.9 -- посередине лягушка-фонтан: уточки её обходят
			end
		end
	elseif id == "iceport" then
		for _, wall in Level.walls do
			if wall.z == 0 and wall.d == 20 then
				add("water", wall.x, 0, wall.w - 3, 15, 0.24)
			end
		end
	elseif id == "aul" then
		for z = -80, -20, 6 do
			add("water", river(z), z, 8, 6, -11)
		end
	elseif id == "mine" then
		add("water", 0, 0, 18, 80, -7)
	elseif id == "volcano" then
		for i, wall in Level.walls do
			if i >= 6 and i <= 14 then
				add("lava", wall.x, wall.z, wall.w, wall.d, 0.42)
			end
		end
	end
	return list
end

function Waters.inside(b: Body, x: number, z: number, margin: number): boolean
	local dx, dz = math.abs(x - b.x), math.abs(z - b.z)
	if b.round then
		return dx * dx + dz * dz < math.max(b.w / 2 - margin, 0) ^ 2
	end
	return dx < b.w / 2 - margin and dz < b.d / 2 - margin
end

-- Место номер n внутри воды, не у самого берега: одинаковое каждый раз.
function Waters.point(b: Body, n: number): (number, number)
	local p, q = n * 0.618 % 1, n * 0.7549 % 1
	if b.round then
		local a, r = p * math.pi * 2, math.sqrt(q) * b.w * 0.36
		return b.x + math.cos(a) * r, b.z + math.sin(a) * r
	end
	return b.x + (p - 0.5) * b.w * 0.72, b.z + (q - 0.5) * b.d * 0.72
end

-- Кусочки воды не дальше range от точки.
function Waters.near(list: { Body }, x: number, z: number, range: number): { Body }
	local found = {}
	for _, b in list do
		if math.abs(b.x - x) < range + b.w / 2 and math.abs(b.z - z) < range + b.d / 2 then
			table.insert(found, b)
		end
	end
	return found
end

-- Волна номер i у берега: сколько studs до берега и насколько видна. Бежит к берегу и гаснет.
function Waters.wave(i: number, t: number): (number, number)
	local k = (t * 0.16 + i * 0.37) % 1
	return 16 * (1 - k), math.sin(k * math.pi)
end

-- Прыжок рыбы: k от 0 до 1. Высота, на сколько уехала вперёд и наклон носа.
function Waters.leap(k: number): (number, number, number)
	return math.sin(k * math.pi) * 3.4 - 0.4, (k - 0.5) * 4.6, math.cos(k * math.pi) * 1.1
end

-- Кусок корочки плывёт по лаве вдоль реки и у края появляется снова. Возвращает место и размер 0..1.
function Waters.drift(b: Body, n: number, t: number): (number, number, number)
	local along = b.w > b.d
	local long, wide = if along then b.w else b.d, if along then b.d else b.w
	local k = (t * 1.6 / long + n * 0.618) % 1
	local a, s = (k - 0.5) * (long - 3), ((n * 0.7549 % 1) - 0.5) * wide * 0.6
	return b.x + (if along then a else s), b.z + (if along then s else a), math.min(k, 1 - k, 0.12) / 0.12
end

return Waters
