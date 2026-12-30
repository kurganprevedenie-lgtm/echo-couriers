-- Кто пролетает мимо карты в большом событии смены (MapShow.client.luau). Летит в +X, поэтому нос справа.
-- Группы: wingL и wingR машут, spin крутится, sway качается.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi = math.pi
local WHITE, GOLD, INK, WOOD = rgb(250, 251, 255), rgb(255, 208, 92), rgb(42, 46, 70), rgb(154, 106, 68)

local MODELS = {}
function MODELS.dock(k) -- грузовой корабль с контейнерами
	k.box(0, 0, 0, 16, 1.6, 4.4, rgb(76, 92, 140))
	k.egg(8.4, 0.1, 0, 5, 2, 4.4, rgb(96, 114, 168))
	k.box(-5.4, 2, 0, 3.4, 2.6, 3.2, WHITE)
	k.box(-3.75, 2.4, 0, 0.2, 1, 2.6, rgb(130, 230, 255), nil, M.Neon)
	for i = 0, 5 do
		k.box(-1.6 + (i % 3) * 2.7, 1.7 + (i // 3) * 1.7, 0, 2.5, 1.6, 3.4, ({ rgb(255, 154, 60), rgb(86, 200, 190), rgb(240, 100, 110), GOLD })[i % 4 + 1])
	end
	for i = 0, 6 do k.egg(-6.6 + i * 2.2, -0.2, 2.3, 0.5, 0.5, 0.3, rgb(255, 230, 150), nil, M.Neon) end
	k.both(function(s) k.tube(-8.6, 0, s * 1.2, 1.4, 1.6, 1.6, rgb(120, 225, 255), nil, M.Neon) end)
end
local function balloon(k, body, green, basket) -- шар-овощ с корзиной
	k.egg(0, 4.6, 0, 5, body, 5, green)
	k.both(function(s) k.egg(s * 1.5, 4.6, 0, 2.2, body * 0.96, 4.9, green:Lerp(WHITE, 0.16)) end)
	for i = -1, 1 do k.box(i * 0.5, 4.6 + body / 2 + 0.4, 0, 0.4, 1.4, 0.4, rgb(96, 180, 86), turn(0, 0, -i * 0.5)) end
	k.g("sway")
	k.both(function(s) k.box(s * 0.8, 1.2, 0, 0.08, 2.2, 0.08, WOOD) end)
	k.up(0, -0.2, 0, 1.3, 2, basket)
	k.egg(0, 0.9, 0, 1, 1, 1, rgb(255, 214, 180))
	k.egg(0, 1.5, 0, 1.1, 0.8, 1.1, rgb(230, 80, 80))
end
function MODELS.garden(k, i)
	balloon(k, ({ 5.2, 4.2, 6.6 })[i], ({ rgb(236, 88, 76), rgb(250, 150, 60), rgb(150, 90, 200) })[i], WOOD)
end
function MODELS.abyss(k, i) -- светящийся скат
	local c = if i % 2 == 0 then rgb(90, 120, 210) else rgb(70, 160, 200)
	k.egg(0, 0, 0, 3.4, 0.9, 2.2, c)
	k.g("wingL") k.egg(0, 0, -2, 2.4, 0.4, 3.4, c) k.egg(0, 0.18, -2.4, 0.9, 0.2, 1.6, rgb(140, 255, 230), nil, M.Neon)
	k.g("wingR") k.egg(0, 0, 2, 2.4, 0.4, 3.4, c) k.egg(0, 0.18, 2.4, 0.9, 0.2, 1.6, rgb(140, 255, 230), nil, M.Neon)
	k.g("sway") k.box(-3, 0, 0, 3.4, 0.16, 0.16, c)
	k.g("body") k.both(function(s) k.egg(1.4, 0.35, s * 0.5, 0.4, 0.4, 0.3, WHITE, nil, M.Neon) end)
end
function MODELS.village(k, i)
	if i == 1 then -- аист с узелком
		k.egg(0, 0, 0, 3, 1.4, 1.4, WHITE)
		k.box(1.7, 0.6, 0, 1.5, 0.35, 0.35, WHITE, turn(0, 0, 0.6))
		k.egg(2.3, 1.1, 0, 0.9, 0.8, 0.8, WHITE)
		k.box(3.4, 1, 0, 1.6, 0.22, 0.22, rgb(240, 90, 60))
		k.g("sway") k.egg(3.7, -0.4, 0, 1.4, 1.5, 1.4, rgb(130, 200, 250)) k.egg(3.7, 0.5, 0, 0.5, 0.5, 0.5, WHITE)
		k.g("body") k.both(function(s) k.box(-2.2, -0.2, s * 0.3, 2.2, 0.14, 0.14, rgb(240, 90, 60)) end)
		k.g("wingL") k.box(0, 0.4, -1.9, 1.6, 0.2, 3, WHITE) k.box(-0.2, 0.4, -3.6, 1.4, 0.2, 1.2, INK)
		k.g("wingR") k.box(0, 0.4, 1.9, 1.6, 0.2, 3, WHITE) k.box(-0.2, 0.4, 3.6, 1.4, 0.2, 1.2, INK)
		return
	end
	k.egg(0, 0, 0, 7, 1.9, 1.7, GOLD) -- кукурузник
	k.both(function(s) k.box(0.7, s * 1.2, 0, 1.7, 0.2, 8, rgb(230, 88, 70)) end)
	for z = -3, 3, 2 do k.box(0.7, 0, z, 0.14, 2.4, 0.14, WOOD) end
	k.box(-3, 0.9, 0, 1, 1.6, 0.2, rgb(230, 88, 70))
	k.box(-3, 0.3, 0, 1, 0.16, 2.8, rgb(230, 88, 70))
	k.egg(-0.4, 1.1, 0, 0.9, 0.9, 0.9, rgb(150, 98, 66))
	k.g("spin") k.box(3.7, 0, 0, 0.14, 3, 0.35, INK)
end
function MODELS.kitchen(k) -- чайник летит на своём пару
	k.egg(0, 0, 0, 5, 4.4, 4.4, rgb(232, 92, 84))
	k.egg(0, 0.5, 2, 1.7, 1.7, 0.8, WHITE)
	k.box(2.8, 0.7, 0, 2.2, 0.8, 0.8, rgb(232, 92, 84), turn(0, 0, 0.6))
	k.tube(3.7, 1.4, 0, 0.3, 1, 1, GOLD, turn(0, 0, 0.6))
	k.box(0, 3.3, 0, 3, 0.4, 0.5, INK)
	k.both(function(s) k.box(s * 1.5, 2.5, 0, 0.4, 1.7, 0.5, INK) end)
	k.up(0, -2.1, 0, 0.4, 3.4, GOLD)
	k.g("sway") k.up(0, 2.1, 0, 0.35, 2, WHITE) k.egg(0, 2.5, 0, 0.6, 0.6, 0.6, GOLD)
end
function MODELS.attic(k, i) -- кукушка из часов на пружинке
	local c = ({ rgb(90, 150, 210), rgb(240, 150, 80), rgb(120, 190, 120) })[i]
	k.egg(0, 0, 0, 2.6, 1.8, 1.7, c)
	k.egg(1.2, 1, 0, 1.5, 1.4, 1.4, c:Lerp(WHITE, 0.2))
	k.wedge(2.2, 0.9, 0, 0.9, 0.5, 0.5, GOLD)
	k.both(function(s) k.egg(1.6, 1.2, s * 0.5, 0.42, 0.46, 0.3, WHITE) k.egg(1.72, 1.2, s * 0.62, 0.22, 0.26, 0.2, INK) end)
	for j = 0, 3 do k.tube(-1.5 - j * 0.5, -0.4 - j * 0.12, 0, 0.16, 0.9, 0.9, rgb(200, 206, 220)) end
	k.g("wingL") k.egg(-0.2, 0.2, -1.4, 1.5, 0.3, 1.9, c:Lerp(INK, 0.25))
	k.g("wingR") k.egg(-0.2, 0.2, 1.4, 1.5, 0.3, 1.9, c:Lerp(INK, 0.25))
end
function MODELS.mine(k, i) -- хрустальная летучая мышь
	local c = ({ rgb(190, 130, 255), rgb(110, 230, 180), rgb(255, 130, 160) })[i % 3 + 1]
	k.egg(0, 0, 0, 1.6, 1.3, 1.2, rgb(74, 66, 110))
	k.both(function(s) k.box(0.4, 0.8, s * 0.4, 0.3, 0.8, 0.3, rgb(74, 66, 110)) k.egg(0.75, 0.2, s * 0.3, 0.26, 0.3, 0.22, WHITE, nil, M.Neon) end)
	k.g("wingL") k.box(0, 0.1, -1.6, 1.3, 0.14, 2.2, c, nil, M.Neon, 0.15)
	k.g("wingR") k.box(0, 0.1, 1.6, 1.3, 0.14, 2.2, c, nil, M.Neon, 0.15)
end
function MODELS.aul(k) -- орёл
	local c = rgb(120, 82, 60)
	k.egg(0, 0, 0, 3.6, 1.2, 1.4, c)
	k.egg(1.9, 0.4, 0, 1.2, 1, 1, WHITE)
	k.wedge(2.7, 0.25, 0, 0.7, 0.4, 0.4, GOLD)
	k.box(-2.1, 0, 0, 1.5, 0.16, 1.6, WHITE)
	k.g("wingL") k.box(0, 0.2, -2.3, 1.8, 0.2, 3.6, c) for j = 0, 2 do k.box(-0.5 + j * 0.5, 0.2, -4.6, 0.32, 0.14, 1.2, INK) end
	k.g("wingR") k.box(0, 0.2, 2.3, 1.8, 0.2, 3.6, c) for j = 0, 2 do k.box(-0.5 + j * 0.5, 0.2, 4.6, 0.32, 0.14, 1.2, INK) end
end
function MODELS.airport(k, i) -- самолёт лётного звена
	local c = ({ rgb(240, 96, 96), rgb(250, 190, 80), rgb(90, 160, 240) })[i]
	k.egg(0, 0, 0, 7, 1.6, 1.6, WHITE)
	k.egg(1.6, 0.7, 0, 1.7, 0.9, 1, rgb(110, 200, 250))
	k.box(-0.2, 0, 0, 2, 0.22, 7, c)
	k.box(-3, 0.9, 0, 1.1, 1.8, 0.2, c)
	k.box(-3, 0.2, 0, 1, 0.16, 2.8, c)
	k.g("spin") k.box(3.6, 0, 0, 0.14, 2.6, 0.32, INK)
end
function MODELS.lunapark(k) -- комета с улыбкой
	k.egg(0, 0, 0, 4, 4, 4, rgb(255, 226, 130), nil, M.Neon)
	k.both(function(s) k.egg(0.9 + s * 0.7, 0.6, 1.75, 0.5, 0.8, 0.4, INK) end)
	k.box(0.9, -0.5, 1.9, 1.3, 0.25, 0.2, INK)
	k.g("spin")
	for j = 0, 4 do local a = j * pi * 0.4 k.box(math.cos(a) * 2.4, math.sin(a) * 2.4, 0, 1.2, 1.2, 0.5, rgb(255, 170, 215), turn(0, 0, a), M.Neon) end
end

local ShowModels = { MODELS = MODELS }
function ShowModels.new(id: string, index: number, size: number): PetModel.Body
	local body = PetModel.make("Show", function(k)
		MODELS[id](k, index)
	end, size)
	body.pivots = { sway = Vector3.new(0, 2, 0), spin = Vector3.zero, wingL = Vector3.new(0, 0.2, -0.5), wingR = Vector3.new(0, 0.2, 0.5) }
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	return body
end
return ShowModels
