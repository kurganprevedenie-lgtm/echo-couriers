-- Переезд с этой карты на следующую: ворота, кольцо, погода, титры, все пассажиры. Запускает run.py travel.
local Level=R.require(Shared.Level) local T=R.require(client.Travel) local Plan=R.require(Shared.TravelPlan) local look=TRAVELLOOK or function() end local beat=function(dt) R.advance(dt) R.service("RunService").Heartbeat:Fire(dt) end local W=R.workspace.EchoCouriersWorld
W:SetAttribute("Menu",true) local id,name=Level.next() local crew={} for _,r in Level.peopleOf(Level.id) do table.insert(crew,r.id) end
local function run(stop) T.show(Level.id,id,name,crew) local stage=assert(R.workspace:FindFirstChild("TravelStage")) local most,cars=0,0
 local shots={[2.6]=1500,[7.3]=2300,[7.9]=2300,[11]=3100}
 for q=0,math.floor(stop*20) do local t=q/20 T.update(t) beat(1/20)
  if q%8==0 then local n=0 for _,p in stage:GetDescendants() do if p.CFrame and p.Size then n+=1 for _,v in p.CFrame.c do assert(v==v,"не число "..p.Name) end end end most=math.max(most,n) end
  for at,z in shots do if math.abs(at-t)<0.001 then look(at,z) end end
  if t==7 then assert(stage:FindFirstChild("TravelRoad",true),"нет дороги") end
  if t==10 then local g=R.playerGui.TravelTitle assert(g.Enabled and g:FindFirstChildWhichIsA("Frame").Visible,"нет титров") end end
 T.hide() assert(R.playerGui.TravelVeil.Enabled,"нет плавного выхода") for q=1,30 do beat(1/20) end assert(not R.playerGui.TravelVeil.Enabled,"экран остался тёмным") assert(not R.playerGui.TravelTitle.Enabled) return most end
local most=run(Plan.FINISH) run(1.5) run(5)
print("TRAVEL DONE",Level.id,id,"пассажиров",#crew,"деталей",most)
