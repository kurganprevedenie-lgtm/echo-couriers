-- Живая дорога: дорожка, предметы, удар, остановка, меню. Запускает run.py road.
local look=ROADLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.RoadMagic) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("RoadMagic") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
me:SetAttribute("Empty",false)
local px,pz=me.CFrame.X,me.CFrame.Z local dir=px>0 and -1 or 1
local function run(n,v,f) for q=1,n do px+=(v or 0)*dir if v and math.abs(px)>70 then dir=px>0 and -1 or 1 end me.CFrame=CF.lookAt(V.new(px,1.5,pz),V.new(px+dir,1.5,pz)) R.advance(1/30) RS.RenderStepped:Fire(1/30) if f then f(q) end end end
local function state() local pads,big,parts=0,0,0 for _,m in F:GetChildren() do if m.Name=="RoadPad" then pads+=1 parts+=1 assert(m.Anchored and not m.CanCollide and not m.CastShadow) else big+=1 for _,p in m:GetChildren() do parts+=1 assert(not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end end return pads,big,parts end
run(100) assert((state())==0,"стоит, а дорожка есть")
local most=0 run(70,1,function() local _,_,n=state() most=math.max(most,n) end) local pads,big=state() assert(pads>=16,"плиток "..pads) assert(most<=150,"деталей "..most)
for _,m in F:GetChildren() do local p=m.Name=="RoadPad" and m or m:GetChildren()[1] assert((p.CFrame.X-px)*dir<1.5,"появилось перед машиной: "..(p.CFrame.X-px)*dir) end
look("side",CF.lookAt(V.new(px-dir*9,13,pz+17),V.new(px-dir*9,0,pz)),px,pz) look("game",CF.lookAt(V.new(px,46,pz+28),V.new(px,0,pz)),px,pz)
me:SetAttribute("Crashes",(me:GetAttribute("Crashes") or 0)+1) run(16) assert((state())==0 and select(2,state())==0,"после удара не спряталось")
run(40,1) assert((state())>5) run(90) assert((state())==0,"остановились, а дорожка осталась") run(30,1) W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("RoadMagic")) W:SetAttribute("Menu",nil) run(3) assert((state())==0)
print("ROAD DONE","плиток",pads,"предметов",big,"деталей",most)
