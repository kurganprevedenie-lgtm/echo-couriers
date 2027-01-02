-- Стартовые ворота на вид: выросли, лампочки, уехал, сложились. Запускает run.py start.
local look=STARTLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local StartGate=R.require(Shared.StartGate) local RS=R.service("RunService") local NEON=R.Enum.Material.Neon
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("StartGate") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" then if c:GetAttribute("Echo") then c.Parent=nil else me=c end end end
local px,pz=0,0 local function run(n,f) for q=1,n do if f then f(q) end me.CFrame=CF.new(px,1.5,pz) R.advance(1/30) RS.RenderStepped:Fire(1/30) end end
local function count() local m=F:FindFirstChild("StartGate") if not m then return 0,0 end local lit,parts=0,0 for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) if math.abs(p.Size.X-0.42)<0.01 and p.Material==NEON then lit+=1 end for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end return parts,lit end
local echo={} local most=0
local total=#Level.routes
for _,i in {1,math.ceil(total/2),total} do
 while #echo<i-1 do local e=me:Clone() e:SetAttribute("Echo",true) e.CFrame=CF.new(300,1.5,300) e.Parent=W table.insert(echo,e) end
 px,pz=-300,-300 run(15) assert(count()==0,"ворота не на старте") local r=Level.routes[i] px,pz=r.sx,r.sz run(70)
 local parts,lit=count() most=math.max(most,parts) assert(parts>0,"ворот нет, поездка "..i) assert(lit==i,"лампочек "..lit.." поездка "..i)
 local fx,fz=-math.sin(r.yaw),-math.cos(r.yaw)
 look("trip"..i,CF.lookAt(V.new(px+fx*15+fz*5,11,pz+fz*15-fx*5),V.new(px,1.5,pz)),px,pz) if i==1 then look("above",CF.lookAt(V.new(px,46,pz+28),V.new(px,0,pz)),px,pz) end
 run(14,function(q) px+=fx*0.8 pz+=fz*0.8 end) assert(count()>0) run(8) if i==1 then look("shut",CF.lookAt(V.new(r.sx+fx*15+fz*5,11,r.sz+fz*15-fx*5),V.new(r.sx,1.5,r.sz)),r.sx,r.sz) end run(40) assert(count()==0,"не сложились")
end
assert(most<=45,"деталей "..most) local r=Level.routes[total] px,pz=300,-300 run(15) px,pz=r.sx,r.sz run(20) W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("StartGate")) W:SetAttribute("Menu",nil) run(20) assert(R.workspace:FindFirstChild("StartGate"))
print("START DONE","деталей",most)
