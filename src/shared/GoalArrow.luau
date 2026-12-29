-- Стрелка перед роботом, показывает направление на цель. Нос смотрит в сторону -Z.
export type Look = { Color: Color3, Material: Enum.Material }

local GoalArrow = {}

function GoalArrow.new(look: Look): Part
	local function bar(name: string, size: Vector3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.Color = look.Color
		p.Material = look.Material
		return p
	end

	local shaft = bar("GoalArrow", Vector3.new(1.1, 0.3, 4.2))
	shaft.Anchored = true
	for _, side in { -1, 1 } do
		local wing = bar("Wing", Vector3.new(1.1, 0.3, 3.4))
		wing.Massless = true
		local weld = Instance.new("Weld")
		weld.Part0 = shaft
		weld.Part1 = wing
		weld.C0 = CFrame.new(side * 1.05, 0, -1.2) * CFrame.Angles(0, side * math.rad(45), 0)
		weld.Parent = wing
		wing.Parent = shaft
	end
	return shaft
end

return GoalArrow
