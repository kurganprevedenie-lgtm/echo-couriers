-- Модели далей (FarView.client.luau): что видно за краем карты. Низ модели на y = 0, перед смотрит на +Z, то есть на камеру.
-- Модель возвращает точки вращения групп: spin крутится вокруг Z, turn вокруг Y, sway качается, bob поднимается и опускается.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Flora = require(Shared:WaitForChild("Flora"))
local Forge = require(script.Parent:WaitForChild("MeshForge"))
local M, V = Enum.Material, Vector3.new
local rgb, turn = Color3.fromRGB, CFrame.Angles
local sin, cos, pi = math.sin, math.cos, math.pi
local WHITE, INK, GOLD, WOOD = rgb(250, 251, 255), rgb(42, 46, 70), rgb(255, 208, 92), rgb(154, 106, 68)
local RED, SNOW, STONE, LIT = rgb(232, 88, 80), rgb(240, 247, 255), rgb(120, 118, 132), rgb(255, 224, 140)
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local MODELS: { [string]: (k: any, n: number) -> { [string]: Vector3 }? } = {}
-- Дальние деревья: шарики и палочки группы wood потом сменит настоящее дерево (FarModels.grow).
type Tree = { species: string, at: Vector3, high: number, wide: number, color: Color3 }
local trees: { Tree } = {}
local function tree(k, species: string, x: number, y: number, z: number, high: number, wide: number, color: Color3)
	k.g("wood")
	table.insert(trees, { species = species, at = V(x, y, z), high = high, wide = wide, color = color })
end
-- Окна рядами на стене, смотрящей на камеру: горят не все.
local function windows(k, x, y, z, across, rows, stepX, stepY, size, n)
	for r = 0, rows - 1 do
		for c = 0, across - 1 do
			if (r * 7 + c * 3 + n) % 5 ~= 0 then
				k.box(x + (c - (across - 1) / 2) * stepX, y + r * stepY, z, size, size * 1.2, 0.3, if (r + c * 2 + n) % 4 == 0 then rgb(150, 215, 255) else LIT, nil, M.Neon)
			end
		end
	end
