-- Мелочи пола и стен, окошки с жильцами. Запускает run.py decor.
local Level=R.require(Shared.Level) local Decor=R.require(Shared.Decor) local W=R.workspace.EchoCouriersWorld local look=DECORLOOK or function() end
local real,spot=R.workspace.CurrentCamera,R.CFrame.new(0,52,30)
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return spot end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function see(x,z) spot=R.CFrame.lookAt(R.Vector3.new(x,52,z+30),R.Vector3.new(x,0,z)) end
W:SetAttribute("Menu",nil) for q=1,260 do boot_frame(1/30) end local f=assert(R.workspace:FindFirstChild("Decor"),"нет мелочей")
local ways=Decor.ways() local walls=Decor.walls(ways) local roads=Decor.roads(ways)
local most,nook=0,nil for _,s in walls do if s.nook then nook=nook or s end end assert(nook,"нет окошка")
local function count() local n=0 for _,p in f:GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide,"твёрдое") for _,v in p.CFrame.c do assert(v==v,"не число") end end end most=math.max(most,n) return n end
for i=1,#roads,9 do see(roads[i].x,roads[i].z) for q=1,14 do boot_frame(1/30) end count() for _,m in f:GetChildren() do assert((m:FindFirstChildWhichIsA("BasePart",true).Position-R.Vector3.new(roads[i].x,0,roads[i].z)).Magnitude<150,"далёкое не убрано") end end
look("road",roads[3].x,roads[3].z)
see(nook.x,nook.z) for q=1,50 do boot_frame(1/30) end look("nook",nook.x,nook.z)
local who=f:FindFirstChild("Tenant",true) assert(who,"нет жильца")
-- вечер и праздник: приехали все посылки
for i=1,#Level.routes-1 do local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end
for q=1,90 do boot_frame(1/30) end look("party",nook.x,nook.z)
local lit=0 for _,m in f:GetChildren() do if m.Name=="Nook" then for _,p in m:GetChildren() do if p.Size and p.Size.X==0.3 and p.Size.Y==0.3 then lit+=1 end end end end assert(lit>=6,"нет праздника в окне "..lit)
W:SetAttribute("Menu",true) boot_frame(1/30) assert(not R.workspace:FindFirstChild("Decor")) assert(most<2600,"деталей рядом "..most)
print("DECOR DONE","рядом деталей",most,"у стен",#walls)
