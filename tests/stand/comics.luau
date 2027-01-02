-- Комиксы: слова ударов, взрыв, рывок, трюки подряд, спокойно ли без них. Запускает run.py comics.
local look=COMICLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local M=R.require(Shared.Comics) local Level=R.require(Shared.Level) local Config=R.require(Shared.Config) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Comics") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local home=me.CFrame local far=0 local most=0
local function count() local stars,things,lines,parts=0,0,0,0 for _,m in F:GetChildren() do if m.Name=="ComicWord" then stars+=1 parts+=1 elseif m.Name=="ComicLine" then lines+=1 parts+=1 elseif m.ClassName=="Model" then things+=1 for _,p in m:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end else parts+=1 assert(m.Anchored and not m.CanCollide and not m.CastShadow) end end most=math.max(most,parts) return stars,things,lines end
local function run(n,v) for q=1,n do far+=v or 0 me.CFrame=home*CF.new(0,0,-(far%20)) R.advance(1/30) RS.RenderStepped:Fire(1/30) count() end end
local function word() local best for _,m in F:GetChildren() do if m.Name=="ComicWord" then best=m end end return best and best:FindFirstChildWhichIsA("TextLabel",true).Text end
local function shot(name) for _,m in F:GetChildren() do if m.Name=="ComicWord" then local c=m.CFrame print("WORD",name,m:FindFirstChildWhichIsA("TextLabel",true).Text,c.X,c.Y,c.Z,m.Size.X) end end local p=me.CFrame.Position look(name,CF.lookAt(V.new(p.X,46,p.Z+28),V.new(p.X,0,p.Z)),p.X,p.Z) end
run(45) assert((count())==0,"ничего не случилось, а звезда есть")
for n=1,Config.MaxCrashes do me:SetAttribute("Crashes",n) run(9) local kind,w=M.hit(Level.id,n,Config.MaxCrashes) assert(word()==w,"слово "..tostring(word()).." вместо "..w) local s,t=count() assert(s==1 and t==(kind=="boom" and M.THINGS or M.THINGS/2),"звёзд "..s.." предметов "..t) if n==2 or kind=="boom" then shot(kind) end run(50) assert((count())==0,"звезда осталась") end
for n=1,3 do me:SetAttribute("Tricks",n) run(9) assert(word()==M.tricks[n],"трюк "..tostring(word())) if n==3 then shot("trick") end run(40) end
run(160) me:SetAttribute("Tricks",4) run(5) assert(word()==M.tricks[1],"серия не сбросилась") run(40)
run(12,1.6) local s,_,l=count() assert(s>=1 and l>3,"рывок: звёзд "..s.." полосок "..l) shot("dash") run(60) assert(#F:GetChildren()==0,"осталось "..#F:GetChildren())
me:SetAttribute("Crashes",9) run(3) W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Comics")) W:SetAttribute("Menu",nil) run(3) assert(#R.workspace.Comics:GetChildren()==0)
assert(most<=110,"деталей "..most) print("COMICS DONE","деталей",most)
