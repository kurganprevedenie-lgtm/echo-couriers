-- Деревенская сцена: деревянная площадка, сеновал, гирлянда и стога.
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local Stage = {}
function Stage.build(set, center)
    local function block(x,y,z,w,h,d,color,material)
        local p=Instance.new("Part")
        p.Anchored,p.CanCollide=true,false
        p.Size=Vector3.new(w,h,d)
        p.Position=center+Vector3.new(x,y,z)
        p.Color,p.Material=color,material
        p.Parent=set
        return p
    end
    local wood=Enum.Material.WoodPlanks
    local grass=Enum.Material.Grass
    local rgb=Color3.fromRGB
    block(0,-.45,10,80,.9,60,rgb(112,156,73),grass)
    block(0,.04,0,13,.18,10,rgb(173,122,66),wood)
    for i=-6,6 do block(i,.15,0,.90,.065,10,rgb(193,142,83),wood) end
    block(0,4,13,28,8,1.2,rgb(177,103,62),wood)
    for i=-13,13,2 do block(i,4,12.31,.18,8,.17,rgb(111,70,45),wood) end
    block(0,6.3,12.22,7,1.0,.22,rgb(215,190,130),wood)
    for _,side in {-1,1} do
        block(side*5,2.4,9,.35,4.8,.35,rgb(115,79,49),wood)
        for j=0,2 do
            local hay=block(side*(6+j*1.9),.55,9.3,1.6,1.1,1.4,rgb(215,170,72),grass)
            hay.Shape=Enum.PartType.Cylinder
        end
    end
    for i=-5,5 do
        local lamp=block(i,5.2-math.abs(i)*.095,9,.32,.32,.32,rgb(255,216,116),Enum.Material.Neon)
        lamp.Shape=Enum.PartType.Ball
    end
end
Stage.effect = Fireworks.new
return Stage
