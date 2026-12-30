-- Декор окружения уровня 4. Все объекты декоративные: LevelVillage и Driving не меняются.
-- Высокие предметы только в существующих дворах, в воде или за границей карты.
local Details = {}
local C = Color3.fromRGB
local WOOD, PLANK, GRASS, STONE = Enum.Material.Wood,Enum.Material.WoodPlanks,Enum.Material.Grass,Enum.Material.Cobblestone
local GROUND, SMOOTH, METAL = Enum.Material.Ground,Enum.Material.SmoothPlastic,Enum.Material.Metal
local seed=413
local function rand(a,b)
	seed=(seed*48271)%2147483647
	return a+(b-a)*(seed/2147483647)
end
function Details.build(parent,level)
	if level.id~="village" then return nil end
	seed=413
	local old=parent:FindFirstChild("VillageDetails")
	if old then old:Destroy() end
	local folder=Instance.new("Folder")
	folder.Name="VillageDetails"
	folder.Parent=parent
	local function part(name,x,y,z,w,h,d,tint,mat,rotation,shape)
		local p=Instance.new("Part")
		p.Name=name
		p.Size=Vector3.new(w,h,d)
		p.CFrame=CFrame.new(x,y,z)*(rotation or CFrame.identity)
		p.Color,p.Material=tint,mat or SMOOTH
		p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
		if shape then p.Shape=shape end
		p.Parent=folder
		return p
	end
	local function box(name,x,y,z,w,h,d,tint,mat,rot)
		return part(name,x,y,z,w,h,d,tint,mat,rot,nil)
	end
	local function ball(name,x,y,z,w,h,d,tint,mat)
		return part(name,x,y,z,w,h,d,tint,mat,nil,Enum.PartType.Ball)
	end
	local function disk(name,x,y,z,rx,rz,tint,mat)
		return part(name,x,y,z,.055,rx*2,rz*2,tint,mat,CFrame.Angles(0,0,math.pi/2),Enum.PartType.Cylinder)
	end
	local function cylinder(name,x,y,z,len,r,tint,mat,rot)
		return part(name,x,y,z,len,r*2,r*2,tint,mat,rot or CFrame.Angles(0,0,math.pi/2),Enum.PartType.Cylinder)
	end
	local function safeGrass(x,z,r)
		if level.blocked(x,z,r or 1) or level.terrainAt(x,z)~="grass" then return false end
		for _,route in level.routes do
			if (x-route.sx)^2+(z-route.sz)^2<49 or (x-route.gx)^2+(z-route.gz)^2<49 or (x-route.cx)^2+(z-route.cz)^2<36 then return false end
		end
		return true
	end
	local function sign(x,z,text,height,angle)
		local rot=CFrame.Angles(0,angle or 0,0)
		box("Столб указателя",x,height/2,z,.28,height,.28,C(112,77,43),WOOD)
		local board=box("Указатель",x,height+.25,z,4.7,1.17,.25,C(122,84,44),PLANK,rot)
		for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
			local gui=Instance.new("SurfaceGui")
			gui.Face=face;gui.CanvasSize=Vector2.new(480,120);gui.Parent=board
			local label=Instance.new("TextLabel")
			label.Text=text;label.TextColor3=C(255,228,180);label.Font=Enum.Font.GothamBold
			label.TextScaled=true;label.BackgroundTransparency=1
			label.Size=UDim2.fromScale(1,1);label.Parent=gui
		end
	end
	-- Панорама за забором. Игра по-прежнему ограничена 204x204; фон недоступен для движения.
	local meadow=C(111,154,70)
	box("Луга за деревней",0,-.75,-136,330,.70,70,meadow,GRASS)
	box("Луга за деревней",0,-.75,136,330,.70,70,meadow,GRASS)
	box("Луга за деревней",-136,-.75,0,70,.70,204,meadow,GRASS)
	box("Луга за деревней",136,-.75,0,70,.70,204,meadow,GRASS)
	local function field(x,z,w,d,harvested)
		box("Дальнее поле",x,-.34,z,w,.12,d,if harvested then C(190,157,87) else C(131,114,64),GROUND)
		for u=-w/2+1,w/2-1,2.8 do
			box("Полосы посевов",x+u,-.20,z,1.18,.25,d-1,if harvested then C(222,181,91) else C(119,150,53),GRASS)
		end
	end
	field(-134,-54,46,56,false)
	field(130,56,44,54,true)
	field(-102,130,53,30,true)
	field(80,-129,49,32,false)
	-- Дальние мягкие холмы и лесной край, без стен на дороге.
	for _,hill in {{-155,-137,47,9,39},{150,-133,50,12,40},{-146,141,45,8,46},{151,137,51,10,45},{0,157,85,7,22}} do
		ball("Пологий холм",hill[1],-3,hill[2],hill[3],hill[4],hill[5],C(98,140,72),GRASS)
	end
	local function tree(x,z,scale,kind)
		local bark=if kind=="birch" then C(227,213,171) else C(116,81,48)
		local greens=if kind=="pine" then {C(53,105,72),C(66,125,73),C(88,145,79)} else {C(90,139,55),C(113,155,65),C(142,169,76)}
		cylinder("Ствол дерева",x,2.15*scale,z,4.3*scale,.25*scale,bark,WOOD)
		if kind=="pine" then
			-- Три ступени кроны, читаемый силуэт хвойных деревьев.
			for i=1,3 do
				local d=(5.6-i*1.05)*scale
				ball("Хвойная крона",x,(2.8+i*1.1)*scale,z,d,(2.3-i*.14)*scale,d,greens[i],GRASS)
			end
		else
			ball("Крона",x,4.5*scale,z,4.5*scale,4.2*scale,4.0*scale,greens[1],GRASS)
			ball("Крона",x-.95*scale,4.9*scale,z+.4*scale,2.9*scale,3.15*scale,2.8*scale,greens[2],GRASS)
			ball("Крона",x+.7*scale,5.25*scale,z-.4*scale,2.4*scale,3.0*scale,2.52*scale,greens[3],GRASS)
			if kind=="birch" then
				for y=.8,3.6,1.1 do box("Береста",x,y*scale,z+.26*scale,.45*scale,.13*scale,.06*scale,C(99,89,64),WOOD) end
			end
		end
	end
	for _,cluster in {{-113,-97,6},{-145,17,7},{-115,96,5},{112,-96,7},{146,-20,6},{111,96,6},{-42,-146,5},{42,148,5}} do
		for i=1,cluster[3] do
			local x=cluster[1]+rand(-10,10)
			local z=cluster[2]+rand(-9,9)
			if math.abs(x)>103 or math.abs(z)>103 then tree(x,z,rand(.82,1.35),if i%3==0 then "birch" else "pine") end
		end
	end
	-- Дальние силуэты хат и заброшенных сараев, только за забором.
	local function remoteHut(x,z,scale,palette)
		box("Дальняя изба",x,2.0*scale,z,7.5*scale,4.0*scale,6.1*scale,palette,PLANK)
		for _,side in {-1,1} do
			box("Крыша дальней избы",x+side*1.95*scale,4.8*scale,z,4.45*scale,.25*scale,6.6*scale,C(154,72,45),PLANK,CFrame.Angles(0,0,-side*math.rad(26)))
		end
		box("Дверь",x,1.35*scale,z-3.11*scale,1.45*scale,2.7*scale,.18*scale,C(102,74,48),WOOD)
		for _,side in {-1,1} do
			box("Наличник",x+side*2.1*scale,2.3*scale,z-3.15*scale,1.55*scale,1.45*scale,.18*scale,C(237,216,166),WOOD)
			box("Окно",x+side*2.1*scale,2.3*scale,z-3.27*scale,1.22*scale,1.12*scale,.13*scale,C(112,171,186),SMOOTH)
		end
	end
	remoteHut(-51,-120,1.15,C(171,126,75))
	remoteHut(-69,-134,.82,C(165,97,61))
	remoteHut(117,98,1.1,C(194,164,104))
	-- Пастбище за фермой: настоящие маленькие модели коров и ограда.
	local pastureX,pastureZ=-122,17
	box("Пастбище",pastureX,-.32,pastureZ,24,.14,38,C(133,164,79),GRASS)
	for _,side in {-1,1} do
		for z=pastureZ-18,pastureZ+18,4 do box("Пастбище — столб",pastureX+side*11.8,.5,z,.25,1.1,.28,C(117,83,48),WOOD) end
		for x=pastureX-11,pastureX+11,4 do box("Пастбище — столб",x,.5,pastureZ+side*18,.25,1.1,.28,C(117,83,48),WOOD) end
		for _,y in {.35,.83} do
			box("Пастбище — рейка",pastureX+side*11.8,y,pastureZ,.15,.17,36,C(151,117,74),WOOD)
			box("Пастбище — рейка",pastureX,y,pastureZ+side*18,24,.17,.15,C(151,117,74),WOOD)
		end
	end
	local function cow(x,z,scale,spot)
		local hide=C(236,219,180)
		ball("Корова — туловище",x,1.28*scale,z,2.1*scale,1.65*scale,3.1*scale,hide,SMOOTH)
		ball("Корова — пятно",x+.85*scale,1.45*scale,z+.25*scale,.45*scale,1.07*scale,1.65*scale,spot,SMOOTH)
		ball("Корова — пятно",x-.87*scale,1.1*scale,z-.45*scale,.40*scale,.93*scale,1.25*scale,spot,SMOOTH)
		box("Корова — шея",x,1.72*scale,z-1.17*scale,1.12*scale,1.22*scale,1.0*scale,hide,SMOOTH)
		ball("Корова — голова",x,2.02*scale,z-1.74*scale,1.18*scale,1.08*scale,1.28*scale,spot,SMOOTH)
		ball("Корова — морда",x,1.83*scale,z-2.33*scale,1.07*scale,.56*scale,.66*scale,C(218,156,120),SMOOTH)
		for _,side in {-1,1} do
			ball("Корова — ухо",x+side*.72*scale,2.18*scale,z-1.71*scale,.52*scale,.26*scale,.38*scale,hide,SMOOTH)
			box("Корова — рожок",x+side*.42*scale,2.57*scale,z-1.62*scale,.17*scale,.43*scale,.18*scale,C(166,135,92),SMOOTH,CFrame.Angles(0,0,side*math.rad(-18)))
			for _,j in {-1,1} do
				box("Корова — нога",x+side*.69*scale,.51*scale,z+j*.94*scale,.30*scale,1.02*scale,.31*scale,spot,SMOOTH)
				box("Корова — копыто",x+side*.69*scale,.13*scale,z+j*.94*scale,.42*scale,.26*scale,.44*scale,C(66,55,43),SMOOTH)
			end
		end
		box("Корова — хвост",x,1.22*scale,z+1.65*scale,.12*scale,.84*scale,.12*scale,spot,SMOOTH,CFrame.Angles(math.rad(25),0,0))
	end
	cow(-125,5,1.0,C(80,66,53));cow(-117,18,.94,C(123,80,45));cow(-126,28,.92,C(80,66,53))
	-- Кормушка, рулоны сена и сарай на заднем плане.
	box("Кормушка пастбища",-114,.38,29,1.5,.72,5.0,C(150,105,56),PLANK)
	box("Сено в кормушке",-114,.76,29,1.25,.24,4.75,C(213,172,76),GRASS)
	for i=0,2 do cylinder("Рулон сена на пастбище",-130,1.12,1+i*2.45,1.9,1.1,C(214,170,67),GRASS,CFrame.identity) end
	-- Река продолжается за пределами игрового поля; невидимые коллизии не добавляются.
	box("Река за деревней",-9,-.16,-132,16,.12,56,C(52,152,177),SMOOTH)
	box("Река за деревней",6,-.16,132,16,.12,56,C(52,152,177),SMOOTH)
	-- Природные берега: камыш, округлая галька, водяные листья, маленькие мостки и лодка.
	local waterCount=0
	for _,wall in level.walls do
		if wall.kind=="river" then
			waterCount+=1
			local x,z,w=wall.x,wall.z,wall.w
			if waterCount%2==0 then
				for _,side in {-1,1} do
					local bx=x+side*(w/2-.75)
					local rz=z+rand(-.75,.75)
					disk("Прибрежная отмель",bx,.15,rz,.72,1.4,C(107,127,82),GROUND)
					ball("Галька",bx+side*.20,.24,rz,.70,.48,.79,C(132,135,117),STONE)
					if waterCount%4==0 then
						for j=-1,1 do
							box("Камыш",bx+j*.27,.72+rand(0,.15),rz+rand(-.35,.35),.105,1.36,.105,C(106,144,68),GRASS,CFrame.Angles(0,0,math.rad(j*8)))
							ball("Соцветие камыша",bx+j*.27,1.35,rz,.19,.39,.19,C(132,92,45),WOOD)
						end
					end
				end
			else
				local lx=x+rand(-w*.29,w*.29)
				disk("Лист кувшинки",lx,.15,z+.35,.64,.48,C(84,139,65),GRASS)
				if waterCount%5==1 then
					ball("Кувшинка",lx,.26,z+.35,.38,.21,.39,C(241,211,151),SMOOTH)
				end
			end
		end
	end
	local function boat(x,z,angle)
		local r=CFrame.Angles(0,angle,0)
		box("Лодка — киль",x,.38,z,2.6,.65,5.7,C(120,77,45),PLANK,r)
		for _,side in {-1,1} do
			local v=r:VectorToWorldSpace(Vector3.new(side*1.12,0,0))
			box("Лодка — борт",x+v.X,.78,z+v.Z,.27,.65,5.8,C(185,132,72),WOOD,r)
			local v2=r:VectorToWorldSpace(Vector3.new(0,0,side*2.65))
			box("Лодка — нос",x+v2.X,.76,z+v2.Z,2.6,.54,.35,C(158,99,57),PLANK,r)
		end
		for _,offset in {-1.4,.25,1.4} do
			local v=r:VectorToWorldSpace(Vector3.new(0,0,offset))
			box("Лодка — лавка",x+v.X,.83,z+v.Z,2.22,.18,.53,C(204,154,90),WOOD,r)
		end
		box("Весло",x,.98,z,.16,.16,4.2,C(205,160,95),WOOD,r*CFrame.Angles(0,math.rad(30),0))
	end
	boat(-11,-81,math.rad(-9))
	boat(9,58,math.rad(9))
	-- Мостки для рыбалки: находятся внутри уже закрытой воды и не являются новым маршрутом.
	for _,dock in {{-8,-36},{7,36}} do
		local x,z=dock[1],dock[2]
		for k=-1,1 do
			box("Рыбацкие мостки",x,.44,z+k*.85,3.3,.22,.81,C(157,113,64),PLANK)
		end
		for _,s in {-1,1} do box("Свая мостков",x+s*1.25,.35,z,.21,.85,.24,C(109,72,43),WOOD) end
		cylinder("Рыбацкое ведро",x,.85,z,.65,.31,C(158,164,155),METAL)
	end
	-- Старая водяная мельничная ось у пристани — маленький исторический ориентир.
	local wheelX,wheelZ=11,44
	cylinder("Водяное колесо — ступица",wheelX,1.55,wheelZ,.65,.38,C(101,70,40),WOOD,CFrame.identity)
	for i=0,7 do
		local a=i*math.pi/4
		box("Спица водяного колеса",wheelX,1.55+math.cos(a)*.72,wheelZ+math.sin(a)*.72,.18,1.30,.16,C(128,88,46),WOOD,CFrame.Angles(a,0,0))
		box("Лопасть водяного колеса",wheelX,1.55+math.cos(a)*1.41,wheelZ+math.sin(a)*1.41,.72,.18,.65,C(163,112,56),PLANK,CFrame.Angles(a,0,0))
	end
	box("Опора водяного колеса",wheelX-.55,1.00,wheelZ,.27,2.0,1.2,C(115,81,45),WOOD)
	local function lantern(x,z,h)
		box("Сельский фонарь — столб",x,h/2,z,.26,h,.26,C(90,73,47),WOOD)
		box("Сельский фонарь — цоколь",x,h+.02,z,.56,.18,.56,C(69,65,52),METAL)
		box("Сельский фонарь — стекло",x,h+.39,z,.42,.58,.42,C(240,198,100),Enum.Material.Glass)
		for _,side in {-1,1} do box("Сельский фонарь — рама",x+side*.21,h+.39,z,.07,.65,.46,C(69,65,52),METAL) end
		box("Сельский фонарь — крыша",x,h+.78,z,.66,.18,.66,C(69,65,52),METAL)
	end
	lantern(-11,-13,3.1)
	lantern(10,14.1,3.1)
	lantern(-83,-8,3.4)
	lantern(82,4.8,3.0)
	-- Дорожные знаки стоят на защищённых участках и помогают выбирать направление.
	sign(-12,-77,"ФЕРМА",2.1,math.rad(90))
	sign(7,38,"МЕЛЬНИЦА",2.1,math.rad(90))
	sign(-83,-5,"ОСТАНОВКА",2.8,0)
	sign(-48.6,-25.7,"КОЛОДЕЦ",2.1,0)
	sign(-10,-63,"БРОД • МЕДЛЕННО",2.2,0)
	sign(11,15,"МОСТ",2.0,0)
	sign(67,20,"ПОЛЯ",2.2,math.rad(90))
	-- Мозаика лугов и стёжек: только проверенная трава, не закрывает дорогу или точки доставки.
	local patches=0
	for i=1,115 do
		local x,z=rand(-95,95),rand(-95,95)
		local rx,rz=rand(2.4,5.2),rand(1.8,3.2)
		if safeGrass(x,z,2) and safeGrass(x-rx,z,1) and safeGrass(x+rx,z,1) and safeGrass(x,z-rz,1) and safeGrass(x,z+rz,1) then
			patches+=1
			disk("Пятно луговой травы",x,.05,z,rx,rz,if patches%3==0 then C(138,167,78) else C(109,148,69),GRASS)
			for j=1,3 do
				local px,pz=x+rand(-rx*.62,rx*.62),z+rand(-rz*.68,rz*.68)
				box("Луговая трава",px,.16,pz,.16,.30,.15,C(111,148,65),GRASS,CFrame.Angles(0,0,rand(-.3,.3)))
				if j==1 then ball("Полевой цветок",px,.32,pz,.22,.17,.24,if patches%2==0 then C(242,207,82) else C(241,229,192),SMOOTH) end
			end
			if patches>=42 then break end
		end
	end
	-- Более выразительные пятна диких цветов внутри карты. Цветы низкие и проезжаемые.
	local flowerClusters=0
	for i=1,200 do
		local x,z=rand(-94,94),rand(-94,94)
		if safeGrass(x,z,1.2) and safeGrass(x+2.5,z,.5) and safeGrass(x-2.5,z,.5) and safeGrass(x,z+2.5,.5) and safeGrass(x,z-2.5,.5) then
			flowerClusters+=1
			local yellow=flowerClusters%3~=0
			disk("Трава цветущей поляны",x,.076+flowerClusters%13*.002,z,2.65,2.00,if yellow then C(144,165,72) else C(116,150,76),GRASS)
			for k=1,7 do
				local a=k*math.pi*2/7
				local px,pz=x+math.cos(a)*rand(.45,2.12),z+math.sin(a)*rand(.35,1.56)
				box("Стебель цветка",px,.25,pz,.10,.48,.10,C(72,131,54),GRASS)
				ball("Луговой цветок",px,.51,pz,.40,.22,.40,if yellow then C(242,205,69) else C(242,230,201),SMOOTH)
			end
			if flowerClusters>=25 then break end
		end
	end
	-- Низкие короткие следы косилки на свободной траве: не новые дороги и не препятствия.
	for i=1,8 do
		local x,z=rand(-75,75),rand(-75,75)
		if safeGrass(x,z,1) then
			for j=-2,2 do
				local xx=x+j*1.5
				if safeGrass(xx,z-2,.3) and safeGrass(xx,z+2,.3) then
					box("Следы косилки",xx,.035,z,.63,.04,4.2,C(144,163,89),GRASS)
				end
			end
		end
	end
	-- Небольшие, проезжаемые камушки и сухие листья по краям просёлков.
	for i=1,160 do
		local x,z=rand(-96,96),rand(-96,96)
		if safeGrass(x,z,.6) then
			local edge=false
			for _,v in {{4,0},{-4,0},{0,4},{0,-4}} do
				local surface=level.terrainAt(x+v[1],z+v[2])
				if surface=="asphalt" or surface=="gravel" then edge=true;break end
			end
			if edge then
				ball("Мелкая галька",x,.09,z,rand(.18,.51),.17,rand(.18,.45),C(151,139,110),STONE)
			end
		end
	end
	-- Дополнительный декор дворов строго внутри существующих коллизий.
	local function barrel(x,z,scale)
		cylinder("Бочка",x,.64*scale,z,1.28*scale,.42*scale,C(154,103,53),WOOD)
		for _,y in {.24,1.06} do cylinder("Обруч",x,y*scale,z,.10*scale,.45*scale,C(80,79,66),METAL) end
	end
	local function logPile(x,z)
		for y=0,1 do
			for i=1,3-y do
				cylinder("Поленница",x+(i-(4-y)/2)*.5,.30+y*.48,z,2.0,.27,C(159,113,61),WOOD,CFrame.Angles(0,math.pi/2,0))
			end
		end
	end
	local function crate(x,z,tint)
		box("Деревянный ящик",x,.46,z,1.0,.92,.94,tint,WOOD)
		for _,side in {-1,1} do box("Ребро ящика",x+side*.43,.46,z-.49,.13,.92,.10,C(201,161,100),WOOD) end
	end
	for _,wall in level.walls do
		local x,z,w,d=wall.x,wall.z,wall.w,wall.d
		if wall.kind=="farm" then
			logPile(x-w*.38,z+d*.35)
			barrel(x-w*.40,z+d*.15,1)
			-- Старый плуг у забора, маленькая кормушка.
			box("Плуг — рама",x+w*.34,.37,z-d*.38,2.3,.27,.33,C(109,93,65),METAL)
			box("Кормушка",x-w*.31,.28,z-d*.39,2.0,.54,.70,C(163,114,57),WOOD)
		elseif wall.kind=="barn" then
			barrel(x+w*.41,z+d*.32,1.1)
			logPile(x-w*.41,z+d*.37)
			crate(x-w*.37,z-d*.39,C(139,99,55))
		elseif wall.kind=="shop" then
			crate(x+w*.41,z+d*.40,C(172,118,62));crate(x+w*.30,z+d*.40,C(172,118,62))
			barrel(x-w*.41,z+d*.39,.80)
		elseif wall.kind=="house" then
			-- Верёвка с выстиранным бельём за почтой: чисто сельская бытовая деталь.
			local xx,zz=x+w*.29,z-d*.41
			for _,side in {-1,1} do box("Столб бельевой верёвки",xx+side*2.1,1.55,zz,.22,3.1,.22,C(125,92,51),WOOD) end
			box("Бельевая верёвка",xx,2.88,zz,4.2,.055,.055,C(231,220,186),WOOD)
			for i=-1,1 do box("Бельё",xx+i*1.22,2.35,zz,.92,1.1,.055,if i==0 then C(116,166,183) else C(230,210,166),Enum.Material.Fabric,CFrame.Angles(0,0,i*.08)) end
		elseif wall.kind=="mill" then
			barrel(x+w*.39,z+d*.36,1.1)
			crate(x-w*.40,z+d*.38,C(155,112,68))
			box("Мельничная тележка",x+w*.34,.68,z-d*.35,1.65,.40,2.30,C(152,106,57),WOOD)
			for _,s in {-1,1} do cylinder("Колесо тележки",x+w*.34+s*.91,.46,z-d*.35,.25,.46,C(102,75,42),WOOD,CFrame.identity) end
		elseif wall.kind=="field" then
			for i=-2,2 do
				local xx=x+i*1.65
				local zz=z+d*.39
				box("Подсолнечник — стебель",xx,.83,zz,.13,1.66,.13,C(89,132,60),GRASS)
				ball("Подсолнечник — лист",xx+.22,.94,zz,.43,.17,.32,C(91,141,62),GRASS)
				ball("Подсолнечник — лепестки",xx,1.66,zz,.72,.70,.24,C(232,181,58),SMOOTH)
				ball("Подсолнечник — сердцевина",xx,1.66,zz-.15,.46,.45,.16,C(112,75,42),SMOOTH)
			end
		elseif wall.kind=="orchard" then
			crate(x-w*.40,z+d*.38,C(163,120,63))
			for i=-1,1 do ball("Опавшее яблоко",x-w*.40+i*.24,.12,z+d*.32,.24,.24,.24,C(199,66,41),SMOOTH) end
		end
	end
	return folder
end
return Details
