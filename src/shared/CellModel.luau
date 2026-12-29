-- Кружок на полу с числом секунд. Проехал через него: секунды твои.
export type Look = { Color: Color3, Material: Enum.Material }

local CellModel = {}

function CellModel.new(look: Look, x: number, z: number, seconds: number): Model
	local model = Instance.new("Model")
	model.Name = "Cell"
	local function disk(width: number, y: number, color: Color3, material: Enum.Material)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = Vector3.new(0.1, width, width)
		p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2)
		p.Color = color
		p.Material = material
		p.Parent = model
	end
	-- Выше любых дорог и плитки, иначе они закрывают кружок.
	disk(8, 0.3, look.Color, look.Material) -- светящийся ободок
	disk(6.8, 0.36, Color3.fromRGB(38, 26, 60), Enum.Material.SmoothPlastic)

	local face = Instance.new("Part")
	face.Anchored = true
	face.CanCollide = false
	face.CastShadow = false
	face.Transparency = 1
	face.Size = Vector3.new(6, 0.05, 6)
	face.Position = Vector3.new(x, 0.46, z)
	face.Parent = model
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.CanvasSize = Vector2.new(200, 200)
	gui.LightInfluence = 0
	gui.Parent = face
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Rotation = 90 -- иначе для камеры число лежит боком
	text.TextScaled = true
	text.Font = Enum.Font.GothamBlack
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Text = `+{seconds}`
	text.Parent = gui
	return model
end

return CellModel
