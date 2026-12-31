-- Посылки, открытки, стрелка и чек на вид. Запускает run.py parcel.
local look=PARCELLOOK or function() end local V,CF=R.Vector3,R.CFrame local W=R.workspace.EchoCouriersWorld local Level=R.require(Shared.Level) local Show=R.require(Shared.ParcelShow)
W:SetAttribute("Menu",nil) for q=1,60 do boot_frame(1/30) end
local F=R.workspace:FindFirstChild("ParcelLife") assert(F,"нет папки")
local me for _,c in W:GetChildren() do if c.Name=="Robot" and not c:GetAttribute("Echo") then me=c end end
local function count(name) local n=0 for _,c in F:GetChildren() do if c.Name==name then n+=1 end end return n end
local function finite() local n=0 for _,p in F:GetDescendants() do if p.Size and p.CFrame then n+=1 assert(p.Anchored and not p.CanCollide) for _,v in p.CFrame.c do assert(v==v and math.abs(v)<3000,"не число") end end end return n end
me:SetAttribute("Rider","x") for q=1,30 do boot_frame(1/30) end -- персонаж за рулём: значит, есть тележка с посылкой
local cart=W:FindFirstChild("SkinCar")~=nil assert(count("Pack")==(if cart then 2 else 1),"коробок "..count("Pack")) assert(cart or Level.id=="dock","нет тележки") -- на «Доке» первым едет сам робот-курьер assert(count("Ornament")==4,"украшений "..count("Ornament")) local full=finite()
local c=me.CFrame.Position look("cart",CF.lookAt(V.new(c.X+3,9,c.Z+11),V.new(c.X,2,c.Z)),c.X,c.Z) look("arrow",CF.lookAt(V.new(c.X,45,c.Z+26),V.new(c.X,1,c.Z)),c.X,c.Z)
local r=Level.routes[1] look("goal",CF.lookAt(V.new(r.gx+4,12,r.gz+15),V.new(r.gx,4,r.gz)),r.gx,r.gz)
-- коробка едет вместе с тележкой и пропадает, когда посылку отдали
if cart then local pack for _,m in F:GetChildren() do if m.Name=="Pack" and (m:FindFirstChildWhichIsA("BasePart").CFrame.Position-c).Magnitude<8 then pack=m end end assert(pack,"в багажнике нет упаковки")
me:SetAttribute("Empty",true) for q=1,3 do boot_frame(1/30) end assert(not pack.Parent,"коробка осталась") me:SetAttribute("Empty",false) for q=1,3 do boot_frame(1/30) end assert(pack.Parent,"коробка не вернулась") end
-- открытка рядом
local PV=R.require(client.PostcardView) local PD=R.require(client.PetData) PD.view=PD.view or {} PD.view.cards=PD.view.cards or {} PV.show(W,true) PV.show(W)
local spot for _,m in W:GetChildren() do if m.Name=="Postcard" then spot=m end end assert(spot,"нет открытки") local home=me.CFrame
local RS=R.service("RunService") local at for q=1,30 do PV.update(1/30,999,999,false) at=spot:FindFirstChildWhichIsA("BasePart").CFrame.Position me.CFrame=CF.new(at.X+5,1.5,at.Z) R.advance(1/30) RS.RenderStepped:Fire(1/30) end
assert(count("Halo")==3,"ореолов "..count("Halo")) assert(count("Glitter")>=3,"блёсток "..count("Glitter")) finite() look("card",CF.lookAt(V.new(at.X,13,at.Z+13),V.new(at.X,1.5,at.Z)),at.X,at.Z) me.CFrame=home
-- листок и чек
PV.put(Level.id,2) PV.read(true,false) for q=1,5 do boot_frame(1/30) end
local paper=R.playerGui.PostcardUi.Paper local card=paper:FindFirstChild("MapPicture") assert(card,"нет рисунка карты") local bits=#card:GetDescendants() assert(bits>10 and card:FindFirstChild("Cross",true)) PV.read(false,true)
local bill=R.playerGui.ReceiptUi.Receipt bill.Visible=true for _,l in bill:GetChildren() do if l.ClassName=="TextLabel" then l.Text="Трюки: 12345" end end
RS.RenderStepped:Fire(0.02) local hidden=0 for _,l in bill:GetChildren() do if l.ClassName=="TextLabel" and l.MaxVisibleGraphemes==0 then hidden+=1 end end assert(hidden>=4,"чек не печатается "..hidden)
for q=1,60 do R.advance(1/30) RS.RenderStepped:Fire(1/30) end for _,l in bill:GetChildren() do if l.ClassName=="TextLabel" then assert(l.MaxVisibleGraphemes==-1,"буквы спрятаны") end end assert(bill.Seal.Visible) bill.Visible=false
print("PARCEL DONE","деталей",full,"рисунок карты",bits)
