-- Проверка новой карты независимо от Док 7: luau tests/village.luau
local Level = require("../src/shared/LevelVillage")
local Config = require("../src/shared/Config")
local function distance(x, z, a, b)
	return math.sqrt((x-a)^2+(z-b)^2)
end
local parked = {}
local function clear(x,z)
	if math.abs(x)>98 or math.abs(z)>98 or Level.blocked(x,z,Config.Radius+1) then return false end
	for _, spot in parked do
		if distance(x,z,spot[1],spot[2]) < 6 then return false end
	end
	return true
end
local function reaches(sx, sz, gx, gz, range)
	local startX, startZ = math.floor(sx/2+0.5)*2, math.floor(sz/2+0.5)*2
	local queue, seen, head = {{startX,startZ}}, {}, 1
	seen[startX .. "," .. startZ] = true
	while head <= #queue do
		local pos = queue[head]
		head += 1
		if distance(pos[1],pos[2],gx,gz) < range then return true end
		for _, d in {{2,0},{-2,0},{0,2},{0,-2}} do
			local x,z = pos[1]+d[1],pos[2]+d[2]
			local key = x .. "," .. z
			if not seen[key] and clear(x,z) then
				seen[key] = true
				table.insert(queue,{x,z})
			end
		end
	end
	return false
end
assert(#Level.routes == 8, "Нужно восемь поездок")
assert(Level.blocked(11, 56, Config.Radius), "Река должна быть препятствием")
assert(not Level.blocked(0, 0, Config.Radius), "Мост должен быть проезжим")
local ids = {}
for i, r in Level.routes do
	assert(not ids[r.id] and #r.line>0 and #r.after>0, r.name .. ": диалог или ID")
	ids[r.id] = true
	assert(clear(r.sx,r.sz) and clear(r.gx,r.gz) and clear(r.cx,r.cz), r.name .. ": точка в препятствии")
	assert(Level.blocked(r.cx,r.cz,6), r.name .. ": бонус слишком далеко от препятствия")
	assert(distance(r.sx,r.sz,r.cx,r.cz)>15 and distance(r.cx,r.cz,r.gx,r.gz)>15, r.name .. ": бонус слишком близко")
	assert(reaches(r.sx,r.sz,r.cx,r.cz,Config.CellRadius), r.name .. ": недоступен бонус")
	assert(reaches(r.cx,r.cz,r.gx,r.gz,Config.GoalRadius), r.name .. ": недоступна доставка")
	table.insert(parked, {r.gx,r.gz})
	print("OK: " .. i .. " " .. r.name)
end
local mud, holes = 0, 0
for _, h in Level.hazards do
	local kind, factor = Level.terrainAt(h.x,h.z)
	if h.kind == "mud" then
		assert(kind == "mud" or kind == "pothole", "Грязь не замедляет")
		assert(factor < 0.6)
		mud += 1
	else
		assert(kind == "pothole" and factor <= 0.45, "Яма не замедляет")
		holes += 1
	end
end
assert(mud > 5 and holes > 5, "Недостаточно разбитых участков")
local _, roadFactor = Level.terrainAt(0,0)
assert(roadFactor == 1, "Сам мост должен быть проезжим")
print("OK: 8 маршрутов, бонусы, мост, река, " .. mud .. " грязных участков, " .. holes .. " ям")
