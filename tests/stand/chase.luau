-- «Облава»: сначала настоящий режим 12 секунд, потом вид города на каждой тревоге, поимка и финал. Запускает run.py chase.
local look=CHASELOOK or function() end local V,CF=R.Vector3,R.CFrame
local function finite(f) local n=0 for _,p in f:GetDescendants() do if p.ClassName=="Part" then n+=1 assert(p.Anchored and not p.CanCollide,"деталь мешает") for _,v in p.CFrame.c do assert(v==v and math.abs(v)<5000,"не число") end assert(p.Size.X>0 and p.Size.X<200) end end return n end
local Chase,Show=R.require(Shared.Chase),R.require(Shared.ChaseShow)
R.require(client.ChaseMode).run() for q=1,3 do boot_frame(1/60) end
local W=assert(R.workspace:FindFirstChild("ChaseWorld"),"режим не запустился") assert(W.ChaseLife)
local uis=R.service("UserInputService") R.keys.W=true
for q=1,2 do uis.InputBegan:Fire({KeyCode=R.Enum.KeyCode.W,UserInputType=R.Enum.UserInputType.Keyboard},false) end
for q=1,12*60 do if q%200==0 then for z=1,2 do uis.InputBegan:Fire({KeyCode=R.Enum.KeyCode.W,UserInputType=R.Enum.UserInputType.Keyboard},false) end end boot_frame(1/60) end
local real=finite(W.ChaseLife) assert(real>0,"болельщиков нет")
W.ChaseLife:Destroy()
local life=R.require(client.ChaseLife).new(W) local f=W.ChaseLife for _,q in W:GetChildren() do if q.Name=="Quarter" then q.Parent=W end end
local at,x,z=nil,Chase.world(5,5)
local function play(sec,o) for q=1,sec*30 do R.advance(1/30) if o.move then x+=o.move end life.update({focus=V.new(x,0,z),place=CF.new(x,1.5,z)*CF.Angles(0,-math.pi/2,0),alert=o.alert or 1,sold=o.sold or 0,dash=o.dash==true,caught=o.caught==true,ending=o.ending,danger=o.danger or 0,dt=1/30}) end end
local seen={}
for a=1,5 do play(2,{alert=a}) local n=finite(f) look("alert"..a,x,z) local kinds=0 for _,m in f:GetChildren() do if m.Name=="Alert" then kinds+=1 end end seen[a]=kinds assert((a==1)==(kinds==0),"вещи тревоги "..a) assert(n<900,"деталей много "..n) end
assert(seen[5]>=seen[2]) play(0.5,{alert=2,dash=true,move=0.9}) look("dash",x,z) local fire=0 for _,p in f:GetChildren() do if p.ClassName=="Part" then fire+=1 end end assert(fire>12,"рывок не горит") play(1.5,{alert=1})
play(0.6,{caught=true}) assert(f:FindFirstChild("Cage"),"нет клетки") look("caught",x,z) play(0.3,{}) assert(not f:FindFirstChild("Cage"))
x,z=0,0 play(4.2,{ending="win",sold=24}) look("win",x,z) finite(f) life.clear() play(1,{}) local a=#f:GetChildren() play(20,{}) assert(#f:GetChildren()<=a+3,"детали копятся")
-- мастерская
local Places=R.require(Shared.ChasePlaces) for _,p in Places.all do if p.kind=="shop" then x,z=p.x,p.z break end end look("shop",x,z)
print("CHASE DONE","деталей в режиме",real,"вещей по тревоге",table.concat(seen," "))
