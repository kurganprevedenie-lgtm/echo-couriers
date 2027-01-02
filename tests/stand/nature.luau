-- Деревья, трава и звери из сеток. Запускает run.py nature.
local Level=R.require(Shared.Level) local W=R.workspace.EchoCouriersWorld
local WILD={garden=true,aul=true,iceport=true,volcano=true,airport=true,village=true}
W:SetAttribute("Menu",nil)
local function run(n) for q=1,n do boot_frame(1/30) end end
run(1500)
local function look() local n,parts,solid=R.workspace:FindFirstChild("NatureView"),0,0 if n then for _,p in n:GetDescendants() do if p:IsA("BasePart") then parts+=1 if p.CanCollide or p.CanQuery or p.CanTouch then solid+=1 end end end end return parts,solid end
local was=Level.id local parts,solid=look() assert(solid==0,"твёрдая природа "..solid)
if WILD[was] then assert(parts>10,"природы нет "..parts) else assert(parts==0,"природа на чужой карте "..parts) end
assert(parts<1900,"деталей природы "..parts)
-- Настоящие звери: прежние фигурки ушли, частей немного.
local real=0 for _,name in {"WildView","WaterView","CloakView"} do local f=R.workspace:FindFirstChild(name) if f then for _,p in f:GetDescendants() do if p:IsA("MeshPart") then real+=1 end end end end
-- Туда и обратно: ничего не удвоилось, сеток не прибавилось.
local function world() local c=0 for _,d in W:GetDescendants() do if d:IsA("BasePart") then c+=1 end end return c end
local meshes,before=R.meshes,world()
for turn=1,2 do Level.select(was=="dock" and "attic" or "dock") run(200) assert(look()==0 or WILD[Level.id],"природа осталась") Level.select(was) run(1300) if turn==1 then meshes=R.meshes end end -- первый возврат ещё держит формы соседней карты, дальше расти нечему
local again=look() assert(math.abs(again-parts)<=parts*0.25+5,"природа копится "..parts.." "..again) assert(R.meshes<=meshes*1.25+6,"сетки копятся "..meshes.." "..R.meshes)
W:SetAttribute("Menu",true) run(20) for _,name in {"NatureView","CloakView"} do assert(not R.workspace:FindFirstChild(name),name.." осталось в меню") end
print("NATURE DONE",was,"деталей",parts,"после возврата",again,"сеток",meshes,R.meshes,"частей зверей",real,"мир",before,world())
