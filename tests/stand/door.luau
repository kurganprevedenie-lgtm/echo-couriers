-- Крыльцо, окно, ящик, питомец, табличка и радость получателя. Запускает run.py door.
local Level=R.require(Shared.Level) local Spot=R.require(Shared.Doorstep) local Porch=R.require(Shared.Porch) local W=R.workspace.EchoCouriersWorld
local V=R.Vector3.new local look=DOORLOOK or function() end W:SetAttribute("Menu",nil) for q=1,30 do boot_frame(1/30) end
local Door=R.require(client.Doorstep) local home=R.inst("Folder") home.Parent=W
local used,most={},0
local function check() local n=0 for _,p in home:GetDescendants() do if p.CFrame and p.Size then n+=1 assert(p.Anchored and not p.CanCollide,"твёрдое "..p.Name) for _,v in p.CFrame.c do assert(v==v,"не число") end end end most=math.max(most,n) end
for i,r in Level.routes do
 local s=Spot.find(Level,i) Door.show(home,i) local f=assert(home:FindFirstChild("Doorstep"),"нет двери") local car=V(r.gx,0,r.gz)
 local plate=assert(f:FindFirstChild("NamePlate"),"нет таблички") assert(plate:FindFirstChildWhichIsA("TextLabel",true).Text==r.name)
 local flag=f:FindFirstChild("PostFlag"):GetChildren()[1] local low
 for q=1,30 do Door.update(1/15,car,false) end low=flag.CFrame.Position.Y check()
 local actor for _,m in f:GetChildren() do if m.ClassName=="Model" and not ({Door=1,Porch=1,Neighbour=1,PostFlag=1})[m.Name] and not actor then actor=m end end
 if i==1 then look("wait",s.doorX,s.doorZ) end
 local pets=f:FindFirstChild("Neighbour"):GetChildren()[1].Size.X assert(pets>0.8,"сосед не выглянул")
 for q=1,150 do Door.update(1/15,car,false) end check() if i==1 then look("bored",s.doorX,s.doorZ) end
 Door.deliver(car) for q=1,22 do Door.update(1/15,car,true) end check() assert(flag.CFrame.Position.Y>low+0.2,"флажок не поднялся") if i==1 then look("joy",s.doorX,s.doorZ) end
 used[Porch.style(r.id)]=true
 Door.show(home,i) for q=1,2 do Door.update(1/15,car,false) end assert(flag.CFrame.Position.Y<low+0.1,"флажок не опустился")
end
local n=0 for _ in used do n+=1 end
Door.hide() assert(not home:FindFirstChild("Doorstep"))
print("DOOR DONE","дверей",#Level.routes,"деталей",most,"видов радости",n)
