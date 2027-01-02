-- Регулировщики на вид: флажок для эхо, честь своей машине, радость и испуг. Запускает run.py guards.
local look=GUARDLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Guards=R.require(Shared.Guards) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Guards") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" then if c:GetAttribute("Echo") then c.Parent=nil else me=c end end end
local posts=Guards.spots(R.require(Shared.Decor).known[Level.id]) local s=posts[math.ceil(#posts/2)]
local eye=CF.lookAt(V.new(s.x,46,s.z+28),V.new(s.x,0,s.z)) local near=CF.lookAt(V.new(s.x+2,8,s.z+12),V.new(s.x,2,s.z))
local function run(n,f) for q=1,n do if f then f(q) end R.advance(1/30) R.workspace.CurrentCamera.CFrame=eye RS.RenderStepped:Fire(1/30) end end
local function guard() for _,m in F:GetChildren() do local p=m:GetChildren()[1].CFrame if math.abs(p.X-s.x)<1 and math.abs(p.Z-s.z)<1 then return m end end error("рядом нет регулировщика") end
-- высота ткани флажка: предпоследняя пара деталей (палка, ткань, рукавица, рука)
local function flag() local all=guard():GetChildren() return all[#all-2].CFrame.Y end
local function check() local parts=0 for _,m in F:GetChildren() do for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end return parts end
local ax=math.abs(s.x+60)<Level.size/2 and 60 or -60 me.CFrame=CF.new(s.x+ax,1.5,s.z) run(60) local low=flag() look("calm",near,s.x,s.z)
-- своя машина рядом: рука у козырька, флажок внизу
me.CFrame=CF.new(s.x+7,1.5,s.z+7) run(40) assert(math.abs(flag()-low)<0.6,"флажок своей машине") look("salute",near,s.x,s.z)
-- эхо едет к перекрёстку: флажок вверх. Уехало: вниз
local e=me:Clone() e:SetAttribute("Echo",true) e.CFrame=CF.new(s.cx+44,1.5,s.cz) e.Parent=W run(15) local high=0
run(70,function(q) e.CFrame=CF.new(s.cx+44-q,1.5,s.cz) if q==40 then look("flag",near,s.x,s.z) look("above",eye,s.x,s.z) end if q>25 then high=math.max(high,flag()) end end) assert(high>low+1.5,"флажок не поднят "..low.." "..high)
run(60,function(q) e.CFrame=CF.new(s.cx-26-q,1.5,s.cz) end) assert(math.abs(flag()-low)<0.6,"флажок не опущен") e.Parent=nil run(15)
-- доставка: прыгают. Удар: не ломает позу
local h0,h1=0,0 local function head() local t=0 for _,p in guard():GetChildren() do t+=p.CFrame.Y end return t end h0=head() me:SetAttribute("Empty",true) run(40,function() h1=math.max(h1,head()) end) assert(h1>h0+4,"не радуются") me:SetAttribute("Empty",false) run(60)
me:SetAttribute("Crashes",(me:GetAttribute("Crashes") or 0)+1) run(14) look("ouch",near,s.x,s.z) run(40)
local parts=check() assert(parts<=160,"деталей "..parts)
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Guards")) W:SetAttribute("Menu",nil) run(3) assert(R.workspace:FindFirstChild("Guards"))
print("GUARDS DONE","рядом",#F:GetChildren(),"деталей",parts,string.format("флажок %.1f -> %.1f",low,high))
