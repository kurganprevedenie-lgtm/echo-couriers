-- Вещи и значки жителей: метла, лейка, книга, мячики, фотоаппарат, табуретка. Стоят перед жителем, лицо в -Z, рост жителя около 4 studs.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local M = Enum.Material
local rgb, turn = Color3.fromRGB, CFrame.Angles
local pi = math.pi
local WHITE, GOLD, WOOD, INK = rgb(250, 250, 252), rgb(255, 208, 92), rgb(156, 108, 68), rgb(52, 56, 82)
local TONES = { rgb(240, 100, 104), rgb(92, 170, 240), rgb(250, 190, 80), rgb(120, 200, 130) }

local PROPS = {}
function PROPS.sweep(k)
	k.g("tool")
	k.up(0, 2.1, -1.5, 3, 0.18, WOOD)
	k.up(0, 0.45, -1.5, 0.8, 0.85, GOLD)
	k.up(0, 0.85, -1.5, 0.16, 0.9, rgb(220, 90, 80))
end
function PROPS.water(k, c)
	k.g("tool")
	k.up(0.7, 1.9, -1.6, 0.9, 0.95, c)
	k.box(0.7, 2, -2.35, 0.18, 0.18, 1, c, turn(-0.5, 0, 0))
	k.egg(0.7, 2.25, -2.85, 0.4, 0.4, 0.3, WHITE)
	k.box(0.7, 2.5, -1.6, 0.14, 0.3, 0.9, INK)
	for i = 0, 3 do k.egg(0.55 + (i % 2) * 0.3, 1.7 - i * 0.42, -3.1 - i * 0.06, 0.16, 0.3, 0.16, rgb(150, 215, 255), nil, M.Neon, 0.2) end
	k.g("body")
	k.up(0.7, 0.35, -3.1, 0.7, 0.8, WOOD)
	k.egg(0.7, 0.95, -3.1, 0.7, 0.7, 0.5, rgb(255, 140, 180))
	k.egg(0.7, 0.95, -3.35, 0.28, 0.28, 0.2, GOLD)
end
function PROPS.read(k, c)
	k.both(function(s)
		k.box(s * 0.5, 2, -1.45, 0.95, 0.1, 1.2, c, turn(0.7, 0, s * 0.18))
		k.box(s * 0.47, 2.07, -1.42, 0.86, 0.08, 1.08, WHITE, turn(0.7, 0, s * 0.18))
	end)
	k.g("tool")
	k.box(0.42, 2.18, -1.4, 0.8, 0.03, 1, rgb(255, 250, 230), turn(0.7, 0, 0.18))
end
function PROPS.juggle(k)
	for i = 1, 3 do
		k.g("ball" .. i)
		k.egg(0, 2.4, -1.4, 0.62, 0.62, 0.62, TONES[i])
	end
end
function PROPS.photo(k)
	k.box(0, 3, -1.5, 1.2, 0.8, 0.6, INK)
	k.tube(0, 3, -1.95, 0.4, 0.56, 0.56, rgb(120, 126, 160), turn(0, pi / 2, 0))
	k.tube(0, 3, -2.17, 0.08, 0.4, 0.4, rgb(130, 215, 255), turn(0, pi / 2, 0), M.Neon)
	k.box(0.35, 3.48, -1.5, 0.3, 0.18, 0.3, rgb(240, 90, 90))
end
function PROPS.sit(k, c)
	k.up(0, 0.65, 0.2, 0.3, 1.9, c)
	for i = 0, 2 do k.up(math.cos(i * 2.1) * 0.6, 0.27, 0.2 + math.sin(i * 2.1) * 0.6, 0.55, 0.2, WOOD) end
end

-- Значки над головой: стоят лицом к камере, центр в нуле.
local ICONS = {}
function ICONS.heart(k)
	k.both(function(s) k.egg(s * 0.3, 0.2, 0, 0.75, 0.75, 0.35, rgb(255, 100, 130), nil, M.Neon) end)
	k.box(0, -0.12, 0, 0.72, 0.72, 0.3, rgb(255, 100, 130), turn(0, 0, pi / 4), M.Neon)
end
function ICONS.parcel(k)
	k.box(0, 0, 0, 1.1, 0.9, 0.5, rgb(224, 170, 108))
	k.box(0, 0, 0, 0.24, 0.94, 0.54, rgb(96, 214, 200), nil, M.Neon)
end
function ICONS.note(k)
	k.egg(-0.2, -0.4, 0, 0.6, 0.45, 0.3, rgb(130, 220, 255), nil, M.Neon)
	k.box(0.06, 0.15, 0, 0.12, 1.1, 0.12, rgb(130, 220, 255), nil, M.Neon)
	k.box(0.3, 0.6, 0, 0.55, 0.22, 0.12, rgb(130, 220, 255), turn(0, 0, -0.35), M.Neon)
end
function ICONS.shock(k)
	k.egg(0, 0.35, 0, 0.42, 1.1, 0.35, rgb(255, 190, 70), nil, M.Neon)
	k.egg(0, -0.5, 0, 0.4, 0.4, 0.35, rgb(255, 190, 70), nil, M.Neon)
end

local ChoreProps = {}
local function finish(body: PetModel.Body): PetModel.Body
	for _, piece in body.pieces do
		piece.part.CastShadow = false
	end
	return body
end
function ChoreProps.new(act: string, seed: number): PetModel.Body
	local body = PetModel.make("Prop", function(k)
		PROPS[act](k, TONES[seed % #TONES + 1])
	end, 1)
	body.pivots = { tool = if act == "read" then Vector3.new(0, 2, -1.4) elseif act == "water" then Vector3.new(0.7, 2, -1.6) else Vector3.new(0, 3.4, -1.3), ball1 = Vector3.zero, ball2 = Vector3.zero, ball3 = Vector3.zero }
	return finish(body)
end
function ChoreProps.icon(kind: string): PetModel.Body
	return finish(PetModel.make("Icon", ICONS[kind], 1))
end
return ChoreProps
