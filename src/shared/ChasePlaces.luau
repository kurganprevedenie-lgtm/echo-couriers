-- Особые места «Облавы»: кусты, ленты, ворота, лавки, люки, мастерская, рубильник, полосы ускорения, шлагбаумы и события районов.
-- Где стоят и как работают. Без Roblox API, тест tests/chase.luau. Вид в src/client/ChasePlacesView.luau.
local Chase = require("./Chase")

export type Place = {
	kind: string, i: number, j: number, x: number, z: number,
	dx: number, dz: number, -- куда смотрит улица или едет лента
	pair: number?, -- номер второго люка
	shut: boolean, till: number, readyAt: number, phase: number,
}
export type Event = { kind: string, district: number, till: number }
export type State = { clock: number, event: Event?, nextEvent: number, still: number, closed: { [number]: boolean } }

local Places = {}
local N = Chase.N

Places.GATE_OPEN, Places.GATE_SHUT, Places.GATE_WARN = 7, 4, 1.5
Places.BELT = 10 -- studs в секунду
Places.PAD_TIME = 1.2
Places.STALL_REST = 30
Places.SWITCH_TIME, Places.SWITCH_REST = 10, 60
Places.BAR_TIME, Places.BAR_REST = 5, 18
Places.HATCH_REST = 2.5
Places.EVENT_EVERY, Places.EVENT_TIME = 45, 20
Places.EVENTS = { "double", "calm", "raid" }
Places.STOP_TIME = 0.5 -- столько надо постоять у лавки

local function key(i: number, j: number): number
	return j * N + i
end

local all: { Place } = {}
local byCell: { [number]: Place } = {}
Places.all = all

function Places.at(i: number, j: number): Place?
	return byCell[key(i, j)]
end

