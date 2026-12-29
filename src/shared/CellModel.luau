-- Батарейка на дороге: даёт секунды тому, кто через неё проехал.
export type Look = { Color: Color3, Material: Enum.Material }

local CellModel = {}

function CellModel.new(look: Look, x: number, z: number, seconds: number): Model
	local model = Instance.new("Model")
	model.Name = "Cell"
	local function block(size: Vector3, y: number, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.Position = Vector3.new(x, y, z)
		p.Color = color
		p.Material = material
		p.Parent = model
		return p
	end
	local dark = Color3.fromRGB(38, 44, 60)
	block(Vector3.new(4, 0.2, 4), 0.1, look.Color, look.Material) -- светящаяся площадка, видна издалека
	block(Vector3.new(2, 0.6, 2), 0.5, dark, Enum.Material.SmoothPlastic)
	block(Vector3.new(1.8, 1.8, 1.8), 1.7, look.Color, look.Material)
	local cap = block(Vector3.new(0.9, 0.5, 0.9), 2.8, dark, Enum.Material.SmoothPlastic)

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(6, 3)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	gui.AlwaysOnTop = true
	gui.Parent = cap
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.Font = Enum.Font.GothamBlack
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextStrokeTransparency = 0.2
	text.Text = `+{seconds}`
	text.Parent = gui
	return model
end

return CellModel
