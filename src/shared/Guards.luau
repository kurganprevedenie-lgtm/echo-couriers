-- Регулировщики на перекрёстках (klarik9107): поднимают флажок, когда к перекрёстку едет эхо. Без Roblox API, тест tests/guards.luau.
-- Модели src/client/GuardModels.luau, показывает src/client/GuardView.client.luau. Не твёрдые, на езду не влияют.
local Decor = require("./Decor")
local Heaps = require("./Heaps")
local Lamps = require("./Lamps")
local Roadside = require("./Roadside")
local Wind = require("./Wind")

-- x, z: где стоит. cx, cz: середина его перекрёстка.
export type Post = { x: number, z: number, cx: number, cz: number, n: number }
local Guards = {
	MAX = 6, -- на карте
	APART = 34, -- между соседями
	SEE = 1.7, -- за сколько секунд до приезда эхо поднимает флажок
	REACH = 60, -- дальше не смотрит
	IN = 6, -- эхо уже на перекрёстке
	SLOW = 5, -- медленнее этого эхо не едет, а стоит
	HELLO = 17, -- своей машине отдаёт честь
	SPEED = 70, -- волна радости после доставки, studs в секунду
	JOY = 1.2, -- сколько прыгает один
	OUCH = 1, -- сколько секунд хватается за голову
}

-- Где дороги пересекаются: рядом есть точка другой дороги, которая идёт поперёк.
function Guards.crossings(known: Decor.Known): { { x: number, z: number } }
	local cells: { [number]: { any } } = {}
	local function key(x: number, z: number): number
		return math.floor(x / 4) * 1000 + math.floor(z / 4)
	end
	for _, p in known.ways do
		local k = key(p.x, p.z)
		cells[k] = cells[k] or {}
		table.insert(cells[k], p)
	end
	local list = {}
	for _, p in known.ways do
		local cross = false
		for dx = -4, 4, 4 do
			for dz = -4, 4, 4 do
				for _, q in cells[key(p.x + dx, p.z + dz)] or {} do
					cross = cross or (p.x - q.x) ^ 2 + (p.z - q.z) ^ 2 < 9 and math.abs(math.sin(p.yaw - q.yaw)) > 0.75
				end
			end
		end
		if cross then
			local fresh = true
			for _, c in list do
				if (c.x - p.x) ^ 2 + (c.z - p.z) ^ 2 < 14 * 14 then
					fresh = false
				end
			end
			if fresh then
				table.insert(list, { x = p.x, z = p.z })
			end
		end
	end
	return list
end

Guards.spots = Roadside.once(function(known: Decor.Known): { Post }
	local mates: { any } = {}
	for _, list in { Lamps.spots(known), Wind.spots(known), Heaps.spots(known) } :: { any } do
		for _, s in list do
			table.insert(mates, s)
		end
	end
	local free = Roadside.tester(known, { body = 1.6, road = 5.2, mates = mates, apart = 3.6 })
	local list: { Post } = {}
	for _, c in Guards.crossings(known) do
		local apart = true
		for _, p in list do
			if (p.cx - c.x) ^ 2 + (p.cz - c.z) ^ 2 < Guards.APART ^ 2 then
				apart = false
			end
		end
		if apart and #list < Guards.MAX then
			local done = false
			for far = 7, 11, 1 do
				for a = 0, 15 do -- сначала дальний угол: там он не закрывает дорогу от камеры
					local yaw = a / 16 * math.pi * 2
					local x, z = c.x + math.sin(yaw) * far, c.z - math.cos(yaw) * far
					if not done and free(x, z) then
						done = true
						table.insert(list, { x = x, z = z, cx = c.x, cz = c.z, n = #list + 1 })
					end
				end
			end
		end
	end
	return list
end)

-- Через сколько секунд эхо будет на перекрёстке. dx, dz: от эхо до перекрёстка, vx, vz: его скорость. nil: едет не сюда.
function Guards.eta(dx: number, dz: number, vx: number, vz: number): number?
	local gap, speed = math.sqrt(dx * dx + dz * dz), math.sqrt(vx * vx + vz * vz)
	if speed < Guards.SLOW or gap > Guards.REACH then
		return nil
	elseif gap < Guards.IN then
		return 0
	end
	return if (dx * vx + dz * vz) / (gap * speed) > 0.8 then (gap - Guards.IN) / speed else nil
end

-- Флажок 0..1: взлетает быстро, опускается не спеша.
function Guards.flag(up: number, danger: boolean, dt: number): number
	return if danger then math.min(up + dt * 6, 1) else math.max(up - dt * 1.6, 0)
end

-- Поворот к цели кратчайшим путём.
function Guards.face(yaw: number, want: number, dt: number): number
	local off = (want - yaw + math.pi) % (math.pi * 2) - math.pi
	return yaw + off * (1 - math.exp(-8 * dt))
end

-- Прыжок радости: волна бежит от двери по всей карте. gap: до двери, age: секунд после доставки.
function Guards.joy(gap: number, age: number): number
	local a = age - gap / Guards.SPEED
	return if a < 0 or a > Guards.JOY then 0 else math.abs(math.sin(a / Guards.JOY * math.pi * 2)) * 0.9
end

return Guards
