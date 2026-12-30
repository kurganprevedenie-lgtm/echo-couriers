-- Как выглядит водитель «Облавы» (klarik9107): вместо робота бежит житель карты, посылки едут за ним на прицепе.
-- Кто бывает: ChaseCrew.luau. Только картинка.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = Shared:WaitForChild("Characters")
local Riders = require(Shared:WaitForChild("Riders"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local HEIGHT, WIDTH = 6, 5.6 -- под этот размер подгоняем персонажа
local TRAILER = CFrame.new(0, -1.7, 3.6) -- где стопка посылок, если считать от стопки на роботе
local rgb = Color3.fromRGB
local V = Vector3.new

local ChaseRider = {}

-- pose: idle стоит, run едет, dash рывок, show красуется перед стартом, win победа, lose поймали насовсем.
export type Move = { pose: string, speed: number, turn: number, dim: boolean, dt: number }

-- Что крутим отдельно от тела. Сустав: верх руки, основание крыла, низ головы.
type Limb = { part: BasePart, offset: CFrame }
type Group = { name: string, joint: CFrame, limbs: { Limb } }
local MOVING = { Arm_L = true, Arm_R = true, Wing_L = true, Wing_R = true, Head = true, Eye_Neon = true }

local function groups(model: Model): { Group }
	local feet = model:GetPivot():Inverse()
	local found: { [string]: Group } = {}
	local low, high = {} :: { [string]: Vector3 }, {} :: { [string]: Vector3 }
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and MOVING[p.Name] then
			local name = if p.Name == "Eye_Neon" then "Head" else p.Name
			local offset = feet * p.CFrame
			local group = found[name]
			if not group then
				group = { name = name, joint = CFrame.identity, limbs = {} }
				found[name] = group
				low[name], high[name] = Vector3.one * 1e6, Vector3.one * -1e6
			end
			table.insert(group.limbs, { part = p, offset = offset })
			low[name] = low[name]:Min(offset.Position)
			high[name] = high[name]:Max(offset.Position)
		end
	end
	local list = {}
	for name, group in found do
		local a, b = low[name], high[name]
		local mid = (a + b) / 2
		-- Сустав у тела: ближний к середине край по X.
		local near = if math.abs(a.X) < math.abs(b.X) then a.X else b.X
		group.joint = CFrame.new(if name == "Head" then V(mid.X, a.Y, mid.Z) elseif string.sub(name, 1, 3) == "Arm" then V(near, b.Y, mid.Z) else V(near, mid.Y, mid.Z))
		table.insert(list, group)
	end
	return list
end

-- Поворот сустава. swing от -1 до 1 качается с шагом.
local function bend(name: string, pose: string, swing: number, power: number, t: number): CFrame
	local side = if string.sub(name, -1) == "L" then -1 else 1
	if name == "Head" then
		if pose == "lose" then
			return CFrame.Angles(-0.3, 0.12 * math.sin(t * 1.4), 0)
		elseif pose == "win" or pose == "show" then
			return CFrame.Angles(0.06, 0.14 * math.sin(t * 2.2), 0.08 * math.sin(t * 3))
		end
		return CFrame.Angles(-0.05 * power, 0, -swing * 0.07 * power)
	elseif string.sub(name, 1, 4) == "Wing" then
		local fast = if pose == "lose" then 0.1 else 0.35
		return CFrame.Angles(0, side * fast * math.sin(t * (if pose == "lose" then 2 else 16)), 0)
	end
	if pose == "win" then -- машет поднятыми руками
		return CFrame.Angles(1.1 + 0.3 * math.sin(t * 7 + side), 0, side * 0.35)
	elseif pose == "show" then -- одной рукой приветствует
		return if side == 1 then CFrame.Angles(0.9 + 0.25 * math.sin(t * 5), 0, 0.2) else CFrame.Angles(0.05 * math.sin(t * 2), 0, 0)
	elseif pose == "lose" then
		return CFrame.Angles(-0.12, 0, -side * 0.08)
	elseif pose == "dash" then
		return CFrame.Angles(-0.7, 0, side * 0.15)
	end
	return CFrame.Angles(side * swing * 0.4 * power, 0, 0)
end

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
	local joints: { [Model]: { Group } } = {}
	local kept: { [string]: Model } = {} -- уже загруженные: при выборе туда-сюда не собираем заново
	local solid: { [BasePart]: number } = {}
	local model: Model? = nil
	local cart = trailer()
	local phase, faint = 0, false
	local lean, pitch, facing = 0, 0, 0 -- плавные наклон, рывок и разворот к камере
	-- Звёздочки над пойманным.
	local stars: { Part } = {}
	for n = 1, 3 do
		local p = Instance.new("Part")
		p.Shape, p.Size = Enum.PartType.Ball, Vector3.one * 0.7
		p.Color, p.Material = rgb(255, 226, 110), Enum.Material.Neon
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		stars[n] = p
	end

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
					joints[new] = joints[new] or groups(new)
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

		-- Ставит водителя на место. Возвращает, откуда растёт стопка посылок.
		update = function(place: CFrame, move: Move): CFrame
			local t, dt, pose = os.clock(), move.dt, move.pose
			-- Призрак и робот в кустах полупрозрачные. Основу робота не трогаем: она невидимая.
			if move.dim ~= faint then
				faint = move.dim
				local parts: any = if model then solid else shell
				for p, alpha in parts do
					p.Transparency = if faint then math.max(alpha, 0.5) else alpha
				end
			end
			local ending = pose == "win" or pose == "lose"
			local soft = math.min(dt * 7, 1)
			facing += ((if pose == "show" or ending then 1 else 0) - facing) * soft
			lean += (move.turn * 0.16 - lean) * soft
			pitch += ((if pose == "dash" then -0.28 elseif pose == "lose" then -0.16 else 0) - pitch) * soft
			phase += math.min(move.speed, 40) * 0.42 * dt
			local power = math.min(move.speed / 12, 1)
			local swing = math.sin(phase)

			-- До старта и в конце лицом к камере, камера стоит со стороны +Z.
			local ground = place * CFrame.new(0, -1.5, 0)
			if facing > 0.01 then
				local look = place.LookVector
				local yaw = math.atan2(-look.X, -look.Z)
				ground *= CFrame.Angles(0, ((math.pi - 0.45 - yaw + math.pi) % (2 * math.pi) - math.pi) * facing, 0)
			end
			local hop = if pose == "win" then math.abs(math.sin(t * 5)) * (if calm() then 0.5 else 1.5)
				else math.abs(swing) * 0.4 * power + 0.06 * (1 + math.sin(t * 2.4)) * (1 - power)
			local whirl = if pose == "win" and not calm() then math.max(math.sin(t * 0.9), 0) ^ 8 * math.pi * 2 else 0
			local body = ground * CFrame.new(0, hop, 0) * CFrame.Angles(0, whirl, 0) * CFrame.Angles(pitch - 0.07 * power, 0, lean + swing * 0.11 * power)

			for n, star in stars do
				star.Parent = if pose == "lose" then world else nil
				if pose == "lose" then
					local a = t * 3 + n * math.pi * 2 / 3
					star.CFrame = ground * CFrame.new(math.cos(a) * 1.9, 6.6, math.sin(a) * 1.9)
				end
			end
			if not model then
				if facing > 0.01 or math.abs(pitch) > 0.01 then
					robot.CFrame = body * CFrame.new(0, 1.5, 0)
				end
				return robot.CFrame
			end
			model:PivotTo(body)
			for _, group in joints[model] do
				local turn = body * group.joint * bend(group.name, pose, swing, power, t) * group.joint:Inverse()
				for _, limb in group.limbs do
					limb.part.CFrame = turn * limb.offset
				end
			end
			cart:PivotTo(ground)
			return ground * CFrame.new(0, 1.5, 0) * TRAILER
		end,
	}
end

return ChaseRider
