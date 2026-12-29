-- Крен, колёса, занос и лицо машины: luau tests/motion.luau
local M = require("../src/shared/CarMotion")
local dt = 1 / 60
-- drive: секунды, скорость и поворот в секунду. Возвращает место, чтобы ехать дальше.
local m = M.new(0, 0, 0)
local x, z, yaw = 0, 0, 0
local function drive(time, speed, rate)
	for _ = 1, math.round(time / dt) do
		yaw += rate * dt
		x -= math.sin(yaw) * speed * dt
		z -= math.cos(yaw) * speed * dt
		M.step(m, x, z, yaw, dt)
	end
end
drive(0.1, 32, 0)
assert(m.pitch > 0, "на разгоне нос вверх")
drive(1, 32, 0)
assert(math.abs(m.roll) < 0.01 and math.abs(m.pitch) < 0.01 and not m.skid and math.abs(m.speed - 32) < 0.1)
assert(M.mood(m, 0) == "calm")
drive(0.08, 32, 2.6)
assert(not m.skid, "короткий поворот без следов")
drive(0.5, 32, 2.6)
assert(m.roll < -0.1 and m.roll >= -M.ROLL and m.steer > 0.3 and m.skid, "влево: кузов кренится вправо, колёса влево")
drive(0.6, 32, -2.6)
assert(m.roll > 0.1 and m.steer < -0.3)
drive(1, 32, 0)
assert(not m.skid)
for v = 31, 4, -1 do drive(dt, v, 0) end -- тормоз как в игре
assert(m.pitch < -0.1 and m.skid, "при торможении клюёт носом")
drive(1, 0, 0)
drive(0.2, 0, 7)
assert(M.mood(m, 0) == "joy" and math.abs(m.roll) < 0.02, "радуется на месте")
drive(0.5, 0, 0)
drive(1, 50, 0)
assert(M.mood(m, 0) == "thrill")
drive(1, 20, 0)
M.hits(m, 1, 10)
assert(M.mood(m, 10.5) == "scared" and M.mood(m, 12) == "calm")
M.hits(m, 0, 10.6)
assert(M.mood(m, 10.7) == "calm", "новая поездка без испуга")
M.step(m, x + 100, z, yaw, dt)
assert(m.speed == 0 and m.roll == 0, "перенос на старт не считается ездой")
M.step(m, x, z, yaw, 0)
assert(m.spin == m.spin)
-- Как ни дёргай, углы не выходят за предел.
for i = 1, 2000 do
	M.step(m, m.x + math.sin(i) * 3, m.z + math.cos(i * 1.7) * 3, m.yaw + math.sin(i * 0.3), if i % 7 == 0 then 0.1 else dt)
	assert(math.abs(m.roll) <= M.ROLL and math.abs(m.pitch) <= M.PITCH and math.abs(m.steer) <= 0.5)
end
print("OK: машина на вид")
