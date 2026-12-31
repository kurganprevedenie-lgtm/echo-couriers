-- Машина прокачивается за смену. Запускает run.py power.
local look=POWERLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local P=R.require(Shared.CarPower) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("CarPower") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
for _,c in W:GetChildren() do if c.Name=="Robot" and c:GetAttribute("Echo") then c.Parent=nil end end
local trips=#Level.routes local home=me.CFrame local far=0
local function run(n,v) for q=1,n do far+=v or 0 me.CFrame=home*CF.new(0,0,-(far%20)) R.advance(1/30) RS.RenderStepped:Fire(1/30) end end
local function state() local ups,parts=0,0 for _,m in F:GetChildren() do if m.ClassName=="Model" then ups+=1 for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end else parts+=1 end end return ups,parts end
local function near() for _,m in F:GetChildren() do if m.ClassName=="Model" then for _,p in m:GetChildren() do assert((p.CFrame.Position-me.CFrame.Position).Magnitude<11,"отлетела "..m.Name) end end end end
local function eye() local p=me.CFrame.Position return CF.lookAt(p+V.new(-9,9,11),p) end
local function game_eye() local p=me.CFrame.Position return CF.lookAt(V.new(p.X,46,p.Z+28),V.new(p.X,0,p.Z)) end
run(40) assert((state())==0,"в первой поездке машина простая, а деталей "..(state()))
local ghosts={} local function echo() local e=R.Instance.new("Part") e.Name="Robot" e.CFrame=CF.new(0,-60,0) e.Size=V.new(1,1,1) e:SetAttribute("Echo",true) e.Parent=W table.insert(ghosts,e) end
local last=0 local most=0
for done=1,trips-1 do
 echo() run(13) if done==1 then run(6) look("arrive",eye(),me.CFrame.X,me.CFrame.Z) end run(110,1) local n,parts=state() assert(n==P.stage(done,trips,false),"после "..done.." доставок деталей "..n) assert(n>=last) last=n most=math.max(most,parts) near()
 if done==math.floor(trips/2) then look("half",eye(),me.CFrame.X,me.CFrame.Z) end
end
assert(last==#P.list) assert(most<=60,"деталей "..most) run(40,1.6) look("full",eye(),me.CFrame.X,me.CFrame.Z) look("game",game_eye(),me.CFrame.X,me.CFrame.Z)
local c=me:GetAttribute("Crashes") or 0 me:SetAttribute("Crashes",c+1) run(10,0.3) near() run(30)
for _,e in ghosts do e.Parent=nil end run(30) assert((state())==0,"новая смена, а детали остались")
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("CarPower")) W:SetAttribute("Menu",nil) run(20) assert(R.workspace:FindFirstChild("CarPower"))
print("POWER DONE","улучшений",last,"деталей",most)
