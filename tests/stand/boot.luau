-- Запускает все клиентские скрипты игры сразу, как Roblox. HANG: скрипт ждёт то, чего нет.
R.pick=PICK or "mine" local Shared=R.service("ReplicatedStorage").Shared local RS=R.service("ReplicatedStorage") local client=R.service("Players").LocalPlayer.PlayerScripts.Client
R.waiting={} 
do local M_=R.methods local old=M_.FindFirstChild M_.WaitForChild=function(s,n,t) local c=old(s,n) local co=coroutine.running() local spent=0 while not c do R.waiting[co]=tostring(s.__p.Name).."."..n coroutine.yield(0.05) spent+=0.05 c=old(s,n) if t and spent>t then break end end R.waiting[co]=nil return c end end
local function mk(c,n,p) local o=R.inst(c) o.Name=n o.Parent=p return o end
R.service("StarterGui").__svc={GetCoreGuiEnabled=function() return true end,SetCoreGuiEnabled=function() end,SetCore=function() end,GetCore=function() return nil end}
R.service("MarketplaceService").__svc={GetProductInfo=function() return {Name="x",PriceInRobux=1} end,PromptProductPurchase=function() end,PromptGamePassPurchase=function() end,UserOwnsGamePassAsync=function() return false end}
R.service("HapticService").__svc={SetMotor=function() end,IsVibrationSupported=function() return false end,IsMotorSupported=function() return false end}
R.service("SocialService").__svc={CanSendGameInviteAsync=function() return false end,PromptGameInvite=function() end}
R.service("TextService").__svc={GetTextSize=function(_,t,z) return R.Vector2.new(#t*z*.5,z) end}
R.service("CollectionService").__svc={GetTagged=function() return {} end,HasTag=function() return false end,AddTag=function() end}
R.service("Players").__svc={GetPlayers=function() return {R.service("Players").LocalPlayer} end,GetUserThumbnailAsync=function() return "",true end,GetFriendsAsync=function() error("no") end,GetPlayerByUserId=function() return nil end}
local pn=mk("Folder","PetsNet",RS) mk("RemoteEvent","Push",pn) mk("RemoteFunction","Ask",pn)
mk("RemoteEvent","ContinueNet",RS)
local rn=mk("Folder","RaceNet",RS) mk("RemoteEvent","Event",rn) mk("UnreliableRemoteEvent","Motion",rn)
local threads={} local list={} for _,m in client:GetChildren() do if m.Name:find("%.client$") then table.insert(list,m.Name) end end table.sort(list)
for _,n in list do local co=coroutine.create(function() local ok,e=xpcall(function() R.require(client[n]) end,function(e) return tostring(e).."\n"..debug.traceback() end) threads[n]=ok and "ok" or "ERR "..e:sub(1,1600) end) R.task.spawn(co) threads[n]=threads[n] or co end
local rs=R.service("RunService") function boot_frame(dt) R.advance(dt) rs.RenderStepped:Fire(dt) rs.Heartbeat:Fire(dt) end
for f=1,120 do boot_frame(1/30) end
for _,n in list do local s=threads[n] if type(s)=="thread" then print("HANG",n,R.waiting[s] or coroutine.status(s)) else print("BOOT",n,s) end end
