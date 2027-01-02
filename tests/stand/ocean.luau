-- Рельеф, волны, частицы и воздух. Запускает run.py ocean.
local Level=R.require(Shared.Level) local Ocean=R.require(Shared.Ocean) local Relief=R.require(Shared.Relief) local W=R.workspace.EchoCouriersWorld
local look=OCEANLOOK or function() end local V=R.Vector3.new local h=Level.size/2
W:SetAttribute("Menu",nil) for q=1,240 do boot_frame(1/30) end
local real,spot=R.workspace.CurrentCamera,R.CFrame.new(0,52,30)
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return spot end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local function see(x,z) spot=R.CFrame.lookAt(V(x,52,z+30),V(x,0,z)) for q=1,20 do boot_frame(1/30) end end
-- рельеф
local kind,cells,top=Relief.maps[Level.id],0,-99
for k,v in R.land.__vox do local x,z=k:match("(-?%d+)_(-?%d+)") x,z=x*4+2,z*4+2 cells+=1 top=math.max(top,v[1])
 if kind and Relief.edge(kind,h,x,z)<0 then error("рельеф на карте "..x.." "..z) end assert(kind and R.land.__tint[v[2]],"без цвета "..tostring(v[2])) end
if kind then assert(cells>1500 and top>kind.ground+kind.high*0.35,"рельефа нет "..cells.." "..top) assert(W:GetAttribute("Relief")==Level.id) else assert(cells==0) end
-- волны
local list,sea=Ocean.patches(Level.id),Ocean.seas[Level.id] local want=#list+(sea and 1 or 0) local f=R.workspace:FindFirstChild("OceanView")
assert((f~=nil)==(want>0),"вода") local low,high=99,-99
if f then assert(#f:GetChildren()==want,"сеток "..#f:GetChildren().." вместо "..want)
 if sea then see(0,-h+10) end for _,p in list do see(p.x,p.z) end
 for _,m in f:GetChildren() do local g=m.__mesh assert(not g.dead and (g.moved or 0)>0,"стоит на месте") for i,p in g.v do if i<=#g.n then low,high=math.min(low,p.Y),math.max(high,p.Y) end end assert(m.Anchored and not m.CanCollide and not m.CastShadow) end
 assert(high>0.05,"нет волн "..high) end
for _,s in {{"north",0,-h+10},{"west",-h+10,0}} do see(s[2],s[3]) look(s[1],s[2],s[3]) end
-- воздух
local a=assert(R.workspace:FindFirstChild("AirView"),"нет частиц") assert(#a:GetChildren()>=1)
local haze=R.service("Lighting"):FindFirstChild("MapHaze") if haze then assert(haze.Haze>=0.4 and haze.Glare>=0 and haze.Glare<0.6) end
-- меню прячет всё
W:SetAttribute("Menu",true) for q=1,20 do boot_frame(1/30) end assert(not R.workspace:FindFirstChild("OceanView") and not R.workspace:FindFirstChild("AirView") and next(R.land.__vox)==nil,"осталось в меню")
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
-- сетки воды помним поимённо: R.meshes считает ещё и деревья со зверями (MeshForge)
local wet={} f=R.workspace:FindFirstChild("OceanView") assert((f~=nil)==(want>0),"вода после меню") if f then for _,m in f:GetChildren() do table.insert(wet,(assert(m.__mesh,"без сетки"))) end assert(#wet==want) end
-- сетки запрещены: море из плиток. Карту меняем туда и обратно
local was=Level.id local other=was=="dock" and "moscow" or "dock" R.nomesh=true Level.select(other) for q=1,20 do boot_frame(1/30) end for _,g in wet do assert(g.dead,"сетка воды не убрана") end
Level.select(was) for q=1,20 do boot_frame(1/30) end f=R.workspace:FindFirstChild("OceanView") assert((f~=nil)==(sea~=nil),"плитки") assert(W:GetAttribute("Waves")==nil)
if sea then see(0,-h+10) look("tiles",0,-h+10) assert(#f:GetChildren()==96) end
print("OCEAN DONE","клеток рельефа",cells,"верх",math.floor(top*10)/10,"сеток",want,string.format("волны %.2f..%.2f",low,high))
