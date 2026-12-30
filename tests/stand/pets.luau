-- Все питомцы рядом с машиной: дождь, снег, стоянка, вечер. Запускает run.py pets.
local look=PETSLOOK or function() end local Level=R.require(Shared.Level) local Pets=R.require(Shared.Pets) local Model=R.require(Shared.PetModel)
local W=R.workspace.EchoCouriersWorld local me=R.service("Players").LocalPlayer
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local car for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then car=c end end assert(car,"нет машины")
local ids={} for _,p in Pets.list do table.insert(ids,p.id) end
local all={} for n,id in Level.ids do if id==Level.id then for i=n,#ids,#Level.ids do table.insert(all,ids[i]) end end end -- каждая карта берёт свою часть, вместе все
-- Погоду держит стенд: карта ставит свою каждый кадр.
local sky={} local get=W.GetAttribute
local real=rawget(W,"GetAttribute") rawset(W,"GetAttribute",function(self,k) if k=="Rain" then return sky.Rain or false elseif k=="Fall" then return sky.Fall end return get(self,k) end)
local path=R.require(Shared.Decor).ways() local way=1 local at=R.Vector3.new(path[1].x,1.5,path[1].z)
local function hold(n,speed) for q=1,n do if speed then way=way%math.min(#path,60)+speed/60 local p=path[math.max(math.floor(way),1)] at=R.Vector3.new(p.x,1.5,p.z) end car.CFrame=R.CFrame.new(at) boot_frame(1/30) end end
local function finite() for _,m in W:GetChildren() do if m.ClassName=="Model" then for _,p in m:GetDescendants() do if p.Size and p.CFrame then for _,v in p.CFrame.c do assert(v==v and math.abs(v)<1e4,"не число") end end end end end end
local seen=0
for i=1,#all,2 do local pair=all[i]..(all[i+1] and ","..all[i+1] or "")
 me:SetAttribute("TryPets",pair) hold(20) for id in string.gmatch(pair,"[^,]+") do assert(W:FindFirstChild(id),"нет питомца "..id) seen+=1 end
 local first=i==1
 sky.Rain=true sky.Fall="rain" hold(first and 130 or 25,18) sky.Rain=true hold(75) finite() for id in string.gmatch(pair,"[^,]+") do local b=W:FindFirstChild(id):FindFirstChildWhichIsA("BasePart",true).Position assert((b-at).Magnitude<4.5,id.." не спрятался") end if first then look("hide",at.X,at.Z) end
 sky.Rain=false sky.Fall=nil hold(8) finite() if first then look("shake",at.X,at.Z) end hold(first and 60 or 25) finite()
 if first then for q=1,30 do sky.Fall="snow" hold(1,14) end hold(10) look("snow",at.X,at.Z) sky.Fall=nil
  for e=1,#Level.routes-1 do local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end hold(110) finite() look("moth",at.X,at.Z) hold(260) finite() look("sleep",at.X,at.Z) end
end
print("PETS DONE","питомцев",seen)
