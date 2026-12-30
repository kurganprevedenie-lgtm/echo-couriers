-- Запуск из папки проекта: luau tests/mine.luau
-- «Шахта самоцветов»: все маршруты проходимы, кружки на месте, у каждого персонажа своя езда.
-- Целую смену с водителем проверит tests/logic.luau, когда карту подключат в Level.luau (maps/mine/README.md).
local Mine = require("../src/shared/Mine")
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")
local Riders = require("../src/shared/Riders")

Level.walls, Level.curves, Level.rim = Mine.walls, Mine.curves, nil
local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

local ids = {}
for index, r in Mine.routes do
	assert(not ids[r.id], r.id .. ": id повторяется")
	ids[r.id] = true
	assert(Riders.has(r.id), r.name .. ": нет в Riders.luau")
	assert(r.line ~= "" and r.after ~= "", r.name .. ": нет фраз")
	assert(not Level.blocked(r.sx, r.sz, Config.Radius), r.name .. ": старт в стене")
	assert(not Level.blocked(r.cx, r.cz, Config.Radius + 1) and Level.blocked(r.cx, r.cz, 6), r.name .. ": кружок должен быть у стены, но не в ней")

	-- Поиск в ширину по сетке: от старта до цели и до кружка. Прежние роботы стоят там, где закончили.
	local seen, queue, head, goal, cell = {}, { { r.sx, r.sz } }, 1, false, false
	while head <= #queue and not (goal and cell) do
		local x, z = queue[head][1], queue[head][2]
		head += 1
		goal = goal or far(x, z, r.gx, r.gz) < Config.GoalRadius
		cell = cell or far(x, z, r.cx, r.cz) < Config.CellRadius
		for _, d in { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } } do
			local nx, nz = x + d[1], z + d[2]
			local key = nx .. "," .. nz
			local free = not seen[key] and not Level.blocked(nx, nz, Config.Radius)
			for n = 1, index - 1 do
				free = free and far(nx, nz, Mine.routes[n].gx, Mine.routes[n].gz) > 5
			end
			if free then
				seen[key] = true
				table.insert(queue, { nx, nz })
			end
		end
	end
	assert(goal, r.name .. ": до цели не доехать")
	assert(cell, r.name .. ": до кружка не доехать")
end
assert(#Mine.routes == 8, "на карте восемь доставок")
print("mine OK: восемь маршрутов")
