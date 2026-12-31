-- Звери и птицы на карте (klarik9107): кто где живёт и как пугается машины. Без Roblox API, тест tests/wild.luau.
-- Модели и движения: src/client/WildView.client.luau. Звери не твёрдые и езде не мешают.
local Level = require("./Level") :: any
local Decor = require("./Decor")
local Waters = require("./Waters")
local Far = require("./Far")

export type Animal = { kind: string, x: number, y: number, z: number, yaw: number, reach: number, n: number }
export type Mood = { fear: number, hold: number }
local Wild = { ROOF = 5.2 }

Wild.maps = {
	dock = { "cat", "bird", "beetle", "bat" },
	moscow = { "cat", "dog", "bird", "squirrel", "bat" },
	garden = { "snail", "beetle", "ladybird", "squirrel", "bird", "bat", "cat", "deer" },
	abyss = { "snail", "crab", "cat" },
	village = { "cat", "dog", "bird", "ladybird", "squirrel", "bat", "deer" },
	kitchen = { "beetle", "ladybird", "snail", "cat" },
	attic = { "cat", "bat", "beetle", "ladybird" },
	mine = { "bat", "snail", "beetle", "cat" },
	aul = { "dog", "bird", "bat", "cat", "snail" },
	iceport = { "crab", "bird", "dog", "cat" },
	volcano = { "crab", "bird", "beetle", "snail", "bat" },
	airport = { "bird", "squirrel", "dog", "cat" },
	lunapark = { "cat", "bird", "dog", "beetle" },
} :: { [string]: { string } }

-- radius: с какого расстояния пугается, calm: сколько секунд успокаивается, need: сколько места в обе стороны, count: сколько на карту
Wild.kinds = {
	cat = { radius = 0, calm = 1, need = 0, count = 3 }, -- смелая: только смотрит
	dog = { radius = 0, calm = 1, need = 5, count = 2 }, -- не боится, бежит рядом
	bird = { radius = 11, calm = 5, need = 0, count = 5 },
	squirrel = { radius = 13, calm = 4, need = 3, count = 3 },
	crab = { radius = 10, calm = 3, need = 2.5, count = 5 },
	snail = { radius = 7, calm = 3, need = 1.5, count = 4 },
	beetle = { radius = 7, calm = 2, need = 1.5, count = 4 },
	ladybird = { radius = 7, calm = 4, need = 1.5, count = 4 },
	bat = { radius = 9, calm = 2, need = 0, count = 4 },
	deer = { radius = 34, calm = 5, need = 0, count = 3 },
} :: { [string]: { radius: number, calm: number, need: number, count: number } }

function Wild.mood(): Mood
	return { fear = 0, hold = 0 }
end
-- Общий страх: быстрая машина рядом пугает сразу, тихая только вплотную. Потом зверь выжидает и успокаивается.
function Wild.scare(m: Mood, kind: string, far: number, speed: number, dt: number): number
	local rule = Wild.kinds[kind]
	local radius = rule.radius * (if speed > 6 then 1 else 0.55)
	if far < radius then
		m.hold = rule.calm
	else
		m.hold = math.max(m.hold - dt, 0)
	end
	m.fear = if m.hold > 0 then math.min(m.fear + dt * 4, 1) else math.max(m.fear - dt * 0.7, 0)
	return m.fear
end

-- Собака бежит вдоль своего отрезка рядом с машиной. at: где она сейчас (-reach..reach), вернёт новое место.
function Wild.chase(a: Animal, at: number, carX: number, carZ: number, dt: number): (number, boolean)
	local dx, dz = carX - a.x, carZ - a.z
	local along = -dx * math.sin(a.yaw) - dz * math.cos(a.yaw)
	local near = dx * dx + dz * dz < (a.reach + 17) ^ 2
	local want = if near then math.clamp(along, -a.reach, a.reach) else 0
	local step = (if near then 17 else 4) * dt
	return at + math.clamp(want - at, -step, step), near
end

