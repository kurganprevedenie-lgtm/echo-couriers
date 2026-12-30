-- Комната сундука: воздух, лампы, полка, вход камеры. luau tests/roomshow.luau
local Show = require("../src/shared/RoomShow")
local Pets = require("../src/shared/Pets")
for _, chest in Pets.chests do
	assert(Show.air[chest.id], "нет воздуха у сундука " .. chest.id)
	assert(#Show.shelf(chest.pets, {}, 10) <= Show.SHELF)
end
for _, pet in Pets.list do assert(Show.beams[pet.rarity], "нет лучей: " .. pet.rarity) end
assert(Show.beams.common < Show.beams.rare and Show.beams.rare < Show.beams.epic and Show.beams.epic < Show.beams.legendary)
assert(Show.lamp(1, 0) == 0 and Show.lamp(6, 3) == 1)
assert(Show.view(0, false) == Show.WIDE and Show.view(9, false) == Show.FOV and Show.view(0, true) == Show.FOV)
local last = 200
for i = 0, 30 do local v = Show.view(i / 20, false) assert(v <= last, "камера дёргается") last = v end
for i = 1, 60 do
	for t = 0, 40, 0.7 do
		for _, fall in { -1.7, 1.5 } do
			local x, y, z, size = Show.mote(i, t, fall)
			assert(math.abs(x) > 4 and math.abs(x) < 22 and y >= -1 and y <= 16 and z > 2 and size >= 0 and size <= 1, "пылинка не на месте")
		end
	end
end
local row = Show.shelf({ "a", "b", "c", "d" }, { c = 1 }, 3)
assert(#row == 3 and row[1].id == "c" and row[1].found and not row[2].found and row[2].x == 0)
assert(Show.jump(1, 0, 3) == 0 and Show.sky(0) == 0 and Show.sky(9, 5) == 1)
print("roomshow OK")
