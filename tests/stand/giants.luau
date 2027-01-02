-- Гиганты после доставки: прыжок в каждой поездке, хвост, брызги, тень, меню. Запускает run.py giants.
local look=GIANTLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local G=R.require(Shared.Giants) local Level=R.require(Shared.Level) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("Giants") assert(F,"нет папки") local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
for _,c in W:GetChildren() do if c.Name=="Robot" and c:GetAttribute("Echo") then c.Parent=nil end end
local function run(n,f) for q=1,n do R.advance(1/30) RS.RenderStepped:Fire(1/30) if f then f(q) end end end
local x,z=me.CFrame.X,me.CFrame.Z local function eye() return CF.lookAt(V.new(x,46,z+28),V.new(x,0,z)) end
run(40) assert(#F:GetChildren()==0,"до доставки пусто")
local trips,most,tall=#Level.routes,0,0
for trip=1,trips do
 me:SetAttribute("Empty",false) run(16) me:SetAttribute("Empty",true) local seen=0
 run(math.ceil((G.LONG+G.SPLASH)*30)+8,function(q) local n=0 for _,m in F:GetChildren() do if m.Name=="Giant" then for _,p in m:GetChildren() do n+=1 assert(p.Anchored and not p.CanCollide and not p.CastShadow) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end if math.abs(p.CFrame.X-x)<4 then seen+=1 tall=math.max(tall,p.CFrame.Y) end end else n+=1 end end most=math.max(most,n)
  if (trip==1 or trip==trips or trip==math.floor(trips*0.6)) and (q==20 or q==29) then look("t"..trip.."_"..q,eye(),x,z) end end)
 assert(seen>20,"гигант не пролетел над машиной, поездка "..trip) assert(#F:GetChildren()==0,"после прыжка осталось "..#F:GetChildren())
 local e=R.Instance.new("Part") e.Name="Robot" e.CFrame=CF.new(0,-60,0) e.Size=V.new(1,1,1) e:SetAttribute("Echo",true) e.Parent=W
end
assert(tall>16,"маленький: "..tall) me:SetAttribute("Empty",false) run(5) me:SetAttribute("Empty",true) run(15) W:SetAttribute("Menu",true) run(3) assert(not R.workspace:FindFirstChild("Giants")) W:SetAttribute("Menu",nil) run(20) assert(#R.workspace.Giants:GetChildren()==0,"прыгает после меню")
print("GIANTS DONE","прыжков",trips,"деталей",most,string.format("высота %.0f",tall))
