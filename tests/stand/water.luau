-- Живая вода: рыбы, круги, уточки, волны, трещины, лава, пена. Запускает run.py water.
local Level=R.require(Shared.Level) local Waters=R.require(Shared.Waters) local W=R.workspace.EchoCouriersWorld
local look=WATERLOOK or function() end local V=R.Vector3.new
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local list=Waters.of(Level.id) local sea=Waters.sea[Level.id]
if #list==0 and not sea then assert(not R.workspace:FindFirstChild("WaterView"),"лишняя вода") print("WATER DONE","воды нет") return end
local f=assert(R.workspace:FindFirstChild("WaterView"),"нет воды")
local r for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then r=c end end
-- камера стенда: Main не может увести её к машине
local real,spot=R.workspace.CurrentCamera,R.CFrame.new(0,52,30)
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return spot end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function see(x,z) spot=R.CFrame.lookAt(R.Vector3.new(x,52,z+30),R.Vector3.new(x,0,z)) end
local got={fish=0,ring=0,crack=0,wave=0,swim=0}
local function run(s,z0) for q=1,math.ceil(s*30) do if z0 then r.CFrame=R.CFrame.new(z0[1]+q*0.6,1.5,z0[2]) see(z0[1],z0[2]) end boot_frame(1/30)
 local fish,ring,crack,wave,swim=0,0,0,0,0
 for _,p in f:GetDescendants() do if p.CFrame and p.Size then assert(p.Anchored and not p.CanCollide,"твёрдая деталь") for _,v in p.CFrame.c do assert(v==v,"не число") end end end
 for _,p in f:GetChildren() do if p.ClassName=="Model" then if p.Name=="Fish" then fish+=1 else swim+=1 end elseif p.Transparency<0.98 then if p.Size.X==11 then wave+=1 elseif p.Size.X==0.14 then crack+=1 elseif p.Size.Y==0.05 then ring+=1 end end end
 got.fish=math.max(got.fish,fish) got.ring=math.max(got.ring,ring) got.crack=math.max(got.crack,crack) got.wave=math.max(got.wave,wave) got.swim=math.max(got.swim,swim) end end
-- ставим машину у воды: камера идёт за ней
local b=list[math.ceil(#list/2)] if b then r.CFrame=R.CFrame.new(b.x,1.5,b.z+b.d/2+4) see(b.x,b.z) end run(6) look("water",b and b.x or 0,b and b.z or 0)
W:SetAttribute("Rain",true) for q=1,60 do W:SetAttribute("Rain",true) boot_frame(1/30) end run(0.2) W:SetAttribute("Rain",nil)
if Level.id=="iceport" then run(1.6,{-30,82}) look("ice",10,82) end
if sea then r.CFrame=R.CFrame.new(20,1.5,-Level.size/2+8) see(20,-Level.size/2+8) run(4) look("shore",20,-Level.size/2+8) end
if #list>0 then assert(got.ring>0,"нет кругов") end
if #list>0 and Level.id~="aul" and Level.id~="volcano" then assert(got.fish>0,"рыба не прыгает") end
if Waters.swim[Level.id] then assert(got.swim>0,"нет уточек") end
if Level.id=="iceport" then assert(got.crack>=5,"нет трещин") end
if sea then assert(got.wave>=3,"нет волн "..got.wave) end
local parts=0 for _,p in f:GetDescendants() do if p.Size then parts+=1 end end assert(parts<220,"деталей "..parts)
W:SetAttribute("Menu",true) boot_frame(1/30) assert(not R.workspace:FindFirstChild("WaterView"),"осталось в меню")
print("WATER DONE","рыб",got.fish,"кругов",got.ring,"уточек",got.swim,"волн",got.wave,"трещин",got.crack,"деталей",parts)
