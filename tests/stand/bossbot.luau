-- Бот в битве с боссом: побеждает механикой босса, но сначала один раз проигрывает и жмёт «Ещё раз». Нужен drive.luau и boss.luau.
function BOSSBOT(mode,look)
	R.keys.S=false R.keys.D=false
	local uis=R.service("UserInputService")
	local seen,n,lost={},0,0
	local was,wait=0,0
	while mode.active and n<30*240 do
		n+=1
		local r=mode.peek()
		seen[r.stage]=(seen[r.stage] or 0)+1
		if r.stage=="fight" then
			for _,a in r.fight.attacks do seen["атака "..a.kind]=(seen["атака "..a.kind] or 0)+1 end
			for _,t in r.fight.things do seen["предмет "..t.kind]=(seen["предмет "..t.kind] or 0)+1 end
			if lost==0 then -- сначала почти стоим и проигрываем
				R.keys.W=n%90<20
				if n>700 then -- не попали сами: подставляемся
					for _,a in r.fight.attacks do if a.kind=="rain" or a.kind=="slam" then r.body.x,r.body.z=a.x,a.z break end end
				end
			else -- едем к цели механики, стены не мешают
				local b=r.body
				local gx,gz,dash,stay=r.fight.way.goal(r.fight,b)
				R.keys.W=gx~=nil and not stay
				if gx then
					-- Босс на пути: объезжаем.
					local ar=r.arena
					local here,want=math.atan2(b.x-ar.x,b.z-ar.z),math.atan2(gx-ar.x,gz-ar.z)
					local off=(want-here+math.pi)%(2*math.pi)-math.pi
					local lamp=r.fight.things[1] and r.fight.things[1].kind=="lamp"
					if math.abs(off)>1 and not lamp and wait%200<190 then
						local a=here+math.clamp(off,-.6,.6)
						local rr=math.max(math.sqrt((b.x-ar.x)^2+(b.z-ar.z)^2),17)
						gx,gz=ar.x+math.sin(a)*rr,ar.z+math.cos(a)*rr
					end
					local dx,dz=gx-b.x,gz-b.z
					local d=math.max(math.sqrt(dx*dx+dz*dz),.01)
					b.yaw=math.atan2(-dx,-dz)
					local left=r.fight.hp+r.fight.phase*10
					if left~=was then was,wait=left,0 else wait+=1 end
					local go=if lamp or wait%200>190 then d else math.min(.7,d) -- застрял в стене: прыгаем
					b.x+=dx/d*go b.z+=dz/d*go
					if dash then mode.dash() end
				end
			end
			if lost>0 then r.fight.hearts=math.max(r.fight.hearts,2) end
		elseif r.stage=="lost" and r.since>1 then
			lost+=1
			uis.InputBegan:Fire({KeyCode=R.Enum.KeyCode.R,UserInputType=R.Enum.UserInputType.Keyboard},false)
		end
		if look then look(r,n) end
		boot_frame(1/30)
	end
	R.keys.W=false R.keys.A=false
	local t={} for k,v in seen do table.insert(t,k.."="..v) end table.sort(t)
	print("BOSS DONE",mode.active and "не кончился" or "кончился","проигрышей",lost,"кадров",n,table.concat(t," "))
	return lost
end
