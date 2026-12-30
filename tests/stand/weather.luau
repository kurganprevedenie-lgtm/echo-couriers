-- Погода карты по ходу смены: начинается, кончается, зонтики в дождь, радуга после. Запускает run.py weather.
local Level=R.require(Shared.Level) local MapSky=R.require(Shared.MapSky) local Strolls=R.require(Shared.Strolls)
local W=R.workspace.EchoCouriersWorld local cam=R.workspace.CurrentCamera
local look=WEATHERLOOK or function() end
local function wait(s) for q=1,math.ceil(s*30) do boot_frame(1/30) end end
local function finite(f) local n=0 for _,p in f:GetDescendants() do if p.CFrame then n+=1 for _,v in p.CFrame.c do assert(v==v,"не число") end assert(not p.CanCollide and p.Anchored,"твёрдая погода") end end return n end
W:SetAttribute("Menu",nil) wait(3)
local trips=#Level.routes local most,shades,bow=0,0,false
for done=0,trips-1 do
 if done>0 then local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end
 wait(4.2)
 local part=done/(trips-1) local sky=MapSky.at(Level.id,part) local f=assert(R.workspace:FindFirstChild("MapWeather"),"нет папки погоды")
 local n=finite(f) most=math.max(most,n)
 if sky and sky.fall~="star" then assert(n>=sky.drops*0.8,`{done}: погода не началась, деталей {n}`) elseif not sky and not MapSky.rainbow(Level.id,part) then assert(n==0,`{done}: погода не кончилась, деталей {n}`) end
 local open=0 for _,m in R.workspace.Strollers:GetChildren() do if m.Name=="Umbrella" then open+=1 end end
 finite(R.workspace.Strollers) shades=math.max(shades,open)
 if not (sky and sky.fall=="rain") then assert(open==0,"зонтик без дождя") end
 if MapSky.rainbow(Level.id,part) then assert(n>=60,"нет радуги") if not bow then bow=true look("bow") end end
 if sky and not LOOKED then LOOKED=true look("sky") if sky.fall=="rain" then look("shade") end end
end
local rainy=false for _,s in MapSky.maps[Level.id] do rainy=rainy or s.fall=="rain" end
assert(not rainy or (shades>0 and bow),"дождь без зонтиков или радуги")
W:SetAttribute("Menu",true) wait(1) assert(not R.workspace:FindFirstChild("MapWeather"),"погода осталась в меню")
print("WEATHER DONE","деталей",most,"зонтиков",shades)
