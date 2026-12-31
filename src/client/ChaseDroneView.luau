-- Как дроны выглядят на дороге: люк, из которого выезжают, «!» и «?», лёд, звёздочки, испуг и лужи Липучки.
-- Файл графики (klarik9107). Куда ехать, решает src/shared/ChaseDrones.luau.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Drones = require(Shared:WaitForChild("ChaseDrones"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local badge = require(script.Parent:WaitForChild("ChaseBadges"))
local Chase = require(Shared:WaitForChild("Chase"))
local ChaseView = require(script.Parent:WaitForChild("ChaseView"))
local setText = require(script.Parent:WaitForChild("SetText"))

local rgb = Color3.fromRGB
local UP = CFrame.Angles(0, 0, math.pi / 2)
local FAR = 170 -- дальше от робота дронов не двигаем: их всё равно не видно

local ChaseDroneView = {}

type Look = { model: Model, mark: TextLabel, ice: Part, stars: { Part }, hatch: { Part }, lift: number }

function ChaseDroneView.new(world: Instance): (Drones.Pack, boolean) -> ()
	local folder = Instance.new("Folder")
	folder.Name = "Drones"
	folder.Parent = world

	local function part(shape: Enum.PartType, size: Vector3, color: Color3, material: Enum.Material, alpha: number): Part
		local p = Instance.new("Part")
		p.Shape, p.Size, p.Color, p.Material, p.Transparency = shape, size, color, material, alpha
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		return p
	end

	local function build(d: Drones.Drone): Look
		local size = d.kind.size
		local model = ChaseView.drone(d.kind.id, size)
		badge(model, size, Chase.district(d.home[1], d.home[2])) -- у каждого района своя бригада
		model.Parent = folder
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(4, 4)
		gui.StudsOffsetWorldSpace = Vector3.new(0, 6 * size + (if d.kind.flies then 1 else 0), 0)
		gui.MaxDistance = 220
		gui.Parent = model.PrimaryPart
		local mark = Instance.new("TextLabel")
		mark.Size = UDim2.fromScale(1, 1)
		mark.BackgroundTransparency = 1
		mark.Font = Enum.Font.GothamBlack
		mark.TextScaled = true
		mark.TextStrokeTransparency = 0
		mark.Text = ""
		mark.Parent = gui
		local stars = {}
		for n = 1, 3 do
			stars[n] = part(Enum.PartType.Ball, Vector3.one * 0.9, rgb(255, 224, 90), Enum.Material.Neon, 0)
		end
		return {
			model = model, mark = mark, stars = stars, lift = if d.kind.flies then 9 else 0,
			ice = part(Enum.PartType.Block, Vector3.new(4.6, 5, 5) * size, rgb(150, 225, 255), Enum.Material.Glass, 0.45),
			hatch = {
				part(Enum.PartType.Cylinder, Vector3.new(0.14, 9, 9), rgb(255, 90, 70), Enum.Material.Neon, 0.2),
				part(Enum.PartType.Cylinder, Vector3.new(0.2, 7.6, 7.6), rgb(26, 28, 40), Enum.Material.SmoothPlastic, 0),
			},
		}
	end

	local looks: { [Drones.Drone]: Look } = {}
	local function remove(look: Look)
		look.model:Destroy()
		look.ice:Destroy()
		for _, list in { look.stars, look.hatch } do
			for _, p in list do
				p:Destroy()
			end
		end
	end

	-- Лужи: каждая из трёх кругов, переставляются с места на место.
	local puddles: { Model } = {}
	for n = 1, Drones.PUDDLES do
		local model = Instance.new("Model")
		for k, spot in { { 0, 0, 5.4 }, { 2, 1.2, 2.6 }, { -1.8, -1.4, 3 } } do
			local p = part(Enum.PartType.Cylinder, Vector3.new(0.2, spot[3], spot[3]), rgb(90, 210, 90), Enum.Material.SmoothPlastic, 0.15)
			p.CFrame = CFrame.new(spot[1], 0.12 + k * 0.01, spot[2]) * UP
			p.Parent = model
		end
		model.WorldPivot = CFrame.identity
		puddles[n] = model
	end

	local endAge = 0
	-- ending: "win" игрок победил, дроны выключились; "lose" поймали, ближние дроны пляшут вокруг него.
	return function(pack: Drones.Pack, moving: boolean, ending: string?, at: Vector3?, dt: number?)
		local t = os.clock()
		endAge = if ending then endAge + (dt or 0) else 0
		local dance = {}
		if ending == "lose" and at then
			local list = {}
			for _, d in pack.drones do
				if d.wait <= 0 and (d.x - at.X) ^ 2 + (d.z - at.Z) ^ 2 < 140 ^ 2 then
					table.insert(list, d)
				end
			end
			table.sort(list, function(a, b)
				return (a.x - at.X) ^ 2 + (a.z - at.Z) ^ 2 < (b.x - at.X) ^ 2 + (b.z - at.Z) ^ 2
			end)
			for n = 1, math.min(#list, 5) do
				dance[list[n]] = n
			end
		end
		local alive = {}
		local camera = workspace.CurrentCamera.CFrame.Position
		for _, d in pack.drones do
			alive[d] = true
			local look = looks[d]
			if not look then
				look = build(d)
				looks[d] = look
			end
			local mood = if moving then d.mood else "calm"
			local near = math.abs(d.x - camera.X) < FAR and math.abs(d.z - camera.Z) < FAR
			local up = d.wait > 0 and d.kind.flies ~= true
			-- Из люка поднимается за последние полсекунды, до этого люк мигает.
			local rise = if d.wait > 0 then math.clamp(1 - d.wait / 0.5, 0, 1) else 1
			look.model.Parent = if near and rise > 0 then folder else nil
			for n, p in look.hatch do
				local open = near and d.wait > 0 and d.wait < 2.2 and (n == 2 or math.floor(t * 6) % 2 == 0)
				p.Parent = if open then folder else nil
				if open then
					p.CFrame = CFrame.new(d.x, 0.2 + n * 0.05, d.z) * UP
				end
			end
			if near then
				local height = look.lift + (if up then (rise - 1) * 5 else 0)
				local sway = 0
				if mood == "chase" or mood == "calm" or mood == "search" then
					height += (if d.kind.flies then 0.8 else 0.4) * math.sin(pack.clock * 5 + d.home[1] + d.kind.size)
				elseif mood == "flee" then
					sway = if calm() then 0 else 0.3 * math.sin(t * 40) -- дрожит
				end
				local yaw = d.yaw + (if mood == "stun" then math.sin(t * 6) * 0.5 else 0)
				local place = CFrame.new(d.x + sway, height, d.z) * CFrame.Angles(0, yaw, 0)
				if dance[d] and at then
					-- Подлетает по дуге над крышами и кружит.
					local k = math.clamp(endAge / 1.4, 0, 1)
					k = k * k * (3 - 2 * k)
					local a = dance[d] * math.pi * 2 / 5 + (if calm() then 0 else t * 0.6)
					local spot = Vector3.new(at.X + math.cos(a) * 7, height + (if calm() then 0 else math.abs(math.sin(t * 4 + dance[d])) * 1.4), at.Z + math.sin(a) * 7)
					local here = Vector3.new(d.x, height, d.z):Lerp(spot, k) + Vector3.new(0, math.sin(k * math.pi) * 16, 0)
					place = CFrame.lookAt(here, Vector3.new(at.X, here.Y, at.Z))
				elseif ending == "win" then
					-- Выключился: осел на дорогу и накренился.
					local k = math.clamp(endAge / 0.8, 0, 1)
					place = CFrame.new(d.x, height * (1 - k) + 0.2 * k, d.z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, 0.32 * k * (if d.home[1] % 2 == 0 then 1 else -1))
				end
				look.model:PivotTo(place)
				look.ice.Parent = if mood == "ice" then folder else nil
				if mood == "ice" then
					look.ice.CFrame = place * CFrame.new(0, 2.4 * d.kind.size, 0)
				end
				for n, star in look.stars do
					star.Parent = if mood == "stun" then folder else nil
					if mood == "stun" then
						local a = t * 5 + n * math.pi * 2 / 3
						star.Position = Vector3.new(d.x + math.cos(a) * 2, height + 5.5 * d.kind.size, d.z + math.sin(a) * 2)
					end
				end
				setText(look.mark, if ending == "win" then "z z" elseif dance[d] then "♪" elseif mood == "chase" then "!" elseif mood == "search" then "?" else "")
				look.mark.TextColor3 = if mood == "chase" then rgb(255, 80, 70) else rgb(255, 214, 90)
			else
				look.ice.Parent = nil
				for _, star in look.stars do
					star.Parent = nil
				end
			end
		end
		for d, look in looks do
			if not alive[d] then
				remove(look)
				looks[d] = nil
			end
		end
		for n, model in puddles do
			local puddle = pack.puddles[n]
			model.Parent = if puddle then folder else nil
			if puddle then
				model:PivotTo(CFrame.new(puddle.x, 0, puddle.z) * CFrame.Angles(0, puddle.x, 0))
			end
		end
	end
end

return ChaseDroneView
