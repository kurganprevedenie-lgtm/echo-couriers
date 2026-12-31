-- Осмотр карты: висящие и утонувшие предметы, мигающие плоскости, видно ли эхо на дороге. Запускает run.py inspect.
local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) W:SetAttribute("Menu",nil) for q=1,170 do boot_frame(1/30) end
local function lowhigh(p) local c,s=p.CFrame.c,p.Size local h=(math.abs(c[7])*s.X+math.abs(c[8])*s.Y+math.abs(c[9])*s.Z)/2 return c[2]-h,c[2]+h end
local function parts(m) local t={} for _,o in m:GetDescendants() do if o.Size and o.CFrame and (o.Transparency or 0)<1 then table.insert(t,o) end end return t end
-- 1. Предметы украшений: низ у земли, верх над землёй.
local MINE={Decor=1,Holiday=1,Nook=1,Porch=1} local hang,sunk,looked={},{},0
local ground=0 for _,m in R.workspace:GetDescendants() do if m.ClassName=="Model" and MINE[m.Name] and m.Parent.Name~="Nook" and m.Parent.Name~="Strollers" and not (m.Name=="Holiday" and m:IsDescendantOf(W)) then local lo,hi=1e9,-1e9 for _,p in parts(m) do local a,b=lowhigh(p) lo,hi=math.min(lo,a),math.max(hi,b) end if hi>-1e9 then looked+=1 local at=parts(m)[1].CFrame.Position local tag=string.format("%s(%d,%d) %.2f..%.2f",m.Name,at.X,at.Z,lo,hi) if lo>0.9 then table.insert(hang,tag) elseif hi<0.02 then table.insert(sunk,tag) end end end end
-- проверяем саму проверку: пара плоскостей далеко за картой обязана найтись
for i=1,2 do local p=R.inst("Part") p.Name="Control" p.Size=R.Vector3.new(4,1,4) p.Color=R.Color3.fromRGB(i*90,20,20) p.CFrame=R.CFrame.new(900+i,2,900) p.Parent=R.workspace end
-- 2. Две лежащие плоскости на одной высоте с разным цветом: в игре такие мигают.
local flat={} local CELL=24 local function top(o) local f=o while f.Parent and f.Parent~=R.workspace and f.Parent~=W do f=f.Parent end return f.Name end
for _,p in R.workspace:GetDescendants() do if p.Size and p.CFrame and (p.Transparency or 0)<0.9 and p.ClassName=="Part" and not p:FindFirstChildWhichIsA("SpecialMesh") then local c=p.CFrame.c local s=p.Size local w,d,h if math.abs(c[8])>0.999 and p.Shape~=R.Enum.PartType.Ball and p.Shape~=R.Enum.PartType.Cylinder then w,d,h=s.X,s.Z,s.Y elseif math.abs(c[7])>0.999 and p.Shape==R.Enum.PartType.Cylinder then w,d,h=s.Y,s.Z,s.X end if w and w>1.2 and d>1.2 then local r=math.min(w,d)/2 table.insert(flat,{p=p,x=c[1],z=c[3],y=c[2]+h/2,ax=(math.abs(c[4])*w+math.abs(c[6])*d)/2,az=(math.abs(c[10])*w+math.abs(c[12])*d)/2,r=r,a=w*d}) end end end
table.sort(flat,function(a,b) return a.y<b.y end) local flick,by=0,{} local ex={}
for i,a in flat do for j=i+1,#flat do local b=flat[j] if b.y-a.y>0.004 then break end if a.p.Color~=b.p.Color then local ox=math.min(a.x+a.ax,b.x+b.ax)-math.max(a.x-a.ax,b.x-b.ax) local oz=math.min(a.z+a.az,b.z+b.az)-math.max(a.z-a.az,b.z-b.az)
 if ox>0.6 and oz>0.6 and a.y>-1 and a.y<12 then
  -- сверху закрыто третьей деталью? тогда не видно
  local mx,mz=(math.min(a.x+a.ax,b.x+b.ax)+math.max(a.x-a.ax,b.x-b.ax))/2,(math.min(a.z+a.az,b.z+b.az)+math.max(a.z-a.az,b.z-b.az))/2
  local function has(f,x,z) local q=f.p.CFrame:PointToObjectSpace(R.Vector3.new(x,f.p.CFrame.Y,z)) local s=f.p.Size if f.p.Shape==R.Enum.PartType.Cylinder then return q.Y*q.Y+q.Z*q.Z<(s.Y/2)^2 end return math.abs(q.X)<s.X/2 and math.abs(q.Z)<s.Z/2 end
  if has(a,mx,mz) and has(b,mx,mz) then local cover=false for k=j+1,#flat do local c=flat[k] if c.y>a.y+0.004 and c.y-c.p.Size.Y<a.y+0.5 and has(c,mx,mz) then cover=true break end end
   if not cover then flick+=1 local n={top(a.p),top(b.p)} table.sort(n) local key=n[1].."+"..n[2] by[key]=(by[key] or 0)+1 ex[key]=string.format("(%.0f,%.2f,%.0f)",mx,a.y,mz) end end end end end end
assert(by["Control+Control"]==1,"проверка плоскостей сломана") by["Control+Control"]=nil flick-=1
local t={} for k,v in by do table.insert(t,k.."="..v..ex[k]) end table.sort(t)
-- 3. Эхо на дороге: цвет дороги под маршрутом против цвета шлейфа и флажка.
local Show=R.require(Shared.EchoShow) local function lum(c) local function g(v) return v<=0.04 and v/12.92 or ((v+0.055)/1.055)^2.4 end return 0.2126*g(c[1])+0.7152*g(c[2])+0.0722*g(c[3]) end
local worst,poor=99,0 local tested=0 for _,r in Level.routes do for k=0,1 do local x,z=k==0 and r.sx or r.gx,k==0 and r.sz or r.gz local bestY,col=-9,nil for _,f in flat do if f.y<1.2 and f.y>bestY and math.abs(f.x-x)<f.ax and math.abs(f.z-z)<f.az and f.a>40 then bestY,col=f.y,f.p.Color end end if col then for e=1,6 do local c=Show.color(e) local near=math.sqrt((c[1]/255-col.R)^2+(c[2]/255-col.G)^2+(c[3]/255-col.B)^2) tested+=1 worst=math.min(worst,near) if near<0.22 then poor+=1 end end end end end
assert(#hang==0 and #sunk==0 and flick==0 and poor==0,Level.id..": висят "..table.concat(hang," ").." утонули "..table.concat(sunk," ").." мигают "..table.concat(t," ").." эхо не видно "..poor)
print("INSPECT DONE",Level.id,"предметов",looked,"висят",#hang,table.concat(hang," ",1,math.min(#hang,6)),"утонули",#sunk,table.concat(sunk," ",1,math.min(#sunk,6)),"мигают",flick,table.concat(t," ",1,math.min(#t,9)),"цвет эхо от дороги",string.format("%.2f",worst),"близких",poor,"из",tested)
