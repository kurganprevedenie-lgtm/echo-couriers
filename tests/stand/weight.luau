-- Считает детали и тени карты.
local n={part=0,shadow=0,small=0,glass=0,light=0,ls=0,emit=0} local by={}
for _,o in R.workspace:GetDescendants() do local c=o.ClassName if c=="Part" or c=="WedgePart" or c=="MeshPart" then n.part+=1 local v=o.Size local big=math.max(v.X,v.Y,v.Z) if o.CastShadow~=false then n.shadow+=1 if big<1.2 then n.small+=1 end local f=o while f.Parent and f.Parent~=R.workspace and f.Parent.Parent~=R.workspace do f=f.Parent end by[f.Name]=(by[f.Name] or 0)+1 end if (o.Transparency or 0)>.01 and o.Transparency<1 then n.glass+=1 end elseif c:find("Light$") then n.light+=1 if o.Shadows then n.ls+=1 end elseif c=="ParticleEmitter" then n.emit+=1 end end
local a={} for k,v in by do table.insert(a,{k,v}) end table.sort(a,function(x,y) return x[2]>y[2] end) local t="" for i=1,math.min(4,#a) do t..=a[i][1].."="..a[i][2].." " end
print("WEIGHT",R.pick,"part",n.part,"shadow",n.shadow,"small",n.small,"glass",n.glass,"light",n.light,"ls",n.ls,"emit",n.emit,"|",t)
