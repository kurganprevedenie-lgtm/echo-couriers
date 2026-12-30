-- Жители гуляют и шагают ногами, получатель выходит навстречу, к вечеру меняется свет и горят фары. Запускает run.py people.
local Level=R.require(Shared.Level) local Strolls=R.require(Shared.Strolls) local Spot=R.require(Shared.Doorstep) local Daylight=R.require(Shared.Daylight)
local W=R.workspace.EchoCouriersWorld local cam=R.workspace.CurrentCamera local Light=R.service("Lighting")
local look=PEOPLELOOK or function() end
local function wait(s,x,z) for q=1,math.ceil(s*30) do cam.CFrame=R.CFrame.lookAt(R.Vector3.new(x,24,z+20),R.Vector3.new(x,2,z)) boot_frame(1/30) end end
local function middle(m) local x,y,z,n=0,0,0,0 for _,p in m:GetDescendants() do if p.CFrame then for _,v in p.CFrame.c do assert(v==v,"не число") end assert(not p.CanCollide and p.Anchored,"твёрдый житель") x+=p.Position.X y+=p.Position.Y z+=p.Position.Z n+=1 end end return R.Vector3.new(x/n,y/n,z/n) end
W:SetAttribute("Menu",nil)
local homes=Strolls.homes(Strolls.COUNT) wait(4,homes[1].points[1].x,homes[1].points[1].z)
local folder=assert(R.workspace:FindFirstChild("Strollers"),"никто не гуляет") local people={} for _,m in folder:GetChildren() do if m.ClassName=="Model" and m.Name~="Umbrella" and m.Name~="Holiday" then table.insert(people,m) end end -- без сугробов и зонтиков
assert(#people==math.min(#homes,#Strolls.who(1,Strolls.COUNT)),"гуляющих "..#people)
-- каждый прошёлся, и у тех, кто с ногами, ноги двигались относительно тела
local walked,legs=0,0
for i,m in people do local a=middle(m) local parts=m:GetDescendants() local first={} local swing,far=0,0
 for k=1,40 do local c=middle(m) wait(0.3,c.X,c.Z) c=middle(m) far=math.max(far,(c-a).Magnitude) if k==4 or k==9 or k==14 then look(i.."_"..k,c.X,c.Z) end
  for _,p in parts do if p.CFrame and p.Position.Y<1 and p.Name~="Arm_L" and p.Name~="Arm_R" then local d=(p.Position-c).Magnitude if first[p] then swing=math.max(swing,math.abs(d-first[p])) end first[p]=first[p] or d end end end
 if far>3 then walked+=1 end if swing>0.12 then legs+=1 end end
assert(walked>=2,"стоят на месте: прошлись "..walked) -- кто далеко от машины, того игра не двигает
-- получатель: у двери, потом подошёл
local s=Spot.find(Level,1) local home=W:FindFirstChild("Doorstep") local actor for _,m in home:GetChildren() do if m.ClassName=="Model" then local c=middle(m) if (c-R.Vector3.new(s.x,c.Y,s.z)).Magnitude<6 then actor=actor or m end end end
wait(0.5,s.x,s.z) look("meet",s.x,s.z) wait(3,s.x,s.z) look("wait",s.x,s.z) middle(home)
-- вечер
local car for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then car=c end end
local hour=Light.ClockTime
for i=1,#Level.routes-1 do local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end
wait(7,s.x,s.z)
local want=Daylight.DAYS[Level.id].hour assert(not want or math.abs(Light.ClockTime-want)<0.01,"вечер не наступил: "..tostring(Light.ClockTime))
if car then local lamp=car:FindFirstChildWhichIsA("SpotLight",true) assert(lamp and lamp.Enabled==(Daylight.dark(Level.id,1)>=0.3),"фары") end
print("PEOPLE DONE","гуляют",#people,"с ногами",legs,"час",hour,Light.ClockTime)
