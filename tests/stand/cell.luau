-- Кружок, полёт секунд, блеск бустов, знаки у помех, мало заряда. Запускает run.py cell.
local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local V=R.Vector3.new local look=CELLLOOK or function() end
W:SetAttribute("Menu",nil) for q=1,20 do boot_frame(1/30) end local f=assert(R.workspace:FindFirstChild("CellView"),"нет папки")
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local cell=assert(W:FindFirstChild("Cell"),"нет кружка") local at=cell:FindFirstChildWhichIsA("BasePart").Position
for q=1,40 do boot_frame(1/30) end
local function near() local n,neon=0,0 for _,p in f:GetChildren() do if p.Size and p.CFrame then for _,v in p.CFrame.c do assert(v==v,"не число") end assert(p.Anchored and not p.CanCollide) local d=((p.CFrame.Position-at)*V(1,0,1)).Magnitude if d<6 then n+=1 end end end return n end
local around=near() assert(around>=21,"кружок не собрался "..around) look("cell",at.X,at.Z)
-- буст и помеха рядом с машиной
local View=R.require(client.ItemsView) local home=me.CFrame.Position
View.show(W,{{kind="turbo",x=home.X+6,z=home.Z},{kind="oil",x=home.X-8,z=home.Z}}) for q=1,40 do boot_frame(1/30) end
local signs,glints=0,0 for _,p in f:GetChildren() do if p.Size and p.Size.Y==1.5 and p.Size.X<0.4 and p.Transparency<0.5 and p.CFrame.Position.Y>0.5 then signs+=1 end if p.Size and p.Size.X==p.Size.Y and p.Size.X<0.5 and ((p.CFrame.Position-home)*V(1,0,1)).Magnitude<9 then glints+=1 end end
assert(signs==4,"знаков "..signs) assert(glints==3,"блеска "..glints) look("items",home.X,home.Z)
-- подобрали кружок
me.CFrame=R.CFrame.new(at.X,1.5,at.Z) local had=cell.Parent if had then cell.Parent=nil end boot_frame(1/30) local before=#f:GetChildren() assert(before>=13,"секунды не летят "..before)
for q=1,14 do boot_frame(1/30) end look("fly",me.CFrame.Position.X,me.CFrame.Position.Z) for q=1,80 do boot_frame(1/30) end
assert(#f:GetChildren()<before,"не убрались") 
W:SetAttribute("Menu",true) boot_frame(1/30) assert(f.Parent==nil)
print("CELL DONE","деталей у кружка",around,"знаков",signs,"в полёте",before)
