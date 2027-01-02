-- Транспорт на заднем плане (klarik9107): дрон-такси, метромост, садовый паровозик, подлодка, комбайн, вагонетки, катер, колесо обозрения.
-- Линии и расписание: src/shared/Traffic.luau. Всё за краем карты и не твёрдое.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Traffic = require(Shared:WaitForChild("Traffic"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Eye = require(script.Parent:WaitForChild("Eye"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local M = Enum.Material
local INK, WHITE, GOLD, LIT = rgb(44, 46, 64), rgb(248, 249, 255), rgb(255, 206, 92), rgb(255, 230, 160)
local NEAR = 120

local folder = Instance.new("Folder")
folder.Name = "Traffic"
type Car = { lane: Traffic.Lane, n: number, body: PetModel.Body, shown: boolean, long: number, fresh: boolean }
local cars: { Car } = {}
local id, clock, frame = "", 0, 0
local pace, weak = Pace.new(), false

-- Нос модели в -Z, низ на y = 0. Вращаются группы spin (колёса, винты), turn (вокруг стойки), cab1..cab8 (кабинки колеса).
local MODELS: { [string]: (any, number, string) -> { [string]: Vector3 } } = {}
local function wheels(k: any, list: { number }, wide: number, d: number)
	for _, z in list do
		k.both(function(s) k.tube(s * wide, d / 2, z, 0.3, d, d, INK) k.tube(s * (wide + 0.12), d / 2, z, 0.16, d * 0.45, d * 0.45, rgb(190, 196, 212)) end)
	end
end
function MODELS.taxi(k)
	k.egg(0, 1.4, 0, 3, 1.8, 5, GOLD) k.egg(0, 2, -0.4, 2.3, 1.5, 2.8, rgb(130, 220, 250)) k.box(0, 2.9, 0.4, 1.4, 0.5, 0.6, WHITE, nil, M.Neon)
	k.box(0, 1.2, 0, 3.04, 0.3, 4, INK) k.both(function(s) k.egg(s * 0.8, 1.2, -2.3, 0.5, 0.4, 0.4, LIT, nil, M.Neon) end)
	local pivots = {}
	for i = 0, 3 do
		local x, z = (i % 2 * 2 - 1) * 2.4, (i // 2 * 2 - 1) * 1.8
		k.g("body") k.box(x * 0.7, 1.9, z, 1.9, 0.2, 0.3, INK) k.up(x, 2.1, z, 0.5, 0.4, INK)
		k.g("r" .. i) k.box(x, 2.4, z, 2.2, 0.08, 0.26, rgb(214, 224, 240)) pivots["r" .. i] = V(x, 2.4, z)
	end
	return pivots
end
function MODELS.metro(k, n)
	k.box(0, 2, 0, 3.4, 3, 11, if n == 0 then rgb(70, 130, 210) else rgb(82, 146, 224)) k.box(0, 3.7, 0, 3, 0.5, 10.6, WHITE) k.box(0, 1.1, 0, 3.46, 0.36, 11.04, WHITE)
	for i = -2, 2 do k.box(0, 2.6, i * 2, 3.5, 1, 1.4, LIT, nil, M.Neon) end
	k.both(function(s) for i = -1, 1, 2 do k.box(s * 1.72, 1.9, i * 1, 0.06, 2.2, 0.8, rgb(52, 100, 170)) end end)
	if n == 0 then k.both(function(s) k.egg(s * 1, 1.2, -5.5, 0.6, 0.5, 0.3, LIT, nil, M.Neon) end) k.box(0, 2.7, -5.5, 2.6, 1.1, 0.1, rgb(40, 60, 90)) end
	for i = -1, 1, 2 do k.box(0, 0.3, i * 3.5, 2.4, 0.6, 2.4, INK) end
	return {}
end
function MODELS.train(k, n)
	if n == 0 then -- паровозик
		k.box(0, 0.9, 0.2, 2.2, 0.4, 5, rgb(170, 70, 90)) k.tube(0, 1.9, -0.8, 3, 1.8, 1.8, rgb(100, 180, 110), turn(0, pi / 2, 0)) k.tube(0, 1.9, -2.35, 0.2, 1.5, 1.5, GOLD, turn(0, pi / 2, 0))
		k.box(0, 2.3, 1.6, 2.2, 2.4, 1.8, rgb(120, 200, 126)) k.box(0, 3.65, 1.6, 2.7, 0.3, 2.3, rgb(240, 110, 130)) k.box(0, 2.7, 1.6, 2.24, 0.8, 1, LIT, nil, M.Neon)
		k.up(0, 3.2, -1.7, 1.3, 0.6, INK) k.up(0, 3.9, -1.7, 0.4, 1, GOLD) k.egg(0, 1.9, -2.5, 0.6, 0.6, 0.3, LIT, nil, M.Neon)
		wheels(k, { -1.5, 0, 1.6 }, 1.15, 1.1)
	else
		k.box(0, 1.3, 0, 2.2, 1.1, 4.6, ({ rgb(240, 130, 150), GOLD, rgb(130, 170, 240) })[n % 3 + 1]) wheels(k, { -1.3, 1.3 }, 1.15, 0.9)
		for i = 0, 3 do k.egg(i % 2 - 0.5, 2.1, i * 1 - 1.5, 1.1, 1, 1.1, ({ rgb(255, 150, 190), WHITE, rgb(160, 130, 250), rgb(255, 180, 80) })[(i + n) % 4 + 1]) k.egg(i % 2 - 0.5, 1.8, i * 1 - 1.5, 1.3, 0.6, 1.2, rgb(96, 170, 90)) end
	end
	return {}
end
function MODELS.sub(k)
	k.egg(0, 2.5, 0, 4, 4, 11, GOLD) k.up(0, 4.8, 0.3, 1.8, 2, GOLD) k.box(0.3, 6.3, 0.3, 0.25, 1.8, 0.25, INK) k.box(0.3, 7.1, 0, 0.35, 0.35, 0.8, INK)
	k.both(function(s) for i = -1, 1 do k.tube(s * 1.8, 2.9, i * 2.3, 0.5, 1.4, 1.4, rgb(210, 120, 70)) k.tube(s * 1.92, 2.9, i * 2.3, 0.5, 1, 1, LIT, nil, M.Neon) end k.wedge(s * 2, 2.4, 4, 1.6, 0.2, 1.6, rgb(240, 120, 90)) end)
	k.egg(0, 2.3, -5.2, 1.6, 1.6, 1, rgb(190, 250, 255), nil, M.Neon)
	k.g("spin") for i = 0, 1 do k.box(0, 2.5, 5.9, 3, 0.6, 0.2, rgb(210, 120, 70), turn(0, 0, i * pi / 2)) end
	return { spin = V(0, 2.5, 5.9) }
end
function MODELS.combine(k)
	k.box(0, 2.8, 1, 4, 2.8, 6, rgb(228, 84, 66)) k.box(0, 4.8, -1.2, 3, 2, 2.2, rgb(150, 215, 235)) k.box(0, 6, -1.2, 3.5, 0.35, 2.7, rgb(228, 84, 66)) k.box(0, 4.6, 2.2, 3.4, 1, 3, GOLD)
	k.box(2.8, 5, 1.6, 3.4, 0.5, 0.6, rgb(200, 66, 54), turn(0, 0, 0.3)) k.up(-1.4, 5.4, 2.8, 2.2, 0.4, INK)
	wheels(k, { -1.2 }, 2.1, 2.8) wheels(k, { 3.2 }, 1.8, 1.7)
	k.g("roll") k.tube(0, 1.5, -4.2, 7, 0.6, 0.6, INK) for i = 0, 4 do local a = i * pi * 0.4 k.box(0, 1.5 + sin(a) * 1.2, -4.2 + cos(a) * 1.2, 7, 0.24, 0.3, GOLD) end
	return { roll = V(0, 1.5, -4.2) }
end
function MODELS.windup(k, n)
	local c = if n % 2 == 0 then rgb(236, 82, 78) else rgb(80, 160, 226)
	k.egg(0, 1.5, 0, 3, 1.6, 5.4, c) k.egg(0, 2.5, 0.2, 2.3, 1.6, 2.6, rgb(180, 230, 245)) k.box(0, 1.6, 0, 0.7, 1.68, 4.6, WHITE) k.both(function(s) k.egg(s * 0.8, 1.6, -2.4, 0.7, 0.7, 0.4, LIT, nil, M.Neon) end)
	wheels(k, { -1.6, 1.6 }, 1.4, 1.5)
	k.g("spin") k.tube(0, 1.9, 3.1, 1, 0.24, 0.24, GOLD, turn(0, pi / 2, 0)) k.both(function(s) k.tube(s * 0.7, 1.9, 3.7, 0.3, 1.2, 1.2, GOLD, turn(0, pi / 2, 0)) end) -- ключик
	return { spin = V(0, 1.9, 3) }
end
function MODELS.minecart(k, n)
	k.box(0, 1.5, 0, 2.8, 1.8, 4, ({ rgb(214, 116, 80), rgb(100, 160, 190), rgb(150, 120, 190) })[n % 3 + 1]) k.box(0, 2.4, 0, 3.1, 0.3, 4.3, INK) wheels(k, { -1.2, 1.2 }, 1.1, 0.9)
	if n == 0 then k.egg(0, 1.6, -2.1, 0.8, 0.8, 0.4, LIT, nil, M.Neon) end
	for i = 0, 3 do k.box(i % 2 * 1.2 - 0.6, 2.8, i * 0.9 - 1.3, 0.9, 1.3, 0.9, ({ rgb(180, 120, 250), rgb(96, 232, 170), rgb(255, 126, 150), GOLD })[(i + n) % 4 + 1], turn(i, n, 0.5), if i % 2 == 0 then M.Neon else nil) end
	return {}
end
function MODELS.cabin(k, n)
	k.box(0, -4, 0, 2.8, 2.4, 3.6, ({ rgb(214, 80, 74), GOLD, rgb(80, 150, 170) })[n % 3 + 1]) k.box(0, -3.6, 0, 2.86, 1, 2.8, rgb(180, 226, 240)) k.box(0, -2.6, 0, 3.1, 0.3, 4, WHITE) k.box(0, -1.2, 0, 0.25, 2.6, 0.25, INK) k.box(0, 0.1, 0, 0.5, 0.5, 1.6, INK)
	k.egg(0, -3.5, 0.4, 0.8, 1, 0.8, rgb(250, 210, 170)) k.egg(0, -3, 0.4, 0.9, 0.5, 0.9, rgb(96, 74, 64))
	return {}
end
function MODELS.tugboat(k)
	k.box(0, 1.2, 0.4, 4, 1.8, 8, rgb(224, 84, 74)) k.wedge(0, 1.2, -4.6, 4, 1.8, 2.2, rgb(224, 84, 74)) k.box(0, 2.3, 0.2, 4.3, 0.4, 8.6, WHITE) k.box(0, 3.7, 0, 2.6, 2.4, 3, WHITE) k.box(0, 4.1, 0, 2.66, 0.9, 2.4, LIT, nil, M.Neon) k.box(0, 5.1, 0, 3, 0.3, 3.4, rgb(60, 120, 170))
	k.up(0, 4.6, 2.4, 3, 1.1, INK) k.up(0, 5.6, 2.4, 0.6, 1.16, GOLD) k.both(function(s) for i = -1, 1 do k.tube(s * 2.1, 1.7, i * 2.2, 0.4, 1.2, 1.2, INK) end end)
	k.egg(0, 0.1, 5.4, 4.6, 0.5, 4, WHITE) k.both(function(s) k.egg(s * 2, 0.1, -3.4, 1, 0.5, 4, WHITE, turn(0, s * 0.2, 0)) end)
	return {}
end
function MODELS.speedboat(k)
	k.box(0, 0.9, 0.6, 2.8, 1, 5, WHITE) k.wedge(0, 0.9, -3, 2.8, 1, 2.4, WHITE) k.box(0, 1.1, 0.6, 2.86, 0.3, 5, rgb(255, 120, 90)) k.box(0, 1.9, -0.9, 2.4, 1, 0.2, rgb(150, 226, 240), turn(0.4, 0, 0)) k.box(0, 1.5, 3.2, 1.2, 1.4, 0.8, INK)
	k.egg(0, 2, 0.8, 1, 1.4, 0.9, rgb(255, 200, 90)) k.egg(0, 3, 0.8, 0.9, 0.9, 0.9, rgb(240, 190, 150))
	k.egg(0, 0.1, 6, 2.6, 0.7, 6, WHITE) k.both(function(s) k.egg(s * 1.7, 0.4, 3, 0.7, 1, 5, rgb(230, 250, 255), turn(0, s * 0.2, 0)) end)
	return {}
end
function MODELS.seaplane(k)
	k.egg(0, 2.6, 0, 2.2, 2.2, 8, rgb(255, 150, 80)) k.box(0, 3.8, -0.6, 13, 0.3, 2.2, WHITE) k.box(0, 3.4, 3.6, 4.6, 0.24, 1.2, WHITE) k.box(0, 4.4, 3.8, 0.3, 2, 1.3, rgb(255, 150, 80)) k.egg(0, 3.4, -1.8, 1.5, 1, 1.8, rgb(150, 220, 240))
	k.both(function(s) k.egg(s * 1.7, 0.6, -0.2, 0.9, 0.9, 6, WHITE) k.box(s * 1.4, 1.6, -0.4, 0.2, 2, 0.2, INK) end)
	k.g("spin") for i = 0, 1 do k.box(0, 2.6, -4.2, 3.6, 0.3, 0.12, INK, turn(0, 0, i * pi / 2)) end
	return { spin = V(0, 2.6, -4.2) }
end
function MODELS.luggage(k, n, map)
	if n == 0 then
		k.box(0, 1.2, 0, 2.4, 1.2, 3.6, if map == "lunapark" then rgb(240, 100, 140) else GOLD) k.box(0, 2.6, 0.8, 2.2, 0.2, 2, WHITE) k.both(function(s) k.box(s * 0.95, 2.1, 1.6, 0.16, 1, 0.16, INK) k.egg(s * 0.7, 1.2, -1.85, 0.4, 0.4, 0.2, LIT, nil, M.Neon) end) k.egg(0, 2, 0.6, 0.8, 1, 0.8, rgb(90, 140, 220))
	else
		k.box(0, 0.9, 0, 2.4, 0.3, 4, rgb(150, 160, 184))
		for i = 0, 3 do
			local c = ({ rgb(232, 88, 80), rgb(84, 156, 232), rgb(120, 190, 130), rgb(170, 120, 220) })[(i + n) % 4 + 1]
			if map == "lunapark" then k.egg(i % 2 - 0.5, 1.8, i * 0.9 - 1.3, 1.2, 1.3, 1.2, c) else k.box(i % 2 - 0.5, 1.6 + i % 2 * 0.3, i * 0.9 - 1.3, 1.1, 1.2 + i % 2 * 0.5, 0.8, c) end
		end
	end
	wheels(k, { -1.2, 1.2 }, 1.1, 0.8)
	return {}
end
local RADIUS = 8.5
function MODELS.wheel(k)
	k.both(function(s) k.box(s * 1.6, 5.4, 0, 0.5, 11, 0.7, WHITE, turn(0, 0, 0)) k.both(function(q) k.box(s * 1.6, 5.2, q * 2.6, 0.5, 11.6, 0.6, rgb(200, 190, 230), turn(q * -0.46, 0, 0)) end) end)
	k.box(0, 0.4, 0, 6, 0.8, 9, rgb(124, 92, 206))
	k.g("roll")
	for i = 0, 7 do
		local a = i * pi / 4
		k.box(0, 10.6 + sin(a) * RADIUS / 2, cos(a) * RADIUS / 2, 0.35, 0.3, RADIUS, if i % 2 == 0 then GOLD else rgb(255, 146, 196), turn(-a, 0, 0))
		local b = a + pi / 8
		k.box(0, 10.6 + sin(b) * RADIUS * 0.93, cos(b) * RADIUS * 0.93, 0.4, 0.4, 6.5, WHITE, turn(-b + pi / 2, 0, 0))
		k.egg(0.4, 10.6 + sin(b) * RADIUS * 0.93, cos(b) * RADIUS * 0.93, 0.5, 0.6, 0.6, ({ rgb(255, 110, 130), LIT, rgb(120, 230, 250) })[i % 3 + 1], nil, M.Neon)
	end
	k.tube(0, 10.6, 0, 3.6, 1.8, 1.8, GOLD)
	for i = 1, 8 do
		k.g("cab" .. i) k.up(0, -0.9, 0, 1.1, 1.9, ({ rgb(240, 92, 110), rgb(100, 200, 230), GOLD, rgb(130, 220, 150) })[i % 4 + 1]) k.up(0, 0.5, 0, 0.3, 2.2, WHITE) k.egg(0, -0.1, 0, 0.7, 0.8, 0.7, rgb(230, 226, 250))
	end
	return { roll = V(0, 10.6, 0) }
end

-- Пути: мост, эстакада, рельсы по кругу, канат с опорами. Строятся один раз и стоят.
local function track(lane: Traffic.Lane, half: number)
	local ground = lane.ground or 0
	if lane.track == "ring" then
		local r = lane.ring :: number
		local count = 44
		local body = PetModel.make("Track", function(k)
			for i = 1, count do
				local a = i / count * pi * 2
				local long = pi * 2 * r / count + 0.4
				k.both(function(s) k.box(cos(a) * (r + s * 1.05), -0.05, sin(a) * (r + s * 1.05), 0.22, 0.2, long, rgb(176, 180, 198), turn(0, -a, 0)) end)
				for j = 0, 1 do local b = a + j * pi / count k.box(cos(b) * r, -0.16, sin(b) * r, 3.4, 0.2, 0.9, rgb(150, 104, 70), turn(0, -b, 0)) end
			end
		end)
		PetModel.place(body, CFrame.identity, {})
		body.model.Parent = folder
		return
	end
	local far, long = half + lane.out, half * 2.24
	local body = PetModel.make("Track", function(k)
		local piers = math.floor(long / (if lane.track == "cable" then 60 else 22))
		if lane.track == "cable" then
			k.tube(0, 0.15, 0, long, 0.18, 0.18, INK)
			for i = 0, piers do local x = (i / piers - 0.5) * long k.box(x, (ground - lane.y) / 2, 2.6, 1.4, lane.y - ground, 1.4, rgb(150, 132, 110)) k.box(x, 0.5, 1.2, 0.8, 0.8, 4, INK) end
			return
		end
		local metal = lane.track == "bridge"
		k.box(0, -0.4, 0, long, 0.8, if metal then 4.4 else 2.8, if metal then rgb(150, 156, 178) else rgb(130, 90, 66))
		k.both(function(s) k.box(0, 0.05, s * 0.95, long, 0.18, 0.2, rgb(200, 206, 222)) if metal then k.box(0, 0.4, s * 2.2, long, 1, 0.24, rgb(110, 118, 146)) end end)
		for i = 0, piers do
			local x = (i / piers - 0.5) * long
			if metal then k.up(x, (ground - lane.y) / 2 - 0.4, 0, lane.y - ground, 1.8, rgb(170, 174, 192)) k.box(x, -1.2, 0, 2.6, 0.9, 4.6, rgb(120, 126, 152))
			else k.both(function(s) k.box(x, (ground - lane.y) / 2, s * 1.4, 0.6, lane.y - ground, 0.6, rgb(120, 82, 60), turn(s * -0.06, 0, 0)) end) end
		end
	end)
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	local s = lane.side
	PetModel.place(body, if s == "N" then move(0, lane.y, -far) elseif s == "W" then move(-far, lane.y, 0) * turn(0, pi / 2, 0) else move(far, lane.y, 0) * turn(0, pi / 2, 0), {})
	body.model.Parent = folder
end

local ticket = 0
local function build()
	ticket += 1
	local mine = ticket
	local function late(): boolean -- строим по частям, чтобы телефон не дёргался; карта сменилась: бросаем
		task.wait()
		return mine ~= ticket
	end
	folder:ClearAllChildren()
	for _, c in cars do
		c.body.model:Destroy() -- спрятанные лежат вне папки
	end
	table.clear(cars)
	id = Level.id
	for _, lane in Traffic.maps[id] or {} do
		if lane.track then
			track(lane, Level.size / 2)
		end
		for n = 0, lane.cars - 1 do
			local pivots = {}
			local body = PetModel.make("Vehicle", function(k)
				pivots = MODELS[lane.kind](k, n, id)
			end)
			body.pivots = pivots
			for i = 1, 8 do
				if lane.kind == "wheel" then
					body.pivots["cab" .. i] = V(0, 0, 0)
				end
			end
			for _, piece in body.pieces do
				piece.part.CastShadow = false
			end
			local long = 0 -- до самой дальней детали
			for _, piece in body.pieces do
				long = math.max(long, (piece.rest.Position.Magnitude + piece.size.Magnitude / 2) * body.scale)
			end
			table.insert(cars, { lane = lane, n = n, body = body, shown = false, long = long + 2, fresh = true })
			if late() then
				return
			end
		end
	end
end

local function groups(kind: string, t: number): { [string]: CFrame }
	if kind == "taxi" then
		return { r0 = turn(0, t * 21, 0), r1 = turn(0, -t * 21, 0), r2 = turn(0, -t * 21, 0), r3 = turn(0, t * 21, 0) }
	elseif kind == "wheel" then
		local a = t * 0.16
		local list = { roll = turn(-a, 0, 0) }
		for i = 1, 8 do -- кабинки висят ровно
			local b = a + (i - 0.5) * pi / 4
			list["cab" .. i] = move(0, 10.6 + sin(b) * RADIUS, cos(b) * RADIUS) * turn(sin(t * 0.8 + i) * 0.07, 0, 0)
		end
		return list
	end
	local quick = if kind == "seaplane" then 26 elseif kind == "windup" then 4 else 7
	return { spin = turn(0, 0, t * quick), roll = turn(-t * 2.4, 0, 0) }
end
local HOVER = { taxi = 0.5, sub = 0.7, seaplane = 0.9, tugboat = 0.18, speedboat = 0.22, cabin = 0.12 } :: { [string]: number }

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	clock += math.min(dt, 0.1)
	frame += 1
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	if id ~= Level.id then
		task.spawn(build)
	end
	folder.Parent = workspace
	local eye = workspace.CurrentCamera.CFrame
	local at = eye.Position
	if eye.LookVector.Y < -0.1 then
		at += eye.LookVector * (at.Y / -eye.LookVector.Y)
	end
	local half = Level.size / 2
	local reach = NEAR * math.clamp(eye.Position.Y / 52, 1, 4)
	for i, c in cars do
		if weak and (frame + i) % 3 ~= 0 then
			continue -- слабый телефон: двигаем через два кадра на третий
		end
		local lane = c.lane
		local x, z, yaw, grow = Traffic.place(lane, half, c.n, clock)
		local shown = grow > 0.02 and math.abs(x - at.X) < reach and math.abs(z - at.Z) < reach
		if shown ~= c.shown then
			c.shown, c.fresh = shown, true
			c.body.model.Parent = if shown then folder else nil
		end
		if shown and (c.fresh or Eye.due(if weak then (frame + i) // 3 else frame + i, x, lane.y, z, c.long)) then
			c.fresh = false
			local wave = sin(clock * 1.3 + i * 2) * (HOVER[lane.kind] or 0)
			local sway = if lane.kind == "cabin" then sin(clock * 0.9 + i) * 0.06 elseif HOVER[lane.kind] then sin(clock * 1.1 + i) * 0.05 else 0
			PetModel.place(c.body, move(x, lane.y + wave, z) * turn(0, yaw, sway), groups(lane.kind, clock), grow)
		end
	end
end)
