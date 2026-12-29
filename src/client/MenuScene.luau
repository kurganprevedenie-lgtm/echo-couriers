-- Живой фон меню: по дороге едут машины с питомцами за рулём, а за каждой её голубое эхо. Так видно, о чём игра.
-- Одновременно на экране одна машина и одно эхо, поэтому телефону не тяжело.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local Theme = require(Shared:WaitForChild("Theme"))

local MenuScene = {}
local V = Vector3.new
-- машина и кто за рулём
local PASSES = { { "cart", "boltik" }, { "duck", "murka" }, { "cart", "belka" }, { "rocket", "neonik" }, { "cart", "pechenka" }, { "pizza", "hryun" }, { "cart", "zvezdochka" }, { "dragon", "zhora" } }
local SPEED, GAP, PET = 13, 11, 0.95 -- studs в секунду, на сколько отстаёт эхо, рост питомца
local FOV, FAR, LOOK = 30, 40, 7.6 -- камера: дорога внизу экрана

type Rider = { car: SkinModel.Car, pet: PetModel.Body }

local function ghost(body: PetModel.Body)
	for _, piece in body.pieces do
		if piece.part.Transparency < 1 then
			piece.part.Color, piece.part.Material, piece.part.Transparency = Theme.Echo.Color, Enum.Material.Neon, 0.5
		end
	end
end

local function rider(parent: Instance, pass: { string }, echo: boolean): Rider
	local r = { car = SkinModel.new(pass[1]), pet = PetModel.new(pass[2], PET) }
	if echo then
		ghost(r.car.body)
		ghost(r.pet)
	end
	r.car.body.model.Parent, r.pet.model.Parent = parent, parent
	return r
end

-- Где машина через t секунд: едет слева направо, на кочке подпрыгивает.
local function pose(r: Rider, t: number, edge: number, side: number)
	local x = -edge + t * SPEED
	local jump = math.max(1 - math.abs(x - 3) / 4, 0)
	local hop = math.sin(jump * math.pi / 2) * 2.4
	local lean = CFrame.Angles(math.clamp((3 - x) / 4, -1, 1) * (if jump > 0 then 0.22 else 0), 0, 0)
	local place = CFrame.new(x * side, hop, 0) * CFrame.Angles(0, side * -math.pi / 2, 0) * lean
	SkinModel.pose(r.car, place, t, 1, nil, if jump > 0 then "thrill" else "calm")
	PetModel.pose(r.pet, place * CFrame.new(0, r.car.seat, 0), t, if jump > 0 then 1.6 else 0.5)
end

-- Возвращает функцию, которая всё останавливает. Окно удаляется вместе с меню.
function MenuScene.new(parent: Instance): () -> ()
	local view = Instance.new("ViewportFrame")
	view.Name = "Road"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(175, 180, 205), Color3.fromRGB(255, 246, 230), V(-0.4, -1, 0.8)
	local camera = Instance.new("Camera")
	camera.FieldOfView = FOV
	camera.CFrame = CFrame.lookAt(V(0, LOOK + 3, -FAR), V(0, LOOK, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	local function strip(size: Vector3, at: Vector3, color: Color3, neon: boolean?)
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.Position, p.Color = true, size, at, color
		p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Parent = view
	end
	strip(V(120, 1, 9), V(0, -0.5, 0), Color3.fromRGB(38, 50, 92))
	strip(V(120, 0.3, 0.4), V(0, 0.1, -4.4), Color3.fromRGB(110, 215, 255), true)
	strip(V(2.4, 0.5, 5), V(0, 0.1, 0), Color3.fromRGB(255, 154, 53)) -- кочка посередине
	view.Parent = parent

	local number, started = 0, 0
	local real: Rider?, echo: Rider? = nil, nil
	local clock = 0
	local link = RunService.RenderStepped:Connect(function(dt)
		local size = view.AbsoluteSize
		if size.Y < 1 then
			return
		end
		clock += math.min(dt, 0.1)
		local edge = math.tan(math.rad(FOV / 2)) * FAR * size.X / size.Y + 7
		local t = clock - started
		if not real or t * SPEED > edge * 2 + GAP then
			for _, r in { real, echo } do
				r.car.body.model:Destroy()
				r.pet.model:Destroy()
			end
			number += 1
			local pass = PASSES[(number - 1) % #PASSES + 1]
			real, echo = rider(view, pass, false), rider(view, pass, true)
			started, t = clock, 0
		end
		local side = if number % 2 == 1 then 1 else -1 -- туда и обратно по очереди
		pose(real :: Rider, t, edge, side)
		pose(echo :: Rider, t - GAP / SPEED, edge, side)
	end)
	return function()
		link:Disconnect()
	end
end

return MenuScene
