-- Вид карты «Бездна-8» из простых деталей и подводный свет. Только внешний вид: стены в src/shared/Abyss.luau.
-- Работает, только когда в Level.luau выбрана карта "abyss".
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("AbyssMapData"))
local Level = require(Shared:WaitForChild("Level")) :: any
-- Мир появляется только после меню, тогда карта уже выбрана.
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local art = Instance.new("Folder"); art.Name = "Abyss8Visuals"
local Lighting = game:GetService("Lighting")
local function make(name, shape, size, cf, color, mat, alpha)
    local p=Instance.new("Part")
    p.Name=name; p.Shape=Enum.PartType[shape]
    p.Size=size; p.CFrame=cf; p.Color=color
    p.Material=mat; p.Transparency=alpha
    p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false
    p.CastShadow=mat~=Enum.Material.Neon
    p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=art
    return p
end
local function build()
    -- Connected road segments with staggered tiny height offsets to avoid z-fighting.
    local idx=0
    for _, route in Data.roads do
        for i=1,#route-1 do
            idx+=1
            local p1,p2=route[i],route[i+1]
            local a=Vector3.new(p1[1],.125+idx*.0004,p1[2])
            local b=Vector3.new(p2[1],a.Y,p2[2])
            make("Road", "Block",Vector3.new(8.8,.05,(b-a).Magnitude+.3),CFrame.lookAt((a+b)/2,b),Color3.fromRGB(27,55,75),Enum.Material.SmoothPlastic,0)
        end
        for i,p in route do
            idx+=1
            make("Road junction","Cylinder",Vector3.new(.045,8.8,8.8),CFrame.new(p[1],.15+idx*.0004,p[2])*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(27,55,75),Enum.Material.SmoothPlastic,0)
        end
    end
    for _,row in Data.parts do
        local name,shape,size,cf,color,material,alpha=table.unpack(row)
        make(name,shape,Vector3.new(table.unpack(size)),CFrame.new(table.unpack(cf)),Color3.fromRGB(table.unpack(color)),Enum.Material[material],alpha)
    end
end

local LIGHT: { [string]: any } = {
    ClockTime = 0,
    Brightness = 2.4,
    Ambient = Color3.fromRGB(130,185,195),
    OutdoorAmbient = Color3.fromRGB(115,170,200),
    FogColor = Color3.fromRGB(16,54,79),
    FogStart = 115,
    FogEnd = 420,
}
local atmos=Instance.new("Atmosphere");atmos.Density=.14;atmos.Haze=.65;atmos.Color=Color3.fromRGB(97,167,190);atmos.Decay=Color3.fromRGB(25,73,115)
local bloom=Instance.new("BloomEffect");bloom.Intensity=.25;bloom.Size=24;bloom.Threshold=1.25
local effects: { Instance } = { atmos, bloom }

-- Карту могут сменить после смены: тогда меняется атрибут Level и ставятся новые стены.
local function hide(child: Instance)
	if Level.id == "abyss" and child:IsA("BasePart") and (child.Name == "Wall" or child.Name == "Floor") then
		child.Transparency = 1
		child.CastShadow = false
	end
end
local built = false
local saved: { [string]: any }? = nil
local function refresh()
	if Level.id ~= "abyss" then
		art.Parent = nil
		for _, effect in effects do
			effect.Parent = nil
		end
		if saved then
			for key, value in saved do
				(Lighting :: any)[key] = value
			end
			saved = nil
		end
		return
	end
	if not built then
		built = true
		build()
	end
	art.Parent = workspace
	-- Отложенно: сначала прошлая карта возвращает свой свет.
	task.defer(function()
		if Level.id ~= "abyss" then
			return
		end
		if not saved then
			local old = {}
			for key in LIGHT do
				old[key] = (Lighting :: any)[key]
			end
			saved = old
		end
		for key, value in LIGHT do
			(Lighting :: any)[key] = value
		end
		for _, effect in effects do
			effect.Parent = Lighting
		end
		for _, child in world:GetChildren() do
			hide(child)
		end
	end)
end
refresh()
world:GetAttributeChangedSignal("Level"):Connect(refresh)
world.ChildAdded:Connect(hide)
