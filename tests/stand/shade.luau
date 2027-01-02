-- Тени с неба на вид. Запускает run.py shade.
local look=SHADELOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Sky=R.require(Shared.SkyShade) local Day=R.require(Shared.Daylight) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,200 do boot_frame(1/30) end
local dark=0 Day.dark=function() return dark end local shade=Sky.maps[Level.id]
local eye=CF.lookAt(V.new(0,60,36),V.new(0,0,0)) local function run(n,f) for q=1,n do R.advance(1/30) R.workspace.CurrentCamera.CFrame=eye RS.RenderStepped:Fire(1/30) if f and f(q) then return q end end end
local F=R.workspace:FindFirstChild("SkyShade") assert(F,"нет папки")
local most,seen,deep,parts=0,0,1,0 local shot,shot2
run(30*Sky.EVERY+40,function() local n,d=0,0 parts=0 for _,m in F:GetChildren() do if m.Name=="Flyer" then n+=1 else d+=1 end for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) deep=math.min(deep,p.Transparency) assert(p.CFrame.Y>0.3 and p.CFrame.Y<1.2,"высота "..p.CFrame.Y) for _,v in p.CFrame.c do assert(v==v) end end end
 most=math.max(most,d) seen+=n
 if n>0 and not shot then local x,z,c=0,0,0 for _,p in F.Flyer:GetChildren() do x+=p.CFrame.X z+=p.CFrame.Z c+=1 end x/=c z/=c
 if math.abs(x)<45 and math.abs(z)<45 and not Level.blocked(x,z,7) then shot=true look("guest",CF.lookAt(V.new(x,34,z+20),V.new(x,0,z)),x,z) end end end)
assert(seen>60,"гостя не видно "..seen) assert(most>=1,"ничего не плывёт") assert(deep>=0.54,"слишком темно "..deep) assert(shot,"гость мимо")
-- фонарики под тенью: список заполнен тогда, когда тень есть
local shady=0 run(400,function() if #Sky.now>0 then shady+=1 end end) assert(shady>0 or Level.id=="village","тени не знают о фонариках")
-- вечером дневные тени тают
dark=1 run(40) local left=#F:GetChildren() assert(shade.day and left==0 or not shade.day and left>0,"вечером осталось "..left)
W:SetAttribute("Menu",true) run(2) assert(not R.workspace:FindFirstChild("SkyShade") and #Sky.now==0) W:SetAttribute("Menu",nil) run(2)
print("SHADE DONE","плывёт",most,"деталей",parts,"гость кадров",seen)
