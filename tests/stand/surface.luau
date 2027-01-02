-- Материалы деталей, износ земли и мелочи у стен. Запускает run.py surface.
local Level=R.require(Shared.Level) local Config=R.require(Shared.EnvironmentConfig) local W=R.workspace.EchoCouriersWorld local L=R.service("Lighting")
W:SetAttribute("Menu",nil) for q=1,400 do boot_frame(1/30) end
local function count() local plastic,own,size=0,0,0 for _,d in R.workspace:GetDescendants() do if d:IsA("BasePart") then size+=1 if d:GetAttribute("Dressed") then own+=1 end if d.Material.Name=="SmoothPlastic" then plastic+=1 end end end return own,plastic,size end
local own,plastic,all=count() assert(own>100,"материалы не надеты "..own)
local g=assert(R.workspace:FindFirstChild("GroundView"),"нет земли") local sheets=#g:GetChildren() assert(sheets<=1,"листов "..sheets)
local l=assert(R.workspace:FindFirstChild("LitterView"),"нет мелочей") assert(#l:GetChildren()>10 and #l:GetChildren()<=Config.Tiers.High.litter,"мелочей "..#l:GetChildren())
local seen=0 for _,p in l:GetChildren() do assert(not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow) if p.Position.Y>-50 then seen+=1 assert(p.Position.Y<2.5) assert(not Level.blocked(p.Position.X,p.Position.Z,0),"в стене") end end
assert(L.GlobalShadows==true and L.EnvironmentSpecularScale>0,"старый свет") local rays=L:FindFirstChild("MapRays") assert(rays)
-- ещё раз на ту же карту: ничего не удвоилось и не перекрасилось
local first={} for _,d in R.workspace:GetDescendants() do if d:IsA("BasePart") and d:GetAttribute("Dressed") and not (d:FindFirstAncestor("MapLife") or d:FindFirstAncestor("Traffic") or d:FindFirstAncestor("Heaps")) then first[d]=d.Material end end
local was=Level.id Level.select(was=="dock" and "moscow" or "dock") for q=1,60 do boot_frame(1/30) end Level.select(was) for q=1,300 do boot_frame(1/30) end
for d,m in first do assert(d.Material==m,"материал сменился") end assert(#R.workspace.GroundView:GetChildren()<=1 and #R.workspace.LitterView:GetChildren()<=Config.Tiers.High.litter,"копятся")
W:SetAttribute("Menu",true) for q=1,20 do boot_frame(1/30) end assert(not R.workspace:FindFirstChild("GroundView") and not R.workspace:FindFirstChild("LitterView"),"осталось в меню")
print("SURFACE DONE","надето",own,"пластик",plastic,"из",all,"мелочей видно",seen,"лист земли",sheets)
