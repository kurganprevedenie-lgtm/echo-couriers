-- Кучки у обочин (klarik9107): листья, снег, гайки. Машина или эхо проехали рядом: кучка разлетается, а потом сама собирается.
-- Без Roblox API, тест tests/heaps.luau. Модели src/client/HeapModels.luau, показывает src/client/HeapView.client.luau. Не твёрдые, на езду не влияют.
local Level = require("./Level") :: any
local Decor = require("./Decor")
local Lamps = require("./Lamps")
local Roadside = require("./Roadside")
local Wind = require("./Wind")

export type Kind = "drop" | "flutter" | "bounce" | "float"
-- Как кучку раскидало: куда (dx, dz), с какой силой, мокро ли и спокойный ли режим.
export type Throw = { dx: number, dz: number, force: number, wet: boolean, calm: boolean }
local Heaps = {
	MAX = 10, -- кучек на карте
	PIECES = 12, -- кусочков в кучке
	TOUCH = 6.3, -- ближе этого проехавшая машина раскидывает кучку
	SLOW = 0.3, -- медленнее этой доли скорости не раскидает
	LIE = 8, -- сколько секунд кусочки лежат
	AWAY = 13, -- и собираются, только когда рядом никого
	STEP = 0.09, -- кусочки возвращаются по очереди
	HOP = 0.55, -- сколько секунд прыгает обратно один
	PEEK = 5, -- сколько секунд видно того, кто прятался
	-- drop: тяжёлое, падает сразу. flutter: лёгкое, кружится. bounce: подпрыгивает ещё раз. float: летит медленно (вода, Луна).
	maps = {
		dock = "drop", moscow = "flutter", garden = "flutter", abyss = "float", village = "flutter", kitchen = "bounce", attic = "bounce",
		mine = "drop", aul = "bounce", iceport = "drop", volcano = "flutter", airport = "flutter", lunapark = "float",
	} :: { [string]: Kind },
}
Heaps.BACK = Heaps.STEP * (Heaps.PIECES - 1) + Heaps.HOP -- вся кучка собралась

-- time: сколько летит, high: как высоко, far: как далеко, turns: оборотов в полёте.
local FLY = {
	drop = { time = 0.7, high = 2.2, far = 4.4, turns = 1 }, bounce = { time = 0.75, high = 2.6, far = 4.4, turns = 1.5 },
	flutter = { time = 2.4, high = 3.6, far = 6, turns = 1 }, float = { time = 2.6, high = 4.6, far = 5.5, turns = 0.7 },
}

Heaps.spots = Roadside.once(function(known: Decor.Known): { Roadside.Spot }
	local mates: { any } = table.clone(Lamps.spots(known)) -- список общий: добавляем в копию
	for _, s in Wind.spots(known) do
		table.insert(mates, s)
	end
	return Roadside.pick(known, { max = Heaps.MAX, out = 5.8, gap = 20, body = 1.6, road = 5, mates = mates, apart = 4.5 })
end)

-- В какой кучке кто-то прячется. Место каждый раз одно и то же: его можно запомнить и показать другу.
function Heaps.secret(id: string, count: number): number
	local sum = 0
	for i = 1, #id do
		sum += string.byte(id, i)
	end
	return if count > 0 then sum % count + 1 else 0
end

-- Случайное число 0..1, но для одной и той же пары чисел всегда одинаковое.
local function luck(a: number, b: number): number
	local v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - math.floor(v)
end

-- Сила, с которой разлетится: 0 значит не задело. speed: доля полной скорости.
function Heaps.hit(gap: number, speed: number): number
	if gap > Heaps.TOUCH or speed < Heaps.SLOW then
		return 0
	end
	return math.clamp(0.4 + speed * 0.6, 0, 1)
end

-- Куда лететь: прочь от машины и немного вслед за ней. Так кусочки не сыплются под колёса.
function Heaps.aim(ax: number, az: number, vx: number, vz: number): (number, number)
	local a, v = math.max(math.sqrt(ax * ax + az * az), 0.01), math.max(math.sqrt(vx * vx + vz * vz), 0.01)
	local x, z = ax / a + vx / v * 0.7, az / a + vz / v * 0.7
	local long = math.sqrt(x * x + z * z)
	if long < 0.05 then
		return ax / a, az / a
	end
	return x / long, z / long
end

