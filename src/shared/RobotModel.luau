-- Модель робота-курьера. Файл графики (klarik9107).
-- Нос смотрит в сторону -Z, центр корпуса на высоте 1.5 studs над полом.
-- Возвращает корпус: двигайте его через CFrame, остальные детали едут вместе с ним.
export type Look = { Color: Color3, Material: Enum.Material }

local DARK = Color3.fromRGB(38, 44, 60)
local PARCEL = Color3.fromRGB(214, 170, 112)
local TAPE = Color3.fromRGB(245, 235, 215)
local PLASTIC = Enum.Material.SmoothPlastic

local RobotModel = {}

-- transparency > 0 означает эхо: оно одноцветное, чтобы не путать его с роботом игрока.
function RobotModel.new(look: Look, eyeLook: Look, transparency: number): Part
	local isEcho = transparency > 0
	local dark = if isEcho then look.Color:Lerp(DARK, 0.6) else DARK

	local body = Instance.new("Part")
	body.Name = "Robot"
	body.Anchored = true
	body.CanCollide = false
	body.Size = Vector3.new(3, 1.4, 4)
	body.Color = look.Color
	body.Material = look.Material
	body.Transparency = transparency

	local function detail(name: string, size: Vector3, offset: Vector3, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.CanCollide = false
		p.Massless = true
		p.Size = size
		p.Color = color
		p.Material = material
		p.Transparency = transparency
		local weld = Instance.new("Weld")
		weld.Part0 = body
		weld.Part1 = p
		weld.C0 = CFrame.new(offset)
		weld.Parent = p
		p.Parent = body
		return p
	end

	for _, side in { -1, 1 } do
		for _, axle in { -1.25, 1.25 } do
			local wheel = detail("Wheel", Vector3.new(0.7, 1.3, 1.3), Vector3.new(side * 1.75, -0.85, axle), dark, PLASTIC)
			wheel.Shape = Enum.PartType.Cylinder
		end
	end

	-- Голова с широким светящимся визором: сверху видно, куда робот едет.
	detail("Head", Vector3.new(2.2, 0.9, 1.1), Vector3.new(0, 1.1, -1.1), dark, PLASTIC)
	detail("Eye", Vector3.new(1.9, 0.75, 0.5), Vector3.new(0, 1.25, -1.6), eyeLook.Color, eyeLook.Material)

	detail("Antenna", Vector3.new(0.15, 1.3, 0.15), Vector3.new(0.8, 2.1, -1), dark, PLASTIC)
	local tip = detail("AntennaTip", Vector3.new(0.5, 0.5, 0.5), Vector3.new(0.8, 2.9, -1), eyeLook.Color, eyeLook.Material)
	tip.Shape = Enum.PartType.Ball

	local parcel = Vector3.new(0, 1.3, 0.8)
	detail("Parcel", Vector3.new(1.7, 1.2, 1.5), parcel, if isEcho then look.Color else PARCEL, PLASTIC)
	detail("Tape", Vector3.new(0.4, 1.24, 1.54), parcel, if isEcho then dark else TAPE, PLASTIC)

	return body
end

return RobotModel
