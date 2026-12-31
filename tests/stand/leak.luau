-- Утечки: меняем карты по кругу и смотрим, не копятся ли детали и подписки. Запускает run.py leak.
local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) W:SetAttribute("Menu",nil)
local pair={Level.id,Level.id=="garden" and "village" or "garden"}
local function visit(id) Level.select(id) W:SetAttribute("Level",id) for q=1,110 do boot_frame(1/30) end end
local function top() local by={} for _,f in R.workspace:GetChildren() do by[f.Name]=(by[f.Name] or 0)+#f:GetDescendants() end for _,f in W:GetChildren() do local k="мир."..f.Name by[k]=(by[k] or 0)+1+#f:GetDescendants() end return by end
visit(pair[2]) visit(pair[1]) visit(pair[2]) visit(pair[1]) local a=top() collectgarbage() local ka=gcinfo()
for q=1,3 do visit(pair[2]) visit(pair[1]) end local b=top() collectgarbage() local kb=gcinfo()
local bad={} for k,v in b do local w=a[k] or 0 if v>w*1.25+40 then table.insert(bad,k..": "..w.." -> "..v) end end
assert(#bad==0,"копятся: "..table.concat(bad,", ")) assert(kb<ka*1.12+1500,"память растёт: "..ka.." -> "..kb)
print("LEAK DONE",Level.id,"память КБ",ka,"->",kb)
