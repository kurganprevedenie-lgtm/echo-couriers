-- Непогода и вечер вокруг машины: лужи, брызги, колея, сугробы на жителях, мотыльки, фары у эхо. Запускает run.py wet.
local Level=R.require(Shared.Level) local MapSky=R.require(Shared.MapSky)
local W=R.workspace.EchoCouriersWorld local cam=R.workspace.CurrentCamera
local look=WETLOOK or function() end
local function robot() for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then return c end end end
local function wait(s) for q=1,math.ceil(s*30) do boot_frame(1/30) end end
local function finite(f) for _,p in f:GetDescendants() do if p.CFrame then for _,v in p.CFrame.c do assert(v==v,"не число") end assert(not p.CanCollide and p.Anchored,"твёрдая деталь") end end end
W:SetAttribute("Menu",nil) wait(3)
local trips=#Level.routes local got={pools=0,splash=0,tracks=0,caps=0,moths=0,beams=0}
local function tracks(r) local n=0 for _,t in r:GetChildren() do if t.ClassName=="Trail" and t.Enabled and t.Lifetime==2.6 then n+=1 end end return n end
for done=0,trips-1 do
 if done>0 then local p=R.inst("Part") p.Name="Robot" p.Size=R.Vector3.new(3,3,4) p.CFrame=R.CFrame.new(0,-50,0) p:SetAttribute("Echo",true) p.Parent=W end
 wait(4.2)
 local sky=MapSky.at(Level.id,done/(trips-1)) local f=assert(R.workspace:FindFirstChild("MapWet"),"нет папки")
 if W:GetAttribute("Rain") then
  wait(7)
  local wide,at=0,nil for _,p in f:GetChildren() do if p.Size.X>3 and p.Size.Y<0.1 then wide+=1 at=at or p end end
  got.pools=math.max(got.pools,wide)
  if at and got.splash==0 then
   local c=at.CFrame.Position for q=-12,12 do robot().CFrame=R.CFrame.new(c.X+q*0.8,1.5,c.Z)*R.CFrame.Angles(0,-math.pi/2,0) boot_frame(1/30)
    local n=0 for _,p in f:GetChildren() do if p.Size.Y>0.3 then n+=1 end end got.splash=math.max(got.splash,n) got.tracks=math.max(got.tracks,tracks(robot())) if q==5 then look("splash",c) end end
  end
 end
 if W:GetAttribute("Fall")=="snow" and got.caps<2 then
  wait(9) local at for _,p in R.workspace.Strollers:GetChildren() do if p.Name=="Snowcap" and p.Transparency==0 and p.Size.Y>0.3 then got.caps+=1 at=p
   -- Сугроб сидит на макушке своего жителя, а не висит рядом.
   local best=1e9 for _,m in R.workspace.Strollers:GetChildren() do if m.ClassName=="Model" then local c,z=m:GetBoundingBox() local d=p.Position-c.Position best=math.min(best,math.abs(d.X)+math.abs(d.Z)+math.abs(d.Y-z.Y/2)) end end
   print("CAP",math.floor(best*100)/100) assert(best<2.2,"сугроб не на голове: "..best) end end if at then look("cap",at.Position) end
  local c=robot().CFrame for q=1,20 do robot().CFrame=c*R.CFrame.new(0,0,-q*0.8) boot_frame(1/30) got.tracks=math.max(got.tracks,tracks(robot())) end
 end
 local moth=0 for _,p in f:GetChildren() do if p.Size.X==0.5 and p.Size.Z==0.34 then moth+=1 end end
 if moth>0 and got.moths==0 then wait(1) look("moth",robot().Position) end got.moths=math.max(got.moths,moth)
 finite(f) finite(R.workspace.Strollers)
end
for _,c in W:GetChildren() do if c:GetAttribute("Echo") then for _,b in c:GetChildren() do if b.ClassName=="Beam" and b.Enabled then got.beams+=1 end end end end
local rain,snow for _,s in MapSky.maps[Level.id] do rain=rain or s.fall=="rain" snow=snow or s.fall=="snow" end
if rain then assert(got.pools>=8 and got.splash>=5,`луж {got.pools}, брызг {got.splash}`) end
if snow then assert(got.caps>=1,"нет сугробов") end
if rain or snow then assert(got.tracks==2,"нет колеи") end
if ({garden=1,village=1,aul=1})[Level.id] then assert(got.moths==5,"нет мотыльков") end
local late=R.require(Shared.Daylight).dark(Level.id,1) assert((got.beams>0)==(late>=0.3),`фары у эхо {got.beams}, темнота {late}`)
W:SetAttribute("Menu",true) wait(1) assert(not R.workspace:FindFirstChild("MapWet"),"осталось в меню")
print("WET DONE","луж",got.pools,"брызг",got.splash,"сугробов",got.caps,"мотыльков",got.moths,"фар",got.beams)
