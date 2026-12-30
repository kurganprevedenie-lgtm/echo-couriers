-- Посылки «Облавы»: у каждого вида своя коробка, на дороге и на роботе. Файл графики (klarik9107).
local M = Enum.Material
local rgb = Color3.fromRGB
local UP = CFrame.Angles(0, 0, math.pi / 2) -- цилиндр стоймя

local ChaseParcels = {}

-- Цвет вида: столб света, значок на мини-карте и в карточке.
ChaseParcels.COLORS = {
	usual = rgb(255, 215, 90),
	gold = rgb(255, 176, 0),
	fragile = rgb(110, 220, 255),
	heavy = rgb(255, 120, 70),
	urgent = rgb(255, 80, 130),
}

type Add = (shape: string, size: Vector3, at: CFrame, color: Color3, glow: boolean?, material: Enum.Material?) -> Part

local at = CFrame.new
local V = Vector3.new

-- Размеры для коробки со стороной 2.2, середина в нуле.
local BOX: { [string]: (Add) -> () } = {
	usual = function(add)
		add("Block", V(2.2, 1.8, 2.2), at(), rgb(215, 160, 95), false, M.Wood)
		add("Block", V(2.3, 1.9, 0.45), at(), rgb(255, 225, 120))
	end,
	-- Сундучок: золотые углы и звезда на крышке
	gold = function(add)
		add("Block", V(2.2, 1.6, 2.2), at(0, -0.1, 0), rgb(255, 190, 40), false, M.Metal)
		add("Block", V(2.36, 0.3, 2.36), at(0, 0.75, 0), rgb(255, 224, 120), false, M.Metal)
		add("Block", V(0.5, 1.7, 2.32), at(0, -0.05, 0), rgb(196, 74, 60))
		for n = 0, 2 do
			add("Block", V(0.95, 0.2, 0.95), at(0, 1, 0) * CFrame.Angles(0, n * math.pi / 6, 0), rgb(255, 246, 190), true)
		end
	end,
	-- Прозрачный ящик с вазой
	fragile = function(add)
		add("Block", V(2.2, 0.25, 2.2), at(0, -0.8, 0), rgb(236, 240, 246))
		add("Block", V(2.2, 0.25, 2.2), at(0, 0.8, 0), rgb(236, 240, 246))
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				add("Block", V(0.22, 1.6, 0.22), at(x, 0, z), rgb(236, 240, 246))
			end
		end
		add("Ball", V(1.05, 1.05, 1.05), at(0, -0.2, 0), rgb(70, 170, 230))
		add("Cylinder", V(0.5, 0.45, 0.45), at(0, 0.42, 0) * UP, rgb(70, 170, 230))
		add("Block", V(0.35, 0.06, 1), at(0, 0.95, 0), rgb(230, 60, 60))
		add("Block", V(1, 0.06, 0.35), at(0, 0.95, 0), rgb(230, 60, 60))
	end,
	-- Гиря в железном ящике
	heavy = function(add)
		add("Block", V(2.4, 1.7, 2.4), at(0, -0.05, 0), rgb(84, 90, 108), false, M.Metal)
		for _, x in { -1.05, 1.05 } do
			add("Block", V(0.36, 1.8, 2.5), at(x, 0, 0), rgb(255, 130, 60))
		end
		add("Cylinder", V(0.5, 1.1, 1.1), at(0, 1, 0) * UP, rgb(40, 44, 58))
		add("Block", V(0.8, 0.25, 0.25), at(0, 1.4, 0), rgb(200, 206, 220))
	end,
	-- Красная коробка с часами
	urgent = function(add)
		add("Block", V(2.2, 1.7, 2.2), at(0, -0.05, 0), rgb(232, 66, 112))
		add("Block", V(2.3, 0.4, 2.3), at(0, -0.1, 0), rgb(255, 236, 240))
		add("Cylinder", V(0.22, 1.5, 1.5), at(0, 0.9, 0) * UP, rgb(255, 255, 255))
		add("Block", V(0.16, 0.1, 0.62), at(0, 1.06, -0.22), rgb(30, 34, 52))
		add("Block", V(0.5, 0.1, 0.16), at(0.18, 1.06, 0), rgb(30, 34, 52))
	end,
	-- Хрупкая после удара: ящик покосился, внутри черепки
	broken = function(add)
		add("Block", V(2.2, 0.25, 2.2), at(0, -0.8, 0), rgb(196, 202, 212))
		add("Block", V(2.2, 0.25, 2.2), at(0.15, 0.55, 0) * CFrame.Angles(0, 0, 0.22), rgb(196, 202, 212))
		for n = 0, 3 do
			add("Block", V(0.7, 0.18, 0.5), at(math.cos(n * 1.6) * 0.5, -0.55 + n * 0.06, math.sin(n * 1.6) * 0.5) * CFrame.Angles(0.3, n, 0.4), rgb(70, 150, 200))
		end
	end,
}

function ChaseParcels.model(kind: string, size: number, beam: boolean?): Model
	local model = Instance.new("Model")
	model.Name = "Parcel"
	model:SetAttribute("Kind", kind)
	local lift = if beam then 1.6 else 0
	local function add(shape: string, s: Vector3, place: CFrame, color: Color3, glow: boolean?, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size = s * size
		p.CFrame = CFrame.new(place.Position * size + Vector3.new(0, lift, 0)) * place.Rotation
		p.Color = color
		p.Material = if glow then M.Neon else material or M.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = model
		return p
	end
	BOX[kind](add)
	local body = model:GetChildren()[1] :: Part
	if beam then
		-- Столб света: посылку видно из-за стен.
		local tall = if kind == "usual" then 14 else 20
		local light = add("Block", Vector3.new(0.3, tall, 0.3), CFrame.new(0, tall / 2 + 1.4, 0), ChaseParcels.COLORS[kind], true)
		light.Transparency = 0.55
	end
	body.PivotOffset = body.CFrame:Inverse()
	model.PrimaryPart = body
	return model
end

-- Стопка на роботе. Возвращает функцию: виды посылок снизу вверх, где робот, наклон.
function ChaseParcels.stack(world: Instance, most: number): ({ string }, CFrame, number) -> ()
	local spare: { [string]: { Model } } = {}
	local shown: { { kind: string, model: Model } } = {}
	return function(kinds: { string }, robot: CFrame, lean: number)
		for n = 1, most do
			local want, now = kinds[n], shown[n]
			if now and now.kind ~= want then
				now.model.Parent = nil
				spare[now.kind] = spare[now.kind] or {}
				table.insert(spare[now.kind], now.model)
				shown[n] = nil
			end
		end
		local place = robot * CFrame.new(0, 2.6, 0.9)
		for n, kind in kinds do
			local entry = shown[n]
			if not entry then
				local pool = spare[kind]
				entry = { kind = kind, model = pool and table.remove(pool) or ChaseParcels.model(kind, 0.85) }
				entry.model.Parent = world
				shown[n] = entry
			end
			place *= CFrame.Angles(0, 0, lean)
			entry.model:PivotTo(place * CFrame.Angles(0, (n * 41 % 7 - 3) * 0.06, 0))
			place *= CFrame.new(0, 1.55, 0)
		end
	end
end

return ChaseParcels
