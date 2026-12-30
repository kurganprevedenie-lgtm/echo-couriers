-- Комнаты сундуков: ожидание, выход питомца каждой редкости, закрытие. Запускает run.py chests.
local look=CHESTLOOK or function() end local Level=R.require(Shared.Level) local Pets=R.require(Shared.Pets) local Room=R.require(client.PetRoom) local Data=R.require(client.PetData)
local me=R.service("Players").LocalPlayer local cam=R.workspace.CurrentCamera
local step=function(n) for q=1,n do Room.update(1/30) boot_frame(1/30) end end
local function count() local n=0 for _,p in R.workspace:GetDescendants() do if p.CFrame and p.Size then n+=1 for _,v in p.CFrame.c do assert(v==v and math.abs(v)<1e5,"не число") end end end return n end
local wide,seen,first=cam.FieldOfView,0,nil
for n,chest in Pets.chests do if (n-1)%#Level.ids==table.find(Level.ids,Level.id)-1 or chest.id==Level.id then
 local have={} for i,id in chest.pets do if i%2==0 then have[id]=1 end end Data.view=Data.view or {} local was=Data.view.pets Data.view.pets=have
 Room.open() Room.chest(chest.id) step(1) local life=R.workspace:FindFirstChild("RoomLife") assert(life,"комната не ожила")
 step(75) step(40) look(chest.id.."_wait") count()
 local shelf=0 for _,m in life:GetChildren() do if m.ClassName=="Model" then shelf+=1 end end assert(shelf==math.min(#chest.pets,10),"полка пустая "..shelf)
 local done={} for _,id in chest.pets do local pet=Pets.byId[id] if not done[pet.rarity] then done[pet.rarity]=true seen+=1 Room.reveal(id) step(20) count() local t=0 while not Room.done do step(1) t+=1 assert(t<600,"питомец не вышел") end step(50) count() look(chest.id.."_"..pet.rarity) end end
 me:SetAttribute("Calm",true) Room.chest(chest.id) step(20) count() Room.close() step(2) me:SetAttribute("Calm",nil)
 assert(not R.workspace:FindFirstChild("RoomLife"),"комната не убралась") assert(cam.FieldOfView==wide or not wide,"камера осталась широкой")
 local parts=#life:GetChildren() assert(not first or parts==first,"детали копятся") first=first or parts Data.view.pets=was
end end
print("CHESTS DONE","питомцев",seen)
