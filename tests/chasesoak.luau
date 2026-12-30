-- Долгий прогон дронов «Облавы»: 16 погонь по две минуты со случайной ездой, предметами и рывками времени.
-- Запуск: luau -O2 --codegen tests/chasesoak.luau
local Chase = require("../src/shared/Chase")
local Drones = require("../src/shared/ChaseDrones")
local cells = Chase.cells()
local steps = 0
for seed = 1, 16 do
	local dice = seed * 7919
	local function roll(): number
		dice = dice * 48271 % 2147483647
		return dice / 2147483647
	end
	local pack = Drones.new(roll)
	for _ = 1, 4 + seed % 9 do
		Drones.add(pack)
	end
	if seed % 3 == 0 then
		Drones.add(pack, "boss")
	end
	local at = cells[math.floor(roll() * #cells) + 1]
	local x, z = Chase.world(at[1], at[2])
	local view = { x = x, z = z, yaw = 0, alert = 1, power = 1, hidden = false } :: any
	for tick = 1, 2400 do
		if tick % 7 == 0 then -- робот едет в соседнюю клетку
			local near = Chase.neighbors(at[1], at[2])
			at = near[math.floor(roll() * #near) + 1]
			view.x, view.z = Chase.world(at[1], at[2])
		end
		if tick % 200 == 0 then
			view.alert = 1 + math.floor(roll() * 5)
			view.hidden, view.freeze, view.jammer, view.marked, view.alarm = roll() < 0.2, roll() < 0.1, roll() < 0.2, roll() < 0.2, roll() < 0.1
			local far = cells[math.floor(roll() * #cells) + 1]
			view.decoy = if roll() < 0.3 then { Chase.world(far[1], far[2]) } else nil
			local d = pack.drones[math.floor(roll() * #pack.drones) + 1]
			if roll() < 0.5 then
				Drones.stun(d)
			else
				Drones.sendHome(d, roll() * 3)
			end
		end
		local dt = if tick % 97 == 0 then 0.1 else 0.05
		local before = {}
		for _, d in pack.drones do
			before[d] = { d.x, d.z, d.wait }
		end
		Drones.step(pack, dt, view)
		steps += 1
		for n, d in pack.drones do
			local where = `погоня {seed}, шаг {tick}, {d.kind.name}`
			assert(d.x == d.x and d.z == d.z and d.yaw == d.yaw, where .. ": потерялся")
			local i, j = Chase.cell(d.x, d.z)
			assert(d.kind.flies or Chase.open(i % Chase.N, j), where .. ": въехал в стену")
			local was = before[d]
			local gone = math.abs(d.x - was[1])
			gone = math.min(gone, math.abs(gone - Chase.N * Chase.CELL)) + math.abs(d.z - was[2]) -- боковой туннель
			assert(gone <= Drones.LIMIT * dt * 1.5 + 0.01, `{where}: прыгнул на {gone}`)
			if was[3] > dt then
				assert(gone < 0.01, where .. ": поехал раньше времени")
			end
		end
	end
	assert(#pack.puddles <= Drones.PUDDLES and #pack.path <= 81, "память дронов не растёт")
end
print("OK: шагов", steps)
