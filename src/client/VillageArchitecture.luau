-- Уникальные оригинальные объекты деревни. Вся геометрия внутри своих площадок LevelVillage.
-- Никаких Toolbox/mesh ID: модели можно редактировать, раскрашивать и экспортировать в Studio.
local Architecture = {}
local C = Color3.fromRGB
local WOOD, PLANK, METAL = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Metal
local STONE, BRICK, GRASS = Enum.Material.Cobblestone, Enum.Material.Brick, Enum.Material.Grass
local SMOOTH, GLASS = Enum.Material.SmoothPlastic, Enum.Material.Glass
local dark = C(83,54,34)
local cream = C(242,218,169)
local rust = C(159,91,52)

local function builder(parent, wall, title)
	local model = Instance.new("Model")
	model.Name = title
	model.Parent = parent
	local origin = CFrame.new(wall.x,0,wall.z) * CFrame.Angles(0,if wall.z < 0 then math.pi else 0,0)
	local function block(name,x,y,z,w,h,d,tint,material,rot,shape)
		local p = Instance.new("Part")
		p.Name, p.Size = name, Vector3.new(w,h,d)
		p.CFrame = origin * CFrame.new(x,y,z) * (rot or CFrame.identity)
		p.Color, p.Material = tint, material or PLANK
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true,false,false,false
		if shape then p.Shape = shape end
		p.Parent = model
		return p
	end
	local function cylinder(name,x,y,z,h,r,tint,material,rot)
		local orientation = if rot == nil or rot == true then CFrame.Angles(0,0,math.pi/2) elseif rot == false then CFrame.identity else rot
		return block(name,x,y,z,h,r*2,r*2,tint,material,orientation,Enum.PartType.Cylinder)
	end
	local function ball(name,x,y,z,w,h,d,tint,material)
		return block(name,x,y,z,w,h,d,tint,material,nil,Enum.PartType.Ball)
	end
	local function sign(name,x,y,z,w,h,caption,bg,fg)
		local board = block(name,x,y,z,w,h,.22,bg,PLANK)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(500,180)
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1,1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = fg
		label.Text = caption
		label.Parent = gui
	end
	-- Коллизия двора совпадает с внешней оградой, чтобы не было невидимых стен.
	if wall.kind=="farm" or wall.kind=="barn" or wall.kind=="house" or wall.kind=="shop" or wall.kind=="mill" or wall.kind=="orchard" then
		local w,d=wall.w,wall.d
		for _,side in {-1,1} do
			block("Низкая ограда",0,.52,side*(d/2-.15),w,.38,.24,C(126,95,59),WOOD)
			block("Низкая ограда",side*(w/2-.15),.52,0,.24,.38,d,C(126,95,59),WOOD)
			for x=-w/2+.2,w/2-.15,4 do block("Колышек",x,.53,side*(d/2-.15),.25,1.06,.25,dark,WOOD) end
			for z=-d/2+.2,d/2-.15,4 do block("Колышек",side*(w/2-.15),.53,z,.25,1.06,.25,dark,WOOD) end
		end
	end
	return model,block,cylinder,ball,sign
end
local function foundation(block,x,z,w,d)
	block("Каменный цоколь",x,.35,z,w,.7,d,C(118,116,103),STONE)
end
local function roof(block,x,z,w,d,h,rise,tint)
	local run = w/2
	local slope = math.atan(rise/run)
	local len = math.sqrt(run*run+rise*rise)
	for _,side in {-1,1} do
		block("Скат крыши",x+side*run/2,h+rise/2,z,len,.55,d,tint,PLANK,CFrame.Angles(0,0,-side*slope))
		-- Дранка: чередование оттенков и ступенчатых рёбер.
		for i=0,3 do
			local fraction=(i+.5)/4
			local ll=len/4+.07
			local roofX=x+side*run*fraction
			local roofY=h+rise*(1-fraction)+.32
			for zz=-d/2+.65,d/2-.55,1.9 do
				local variation=(math.floor(zz*3+i*9)%5)*.025
				block("Дранка",roofX,roofY,z+zz,ll,.10,1.80,tint:Lerp(cream,variation),WOOD,CFrame.Angles(0,0,-side*slope))
			end
		end
		for zz in {-d/2+.12,d/2-.12} do
			block("Резная торцевая доска",x+side*run/2,h+rise/2+.20,z+zz,len+.2,.39,.42,tint:Lerp(dark,.28),WOOD,CFrame.Angles(0,0,-side*slope))
		end
	end
	block("Конёк",x,h+rise+.27,z,.61,.53,d+.4,tint:Lerp(dark,.25),WOOD)
	-- Доски фронтона и фигурная рама под коньком.
	for zz=-1,1,2 do
		for i=1,7 do
			local y=h+rise*(i-.5)/7
			block("Фронтон",x,y,z+zz*d/2-.14*zz,math.max(.3,w*(1-(i-.5)/7)),rise/7+.03,.23,tint:Lerp(cream,.25),PLANK)
		end
		block("Балка фронтона",x,h+.12,z+zz*d/2,w,.26,.28,tint:Lerp(dark,.32),WOOD)
		block("Стойка фронтона",x,h+rise*.45,z+zz*d/2,.24,rise*.83,.31,tint:Lerp(dark,.32),WOOD)
	end
