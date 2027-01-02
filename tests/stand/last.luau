-- Последняя поездка: праздник начинается только в ней, едет за машиной, кончается с новой сменой. Запускает run.py last.
local look=LASTLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.LastTrip) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
for _,c in W:GetChildren() do if c.Name=="Robot" and c:GetAttribute("Echo") then c.Parent=nil end end
local function run(n,f) for q=1,n do R.advance(1/30) RS.RenderStepped:Fire(1/30) if f then f() end end end
local ghosts={} local function echo() local e=R.Instance.new("Part") e.Name="Robot" e.CFrame=CF.new(0,-60,0) e.Size=V.new(1,1,1) e:SetAttribute("Echo",true) e.Parent=W table.insert(ghosts,e) end
local trips=#Level.routes for n=1,trips-2 do echo() end run(30) assert(not R.workspace:FindFirstChild("LastTrip"),"праздник раньше последней поездки")
me.CFrame=CF.new(0,1.5,0) echo() run(45) local F=assert(R.workspace:FindFirstChild("LastTrip"),"праздника нет")
local most,seen=0,{} run(360,function() local n=0 for _,m in F:GetChildren() do seen[m.Name]=true local list=m.ClassName=="Model" and m:GetChildren() or {m} for _,p in list do n+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end most=math.max(most,n) end)
for _,k in {"PartySpot","PartyBeam","PartyPaper","PartyBalloon","PartyGift","PartyToy"} do assert(seen[k] or k=="PartyGift" or k=="PartyToy","нет "..k) end assert(most<=125,"деталей "..most)
local p=me.CFrame.Position local eye=CF.lookAt(V.new(p.X,46,p.Z+28),V.new(p.X,0,p.Z)) look("a",eye,p.X,p.Z) run(50) look("b",eye,p.X,p.Z)
me.CFrame=CF.new(30,1.5,0) run(60) for _,m in F:GetChildren() do if m.Name=="PartySpot" then assert(math.abs(m.CFrame.X-30)<22,"пятно отстало") end end
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("LastTrip")) W:SetAttribute("Menu",nil) run(20) assert(R.workspace:FindFirstChild("LastTrip"))
for _,e in ghosts do e.Parent=nil end run(20) assert(not R.workspace:FindFirstChild("LastTrip"),"новая смена, а праздник идёт") print("LAST DONE","деталей",most,"подарки",seen.PartyGift and 1 or 0)