local function free(all: Decor.Known, taken: { Animal }, water: any, x: number, z: number, room: number): boolean
	if math.max(math.abs(x), math.abs(z)) > Level.size / 2 - 4 or Level.blocked(x, z, room) or Decor.moving(x, z) or Level.floating(x, z) then
		return false
	end
	if Level.id ~= "abyss" and #Waters.near(water, x, z, 2.5) > 0 then
		return false
	end
	for _, p in all.ways do
		if math.abs(p.x - x) < 4.6 and math.abs(p.z - z) < 4.6 and (p.x - x) ^ 2 + (p.z - z) ^ 2 < 21 then
			return false
		end
	end
	for _, list in { all.edges, all.walls } do
		for _, p in list do
			if math.abs(p.x - x) < 2.4 and math.abs(p.z - z) < 2.4 then
				return false
			end
		end
	end
	return true
end

function Wild.spots(all: Decor.Known, rest: (() -> ())?): { Animal }
	local id = Level.id
	local water = Waters.of(id)
	local list: { Animal } = {}
	local grow = math.clamp(Level.size / 204, 1, 1.6)
	for order, kind in Wild.maps[id] do
		local rule = Wild.kinds[kind]
		local count = math.floor(rule.count * grow + 0.5)
		local made = 0
		local function add(x: number, y: number, z: number, yaw: number, reach: number)
			made += 1
			table.insert(list, { kind = kind, x = x, y = y, z = z, yaw = yaw, reach = reach, n = made })
		end
		if kind == "cat" or kind == "bat" then -- на крышах будок и над ними
			for i, s in all.walls do
				if s.nook and made < count and (kind == "bat" or i % 2 == 1 or #all.walls < 14) then
					add(s.x, if kind == "cat" then Wild.ROOF else 9.5, s.z, s.yaw, 0)
				end
			end
		elseif kind == "deer" then -- за северным краем, у леса
			local ground = Far.maps[id].ground
			for n = 1, count do
				add((n / (count + 1) - 0.5) * Level.size * 0.8 + 9, ground, -Level.size / 2 - 22 - n % 2 * 5, n * 1.9, 0)
			end
		else
			local step = math.max(#all.ways // 160, 1)
			local gap = if kind == "bird" then 30 else 22
			for i = 5 + order * 3, #all.ways, step do
				if made >= count then
					break
				end
				local p = all.ways[i]
				if rest and i // step % 20 == 0 then
					rest()
				end
				for _, side in { 1, -1 } do
					local out = if kind == "bird" then 0 elseif kind == "dog" then 6.2 else 7.4 + i % 3
					local x, z = p.x + math.cos(p.yaw) * out * side, p.z - math.sin(p.yaw) * out * side
					local apart = made < count
					for _, a in list do
						if (a.x - x) ^ 2 + (a.z - z) ^ 2 < (if a.kind == kind then gap * gap else 49) then
							apart = false
						end
					end
					if not apart then
						continue
					end
					if kind == "bird" then
						if not Level.blocked(x, z, 3) then
							local clear = true
							for _, r in Level.routes do
								if (r.sx - x) ^ 2 + (r.sz - z) ^ 2 < 120 or (r.cx - x) ^ 2 + (r.cz - z) ^ 2 < 90 then
									clear = false
								end
							end
							if clear then
								add(x, 0, z, p.yaw, 0)
							end
						end
						continue
					end
					-- Сколько свободного места вдоль дороги в обе стороны
					local reach, most = 0, if kind == "dog" then 9 else rule.need + 1.5
					for far = 0, most, 0.75 do
						local dx, dz = math.sin(p.yaw) * far, math.cos(p.yaw) * far
						if not free(all, list, water, x + dx, z + dz, 1.2) or not free(all, list, water, x - dx, z - dz, 1.2) then
							break
						end
						reach = far
					end
					if reach >= rule.need then
						add(x, 0, z, p.yaw, reach)
					end
				end
			end
		end
	end
	return list
end

return Wild
