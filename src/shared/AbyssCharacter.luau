-- Собирает персонажа карты «Abyss 8» из деталей (klarik9107). Детали в AbyssCharacters.luau.
local Data = require(script.Parent:WaitForChild("AbyssCharacters"))

return function(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	for _, d in Data[id] do
		local glow = d[3]
		local p = Instance.new("Part")
		p.Name = d[1]
		-- Деталь-шар в Roblox всегда круглая. Вытянутые шары делаем блоком со сферой внутри.
		local egg = d[2] == "Ball" and math.max(d[4], d[5], d[6]) - math.min(d[4], d[5], d[6]) > 0.01
		p.Shape = Enum.PartType[if egg then "Block" else d[2]]
		if egg then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
		p.Size = Vector3.new(d[4], d[5], d[6])
		p.CFrame = CFrame.new(d[7], d[8], d[9], d[10], d[11], d[12], d[13], d[14], d[15], d[16], d[17], d[18])
		p.Color = Color3.fromRGB(d[19], d[20], d[21])
		p.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = not glow
		p.Parent = model
	end
	return model
end
