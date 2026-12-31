-- Сцена после доставки со всеми персонажами карты: камера, соседи, коробка, конфетти, фото. Запускает run.py scene.
local Level=R.require(Shared.Level) local Cut=R.require(client.Cutscene) local Show=R.require(Shared.SceneShow) local W=R.workspace.EchoCouriersWorld local look=SCENELOOK or function() end
local gui=R.playerGui.ScenePhoto local most,guests=0,99
local seen={}
for i,r in Level.routes do if not seen[r.id] then seen[r.id]=true
 W:SetAttribute("Fall",({"snow","rain"})[i%3]) Cut.show(i,"Быстро приехал!") local stage=assert(R.workspace:FindFirstChild("CutsceneStage")) local ex=assert(stage:FindFirstChild("SceneExtras"),"нет соседей")
 for t=0,6,0.1 do Cut.update(t) local cam=R.workspace.CurrentCamera.CFrame for _,v in cam.c do assert(v==v,"камера") end
  if t%0.5<0.05 or t>5.9 then for _,p in stage:GetDescendants() do if p.CFrame and p.Size then for _,v in p.CFrame.c do assert(v==v,r.id..": не число "..p.Name) end end end end
  if i==1 or i==2 or i==3 then local n=math.floor(t*10+0.5) if n==(({18,29,58})[i]) then look(i) end end end
 local n=0 for _,m in ex:GetChildren() do if m.ClassName=="Model" then n+=1 local at=m:FindFirstChildWhichIsA("BasePart",true).Position assert((at-R.Vector3.new(0,0,600)).Magnitude<16,"сосед ушёл") end end guests=math.min(guests,n)
 local parts=0 for _,p in stage:GetDescendants() do if p.Size and p.CFrame then parts+=1 end end most=math.max(most,parts)
 assert(gui.Enabled) Cut.hide() assert(not gui.Enabled and not stage:FindFirstChild("SceneExtras"),"сцена не убралась") end end
local who=0 for _ in seen do who+=1 end assert(guests>=math.min(who-1,Show.GUESTS),"соседей "..guests)
print("SCENE DONE","персонажей",who,"соседей",guests,"деталей",most)
