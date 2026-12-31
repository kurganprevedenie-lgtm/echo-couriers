-- Фонарики у дорог на вид. Запускает run.py lamps.
local look=LAMPLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Lamps=R.require(Shared.Lamps) local Day=R.require(Shared.Daylight)
W:SetAttribute("Menu",nil) for q=1,260 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Lamps") assert(F,"нет папки") local RS=R.service("RunService")
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local spots=Lamps.spots(R.require(Shared.Decor).known[Level.id])
R.require(Shared.SkyShade).over=function() return 0 end local dark=1 Day.dark=function() return dark end
local eye={} local function run(n) for q=1,n do R.advance(1/30) if eye[1] then R.workspace.CurrentCamera.CFrame=eye[1] end RS.RenderStepped:Fire(1/30) end end
local function state() local lit,pool,all,parts=0,0,0,0 local tones={} for _,m in F:GetChildren() do if m.Name=="LampPool" then pool+=1 parts+=1 else all+=1 for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000) end if p.Material==R.Enum.Material.Neon then lit+=1 tones[string.format("%.1f %.1f %.1f",p.Color.R,p.Color.G,p.Color.B)]=true end end end end return lit,pool,all,parts end
local s=spots[math.floor(#spots/2)] local function stay(x,z) me.CFrame=CF.lookAt(V.new(x,1.5,z),V.new(s.x,1.5,s.z)) eye[1]=CF.lookAt(V.new(s.x,46,s.z+28),V.new(s.x,0,s.z)) R.workspace.CurrentCamera.CFrame=eye[1] end
stay(s.x+9,s.z+9) dark=0 run(90) local a,p0=state() local n0=a
dark=1 run(60) local b,p1,all,parts=state() assert(b>a and b>0,"вечером не загорелись "..a.." "..b) assert(p1>=1 and p1<=Lamps.POOLS*2,"пятен "..p1) assert(parts<=240,"деталей "..parts)
look("evening",eye[1],s.x,s.z) look("near",CF.lookAt(V.new(s.x+3,8,s.z+9),V.new(s.x,1.2,s.z)),s.x,s.z)
-- день: спят, но волна после доставки видна
dark=0 run(120) assert((state())==0,"днём горят "..(state())) me:SetAttribute("Empty",true) run(8) local w=state() assert(w>0,"нет волны") run(150) assert((state())==0,"волна не погасла") me:SetAttribute("Empty",false)
-- удар притушил и отпустил
dark=1 run(90) local function bright() local t=0 for _,m in F:GetChildren() do if m.Name~="LampPool" then for _,p in m:GetChildren() do if p.Material==R.Enum.Material.Neon and math.abs(p.CFrame.X-s.x)<3 and math.abs(p.CFrame.Z-s.z)<3 then t+=p.Color.R+p.Color.G+p.Color.B end end end end return t end
local t0=bright() me:SetAttribute("Crashes",(me:GetAttribute("Crashes") or 0)+1) run(13) local t1=bright() run(60) local t2=bright() assert(t1<t0*0.85 and math.abs(t2-t0)<t0*0.03,"удар "..t0.." "..t1.." "..t2)
-- меню и другая карта: ничего не остаётся
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Lamps")) W:SetAttribute("Menu",nil) run(20) assert(R.workspace:FindFirstChild("Lamps"))
print("LAMPS DONE","рядом",all,"деталей",parts,"горят",b,"пятен",p1/2)
