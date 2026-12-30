-- Набор деталей для персонажей «Ледяного порта» и «Острова Вулкан»: шары, столбики, лицо, руки.
-- Лицо смотрит в сторону -Z, правая рука при x > 0. Имена деталей: Body, Head, Eye_Neon, Arm_L, Arm_R.
-- Hold_L и Hold_R: вещь в руке, Toy: то, что крутится само. По именам детали двигают танцы (Dances.luau).
local M = Enum.Material
local rgb = Color3.fromRGB
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, INK, PINK = rgb(250, 250, 255), rgb(34, 36, 52), rgb(255, 160, 172)

local function builder(model: Model)
	local k = {}
	local function part(name: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name, p.Anchored = name, true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.CFrame, p.Color, p.Material = size, place, color, material or M.SmoothPlastic
		p.CastShadow = size.Magnitude > 0.8
		p.Parent = model
		return p
	end
	k.box = part
	function k.egg(name, place: CFrame, size: Vector3, color, material: Enum.Material?)
		local p = part(name, place, size, color, material)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	function k.ball(name, x, y, z, d, color, material: Enum.Material?)
		return k.egg(name, C(x, y, z), Vector3.one * d, color, material)
	end
	function k.tube(name, place: CFrame, d, height, color, material: Enum.Material?) -- столбик вдоль Y
		local p = part(name, place * A(0, 0, math.pi / 2), V(height, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	function k.stick(name, a: Vector3, b: Vector3, d, color, material: Enum.Material?)
		local p = part(name, CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0), V((b - a).Magnitude, d, d), color, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	function k.both(f: (number) -> ())
		f(-1)
		f(1)
	end
	-- Глаза и румянец
	function k.face(y, z, gap, size)
		k.both(function(s)
			k.egg("Head", C(s * gap, y, z), V(size, size * 1.2, size * 0.5), WHITE)
			k.egg("Eye_Neon", C(s * gap * 0.92, y - size * 0.04, z - size * 0.2), V(size * 0.56, size * 0.72, size * 0.3), INK)
			k.ball("Head", s * gap * 0.92 + size * 0.1, y + size * 0.16, z - size * 0.34, size * 0.18, WHITE, M.Neon)
			k.egg("Head", C(s * gap * 1.75, y - size * 0.8, z + size * 0.22), V(size * 0.6, size * 0.36, size * 0.24), PINK)
		end)
	end
	function k.arm(right: boolean, from: Vector3, to: Vector3, d, sleeve, hand)
		local name = if right then "Arm_R" else "Arm_L"
		k.stick(name, from, to, d, sleeve)
		k.ball(name, from.X, from.Y, from.Z, d * 1.15, sleeve)
		k.ball(name, to.X, to.Y, to.Z, d * 1.4, hand)
	end
	function k.feet(gap, d, color)
		k.both(function(s) k.egg("Body", C(s * gap, d * 0.3, -d * 0.15), V(d, d * 0.6, d * 1.4), color) end)
	end
	return k
end

-- make: функции сборки по имени персонажа. Возвращает функцию «имя -> модель».
return function(make: { [string]: (k: any) -> () }): (string) -> Model
	return function(id: string): Model
		local model = Instance.new("Model")
		model.Name = id
		make[id](builder(model))
		return model
	end
end
