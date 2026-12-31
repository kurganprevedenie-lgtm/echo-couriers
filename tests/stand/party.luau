-- Украшенные дома, большое событие смены и занятия жителей. Запускает run.py party.
local Level=R.require(Shared.Level) local MapEvents=R.require(Shared.MapEvents) local Festive=R.require(Shared.Festive)
local W=R.workspace.EchoCouriersWorld
local look=PARTYLOOK or function() end
local function wait(s) for q=1,math.ceil(s*30) do boot_frame(1/30) end end
local function finite(f) for _,p in f:GetDescendants() do if p.CFrame then for _,v in p.CFrame.c do assert(v==v,"не число") end assert(not p.CanCollide and p.Anchored,"твёрдая деталь "..p.Name) end end end
W:SetAttribute("Menu",nil) wait(3)
local trips=#Level.routes local spots=#Festive.spots(Level) local got={show=0,parts=0,busy=0,icons=0}
local function gear(name) local n=0 for _,m in R.workspace.Strollers.Gear:GetChildren() do if m.Name==name then n+=1 end end return n end
local function robot() for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then return c end end end
for q=1,12 do wait(1) if gear("Prop")>got.busy then got.busy=gear("Prop") look("chore") end end
for done=1,trips-1 do
 local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W
 wait(1.2) got.icons=math.max(got.icons,gear("Icon"))
 local f=R.workspace:FindFirstChild("MapShow")
 if done<MapEvents.trip(Level.id,trips) then assert(not f,"событие раньше времени") end
 if f and got.show==0 then got.show=done wait(MapEvents.maps[Level.id].long/2) finite(f) got.parts=#f:GetDescendants() look("show") wait(MapEvents.maps[Level.id].long/2+3) assert(not R.workspace:FindFirstChild("MapShow"),"событие не кончилось") end
end
assert(got.show==MapEvents.trip(Level.id,trips),"события не было")
wait(3) local f=assert(R.workspace:FindFirstChild("Festive"),"нет украшений") finite(f) finite(R.workspace.Strollers)
local homes,bulbs=0,0 for _,m in f:GetChildren() do if m.Name=="Festive" then homes+=1 elseif m.Name=="Bulb" then bulbs+=1 end end
assert(homes>=math.min(spots,trips-1)-2,`украшено {homes} из {spots}`) assert(bulbs>=8,"лампочек "..bulbs)
look("home")
robot():SetAttribute("Crashes",(robot():GetAttribute("Crashes") or 0)+1) wait(0.6) got.icons=math.max(got.icons,gear("Icon"))
assert(got.icons>0,"нет значков") assert(got.busy>0,"никто ничем не занят")
W:SetAttribute("Menu",true) wait(1.5) assert(not R.workspace:FindFirstChild("Festive") and not R.workspace:FindFirstChild("MapShow"),"осталось в меню")
print("PARTY DONE","домов",homes,"лампочек",bulbs,"событие после",got.show,"заняты",got.busy,"значков",got.icons)
