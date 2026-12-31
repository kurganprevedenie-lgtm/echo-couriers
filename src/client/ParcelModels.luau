-- Упаковки посылок и украшения карт (klarik9107). Цвета в src/shared/ParcelShow.luau.
-- Коробка 1.8 x 1.5 x 1.4 вокруг начала координат. Украшение карты лежит плашмя, около 1 studs: оно на крышке коробки и бежит по стрелке.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local ParcelShow = require(Shared:WaitForChild("ParcelShow"))
local PetModel = require(Shared:WaitForChild("PetModel"))

local M = Enum.Material
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local WHITE, INK, GOLD, RED, GREEN = rgb(252, 253, 255), rgb(34, 38, 56), rgb(255, 206, 78), rgb(232, 70, 70), rgb(110, 190, 90)

local ORNAMENT: { [string]: (k: any) -> () } = {
	dock = function(k) -- гайка
		for i = 0, 2 do k.box(0, 0, 0, 1, 0.22, 0.56, rgb(150, 230, 255), turn(0, i * pi / 3, 0)) end
		k.up(0, 0.02, 0, 0.24, 0.44, INK)
	end,
	moscow = function(k) -- снежинка
		for i = 0, 2 do k.box(0, 0, 0, 1.1, 0.14, 0.18, WHITE, turn(0, i * pi / 3, 0), M.Neon) end
	end,
	garden = function(k) -- цветок
		for i = 0, 4 do k.egg(math.cos(i * pi * 0.4) * 0.34, 0, math.sin(i * pi * 0.4) * 0.34, 0.44, 0.2, 0.44, rgb(255, 150, 195)) end
		k.egg(0, 0.08, 0, 0.36, 0.24, 0.36, GOLD)
	end,
	abyss = function(k) -- ракушка с жемчужиной
		for i = -1, 1 do k.egg(i * 0.26, 0, 0.1 - math.abs(i) * 0.08, 0.34, 0.2, 0.9, rgb(255, 176, 160), turn(0, i * -0.45, 0)) end
		k.egg(0, 0.14, 0.34, 0.3, 0.3, 0.3, WHITE, nil, M.Neon)
	end,
	village = function(k) -- колосок
		k.box(0, 0, 0.1, 0.1, 0.1, 1.1, rgb(214, 160, 60))
		for i = 0, 2 do k.both(function(s) k.egg(s * 0.18, 0.04, -0.4 + i * 0.26, 0.24, 0.18, 0.4, GOLD, turn(0, s * -0.5, 0)) end) end
	end,
	kitchen = function(k) -- конфета
		k.egg(0, 0, 0, 0.66, 0.5, 0.6, rgb(110, 205, 255))
		k.both(function(s) k.egg(s * 0.45, 0, 0, 0.34, 0.16, 0.56, RED) end)
	end,
	attic = function(k) -- пуговица
		k.up(0, 0, 0, 0.2, 0.96, rgb(230, 90, 85)) k.up(0, 0.04, 0, 0.2, 0.66, rgb(250, 130, 120))
		for i = 0, 3 do k.up((i % 2 - 0.5) * 0.26, 0.1, (i // 2 - 0.5) * 0.26, 0.14, 0.14, INK) end
	end,
	mine = function(k) -- самоцвет
		k.box(0, 0.05, 0, 0.62, 0.34, 0.62, rgb(190, 130, 250), turn(0, pi / 4, 0), M.Neon)
		k.box(0, 0.12, 0, 0.36, 0.36, 0.36, rgb(235, 210, 255), turn(0, pi / 4, 0), M.Neon)
	end,
	aul = function(k) -- абрикос с листком
		k.egg(0, 0.06, 0.06, 0.8, 0.5, 0.76, rgb(255, 160, 70)) k.egg(0.24, 0.18, -0.4, 0.5, 0.12, 0.28, GREEN, turn(0, 0.5, 0))
	end,
	iceport = function(k) -- рыбка
		k.egg(0, 0, 0, 0.5, 0.26, 0.86, rgb(255, 130, 90)) k.egg(0, 0, 0.52, 0.56, 0.16, 0.26, rgb(255, 176, 110)) k.egg(0.1, 0.12, -0.24, 0.12, 0.12, 0.12, INK)
	end,
	volcano = function(k) -- огонёк
		k.egg(0, 0, 0.1, 0.72, 0.24, 0.8, rgb(255, 110, 50), nil, M.Neon) k.egg(0, 0.02, -0.34, 0.34, 0.2, 0.6, rgb(255, 150, 60), nil, M.Neon) k.egg(0, 0.1, 0.18, 0.4, 0.2, 0.46, GOLD, nil, M.Neon)
	end,
	airport = function(k) -- самолётик
		k.egg(0, 0, 0, 0.26, 0.24, 1.1, WHITE) k.box(0, 0, 0, 1.1, 0.1, 0.28, rgb(110, 185, 245)) k.box(0, 0.04, 0.42, 0.46, 0.1, 0.18, rgb(255, 160, 80))
	end,
	lunapark = function(k) -- звезда
		for i = 0, 4 do k.box(math.sin(i * pi * 0.4) * 0.24, 0, -math.cos(i * pi * 0.4) * 0.24, 0.24, 0.2, 0.6, GOLD, turn(0, -i * pi * 0.4, 0), M.Neon) end
	end,
}

local function color(c: { number }): Color3
	return rgb(c[1], c[2], c[3])
end

local ParcelModels = {}

function ParcelModels.ornament(id: string, scale: number): PetModel.Body
	return PetModel.make("Ornament", ORNAMENT[id] or ORNAMENT.dock, scale)
end

function ParcelModels.pack(id: string, trait: string, scale: number): PetModel.Body
	local look = ParcelShow.maps[id] or ParcelShow.maps.dock
	local box, ribbon, mark = color(look.box), color(look.ribbon), color(look.mark)
	return PetModel.make("Pack", function(k)
		k.box(0, 0, 0, 1.8, 1.5, 1.4, box)
		if look.kind == "crate" then -- ящик с уголками
			k.both(function(s) k.box(s * 0.82, 0, 0, 0.24, 1.58, 1.48, ribbon) end)
		elseif look.kind == "cross" then -- лента крестом
			k.box(0, 0, 0, 0.32, 1.54, 1.44, ribbon) k.box(0, 0, 0, 1.84, 1.54, 0.32, ribbon)
		elseif look.kind == "dots" then -- в горошек, одна лента
			k.box(-0.5, 0, 0, 0.26, 1.54, 1.44, ribbon)
			for i = 0, 2 do k.egg(0.05 + i % 2 * 0.5, 0.75, -0.42 + i * 0.42, 0.26, 0.08, 0.26, ribbon) k.egg(0.05 + i % 2 * 0.5, -0.42 + i * 0.42, 0.7, 0.26, 0.26, 0.08, ribbon) end
		elseif look.kind == "weave" then -- плетёнка
			for i = -1, 1 do k.box(0, i * 0.46, 0, 1.86, 0.16, 1.46, ribbon) end
		else -- полосы наискось по крышке
			for i = -1, 1 do k.box(i * 0.55, 0, 0, 0.22, 1.54, 1.44, ribbon) end
		end
		k.box(0.58, -0.3, 0.72, 0.46, 0.5, 0.06, WHITE) k.box(0.58, -0.3, 0.75, 0.32, 0.36, 0.06, mark) -- марка сзади: её видит камера
		if trait == "fragile" then -- красный знак «рюмка» и мягкие уголки
			k.box(-0.4, 0, 0.73, 0.66, 0.9, 0.05, WHITE) k.egg(-0.4, 0.18, 0.76, 0.42, 0.4, 0.06, RED) k.box(-0.4, -0.12, 0.76, 0.08, 0.36, 0.06, RED) k.box(-0.4, -0.3, 0.76, 0.34, 0.08, 0.06, RED)
			k.both(function(s) k.egg(s * 0.88, 0.72, 0.68, 0.34, 0.34, 0.34, rgb(255, 170, 180)) k.egg(s * 0.88, 0.72, -0.68, 0.34, 0.34, 0.34, rgb(255, 170, 180)) end)
		elseif trait == "big" then -- светлый обруч
			k.box(0, 0.62, 0, 1.9, 0.12, 1.5, mark, nil, M.Neon) k.box(0, -0.62, 0, 1.9, 0.12, 1.5, mark, nil, M.Neon)
		end
	end, scale * (if trait == "big" then 1.22 else 1))
end

return ParcelModels
