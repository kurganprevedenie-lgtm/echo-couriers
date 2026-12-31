-- Водитель: реагирует на рывок, удар, привет и усталость, руки не выворачиваются. luau tests/drivermood.luau
local Mood = require("../src/shared/DriverMood")
local dt = 1 / 60
local function go(m, look, time)
	local p
	for _ = 1, math.round(time / dt) do
		p = Mood.step(m, look, dt)
		for name, v in p :: any do
			assert(v == v and math.abs(v) <= 5, name .. " " .. v)
		end
		assert(p.armL >= -0.1 and p.armL <= 2.6 and p.armR >= -0.1 and p.armR <= 5 and math.abs(p.nod) < 0.7 and p.mouth >= 0 and p.mouth <= 1)
	end
	return p
end
local function look(o)
	local l = { speed = 0, steer = 0, dash = false, fall = nil, hello = false, part = 0 }
	for k, v in o do (l :: any)[k] = v end
	return l
end
local m = Mood.new()
local p = go(m, look({}), 3) assert(math.abs(p.armR) < 0.01 and math.abs(p.nod) < 0.01, "просто стоит")
p = go(m, look({ speed = 50, dash = true }), 0.6) assert(p.armR > 1.8 and p.armL < 0.3, "не держит шапку")
Mood.crash(m) p = go(m, look({ speed = 5 }), 0.4) assert(p.armL > 1.5 and p.armR > 1.5 and p.mouth > 0.7, "не схватился за голову")
p = go(m, look({ speed = 20 }), 1.5) assert(p.armL < 0.2, "долго держится за голову")
Mood.joy(m) p = go(m, look({ speed = 20 }), 0.5) assert(p.armL > 1.7, "не радуется")
p = go(m, look({ speed = 20, hello = true }), 1.5) assert(p.armR > 1.8 and p.armL < 0.2, "не машет")
go(m, look({ speed = 25 }), 5) assert(m.song > 0.9, "не поёт") go(m, look({ speed = 25, steer = 0.3 }), 2) assert(m.song < 0.1)
go(m, look({ part = 0.9 }), 5) assert(m.tired > 0.9, "не устал") go(m, look({ part = 0.2 }), 3) assert(m.tired < 0.1)
print("OK: водитель")
