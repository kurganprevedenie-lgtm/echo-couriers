-- Памятники доставок: встают по одному, рисуются рядом, в новой смене исчезают. Запускает run.py monuments.
local look=MONLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.Monuments) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" then if c:GetAttribute("Echo") then c.Parent=nil else me=c end end end me:SetAttribute("Empty",false)
local F=assert(R.workspace:FindFirstChild("Monuments"),"нет папки") local spots=M.spots(R.require(Shared.Decor).known[Level.id]) local trips=#Level.routes local most,seen=0,{}
local function state() local tops,n=0,0 for _,m in F:GetChildren() do seen[m.Name]=true if m.Name=="MonumentTop" then tops+=1 end for _,p in m.ClassName=="Model" and m:GetChildren() or {m} do n+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end most=math.max(most,n) return tops end
local function run(n) for q=1,n do R.advance(1/30) RS.RenderStepped:Fire(1/30) state() end end
local ghosts={} local function echo() local e=R.Instance.new("Part") e.Name="Robot" e.CFrame=CF.new(0,-60,0) e.Size=V.new(1,1,1) e:SetAttribute("Echo",true) e.Parent=W table.insert(ghosts,e) end
local function put(s) me.CFrame=CF.new(s.gx or s.x,1.5,s.gz or s.z) end local function shot(name) local p=me.CFrame.Position look(name,CF.lookAt(V.new(p.X,46,p.Z+28),V.new(p.X,0,p.Z)),p.X,p.Z) end
run(30) assert(state()==0,"до доставки пусто")
for i=1,trips do put(Level.routes[i]) me:SetAttribute("Empty",true) run(36) if i==2 then shot("fall") end run(30) assert(not spots[i] or state()>=1,"нет памятника "..i) if i==math.ceil(trips/2) then shot("half") end if i<trips then me:SetAttribute("Empty",false) echo() run(15) end end
run(60) shot("all") local s=spots[1] or spots[2] local p=me.CFrame me.CFrame=CF.new(s.x,1.5,s.z+9) run(20) look("near",CF.lookAt(V.new(s.x+4,11,s.z+15),V.new(s.x,3,s.z)),s.x,s.z)
me.CFrame=CF.new(9000,1.5,9000) run(3) assert(state()==0,"далёкие не спрятаны") me.CFrame=p run(3) assert(state()>=1)
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Monuments")) W:SetAttribute("Menu",nil) run(5) for _,e in ghosts do e.Parent=nil end me:SetAttribute("Empty",false) run(20) assert(state()==0,"новая смена, а памятники стоят") assert(seen.GoldCoin)
assert(most<=170,"деталей "..most) print("MONUMENTS DONE","мест",#spots,"деталей",most)
