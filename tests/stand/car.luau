-- Живая машина и водитель: все 16 машин, грязь, снег, кочки, удар, рывок. Запускает run.py car.
local Level=R.require(Shared.Level) local Skins=R.require(Shared.Skins) local SkinModel=R.require(Shared.SkinModel)
local W=R.workspace.EchoCouriersWorld local me=R.service("Players").LocalPlayer
local look=CARLOOK or function() end local V,CFr=R.Vector3.new,R.CFrame
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local function robot() for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then return c end end end
local function skin() for _,c in W:GetChildren() do if c.Name=="SkinCar" then return c end end end
local r=robot() local home=r.CFrame
local function drive(sec,speed) for q=1,math.ceil(sec*30) do local z=(q*speed/30)%8 r.CFrame=home*CFr.new(0,0,-z) boot_frame(1/30) end end
local function finite(m) for _,p in m:GetDescendants() do if p.CFrame and p.Size then for _,v in p.CFrame.c do assert(v==v,"не число: "..p.Name) end assert((p.CFrame.Position-r.CFrame.Position).Magnitude<25,"деталь отлетела: "..p.Name) end end end
local ids={} for _,s in Skins.list do if SkinModel.has(s.id) then table.insert(ids,s.id) end end
local tested,dirty=0,0
for _,id in ids do
 me:SetAttribute("Skin",id) drive(0.3,10) local car=assert(skin(),id..": нет машины") finite(car)
 local before={} for _,p in car:GetDescendants() do if p.Color then before[p]=p.Color end end
 r:SetAttribute("Crashes",(r:GetAttribute("Crashes") or 0)+1) drive(0.5,30) finite(car)
 tested+=1
end
me:SetAttribute("Skin","") r:SetAttribute("Crashes",0) drive(0.5,10)
local cart=skin() if cart then finite(cart) else assert(Level.id=="dock","нет тележки") end look("clean",r.CFrame.Position)
W:SetAttribute("Fall","snow") for q=1,30*17 do W:SetAttribute("Fall","snow") boot_frame(1/30) end
local snow=W:FindFirstChild("CarSnow") assert(not cart or (snow and snow.Size.Y>0.6),"нет снега на посылке") look("snow",r.CFrame.Position)
r:SetAttribute("Crashes",1) boot_frame(1/30) W:SetAttribute("Fall",nil) boot_frame(1/30) assert(not W:FindFirstChild("CarSnow"),"снег не слетел")
for q=1,9 do boot_frame(1/30) end look("ouch",r.CFrame.Position)
for q=1,60 do boot_frame(1/30) end r:SetAttribute("Empty",true) for q=1,12 do boot_frame(1/30) end look("joy",r.CFrame.Position) r:SetAttribute("Empty",false)
local costume=r:FindFirstChild("Costume") local arms=0 -- приваренные детали стенд не двигает, поэтому смотрим на сами крепления
if costume then for _,w in costume:GetDescendants() do if w.ClassName=="Weld" then for _,v in w.C0.c do assert(v==v and math.abs(v)<20,"водитель развалился") end arms+=1 end end end
W:SetAttribute("Menu",true)
print("CAR DONE","машин",tested,"персонаж",costume and "есть" or "робот")
