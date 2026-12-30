-- Праздники на карте: мелочи, шапки жителей, венок у двери. Каждая карта смотрит все пять. Запускает run.py holiday.
local look=HOLIDAYLOOK or function() end local Level=R.require(Shared.Level) local Holiday=R.require(Shared.Holiday) local Decor=R.require(Shared.Decor) local W=R.workspace.EchoCouriersWorld
local id=Level.id W:SetAttribute("Menu",nil)
local ways=Decor.ways() local walls=Decor.walls(ways) local spot=nil for _,s in walls do if not s.nook and Holiday.wall(s.n) then spot=spot or s end end assert(spot,"нет места празднику")
local real,eye=R.workspace.CurrentCamera,R.CFrame.lookAt(R.Vector3.new(spot.x,52,spot.z+30),R.Vector3.new(spot.x,0,spot.z))
R.workspace.CurrentCamera=setmetatable({},{__index=function(_,k) if k=="CFrame" then return eye end return real[k] end,__newindex=function(_,k,v) if k~="CFrame" then real[k]=v end end})
local mine=table.find(Level.ids,id) local seen={}
for n,kind in {"none",table.unpack(Holiday.KINDS)} do if n==1 or (n+mine)%2==0 then
 R.workspace:SetAttribute("Holiday",kind)
 -- перестройка: карта на миг другая и снова эта
 Level.select(id=="dock" and "moscow" or "dock") W:SetAttribute("Level",Level.id) for q=1,3 do boot_frame(1/30) end Level.select(id) W:SetAttribute("Level",id) for q=1,170 do boot_frame(1/30) end
 local f=R.workspace:FindFirstChild("Decor") assert(f,"нет мелочей") local count,parts=0,0 for _,m in f:GetChildren() do if m.Name=="Holiday" then count+=1 end end
 local hats=0 local people=R.workspace:FindFirstChild("Strollers") if people then for _,m in people:GetChildren() do if m.Name=="Holiday" then hats+=1 end end end
 for _,p in f:GetDescendants() do if p.Size and p.CFrame then assert(p.Anchored and not p.CanCollide) for _,v in p.CFrame.c do assert(v==v,"не число") end end end
 if kind=="none" then assert(count==0 and hats==0,"праздник без праздника") else assert(count>0,"нет праздника "..kind) end
 table.insert(seen,kind..":"..count.."+"..hats) look(kind,spot.x,spot.z,f) end end
print("HOLIDAY DONE",table.concat(seen," "))
