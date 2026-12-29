-- Модель робота-курьера. Файл графики (klarik9107).
-- Сетки и текстуры лежат в RobotMesh.model.json, они загружены в Roblox.
-- Нос смотрит в сторону -Z, низ колёс на 1.5 studs ниже центра.
-- Возвращает невидимую основу: двигайте её через CFrame и красьте через Color,
-- остальные детали едут вместе с ней, корпус повторяет её цвет.
export type Look = { Color: Color3, Material: Enum.Material }

local meshes = script.Parent:WaitForChild("RobotMesh")

local WHEEL = Color3.fromRGB(38, 44, 60)
-- При загрузке в Roblox модель развернулась задом наперёд.
local TURN = CFrame.Angles(0, math.pi, 0)

local RobotModel = {}

-- transparency > 0 означает эхо: оно одноцветное, чтобы не путать его с роботом игрока.
function RobotModel.new(look: Look, eyeLook: Look, transparency: number): Part
	local isEcho = transparency > 0

	local root = Instance.new("Part")
	root.Name = "Robot"
	root.Anchored = true
	root.CanCollide = false
	root.Size = Vector3.new(4, 3, 4)
	root.Color = look.Color
	root.Transparency = 1
	root.CastShadow = false
	root:SetAttribute("Echo", isEcho) -- по этой метке Costume.client.luau отличает эхо от игрока

	for _, mesh in meshes:GetChildren() do
		local p = mesh:Clone()
		local offset = p.Position
		p.Transparency = transparency
		if p.Name == "Eye_Neon" then
			p.Color = eyeLook.Color
			p.Material = eyeLook.Material
		elseif p.Name == "Body_Tint" then
			p.Color = look.Color
			p.Material = look.Material
			root:GetPropertyChangedSignal("Color"):Connect(function()
				p.Color = root.Color
			end)
		elseif isEcho then
			p:ClearAllChildren() -- без текстур: эхо похоже на голограмму
			p.Color = if p.Name == "Parcel" then look.Color else look.Color:Lerp(WHEEL, 0.6)
			p.Material = Enum.Material.SmoothPlastic
		end
		local weld = Instance.new("Weld")
		weld.Part0 = root
		weld.Part1 = p
		weld.C0 = TURN * CFrame.new(offset)
		weld.Parent = p
		p.Parent = root
	end

	-- Фонарь над роботом игрока: издалека он должен быть заметнее эха.
	if not isEcho then
		local lamp = Instance.new("Attachment")
		lamp.Position = Vector3.new(0, 7, 2)
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 225, 190)
		light.Brightness = 2
		light.Range = 18
		light.Parent = lamp
		lamp.Parent = root
	end

	return root
end

return RobotModel
