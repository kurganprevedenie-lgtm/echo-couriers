-- Парад эхо в конце смены: все поездки играют разом и быстро. Без Roblox API, тест tests/parade.luau.
-- Здесь скорость показа, моменты аварий и какую машину когда показывать крупно.
local Recording = require("./Recording")

export type Trip = { frames: { Recording.Frame }, crashes: { number } } -- crashes: секунды поездки, когда врезался
export type Shot = { from: number, to: number, trip: number? } -- trip nil: видна вся карта
export type Plan = { length: number, speed: number, time: number, shots: { Shot } }

local Parade = {
	SHOW = 7, -- столько секунд хотим показывать
	MIN_SPEED = 1.5,
	MAX_SPEED = 4,
	INTRO = 0.7, -- все стоят на старте
	OUTRO = 1.6, -- все доехали и радуются
	CLOSE = 3, -- сколько крупных планов
}

local function length(trip: Trip): number
	return trip.frames[#trip.frames].t
end

-- Где интереснее всего: где машины близко друг к другу, а ещё лучше, где авария.
local function best(trips: { Trip }, from: number, to: number, last: number?): number?
	local middle = (from + to) / 2
	local winner, score = nil, math.huge
	for i, trip in trips do
		-- Машина должна ехать хотя бы до середины плана: стоящую показывать скучно.
		if i ~= last and Recording.active(trip.frames, middle) then
			local x, z = Recording.sample(trip.frames, middle)
			local sum = 0
			for j, other in trips do
				if j ~= i then
					local ox, oz = Recording.sample(other.frames, middle)
					sum += math.min(math.sqrt((ox - x) ^ 2 + (oz - z) ^ 2), 80)
				end
			end
			local value = sum / math.max(#trips - 1, 1)
			for _, t in trip.crashes do
				if t >= from and t <= to then
					value -= 40
				end
			end
			if value < score then
				winner, score = i, value
			end
		end
	end
	return winner
end

function Parade.plan(trips: { Trip }): Plan
	local longest = 0.1
	for _, trip in trips do
		longest = math.max(longest, length(trip))
	end
	local speed = math.clamp(longest / Parade.SHOW, Parade.MIN_SPEED, Parade.MAX_SPEED)
	local run = longest / speed
	local plan: Plan = { length = longest, speed = speed, time = Parade.INTRO + run + Parade.OUTRO, shots = {} }
	-- Сначала и в конце вся карта, между ними крупные планы.
	local start, stop = Parade.INTRO + run * 0.12, Parade.INTRO + run * 0.92
	table.insert(plan.shots, { from = 0, to = start })
	local step, last = (stop - start) / Parade.CLOSE, nil :: number?
	for i = 1, Parade.CLOSE do
		local from, to = start + (i - 1) * step, start + i * step
		last = best(trips, Parade.clock(plan, from), Parade.clock(plan, to), last)
		table.insert(plan.shots, { from = from, to = to, trip = last })
	end
	table.insert(plan.shots, { from = stop, to = plan.time })
	return plan
end

-- Секунда парада -> секунда записи.
function Parade.clock(plan: Plan, t: number): number
	return math.clamp((t - Parade.INTRO) * plan.speed, 0, plan.length)
end

function Parade.shot(plan: Plan, t: number): (Shot, number)
	for i, shot in plan.shots do
		if t < shot.to then
			return shot, i
		end
	end
	return plan.shots[#plan.shots], #plan.shots
end

-- Кто врезался между двумя секундами записи.
function Parade.crashed(trips: { Trip }, from: number, to: number): { number }
	local result = {}
	for i, trip in trips do
		for _, t in trip.crashes do
			if t > from and t <= to then
				table.insert(result, i)
			end
		end
	end
	return result
end

-- «1 авария», «3 аварии», «12 аварий»
function Parade.words(count: number, one: string, few: string, many: string): string
	local tail, ten = count % 10, count % 100
	local word = if tail == 1 and ten ~= 11 then one elseif tail >= 2 and tail <= 4 and (ten < 12 or ten > 14) then few else many
	return `{count} {word}`
end

return Parade
