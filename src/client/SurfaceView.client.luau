-- Реалистичные материалы (klarik9107): вместо гладкого пластика камень, дерево, ржавчина, листва. Какой кому, решает src/shared/Surface.luau.
-- Есть в MaterialService свой материал Echo_<имя> (docs/materials.md): берём его. Нет: PBR-материал самого Roblox.
-- Детали карты не пересоздаём: меняем только материал и чуть-чуть оттенок. Имена, размеры и столкновения прежние.
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Surface = require(Shared:WaitForChild("Surface"))
local PbrMaps = require(Shared:WaitForChild("PbrMaps"))
local Pace = require(Shared:WaitForChild("Pace"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
-- Земля и дома карты. Остальное: вещи, машинки и украшения.
local GROUND = { Abyss = true, Garden = true, Kitchen = true, Attic = true, Mine = true, Aul = true, IcePort = true, Volcano = true, Airport = true, Lunapark = true, Moscow = true, City = true, Far = true }
local TOYS = { Decor = true, Lamps = true, Traffic = true, Heaps = true, Doorstep = true, StartGate = true, MapLife = true, Wind = true }
local BATCH = 350 -- деталей за кадр

local pace, weak = Pace.new(), false
local id, ticket = "", 0

local function phone(): boolean
	return UserInput.TouchEnabled and not UserInput.MouseEnabled
end

local function dress(p: BasePart, toy: boolean)
	if p:GetAttribute("Dressed") or p.Transparency > 0.3 or p:FindFirstChildOfClass("SurfaceAppearance") or p:IsA("MeshPart") and (p :: MeshPart).TextureID ~= "" then
		return
	end
	p:SetAttribute("Dressed", true)
	local c, s = p.Color, p.Size
	local mesh = p:FindFirstChildOfClass("SpecialMesh")
	local round = mesh ~= nil and mesh.MeshType == Enum.MeshType.Sphere or p:IsA("Part") and p.Shape == Enum.PartType.Ball
	local name = Surface.pick(id, p.Material.Name, c.R, c.G, c.B, s.X, s.Y, s.Z, round, toy)
	if not name or p.Name == "Glow" then
		return
	end
	local own = MaterialService:FindFirstChild("Echo_" .. name) -- свой материал с картами, если он уже загружен
	if own then
		p.Material, p.MaterialVariant = (own :: MaterialVariant).BaseMaterial, own.Name
	elseif p.Material == Enum.Material.SmoothPlastic or p.Material == Enum.Material.Plastic then
		p.Material = (Enum.Material :: any)[PbrMaps.kinds[name].base]
	end
	local lift = Surface.LIFT[name]
	if lift then -- эти материалы Roblox темнит сам: возвращаем живой цвет
		c = Color3.new(math.min(c.R * lift + 0.03, 1), math.min(c.G * lift + 0.03, 1), math.min(c.B * lift, 1))
		p.Color = c
	end
	if not toy and round and not (s.Y < 2.2 and s.X > 3 and s.Z > 3) then -- только круглое: у стен и плит на стыках разный тон мигал бы
		local at = p.Position
		local r, g, b = Surface.tint(c.R, c.G, c.B, at.X, at.Z, 0)
		p.Color = Color3.new(r, g, b)
	end
end

local function sweep()
	local mine, count = ticket, 0
	local function folder(root: Instance, toy: boolean): boolean
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				dress(d, toy)
				count += 1
				if count % BATCH == 0 then
					task.wait()
					if mine ~= ticket then
						return false
					end
				end
			end
		end
		return true
	end
	for _, top in workspace:GetChildren() do
		if (GROUND[top.Name] or TOYS[top.Name]) and not folder(top, not GROUND[top.Name]) then
			return
		end
	end
	for _, child in world:GetChildren() do
		if child.Name:find("^Village") and not folder(child, false) then
			return
		elseif child:IsA("BasePart") and (child.Name == "Floor" or child.Name == "Wall") then
			dress(child, false)
		end
	end
end

local wait, passes = 0, 0
RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 1
	local tier = Config.tier(phone(), weak)
	if Config.Enabled and Lighting.GlobalShadows ~= tier.shadows then
		Lighting.GlobalShadows = tier.shadows -- телефон не справляется: сначала убираем тени
	end
	if world:GetAttribute("Menu") == true or not Config.tier(phone(), false).variants then
		return
	end
	if id ~= Level.id then
		id = Level.id
		ticket += 1
		passes = 0
	end
	-- Карта строится по частям, поэтому проходим несколько раз, потом изредка: вдруг появилось новое.
	passes += 1
	if passes <= 5 or passes % 12 == 0 then
		task.spawn(sweep)
	end
end)
