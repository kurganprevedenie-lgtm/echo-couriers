-- Эхо: флажки, шлейф, поклон, обводка, рябь от удара, звёздочки у двери. Запускает run.py echo.
local W=R.workspace.EchoCouriersWorld local V=R.Vector3.new local look=ECHOLOOK or function() end
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local home=me.CFrame.Position local list={}
for i=1,3 do local p=R.inst("Part") p.Name="Robot" p.Size=V(3,3,4) p.CFrame=R.CFrame.new(home.X+i*30,1.5,home.Z) p:SetAttribute("Echo",true)
 local joy=R.inst("ParticleEmitter") joy.Name="Joy" joy.Enabled=false joy.Parent=p p.Parent=W list[i]=p end
for q=1,5 do boot_frame(1/30) end
local f=assert(R.workspace:FindFirstChild("EchoView"),"нет папки")
local function flags() local n=0 for _,g in f:GetDescendants() do if g.ClassName=="TextLabel" and g.Parent.Parent.Transparency<0.5 then n+=1 assert(tonumber(g.Text),"номер") end end return n end
assert(flags()>=2,"флажков "..flags())
-- эхо подъезжает
local bow=0 local e=list[1] local edge=f:FindFirstChild("EchoEdge") local lit=false
for q=1,90 do local at=me.CFrame.Position e.CFrame=R.CFrame.new(at.X+30-q*0.28,1.5,at.Z) boot_frame(1/30) lit=lit or edge.Enabled and edge.OutlineTransparency<0.7
 local k=e:FindFirstChild("Costume") if k and k:FindFirstChild("Hub") then local w=k.Hub:FindFirstChildOfClass("Weld") if w then bow=math.max(bow,math.abs(w.C0.c[9])) end end end
assert(lit and edge.Adornee and (edge.Adornee==e or edge.Adornee.Parent==e),"нет обводки")
if e:FindFirstChild("Costume") then assert(bow>0.15,"не кланяется "..bow) end look("meet",me.CFrame.Position)
-- удар
me:SetAttribute("Crashes",(me:GetAttribute("Crashes") or 0)+1) local rip=0 for q=1,14 do local at=me.CFrame.Position e.CFrame=R.CFrame.new(at.X+5,1.5,at.Z) boot_frame(1/30) local n=0 for _,p in f:GetChildren() do if p.Size and p.Size.Y==0.1 and p.Size.X>3 and p.Transparency<1 then n+=1 end end rip=math.max(rip,n) if q==9 then look("hit",at) end end
assert(rip>=2,"нет ряби")
-- доехало
for _,p in list do p:FindFirstChild("Joy").Enabled=true end local stars=0
for q=1,16 do boot_frame(1/30) local n=0 for _,p in f:GetChildren() do if p.Size and p.Size.X<0.71 and p.Size.X==p.Size.Y and p.Transparency==0 then n+=1 end end stars=math.max(stars,n) if q==9 then look("home",me.CFrame.Position) end end
assert(stars>=8,"звёздочек "..stars)
local parts=0 for _,p in f:GetDescendants() do if p.Size and p.CFrame then parts+=1 assert(p.Anchored and not p.CanCollide) for _,v in p.CFrame.c do assert(v==v) end end end
for _,p in list do p:Destroy() end boot_frame(1/30) assert(flags()==0,"флажки остались")
print("ECHO DONE","рябь",rip,"звёздочек",stars,"деталей",parts,"поклон",math.floor(bow*100)/100)
