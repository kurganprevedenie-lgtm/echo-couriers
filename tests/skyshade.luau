-- Тени с неба: что пролетает и плывёт. luau tests/skyshade.luau
local Level = require("../src/shared/Level") :: any
local SkyShade = require("../src/shared/SkyShade")
local function bright(c) return (c[1] + c[2] + c[3]) / 3 end
local guests = {}
for _, id in Level.ids do
	local s = SkyShade.maps[id]
	assert(s, id .. ": нет строки")
	assert(not guests[s.guest], id .. ": гость повторяется")
	guests[s.guest] = true
	assert(s.deep <= 0.45 and s.pale <= 0.13, id .. ": слишком густо, не видно дороги")
	-- пролетает весь путь, проходит близко к середине и пропадает
	for k = 1, 9 do
		local near, age = 1e9, 0
		while select(4, SkyShade.guest(s, k, age)) do
			local x, z, yaw = SkyShade.guest(s, k, age)
			assert(x == x and z == z and yaw == yaw)
			near = math.min(near, math.sqrt(x * x + z * z))
			age += 0.05
		end
		assert(near < 24, id .. ": гость пролетел мимо экрана")
		assert(age < SkyShade.EVERY - 4, id .. ": не успевает улететь")
		assert(not select(4, SkyShade.guest(s, k, -0.1)))
	end
	-- плывёт плавно: видимое не скачет
	for n = 1, SkyShade.DRIFTS do
		local x0, z0, a0 = SkyShade.drift(id, n, 0, 10, -20)
		for t = 0.1, 80, 0.1 do
			local x, z, a = SkyShade.drift(id, n, t, 10, -20)
			assert(math.abs(x - 10) <= SkyShade.WIDE + 1e-6 and math.abs(z + 20) <= SkyShade.WIDE + 1e-6 and a >= 0 and a <= 1)
			if a > 0.1 and a0 > 0.1 then
				assert(math.abs(x - x0) < 1 and math.abs(z - z0) < 1, id .. ": скачок")
			end
			x0, z0, a0 = x, z, a
		end
	end
end
-- «Деревня»: тёмное на дороге спутают с грязью
local v = SkyShade.maps.village
assert(bright(v.tone) > 180 and bright(v.light) > 180, "в деревне тени нельзя")
assert(SkyShade.power(v, 0) == 1 and SkyShade.power(v, 1) == 0 and SkyShade.power(SkyShade.maps.mine, 1) == 1)
SkyShade.now = { { x = 0, z = 0, r = 10, deep = 0.8 } }
assert(SkyShade.over(0, 0) == 0.8 and SkyShade.over(20, 0) == 0)
assert(SkyShade.land("garden", 100, 0, 0, 10) == 1 and SkyShade.land("garden", 100, 99, 0, 10) == 0)
assert(SkyShade.land("aul", 100, 0, 70, 9) == 1 and SkyShade.land("aul", 100, 0, -30, 9) == 0, "тень над пропастью")
print("skyshade OK")
