-- Вес карты: сколько деталей, прозрачных, света и сколько деталей двигается за кадр. Пределы в src/shared/Budget.luau. Запускает run.py weight.
local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level)
W:SetAttribute("Menu",nil) for q=1,150 do boot_frame(1/30) end
-- едем: камера близко, как в обычной игре
R.require(Shared.Config).Battery=900 R.keys.W=true local uis=R.service("UserInputService") uis.InputBegan:Fire({KeyCode=R.Enum.KeyCode.W,UserInputType=R.Enum.UserInputType.Keyboard},false) for q=1,120 do boot_frame(1/60) end
local n={part=0,shadow=0,glass=0,light=0,emit=0} local by,was={},{}
local function top(o) local f=o while f.Parent and f.Parent~=R.workspace and f.Parent~=W do f=f.Parent end return f.Name end
for _,o in R.workspace:GetDescendants() do local c=o.ClassName
 if c=="Part" or c=="WedgePart" or c=="MeshPart" then n.part+=1 if o.CastShadow~=false then n.shadow+=1 end if (o.Transparency or 0)>0.02 and o.Transparency<1 then n.glass+=1 end local t=top(o) by[t]=by[t] or {0,0} by[t][1]+=1 was[o]={o.CFrame,t}
 elseif c=="PointLight" or c=="SpotLight" or c=="SurfaceLight" then n.light+=1 elseif c=="ParticleEmitter" and o.Enabled~=false then n.emit+=1 end end
local moved=0 for q=1,10 do boot_frame(1/60) for o,w in was do local a,b=w[1],o.CFrame if a~=b then local same=true for i=1,12 do if math.abs(a.c[i]-b.c[i])>1e-6 then same=false break end end if not same then moved+=1 by[w[2]][2]+=1 end w[1]=b end end end
local a={} for k,v in by do table.insert(a,{k,v[1],v[2]/10}) end table.sort(a,function(x,y) return x[3]*3+x[2]>y[3]*3+y[2] end) local t="" for i=1,math.min(tonumber(WTOP or 9),#a) do t..=string.format("%s=%d/%d ",a[i][1],a[i][2],a[i][3]) end
-- укладывается ли карта в предел
local Budget=R.require(Shared.Budget) local parts={} for k,v in by do parts[k]=v[1] end n.moved=moved/10
local over=Budget.over(n,parts) assert(#over==0,Level.id..": карта тяжелее предела: "..table.concat(over,"; "))
-- слабый телефон: света, частиц и прозрачных остаётся не больше, чем в Budget.WEAK, потом всё возвращается
local function lit() local a,b,c=0,0,0 for _,o in R.workspace:GetDescendants() do local k=o.ClassName if k:find("Light$") and k~="Highlight" and o.Enabled~=false then a+=1 elseif k=="ParticleEmitter" and o.Enabled~=false then b+=1 elseif (o.LocalTransparencyModifier or 0)>0 then c+=1 end end return a,b,c end
local a0,b0=lit() for q=1,190 do boot_frame(1/20) end local a1,b1,c1=lit() assert(a1<=math.max(a0,1) and a1<=Budget.WEAK.light+4,"света на слабом "..a1) assert(b1<=Budget.WEAK.emit+8,"частиц на слабом "..b1)
for q=1,60*24 do R.advance(1/60) R.service("RunService").RenderStepped:Fire(1/60) end local _,_,c2=lit() assert(c2==0,"прозрачные не вернулись "..c2)
print("WEIGHT DONE",Level.id,"cam",math.floor(R.workspace.CurrentCamera.CFrame.Position.Y),"part",n.part,"moved",moved/10,"shadow",n.shadow,"glass",n.glass,"light",n.light,"emit",n.emit,"на слабом: свет",a0.."->"..a1,"частицы",b0.."->"..b1,"спрятано прозрачных",c1,"|",t)
