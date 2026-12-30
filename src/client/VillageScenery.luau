-- Самостоятельная декорация, вызывается только при выборе деревни.
-- Все столкновения по-прежнему определяет LevelVillage. Никаких сторонних моделей.
local Village = {}
local Architecture = require(script.Parent:WaitForChild("VillageArchitecture"))
local Details = require(script.Parent:WaitForChild("VillageDetails"))
local function color(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local function part(parent, name, size, cf, tint, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Color, p.Material = tint, material
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	if name=="RoadJoint" or name=="CurvedRoad" or name=="WheelRut" or name=="BrokenEdge" or name=="AsphaltCrack" or name=="MudEdge" or name=="MudSplash" or name=="MudWet" or name=="MudShine" or name=="BrokenRim" or name=="Pothole" or name=="Puddle" or name=="MuddyFord" or name=="FordRipple" then p.CastShadow=false end
	p.Parent = parent
	return p
end
local function at(x, y, z)
	return CFrame.new(x, y, z)
end
local function box(parent, name, x, y, z, w, h, d, tint, material)
	return part(parent, name, Vector3.new(w, h, d), at(x, y, z), tint, material)
end
local function animateMill(model, lifetime)
	if not game or not model then return end -- CLI geometry harness has no Roblox services.
	local axis = model:FindFirstChild("Ось")
	if not axis or not axis:IsA("BasePart") then return end
	local center = axis.Position
	local blades = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and (p.Name=="Балка крыла" or p.Name=="Холст крыла" or p.Name=="Решётка крыла") then
			blades[p]=p.CFrame
		end
	end
	local t = 0
	local connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
		t = (t+dt*.27)%(2*math.pi)
		local shift = CFrame.new(center)*CFrame.Angles(0,0,t)*CFrame.new(-center)
		for p,initial in blades do p.CFrame=shift*initial end
	end)
	lifetime.Destroying:Connect(function() connection:Disconnect() end)
end
local function chimneySmoke(model)
	if not game or not model then return end
	local chimney = model:FindFirstChild("Печная труба")
	if not chimney or not chimney:IsA("BasePart") then return end
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0,chimney.Size.Y*.5,0)
	attachment.Parent = chimney
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Тихий дым"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Rate = 2.5
	smoke.Lifetime = NumberRange.new(2.5,4)
	smoke.Speed = NumberRange.new(.3,.9)
	smoke.Acceleration = Vector3.new(.75,1.4,.25)
	smoke.SpreadAngle = Vector2.new(12,12)
	smoke.Color = ColorSequence.new(Color3.fromRGB(199,193,177),Color3.fromRGB(229,224,211))
	smoke.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,.65),NumberSequenceKeypoint.new(.45,.42),NumberSequenceKeypoint.new(1,1)})
	smoke.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1.8)})
	smoke.Parent = attachment
