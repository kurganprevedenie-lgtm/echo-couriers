-- Запись поездки и её воспроизведение. Без Roblox API, поэтому тестируется отдельно.
export type Frame = { t: number, x: number, z: number, yaw: number }

local Recording = {}

function Recording.add(frames: { Frame }, t: number, x: number, z: number, yaw: number)
	table.insert(frames, { t = t, x = x, z = z, yaw = yaw })
end

-- Положение в момент t, с плавным переходом между кадрами.
function Recording.sample(frames: { Frame }, t: number): (number, number, number)
	local first, last = frames[1], frames[#frames]
	assert(first and last, "recording is empty")
	if t <= first.t then
		return first.x, first.z, first.yaw
	elseif t >= last.t then
		return last.x, last.z, last.yaw
	end
	local lo, hi = 1, #frames
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if frames[mid].t <= t then
			lo = mid
		else
			hi = mid
		end
	end
	local a, b = frames[lo], frames[hi]
	local k = (t - a.t) / (b.t - a.t)
	local turn = (b.yaw - a.yaw + math.pi) % (2 * math.pi) - math.pi
	return a.x + (b.x - a.x) * k, a.z + (b.z - a.z) * k, a.yaw + turn * k
end

-- Едет ли ещё эхо. Доехавшее исчезает, и врезаться в него нельзя.
function Recording.active(frames: { Frame }, t: number): boolean
	return t < frames[#frames].t
end

return Recording
