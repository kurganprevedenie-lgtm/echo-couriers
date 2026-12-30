-- Меню: новичок со звёздами, полная коллекция, телефон, уровни, старт. Запускает run.py menu.
local look=MENULOOK or function() end local Level=R.require(Shared.Level) local Pets=R.require(Shared.Pets) local Data=R.require(client.PetData) local Rules=R.require(Shared.PetRules)
local gui=R.service("Players").LocalPlayer.PlayerGui for q=1,60 do boot_frame(1/30) end
local menu=gui:FindFirstChild("CourierMenu") assert(menu,"меню не открылось") local space=menu.Space
local function finite() for _,d in menu:GetDescendants() do if d.CFrame and d.Size then for _,v in d.CFrame.c do assert(v==v and math.abs(v)<1e4,"не число") end end end end
local function hold(n) for q=1,n do boot_frame(1/30) end finite() end
local function view(maps,pets) local p=Rules.new() for i=1,maps do p.maps[Level.ids[i]]={stars=3,time=50} end for i=1,pets do p.pets[Pets.list[i].id]=1 end Data.view=p end
local my=table.find(Level.ids,Level.id==nil and "dock" or R.pick) or 1
view(my,my*3) hold(90) assert(space:FindFirstChild("Constellation") and space:FindFirstChild("Showcase") and space:FindFirstChild("Sidewalk"),"меню пустое") hold(150) look("some",menu)
local people=0 for q=1,20 do hold(60) local m=space.Sidewalk:FindFirstChildWhichIsA("Model") if m then people+=1 end end assert(people>5,"никто не гуляет")
view(#Level.ids,#Pets.list) hold(260) look("full",menu)
menu.AbsoluteSize=R.Vector2.new(390,844) hold(30) assert(space:FindFirstChild("Constellation") and not space:FindFirstChild("Showcase"),"телефон") menu.AbsoluteSize=R.Vector2.new(1280,720) hold(10)
local n0=#space:GetChildren() for q=1,5 do view(q,3) hold(3) end view(#Level.ids,3) hold(5) assert(#space:GetChildren()<=n0+1,"детали копятся")
local function click(name) for _,b in menu:GetDescendants() do if b.Name==name then for _,t in b:GetDescendants() do if t.ClassName=="TextButton" then t.Activated:Fire() return end end end end error("нет кнопки "..name) end
click("Levels") hold(60) local cards=0 for _,c in menu.LevelPage:GetChildren() do local v=c:FindFirstChildWhichIsA("ViewportFrame") if v then local parts=0 for _,p in v:GetChildren() do if p.ClassName=="Part" then parts+=1 end end assert(parts>=12,"карточка не живая") cards+=1 end end assert(cards>=#Level.ids,"карточек "..cards) look("cards",menu)
menu.LevelPage.Back.Activated:Fire() hold(5) click("Start") boot_frame(1/30) assert(not gui:FindFirstChild("CourierMenu"),"меню не закрылось") boot_frame(1/30) assert(gui:FindFirstChild("MenuClouds"),"нет облаков") for q=1,60 do boot_frame(1/30) end assert(not gui:FindFirstChild("MenuClouds"),"облака остались")
print("MENU DONE","карточек",cards,"прохожих",people)