end
function Village.build(world, level)
	if level.id ~= "village" then return nil end
	local stale = world:FindFirstChild("VillageScenery")
	if stale then stale:Destroy() end
	local folder = Instance.new("Folder")
	folder.Name = "VillageScenery"
	folder.Parent = world
	-- Прячем только базовое визуальное представление стен новой карты.
	local function dressWall(child)
		if world:GetAttribute("Level") == "village" and child:IsA("BasePart") and child.Name == "Wall" then
			child.Transparency = 1
			child.CastShadow = false
		end
	end
	for _, child in world:GetChildren() do dressWall(child) end
	local connection = world.ChildAdded:Connect(dressWall)
	folder.Destroying:Connect(function() connection:Disconnect() end)
	-- Сплайны из LevelVillage: полосы покрытия и скруглённые стыки.
	local function disc(name, x, z, rx, rz, y, tint, material)
		local p = part(folder, name, Vector3.new(0.07, rx * 2, rz * 2),
			at(x, y, z) * CFrame.Angles(0, 0, math.pi/2), tint, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function stripe(name, a, b, width, y, tint, material, offset)
		local dx, dz = b.x-a.x, b.z-a.z
		local length = math.sqrt(dx*dx+dz*dz)
		if length < 0.05 then return end
		offset = offset or 0
		local center = Vector3.new((a.x+b.x)/2 + dz/length*offset, y, (a.z+b.z)/2 - dx/length*offset)
		part(folder, name, Vector3.new(width, 0.06, length+0.18),
			CFrame.lookAt(center, center + Vector3.new(dx,0,dz)), tint, material)
	end
	local roadSerial=0
	local detailSerial=0
	local function roadHeight(base) roadSerial+=1;return base+roadSerial*.00012 end
	local function detailHeight(base) detailSerial+=1;return base+detailSerial*.00009 end
	for _, road in level.roads do
		local paved = road.surface == "asphalt"
		local tint = if paved then color(105, 103, 92) else color(164, 127, 82)
		local material = if paved then Enum.Material.Concrete else Enum.Material.Ground
		local previous = nil
		for i, point in road.points do
			if i%2==0 and i~=#road.points then continue end
			if not level.blocked(point.x,point.z,0.1) then
				disc("RoadJoint",point.x,point.z,road.width/2,road.width/2,roadHeight(.006),tint,material)
			end
			if previous then
				local prev = previous
				if not level.blocked((point.x+prev.x)/2,(point.z+prev.z)/2,0.1) then
					stripe("CurvedRoad",prev,point,road.width,roadHeight(.006),tint,material)
					-- Две тёмные колеи и местами разрушенные края.
					if i%4~=3 and not (math.abs((point.x+prev.x)/2)<11 and math.abs((point.z+prev.z)/2)<13) then
						for _, side in {-1,1} do
							stripe("WheelRut",prev,point,0.85,detailHeight(.086),
								if paved then color(78,77,69) else color(113,89,57), Enum.Material.Ground, side*road.width*0.22)
						end
					end
					if paved and i%4==0 then
						stripe("BrokenEdge",prev,point,1.7,detailHeight(.096),color(156,124,88),Enum.Material.Ground, (if i%8==0 then 1 else -1)*road.width*0.42)
					end
				end
			end
			previous = point
		end
	end
	-- Грязь и ямы совпадают с эллипсами, которые использует terrainAt.
	for i, h in level.hazards do
		if h.kind=="mud" then
			disc("MudEdge",h.x,h.z,h.rx,h.rz,.16,color(100,71,43),Enum.Material.Ground)
			for j=1,5 do
				local a=j*math.pi*2/5+i*.37
				disc("MudSplash",h.x+math.cos(a)*h.rx*.79,h.z+math.sin(a)*h.rz*.77,h.rx*.20,h.rz*.22,.162+j*.0006,color(111,78,48),Enum.Material.Ground)
			end
			disc("MudWet",h.x+0.2,h.z-0.2,h.rx*0.73,h.rz*0.68,.202,color(69,54,39),Enum.Material.SmoothPlastic)
			for side = -1,1,2 do
				disc("MudShine",h.x+side*h.rx*0.22,h.z,h.rx*0.2,h.rz*0.09,.244,color(143,120,82),Enum.Material.SmoothPlastic)
			end
		else
			disc("BrokenRim",h.x,h.z,h.rx*1.10,h.rz*1.10,.156,color(64,60,53),Enum.Material.Slate)
			disc("Pothole",h.x,h.z,h.rx,h.rz,.203,color(35,32,27),Enum.Material.Ground)
			disc("Puddle",h.x+h.rx*0.08,h.z,h.rx*0.62,h.rz*0.54,.245,color(76,80,79),Enum.Material.SmoothPlastic)
			for j=1,4 do
				local a=j*math.pi*.5+i*.41
				local p1={x=h.x+math.cos(a)*h.rx*.88,z=h.z+math.sin(a)*h.rz*.88}
				local p2={x=h.x+math.cos(a+.14)*h.rx*1.25,z=h.z+math.sin(a+.14)*h.rz*1.25}
				local p3={x=h.x+math.cos(a-.06)*h.rx*1.55,z=h.z+math.sin(a-.06)*h.rz*1.55}
				stripe("AsphaltCrack",p1,p2,.17,.177+j*.0004,color(42,38,33),Enum.Material.Slate)
				stripe("AsphaltCrack",p2,p3,.12,.179+j*.0004,color(42,38,33),Enum.Material.Slate)
			end
		end
	end
	for _, wall in level.walls do
		local x, z, w, d = wall.x, wall.z, wall.w, wall.d
		if wall.kind == "river" then
			box(folder, "River", x, 0.04, z, w, 0.1, d, color(52, 152, 177), Enum.Material.SmoothPlastic)
			for i = -math.floor(d/2)+1, math.floor(d/2)-1, 8 do
				box(folder, "Ripple", x+2*math.sin(i), 0.11, z+i, 6, 0.05, 0.3, color(132, 211, 215), Enum.Material.SmoothPlastic)
			end
		elseif wall.kind == "border" then
			box(folder, "Fence", x, 1.5, z, w, 3, d, color(105, 75, 47), Enum.Material.WoodPlanks)
		else
			local model=Architecture.build(folder,wall)
			if wall.kind=="mill" then animateMill(model,folder) elseif wall.kind=="farm" then chimneySmoke(model) end
		end
	end
	-- Северный брод: короткая, но вязкая переправа, игрок выбирает между ней и мостом.
	if level.ford then
		local f=level.ford
		disc("MuddyFord",f.x,f.z,f.rx,f.rz,.21,color(95,129,121),Enum.Material.SmoothPlastic)
		for i=-2,2 do
			disc("FordRipple",f.x+i*4,f.z+math.sin(i)*2,1.5,.22,.27,color(147,173,157),Enum.Material.SmoothPlastic)
		end
		for _,side in {-1,1} do
			box(folder,"FordMarker",f.x+side*14,1.0,f.z-5.9,.5,2.0,.5,color(130,90,48),Enum.Material.Wood)
			box(folder,"FordStripe",f.x+side*14,1.75,f.z-5.9,.65,.25,.64,color(238,183,60),Enum.Material.Wood)
		end
	end
	-- Узкий деревянный переезд между двумя участками реки.
	for z = -10, 12, 2 do
		box(folder, "BridgePlank", 0, 0.07, z, 22, 0.14, 1.95, color(132+((z+14)%4)*8, 86, 49), Enum.Material.WoodPlanks)
	end
	-- Мост с потрёпанными досками, сваями и двусторонними перилами.
	for _,z in {-12,13} do
		for x=-11,11,5.5 do
			box(folder,"BridgePost",x,1.0,z,.5,2.0,.5,color(100,65,36),Enum.Material.Wood)
		end
		box(folder,"BridgeHandrail",0,1.6,z,22,.22,.25,color(116,79,46),Enum.Material.Wood)
	end
	-- Роща по краям карты: деревья не скрывают проезжую часть.
	for i=1,16 do
		local along=-86+(i-1)*11.5
		local x,z = if i%2==0 then 100 else -100, along
		box(folder,"BirchTrunk",x,2.65,z,.55,5.3,.55,color(213,211,180),Enum.Material.Wood)
		for yy=1.1,4.7,1.1 do
			box(folder,"BirchBark",x,yy,z+.29,.5,.18,.07,color(80,76,61),Enum.Material.Wood)
		end
		local crown=box(folder,"BirchCrown",x,6.7,z,4.2,5.1,4.2,color(95+(i%4)*8,143+(i%3)*6,62),Enum.Material.Grass)
		crown.Shape=Enum.PartType.Ball
	end
	-- Мелкая растительность только за пределами дорог, не создаёт хитбоксов.
	local random = Random.new(17)
	for i=1,170 do
		local x,z=random:NextNumber(-95,95),random:NextNumber(-95,95)
		local surface = level.terrainAt(x,z)
		if surface=="grass" and not level.blocked(x,z,3) then
			local plant=box(folder,"DryGrass",x,.22,z,.25,.43,.25,color(172,158,76),Enum.Material.Grass)
			plant.CFrame *= CFrame.Angles(0,0,math.rad(random:NextNumber(-20,20)))
		end
	end
	Details.build(folder,level)
	return folder
end
return Village
