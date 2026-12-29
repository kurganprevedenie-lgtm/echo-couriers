local Data = require(script.Parent:WaitForChild("AbyssCharacterData"))
return function(id: string): Model
    local model = Instance.new("Model")
    model.Name = id
    for _, row in Data[id] do
        local name, group, shape, size, cf, color, glow = table.unpack(row)
        local part = Instance.new("Part")
        part.Name = if glow and string.find(group, "Eye") then "Eye_Neon" else if group == "Head" then "Head" else if group == "Body" then "Body" else name
        part.Shape = Enum.PartType[shape]
        part.Size = Vector3.new(math.max(.05,size[1]),math.max(.05,size[2]),math.max(.05,size[3]))
        part.CFrame = CFrame.new(table.unpack(cf))
        part.Color = Color3.fromRGB(table.unpack(color))
        part.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = not glow
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Parent = model
    end
    return model
end
