-- Кучки у обочин на вид: разлетелись, полежали, собрались. Запускает run.py heaps.
local look=HEAPLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Heaps=R.require(Shared.Heaps) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,260 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Heaps") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local spots=Heaps.spots(R.require(Shared.Decor).known[Level.id]) local s=spots[Heaps.secret(Level.id,#spots)] Heaps.room=function() return 1 end R.require(Shared.Wind).at=function() return 0 end
local eye=CF.lookAt(V.new(s.x,46,s.z+28),V.new(s.x,0,s.z)) local side=math.abs(s.x+30)<Level.size/2 and 1 or -1
local function run(n,f) for q=1,n do if f then f(q) end R.advance(1/30) R.workspace.CurrentCamera.CFrame=eye RS.RenderStepped:Fire(1/30) end end
local function find(name) for _,m in F:GetChildren() do if m.Name==name then local p=m:GetChildren()[1].CFrame if math.abs(p.X-s.x)<3 and math.abs(p.Z-s.z)<3 then return m end end end end
local function wide() local d,top=0,0 for i,p in assert(find("Heap"),"нет кучки"):GetChildren() do if i>1 then local c=p.CFrame d=math.max(d,math.sqrt((c.X-s.x)^2+(c.Z-s.z)^2)) top=math.max(top,c.Y) end end return d,top end
local function check() local parts,heaps=0,0 for _,m in F:GetChildren() do if m.Name=="Heap" then heaps+=1 end for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end return parts,heaps end
me.CFrame=CF.new(s.x+side*30,1.5,s.z) run(30) local d0=wide() assert(d0<2,"не собрана "..d0) assert(not find("HeapGuest"),"гость виден заранее")
local near=CF.lookAt(V.new(s.x+4,9,s.z+13),V.new(s.x,1,s.z)) look("whole",near,s.x,s.z)
-- медленно: цела. Быстро: разлетелась, гость вынырнул
run(40,function(q) me.CFrame=CF.new(s.x+4,1.5,s.z-4+q*0.05) end) assert(wide()<2,"разлетелась от медленной")
me.CFrame=CF.new(s.x+4,1.5,s.z-14) run(2) local high=0 run(28,function(q) me.CFrame=CF.new(s.x+4,1.5,s.z-14+q) if q==22 then look("burst",near,s.x,s.z) end if q>15 then local _,t=wide() high=math.max(high,t) end end)
assert(high>1.3,"не взлетела "..high) assert(find("HeapGuest"),"никто не вынырнул")
me.CFrame=CF.new(s.x+side*30,1.5,s.z) run(75) local d1=wide() assert(d1>3,"не разлетелась "..d1) look("guest",near,s.x,s.z) look("above",eye,s.x,s.z)
run(70) assert(not find("HeapGuest"),"гость не спрятался")
-- пока рядом машина, не собирается; уехала: собралась точно как была
me.CFrame=CF.new(s.x+8,1.5,s.z) run(150) assert(wide()>3,"собралась под колёсами") me.CFrame=CF.new(s.x+side*30,1.5,s.z) run(100) local d2=wide() assert(math.abs(d2-d0)<0.01,"не собралась "..d0 .." "..d2)
-- разлетелась за экраном: когда камера вернулась, ничего не висит в воздухе
me.CFrame=CF.new(s.x+4,1.5,s.z-14) run(2) run(20,function(q) me.CFrame=CF.new(s.x+4,1.5,s.z-14+q) end) me.CFrame=CF.new(s.x+side*30,1.5,s.z) local e0=eye eye=eye+V.new(0,0,s.z>0 and -180 or 180) run(150) eye=e0 run(30) local d3,t3=wide() assert(d3>3 and t3<0.4,"висит "..t3) run(320) assert(math.abs(wide()-d0)<0.01)
-- эхо тоже раскидывает
local e=me:Clone() e:SetAttribute("Echo",true) e.CFrame=CF.new(s.x+4,1.5,s.z-14) e.Parent=W run(15) run(28,function(q) e.CFrame=CF.new(s.x+4,1.5,s.z-14+q) end) run(60) assert(wide()>3,"эхо не задело") e:Destroy()
local parts,heaps=check() assert(parts<=280,"деталей "..parts)
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Heaps")) W:SetAttribute("Menu",nil) run(3) assert(R.workspace:FindFirstChild("Heaps"))
print("HEAPS DONE","рядом",heaps,"деталей",parts,string.format("ширина %.1f -> %.1f -> %.1f, высота %.1f",d0,d1,d2,high))
