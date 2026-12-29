-- Запуск из папки проекта: luau tests/logic.luau
local Recording = require("../src/shared/Recording")
local Level = require("../src/shared/Level")
local Config = require("../src/shared/Config")

local function near(a, b)
	assert(math.abs(a - b) < 1e-6, `{a} ~= {b}`)
end

local f = {}
Recording.add(f, 0, 0, 0, 3)
Recording.add(f, 1, 10, 20, -3)
Recording.add(f, 2, 20, 20, -3)
local x, z, yaw = Recording.sample(f, 0.5)
near(x, 5)
near(z, 10)
near(yaw, math.pi) -- поворот по короткой дуге
near((Recording.sample(f, -1)), 0)
near((Recording.sample(f, 1)), 10)
near((Recording.sample(f, 99)), 20)

-- Каждый маршрут должен быть проходимым (поиск в ширину по сетке).
for _, r in Level.routes do
	assert(not Level.blocked(r.sx, r.sz, Config.Radius), r.name .. ": старт в стене")
	local seen, queue, head, found = {}, { { r.sx, r.sz } }, 1, false
	while head <= #queue and not found do
		local cx, cz = queue[head][1], queue[head][2]
		head += 1
		found = math.sqrt((cx - r.gx) ^ 2 + (cz - r.gz) ^ 2) < Config.GoalRadius
		for _, d in { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } } do
			local nx, nz = cx + d[1], cz + d[2]
			local key = nx .. "," .. nz
			if not seen[key] and not Level.blocked(nx, nz, Config.Radius) then
				seen[key] = true
				table.insert(queue, { nx, nz })
			end
		end
	end
	assert(found, r.name .. ": до цели не доехать")
end
print("OK: запись и маршруты")
