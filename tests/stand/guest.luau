-- Предвестники босса и босс-друг на карте. Запускает run.py guest.
local Level=R.require(Shared.Level) local Place=R.require(Shared.BossPlace) local Rules=R.require(Shared.BossRules)
local W=R.workspace.EchoCouriersWorld local me=R.service("Players").LocalPlayer local cam=R.workspace.CurrentCamera
local look=GUESTLOOK or function() end
local function find(name) return R.workspace:FindFirstChild(name) end
local function wait(s,x,z,far) for q=1,math.ceil(s*30) do cam.CFrame=R.CFrame.lookAt(R.Vector3.new(x,far or 24,z+(far or 24)*.9),R.Vector3.new(x,2,z)) boot_frame(1/30) end end
local function finite(f) for _,p in f:GetDescendants() do if p.CFrame then for _,v in p.CFrame.c do assert(v==v,"не число") end assert(not p.CanCollide and p.Anchored) end end end
W:SetAttribute("Menu",nil) me:SetAttribute("Bosses",true)
local car for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then car=c end end
local base=0 for _,c in W:GetChildren() do if c.Name=="Robot" and c:GetAttribute("Echo") then base+=1 end end
local echoes={} local function echo() local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W table.insert(echoes,p) end
local sign,n=Place.sign(Rules.arena()),#Level.routes
wait(1,sign.x,sign.z) assert(not find("BossSign"),"трещина слишком рано")
for i=1,n-3 do echo() end
for stage=1,3 do wait(4,sign.x,sign.z) assert(find("BossSign"),"нет трещины") finite(find("BossSign")) look("s"..stage,sign.x,sign.z) echo() end
for _,p in echoes do p:Destroy() end table.clear(echoes)
wait(1,sign.x,sign.z) assert(not find("BossSign"),"трещина осталась в новой смене")
me:SetAttribute("BossFriend_"..Level.id,true)
local s=assert(Place.friend()) local count=0
wait(2,s.x,s.z,20) assert(find("BossFriend"),"друга нет") finite(find("BossFriend")) look("idle",s.x,s.z)
for _,p in find("BossFriend"):GetDescendants() do if p.CFrame then count+=1 end end
echo() wait(1.4,s.x,s.z,20) finite(find("BossFriend")) look("joy",s.x,s.z)
wait(26,s.x,s.z,20) finite(find("BossFriend")) look("nap",s.x,s.z)
for i=1,n do echo() end wait(1,s.x,s.z) assert(not find("BossSign"),"у друга трещин нет")
local arena=R.inst("Folder") arena.Name="BossArena" arena.Parent=W wait(1,s.x,s.z) assert(not find("BossFriend"),"друг остался в битве") arena:Destroy()
W:SetAttribute("Menu",true) wait(1,s.x,s.z) assert(not find("BossFriend"),"друг остался в меню")
print("GUEST DONE","деталей",count)
