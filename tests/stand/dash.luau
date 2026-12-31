-- Рывок: четыре трюка, волна, огонь, копии, пыль и стая зверей. Запускает run.py dash.
local look=DASHLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.DashShow) local H=R.require(Shared.Herd) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end me:SetAttribute("Empty",false) me:SetAttribute("Crashes",0)
local F,G=assert(R.workspace:FindFirstChild("DashFx"),"нет рывка"),assert(R.workspace:FindFirstChild("Herd"),"нет стаи")
local x,z=-60,0 local seen,most={},0
local function count() local n=0 for _,f in {F,G} do for _,m in f:GetChildren() do seen[m.Name]=true for _,p in m.ClassName=="Model" and m:GetChildren() or {m} do n+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end end most=math.max(most,n) end
local function cart() for _,c in W:GetChildren() do if c.Name=="SkinCar" then return c end end end
local function high() local c=cart() if not c then return 1.5 end local s,n=0,0 for _,p in c:GetChildren() do s+=p.CFrame.Y n+=1 end return s/n end
local function run(n,v) for q=1,n do x+=v me.CFrame=CF.lookAt(V.new(x,1.5,z),V.new(x+1,1.5,z)) R.advance(1/30) RS.RenderStepped:Fire(1/30) count() end end
local function shot(name) local p=me.CFrame.Position look(name,CF.lookAt(V.new(p.X-3,15,p.Z+17),V.new(p.X-3,1,p.Z)),p.X,p.Z) look(name.."_game",CF.lookAt(V.new(p.X,46,p.Z+28),V.new(p.X,0,p.Z)),p.X,p.Z) end
run(30,0.9) assert(#F:GetChildren()==0 and #G:GetChildren()==0,"без рывка пусто") local flat=high()
for n,kind in M.list do if x>50 then x=-60 run(5,0) end run(9,1.7) assert(#F:GetChildren()>10,"нет эффектов: "..kind) assert(#G:GetChildren()>=4,"нет стаи") if kind~="wheelie" and cart() then assert(high()>flat+0.8,kind..": машина не подпрыгнула "..high()-flat) end run(3,1) shot(kind) run(75,0.4) assert(#F:GetChildren()==0 and #G:GetChildren()==0,kind..": осталось "..#F:GetChildren().." и "..#G:GetChildren()) assert(not cart() or math.abs(high()-flat)<0.4,kind..": машина не встала ровно") end
for _,k in {"DashRing","DashGhost","DashFire","DashDust","HerdBeast","HerdSpark"} do assert(seen[k],"нет "..k) end
x=-60 run(5,0) run(8,1.7) me:SetAttribute("Crashes",1) run(3,0) assert(not cart() or math.abs(high()-flat)<0.6,"после удара висит в воздухе") run(60,0) W:SetAttribute("Menu",true) run(3,0) assert(not R.workspace:FindFirstChild("DashFx") and not R.workspace:FindFirstChild("Herd")) W:SetAttribute("Menu",nil) run(5,0)
assert(most<=260,"деталей "..most) print("DASH DONE","деталей",most)