-- Сколько места в ту сторону: 1 свободно, меньше: рядом стена или пропасть, и сила толчка падает.
function Heaps.room(x: number, z: number, dx: number, dz: number): number
	for far = 2, 6 do
		if Level.blocked(x + dx * far, z + dz * far, 0.4) then
			return math.max((far - 1) / 6, 0.25)
		end
	end
	return 1
end

-- Место кусочка i в кучке n: шесть внизу, четыре выше, два наверху.
function Heaps.rest(n: number, i: number): (number, number, number, number)
	local a, r, y
	if i <= 6 then
		a, r, y = i / 6 * math.pi * 2, 1.15, 0.28
	elseif i <= 10 then
		a, r, y = i / 4 * math.pi * 2 + 0.5, 0.62, 0.68
	else
		a, r, y = i * math.pi, 0.24, 1.05
	end
	a += n * 1.3 + luck(n, i) * 0.5
	return math.cos(a) * r, y, math.sin(a) * r, a
end

-- Где кусочек i через age секунд после толчка: место от середины кучки, поворот вокруг оси и кувырок.
function Heaps.fly(kind: Kind, n: number, i: number, age: number, throw: Throw): (number, number, number, number, number)
	local f = FLY[kind]
	local x, y, z, yaw = Heaps.rest(n, i)
	local l1, l2 = luck(n + 3, i), luck(n + 7, i * 3)
	local heavy = if throw.wet then 0.55 else 1
	local time = f.time * (0.75 + l1 * 0.5) * (if throw.wet then 0.8 else 1)
	local p = math.clamp(age / time, 0, 1)
	local a = math.atan2(throw.dz, throw.dx) + (l2 - 0.5) * 2
	local far = f.far * (0.35 + l1 * 0.65) * throw.force * heavy
	local high = f.high * (0.6 + l2 * 0.4) * throw.force * heavy * (if throw.calm then 0.6 else 1)
	local slow = kind == "flutter" or kind == "float"
	local gone = if slow then 1 - (1 - p) ^ 2 else p
	local q = if slow then p ^ 0.75 else p -- лёгкое взлетает быстро, а опускается долго
	local up = high * 4 * q * (1 - q)
	if kind == "bounce" then
		local late = math.clamp((age - time) / (time * 0.5), 0, 1)
		up += high * 0.3 * 4 * late * (1 - late)
		gone += 0.18 * late
	end
	local sway = if slow then math.sin(p * math.pi) * math.sin(age * 4 + i) * (if throw.calm then 0.2 else 0.6) else 0
	local lie = 0.2 + i % 3 * 0.02
	return x + math.cos(a) * far * gone - math.sin(a) * sway, y + (lie - y) * math.min(gone, 1) ^ 2 + up, z + math.sin(a) * far * gone + math.cos(a) * sway,
		yaw + gone * (l1 - 0.5) * 3, p * f.turns * math.pi * 2 * (if throw.calm then 0 else 1)
end

-- Собирается обратно: какую часть пути прошёл кусочек i через age секунд и как высоко он подпрыгнул.
function Heaps.back(i: number, age: number): (number, number)
	local p = math.clamp((age - (i - 1) * Heaps.STEP) / Heaps.HOP, 0, 1)
	return p * p * (3 - 2 * p), 4 * p * (1 - p) * 1.3
end

-- Порыв ветра шевелит верхушку: насколько приподнялся кусочек i. force: сила ветра 0..1.
function Heaps.stir(i: number, t: number, force: number): number
	return if i > 6 and force > 0.45 then (force - 0.45) * math.abs(math.sin(t * 7 + i * 1.7)) * (if i > 10 then 0.6 else 0.25) else 0
end

-- Кто прятался в кучке: высота (меньше нуля: ещё внизу) и куда повернулся. nil: его не видно.
function Heaps.peek(age: number): (number?, number)
	if age < 0.15 or age > Heaps.PEEK then
		return nil, 0
	end
	local rise = math.clamp((age - 0.15) / 0.3, 0, 1)
	local sink = math.clamp((age - (Heaps.PEEK - 0.4)) / 0.4, 0, 1)
	local hop = if age > 1.1 and age < 4.3 then math.abs(math.sin((age - 1.1) * math.pi / 0.8)) * 0.55 else 0
	return -1.8 * (1 - rise * (2 - rise)) - 1.8 * sink * sink + math.sin(rise * math.pi) * 0.6 + hop, math.sin((age - 0.45) * 1.6) * 0.8
end

return Heaps
