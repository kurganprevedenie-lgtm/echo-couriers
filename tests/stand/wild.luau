-- Звери и птицы. Запускает run.py wild.
local look=WILDLOOK or function() end local Decor=R.require(Shared.Decor) local Wild=R.require(Shared.Wild)
local Level=R.require(Shared.Level) local W=R.workspace.EchoCouriersWorld
local real,spot=R.workspace.CurrentCamera,R.CFrame.new(0,52,30)
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return spot end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function see(x,z) spot=R.CFrame.lookAt(R.Vector3.new(x,52,z+30),R.Vector3.new(x,0,z)) end
local function run(n) for q=1,n do boot_frame(1/30) end end
local function count(f) local n=0 for _,p in f:GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide,"твёрдое") for _,v in p.CFrame.c do assert(v==v,"не число") end end end return n end
W:SetAttribute("Menu",nil)
run(420) local f=assert(R.workspace:FindFirstChild("Wild"),"нет зверей")
local list=Wild.spots(assert(Decor.known[Level.id])) local most,seen=0,{}
local car for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then car=c end end assert(car,"нет машины")
for i=1,#Level.routes-1 do local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end
for _,a in list do if not seen[a.kind] then seen[a.kind]=true see(a.x,a.z) run(50) most=math.max(most,count(f))
 look(a.kind.."1",a.x,a.y,a.z) see(a.x,a.z) for q=1,14 do car.CFrame=R.CFrame.new(a.x+4-q*0.2,1.5,a.z+5) boot_frame(1/30) end count(f) look(a.kind.."2",a.x,a.y,a.z) see(a.x,a.z) end end
see(3000,3000) run(20) assert(#f:GetChildren()==0,"далёкие не убраны")
W:SetAttribute("Menu",true) boot_frame(1/30) assert(not R.workspace:FindFirstChild("Wild")) assert(most>20 and most<900,"деталей рядом "..most)
print("WILD DONE","зверей",#list,"рядом деталей",most)
