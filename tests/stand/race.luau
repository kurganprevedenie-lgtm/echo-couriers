-- Гонка на вид: сервер изображаем сами. Старт, обгон, далёкий соперник, финиш, пьедестал, уборка. Запускает run.py race.
local look=RACELOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local id=PICK local Level=R.require(Shared.Level) local Show=R.require(Shared.RaceShow)
W:SetAttribute("Menu",nil) for q=1,20 do boot_frame(1/30) end
local net=R.service("ReplicatedStorage").RaceNet local me=R.service("Players").LocalPlayer.UserId local now=function() return R.workspace:GetServerTimeNow() end
local list={{id=me,name="Я",done=0,lastAt=0,out=false},{id=900001,name="Гость",done=0,lastAt=0,out=false},{id=900002,name="Друг",done=0,lastAt=0,out=false}}
local start=now()+2 local function say(phase,results) net:WaitForChild("Event").OnClientEvent:Fire({phase=phase,round=1,map=id,queue={},racers=phase=="idle" and {} or list,results=results or {},startAt=start,endsAt=start+400}) end
local function me_() for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then return c end end end
local function rivals(a,b) net:WaitForChild("Motion").OnClientEvent:Fire({{900001,a[1],a[2],0,0},{900002,b[1],b[2],0,0}}) end
local f=assert(R.workspace:FindFirstChild("RaceLife"),"нет папки") local function finite() local n=0 for _,p in f:GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide,"мешает "..p.Name) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end return n end
assert(finite()==0,"до гонки пусто")
say("countdown") local r=Level.routes[1] local yaw=r.yaw local fx,fz=-math.sin(yaw),-math.cos(yaw)
for q=1,40 do rivals({r.sx+fz*4,r.sz+fx*4},{r.sx+fz*-60,r.sz+fx*60}) boot_frame(1/30) end
local at=me_().CFrame.Position assert(f:FindFirstChild("RaceGate"),"нет ворот") local fans=0 for _,m in f:GetChildren() do if m.Name=="RaceFan" then fans+=1 end end assert(fans>=2,"трибуны "..fans)
local full=finite() look("start",at.X,at.Z-6,46)
say("running") for q=1,40 do boot_frame(1/30) end
-- соперник отстаёт: ветер, второй далеко: столбик или стрелка
local wind=0 for q=0,20 do at=me_().CFrame.Position local k=8-q*0.9 rivals({at.X+fx*k-fz*3,at.Z+fz*k+fx*3},{at.X+20,at.Z-22}) for w=1,3 do boot_frame(1/30) local n=0 for _,p in f:GetChildren() do if p.Size and p.Size.Z==5 and p.Size.X<0.2 then n+=1 end end if n>wind then wind=n if n>5 then look("pass",at.X,at.Z,40) end end end end assert(wind>=6,"нет ветра "..wind)
rivals({at.X+70,at.Z},{at.X-20,at.Z-24}) for q=1,20 do boot_frame(1/30) end local arrow=false for _,p in f:GetChildren() do arrow=arrow or p.Size and p.Size.Z==2.2 end assert(arrow,"нет стрелки") finite()
-- флажки каждой поездки
local flags=0 for d=1,#Level.routes-1 do list[1].done=d say("running") boot_frame(1/30) for _,m in f:GetChildren() do if m.Name=="TurnFlag" then flags+=1 end end end
local t=Show.tape() list[2].time=99 list[2].done=#Level.routes say("running") for q=1,18 do boot_frame(1/30) end look("tape",t.x,t.z,30) finite()
local turn,trip=nil,1 for i=1,#Level.routes do local all=Show.turns(i) if #all>1 then turn,trip=all[1],i break end end if turn then list[1].done=trip-1 say("running") boot_frame(1/30) look("turn",turn.x,turn.z,34) end
list[1].time=80 say("idle",{list[1],list[2],list[3]}) for q=1,150 do boot_frame(1/30) end at=me_().CFrame.Position
assert(f:FindFirstChild("Podium"),"нет пьедестала") finite() look("podium",at.X,at.Z-12,30) local papers=#f.Podium:GetChildren()
for q=1,30*24 do boot_frame(1/30) end assert(not f:FindFirstChild("Podium"),"пьедестал остался") local left=finite() assert(left<14,"не убрано "..left)
print("RACE DONE","деталей",full,"зрителей",fans,"флажков за смену",flags,"ветер",wind,"пьедестал",papers)
