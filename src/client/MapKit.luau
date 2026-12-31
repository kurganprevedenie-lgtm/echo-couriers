-- Помощник для карт klarik9107 («Шахта самоцветов», «Аул»): собирает детали по частям, показывает карту, когда она выбрана,
-- и говорит живым мелочам, где сейчас роботы. Сам ничего не строит.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local MapEase = require(Shared:WaitForChild("MapEase"))
local Eye = require(script.Parent:WaitForChild("Eye"))

local MapKit = {}
local BATCH = 600 -- столько деталей за кадр, чтобы игра не замирала
local LOOK = 0.1 -- как часто смотрим, где роботы

export type Robot = { at: Vector3, speed: Vector3, crashed: boolean } -- crashed: только что резко встал у стены
export type Move = (t: number, dt: number, robots: { Robot }) -> ()
export type Kit = {
	folder: Folder,
	make: (shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?, alpha: number?, parent: Instance?) -> any,
	load: (data: any, parts: Instance) -> (),
	roads: (roads: any, color: Color3) -> (),
	-- every: раз в сколько кадров двигать. at и r: где это и какого размера, тогда за экраном и вдали двигаем реже.
	live: (move: Move, every: number?, at: Vector3?, r: number?) -> (),
	shown: (action: () -> ()) -> (),
}

-- Egg: вытянутый шар, Can: сплюснутый цилиндр. Обычные шар и цилиндр в Roblox всегда круглые.
local MESH = { Egg = Enum.MeshType.Sphere, Can = Enum.MeshType.Cylinder }

function MapKit.part(shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?, alpha: number?, parent: Instance?): any
	local p: any = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
	if MESH[shape] then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = MESH[shape]
		mesh.Parent = p
	elseif shape ~= "Wedge" then
		p.Shape = (Enum.PartType :: any)[shape]
	end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color = size, place, color
	p.Material, p.Transparency = material or Enum.Material.SmoothPlastic, alpha or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CastShadow = p.Material ~= Enum.Material.Neon and math.max(size.X, size.Y, size.Z) > 3
	p.Parent = parent
	return p
end

-- id: карта в Level.luau, name: имя папки. build собирает карту один раз, при первом заходе.
function MapKit.map(id: string, name: string, build: (Kit) -> ())
	-- Мир ждём только здесь, а не при подключении файла. Main берёт MapKit через сцены раньше, чем создаёт мир,
	-- и ожидание наверху файла повесило бы всю игру на старте.
	local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
	local folder = Instance.new("Folder")
	folder.Name = name
	local moves: { { move: Move, every: number, dt: number, at: Vector3?, r: number } } = {}
	local openings: { () -> () } = {}
	local count = 0
	local ready = false

	local kit: Kit
	kit = {
		folder = folder,
		make = function(shape, size, place, color, material, alpha, parent)
			count += 1
			if count % BATCH == 0 and not ready then
				task.wait()
			end
			local p = MapKit.part(shape, size, place, color, material, alpha, parent or folder)
			p.CastShadow = MapEase.cast(size, place, material == Enum.Material.Neon, alpha or 0)
			return p
		end,
		-- Детали из файлов convert.py: форма, материал, цвет, прозрачность, размер, место, поворот.
		load = function(data, parts)
			local colors, materials = {}, {}
			for n, c in data.colors do
				colors[n] = Color3.fromRGB(c[1], c[2], c[3])
			end
			for n, material in data.materials do
				materials[n] = (Enum.Material :: any)[material]
			end
			for n = 1, #parts:GetChildren() do
				for _, d in require(parts:WaitForChild("Part" .. n)) :: any do
					local place = if d[11] then CFrame.new(d[8], d[9], d[10], table.unpack(d, 11, 19)) else CFrame.new(d[8], d[9], d[10])
					kit.make(data.shapes[d[1]], Vector3.new(d[5], d[6], d[7]), place, colors[d[3]], materials[d[2]], d[4])
				end
			end
		end,
		-- Дороги: каждый кусок чуть выше прошлого, чтобы они не мерцали друг в друге.
		roads = function(roads, color)
			local lift = 0
			for _, road in roads do
				for i, p in road do
					lift += 0.0004
					kit.make("Cylinder", Vector3.new(0.05, 8.8, 8.8), CFrame.new(p[1], 0.15 + lift, p[2]) * CFrame.Angles(0, 0, math.pi / 2), color)
					local after = road[i + 1]
					if after then
						local a, b = Vector3.new(p[1], 0.125 + lift, p[2]), Vector3.new(after[1], 0.125 + lift, after[2])
						kit.make("Block", Vector3.new(8.8, 0.05, (b - a).Magnitude + 0.3), CFrame.lookAt((a + b) / 2, b), color)
					end
				end
			end
		end,
		live = function(move, every, at, r)
			table.insert(moves, { move = move, every = every or 1, dt = 0, at = at, r = r or 4 })
		end,
		shown = function(action)
			table.insert(openings, action)
		end,
	}

	local building = false
	local function refresh()
		local here = Level.id == id
		local was = folder.Parent ~= nil
		folder.Parent = if here then workspace else nil
		if here and not building then
			building = true
			task.spawn(function()
				build(kit)
				ready = true
				for _, action in openings do
					action()
				end
			end)
		elseif here and ready and not was then
			for _, action in openings do
				action()
			end
		end
	end

	-- Где роботы, куда едут и кто сейчас врезался.
	local seen: { [Instance]: { at: Vector3, speed: Vector3 } } = {}
	local robots: { Robot } = {}
	local function watch(dt: number)
		local now = {}
		robots = {}
		for _, child in world:GetChildren() do
			if child.Name == "Robot" and child:IsA("BasePart") then
				local before = seen[child]
				local speed = if before then (child.Position - before.at) / dt else Vector3.zero
				if speed.Magnitude > 90 then -- это не езда, а новая поездка
					speed = Vector3.zero
				end
				local crashed = before ~= nil and before.speed.Magnitude > 16 and speed.Magnitude < 7 and Level.blocked(child.Position.X, child.Position.Z, 4)
				now[child] = { at = child.Position, speed = speed }
				table.insert(robots, { at = child.Position, speed = speed, crashed = crashed })
			end
		end
		seen = now
	end

	local clock, look, frame = 0, 0, 0
	RunService.Heartbeat:Connect(function(dt)
		if not ready or not folder.Parent then
			return
		end
		dt = math.min(dt, 0.1)
		clock += dt
		look += dt
		if look >= LOOK then
			watch(look)
			look = 0
		end
		frame += 1
		for n, m in moves do
			m.dt += dt
			if (frame + n) % (m.every * (if m.at then Eye.rate(m.at.X, m.at.Y, m.at.Z, m.r) else 1)) == 0 then -- редкие движутся по очереди, а не все в один кадр
				m.move(clock, m.dt, robots)
				m.dt = 0
			end
		end
		for _, robot in robots do
			robot.crashed = false -- об аварии говорим один раз
		end
	end)

	-- Коробки стен и старый пол Main ставит на каждой карте. Здесь вместо них свои детали.
	local function hide(child: Instance)
		if Level.id == id and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
			child.Transparency = 1
			child.CastShadow = false
		end
	end
	refresh()
	world:GetAttributeChangedSignal("Level"):Connect(refresh)
	world.ChildAdded:Connect(hide)
	for _, child in world:GetChildren() do
		hide(child)
	end
end

return MapKit
