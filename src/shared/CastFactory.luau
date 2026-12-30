-- Собирает персонажа из простых деталей. cast: папка со списками (MineCast, AulCast), id: имя файла в ней.
-- Списки пишет maps/characters/build.py.
local Shared = script.Parent

return function(cast: string, id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	for _, row in require(Shared:WaitForChild(cast):WaitForChild(id)) :: any do
		local name, shape, size, place, color, material = table.unpack(row)
		local part: any = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		part.Name = name
		if shape == "Egg" then -- вытянутый шар: блок со сферой внутри
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		elseif shape ~= "Wedge" then
			part.Shape = (Enum.PartType :: any)[shape]
		end
		part.Size = Vector3.new(table.unpack(size))
		part.CFrame = CFrame.new(table.unpack(place))
		part.Color = Color3.fromRGB(table.unpack(color))
		part.Material = (Enum.Material :: any)[material]
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
	end
	return model
end