end
-- Ломаная высокая крыша амбара (не типовой силуэт избы).
local function gambrel(block,x,z,w,d,h,tint)
	local half=w/2
	for _,side in {-1,1} do
		local points={{0,h+5.3},{half*.55,h+3.7},{half,h}}
		for i=1,2 do
			local a,b=points[i],points[i+1];local dx,dy=b[1]-a[1],b[2]-a[2]
			local slope=math.atan(dy/dx)
			local length=math.sqrt(dx^2+dy^2)
			block("Ломаный скат",x+side*(a[1]+b[1])/2,(a[2]+b[2])/2,z,length+.12,.58,d,tint,METAL,CFrame.Angles(0,0,side*slope))
			for zz=-d/2+.7,d/2-.5,1.7 do
				block("Ребро фальца",x+side*(a[1]+b[1])/2,(a[2]+b[2])/2+.35,z+zz,length,.16,.12,tint:Lerp(dark,.30),METAL,CFrame.Angles(0,0,side*slope))
			end
		end
	end
	for zz=-1,1,2 do
		for i=1,10 do
			local y=h+i*.51
			local halfWidth=if y<h+3.7 then half*(1-.45*(y-h)/3.7) else half*.55*(1-(y-h-3.7)/1.6)
			block("Высокий фронтон",x,y,z+zz*(d/2-.1),math.max(.3,halfWidth*2),.53,.28,C(167,90,60),PLANK)
		end
	end
	block("Конёк амбара",x,h+5.47,z,.53,.42,d+.3,tint:Lerp(dark,.25),METAL)
end
local function sideWindow(block,x,z,y,trim)
	-- Видимые окна на боковых фасадах, а не одноразовый парадный фасад.
	block("Боковой наличник",x,y,z,.24,2.47,2.84,trim,PLANK)
	block("Боковое стекло",x+math.sign(x)*.16,y,z,.14,1.95,2.34,C(89,151,179),GLASS)
	block("Переплёт бок",x+math.sign(x)*.25,y,z,.12,1.95,.15,trim,WOOD)
	block("Переплёт бок",x+math.sign(x)*.25,y,z,.12,.15,2.34,trim,WOOD)
end
local function window(block,x,y,z,w,h,trim)
	block("Наличник",x,y,z,w+.5,h+.5,.28,trim,PLANK)
	block("Стекло",x,y,z-.18,w,h,.13,C(122,184,198),GLASS)
	block("Переплёт X",x,y,z-.26,.13,h,.12,trim,WOOD)
	block("Переплёт Y",x,y,z-.26,w,.13,.12,trim,WOOD)
	block("Подоконник",x,y-h/2-.22,z-.28,w+.75,.17,.5,trim,WOOD)
	for _,s in {-1,1} do
		block("Ставня",x+s*(w/2+.32),y,z-.1,.4,h+.32,.25,trim:Lerp(dark,.23),PLANK)
	end
end
local function door(block,x,z,w,h,tint)
	block("Дверная рама",x,h/2+.4,z,w+.42,h+.2,.35,dark,WOOD)
	block("Дверь",x,h/2+.4,z-.23,w,h,.2,tint,PLANK)
	block("Ручка",x+w*.32,h*.52,z-.4,.27,.16,.16,C(189,155,77),METAL)
end
local function steps(block,x,z,width)
	for i=1,3 do
		block("Ступень",x,.11*i,z-.6*(4-i),width,.22*i,.75,C(128,96,60),PLANK)
	end