do -- расставляем один раз: карта всегда одна и та же, её можно выучить
	local state = 90721
	local function roll(n: number): number
		state = (state * 48271) % 2147483647
		return state % n + 1
	end
	-- Клетки района, перемешанные. straight: только прямой кусок улицы без перекрёстка.
	local function pick(district: number?, straight: boolean, first: ((number, number) -> boolean)?): { { number } }
		local list = {}
		for _, c in Chase.cells() do
			local i, j = c[1], c[2]
			local away = math.abs(i - N // 2) + math.abs(j - N // 2) > 4
			if away and j ~= Chase.TUNNEL and i > 0 and i < N - 1 and (not district or Chase.district(i, j) == district) and not byCell[key(i, j)] then
				local we = Chase.open(i - 1, j) and Chase.open(i + 1, j)
				local ns = Chase.open(i, j - 1) and Chase.open(i, j + 1)
				local ways = #Chase.neighbors(i, j)
				local fits = not straight or (ways == 2 and (we or ns))
				if fits and (not first or first(i, j)) then
					table.insert(list, { i, j, if we then 1 else 0, if we then 0 else 1 })
				end
			end
		end
		for n = #list, 2, -1 do
			local k = roll(n)
			list[n], list[k] = list[k], list[n]
		end
		return list
	end
	local function put(kind: string, c: { number }): Place
		local x, z = Chase.world(c[1], c[2])
		local place: Place = { kind = kind, i = c[1], j = c[2], x = x, z = z, dx = c[3], dz = c[4], pair = nil, shut = false, till = 0, readyAt = 0, phase = 0 }
		table.insert(all, place)
		byCell[key(c[1], c[2])] = place
		return place
	end
	-- Несколько мест одного вида, не ближе gap клеток друг к другу.
	local function spread(kind: string, count: number, gap: number, district: number?, straight: boolean): { Place }
		local made: { Place } = {}
		for _, c in pick(district, straight) do
			local free = true
			for _, other in all do
				local need = if other.kind == kind then gap else 1
				free = free and math.abs(other.i - c[1]) + math.abs(other.j - c[2]) > need
			end
			if free then
				table.insert(made, put(kind, c))
				if #made == count then
					break
				end
			end
		end
		return made
	end

	-- Ленты завода: три клетки подряд по прямой улице.
	local belts = 0
	for _, c in pick(3, false) do
		local i, j = c[1], c[2]
		for _, d in { { 1, 0 }, { 0, 1 } } do
			local fits = true
			for n = 0, 2 do
				local a, b = i + d[1] * n, j + d[2] * n
				fits = fits and Chase.open(a, b) and Chase.district(a, b) == 3 and b ~= Chase.TUNNEL and not Chase.depot(a, b)
				for s = -1, 1 do -- рядом нет другой ленты, чтобы они не спорили
					for t = -1, 1 do
						fits = fits and not byCell[key(a + s, b + t)]
					end
				end
			end
			if fits and belts < 5 then
				belts += 1
				local side = if belts % 2 == 0 then 1 else -1
				for n = 0, 2 do
					put("belt", { i + d[1] * n, j + d[2] * n, d[1] * side, d[2] * side })
				end
				break
			end
		end
	end
	for n, gate in spread("gate", 5, 4, 1, true) do
		gate.phase = n * 2.3
	end
	spread("bush", 9, 2, 4, false)
	spread("stall", 4, 5, 2, false)
	for n = 1, 2 do -- две пары люков, из угла в угол
		local a = spread("hatch", 1, 8, if n == 1 then 1 else 2, false)[1]
		local b = spread("hatch", 1, 8, if n == 1 then 4 else 3, false)[1]
		a.pair, b.pair = table.find(all, b), table.find(all, a)
	end
	spread("shop", 1, 1, 3, false)
	spread("switch", 1, 1, 2, false)
	spread("bar", 5, 6, nil, true)
	spread("pad", 9, 4, nil, true)
end

function Places.new(): State
	for _, place in all do
		place.shut, place.till, place.readyAt = false, 0, 0
	end
	return { clock = 0, event = nil, nextEvent = Places.EVENT_EVERY * 0.6, still = 0, closed = {} }
end

-- Мешают ли роботу закрытые ворота: створки посередине клетки, поперёк улицы.
function Places.blocked(x: number, z: number, radius: number): boolean
	local place = Places.at(Chase.cell(x, z))
	if not place or place.kind ~= "gate" or not place.shut then
		return false
	end
	return math.abs((x - place.x) * place.dx + (z - place.z) * place.dz) < 1 + radius
end

-- Скоро ли закроются открытые ворота: от 0 до 1.
function Places.warning(place: Place, clock: number): number
	local left = Places.GATE_OPEN - (clock + place.phase) % (Places.GATE_OPEN + Places.GATE_SHUT)
	return if not place.shut and left > 0 and left < Places.GATE_WARN then 1 - left / Places.GATE_WARN else 0
end

export type Body = { x: number, z: number, speed: number }
-- on: что случилось с роботом: "stall", "hatch", "shop", "switch", "pad", "bar", "event".
function Places.step(state: State, dt: number, body: Body, roll: () -> number, on: (string, Place?) -> ()): (number, number)
	state.clock += dt
	local clock = state.clock
	table.clear(state.closed)
	for _, place in all do
		if place.kind == "gate" then
			local shut = (clock + place.phase) % (Places.GATE_OPEN + Places.GATE_SHUT) >= Places.GATE_OPEN
			-- Робот в проёме: ждём, пока проедет.
			if shut and not place.shut and (body.x - place.x) ^ 2 + (body.z - place.z) ^ 2 < 6 ^ 2 then
				shut = false
			end
			place.shut = shut
		elseif place.kind == "bar" then
			place.shut = clock < place.till
		end
		if place.shut then
			state.closed[key(place.i, place.j)] = true
		end
	end

	local event = state.event
	if event and clock > event.till then
		state.event = nil
	elseif not event and clock > state.nextEvent then
		state.nextEvent = clock + Places.EVENT_EVERY
		state.event = {
			kind = Places.EVENTS[math.min(math.floor(roll() * #Places.EVENTS) + 1, #Places.EVENTS)],
			district = math.min(math.floor(roll() * 4) + 1, 4),
			till = clock + Places.EVENT_TIME,
		}
		on("event", nil)
	end

	local here = Places.at(Chase.cell(body.x, body.z))
	state.still = if math.abs(body.speed) < 3 then state.still + dt else 0
	if not here then
		return 0, 0
	end
	local close = (body.x - here.x) ^ 2 + (body.z - here.z) ^ 2 < 4.5 ^ 2
	if here.kind == "belt" then
		return here.dx * Places.BELT * dt, here.dz * Places.BELT * dt
	elseif here.kind == "bar" then
		-- Опускается, когда робот уже проехал середину.
		if close and clock >= here.readyAt then
			here.till, here.readyAt = clock + Places.BAR_TIME, clock + Places.BAR_REST
			on("bar", here)
		end
	elseif close and clock >= here.readyAt then
		if here.kind == "pad" then
			here.readyAt = clock + 1
			on("pad", here)
		elseif here.kind == "hatch" then
			local other = all[here.pair :: number]
			here.readyAt, other.readyAt = clock + Places.HATCH_REST, clock + Places.HATCH_REST
			on("hatch", other)
		elseif here.kind == "shop" then
			here.readyAt = math.huge
			on("shop", here)
		elseif here.kind == "switch" then
			here.readyAt = clock + Places.SWITCH_REST
			on("switch", here)
		elseif here.kind == "stall" and state.still >= Places.STOP_TIME then
			state.still = 0
			on("stall", here) -- лавка сама решает, есть ли что менять: см. Places.rest
		end
	end
	return 0, 0
end

-- Лавка поменяла посылку и отдыхает.
function Places.rest(place: Place, state: State)
	place.readyAt = state.clock + Places.STALL_REST
end

function Places.bush(x: number, z: number): boolean
	local place = Places.at(Chase.cell(x, z))
	return place ~= nil and place.kind == "bush" and (x - place.x) ^ 2 + (z - place.z) ^ 2 < 6.5 ^ 2
end

return Places
