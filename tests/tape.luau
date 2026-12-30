-- Запись смены для друга: luau tests/tape.luau
local Tape = require("../src/shared/Tape")
local Level = require("../src/shared/Level")
local Recording = require("../src/shared/Recording")

-- Поездка по прямой от старта до двери, по пути крутит рулём.
local function trips(map)
	local list = {}
	for i, r in Level.routesOf(map) do
		local way = math.sqrt((r.gx - r.sx) ^ 2 + (r.gz - r.sz) ^ 2)
		local seconds, frames = math.max(way / 30, 2), {} -- в ауле первая поездка короткая
		for k = 0, math.floor(seconds * 20) do
			local p = k / 20 / seconds
			Recording.add(frames, k / 20, r.sx + (r.gx - r.sx) * p, r.sz + (r.gz - r.sz) * p, r.yaw + math.sin(p * 9) * 4)
		end
		Recording.add(frames, seconds + 0.001, r.gx, r.gz, r.yaw + math.sin(9) * 4)
		list[i] = frames
	end
	return list
end

local biggest = 0
for _, map in Level.ids do
	local real = trips(map)
	local data = assert(Tape.write(map, real), map)
	biggest = math.max(biggest, buffer.len(data))
	local back = assert(Tape.read(map, data), "своя запись не читается: " .. map)
	assert(#back == #real)
	for i, frames in real do
		assert(math.abs(Tape.length(back[i]) - Tape.length(frames)) < 0.011, "другое время")
		for t = 0, Tape.length(frames), 0.31 do
			local x, z, yaw = Recording.sample(frames, t)
			local bx, bz, byaw = Recording.sample(back[i], t)
			local turn = (byaw - yaw + math.pi) % (math.pi * 2) - math.pi
			assert(math.abs(x - bx) + math.abs(z - bz) < 0.6 and math.abs(turn) < 0.2, `{map} {i}: машина не там`)
		end
	end
end
assert(biggest < 8000, "запись слишком тяжёлая: " .. biggest)

-- Испорченное и чужое не проходит и не роняет сервер.
local good = Tape.write("dock", trips("dock"))
for _, bad in { "ерунда", 5, {}, buffer.create(0), buffer.create(2), buffer.create(50000) } do
	assert(Tape.read("dock", bad) == nil)
end
assert(Tape.read("dock", nil) == nil and Tape.read("нет", good) == nil and Tape.read("moscow", good) == nil)
math.randomseed(3)
local passed = 0
for _ = 1, 400 do
	local copy = buffer.create(buffer.len(good))
	buffer.copy(copy, 0, good)
	for _ = 1, 30 do buffer.writeu8(copy, math.random(0, buffer.len(copy) - 1), math.random(0, 255)) end
	passed += if Tape.read("dock", copy) then 1 else 0
end
assert(passed < 40, "мусор принимается: " .. passed)
local short = trips("dock") short[#short] = nil
assert(Tape.write("dock", short) == nil, "неполная смена")
local jump = trips("dock") for k = 30, 45 do jump[2][k].x += 60 end
assert(Tape.read("dock", Tape.write("dock", jump)) == nil, "телепорт")

local list = { { id = 1, time = 50, friend = false }, { id = 2, time = 90, friend = true }, { id = 3, time = 61, friend = false }, { id = 4, time = 70, friend = true } }
assert(Tape.choose(list, 60).id == 4 and Tape.choose(list, 0).id == 2, "сначала друзья")
assert(Tape.choose({ list[1], list[3] }, 60).id == 3 and Tape.choose({}, 60) == nil)
print("OK: запись для друга, самая большая " .. biggest .. " байт")
