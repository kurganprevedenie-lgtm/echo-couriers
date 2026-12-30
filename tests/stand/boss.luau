-- Битва с боссом карты без поездок. Запускает run.py boss.
local Mode=R.require(client.BossMode)
local Level=R.require(Shared.Level)
local W=R.workspace.EchoCouriersWorld
local function robot() local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.Parent=W return p end
local robots={} for i=1,#Level.routes-1 do robots[i]=robot() end
local over=false
Mode.start({world=W,player=robot(),robots=robots,x=0,z=0,done=function() over=true end,
	place=function(p,x,z,yaw,hop) assert(x==x and z==z) p.CFrame=R.CFrame.new(x,1.5+(hop or 0),z)*R.CFrame.Angles(0,yaw,0) end})
R.service("RunService").RenderStepped:Connect(function(dt) Mode.update(dt) end)
local lost=BOSSBOT(Mode,BOSSLOOK)
assert(over and lost==1,"битва не дошла до конца")
assert(not W:FindFirstChild("BossArena") and not R.playerGui:FindFirstChild("BossUi"),"битва не убрала за собой")
