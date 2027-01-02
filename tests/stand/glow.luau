-- Волна света после доставки. Запускает run.py glow. На картах без волны ничего не меняется.
local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local G=R.require(Shared.GlowWave) local RS=R.service("RunService")
W:SetAttribute("Menu",nil) for q=1,120 do boot_frame(1/30) end
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local name=G.maps[Level.id] local F=name and R.workspace:FindFirstChild(name) local list,own={},{}
if F then for _,d in F:GetDescendants() do if d.CFrame and d.Size and (d.Material==R.Enum.Material.Neon or G.gems[Level.id] and d.Material==R.Enum.Material.SmoothPlastic) and d.Transparency<0.4 then local p,q=d.Position,me.Position if (p.X-q.X)^2+(p.Z-q.Z)^2<G.REACH^2 then table.insert(list,d) own[d]=d.Color end end end end
local function changed() local n=0 for _,d in list do if d.Color~=own[d] then n+=1 end end return n end
local function run(n) for q=1,n do R.advance(1/30) RS.RenderStepped:Fire(1/30) end end
if not F then me:SetAttribute("Empty",true) run(30) print("GLOW DONE","волны нет") return end
assert(#list>20,"светящихся мало "..#list) run(30) local still=changed()
me:SetAttribute("Empty",true) local most=0 for q=1,10 do run(4) local n=changed() if n>most then most=n if GLOWLOOK then GLOWLOOK(me.Position) end end end
assert(most>still+5,"волны не видно "..most.." "..still) run(120) local rest=changed() assert(rest<=still+12,"не вернули цвет: "..rest.." было "..still)
print("GLOW DONE","светящихся",#list,"в волне",most,"после",rest,"сами меняются",still)
