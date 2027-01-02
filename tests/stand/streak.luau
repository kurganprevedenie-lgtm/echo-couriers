-- «Чистая езда» на вид: значки собрались, удар, доставка, новая смена. Запускает run.py streak.
local look=STREAKLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Streak=R.require(Shared.Streak) local RS=R.service("RunService") local NEON=R.Enum.Material.Neon
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Streak") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local px,pz=me.CFrame.X,me.CFrame.Z local dir=px>0 and -1 or 1 me:SetAttribute("Crashes",0)
local function run(n,v,f) for q=1,n do px+=(v or 0)*dir if math.abs(px)>60 then dir=px>0 and -1 or 1 end me.CFrame=CF.new(px,1.5,pz) if f then f(q) end R.advance(1/30) RS.RenderStepped:Fire(1/30) end end
local function state() local t,s,parts=0,0,0 for _,m in F:GetChildren() do if m.Name=="StreakToken" then t+=1 for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end else parts+=1 if m.Name=="StreakStar" then s+=1 end end end return t,s,parts end
local function eye() return CF.lookAt(V.new(px,9,pz+13),V.new(px,1,pz)) end
-- удар в начале, чтобы считать с нуля
me:SetAttribute("Crashes",1) run(60) assert((state())==0,"значки остались после удара "..(state()))
run(100) assert((state())==0,"стоит на месте, а значок появился")
run(100,1) local one=state() assert(one==1,"после 100 studs значков "..one)
run(900,1) local t,s,parts=state() assert(t==5 and s==Streak.STARS,"собрано "..t.." звёзд "..s) assert(parts<=50,"деталей "..parts)
run(40) look("full",eye(),px,pz) look("game",CF.lookAt(V.new(px,46,pz+28),V.new(px,0,pz)),px,pz)
-- все рядом с машиной и не в ней
for _,m in F:GetChildren() do if m.Name=="StreakToken" then local p=m:GetChildren()[1].CFrame local d=math.sqrt((p.X-px)^2+(p.Z-pz)^2) assert(d>2.4 and d<5.2,"далеко от машины "..d) end end
-- доставка: подпрыгивают
local function high() local h=0 for _,m in F:GetChildren() do if m.Name=="StreakToken" then h=math.max(h,m:GetChildren()[1].CFrame.Y) end end return h end
local h0,h1=high(),0 me:SetAttribute("Empty",true) run(30,0,function(q) h1=math.max(h1,high()) if q==16 then look("cheer",eye(),px,pz) end end) me:SetAttribute("Empty",false) assert(h1>h0+0.6,"не радуются "..h0 .." "..h1) run(60)
-- машину переставили на старт: значки остались и не летят через карту
px=px>0 and px-40 or px+40 run(1) for _,m in F:GetChildren() do if m.Name=="StreakToken" then assert(math.abs(m:GetChildren()[1].CFrame.X-px)<6,"отстали") end end assert((state())==5)
-- удар: раскатились и исчезли
me:SetAttribute("Crashes",2) run(14) assert((state())==5,"сразу пропали") look("crash",eye(),px,pz) run(50) local t2,s2=state() assert(t2==0 and s2==0,"не исчезли "..t2.." "..s2)
run(240,1) assert((state())==2,"не копит заново") W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Streak")) W:SetAttribute("Menu",nil) run(3) assert(R.workspace:FindFirstChild("Streak") and (state())==0,"остались после меню")
print("STREAK DONE","деталей",parts,string.format("прыжок %.1f",h1-h0))
