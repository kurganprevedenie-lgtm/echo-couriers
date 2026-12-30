-- Как выглядит водитель «Облавы» (klarik9107): вместо робота бежит житель карты, посылки едут за ним на прицепе.
-- Кто бывает: ChaseCrew.luau. Только картинка.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = Shared:WaitForChild("Characters")
local Riders = require(Shared:WaitForChild("Riders"))

local HEIGHT, WIDTH = 6, 5.6 -- под этот размер подгоняем персонажа
local TRAILER = CFrame.new(0, -1.7, 3.6) -- где стопка посылок, если считать от стопки на роботе
local rgb = Color3.fromRGB
local V = Vector3.new

local ChaseRider = {}

local function load(id: string): Model?
	local file = Characters:FindFirstChild(id)
	if not file then
		return nil
	end
	local ok, result = pcall(function()
		local made = if file:IsA("ModuleScript") then (require(file) :: any)() else file:Clone()
		local model = made
		if not made:IsA("Model") then
			model = Instance.new("Model")
			made.Parent = model
		end
		for _, d in model:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		model.PrimaryPart = nil
		local _, size = model:GetBoundingBox()
		model:ScaleTo(model:GetScale() * math.min(HEIGHT / size.Y, WIDTH / math.max(size.X, size.Z)) * math.min(Riders.get(id).size, 1.1))
		local box, scaled = model:GetBoundingBox()
		model.WorldPivot = CFrame.new(box.Position - V(0, scaled.Y / 2, 0)) -- точка под ногами
		return model
	end)
	if not ok then
		warn(`Персонаж {id} не загрузился: {result}`)
		return nil
	end
	return result
end

-- Прицеп: доска, бортик, два колеса и дышло.
local function trailer(): Model
	local m = Instance.new("Model")
	m.Name = "Trailer"
	local function add(shape: string, size: Vector3, place: CFrame, color: Color3)
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size, p.CFrame, p.Color, p.Material = size, place, color, Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Parent = m
	end
	add("Block", V(2.4, 0.3, 2.6), CFrame.new(0, 1.1, 4.5), rgb(196, 134, 78))
	add("Block", V(2.5, 0.5, 0.2), CFrame.new(0, 1.35, 5.85), rgb(255, 206, 78))
	add("Block", V(0.22, 0.22, 2.4), CFrame.new(0, 1.05, 2.3), rgb(60, 66, 88))
	for _, s in { -1, 1 } do
		add("Cylinder", V(0.4, 1.5, 1.5), CFrame.new(s * 1.45, 0.75, 4.6), rgb(38, 44, 60))
		add("Cylinder", V(0.46, 0.6, 0.6), CFrame.new(s * 1.45, 0.75, 4.6), rgb(255, 206, 78))
	end
	m.WorldPivot = CFrame.new()
	return m
end

function ChaseRider.new(world: Instance, robot: BasePart)
	local shell: { [BasePart]: number } = {} -- детали робота и их прозрачность
	for _, p in robot:GetChildren() do
		if p:IsA("BasePart") then
			shell[p] = p.Transparency
		end
	end
	local kept: { [string]: Model } = {} -- уже загруженные: при выборе туда-сюда не собираем заново
	local solid: { [BasePart]: number } = {}
	local model: Model? = nil
	local cart = trailer()
	local phase, faint = 0, false

	return {
		set = function(id: string)
			if model then
				model.Parent = nil
				for p, alpha in solid do
					p.Transparency = alpha
				end
			end
			model, faint = nil, false
			table.clear(solid)
			if id ~= "" then
				local new = kept[id] or load(id)
				if new then
					kept[id], model = new, new
					new.Parent = world
					for _, p in new:GetDescendants() do
						if p:IsA("BasePart") then
							solid[p] = p.Transparency
						end
					end
				end
			end
			cart.Parent = if model then world else nil
			for p, alpha in shell do
				p.Transparency = if model then 1 else alpha
			end
		end,

		-- Возвращает, откуда растёт стопка посылок.
		update = function(place: CFrame, speed: number, dim: boolean, dt: number): CFrame
			-- Призрак и робот в кустах полупрозрачные. Основу робота не трогаем: она невидимая.
			if dim ~= faint then
				faint = dim
				local parts: any = if model then solid else shell
				for p, alpha in parts do
					p.Transparency = if dim then math.max(alpha, 0.5) else alpha
				end
			end
			if not model then
				return place
			end
			phase += math.min(speed, 40) * 0.42 * dt
			local power = math.min(speed / 12, 1)
			local ground = place * CFrame.new(0, -1.5, 0)
			-- На месте дышит, на ходу переваливается с ноги на ногу.
			local hop = math.abs(math.sin(phase)) * 0.4 * power + 0.06 * (1 + math.sin(os.clock() * 2.4)) * (1 - power)
			model:PivotTo(ground * CFrame.new(0, hop, 0) * CFrame.Angles(-0.07 * power, 0, math.sin(phase) * 0.11 * power))
			cart:PivotTo(ground)
			return place * TRAILER
		end,
	}
end

return ChaseRider
