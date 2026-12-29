-- Машина-скин под персонажем: у своего робота и у соперников в гонке. Только картинка, на езду и удары не влияет.
-- Какая машина надета, сервер пишет в атрибут игрока Skin.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local SkinModel = require(Shared:WaitForChild("SkinModel"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local FLOOR = CFrame.new(0, -1.5, 0) -- пол на 1.5 studs ниже центра робота
local FX = {
	fire = { "rbxasset://textures/particles/fire_main.dds", Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 80, 30), 1.6, 9, 24 },
	ice = { "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(235, 250, 255), Color3.fromRGB(110, 180, 255), 1.3, 9, 22 },
	foam = { "rbxasset://textures/particles/sparkles_main.dds", Color3.new(1, 1, 1), Color3.fromRGB(180, 230, 255), 0.8, 3, 8 },
	spark = { "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(255, 240, 150), Color3.fromRGB(130, 255, 210), 0.9, 4, 10 },
}

type Crew = { root: BasePart, owner: Player, car: SkinModel.Car?, raised: { [Weld]: CFrame }, fx: { Instance }, links: { RBXScriptConnection }, last: Vector3, run: number }
local crews: { [BasePart]: Crew } = {}

local function strip(crew: Crew)
	if crew.car then
		crew.car.body.model:Destroy()
		crew.car = nil
	end
	for _, piece in crew.fx do
		piece:Destroy()
	end
	table.clear(crew.fx)
	for weld, rest in crew.raised do
		weld.C0 = rest
	end
	table.clear(crew.raised)
end

local function dress(crew: Crew)
	strip(crew)
	-- TrySkin: примерка, её видит только сам игрок
	local id = crew.owner:GetAttribute("TrySkin") or crew.owner:GetAttribute("Skin") or ""
	local seat = 0
	if SkinModel.has(id) then
		local car = SkinModel.new(id)
		for _, piece in car.body.pieces do
			piece.part.CastShadow = false
		end
		car.body.model.Name = "SkinCar"
		car.body.model.Parent = world
		crew.car = car
		seat = car.seat
		-- Обычный робот-курьер тоже встаёт на машину.
		for _, p in crew.root:GetChildren() do
			local weld = p:IsA("BasePart") and p:FindFirstChildWhichIsA("Weld")
			if weld then
				crew.raised[weld] = weld.C0
				weld.C0 = CFrame.new(0, seat, 0) * weld.C0
			end
		end
		for _, fx in car.fx do
			local look = FX[fx.kind]
			local at = Instance.new("Attachment")
			at.CFrame = FLOOR * CFrame.new(fx.at)
			at.Parent = crew.root
			local e = Instance.new("ParticleEmitter")
			e.Texture = look[1]
			e.Color = ColorSequence.new(look[2], look[3])
			e.Size = NumberSequence.new(look[4], 0)
			e.Lifetime = NumberRange.new(0.35, 0.6)
			e.Speed = NumberRange.new(look[5] * 0.6, look[5])
			e.Rate = look[6]
			e.LightEmission = 0.7
			-- Огонь летит от машины: у ракеты назад, у дракона вперёд.
			if fx.kind == "fire" or fx.kind == "ice" then
				e.EmissionDirection = if fx.at.Z > 0 then Enum.NormalId.Back else Enum.NormalId.Front
			end
			e.Parent = at
			table.insert(crew.fx, at)
		end
	end
	crew.root:SetAttribute("Seat", seat) -- Costume.client.luau поднимает персонажа на эту высоту
end

local function add(root: Instance)
	if root.Name ~= "Robot" or not root:IsA("BasePart") or root:GetAttribute("Echo") or crews[root] then
		return
	end
	local id = root:GetAttribute("UserId")
	local owner = if id then Players:GetPlayerByUserId(id) else Players.LocalPlayer
	if not owner then
		return
	end
	local crew
	crew = {
		root = root, owner = owner, car = nil, raised = {}, fx = {}, last = root.Position, run = 0,
		links = {},
	} :: Crew
	crews[root] = crew
	for i, name in { "Skin", "TrySkin" } do
		crew.links[i] = owner:GetAttributeChangedSignal(name):Connect(function() dress(crew) end)
	end
	dress(crew)
end
local function remove(root: Instance)
	local crew = crews[root :: BasePart]
	if crew then
		crews[root :: BasePart] = nil
		for _, link in crew.links do
			link:Disconnect()
		end
		strip(crew)
	end
end

world.ChildAdded:Connect(add)
workspace.ChildAdded:Connect(function(child)
	if child:GetAttribute("UserId") then
		add(child)
	end
end)
world.ChildRemoved:Connect(remove) -- взорвалась: машина прячется вместе с роботом
workspace.ChildRemoved:Connect(remove)
for _, child in world:GetChildren() do
	add(child)
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	for _, crew in crews do
		local car = crew.car
		if car then
			local at = crew.root.CFrame
			local speed = (at.Position - crew.last).Magnitude / math.max(dt, 1e-3)
			crew.last = at.Position
			crew.run += (math.min(speed / 32, 1) - crew.run) * math.min(dt * 8, 1)
			SkinModel.pose(car, at * FLOOR, now, crew.run)
		end
	end
end)
