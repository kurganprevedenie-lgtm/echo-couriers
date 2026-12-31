-- Сцена после доставки: камера не рвётся, на крупном плане лицо, на фото все помещаются. luau tests/sceneshow.luau
local Level = require("../src/shared/Level")
local Scene = require("../src/shared/SceneShow")
local faces = {}
for style = 1, Scene.FLIGHTS do
	for _, tall in { 3.5, 6 } do
		local was
		for t = 0, 6, 1 / 60 do
			local side, up, far, look = Scene.camera(style, t, tall)
			assert(far > 5.5 and far < 24 and up > 1 and up < 13, `облёт {style}: камера не на месте {far} {up}`)
			if was then
				assert(math.abs(side - was[1]) + math.abs(up - was[2]) + math.abs(far - was[3]) < 0.75, `облёт {style}: рывок на {t}`)
			end
			was = { side, up, far }
			if t > 0.4 and t < 0.42 then faces[style] = side + up * 3 end
			if t > Scene.JOY and t < Scene.JOYEND then
				assert(far < tall * 1.05 + 4 and look > tall * 0.6, "не крупный план")
			end
		end
		assert(math.abs(was[1]) < 0.01 and was[3] > 17, "фото криво")
	end
end
assert(math.abs(faces[1] - faces[2]) > 2 and math.abs(faces[2] - faces[3]) > 2, "облёты похожи")
for i = 1, Scene.GUESTS do
	local x, z = Scene.guest(i, 6)
	local side = 17.5 + z
	assert(math.abs(x) + 1.4 < side * 0.7, "сосед не влез в кадр") -- 0,7: половина узкого экрана при угле 70
	assert(math.sqrt(x * x + z * z) > 3.5, "сосед внутри персонажа")
	assert(math.abs((Scene.guest(i, 0))) > 6, "сосед закрывает танец")
end
assert(Scene.lid(1) == 0 and math.abs(Scene.lid(4) - 1) < 0.01)
for t = 0, 6, 0.05 do assert(Scene.lid(t) < 1.75) end
local kinds = {}
for _, id in Level.ids do
	for _, who in Level.peopleOf(id) do
		for t = 0, 6, 0.1 do
			local up, _, lean, size = Scene.toy(who.id, t)
			assert(up > -0.3 and up < 1 and math.abs(lean) <= 0.3 and size > 0.9)
		end
		local up, spin, lean = Scene.toy(who.id, 4.13)
		kinds[if spin > 2 then 1 elseif lean ~= 0 then 2 else 3] = up
	end
end
assert(kinds[1] and kinds[2] and kinds[3], "содержимое играет одинаково")
for i = 1, 30 do
	assert(Scene.confetti(i, 1, false) == nil)
	local x, y = Scene.confetti(i, 5, i % 2 == 0)
	assert(x and y > 0.2 and y < 9.5)
end
print("OK: сцена")
