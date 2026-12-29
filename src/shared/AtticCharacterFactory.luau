-- Собирает персонажа «Чердака» из простых деталей. Списки деталей: AtticCharacterData.luau.
local Data = require(script.Parent:WaitForChild("AtticCharacterData")) :: any

return function(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	for _, row in Data[id] do
		local name, shape, size, place, color = table.unpack(row)
		local part = Instance.new("Part")
		part.Name = name
		if shape == "Egg" then -- вытянутый шар: блок со сферой внутри
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		else
			part.Shape = (Enum.PartType :: any)[shape]
		end
		part.Size = Vector3.new(table.unpack(size))
		part.CFrame = CFrame.new(table.unpack(place))
		part.Color = Color3.fromRGB(table.unpack(color))
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
	end
	return model
end
