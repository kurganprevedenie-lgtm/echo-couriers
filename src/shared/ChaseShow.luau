-- Жизнь города «Облавы» на вид (klarik9107): что появляется с тревогой, где прожекторы и болельщики, как горит рывок и летит салют.
-- Езду и дронов не меняет. Без Roblox API, тест tests/chaseshow.luau. Рисует src/client/ChaseLife.luau.
local Chase = require("./Chase")
local ChaseShow = {}
local N, HALF = Chase.N, Chase.N // 2

export type Spot = { i: number, j: number, x: number, z: number, kind: string, from: number, n: number }

-- На какой тревоге что появляется. Всё стоит у северной стены улицы: её лицо видно с камеры, а дорогу вещь не закрывает.
ChaseShow.FROM = { poster = 2, beacon = 3, shutter = 4, siren = 5 }
local KINDS = { "poster", "beacon", "shutter", "siren" }

function ChaseShow.spots(): { Spot }
	local list = {}
	for _, c in Chase.cells() do
		local i, j = c[1], c[2]
		-- Перекрёстки пропускаем, у склада всегда спокойно.
		if j > 0 and not Chase.open(i, j - 1) and (i * 7 + j * 5) % 5 < 3 and math.max(math.abs(i - HALF), math.abs(j - HALF)) > 2 then
			local x, z = Chase.world(i, j)
			local n = #list + 1
			local kind = KINDS[(n - 1) % #KINDS + 1]
			table.insert(list, { i = i, j = j, x = x, z = z, kind = kind, from = ChaseShow.FROM[kind], n = n })
		end
	end
	return list
end

-- Прожекторы на крышах: по одному на каждый кусок карты 6 на 6 клеток, ближе к его середине.
function ChaseShow.lamps(): { Spot }
	local list = {}
	for b = 0, 4 do
		for a = 0, 4 do
			local best, far = nil, math.huge
			for j = b * 6 + 1, math.min(b * 6 + 6, N - 2) do
				for i = a * 6 + 1, math.min(a * 6 + 6, N - 2) do
					local d = math.abs(i - a * 6 - 3.5) + math.abs(j - b * 6 - 3.5)
					if not Chase.open(i, j) and d < far then
						best, far = { i, j }, d
					end
				end
			end
			if best then
				local x, z = Chase.world(best[1], best[2])
				table.insert(list, { i = best[1], j = best[2], x = x, z = z, kind = "lamp", from = 3, n = #list + 1 })
			end
		end
	end
	return list
end

-- Куда светит прожектор, в studs от своей крыши. В спокойном режиме луч почти стоит.
function ChaseShow.sweep(n: number, t: number, calm: boolean): (number, number)
	local a = n * 2.4 + math.sin(t * (if calm then 0.12 else 0.45) + n * 1.7) * 1.3
	return math.cos(a) * 24, math.sin(a) * 24
end

-- Болельщики стоят на крышах вокруг склада, у площадей и вдоль края города. row: сколько их в группе.
function ChaseShow.fans(): { Spot }
	local list, taken = {}, {}
	local function add(i: number, j: number)
		if i < 0 or j < 0 or i >= N or j >= N or Chase.open(i, j) or taken[j * N + i] then
			return
		end
		taken[j * N + i] = true
		local x, z = Chase.world(i, j)
		table.insert(list, { i = i, j = j, x = x, z = z, kind = "fan", from = 1, n = #list + 1 })
	end
	for _, c in { { HALF, HALF }, { 5, 5 }, { N - 6, 5 }, { 5, N - 6 }, { N - 6, N - 6 } } do
		for d = -1, 1 do
			add(c[1] + d, c[2] - 2) -- севернее площади: лицом к ней и к камере
		end
		add(c[1] - 2, c[2])
		add(c[1] + 2, c[2])
	end
	for k = 2, N - 3, 5 do
		add(k, 0)
		add(0, k)
		add(N - 1, k)
	end
	return list
end

-- Что делают болельщики. far: сколько studs до водителя, joy: сколько секунд назад сдали груз.
function ChaseShow.mood(ending: string?, caught: boolean, danger: number, far: number, joy: number): string
	if ending then
		return if ending == "win" then "party" else "sad"
	elseif caught then
		return "sad"
	elseif joy < 2.5 then
		return "party"
	elseif far < 60 and danger > 0.45 then
		return "fear"
	end
	return if far < 60 then "cheer" else "idle"
end

-- Прыжок болельщика (studs) и руки (0 вниз, 1 вверх).
function ChaseShow.fan(mood: string, t: number, n: number, calm: boolean): (number, number)
	local wave = 0.5 + 0.5 * math.sin(t * 7 + n * 1.9)
	if mood == "party" then
		return if calm then 0.1 else math.abs(math.sin(t * 6 + n)) * 1.1, 0.7 + 0.3 * wave
	elseif mood == "cheer" then
		return if calm then 0 else math.abs(math.sin(t * 5 + n)) * 0.45, 0.35 + 0.55 * wave
	elseif mood == "fear" then
		return 0, 0.55 -- закрывает глаза
	end
	return 0, if mood == "sad" then 0 else 0.08 + 0.06 * wave
end

-- Огонь рывка: язычок горит полсекунды и опадает. Возвращает размер 0..1.
ChaseShow.BURN = 0.55
function ChaseShow.flame(age: number): number
	local k = math.clamp(age / ChaseShow.BURN, 0, 1)
	return math.min(k * 8, 1) * (1 - k) ^ 0.7
end

-- Клетка падает на пойманного, подпрыгивает и замирает: высота над дорогой.
function ChaseShow.cage(age: number): number
	if age < 0.28 then
		return 12 * (1 - (age / 0.28) ^ 2)
	end
	return math.abs(math.sin((age - 0.28) * 11)) * 1.3 * math.exp(-(age - 0.28) * 6)
end

-- Шутливые протоколы дронов при поимке.
ChaseShow.TICKETS = {
	"ПРОТОКОЛ: слишком\nбыстрые колёса",
	"ПРОТОКОЛ: коробка\nподмигивала",
	"ПРОТОКОЛ: ехал\nи улыбался",
	"ПРОТОКОЛ: гудел\nне в ноты",
}

-- Салют финала: по кругу над крышами у склада. Возвращает место, высоту, раскрытие 0..1 или nil, пока ракеты нет.
ChaseShow.ROUND = 2.4 -- секунд на одну ракету
function ChaseShow.salute(n: number, t: number): (number?, number?, number?, number?)
	local mine = t - n * 0.8
	if mine < 0 then
		return nil, nil, nil, nil
	end
	local round = mine // ChaseShow.ROUND
	local k = mine / ChaseShow.ROUND - round
	local a = n * 2.1 + round * 1.3
	local x, z = math.cos(a) * 17, math.sin(a) * 9 - 14
	if k < 0.3 then
		return x, 6 + k / 0.3 * 9, z, 0
	end
	return x, 15 - ((k - 0.3) / 0.7) ^ 2 * 4, z, 1 - (1 - (k - 0.3) / 0.7) ^ 2
end

return ChaseShow