end
local function steam(k, x, y, z, size, color, rate) -- дым из невидимой точки
	local p = k.box(x, y, z, 0.4, 0.4, 0.4, color, nil, nil, 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate = SMOKE, ColorSequence.new(color), rate
	e.Size, e.Transparency = NumberSequence.new(size, size * 2.6), NumberSequence.new(0.45, 1)
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(3, 5), NumberRange.new(3, 5), Vector2.new(10, 10)
	e.Parent = p
end

-- «Док 7»
function MODELS.station(k, n)
	local c = ({ rgb(110, 128, 190), rgb(150, 120, 190), rgb(96, 150, 170) })[n % 3 + 1]
	k.up(0, 9, 0, 14, 4, c)
	k.egg(0, 16.5, 0, 6, 5, 6, c:Lerp(WHITE, 0.3))
	k.up(0, 19.8, 0, 3, 0.4, WHITE)
	k.egg(0, 21.5, 0, 1, 1, 1, RED, nil, M.Neon)
	k.g("turn")
	for j = 0, 9 do
		local a = j / 10 * pi * 2
		k.box(cos(a) * 9, 9, sin(a) * 9, 2.6, 2.4 + j % 2 * 0.12, 6.2, if j % 2 == 0 then c else c:Lerp(WHITE, 0.4), turn(0, -a, 0))
		k.box(cos(a) * 10.4, 9.2, sin(a) * 10.4, 0.2, 0.8, 3.4, if j % 3 == 0 then rgb(130, 230, 255) else LIT, turn(0, -a, 0), M.Neon)
	end
	for j = 0, 3 do local a = j * pi / 2 k.box(cos(a) * 5, 9, sin(a) * 5, 7, 0.8, 0.8, WHITE, turn(0, -a, 0)) end
	return { turn = V(0, 9, 0) }
end
function MODELS.nebula(k, n)
	local a, b = if n % 2 == 0 then rgb(120, 90, 220) else rgb(70, 130, 220), rgb(230, 110, 190)
	for j = 0, 6 do
		k.egg((j - 3) * 4.2, sin(j * 1.9) * 2, cos(j * 2.3) * 4, 12 - math.abs(j - 3) * 1.6, 3, 9 - math.abs(j - 3), a:Lerp(b, j / 6), turn(0, j * 0.5, 0), M.Neon, 0.86)
	end
	for j = 0, 13 do k.egg(sin(j * 2.4) * 13, 2.5 + j % 3, cos(j * 3.7) * 6, 0.5 + j % 3 * 0.2, 0.5 + j % 3 * 0.2, 0.5, WHITE, nil, M.Neon) end
	return nil
end
function MODELS.tug(k) -- буксир с ящиком на тросе
	k.egg(0, 0, 0, 6, 3, 3.4, rgb(255, 160, 70))
	k.egg(1.4, 1.1, 0, 2.6, 1.8, 2.4, rgb(140, 225, 255))
	k.tube(-3, 0, 0, 1, 1.8, 1.8, rgb(120, 225, 255), nil, M.Neon)
	k.box(-5.4, 0, 0, 3.6, 0.15, 0.15, WHITE)
	k.g("sway")
	k.box(-8.4, 0, 0, 2.8, 2.6, 2.6, rgb(86, 200, 190))
	k.box(-8.4, 0, 0, 2.9, 0.5, 2.7, GOLD)
	return { sway = V(-7, 0, 0) }
end
function MODELS.beacon(k)
	k.up(0, 5, 0, 10, 0.5, WHITE)
	k.egg(0, 10.4, 0, 1.4, 1.4, 1.4, rgb(110, 240, 220), nil, M.Neon)
	k.up(0, 0, 0, 1, 2.6, INK)
	k.g("turn") k.box(1.4, 8.4, 0, 2.2, 0.8, 0.12, rgb(110, 170, 255))  k.box(-1.4, 8.4, 0, 2.2, 0.8, 0.12, rgb(110, 170, 255))
	return { turn = V(0, 8.4, 0) }
end

-- «Москва»
function MODELS.tower(k, n) -- высотка со шпилем
	local c = rgb(226, 206, 178)
	k.box(0, 6, 0, 17, 12, 9, c)
	k.box(0, 17, 0, 10, 12, 8, c:Lerp(WHITE, 0.12))
	k.box(0, 27, 0, 6, 9, 6, c)
	k.both(function(s) k.box(s * 7.4, 13.5, 0, 2.4, 4, 5, c) k.wedge(s * 7.4, 16.4, 0, 2.4, 2, 5, rgb(120, 150, 130)) end)
	k.up(0, 32.6, 0, 2.6, 4, rgb(120, 150, 130))
	k.up(0, 38, 0, 9, 0.6, GOLD)
	k.egg(0, 42.8, 0, 1.6, 1.6, 0.6, rgb(255, 90, 90), nil, M.Neon)
	windows(k, 0, 3, 4.6, 6, 3, 2.6, 3, 1.1, n)
	windows(k, 0, 13.4, 4.1, 4, 3, 2.1, 3, 1, n + 1)
	windows(k, 0, 24.6, 3.1, 2, 2, 2.2, 3, 0.9, n)
	return nil
end
function MODELS.block(k, n) -- жилые дома
	local c = ({ rgb(206, 178, 186), rgb(184, 194, 212), rgb(222, 198, 160) })[n % 3 + 1]
	k.box(-3.6, 8, 0, 7, 16, 6, c)
	k.box(4, 5.4, 0.6, 7, 10.8, 6, c:Lerp(WHITE, 0.25))
	k.box(-3.6, 16.3, 0, 7.4, 0.6, 6.4, INK)
	k.box(4, 11.1, 0.6, 7.4, 0.6, 6.4, INK)
	windows(k, -3.6, 3, 3.1, 3, 4, 2.1, 3.3, 1.2, n)
	windows(k, 4, 2.6, 3.7, 3, 3, 2.1, 3, 1.1, n + 2)
	return nil
end
function MODELS.chimney(k)
	k.up(0, 10, 0, 20, 3.4, rgb(214, 128, 104))
	k.up(0, 15, 0, 2, 3.6, WHITE)
	k.up(0, 19, 0, 2, 3.6, WHITE)
	k.box(3, 2, 0, 5, 4, 5, rgb(176, 120, 110))
	steam(k, 0, 20.5, 0, 3, rgb(255, 226, 214), 3)
	return nil
end

-- «Сад» и «Деревня»
function MODELS.hill(k, n)
	local c = ({ rgb(120, 190, 96), rgb(98, 172, 92), rgb(146, 204, 104) })[n % 3 + 1]
	k.egg(0, 0, 0, 30, 15, 20, c)
	k.egg(-8, 0, 4, 16, 8, 12, c:Lerp(WHITE, 0.12))
	for j = 0, 4 do -- деревца на гребне
		local x = (j - 2) * 4.4
		local y = 7.2 * math.sqrt(math.max(1 - (x / 15) ^ 2, 0))
		tree(k, if j % 2 == 0 then "apple" else "oak", x, y - 0.3, 0, 4.9, 3.4, if j % 2 == 0 then rgb(236, 150, 180) else rgb(104, 142, 66))
		k.up(x, y + 0.8, 0, 2, 0.5, WOOD)
		k.egg(x, y + 2.8, 0, 2.6, 3, 2.6, if j % 2 == 0 then rgb(236, 140, 170) else rgb(72, 148, 84))
		k.g("body")
	end
	for j = 0, 2 do k.box((j - 1) * 3, 4.4 - math.abs(j - 1), 8.2, 0.8, 0.6, 3.4, rgb(226, 206, 160), turn(-0.6, 0, 0)) end
	return nil
end
function MODELS.greenhouse(k)
	k.box(0, 0.6, 0, 16, 1.2, 9, WHITE)
	k.box(0, 3.4, 0, 15, 4.6, 8, rgb(190, 240, 235), nil, nil, 0.5)
	k.tube(0, 5.6, 0, 15, 8, 8, rgb(190, 240, 235), nil, nil, 0.5)
	for j = -2, 2 do k.box(j * 3.7, 3.4, 4.05, 0.3, 4.6, 0.3, WHITE) k.box(j * 3.7, 8.2, 2.9, 0.3, 0.3, 5, WHITE, turn(0.75, 0, 0)) end
	for j = -3, 3 do k.egg(j * 2, 2.6 + j % 2, 0, 1.6, 2.4, 1.6, ({ RED, GOLD, rgb(150, 90, 200), rgb(90, 180, 90) })[j % 4 + 1]) end
	return nil
end
function MODELS.pump(k) -- ветряк на ножках
	k.both(function(s) k.box(s * 1, 5, 0, 0.35, 10.4, 0.35, WOOD, turn(0, 0, s * 0.14)) end)
	for y = 2, 8, 3 do k.box(0, y, 0, 2.6 - y * 0.2, 0.3, 0.3, WOOD) end
	k.box(0, 10.4, -1.6, 0.2, 1.6, 2.4, RED)
	k.g("spin")
	for j = 0, 7 do local a = j * pi / 4 k.box(-sin(a) * 2.2, 10.4 + cos(a) * 2.2, 0.6, 1, 3, 0.2, if j % 2 == 0 then WHITE else rgb(120, 200, 230), turn(0, 0.3, a)) end
	k.egg(0, 10.4, 0.8, 1, 1, 0.8, GOLD)
	return { spin = V(0, 10.4, 0.6) }
end
function MODELS.mill(k)
	k.up(0, 5, 0, 10, 6, WHITE)
	k.up(0, 1, 0, 2, 7, STONE)
	k.egg(0, 10.2, 0, 7, 5, 7, rgb(196, 90, 70))
	k.box(0, 2.6, 3.1, 1.8, 3.2, 0.4, WOOD)
	k.egg(0, 6.6, 3, 1.3, 1.3, 0.4, LIT, nil, M.Neon)
	k.g("spin")
	for j = 0, 3 do
		local a = j * pi / 2 + 0.4
		k.box(-sin(a) * 3.6, 10 + cos(a) * 3.6, 4.2, 0.35, 7, 0.3, WOOD, turn(0, 0, a))
		k.box(-sin(a) * 4.2 + cos(a) * 0.9, 10 + cos(a) * 4.2 + sin(a) * 0.9, 4.2, 1.6, 5.4, 0.15, rgb(250, 236, 205), turn(0, 0, a))
	end
	k.egg(0, 10, 4.5, 1.2, 1.2, 0.8, GOLD)
	return { spin = V(0, 10, 4.2) }
end
function MODELS.grove(k, n)
	for j = 0, 7 do
		local x, z = sin(j * 2.4 + n) * 6.6, cos(j * 2.4 + n) * 4.6
		local h = 5 + (j * 3 + n) % 4
		tree(k, if j % 3 == 0 then "spruce" elseif j % 3 == 1 then "birch" else "oak", x, 0, z, h * 1.2, if j % 3 == 0 then 4 else 4.6, if j % 3 == 0 then rgb(70, 104, 66) else ({ rgb(108, 148, 66), rgb(138, 164, 72), rgb(220, 164, 70) })[(j + n) % 3 + 1])
		if j % 3 == 0 then
			for l = 0, 2 do k.egg(x, h * (0.35 + l * 0.28), z, 4.4 - l * 1.1, h * 0.45, 4.4 - l * 1.1, rgb(44, 116 + l * 14, 84)) end
		else
			k.up(x, h * 0.25, z, h * 0.5, 0.6, if j % 3 == 1 then SNOW else WOOD)
			k.egg(x, h * 0.75, z, 4, h * 0.8, 4, ({ rgb(94, 164, 76), rgb(126, 184, 82), rgb(232, 170, 70) })[(j + n) % 3 + 1])
		end
	end
	k.g("body")
	return nil
end
function MODELS.chapel(k) -- часовня с колокольней
	k.box(1, 3, 0, 7, 6, 6, WHITE)
	k.both(function(s) k.box(1, 7, s * 1.7, 7.6, 0.5, 4.6, rgb(74, 130, 110), turn(s * 0.72, 0, 0)) end)
	k.box(-4, 5, 0, 3.4, 10, 3.4, WHITE)
	k.egg(-4, 11.4, 0, 3.6, 4.4, 3.6, rgb(80, 150, 220))
	k.up(-4, 14, 0, 2, 0.3, GOLD)
	k.egg(-4, 8.2, 1.8, 1.2, 1.5, 0.6, GOLD)
	windows(k, 1.4, 3, 3.1, 3, 1, 2, 1, 1.1, 1)
	return nil
end
function MODELS.steamer(k) -- речной пароход с гребным колесом
	k.g("bob")
	k.egg(0, 0.8, 0, 16, 3, 5, WHITE)
	k.box(-0.6, 2.6, 0, 11, 2, 3.8, rgb(250, 236, 205))
	k.box(-0.2, 4.6, 0, 7, 1.8, 3.2, WHITE)
	k.box(-0.6, 3.7, 0, 12, 0.3, 4.6, RED)
	windows(k, -0.6, 2.7, 2, 5, 1, 2, 1, 1, 2)
	for j = 0, 1 do k.up(1.4 - j * 2.4, 7, 0, 3.4, 1, INK) k.up(1.4 - j * 2.4, 7.8, 0, 0.7, 1.1, RED) end
	steam(k, 0.2, 9, 0, 1.6, WHITE, 4)
	k.g("spin")
	for j = 0, 5 do k.box(-6.6, 1.6, 0, 0.4, 4.6, 4.2, RED, turn(0, 0, j * pi / 6)) end
	return { spin = V(-6.6, 1.6, 0) }
end

-- «Abyss 8»
function MODELS.ruin(k, n)
	local c = rgb(86, 142, 150)
	for j = 0, 4 do
		local x, h = (j - 2) * 3.4, ({ 9, 11, 11, 6, 10 })[(j + n) % 5 + 1]
		k.up(x, h / 2, 0, h, 1.8, c)
		k.box(x, h, 0, 2.6, 0.7, 2.6, c:Lerp(WHITE, 0.25))
		k.box(x, 0.3, 0, 2.8, 0.7, 2.8, c:Lerp(INK, 0.2))
	end
	k.box(-1.8, 12, 0, 8, 1.4, 2.8, c:Lerp(WHITE, 0.15), turn(0, 0, 0.06))
	k.egg(3.6, 0.7, 4, 3, 3, 3, c) -- голова статуи
	k.both(function(s) k.egg(3.6 + s * 0.6, 1.1, 5.3, 0.5, 0.5, 0.3, rgb(120, 255, 225), nil, M.Neon) end)
	for j = 0, 3 do k.egg(-5 + j * 3.2, 2 + j % 2, 1.2, 0.9, 0.9, 0.9, rgb(120, 255, 225), nil, M.Neon) end
	return nil
end
function MODELS.vent(k) -- горячий источник
	for j = 0, 2 do
		local x, h = (j - 1) * 2.4, 4 + j % 2 * 3
		k.up(x, h / 2, 0, h, 2.2, rgb(74, 66, 92))
		k.up(x, h, 0, 0.5, 1.6, rgb(255, 140, 70), M.Neon)
	end
	steam(k, 0, 7.6, 0, 1.8, rgb(150, 220, 230), 5)
	for j = 0, 4 do k.tube(sin(j * 1.3) * 3.4, 1, cos(j * 1.3) * 2.6, 2, 0.4, 0.4, rgb(255, 120, 130), turn(0, 0, pi / 2 + sin(j) * 0.3)) end
	return nil
end
function MODELS.whale(k)
	local c = rgb(76, 116, 190)
	k.egg(0, 2, 0, 13, 6, 6.4, c)
	k.egg(1.4, 0.9, 0, 10, 4, 5.6, rgb(206, 226, 246))
	k.both(function(s)
		k.egg(4.8, 2.4, s * 2.3, 0.7, 0.8, 0.5, WHITE)
		k.egg(5, 2.4, s * 2.5, 0.4, 0.5, 0.3, INK)
		k.egg(1, 0.4, s * 3.8, 2.4, 0.5, 3, c)
	end)
	k.g("sway")
	k.egg(-6.6, 2.4, 0, 5, 2.4, 2.4, c)
	k.both(function(s) k.egg(-8.8, 2.8, s * 1.6, 2.2, 0.5, 3, c, turn(0, s * -0.5, 0)) end)
	return { sway = V(-5, 2.2, 0) }
end
function MODELS.wreck(k) -- затонувший корабль
	local c = rgb(116, 84, 74)
	k.egg(0, 1.6, 0, 18, 6.4, 6.4, c, turn(0.35, 0, 0.12))
	k.box(-0.4, 4, 0.6, 14, 0.6, 5, rgb(160, 122, 92), turn(0.35, 0, 0.12))
	k.up(1.6, 8, 0, 9, 0.7, c)
	k.box(1.6, 9.4, 0, 6, 0.4, 0.4, c, turn(0, 0, 0.2))
	k.box(1.8, 7.4, 0.2, 4.4, 3.4, 0.15, rgb(170, 190, 190), turn(0, 0, 0.2))
	for j = -1, 1 do k.egg(j * 3.6, 2.2, 3.1, 1.2, 1.2, 0.4, rgb(120, 255, 225), nil, M.Neon) end
	k.box(7.4, 1, 3, 2, 1.4, 1.4, WOOD)
	k.egg(7.4, 1.8, 3, 1.6, 0.7, 1.1, GOLD, nil, M.Neon)
	return nil
end

-- «Кухня» и «Чердак»: рядом с крошечными курьерами всё огромное
function MODELS.mouse(k) -- мышка тащит сыр
	local c = rgb(168, 160, 186)
	k.egg(0, 1.6, 0, 5, 3, 3, c)
	k.egg(2.6, 1.7, 0, 2.6, 2.2, 2.2, c)
	k.egg(3.8, 1.6, 0, 0.6, 0.6, 0.6, rgb(255, 150, 170))
	k.both(function(s) k.egg(2.2, 3, s * 1, 0.7, 1.5, 1.5, rgb(255, 180, 195)) k.egg(3.2, 2.2, s * 0.8, 0.4, 0.5, 0.4, INK) end)
	k.wedge(-0.6, 4, 0, 2.6, 2, 2.4, GOLD)
	k.g("sway")
	for j = 0, 3 do k.egg(-2.8 - j * 0.8, 1 + j * 0.2, sin(j) * 0.4, 1.1, 0.3, 0.3, rgb(255, 180, 195)) end
	return { sway = V(-2.4, 1, 0) }
end
function MODELS.yarn(k, n)
	local c = if n % 2 == 0 then rgb(150, 110, 220) else rgb(90, 190, 200)
	k.egg(0, 3.4, 0, 6.8, 6.8, 6.8, c)
	for j = 0, 3 do k.tube(0, 3.4, 0, 0.8, 6.9, 6.9, c:Lerp(WHITE, 0.3), turn(j * 0.7, j * 0.8, 0.4)) end
	for j = 0, 5 do k.egg(3 + j * 0.8, 0.3, sin(j) * 1.4, 1.2, 0.4, 0.4, c, turn(0, sin(j), 0)) end
	return nil
end
function MODELS.stool(k)
	k.up(0, 11.5, 0, 1.2, 10, rgb(96, 150, 140))
	k.up(0, 12.2, 0, 0.6, 9, rgb(240, 214, 160))
	for j = 0, 3 do local a = j * pi / 2 + pi / 4 k.box(cos(a) * 3.8, 5.6, sin(a) * 3.8, 0.9, 11.4, 0.9, WOOD, turn(-sin(a) * 0.1, 0, cos(a) * 0.1)) end
	k.box(0, 4, 0, 5.6, 0.5, 0.5, WOOD, turn(0, pi / 4, 0))
	k.box(0, 4, 0, 5.6, 0.5, 0.5, WOOD, turn(0, -pi / 4, 0))
	return nil
end
function MODELS.moonlight(k) -- свет луны из окна на полу
	k.both(function(s) for j = 0, 1 do k.box(s * 3, 0, j * 6.4 - 3.2, 5.4, 0.1, 5.8, rgb(176, 200, 255), nil, M.Neon, 0.72) end end)
	for j = 0, 8 do k.egg(sin(j * 2.1) * 6, 2 + j % 4 * 2, cos(j * 2.9) * 5, 0.3, 0.3, 0.3, WHITE, nil, M.Neon) end -- пылинки
	return nil
end
function MODELS.horse(k, n) -- лошадка-качалка
	local c = if n % 2 == 0 then rgb(226, 120, 100) else rgb(120, 160, 210)
	k.g("sway")
	k.both(function(s)
		for j = -2, 2 do k.box(j * 2.4, 0.5 + math.abs(j) ^ 2 * 0.24, s * 1.6, 2.7, 0.6, 0.6, GOLD, turn(0, 0, j * 0.2)) end
		for j = -1, 1, 2 do k.box(j * 2.4, 3, s * 1.4, 0.8, 5, 0.8, c, turn(0, 0, j * -0.2)) end
	end)
	k.egg(0, 6, 0, 8, 4, 3.6, c)
	k.box(3.8, 8.2, 0, 2, 4.6, 1.8, c, turn(0, 0, -0.5))
	k.egg(5.6, 10, 0, 3.8, 2, 1.9, c, turn(0, 0, -0.4))
	for j = 0, 3 do k.egg(3.6 + j * 0.5, 7.8 + j * 1, 0, 1.4, 1.6, 0.9, WHITE) end
	k.both(function(s) k.egg(5.4, 10.4, s * 0.9, 0.5, 0.6, 0.3, INK) end)
	k.egg(-4.6, 6.4, 0, 1.4, 4.4, 1.2, WHITE, turn(0, 0, -0.4))
	k.box(0, 7.9, 0, 3, 0.6, 3.4, RED)
	return { sway = V(0, 0, 0) }
end
function MODELS.chess(k, n)
	local c = if n % 2 == 0 then rgb(240, 226, 200) else rgb(92, 66, 80)
	k.up(0, 0.6, 0, 1.2, 5, c)
	k.up(0, 1.6, 0, 0.8, 3.8, c)
	k.up(0, 4.4, 0, 5.4, 1.9, c)
	k.up(0, 7.2, 0, 0.6, 3, c)
	if n % 3 == 0 then
		k.up(0, 8.6, 0, 2.4, 2.4, c)
		for j = 0, 3 do local a = j * pi / 2 k.box(cos(a), 10.2, sin(a), 0.8, 1, 0.8, c) end
	else
		k.egg(0, 9, 0, 2.8, 3.2, 2.8, c)
		if n % 3 == 1 then k.box(0, 11.2, 0, 0.5, 2, 0.5, GOLD) k.box(0, 11.4, 0, 1.5, 0.5, 0.5, GOLD) end
	end
	return nil
end
function MODELS.lantern(k)
	k.up(0, 0.4, 0, 0.8, 4, INK)
	k.up(0, 3.4, 0, 5, 3.2, rgb(255, 214, 130), M.Neon)
	k.up(0, 6.3, 0, 0.8, 4, INK)
	for j = 0, 3 do local a = j * pi / 2 + 0.8 k.box(cos(a) * 1.8, 3.4, sin(a) * 1.8, 0.35, 5.4, 0.35, INK) end
	k.box(0, 8.6, 0, 3, 0.4, 0.4, INK)
	k.both(function(s) k.box(s * 1.4, 7.6, 0, 0.3, 2, 0.3, INK) end)
	return nil
end

-- «Шахта»
function MODELS.tier(k, n) -- ярус с рельсами, вагонетка ходит по нему
	local c = rgb(84, 78, 112)
	k.box(0, 1.5, 0, 27, 3, 13, c)
	k.box(0, 4, -4, 24, 5, 5, c:Lerp(WHITE, 0.08))
	for j = -5, 5 do k.box(j * 2.4, 3.1, 2.6, 0.6, 0.3, 3.4, WOOD) end
	k.both(function(s) k.box(0, 3.4, 2.6 + s * 1, 26, 0.3, 0.25, rgb(180, 186, 205)) end)
	k.box(5.6, 5.4, -1.4, 3.8, 4.4, 0.3, INK) -- вход в штольню
	k.both(function(s) k.box(5.6 + s * 2.1, 5.4, -1.2, 0.6, 4.6, 0.6, WOOD) end)
	k.box(5.6, 7.8, -1.2, 5.2, 0.6, 0.7, WOOD)
	k.egg(5.6, 7.1, -0.9, 0.8, 0.9, 0.8, LIT, nil, M.Neon)
	k.g("cart")
	k.box(0, 5, 2.6, 3.8, 2, 2.6, ({ rgb(210, 110, 80), rgb(90, 160, 190) })[n % 2 + 1])
	for j = 0, 3 do k.egg(-1.2 + j * 0.8, 6.2, 2.6 + j % 2 * 0.6, 1.2, 1.2, 1.2, ({ rgb(190, 120, 255), rgb(110, 240, 190), rgb(255, 130, 160) })[j % 3 + 1], turn(j, j, 0), M.Neon) end
	for x = -1, 1, 2 do k.box(x * 1.2, 3.9, 2.6, 1, 1, 2.9, INK) end
	return nil
end
function MODELS.wheel(k) -- водяное колесо подъёмника
	k.both(function(s) k.box(0, 5, s * 2, 0.9, 11, 0.6, WOOD, turn(0, 0, s * 0.2)) end)
	k.g("spin")
	for j = 0, 5 do k.box(0, 9, 0, 0.5, 12, 0.6, WOOD, turn(0, 0, j * pi / 6)) end
	for j = 0, 11 do local a = j * pi / 6 k.box(cos(a) * 6, 9 + sin(a) * 6, 0, 0.8, 3.2, 2.6, if j % 2 == 0 then rgb(196, 140, 86) else GOLD, turn(0, 0, a)) end
	k.egg(0, 9, 0, 2, 2, 3, GOLD)
	return { spin = V(0, 9, 0) }
end
function MODELS.gems(k, n)
	local c = ({ rgb(190, 120, 255), rgb(100, 235, 190), rgb(255, 120, 160), rgb(110, 190, 255) })[n % 4 + 1]
	k.egg(0, 0, 0, 11, 3, 8, rgb(84, 78, 112))
	for j = 0, 5 do
		local a, h = j * 1.05, 5 + j * 5 % 7
		k.box(cos(a) * 2.6, h / 2, sin(a) * 1.8, 1.7, h, 1.7, c:Lerp(WHITE, j % 3 * 0.18), turn(sin(a) * 0.35, a, -cos(a) * 0.35), M.Neon)
	end
	return nil
end

-- «Аул»
function MODELS.peak(k, n)
	local c = ({ rgb(120, 116, 150), rgb(138, 126, 156), rgb(108, 110, 146) })[n % 3 + 1]
	for j = 0, 2 do
		local x, h = (j - 1) * 13, ({ 34, 52, 40 })[(j + n) % 3 + 1]
		k.box(x, h * 0.3, j % 2 * 4, h * 0.62, h * 0.86, h * 0.5, c:Lerp(WHITE, j * 0.06), turn(0.12, j * 0.5, pi / 4))
		k.box(x, h * 0.66, j % 2 * 4, h * 0.24, h * 0.24, h * 0.3, SNOW, turn(0.12, j * 0.5, pi / 4))
	end
	k.egg(0, 10, 12, 36, 7, 10, WHITE, nil, nil, 0.25)
	return nil
end
function MODELS.gondola(k) -- канатная дорога
	k.box(0, 6.2, 0, 150, 0.14, 0.14, INK)
	k.g("sway")
	k.box(0, 4.8, 0, 0.3, 3, 0.3, INK)
	k.box(0, 1.6, 0, 5, 3.6, 3.6, RED)
	k.box(0, 2, 0, 5.1, 1.4, 3.7, rgb(170, 230, 255))
	k.box(0, 3.6, 0, 5.6, 0.5, 4.2, GOLD)
	k.both(function(s) k.egg(s * 1.2, 1.8, 1.7, 1, 1.2, 0.7, rgb(255, 214, 180)) end)
	return { sway = V(0, 6.2, 0) }
end
function MODELS.watch(k) -- сторожевая башня на скале
	k.up(0, 18, 0, 36, 7, rgb(120, 112, 124))
	k.egg(0, 36, 0, 8.4, 3, 8.4, rgb(120, 180, 96))
	k.box(0, 42, 0, 4, 11, 4, rgb(214, 186, 144))
	k.box(0, 47.8, 0, 5, 1, 5, rgb(186, 152, 112))
	for j = 0, 3 do local a = j * pi / 2 + pi / 4 k.box(cos(a) * 2.8, 48.8, sin(a) * 2.8, 1.2, 1.4, 1.2, rgb(214, 186, 144)) end
	k.egg(0, 44, 2.1, 1.1, 1.8, 0.4, LIT, nil, M.Neon)
	return nil
end

-- «Ледяной порт»
function MODELS.berg(k, n)
	local a, b = rgb(196, 228, 250), rgb(150, 200, 240)
	k.box(-2, 3, 0, 9, 10, 8, a, turn(0.3, 0.4 + n, 0.5))
	k.box(3.4, 2, 1, 7, 8, 6, b, turn(-0.3, n, -0.4))
	k.box(-0.6, 7.4, 0, 5, 5, 5, SNOW, turn(0.4, n * 0.7, 0.7))
	k.egg(0, 0.2, 0, 17, 0.8, 13, rgb(205, 238, 250), nil, nil, 0.35)
	if n % 2 == 0 then -- медведь на вершине
		k.egg(-0.4, 11, 0, 2.6, 2, 1.8, WHITE) k.egg(1, 12, 0.3, 1.3, 1.2, 1.2, WHITE) k.egg(1.6, 11.9, 0.7, 0.4, 0.3, 0.3, INK)
	end
	return nil
end
function MODELS.floe(k, n) -- пингвины на льдине
	k.g("bob")
	k.up(0, 0.6, 0, 1.4, 9, SNOW)
	k.up(0, 0.1, 0, 1, 8.4, rgb(150, 206, 240))
	for j = 0, 2 do
		local x, z = (j - 1) * 2.4, sin(j * 2 + n) * 1.4
		k.egg(x, 2.6, z, 1.5, 2.6, 1.4, INK)
		k.egg(x, 2.4, z + 0.35, 1.1, 2, 1, WHITE)
		k.wedge(x, 3.2, z + 0.9, 0.4, 0.3, 0.6, rgb(255, 170, 60))
		k.both(function(s) k.egg(x + s * 0.3, 3.4, z + 0.62, 0.22, 0.26, 0.16, WHITE) end)
	end
	return nil
end
function MODELS.ship(k) -- грузовой пароход
	k.g("bob")
	k.egg(0, 1, 0, 18, 4, 5.4, RED)
	k.box(-0.6, 2.8, 0, 14, 0.8, 4.4, WHITE)
	k.box(-4.4, 5, 0, 4, 3.8, 3.8, WHITE)
	k.box(-4.4, 5.8, 1.95, 3.2, 1, 0.2, rgb(130, 210, 250), nil, M.Neon)
	k.up(-5.4, 8.4, 0, 3, 1.6, INK)
	for j = 0, 3 do k.box(-0.4 + j * 2, 4.2, 0, 1.8, 2, 3.4, ({ GOLD, rgb(90, 180, 200), rgb(240, 130, 90), rgb(130, 200, 120) })[j + 1]) end
	k.egg(8, 0.1, 0, 4, 0.8, 6, WHITE, nil, nil, 0.3) -- пена у носа
	steam(k, -5.4, 10, 0, 1.8, rgb(235, 240, 250), 4)
	return nil
end

-- «Остров Вулкан»
local function palm(k, x, z, h)
	tree(k, "palm", x, 0, z, h * 1.1, 6, rgb(96, 148, 70))
	k.up(x, h / 2, z, h, 0.7, WOOD)
	for j = 0, 5 do local a = j * pi / 3 k.egg(x + cos(a) * 1.7, h, z + sin(a) * 1.7, 3.6, 0.5, 1.1, rgb(70, 160, 86), turn(0, -a, -0.35)) end
	k.g("body")
end
function MODELS.isle(k, n)
	k.egg(0, 0, 0, 19, 3, 14, rgb(240, 220, 160))
	k.egg(-1, 0.8, -0.6, 13, 4, 9, rgb(104, 178, 92))
	k.egg(0, -0.2, 0, 22, 0.8, 16.6, rgb(180, 240, 240), nil, nil, 0.45)
	palm(k, -3, 0, 7) palm(k, 2.4, -1.4, 5.6)
	if n % 2 == 0 then
		k.box(3.6, 2.6, 2, 3, 2.6, 2.6, WOOD) k.wedge(3.6, 4.6, 2, 3.8, 1.8, 3.4, rgb(230, 196, 110))
	else
		k.box(4.4, 1.9, 3, 2, 1.2, 1.3, WOOD) k.egg(4.4, 2.6, 3, 1.7, 0.7, 1.1, GOLD, nil, M.Neon)
	end
	return nil
end
function MODELS.sail(k, n)
	k.g("sway")
	k.egg(0, 0.5, 0, 7, 1.8, 2.6, WOOD)
	k.up(0.2, 4.4, 0, 7.6, 0.3, WHITE)
	local c = ({ RED, GOLD, rgb(90, 170, 230) })[n % 3 + 1]
	for j = 0, 4 do k.box(-0.3 - (4 - j) * 0.3, 2 + j * 1.25, 0, 0.6 + (4 - j) * 0.62, 1.2, 0.16, if j % 2 == 0 then c else WHITE) end
	k.egg(1.6, 1.8, 0, 1.2, 1.3, 1.2, rgb(255, 214, 180))
	return { sway = V(0, 0, 0) }
end
function MODELS.smoker(k) -- старший брат нашего вулкана
	for j = 0, 3 do k.up(0, 2 + j * 4, 0, 4.2, 26 - j * 5.4, ({ rgb(92, 150, 86), rgb(122, 98, 88), rgb(106, 82, 80), rgb(92, 70, 74) })[j + 1]) end
	k.up(0, 16.4, 0, 0.6, 7, rgb(255, 130, 60), M.Neon)
	for j = 0, 2 do k.box(-3 + j * 3, 10 - j % 2, 6.6, 1.3, 9, 0.5, rgb(255, 150, 70), turn(-0.55, 0, (j - 1) * 0.12), M.Neon) end
	steam(k, 0, 18, 0, 4.5, rgb(210, 196, 200), 4)
	k.egg(0, 0, 0, 31, 1, 31, rgb(180, 240, 240), nil, nil, 0.45)
	return nil
end

-- «Птичий аэропорт»
function MODELS.city(k, n)
	for j = 0, 4 do
		local x, h = (j - 2) * 3.9, 8 + (j * 5 + n * 3) % 11
		local c = ({ rgb(150, 186, 214), rgb(236, 214, 186), rgb(196, 176, 214), rgb(170, 208, 190) })[(j + n) % 4 + 1]
		k.box(x, h / 2, j % 2 * 2 - 1, 3.5, h, 4.4, c)
		windows(k, x, 2, j % 2 * 2 + 1.3, 2, math.floor(h / 3), 1.6, 2.6, 0.8, j + n)
	end
	return nil
end
function MODELS.hangar(k, n)
	local c = if n % 2 == 0 then rgb(90, 160, 210) else rgb(236, 140, 90)
	k.box(0, 2, -1, 15, 4, 11, WHITE)
	k.tube(0, 4, -1, 11, 14, 8, c, turn(0, pi / 2, 0))
	k.box(0, 3, 4.6, 10, 5, 0.3, INK)
	k.egg(0, 2.6, 5, 2.6, 2.6, 6, WHITE) -- нос самолёта выглядывает
	k.egg(0, 2.6, 8, 1, 1, 0.6, RED)
	k.both(function(s) k.egg(s * 0.6, 3.4, 7.4, 0.6, 0.6, 0.4, INK) end)
	return nil
end
function MODELS.road(k, n) -- шоссе с машинками
	k.box(0, 0.1, 0, 66, 0.2, 7, rgb(96, 100, 118))
	for j = -7, 7 do k.box(j * 4.4, 0.24, 0, 2, 0.1, 0.3, WHITE) end
	for _, g in { "east", "west" } do
		k.g(g)
		local z, face = if g == "east" then 1.8 else -1.8, if g == "east" then 1 else -1
		for j = 0, 1 do
			local x, c = -16 + j * 32, ({ RED, GOLD, rgb(90, 180, 220), rgb(130, 200, 120) })[(j + n + (if g == "east" then 0 else 2)) % 4 + 1]
			k.box(x, 1.1, z, 4, 1.2, 2, c)
			k.box(x - face * 0.3, 2.1, z, 2.2, 1, 1.8, rgb(180, 230, 250))
			k.box(x + face * 2, 1.1, z, 0.2, 0.5, 1.6, LIT, nil, M.Neon)
		end
	end
	return nil
end
function MODELS.radar(k)
	k.up(0, 4, 0, 8, 3, WHITE)
	k.up(0, 5, 0, 1.6, 3.1, RED)
	k.up(0, 8.4, 0, 1, 5, rgb(130, 210, 250))
	k.g("turn")
	k.box(0, 9.6, 0, 0.5, 1.6, 0.5, INK)
	k.egg(0, 11.4, 0.4, 7, 3.4, 1, rgb(236, 140, 90))
	k.box(0, 11.4, 1.4, 0.3, 0.3, 2, INK)
	return { turn = V(0, 9, 0) }
end

-- «Луна-парк»
function MODELS.earth(k)
	k.egg(0, 13, 0, 27, 27, 27, rgb(74, 146, 226))
	k.egg(0, 13, 0, 28.6, 28.6, 28.6, rgb(150, 210, 255), nil, M.Neon, 0.86)
	k.g("turn")
	for j = 0, 6 do -- материки и облака на поверхности
		local a, b = j * 0.9, sin(j * 2.3) * 0.7
		local d = V(cos(a) * cos(b), sin(b), sin(a) * cos(b)) * 12.4
		k.egg(d.X, 13 + d.Y, d.Z, 9 - j % 3, 7 - j % 2 * 2, 9 - j % 3, if j % 2 == 0 then rgb(104, 190, 108) else WHITE)
	end
	return { turn = V(0, 13, 0) }
end
function MODELS.dome(k, n) -- купол с оранжереей
	k.up(0, 0.6, 0, 1.2, 15, rgb(206, 200, 224))
	k.egg(0, 1, 0, 14, 13, 14, rgb(170, 225, 255), nil, nil, 0.6)
	k.egg(0, 1, 0, 11, 3, 11, rgb(110, 184, 100))
	for j = 0, 4 do local a = j * 1.26 k.egg(cos(a) * 3, 3.4, sin(a) * 3, 2.6, 3.4, 2.6, if (j + n) % 2 == 0 then rgb(255, 160, 200) else rgb(90, 170, 96)) end
	k.box(0, 2, 7.2, 3, 3, 1.4, rgb(206, 200, 224))
	k.box(0, 2, 8, 1.8, 2.2, 0.2, LIT, nil, M.Neon)
	return nil
end
function MODELS.rocket(k, n)
	local c = ({ RED, rgb(90, 170, 230), rgb(150, 110, 220) })[n % 3 + 1]
	k.up(0, 0.3, 0, 0.6, 7, rgb(120, 116, 146))
	k.egg(0, 7, 0, 4.6, 13, 4.6, WHITE)
	k.egg(0, 11.6, 0, 3, 4, 3, c)
	k.egg(0, 8, 2.1, 1.8, 1.8, 0.7, rgb(130, 220, 255), nil, M.Neon)
	for j = 0, 2 do local a = j * pi * 2 / 3 + pi / 2 k.box(cos(a) * 2.4, 2.2, sin(a) * 2.4, 2, 3.6, 0.5, c, turn(0, -a, 0)) end
	return nil
end
function MODELS.rover(k)
	k.box(0, 1.8, 0, 5, 1, 3, rgb(236, 236, 246))
	k.egg(0.8, 3.2, 0, 2.6, 2.4, 2.4, rgb(160, 225, 255), nil, nil, 0.4)
	k.egg(0.8, 2.9, 0, 1.4, 1.5, 1.4, GOLD) -- водитель в шлеме
	k.up(-1.8, 4, 0, 3.4, 0.2, INK)
	k.egg(-1.8, 5.8, 0, 0.7, 0.7, 0.7, RED, nil, M.Neon)
	for x = -1, 1 do k.both(function(s) k.tube(x * 1.9, 0.9, s * 1.7, 0.8, 1.8, 1.8, INK, turn(0, pi / 2, 0)) end) end
	return nil
end

local FarModels = { MODELS = MODELS }
function FarModels.new(kind: string, index: number, size: number): PetModel.Body
	local pivots: { [string]: Vector3 }? = nil
	trees = {}
	local body: any = PetModel.make("Far_" .. kind, function(k)
		pivots = MODELS[kind](k, index)
	end, size)
	body.pivots = pivots or {}
	body.pivots.bob, body.pivots.cart, body.pivots.east, body.pivots.west = Vector3.zero, Vector3.zero, Vector3.zero, Vector3.zero
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	body.trees = trees
	return body
end

-- Меняет дальние шарики-деревья на настоящие, когда сетки готовы. done: надо поставить модель заново.
function FarModels.grow(body: any, done: () -> ())
	if #body.trees == 0 or not Config.Nature or not Config.Enabled then
		return
	end
	task.spawn(function()
		local got = {}
		local function need(key: string, make: any, wood: boolean): MeshPart?
			for _ = 1, 300 do
				local part, mid = Forge.take(key, make, function(p: MeshPart)
					p.Name, p.DoubleSided, p.CastShadow = key, not wood, false
					p.Material = if wood then M.Wood else M.SmoothPlastic
				end)
				if part and mid then
					part:SetAttribute("Mid", mid)
					table.insert(got, part)
					return part
				elseif Forge.failed(key) or not body.model.Parent then
					return nil
				end
				task.wait(0.1)
			end
			return nil
		end
		local new = {}
		local full = true
		for n, t: Tree in body.trees do
			local kind = Flora.kinds[t.species]
			local k = V(t.wide / kind.wide / 2, t.high / kind.high, t.wide / kind.wide / 2)
			local spin = turn(0, n * 1.9, 0)
			for _, wood in { true, false } do
				local key = `far_{t.species}{if wood then "w" else "l"}`
				local part = need(key, function(rest)
					local made = Flora.tree(t.species, 2, 3, rest)
					return if wood then made.wood else made.leaf
				end, wood)
				if not part then
					full = false
					break
				end
				if not wood then
					part.Color = t.color
				end
				local mid = part:GetAttribute("Mid") :: Vector3
				table.insert(new, { part = part, rest = CFrame.new(t.at) * spin * CFrame.new(mid * k), size = part.Size * k, group = "wood" })
			end
			if not full then break end
		end
		if not full or not body.model.Parent then
			for _, p in got do p:Destroy() end
			return
		end
		for i = #body.pieces, 1, -1 do
			if body.pieces[i].group == "wood" then
				body.pieces[i].part:Destroy()
				table.remove(body.pieces, i)
			end
		end
		for _, piece in new do
			piece.part.Size = piece.size * body.scale * body.shown
			piece.part.Parent = body.model
			table.insert(body.pieces, piece)
		end
		done()
	end)
end
return FarModels
