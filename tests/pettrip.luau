-- Занятия питомцев у машины. luau tests/pettrip.luau
local Trip = require("../src/shared/PetTrip")
local function look(more)
	local l = { rain = false, snow = false, dark = 0, speed = 0, house = 99, friend = 99, lamp = 99, card = 99, i = 1 }
	for k, v in more do l[k] = v end
	return l
end
local function after(s, more, seconds)
	local kind
	for _ = 1, math.ceil(seconds * 30) do kind = Trip.step(s, look(more), 1 / 30) end
	return kind
end
assert(after(Trip.new(), { speed = 20 }, 2) == "run")
local s = Trip.new()
assert(after(s, { rain = true, speed = 20 }, 4) == "run" and s.wet > 0.8, "не промок")
assert(after(s, { rain = true }, 1) == "hide", "не спрятался")
assert(after(s, {}, 0.3) == "shake", "не отряхнулся")
assert(after(s, {}, 1.2) ~= "shake" and s.wet == 0, "мокрый навсегда")
assert(after(Trip.new(), { dark = 0.7 }, 3) == "moth")
assert(after(Trip.new(), { dark = 0.7, lamp = 8 }, 11) == "lamp")
assert(after(Trip.new(), { friend = 6 }, 2) == "play" and after(Trip.new(), { friend = 6, i = 2 }, 2) == "stay")
assert(after(Trip.new(), { card = 12 }, 2) == "hint")
local h = Trip.new()
assert(after(h, { house = 5, speed = 20 }, 1) == "cheer", "не рад дому")
assert(after(h, { house = 5, speed = 20 }, 3) == "run", "радуется вечно")
after(h, { house = 60, speed = 20 }, 1)
assert(after(h, { house = 5, speed = 20 }, 1) == "cheer", "второй дом не заметил")
for i = 1, 2 do
	for t = 0, 9, 0.1 do
		local x, ahead = Trip.spot("hide", i, t)
		assert(math.abs(x) < 1.5 and math.abs(ahead) < 2, "торчит из-под машины")
		x, ahead = Trip.spot("moth", i, t)
		assert(ahead > 4 and ahead < 8 and math.abs(x) < 4)
	end
end
print("OK: питомцы в дороге")
