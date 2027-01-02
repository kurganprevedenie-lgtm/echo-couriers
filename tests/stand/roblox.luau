-- Имитация Roblox: детали, экран, задачи, события. Ровно столько, сколько просит игра. Новое свойство игры может понадобиться дописать сюда.
-- Мини-Roblox для проверки клиентского кода без Studio.
local T = 0
local R = {}
local V3, V2, CF, C3, U2, U1 = {}, {}, {}, {}, {}, {}
local function isv(a) return type(a)=="table" and getmetatable(a)==V3 end
local function v3(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V3) end
V3.__index=function(s,k)
 if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2)
 elseif k=="Unit" then local m=math.sqrt(s.X^2+s.Y^2+s.Z^2) return v3(s.X/m,s.Y/m,s.Z/m)
 elseif k=="x" then return s.X elseif k=="y" then return s.Y elseif k=="z" then return s.Z end return V3[k] end
V3.__add=function(a,b) return v3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V3.__sub=function(a,b) return v3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V3.__unm=function(a) return v3(-a.X,-a.Y,-a.Z) end
V3.__mul=function(a,b) if type(a)=="number" then a,b=b,a end if type(b)=="number" then return v3(a.X*b,a.Y*b,a.Z*b) end return v3(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
V3.__div=function(a,b) if type(b)=="number" then return v3(a.X/b,a.Y/b,a.Z/b) end return v3(a.X/b.X,a.Y/b.Y,a.Z/b.Z) end
V3.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
function V3.Lerp(a,b,t) return a+(b-a)*t end
function V3.Min(a,b) return v3(math.min(a.X,b.X),math.min(a.Y,b.Y),math.min(a.Z,b.Z)) end function V3.Max(a,b) return v3(math.max(a.X,b.X),math.max(a.Y,b.Y),math.max(a.Z,b.Z)) end
function V3.Dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
function V3.Cross(a,b) return v3(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end
R.Vector3={new=v3,zero=v3(),one=v3(1,1,1),xAxis=v3(1),yAxis=v3(0,1),zAxis=v3(0,0,1)}
local function v2(x,y) return setmetatable({X=x or 0,Y=y or 0},V2) end
V2.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2) end return V2[k] end
V2.__add=function(a,b) return v2(a.X+b.X,a.Y+b.Y) end V2.__sub=function(a,b) return v2(a.X-b.X,a.Y-b.Y) end
V2.__mul=function(a,b) if type(b)=="number" then return v2(a.X*b,a.Y*b) end return v2(a.X*b.X,a.Y*b.Y) end
V2.__div=function(a,b) if type(b)=="number" then return v2(a.X/b,a.Y/b) end return v2(a.X/b.X,a.Y/b.Y) end
R.Vector2={new=v2,zero=v2(),one=v2(1,1)}
local function cf(...) local c={...} assert(#c==12) for i=1,12 do assert(c[i]==c[i],"CFrame NaN") end return setmetatable({c=c},CF) end
local function mul(a,b) local p,q=a.c,b.c local function m(r,k) return p[3+r*3+1]*q[4+k]+p[3+r*3+2]*q[7+k]+p[3+r*3+3]*q[10+k] end
 return cf(p[1]+p[4]*q[1]+p[5]*q[2]+p[6]*q[3],p[2]+p[7]*q[1]+p[8]*q[2]+p[9]*q[3],p[3]+p[10]*q[1]+p[11]*q[2]+p[12]*q[3],m(0,0),m(0,1),m(0,2),m(1,0),m(1,1),m(1,2),m(2,0),m(2,1),m(2,2)) end
CF.__mul=function(a,b) if isv(b) then local p=a.c return v3(p[1]+p[4]*b.X+p[5]*b.Y+p[6]*b.Z,p[2]+p[7]*b.X+p[8]*b.Y+p[9]*b.Z,p[3]+p[10]*b.X+p[11]*b.Y+p[12]*b.Z) end assert(getmetatable(b)==CF,"CFrame * ?") return mul(a,b) end
CF.__add=function(a,b) local c=table.clone(a.c) c[1]+=b.X c[2]+=b.Y c[3]+=b.Z return cf(unpack(c)) end
CF.__sub=function(a,b) return a+(-b) end
CF.__index=function(s,k) local c=s.c
 if k=="X" then return c[1] elseif k=="Y" then return c[2] elseif k=="Z" then return c[3]
 elseif k=="Position" or k=="p" then return v3(c[1],c[2],c[3])
 elseif k=="LookVector" then return v3(-c[6],-c[9],-c[12]) elseif k=="RightVector" then return v3(c[4],c[7],c[10]) elseif k=="UpVector" then return v3(c[5],c[8],c[11])
 elseif k=="Rotation" then return cf(0,0,0,unpack(c,4)) end return CF[k] end
function CF.Inverse(s) local c=s.c local x,y,z=c[1],c[2],c[3] return cf(-(c[4]*x+c[7]*y+c[10]*z),-(c[5]*x+c[8]*y+c[11]*z),-(c[6]*x+c[9]*y+c[12]*z),c[4],c[7],c[10],c[5],c[8],c[11],c[6],c[9],c[12]) end
function CF.Lerp(a,b,t) if t<=0 then return a elseif t>=1 then return b end local p=a.Position:Lerp(b.Position,t) return cf(p.X,p.Y,p.Z,unpack(b.c,4)) end
function CF.PointToWorldSpace(s,v) return s*v end
function CF.PointToObjectSpace(s,v) return s:Inverse()*v end
function CF.VectorToWorldSpace(s,v) return s.Rotation*v end
function CF.ToObjectSpace(s,o) return s:Inverse()*o end
function CF.ToWorldSpace(s,o) return s*o end
function CF.GetComponents(s) return unpack(s.c) end
function CF.ToEulerAnglesYXZ(s) local c=s.c return math.asin(math.clamp(-c[9],-1,1)),math.atan2(c[6],c[12]),math.atan2(c[7],c[8]) end
local function angles(x,y,z) local a,b=math.cos(x),math.sin(x) local c,d=math.cos(y),math.sin(y) local e,f=math.cos(z),math.sin(z)
 return cf(0,0,0,1,0,0,0,a,-b,0,b,a)*cf(0,0,0,c,0,d,0,1,0,-d,0,c)*cf(0,0,0,e,-f,0,f,e,0,0,0,1) end
local function lookAt(p,t,up) local z=(p-t).Unit local u=up or v3(0,1,0) local x=u:Cross(z) if x.Magnitude<1e-6 then x=v3(1,0,0) end x=x.Unit local y=z:Cross(x) return cf(p.X,p.Y,p.Z,x.X,y.X,z.X,x.Y,y.Y,z.Y,x.Z,y.Z,z.Z) end
R.CFrame={Angles=angles,lookAt=lookAt,identity=cf(0,0,0,1,0,0,0,1,0,0,0,1),
 new=function(a,b,c,...) if a==nil then return cf(0,0,0,1,0,0,0,1,0,0,0,1) end if isv(a) then if b then return lookAt(a,b) end return cf(a.X,a.Y,a.Z,1,0,0,0,1,0,0,0,1) end
  if select("#",...)==9 then return cf(a,b,c,...) end return cf(a,b or 0,c or 0,1,0,0,0,1,0,0,0,1) end,
 fromEulerAnglesYXZ=function(x,y,z) return angles(0,y,0)*angles(x,0,0)*angles(0,0,z) end,
 fromMatrix=function(p,x,y,z) z=z or x:Cross(y) return cf(p.X,p.Y,p.Z,x.X,y.X,z.X,x.Y,y.Y,z.Y,x.Z,y.Z,z.Z) end}
R.CFrame.fromOrientation=R.CFrame.fromEulerAnglesYXZ
function R.CFrame.fromAxisAngle(a,t) a=a.Unit local c,s=math.cos(t),math.sin(t) local n=1-c local x,y,z=a.X,a.Y,a.Z return cf(0,0,0,n*x*x+c,n*x*y-s*z,n*x*z+s*y,n*x*y+s*z,n*y*y+c,n*y*z-s*x,n*x*z-s*y,n*y*z+s*x,n*z*z+c) end
local function c3(r,g,b) return setmetatable({R=r or 0,G=g or 0,B=b or 0},C3) end
C3.__index=C3 C3.__eq=function(a,b) return a.R==b.R and a.G==b.G and a.B==b.B end
function C3.Lerp(a,b,t) return c3(a.R+(b.R-a.R)*t,a.G+(b.G-a.G)*t,a.B+(b.B-a.B)*t) end
function C3.ToHSV(a) return 0,0,math.max(a.R,a.G,a.B) end
R.Color3={new=c3,fromRGB=function(r,g,b) return c3((r or 0)/255,(g or 0)/255,(b or 0)/255) end,fromHSV=function(h,s,v) return c3(v,v,v) end}
local function u1(s,o) return setmetatable({Scale=s or 0,Offset=o or 0},U1) end U1.__index=U1
R.UDim={new=u1}
local function u2(a,b,c,d) if type(a)=="table" then return setmetatable({X=a,Y=b},U2) end return setmetatable({X=u1(a,b),Y=u1(c,d)},U2) end
U2.__index=U2 U2.__add=function(a,b) return u2(a.X.Scale+b.X.Scale,a.X.Offset+b.X.Offset,a.Y.Scale+b.Y.Scale,a.Y.Offset+b.Y.Offset) end
R.UDim2={new=u2,fromScale=function(a,b) return u2(a,0,b,0) end,fromOffset=function(a,b) return u2(0,a,0,b) end}
local function bag(n) return {new=function(...) return {kind=n,...} end} end
R.NumberRange={new=function(a,b) return {Min=a,Max=b or a} end} R.NumberSequence=bag"NS" R.ColorSequence=bag"CS" R.NumberSequenceKeypoint=bag"NSK" R.ColorSequenceKeypoint=bag"CSK" R.TweenInfo=bag"TI" R.Rect=bag"Rect" R.Font={new=function() return {} end,fromEnum=function() return {} end} R.PhysicalProperties=bag"PP" R.OverlapParams=bag"OP" R.RaycastParams=bag"RP"
R.Enum=setmetatable({},{__index=function(t,k) local e=setmetatable({},{__index=function(q,n) local it={Name=n,EnumType=k,Value=0} q[n]=it return it end}) rawset(t,k,e) return e end})
R.Random={new=function(seed) local s=seed or R.seed or 12345 local function nx() s=(s*48271)%2147483647 return s/2147483647 end
 return {NextNumber=function(_,a,b) a=a or 0 b=b or 1 return a+(b-a)*nx() end,NextInteger=function(_,a,b) assert(b>=a,"empty range") return a+math.floor(nx()*(b-a+1)) end,Shuffle=function(_,t) for i=#t,2,-1 do local j=1+math.floor(nx()*i) t[i],t[j]=t[j],t[i] end end} end}
-- signals
local function signal() local L={} local s={} function s:Connect(f) assert(type(f)=="function") local c={Connected=true} L[c]=f function c:Disconnect() c.Connected=false L[c]=nil end return c end
 function s:Once(f) local c c=s:Connect(function(...) c:Disconnect() f(...) end) return c end
 function s:Wait() return nil end
 function s:Fire(...) for c,f in table.clone(L) do if L[c] then f(...) end end end return s end
R.signal=signal
-- tasks
local Q={}
local function spawnf(f,...) local co=type(f)=="thread" and f or coroutine.create(f) local ok,a=coroutine.resume(co,...) if not ok then error(debug.traceback(co,tostring(a)),0) end if coroutine.status(co)~="dead" and type(a)=="number" then table.insert(Q,{t=T+math.max(a,1/60),co=co,a={math.max(a,1/60)}}) end return co end
R.task={spawn=spawnf,defer=function(f,...) table.insert(Q,{t=T,co=type(f)=="thread" and f or coroutine.create(f),a={...}}) end,
 delay=function(t,f,...) local co=type(f)=="thread" and f or coroutine.create(f) table.insert(Q,{t=T+(t or 0),co=co,a={...}}) return co end,
 wait=function(t) return coroutine.yield(t or 0) end,cancel=function(co) for i=#Q,1,-1 do if Q[i].co==co then table.remove(Q,i) end end end}
function R.advance(dt) T+=dt for i=#Q,1,-1 do end local ready={} for i=#Q,1,-1 do if Q[i].t<=T then table.insert(ready,1,table.remove(Q,i)) end end for _,e in ready do spawnf(e.co,unpack(e.a)) end end
R.os={clock=function() return T end,time=function() return 1798590000+math.floor(T) end,date=os.date}
R.tick=R.os.clock R.time=R.os.clock
-- instances
local I={} R.count=0 R.errors={}
local GUI={ScreenGui=1,Frame=1,ViewportFrame=1,TextLabel=1,TextButton=1,ImageLabel=1,CanvasGroup=1,ScrollingFrame=1}
local PART={Part=1,MeshPart=1,WedgePart=1,CornerWedgePart=1}
local ISA={JointInstance={Weld=1,Motor6D=1,ManualWeld=1},LuaSourceContainer={ModuleScript=1,Script=1,LocalScript=1},Light={PointLight=1,SpotLight=1,SurfaceLight=1},GuiButton={TextButton=1,ImageButton=1},BasePart=PART,GuiObject={Frame=1,TextLabel=1,TextButton=1,ImageLabel=1,CanvasGroup=1,ScrollingFrame=1},Model={Model=1},PVInstance={Model=1,Part=1,MeshPart=1,WedgePart=1},Instance=nil}
local EVENTS={OnClientEvent=1,PlayerRemoving=1,ChatMakeSystemMessage=1,Touched=1,TouchEnded=1,Idled=1,FocusLost=1,Focused=1,Stopped=1,DidLoop=1,Destroying=1,PromptProductPurchaseFinished=1,PromptGamePassPurchaseFinished=1,PromptPurchaseFinished=1,Stepped=1,PreSimulation=1,PreAnimation=1,MenuClosed=1,DescendantRemoving=1,WindowFocused=1,TouchEnded=1,TouchMoved=1,TouchStarted=1,SelectionGained=1,SelectionLost=1,Activated=1,WindowFocusReleased=1,MenuOpened=1,Changed=1,ChildAdded=1,ChildRemoved=1,DescendantAdded=1,Destroying=1,RenderStepped=1,Heartbeat=1,PreRender=1,PostSimulation=1,InputBegan=1,InputEnded=1,InputChanged=1,Ended=1,Completed=1,MouseEnter=1,MouseLeave=1,MouseButton1Down=1,MouseButton1Up=1,PlayerAdded=1,AncestryChanged=1,CharacterAdded=1,Event=1,OnClientEvent=1,TouchTap=1,GamepadConnected=1,GamepadDisconnected=1,LastInputTypeChanged=1}
local function inst(class)
 local s={__class=class,__p={Name=class},__k={},__e={},__a={},__s={}} R.count+=1
 if PART[class] then s.__p.CastShadow=true s.__p.CFrame=R.CFrame.new() s.__p.Size=v3(4,1,2) s.__p.Transparency=0 s.__p.Color=c3(.6,.6,.6) s.__p.Material=R.Enum.Material.Plastic s.__p.PivotOffset=R.CFrame.new() end
 if class=="Model" then s.__p.WorldPivot=R.CFrame.new() end
 if GUI[class] then s.__p.Position=u2(0,0,0,0) s.__p.Size=u2(0,0,0,0) s.__p.AbsoluteSize=v2(1280,720) s.__p.AbsolutePosition=v2() s.__p.Visible=true s.__p.Text="" s.__p.BackgroundTransparency=0 end
 if class=="Sound" then s.__p.Volume=.5 s.__p.TimeLength=1 s.__p.IsLoaded=true s.__p.IsPlaying=false end
 return setmetatable(s,I) end
R.inst=inst
local function pivotOf(s) if PART[s.__class] then return s.__p.CFrame*s.__p.PivotOffset end if s.__p.PrimaryPart then local q=s.__p.PrimaryPart return q.__p.CFrame*q.__p.PivotOffset end return s.__p.WorldPivot end
local M={} R.methods=M
local function ortho(a) local x=a.RightVector.Unit local y=a.UpVector y=(y-x*x:Dot(y)).Unit local z=x:Cross(y) local p=a.c return cf(p[1],p[2],p[3],x.X,y.X,z.X,x.Y,y.Y,z.Y,x.Z,y.Z,z.Z) end
function M.IsA(s,c) return s.__class==c or c=="Instance" or (ISA[c]~=nil and ISA[c][s.__class]~=nil) end
function M.GetChildren(s) return table.clone(s.__k) end
function M.GetDescendants(s) local o={} local function g(x) for _,c in x.__k do table.insert(o,c) g(c) end end g(s) return o end
function M.FindFirstChild(s,n,deep) for _,c in s.__k do if c.__p.Name==n then return c end end if deep then for _,c in s.__k do local r=M.FindFirstChild(c,n,true) if r then return r end end end return nil end
function M.FindFirstChildOfClass(s,n) for _,c in s.__k do if c.__class==n then return c end end return nil end
function M.FindFirstChildWhichIsA(s,n,deep) for _,c in s.__k do if M.IsA(c,n) then return c end end if deep then for _,c in s.__k do local r=M.FindFirstChildWhichIsA(c,n,true) if r then return r end end end return nil end
function M.FindFirstAncestorWhichIsA(s,n) local p=s.Parent while p and p.IsA do if M.IsA(p,n) then return p end p=p.Parent end return nil end
function M.FindFirstAncestor(s,n) local p=s.__p.Parent while p do if p.__p.Name==n then return p end p=p.__p.Parent end return nil end
function M.FindFirstAncestorOfClass(s,n) local p=s.__p.Parent while p do if p.__class==n then return p end p=p.__p.Parent end return nil end
function M.WaitForChild(s,n) local c=M.FindFirstChild(s,n) if c then return c end error("WaitForChild: нет "..n.." в "..tostring(s.__p.Name),2) end
function M.IsDescendantOf(s,a) local p=s.__p.Parent while p do if p==a then return true end p=p.__p.Parent end return false end
function M.ClearAllChildren(s) for _,c in table.clone(s.__k) do M.Destroy(c) end end
function M.Destroy(s) if s.__dead then return end if s.__e.Destroying then s.__e.Destroying:Fire() end for _,c in table.clone(s.__k) do M.Destroy(c) end s.Parent=nil s.__dead=true R.count-=1 end
function M.Clone(s) local n=inst(s.__class) for k,v in s.__p do if k~="Parent" then n.__p[k]=v end end n.__a=table.clone(s.__a) n.__src=s.__src
 local map={} for _,c in s.__k do local d=M.Clone(c) map[c]=d d.Parent=n end for k,v in n.__p do if map[v] then n.__p[k]=map[v] end end return n end
function M.PivotTo(s,c) assert(getmetatable(c)==CF,"PivotTo ждёт CFrame") if PART[s.__class] then s.__p.CFrame=c*s.__p.PivotOffset:Inverse() return end local d=c*pivotOf(s):Inverse() for _,x in M.GetDescendants(s) do if PART[x.__class] then x.__p.CFrame=ortho(d*x.__p.CFrame) end end s.__p.WorldPivot=c end
function M.GetPivot(s) return pivotOf(s) end
function M.ScaleTo(s,k) local f=k/(s.__p.Scale or 1) s.__p.Scale=k local pv=pivotOf(s) local iv=pv:Inverse() for _,d in s:GetDescendants() do if d.__p.Size and d.__p.CFrame then local q=iv*d.CFrame d.__p.Size=d.Size*f d.__p.CFrame=pv*(CF.__mul(cf(q.X*f,q.Y*f,q.Z*f,1,0,0,0,1,0,0,0,1),q.Rotation)) end end end function M.GetScale(s) return s.__p.Scale or 1 end
function M.GetExtentsSize(s) return v3(4,6,4) end function M.GetBoundingBox(s) local pv=pivotOf(s) local iv=pv:Inverse() local lo,hi=v3(1e9,1e9,1e9),v3(-1e9,-1e9,-1e9) for _,d in s:GetDescendants() do if d.__p.Size and d.__p.CFrame then local q=(iv*d.CFrame).c local z=d.Size local e=v3((math.abs(q[4])*z.X+math.abs(q[5])*z.Y+math.abs(q[6])*z.Z)/2,(math.abs(q[7])*z.X+math.abs(q[8])*z.Y+math.abs(q[9])*z.Z)/2,(math.abs(q[10])*z.X+math.abs(q[11])*z.Y+math.abs(q[12])*z.Z)/2) local c=v3(q[1],q[2],q[3]) lo=lo:Min(c-e) hi=hi:Max(c+e) end end local m=(lo+hi)/2 return pv*cf(m.X,m.Y,m.Z,1,0,0,0,1,0,0,0,1),hi-lo end
function M.SetAttribute(s,k,v) if s.__a[k]==v then return end s.__a[k]=v if s.__s["@"..k] then s.__s["@"..k]:Fire() end end
function M.GetAttribute(s,k) return s.__a[k] end
function M.GetAttributeChangedSignal(s,k) k="@"..k s.__s[k]=s.__s[k] or signal() return s.__s[k] end
function M.GetPropertyChangedSignal(s,k) s.__s[k]=s.__s[k] or signal() return s.__s[k] end
function M.Play(s) s.__p.IsPlaying=true R.played=(R.played or 0)+1 if s.__tween then local tw=s.__tween local sec=tw.info[1] or 1 local del=tw.info[6] or 0 for k,v in tw.goal do assert(v~=nil) end R.task.delay(sec+del,function() if not tw.obj.__dead then for k,v in tw.goal do tw.obj[k]=v end end if s.__e.Completed then s.__e.Completed:Fire() end end) end end
function M.Stop(s) s.__p.IsPlaying=false end M.Pause=M.Stop M.Cancel=M.Stop function M.Resume(s) end
function M.Emit(s,n) end function M.Clear() end
function M.Fire(s,...) if s.__e.Event then s.__e.Event:Fire(...) end end
function M.FireServer(s,...) end function M.InvokeServer(s,...) return nil end
function M.Raycast(s,at,way) assert(isv(at) and isv(way)) if at.Y>=0 and at.Y+way.Y<=0 then return {Position=v3(at.X,0,at.Z),Instance=R.workspace} end return nil end
function M.BulkMoveTo(s,ps,cs) assert(#ps==#cs) for i,p in ps do p.__p.CFrame=cs[i] end end
function M.WorldToViewportPoint(s,v) return v3(640+v.X,360+v.Z,50),true end M.WorldToScreenPoint=M.WorldToViewportPoint
I.__index=function(s,k)
 if string.sub(k,1,2)=="__" then return nil end
 if k=="ClassName" then return s.__class end
 if k=="Position" and PART[s.__class] then return s.__p.CFrame.Position end
 if EVENTS[k] then s.__e[k]=s.__e[k] or signal() return s.__e[k] end
 if k=="TextBounds" and GUI[s.__class] then return v2(#(s.__p.Text or "")*4,(s.__p.TextSize or 14)) end
 if s.__svc and s.__svc[k] then return s.__svc[k] end
 local v=s.__p[k] if v~=nil then return v end
 if M[k] then return M[k] end
 return M.FindFirstChild(s,k) end
I.__newindex=function(s,k,v)
 if string.sub(k,1,2)=="__" then rawset(s,k,v) return end
 if s.__dead and k=="Parent" and v~=nil then error("Parent у уничтоженного объекта "..tostring(s.__p.Name),2) end
 if k=="Parent" then local o=s.__p.Parent if o==v then return end if o then local i=table.find(o.__k,s) table.remove(o.__k,i) if o.__e.ChildRemoved then o.__e.ChildRemoved:Fire(s) end end s.__p.Parent=v if v then assert(getmetatable(v)==I,"Parent не Instance") table.insert(v.__k,s) if v.__e.ChildAdded then v.__e.ChildAdded:Fire(s) end end return end
 if k=="Position" and PART[s.__class] then assert(isv(v)) local c=table.clone(s.__p.CFrame.c) c[1],c[2],c[3]=v.X,v.Y,v.Z s.__p.CFrame=cf(unpack(c)) return end
 if k=="CFrame" then assert(getmetatable(v)==CF,"CFrame ждёт CFrame") end
 if k=="Size" and PART[s.__class] then assert(isv(v),"Size") end
 if (k=="Size" or k=="Position") and GUI[s.__class] then assert(getmetatable(v)==U2,k.." ждёт UDim2") end
 if string.find(k,"Color3$") or k=="Color" and PART[s.__class] then assert(getmetatable(v)==C3,k.." ждёт Color3") end
 if k=="Text" then assert(type(v)=="string" or type(v)=="number","Text не строка") end
 if k=="Visible" or k=="Enabled" or k=="Anchored" or k=="CastShadow" then assert(type(v)=="boolean",k.." не boolean: "..tostring(v)) end
 if type(v)=="number" then assert(v==v,k.." NaN") end
 local ch=s.__p[k]~=v s.__p[k]=v if ch and s.__s[k] then s.__s[k]:Fire() end end
I.__tostring=function(s) return tostring(s.__p.Name) end
R.Instance={new=function(c,p) local s=inst(c) if p then s.Parent=p end return s end}
R.warn=function(...) print("WARN",...) end R.typeof=function(v) local m=type(v)=="table" and getmetatable(v) if m==I then return "Instance" elseif m==V3 then return "Vector3" elseif m==CF then return "CFrame" elseif m==C3 then return "Color3" elseif m==U2 then return "UDim2" end return typeof(v) end
-- game
local game=inst("DataModel") local svcs={}
function R.service(n) if not svcs[n] then local s=inst(n) s.__p.Name=n s.Parent=game svcs[n]=s end return svcs[n] end
game.__svc={GetService=function(_,n) return R.service(n) end,PlaceId=1,JobId="x"}
R.game=game R.workspace=R.service("Workspace") R.workspace.__svc={GetServerTimeNow=function() return T end}
-- Рельеф и изменяемые сетки. R.nomesh: сетки запрещены, как в игре без «Allow Mesh / Image APIs».
R.Region3={new=function(a,b) assert(b.X>a.X and b.Y>a.Y and b.Z>a.Z,"Region3 наоборот") for _,v in {a.X,a.Y,a.Z,b.X,b.Y,b.Z} do assert(v%4==0,"Region3 мимо сетки") end return {a=a,b=b} end}
R.Content={fromObject=function(o) return {obj=o} end}
do local land=inst("Terrain") land.__p.Name="Terrain" land.Parent=R.workspace land.__vox={} land.__tint={}
 function M.WriteVoxels(s,r,res,m,o) assert(s==land and res==4) local n=r.b-r.a local nx,ny,nz=n.X/4,n.Y/4,n.Z/4 assert(#m==nx and #m[1]==ny and #m[1][1]==nz and #o==nx and #o[nx]==ny and #o[nx][ny]==nz,"размер вокселей")
  for x=1,nx do for z=1,nz do local k=(r.a.X/4+x-1).."_"..(r.a.Z/4+z-1) local top,mat=nil,nil for y=1,ny do local v=o[x][y][z] assert(v>=0 and v<=1) if v>0 then top,mat=r.a.Y+(y-1+v)*4,m[x][y][z] end end land.__vox[k]=top and {top,mat.Name} or nil end end end
 function M.FillRegion(s,r,res,m) assert(m.Name=="Air") table.clear(s.__vox) end
 function M.SetMaterialColor(s,m,c) assert(getmetatable(c)==C3) s.__tint[m.Name]=c end
 R.land=land
 local EM={} EM.__index=EM
 function EM.AddVertex(s,p) assert(isv(p)) table.insert(s.v,p) return #s.v end function EM.AddNormal(s,p) table.insert(s.n,p) return #s.n end function EM.AddColor(s,c,a) table.insert(s.c,c) return #s.c end
 function EM.AddTriangle(s,a,b,c) assert(s.v[a] and s.v[b] and s.v[c]) table.insert(s.f,{a,b,c}) return #s.f end
 function EM.SetFaceNormals(s,f,l) assert(s.f[f] and s.n[l[3]]) end function EM.SetFaceColors(s,f,l) assert(s.f[f] and s.c[l[3]]) s.f[f].c=l end
 function EM.SetPosition(s,i,p) assert(s.v[i] and p.X==p.X and p.Y==p.Y and p.Z==p.Z) s.v[i]=p s.moved=(s.moved or 0)+1 end function EM.SetNormal(s,i,p) assert(s.n[i] and p.X==p.X) s.n[i]=p end
 function EM.SetColor(s,i,c) assert(s.c[i] and c.R>=0 and c.R<=1 and c.G>=0 and c.G<=1 and c.B>=0 and c.B<=1,"цвет точки") s.c[i]=c end function EM.Destroy(s) s.dead=true R.meshes-=1 end
 R.meshes=0
 R.service("AssetService").__svc={CreateEditableImage=function() if R.nomesh then return nil end return {WritePixelsBuffer=function(_,_,size,b) assert(buffer.len(b)==size.X*size.Y*4) end,Destroy=function() end} end,CreateEditableMesh=function() if R.nomesh then error("EditableMesh is not enabled") end R.meshes+=1 return setmetatable({v={},n={},c={},f={}},EM) end,
  CreateEditableMeshAsync=function(_,c,o) assert(c.obj.v and o.FixedSize) R.meshes+=1 return setmetatable({v=c.obj.v,n=c.obj.n,c=c.obj.c,f=c.obj.f},EM) end,
  CreateMeshPartAsync=function(_,c) local p=inst("MeshPart") p.__mesh=c.obj local a,b=v3(1e9,1e9,1e9),v3(-1e9,-1e9,-1e9) for _,q in c.obj.v do a,b=a:Min(q),b:Max(q) end p.Size=b-a return p end} end
local cam=inst("Camera") cam.__p.ViewportSize=v2(1280,720) cam.__p.CFrame=R.CFrame.new() cam.__p.FieldOfView=70 cam.Parent=R.workspace R.workspace.__p.CurrentCamera=cam
R.keys={} local uis=R.service("UserInputService") uis.__p.TouchEnabled=false uis.__p.KeyboardEnabled=true uis.__p.GamepadEnabled=false
uis.__svc={IsKeyDown=function(_,k) return R.keys[k.Name]==true end,GetConnectedGamepads=function() return {} end,GetGamepadState=function() return {} end,GetLastInputType=function() return R.Enum.UserInputType.Keyboard end,IsGamepadButtonDown=function() return false end}
R.service("RunService").__svc={IsStudio=function() return true end,IsClient=function() return true end,IsServer=function() return false end}
R.service("TweenService").__svc={Create=function(_,o,i,g) local t=inst("Tween") t.__tween={obj=o,info=i,goal=g} R.count-=1 return t end}
R.service("Debris").__svc={AddItem=function(_,o,t) R.task.delay(t or 10,function() o:Destroy() end) end}
R.service("ContentProvider").__svc={PreloadAsync=function() end}
R.service("GuiService").__svc={GetGuiInset=function() return v2(0,36),v2() end}
local lit=R.service("Lighting") lit.__p.ClockTime=14 lit.__p.Brightness=2 lit.__p.Ambient=c3() lit.__p.OutdoorAmbient=c3() lit.__p.FogEnd=1e5 lit.__p.FogStart=0 lit.__p.FogColor=c3() lit.__p.ExposureCompensation=0
local pl=inst("Player") pl.__p.Name="Player1" pl.__p.UserId=1 pl.Parent=R.service("Players") R.service("Players").__p.LocalPlayer=pl
local pg=inst("PlayerGui") pg.Parent=pl R.playerGui=pg
R.printed={}
-- modules
local cache={}
function R.mount(sources,run)
 local env=R
 local function make(path,parent,name) local s=inst("ModuleScript") s.__p.Name=name s.__src=path s.Parent=parent return s end
 for path in sources do local parts=string.split(path,"/") local root
  if parts[2]=="shared" then root=R.service("ReplicatedStorage") if not root:FindFirstChild("Shared") then local f=inst("Folder") f.__p.Name="Shared" f.Parent=root end root=root.Shared
  elseif parts[2]=="client" then local sp=pl:FindFirstChild("PlayerScripts") if not sp then sp=inst("Folder") sp.__p.Name="PlayerScripts" sp.Parent=pl local f=inst("Folder") f.__p.Name="Client" f.Parent=sp end root=sp.Client else continue end
  for i=3,#parts-1 do local f=root:FindFirstChild(parts[i]) if not f then f=inst("Folder") f.__p.Name=parts[i] f.Parent=root end root=f end
  make(path,root,(string.gsub(parts[#parts],"%.luau$","")))
 end
 function R.require(m,from) local path if type(m)=="string" then local base=string.split(from,"/") table.remove(base) for _,p in string.split(m,"/") do if p==".." then table.remove(base) elseif p~="." then table.insert(base,p) end end path=table.concat(base,"/")..".luau" else path=m.__src end
  if not path or not sources[path] then error("нет модуля "..tostring(path or m),2) end
  if cache[path]==nil then cache[path]=run(path,sources[path],m) end return cache[path] end
end
function R.reset() cache={} end
return R
