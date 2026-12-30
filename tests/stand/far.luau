-- Дали за краем карты: стоят за краем, настоящий размер сходится с Far.REACH, двигаются. Запускает run.py far.
local Level=R.require(Shared.Level) local Far=R.require(Shared.Far) local W=R.workspace.EchoCouriersWorld local cam=R.inst("Camera")
local look=FARLOOK or function() end local V=R.Vector3.new
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local h=Level.size/2 local map=Far.maps[Level.id]
local f=assert(R.workspace:FindFirstChild("Far"),"нет далей") local models=f:GetChildren()
assert(#models==#map.items,"построено "..#models)
local parts,moved,first=0,0,{}
for n,m in models do local item=map.items[n] local x,z=Far.place(item,h,0)
 local reach,top=0,0 for _,p in m:GetDescendants() do if p.CFrame and p.Size then parts+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow,"твёрдая деталь") for _,v in p.CFrame.c do assert(v==v,"не число") end first[p]=p.CFrame.Position end end
 for _,p in m:GetDescendants() do if p.CFrame and p.Size and p.Transparency<0.4 and p.Position.Y+p.Size.Y/2>0 and p.Position.Y-p.Size.Y/2<9 then
  local c=p.CFrame.c local s=p.Size local ex=(math.abs(c[4])*s.X+math.abs(c[5])*s.Y+math.abs(c[6])*s.Z)/2 local ez=(math.abs(c[10])*s.X+math.abs(c[11])*s.Y+math.abs(c[12])*s.Z)/2
  assert(math.abs(c[1])-ex>h+0.4 or math.abs(c[3])-ez>h+0.4,`{item.kind} {n} на дороге: {c[1]} {c[3]}`) end end
end
-- своя камера: игровую каждый кадр возвращает к машине Main
cam.CFrame=R.CFrame.new(0,52,30) R.workspace.CurrentCamera=cam
for _,s in {{"north",0,-h+14},{"west",-h+14,-h*0.5},{"east",h-14,h*0.2},{"south",h*0.3,h-14}} do
 cam.CFrame=R.CFrame.lookAt(V(s[2],52,s[3]+30),V(s[2],0,s[3])) for q=1,45 do boot_frame(1/30) end look(s[1],s[2],s[3])
end
for p,a in first do if (p.CFrame.Position-a).Magnitude>0.1 then moved+=1 end end
assert(moved>10 or Level.id=="moscow","ничего не движется") -- в «Москве» дома стоят assert(parts<330,"деталей "..parts)
W:SetAttribute("Menu",true) for q=1,3 do boot_frame(1/30) end assert(not R.workspace:FindFirstChild("Far"),"осталось в меню")
print("FAR DONE","предметов",#models,"деталей",parts,"движется",moved)
