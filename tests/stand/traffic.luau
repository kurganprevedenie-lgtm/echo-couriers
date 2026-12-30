-- Транспорт на заднем плане. Запускает run.py traffic.
local look=TRAFFICLOOK or function() end local Traffic=R.require(Shared.Traffic)
local Level=R.require(Shared.Level) local W=R.workspace.EchoCouriersWorld
local real,spot=R.workspace.CurrentCamera,R.CFrame.new(0,52,30)
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return spot end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function see(x,z) spot=R.CFrame.lookAt(R.Vector3.new(x,52,z+30),R.Vector3.new(x,0,z)) end
local function run(n) for q=1,n do boot_frame(1/30) end end
local function count(f) local n=0 for _,p in f:GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide,"твёрдое") for _,v in p.CFrame.c do assert(v==v,"не число") end end end return n end
W:SetAttribute("Menu",nil)
run(40) local f=assert(R.workspace:FindFirstChild("Traffic"),"нет транспорта") local half=Level.size/2 local most,moved=0,0
for n,lane in Traffic.maps[Level.id] do local s,a=lane.side,(lane.at or 0)*half
 local cx,cz=if s=="W" then -half+10 elseif s=="E" then half-10 else a,if s=="N" or not s then -half+10-math.max(lane.out-22,0) else a
 see(cx,cz) local best=nil for q=1,1500 do boot_frame(1/30) if q%5==0 then local d=1e9 for _,m in f:GetChildren() do if m.Name=="Vehicle" then local p=m:FindFirstChildWhichIsA("BasePart",true) d=math.min(d,(p.Position-R.Vector3.new(cx,p.Position.Y,cz)).Magnitude) end end if d<34 then best=d break end end end
 assert(best,"не приехал "..lane.kind) run(12) most=math.max(most,count(f)) look(lane.kind..n,cx,lane.y,cz-(if s=="N" or not s then lane.out else 0),s) moved+=1 end
W:SetAttribute("Menu",true) boot_frame(1/30) assert(not R.workspace:FindFirstChild("Traffic")) assert(most<700,"деталей рядом "..most)
print("TRAFFIC DONE","линий",moved,"рядом деталей",most)
