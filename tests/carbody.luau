-- Кузов: пружинит и успокаивается, грязь смывается, снег слетает. luau tests/carbody.luau
local Motion = require("../src/shared/CarMotion")
local Body = require("../src/shared/CarBody")
local dt = 1 / 60
local m, b = Motion.new(0, 0, 0), Body.new()
local low, high = 0, 0
local function go(time, ground, fall, crash)
	low, high = 0, 0
	for n = 1, math.round(time / dt) do
		Body.step(b, m, dt, ground, fall, crash and n == 1)
		assert(b.y == b.y and b.y >= Body.DOWN and b.y <= Body.UP, "кузов улетел")
		low, high = math.min(low, b.y), math.max(high, b.y)
	end
end
m.speed = 32
go(2, "asphalt") assert(high - low < 0.01, "на ровной дороге трясёт")
go(3, "gravel") assert(high - low > 0.03 and high - low < 0.4, "гравий " .. high - low)
go(0.5, "pothole") assert(low < -0.1, "яму не видно " .. low)
go(2, "asphalt") assert(math.abs(b.y) < 0.01, "не успокоился")
go(0.5, "asphalt", nil, true) assert(high > 0.1, "удар")
b.dirt = 0 go(3, "mud") assert(b.dirt > 0.6 and b.dirt <= 1, "грязь " .. b.dirt)
local shone = false
for _ = 1, 12 do go(1, "asphalt", "rain") shone = shone or b.shine > 0 end
assert(b.dirt == 0 and shone, "дождь не отмыл")
go(20, "asphalt", "snow") assert(b.snow > 0.95) m.speed = 50 go(0.5, "asphalt", "snow") assert(b.snow < 0.2, "снег не слетел")
m.roll = 0.2 go(1, "asphalt") assert(math.abs(b.parcel) > 0.3 and math.abs(b.parcel) <= Body.SLIDE)
m.pitch = 0.1 go(1, "asphalt") assert(b.smoke > 0.9)
for _ = 1, 500 do Body.step(b, m, 0.5, "gravel", nil, false) assert(math.abs(b.y) <= Body.UP) end
print("OK: кузов машины")
