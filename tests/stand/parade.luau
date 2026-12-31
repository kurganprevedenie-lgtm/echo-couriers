-- Парад и фото на вид: открываем окна сами, эхо подставляем. Запускает run.py parade.
local look=PARADELOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Show=R.require(Shared.ParadeShow)
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local list={} for i=1,3 do local p=R.inst("Part") p.Name="Robot" p.Size=V.new(3,3,4) p.CFrame=CF.new(0,1.5,0) p:SetAttribute("Echo",true) p.Parent=W list[i]=p end
local Photo=R.require(Shared.Photo) assert(#Photo.poses==7 and #Photo.frames==7 and Photo.frames[7].side==0,"позы и рамки не добавились")
local gui=R.playerGui:FindFirstChild("ParadeUi") gui.Enabled=true
local function F() return R.workspace:FindFirstChild("ParadeLife") end
local function finite() local n=0 for _,p in F():GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end return n end
-- едем по пути последней поездки, эхо следом
local path={} for _,p in R.require(Shared.RaceShow).path(#Level.routes) do local l=path[#path] if not l or l[1]~=p[1] or l[2]~=p[2] then table.insert(path,p) end end local at=1 local real,eye=R.workspace.CurrentCamera,nil
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" and eye then return eye end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function ride(steps) for q=1,steps do at=math.min(at+0.45,#path) local function put(p,a) local i=math.clamp(math.floor(a),1,#path-1) local u,w=path[i],path[i+1] local k=math.clamp(a-i,0,1) local x,z=u[1]+(w[1]-u[1])*k,u[2]+(w[2]-u[2])*k p.CFrame=CF.lookAt(V.new(x,1.5,z),V.new(x+(w[1]-u[1]),1.5,z+(w[2]-u[2]))) end
 real.__x=1 for i,p in list do put(p,math.max(at-i*4,1)) end put(me,at) local c=me.CFrame.Position eye=CF.lookAt(V.new(c.X,40,c.Z+24),V.new(c.X,1,c.Z)) R.advance(1/30) R.service("RunService").RenderStepped:Fire(1/30) put(me,at) end end
ride(math.ceil(#path/0.45)-20) assert(F(),"парад не украшен") local full=finite()
local count={} for _,c in F():GetChildren() do count[c.Name]=(count[c.Name] or 0)+1 end assert((count.Balloon or 0)>=9,"шаров "..tostring(count.Balloon)) assert((count.Tool or 0)>=2,"оркестр "..tostring(count.Tool))
local tiles=0 for _,p in F():GetChildren() do if p.Size and p.Size.Y==0.1 and p.Size.X>4 then tiles+=1 end end assert(tiles>8,"дорожка "..tiles)
local c=me.CFrame.Position look("parade",eye,c.X,c.Z) ride(40)
local r=Level.routes[#Level.routes] eye=CF.lookAt(V.new(r.gx,30,r.gz+22),V.new(r.gx,1,r.gz-1)) look("band",eye,r.gx,r.gz)
-- фото
gui.Enabled=false local Ui=R.require(client.UiPhoto) Ui.open("Док 7",4,4,0) local v=Ui.view v.far=17
c=me.CFrame.Position local ex,ey,ez=Photo.eye(v) eye=CF.lookAt(V.new(c.X+ex,3+ey,c.Z+ez),V.new(c.X,3,c.Z)) for q=1,20 do R.advance(1/30) R.service("RunService").RenderStepped:Fire(1/30) end
local back=0 for _,p in F():GetChildren() do if p.Name=="Back" then back+=1 end end assert(back>=15,"задник "..back) finite() look("photo",eye,c.X,c.Z)
Ui.hide() for _,p in list do p:Destroy() end for q=1,30*8 do R.advance(1/30) R.service("RunService").RenderStepped:Fire(1/30) end assert(not F(),"не убрано")
print("PARADE DONE","деталей",full,"дорожка",tiles,"шаров",count.Balloon,"музыкантов",count.Tool,"задник",Show.back(Level.id))
