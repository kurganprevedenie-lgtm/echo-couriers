-- Набор для мест сцены (KitchenStage, DockStage): детали не твёрдые, места считаются от середины сцены.
local StageKit = {}

export type Add = (shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?) -> Part

StageKit.UP = CFrame.Angles(0, 0, math.pi / 2) -- цилиндр стоя
StageKit.FACE = CFrame.Angles(0, math.pi / 2, 0) -- цилиндр плоской стороной к игроку

-- shape: Block, Ball, Cylinder или Egg, это вытянутый шар.
function StageKit.new(set: Instance, center: Vector3): Add
	return function(shape, place, size, color, material)
		local p = Instance.new("Part")
		if shape == "Egg" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		else
			p.Shape = (Enum.PartType :: any)[shape]
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.Color, p.Material = size, color, material or Enum.Material.SmoothPlastic
		p.CFrame = CFrame.new(center) * place
		p.Parent = set
		return p
	end
end

return StageKit