end
local function porch(block,x,z,width,height,depth,tint)
	block("Крыльцо",x,.4,z-depth/2,width,.55,depth,tint,PLANK)
	for _,s in {-1,1} do
		block("Стойка",x+s*(width/2-.3),height/2+.5,z-depth+.3,.34,height,.34,dark,WOOD)
		block("Перила",x+s*(width/2-.3),1.65,z-depth/2,.25,.18,depth,dark,WOOD)
	end
	block("Навес",x,height+.55,z-depth/2,width+.4,.38,depth+.2,tint,PLANK,CFrame.Angles(math.rad(-9),0,0))
	steps(block,x,z-depth,width*.55)
end
local function crate(block,x,z,scale,tint)
	block("Ящик",x,scale*.5,z,scale,scale,scale,tint,WOOD)
	for _,s in {-1,1} do
		block("Планка ящика",x+s*scale*.38,scale*.5,z-scale*.51,.16,scale,.12,cream,WOOD)
	end
end
local function milkCan(cylinder, x,z)
	cylinder("Бидон",x,.8,z,1.6,.6,C(158,164,160),METAL)
	cylinder("Крышка",x,1.66,z,.18,.7,C(184,188,186),METAL)
	cylinder("Ручка бидона",x,1.93,z,.72,.08,dark,METAL,CFrame.identity)
end
local function tractor(block,cylinder,x,z)
	-- Маленький припаркованный трактор во дворе: лонжерон, двигатель, фары, выхлоп и большие задние колёса.
	block("Рама трактора",x,.7,z,2.7,.5,4.6,dark,METAL)
	block("Мотор",x,1.34,z-1.1,1.85,1.2,2.4,C(121,144,64),METAL)
	block("Капот",x,2.02,z-1.1,1.98,.26,2.45,C(148,164,73),METAL)
	block("Сиденье",x,1.75,z+.8,1.15,.25,1.03,dark,SMOOTH)
	block("Спинка",x,2.17,z+1.27,1.15,.8,.2,dark,SMOOTH)
	block("Труба",x+.65,2.7,z-1.4,.22,1.4,.22,C(63,65,59),METAL)
	for _,s in {-1,1} do
		for _,v in {{-.95,.7},{1.15,1.0}} do
			local zz,rad=v[1],v[2]
			cylinder("Шина",x+s*1.36,rad,z+zz,.58,rad,C(35,32,29),SMOOTH,CFrame.identity)
			cylinder("Ступица",x+s*1.69,rad,z+zz,.12,rad*.47,C(174,134,66),METAL,CFrame.identity)
		end
		block("Фара",x+s*.58,1.57,z-2.34,.5,.35,.1,cream,GLASS)
	end
end
local function chicken(block,ball,x,z,white)
	ball("Курица",x,.55,z,1,.85,1.1,white,SMOOTH)
	ball("Голова курицы",x,.97,z-.42,.55,.61,.56,white,SMOOTH)
	block("Гребень",x,1.32,z-.42,.12,.24,.27,C(181,56,44),SMOOTH)
	block("Клюв",x,.95,z-.76,.24,.17,.32,C(227,175,69),SMOOTH)
	for _,s in {-1,1} do block("Лапка",x+s*.18,.14,z,.1,.28,.13,C(227,175,69),SMOOTH) end
end
local function tree(block,ball,x,z,seed)
	local height=3.3+(seed%3)*.3
	block("Ствол",x,height/2,z,.72,height,.72,C(111,78,44),WOOD)
	ball("Крона",x,height+1.1,z,4.1,4,4.1,C(73+seed%4*5,119+seed%3*5,51),GRASS)
	ball("Верх кроны",x-.7,height+2.3,z+.5,2.5,2.7,2.5,C(109,145,60),GRASS)
	for i=1,4 do
		local a=i*math.pi/2+seed*.2
		ball("Яблоко",x+math.cos(a)*2.05,height+1.05+((i%2)*.5),z+math.sin(a)*2.05,.52,.52,.52,C(190,73,48),SMOOTH)
	end
end

