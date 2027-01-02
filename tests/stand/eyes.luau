-- Дома с глазами: просыпаются рядом с машиной, следят, пугаются, радуются, засыпают. Запускает run.py eyes.
local look=EYESLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.Houses) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end me:SetAttribute("Empty",false)
local F=assert(R.workspace:FindFirstChild("HouseEyes"),"нет папки") local most=0
local function count() local balls,parts=0,0 for _,p in F:GetChildren() do parts+=1 if p.Name=="EyeBall" then balls+=1 end assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end most=math.max(most,parts) return balls end
local function run(n) for q=1,n do R.advance(1/30) RS.RenderStepped:Fire(1/30) count() end end
local function put(x,z) me.CFrame=CF.new(x,1.5,z) end local function shot(name,x,z) look(name,CF.lookAt(V.new(x,46,z+28),V.new(x,0,z)),x,z) end
local spots=M.spots[Level.id] local s=spots[1] put(s[1],s[2]+16) run(60) assert(count()>=2,"дом не проснулся") shot("eyes",s[1],s[2]+16)
local s2=spots[math.min(3,#spots)] put(s2[1]+9,s2[2]+13) run(90) assert(count()>=2) shot("eyes2",s2[1]+9,s2[2]+13)
local function size() local b=0 for _,p in F:GetChildren() do if p.Name=="EyeBall" then b=math.max(b,p.Size.X) end end return b end
local calm=size() me:SetAttribute("Crashes",(me:GetAttribute("Crashes") or 0)+1) run(8) assert(size()>calm*1.1,"не испугались") shot("scared",s2[1]+9,s2[2]+13) run(60)
me:SetAttribute("Empty",true) run(20) assert(count()>=2) shot("happy",s2[1]+9,s2[2]+13)
put(9000,9000) run(60) assert(count()==0,"не заснули") put(s[1],s[2]+16) run(40) W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("HouseEyes")) W:SetAttribute("Menu",nil) run(30) assert(count()>=2)
assert(most<=50,"деталей "..most) print("EYES DONE","мест",#spots,"деталей",most)
