-- Гараж курьера: новичок и полная коллекция. Запускает run.py garage.
local look=GARAGELOOK or function() end local Level=R.require(Shared.Level) local Pets=R.require(Shared.Pets) local Skins=R.require(Shared.Skins)
local Ui=R.require(client.UiGarage) local Data=R.require(client.PetData) local Rules=R.require(Shared.PetRules)
for q=1,60 do boot_frame(1/30) end
local my=table.find(Level.ids,Level.id)
local function visit(name,maps,cars,pets)
 local p=Rules.new() for i=1,maps do p.maps[Level.ids[i]]={stars=1+i%3,time=50} end for i=1,cars do p.skins[Skins.list[i].id]=true end for i=1,pets do p.pets[Pets.list[i].id]=1 end
 Data.view=p Ui.show() for q=1,150 do Ui.update(q/30) boot_frame(1/30) end
 local gui=R.service("Players").LocalPlayer.PlayerGui local panel=gui:FindFirstChild("Garage",true) assert(panel and panel.Visible,"гараж не открылся")
 local view=panel:FindFirstChildWhichIsA("ViewportFrame",true) local n,flags=0,0 for _,d in view:GetDescendants() do if d.CFrame and d.Size then n+=1 for _,v in d.CFrame.c do assert(v==v and math.abs(v)<500,"не число") end end end
 look(name,view) assert(n>150,"гараж пустой "..n) for q=1,60 do boot_frame(1/30) end Ui.hide() boot_frame(1/30) return n
end
local a=visit("new",my,0,0) local b=visit("some",my,3,14) local c=visit("full",#Level.ids,#Skins.list,#Pets.list)
print("GARAGE DONE","деталей",a,b,c)