function Architecture.build(parent,wall)
	local kind,w,d=wall.kind,wall.w,wall.d
	if kind=="farm" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"01 · Ферма Михалыча")
		local bw,bd=w*.66,d*.55
		local x,z=-w*.08,d*.13
		foundation(block,x,z,bw,bd)
		block("Сруб",x,3.45,z,bw,6.1,bd,C(181,120,67),WOOD)
		for yy=1.0,6.2,.62 do
			block("Бревно",x,yy,z-bd/2-.06,bw,.24,.24,C(117,80,44),WOOD)
			for _,s in {-1,1} do
				cylinder("Торец бревна",x+s*(bw/2-.12),yy,z-bd/2-.14,.26,.27,C(189,147,87),WOOD,CFrame.Angles(0,math.pi/2,0))
			end
		end
		roof(block,x,z,bw+.6,bd+.7,6.5,3.3,C(158,69,43))
		window(block,x-bw*.27,3.75,z-bd/2-.2,2.7,2.4,cream)
		window(block,x+bw*.23,3.75,z-bd/2-.2,2.7,2.4,cream)
		door(block,x,z-bd/2-.18,2.2,3.4,C(96,109,71))
		porch(block,x,z-bd/2,5.2,4.0,3.2,C(145,105,63))
		block("Печная труба",x+bw*.28,8.3,z+.8,1.32,3.5,1.3,C(151,78,60),BRICK)
		sign("Вывеска фермы",x,5.45,z-bd/2-.28,8,1.14,"МОЛОЧНАЯ ФЕРМА",C(83,58,38),cream)
		-- Отдельный пристрой для инструментов, не повторяет основную избу.
		local ax,az=w*.34,d*.30
		block("Пристрой-сарай",ax,1.9,az,6.0,3.8,6.4,C(112,92,61),PLANK)
		block("Односкатная крыша",ax,4.11,az,6.6,.40,6.9,C(102,111,90),METAL,CFrame.Angles(math.rad(10),0,0))
		door(block,ax,az-3.2,2.3,2.8,C(105,76,47))
		for _,side in {-1,1} do
			sideWindow(block,x+side*bw/2,z,3.4,cream)
			for yy=1.2,5.8,.7 do
				block("Бревно на боку",x+side*(bw/2+.06),yy,z,.20,.15,bd,C(126,87,47),WOOD)
			end
		end
		-- Наличники с деревянным ромбом и вырезанным верхом.
		for _,xx in {x-bw*.27,x+bw*.23} do
			block("Резной карниз",xx,5.17,z-bd/2-.40,3.55,.23,.46,cream,WOOD)
			block("Узор",xx,5.34,z-bd/2-.40,.39,.39,.20,cream,WOOD,CFrame.Angles(0,0,math.rad(45)))
		end
		milkCan(cylinder,w*.37,-d*.2)
		milkCan(cylinder,w*.37,-d*.08)
		tractor(block,cylinder,w*.34,-d*.02)
		chicken(block,ball,-w*.34,-d*.32,cream)
		chicken(block,ball,-w*.39,-d*.18,C(173,98,52))
		crate(block,w*.36,-d*.34,1.5,C(139,98,61))
		return model
	elseif kind=="barn" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"02 · Старый амбар")
		local bw,bd=w*.76,d*.62
		local z=d*.12
		foundation(block,0,z,bw,bd)
		block("Каркас амбара",0,4.5,z,bw,8.3,bd,C(190,76,48),PLANK)
		for x=-bw/2+.6,bw/2-.5,1.25 do
			block("Вертикальная доска",x,4.55,z-bd/2-.08,.12,8.0,.16,C(109,53,37),WOOD)
		end
		gambrel(block,0,z,bw+.6,bd+.6,8.65,C(76,87,87))
		for _,s in {-1,1} do
			block("Створка ворот",s*1.9,3.0,z-bd/2-.22,3.7,5.0,.45,C(118,74,45),PLANK)
			block("Поперечина",s*1.9,3,z-bd/2-.48,3.55,.24,.15,cream,WOOD,CFrame.Angles(0,0,s*math.rad(50)))
			block("Петля",s*3.52,1.6,z-bd/2-.5,.18,.4,.28,dark,METAL)
		end
		window(block,-bw*.32,5.6,z-bd/2-.2,2.2,2.0,cream)
		window(block,bw*.32,5.6,z-bd/2-.2,2.2,2.0,cream)
		block("Чердачный подъёмник",0,9.2,z-bd/2-.48,.48,.48,1.5,dark,WOOD)
		sign("Номер амбара",0,7.2,z-bd/2-.24,7.8,1.25,"АМБАР № 7",dark,cream)
		for i=1,3 do
			cylinder("Рулон сена",-w*.35+(i-1)*1.7,1.1,-d*.36,1.55,1.1,C(211,168,68),GRASS,CFrame.Angles(0,math.pi/2,0))
		end
		crate(block,w*.34,-d*.30,2.1,C(143,99,59))
		crate(block,w*.24,-d*.35,1.4,C(126,91,53))
		window(block,0,10.1,z-bd/2-.21,3.1,2.2,cream)
		block("Балкон сеновала",0,8.8,z-bd/2-.73,4.15,.28,1.42,C(143,99,58),PLANK)
		for _,side in {-1,1} do
			block("Диагональ ворот",side*1.9,3,z-bd/2-.50,3.55,.24,.15,cream,WOOD,CFrame.Angles(0,0,-side*math.rad(50)))
			sideWindow(block,side*bw/2,z,5.2,cream)
			block("Угол амбара",side*(bw/2-.18),4.5,z-bd/2-.2,.42,8.2,.37,cream,WOOD)
		end
		for i=0,2 do block("Дрова",w*.36,1.0+i*.4,z-2,.75,.44,2.55,C(127+i*8,83+i*4,45),WOOD) end
		-- Лестница к сеновалу.
		for _,s in {-1,1} do block("Лестница стойка",bw*.34+s*.55,3.5,z-bd/2-.95,.19,6.8,.22,cream,WOOD) end
		for yy=.6,6.5,.55 do block("Ступень лестницы",bw*.34,yy,z-bd/2-.95,1.08,.15,.25,cream,WOOD) end
		return model
	elseif kind=="house" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"03 · Деревенская почта")
		local bw,bd=w*.72,d*.55
		local z=d*.12
		foundation(block,0,z,bw,bd)
		block("Голубой сруб",0,3.5,z,bw,6.3,bd,C(63,139,166),PLANK)
		roof(block,0,z,bw+.7,bd+.7,6.7,3.3,C(53,103,110))
		for _,s in {-1,1} do
			window(block,s*bw*.3,3.8,z-bd/2-.17,3.1,2.6,cream)
			block("Угол сруба",s*(bw/2-.2),3.4,z-bd/2-.05,.45,6.3,.43,cream,WOOD)
		end
		door(block,0,z-bd/2-.2,2.5,3.5,C(67,104,129))
		porch(block,0,z-bd/2,6.2,4.4,3.0,C(90,130,137))
		sign("Почтовая вывеска",0,5.8,z-bd/2-.3,8.6,1.15,"ПОЧТА · ДОК 7",C(49,82,102),cream)
		-- Круглые часы и полицейски-синий фронтон.
		cylinder("Часы почты",0,7.7,z-bd/2-.3,.22,1.03,C(59,87,106),METAL,CFrame.Angles(0,math.pi/2,0))
		cylinder("Циферблат",0,7.7,z-bd/2-.48,.12,.84,cream,PLANK,CFrame.Angles(0,math.pi/2,0))
		block("Часовая стрелка",0,7.93,z-bd/2-.59,.12,.53,.10,dark,METAL,CFrame.Angles(0,0,math.rad(-28)))
		block("Минутная стрелка",0.14,7.71,z-bd/2-.60,.72,.10,.10,dark,METAL,CFrame.Angles(0,0,math.rad(15)))
		for _,side in {-1,1} do
			sideWindow(block,side*bw/2,z,3.5,cream)
			local xx=side*bw*.30
			block("Цветочный ящик",xx,2.25,z-bd/2-.48,3.3,.53,.76,C(151,92,54),PLANK)
			for i=-1,1 do
				ball("Листья",xx+i*.92,2.66,z-bd/2-.48,.65,.55,.55,C(72,128,63),GRASS)
				ball("Цветок",xx+i*.92,2.94,z-bd/2-.48,.32,.31,.32,C(226,111+i*14,70),SMOOTH)
			end
		end
		block("Почтовый столб",w*.38,1.1,-d*.31,.36,2.2,.36,dark,WOOD)
		block("Почтовый ящик",w*.38,2.45,-d*.31,1.8,1.65,1.2,C(49,100,157),METAL)
		block("Щель",w*.38,2.67,-d*.31-.63,1.3,.13,.1,dark,METAL)
		for i=1,3 do ball("Почтовый мешок",-w*.37,0.66+(i==3 and .62 or 0),-d*.29+(i%2)*1.0,1.1,1.3,1.08,C(184,151,101),Enum.Material.Fabric) end
		block("Лавочка",w*.33,.68,d*.34,3.6,.23,1.05,C(137,89,48),WOOD)
		for _,s in {-1,1} do block("Ножка лавочки",w*.33+s*1.3,.3,d*.34,.25,.6,.4,dark,WOOD) end
		return model
	elseif kind=="shop" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"04 · Лавка Нины")
		local bw,bd=w*.76,d*.60
		local z=d*.10
		foundation(block,0,z,bw,bd)
		block("Кирпичная лавка",0,3,z,bw,5.2,bd,C(194,121,72),BRICK)
		roof(block,0,z,bw+.4,bd+.4,5.65,2.4,C(88,125,65))
		window(block,-bw*.26,3.2,z-bd/2-.17,2.5,2.2,cream)
		window(block,bw*.27,3.2,z-bd/2-.17,2.5,2.2,cream)
		door(block,0,z-bd/2-.2,1.9,3.2,C(126,84,48))
		for i=0,9 do
			block("Полосатый тент",-bw/2+(i+.5)*bw/10,4.7,z-bd/2-1.12,bw/10,.16,2.35,if i%2==0 then C(186,67,43) else cream,Enum.Material.Fabric,CFrame.Angles(math.rad(-12),0,0))
		end
		sign("ВЫВЕСКА",0,5.33,z-bd/2-.22,7.4,1.0,"ХЛЕБ • МЁД",dark,cream)
		for _,side in {-1,1} do
			block("Кирпичный пилястр",side*(bw/2-.15),2.95,z-bd/2-.16,.41,5.1,.37,C(136,79,51),BRICK)
			sideWindow(block,side*bw/2,z,3.1,cream)
		end
		block("Лоток прилавка",0,.82,-d*.36,4.1,.25,.85,C(145,96,53),WOOD)
		for i=-1,1 do
			ball("Буxанка",i*1.10,1.1,-d*.35,.81,.56,.71,C(212,145,57),SMOOTH)
			block("Надрез буханки",i*1.10,1.35,-d*.36,.08,.08,.52,cream,WOOD)
		end
		crate(block,-w*.34,-d*.35,1.2,C(132,95,54))
		for i=1,3 do ball("Булочка",-w*.34+(i-2)*.3,1.32,-d*.35,.42,.38,.58,C(195,127,55),SMOOTH) end
		crate(block,w*.33,-d*.35,1.2,C(132,95,54))
		for i=1,3 do ball("Яблоко",w*.33+(i-2)*.29,1.35,-d*.35,.34,.34,.34,C(187,68,40),SMOOTH) end
		return model
	elseif kind=="mill" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"05 · Ветряная мельница")
		local radius=math.min(w,d)*.31
		cylinder("Каменный фундамент",0,.4,0,.8,radius+.5,C(123,120,104),STONE)
		-- Сужающееся деревянное тело башни.
		for i=0,7 do
			cylinder("Ярус башни",0,1.3+i*1.32,0,1.38,radius*(1-i*.04),if i%3==2 then C(224,201,159) else C(168-2*i,126-2*i,76-2*i),PLANK)
		end
		for i=0,7 do
			cylinder("Коническая кровля",0,11.8+i*.46,0,.52,radius*.81*(1-i*.105),C(137,70,47),PLANK)
		end
		ball("Шпиль",0,15.45,0,.75,.92,.75,C(181,142,70),METAL)
		door(block,0,-radius-.10,2.0,3.1,dark)
		window(block,-radius*.49,5.2,-radius*.87,1.9,1.8,cream)
		window(block,radius*.49,5.2,-radius*.87,1.9,1.8,cream)
		sign("Табличка мельницы",0,4.1,-radius-.25,5.8,.9,"МЕЛЬНИЦА",dark,cream)
		for i=0,7 do
			local a=i*math.pi/4
			block("Вертикальная балка мельницы",math.cos(a)*radius*.87,4.8,math.sin(a)*radius*.87,.31,8.8,.31,dark,WOOD,CFrame.Angles(0,-a,0))
		end
		cylinder("Балкон мельницы",0,7.6,0,.22,radius*1.02,C(122,85,49),WOOD,true)
		local hubZ=-radius*.72-1.0
		cylinder("Ось",0,10.3,hubZ,.9,1.05,dark,METAL,CFrame.Angles(0,math.pi/2,0))
		-- Решётчатые лопасти с холстом, характерный силуэт.
		for i=0,3 do
			local a=i*math.pi/2+math.pi/4
			local r=CFrame.Angles(0,0,a)
			local function blade(name,lx,ly,ww,hh,tint,mat)
				local pos=r:VectorToWorldSpace(Vector3.new(lx,ly,0))
				block(name,pos.X,10.3+pos.Y,hubZ-.54,ww,hh,.27,tint,mat,r)
			end
			blade("Балка крыла",0,3.9,.45,7.3,dark,WOOD)
			blade("Холст крыла",.82,4.7,1.25,5.3,cream,Enum.Material.Fabric)
			for k=1,5 do blade("Решётка крыла",.7,2.0+k*.9,1.65,.18,dark,WOOD) end
		end
		for i=1,3 do ball("Мешок муки",radius*.8,0.8,-d*.31+(i-1)*1.2,1.2,1.6,1.2,cream,Enum.Material.Fabric) end
		return model
	elseif kind=="orchard" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"06 · Яблоневый сад")
		block("Плодородная почва",0,.05,0,w,.12,d,C(118,90,55),Enum.Material.Ground)
		for i=0,3 do tree(block,ball,(i%2==0 and -1 or 1)*w*.23,(i<2 and -1 or 1)*d*.21,i) end
		crate(block,0,-d*.32,1.4,C(149,113,67))
		for i=1,5 do ball("Яблоки",((i%3)-1)*.35,1.52,-d*.32+(i//3)*.28,.43,.43,.43,C(198,76,43),SMOOTH) end
		sign("Сад",0,2.8,-d*.43,5,.8,"САД",dark,cream)
		return model
	elseif kind=="hay" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Стог сена")
		local rad=math.min(w,d)*.18
		for i=0,3 do
			local x=(i%2==0 and -1 or 1)*w*.21
			local z=(i<2 and -1 or 1)*d*.20
			cylinder("Сноп",x,rad,z,w*.35,rad,C(214,170,67),GRASS,CFrame.identity)
			for _,side in {-1,1} do cylinder("Обвязка",x+side*w*.13,rad,z,.16,rad+.035,C(157,116,50),WOOD,CFrame.identity) end
		end
		block("Неровный навес",0,rad*2.25,0,w*.56,.45,d*.49,C(205,154,60),GRASS)
		return model
	elseif kind=="field" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Огород")
		block("Вспаханная земля",0,.08,0,w,.16,d,C(112,74,43),Enum.Material.Ground)
		for x=-w/2+1.1,w/2-1.0,2.0 do
			block("Грядка",x,.22,0,1.05,.32,d-1.1,C(91,60,37),Enum.Material.Ground)
			for z=-d/2+.8,d/2-.8,1.7 do
				local height=0.65+((math.floor(x+z)%3)*.15)
				block("Стебель",x,height*.5,z,.12,height,.12,C(111,138,57),GRASS)
				ball("Лист",x-.22,height*.68,z,.48,.19,.28,C(106,151,63),GRASS)
				ball("Лист",x+.23,height*.61,z,.47,.18,.28,C(87,131,53),GRASS)
				ball("Кукуруза",x,height+.1,z,.25,.48,.24,C(233,191,72),GRASS)
			end
		end
		for _,side in {-1,1} do
			for x=-w/2+.3,w/2-.2,3.0 do block("Столб плетня",x,.8,side*(d/2-.2),.28,1.6,.32,dark,WOOD) end
			for y=.45,1.35,.39 do block("Плетень",0,y,side*(d/2-.2),w,.15,.16,C(136,97,52),WOOD) end
		end
		-- Маленькое чучело с соломенной шляпой.
		block("Чучело столб",0,1.6,0,.3,3.2,.3,dark,WOOD)
		block("Чучело руки",0,2.31,0,2.8,.25,.25,C(180,140,65),WOOD)
		block("Чучело рубаха",0,2.25,0,1.28,1.27,.47,C(117,99,88),Enum.Material.Fabric)
		ball("Чучело голова",0,3.16,0,.72,.72,.64,cream,Enum.Material.Fabric)
		cylinder("Шляпа чучела",0,3.61,0,.14,.69,C(218,172,78),GRASS,true)
		return model
	elseif kind=="well" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Колодец на перекрёстке")
		cylinder("Каменное кольцо",0,1.05,0,2.1,math.min(w,d)*.38,C(119,116,105),STONE,true)
		cylinder("Вода в колодце",0,2.12,0,.10,math.min(w,d)*.30,C(65,112,127),GLASS,true)
		for _,s in {-1,1} do block("Стойка колодца",s*2,2.3,0,.41,4.6,.43,dark,WOOD) end
		cylinder("Ворот",0,3.3,0,4.2,.3,C(124,92,49),WOOD,false)
		block("Верёвка",0,2.75,0,.09,1.1,.09,dark,Enum.Material.Fabric)
		roof(block,0,0,w*.83,d*.78,4.55,1.5,C(107,58,40))
		for _,s in {-1,1} do block("Каменная ступень",s*2.1,.35,-1.0,1.05,.7,1.05,C(128,124,108),STONE) end
		return model
	elseif kind=="tower" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Водонапорная башня")
		for _,x in {-1.9,1.9} do for _,z in {-1.9,1.9} do
			block("Каменная опора",x,.42,z,1.15,.84,1.15,C(112,113,105),STONE)
			block("Опора башни",x,4.75,z,.56,8.8,.56,C(98,74,53),WOOD)
		end end
		for _,z in {-1.9,1.9} do for _,side in {-1,1} do
			block("Диагональная распорка",0,4.4,z,.23,7.5,.23,dark,WOOD,CFrame.Angles(0,0,side*math.rad(31)))
		end end
		cylinder("Бак",0,10.35,0,3.1,3.1,C(105,135,139),METAL,true)
		for y=9,11.8,1.2 do cylinder("Кольца бака",0,y,0,.13,3.17,C(70,97,101),METAL,true) end
		cylinder("Крышка бака",0,12.0,0,.36,3.25,C(86,107,110),METAL,true)
		block("Сливная труба",1.2,4.65,0,.32,9.2,.32,C(112,126,126),METAL)
		for _,s in {-1,1} do block("Лестница",s*.48,4.7,-2.25,.15,9.0,.15,dark,METAL) end
		for y=.5,9.0,.5 do block("Ступень",0,y,-2.25,.99,.12,.16,C(143,147,141),METAL) end
		sign("Номер башни",0,10.6,-3.2,3.2,.9,"ВОДА",C(63,86,84),cream)
		return model
	elseif kind=="busstop" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Сельская остановка")
		block("Площадка остановки",0,.15,0,w*.85,.3,d*.80,C(130,128,115),STONE)
		for _,z in {-d*.33,d*.33} do block("Стойка остановки",-w*.25,2.0,z,.38,4,.38,C(66,94,86),METAL) end
		block("Старая крыша",0,4.1,0,w*.82,.3,d*.78,C(79,112,104),METAL,CFrame.Angles(0,0,math.rad(7)))
		block("Задняя стенка",w*.28,2.0,0,.2,3.4,d*.73,C(128,142,124),METAL)
		block("Скамья",w*.10,1.05,0,1.0,.22,d*.55,C(146,102,58),WOOD)
		block("Столб расписания",-w*.3,2.1,-d*.38,.24,4.2,.24,C(123,119,105),METAL)
		sign("Остановка",0,3.55,-d*.38,4.8,.9,"ОСТАНОВКА",C(54,89,102),cream)
		return model
	elseif kind=="fence" then
		local model,block,cylinder,ball,sign=builder(parent,wall,"Сломанная ограда")
		for z=-d*.44,d*.45,2.5 do
			block("Столб",0,1.68,z,.5,3.35,.52,C(113,79,43),WOOD,CFrame.Angles(0,0,math.rad((z%3-1.5)*3)))
			block("Штакетник",-.4,1.15,z+1.0,.24,2.15,.45,C(148,112,73),PLANK,CFrame.Angles(math.rad((z%5-2.5)*3),0,0))
		end
		for _,y in {1.0,2.1} do block("Перекладина",0,y,0,.34,.23,d,C(101,70,43),WOOD) end
		for z=-d*.32,d*.32,3.3 do ball("Камень",w*.3,.63,z,w*.4,1.35,2.1,C(104,106,91),STONE) end
		return model
	end
	return nil
end
return Architecture
