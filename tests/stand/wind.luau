-- Ветер на вид: вертушки, порывы, ветерок от машины. Запускает run.py wind.
local look=WINDLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Wind=R.require(Shared.Wind) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,260 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Wind") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local spots=Wind.spots(R.require(Shared.Decor).known[Level.id]) local s=spots[math.floor(#spots/2)+1]
local eye=CF.lookAt(V.new(s.x,46,s.z+28),V.new(s.x,0,s.z)) local still=0 local real=Wind.at
local function run(n,f) for q=1,n do if f then f(q) end R.advance(1/30) R.workspace.CurrentCamera.CFrame=eye RS.RenderStepped:Fire(1/30) end end
local function toy() local best for _,m in F:GetChildren() do if m.Name=="WindToy" then local p=m:GetChildren()[1].CFrame if math.abs(p.X-s.x)<3 and math.abs(p.Z-s.z)<3 then best=m end end end return best end
local function check() local parts,toys,gust=0,0,0 for _,o in F:GetChildren() do if o.Name=="Gust" then gust+=1 parts+=1 for _,v in o.CFrame.c do assert(v==v and math.abs(v)<3000) end else toys+=1 for _,p in o:GetChildren() do parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end end return parts,toys,gust end
local far=math.abs(s.x)<Level.size/2-20 and 14 or -14 me.CFrame=CF.new(s.x+far,1.5,s.z+14)
-- тихо, потом сильный ветер: в ветер предмет двигается заметно больше
local function travel(n) local m=assert(toy(),"рядом нет вертушки") local was,sum={},0 for _,p in m:GetChildren() do was[p]=p.CFrame.Position end run(n,function() for p,w in was do local now=p.CFrame.Position sum+=(now-w).Magnitude was[p]=now end end) return sum end
Wind.at=function() return 0 end run(240) local quiet=travel(60) look("quiet",CF.lookAt(V.new(s.x+2,7,s.z+11),V.new(s.x,2.6,s.z)),s.x,s.z)
-- машина проехала рядом: ветерок
local d={} local z0=s.z run(1) me.CFrame=CF.new(s.x+4,1.5,z0-12) run(3) local wake=0 do local m=toy() local was={} for _,p in m:GetChildren() do was[p]=p.CFrame.Position end run(24,function(q) me.CFrame=CF.new(s.x+4,1.5,z0-12+q) for p,w in was do local now=p.CFrame.Position wake+=(now-w).Magnitude was[p]=now end end) end me.CFrame=CF.new(s.x+far,1.5,s.z+14)
assert(wake/24>quiet/60*1.15,"машина не подняла ветер "..quiet/60 .." "..wake/24)
Wind.at=function() return 1 end run(60) local loud=travel(60) assert(loud>quiet*1.3,"ветер не чувствуется "..quiet.." "..loud) look("windy",CF.lookAt(V.new(s.x+2,7,s.z+11),V.new(s.x,2.6,s.z)),s.x,s.z)
Wind.at=real
-- порыв пролетает и убирает за собой
local most,none=0,true run(330,function(q) local _,_,g=check() most=math.max(most,g) if g==0 then none=false end if g>0 and not d.shot then d.t=(d.t or 0)+1 if d.t==34 then d.shot=true look("gust",eye,s.x,s.z) end end end) assert(most==Wind.STREAKS*Wind.BITS and not none,"порыв "..most)
local parts,toys=check() assert(parts<=270,"деталей "..parts)
W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Wind")) W:SetAttribute("Menu",nil) run(3) assert(R.workspace:FindFirstChild("Wind"))
print("WIND DONE","рядом",toys,"деталей",parts,string.format("тихо %.2f, машина %.2f, ветер %.2f",quiet/60,wake/24,loud/60))
