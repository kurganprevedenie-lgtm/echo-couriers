-- Бот проезжает все поездки карты и жмёт «Следующий уровень». Запускает run.py.
local LASTME TR=nil
local PAUSE=R.require(Shared.Config).TripPause -- в старых версиях поля нет: тогда между поездками сцены
local function uitext() local t={} for _,g in R.playerGui:GetDescendants() do if (g.ClassName=="TextLabel" or g.ClassName=="TextButton") and g.Text~="" then local v=true local p=g while p and p.ClassName~="PlayerGui" do if p.Visible==false or p.Enabled==false then v=false break end p=p.Parent end if v then table.insert(t,g.Text) end end end return table.concat(t," | "):sub(1,600) end
R.require(Shared.Config).Battery=900 local uis=R.service("UserInputService") local Level=R.require(Shared.Level) local W=R.workspace:FindFirstChild("EchoCouriersWorld")
if W then
print("WORLD",Level.id,#Level.routes)
local Cam=R.workspace.CurrentCamera
local function key(n) uis.InputBegan:Fire({KeyCode=R.Enum.KeyCode[n],UserInputType=R.Enum.UserInputType.Keyboard},false) uis.InputEnded:Fire({KeyCode=R.Enum.KeyCode[n],UserInputType=R.Enum.UserInputType.Keyboard},false) end
-- Доехавшие эхо стоят у своих дверей, их надо объезжать.
local LAST={} local parked={} local function byEcho(x,z) for _,p in parked do if (p[1]-x)^2+(p[2]-z)^2<30 then return true end end return false end
local C=3 local function free(i,j) return not Level.blocked(i*C,j*C,3.1) and not byEcho(i*C,j*C) end
local function field(gx,gz) local f,q={},{} local a,b=math.floor(gx/C+.5),math.floor(gz/C+.5) for di=-1,1 do for dj=-1,1 do f[(a+di)*1000+b+dj]=0 table.insert(q,{a+di,b+dj}) end end local h=1 while h<=#q do local c=q[h] h+=1 for _,d in {{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}} do local i,j=c[1]+d[1],c[2]+d[2] local k=i*1000+j if not f[k] and math.abs(i)*C<Level.size and math.abs(j)*C<Level.size and free(i,j) then f[k]=f[c[1]*1000+c[2]]+1 table.insert(q,{i,j}) end end end return f end
local function sees(x,z,a,b) for k=1,6 do if Level.blocked(x+(a-x)*k/6,z+(b-z)*k/6,2.7) or k>1 and byEcho(x+(a-x)*k/6,z+(b-z)*k/6) then return false end end return true end
local function own() for _,c in W:GetChildren() do if c.Name=="Robot" and c.Transparency==0 or c.Name=="Robot" and c==R.lastRobot then return c end end for _,c in W:GetChildren() do if c.Name=="Robot" then return c end end end
local done,frames,stuck=0,0,0 local idx=1 local cs=0 local seenScene=0
local function near(p,a,b) return (p.X-a)^2+(p.Z-b)^2<9*9 end
for leg=1,#Level.routes do local r=Level.routes[leg] local f=field(r.gx,r.gz) local t0=0 local ok=false R.keys.W=true key("W")
 LB=0 local px,pz,still,back=0,0,0,0 for n=1,60*75 do frames+=1 t0+=1
  -- чужие машины, которые стоят больше секунды: объезжаем их настоящее место
  if n%60==1 then local was=#parked parked={} for _,c in W:GetDescendants() do if c.Name=="Robot" and c.ClassName=="Part" and c:GetAttribute("Crashes")==nil then local p,o=c.Position,LAST[c] if o and (o-p).Magnitude<.5 and (p.X-r.gx)^2+(p.Z-r.gz)^2>100 then table.insert(parked,{p.X,p.Z}) end LAST[c]=p end end if #parked~=was then f=field(r.gx,r.gz) end end
  -- свой робот: тот, за кем камера
  local me,bd for _,c in W:GetDescendants() do if c.Name=="Robot" and c.ClassName=="Part" and c:GetAttribute("Crashes")~=nil then local d=(c.Position-(Cam.CFrame.Position+Cam.CFrame.LookVector*(Cam.CFrame.Y/math.max(-Cam.CFrame.LookVector.Y,.1)))).Magnitude if not bd or d<bd then me,bd=c,d end end end
  if me then LASTME=me local q=me.Position if (q.X-px)^2+(q.Z-pz)^2>1 then px,pz,still=q.X,q.Z,0 else still+=1 end if still==150 then LB=(LB or 0)+1 BACKS=(BACKS or 0)+1 if LB>8 then print("HERE",r.id,n,q.X,q.Z,"кр",me:GetAttribute("Crashes"),"UI",uitext()) for _,c in W:GetDescendants() do if c.Name=="Robot" and c~=me and c:IsA("BasePart") and (c.Position-q).Magnitude<9 then print("  рядом эхо",c.Position.X,c.Position.Z,c:GetAttribute("Rider")) end end break end still=0 end end if me and TR==r.id and n>300 and n%12==0 then local l=me.CFrame.LookVector print("TR",n,string.format("%.1f %.1f взгляд %.2f %.2f",me.Position.X,me.Position.Z,l.X,l.Z),"W",R.keys.W,"S",R.keys.S,"A",R.keys.A,"D",R.keys.D,back,TGT) end if me and n%600==0 then print("AT",r.id,n,math.floor(me.Position.X),math.floor(me.Position.Z)) end if me and n%3==1 then local p=me.Position local i,j=math.floor(p.X/C+.5),math.floor(p.Z/C+.5) local best,bi,bj=1e9,i,j for di=-2,2 do for dj=-2,2 do local v=f[(i+di)*1000+j+dj] if v and v<best and sees(p.X,p.Z,(i+di)*C,(j+dj)*C) then best,bi,bj=v,i+di,j+dj end end end local lk=me.CFrame.LookVector local tx,tz=bi*C-p.X,bj*C-p.Z if best==0 then tx,tz=r.gx-p.X,r.gz-p.Z end TGT=string.format("%.0f %.0f f%d",bi*C,bj*C,best) local yaw=math.atan2(-tx,-tz) local cur=math.atan2(-lk.X,-lk.Z) local df=(yaw-cur+math.pi)%(2*math.pi)-math.pi R.keys.A=df>.12 R.keys.D=df<-.12 R.keys.S=math.abs(df)>1.1 end
  if back>0 then back-=1 R.keys.W=false R.keys.S=true R.keys.A=back%100>25 R.keys.D=false else R.keys.W=true end -- впереди движущаяся стена (ледокол, лава, самолёт): тормозим и ждём
 -- разбился, и поездка началась заново: через секунду после старта притормозим, каждый раз дольше, чтобы разминуться с тем же эхо
 if me then local q=me.Position if LASTQ and LASTLEG==leg and (q.X-LASTQ.X)^2+(q.Z-LASTQ.Z)^2>400 then TRY=(TRY or 0)+1 SINCE=0 end if LASTLEG~=leg then TRY,SINCE=0,0 end LASTQ,LASTLEG=q,leg SINCE+=1 end
 local wait=false if TRY and TRY>0 and SINCE>60 and SINCE<60+TRY*35 then wait=true end if me then local p,l=me.Position,me.CFrame.LookVector for d=3,15,3 do if Level.inMoving(p.X+l.X*d,p.Z+l.Z*d,4) then wait=true end end end if wait then R.keys.W=false R.keys.S=true elseif not R.keys.W then R.keys.W=true end
 if n%40==0 and not wait then key("W") end
  boot_frame(1/60)
  -- На карте с короткими паузами (Config.TripPause) сцен между поездками нет: доехал до двери и постоял.
  if PAUSE and leg<#Level.routes and me and near(me.Position,r.gx,r.gz) then CLOSE=(CLOSE or 0)+1 if CLOSE>45 then CLOSE=0 ok=true R.keys.S=false for q=1,math.ceil(PAUSE*30)+45 do boot_frame(1/30) end break end end
  if R.playerGui.CutsceneUi.Enabled then ok=true for q=1,50 do boot_frame(1/30) end key("W") for q=1,40 do boot_frame(1/30) end break end
 end
 if not ok and LASTME then local p=LASTME.Position print("STUCK",r.id,"старт",r.sx,r.sz,"цель",r.gx,r.gz,"стоит",math.floor(p.X),math.floor(p.Y),math.floor(p.Z),"поле",f[math.floor(p.X/C+.5)*1000+math.floor(p.Z/C+.5)] or "нет","старт поле",f[math.floor(r.sx/C+.5)*1000+math.floor(r.sz/C+.5)] or "нет") end print("LEG",leg,r.id,ok and "сцена" or "не доехал",t0) if ok then done+=1  else break end end
print("DONE",done,"сдавал назад",BACKS or 0) R.keys.W=false R.keys.A=false R.keys.D=false for q=1,20 do boot_frame(1/30) end if R.require(client.BossMode).active then BOSSBOT(R.require(client.BossMode)) end for q=1,400 do boot_frame(1/30) end
local texts={} for _,g in R.playerGui:GetDescendants() do if (g.ClassName=="TextLabel" or g.ClassName=="TextButton") and g.Text~="" and g.Visible~=false then local v=true local p=g.Parent while p and p.ClassName~="PlayerGui" do if p.Visible==false or p.Enabled==false then v=false break end p=p.Parent end if v then table.insert(texts,g.Text) end end end print("UI",table.concat(texts," | "):sub(1,500))
local function texts() local o={} for _,g in R.playerGui:GetDescendants() do if g.ClassName=="TextButton" and g.Text~="" then local v=true local p=g while p and p.ClassName~="PlayerGui" do if p.Visible==false or p.Enabled==false then v=false break end p=p.Parent end if v then o[g.Text]=g end end end return o end
for n=1,60 do for t,b in texts() do if t:find("ледующ") then print("NEXT",t) b.Activated:Fire() for q=1,20 do boot_frame(1/30) end end end boot_frame(1/10) end
for q=1,500 do boot_frame(1/30) end print("LEVEL NOW",Level.id,W:GetAttribute("Level"))
local n,bad=0,0 for _,o in R.workspace:GetDescendants() do n+=1 if o.CFrame and o:IsA("BasePart") then for _,v in o.CFrame.c do if v~=v then bad+=1 break end end end end print("WORLD parts",n,"bad",bad)

end
