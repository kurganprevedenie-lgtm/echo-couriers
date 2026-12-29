-- Целое выступление робота: группы шлема и реквизит не разъезжаются.
-- Использует только существующие эффекты SoundFx.
return function(kit)
    local configs = {
        village_milk={.65,.38,.22,0,"chimes"},
        village_post={.42,.55,.48,1,"pages"},
        village_egg={.52,.62,.42,0,"spoonA"},
        village_bread={.48,.65,.37,1,"spoonB"},
        village_honey={.42,.70,.52,0,"chimes"},
        village_tools={.55,.36,.28,0,"ratchet"},
        village_jam={.74,.24,.20,0,"chimes"},
        village_rooster={.34,.95,.64,1,"beep"},
    }
    local shows={}
    for id,c in configs do
        local beat,height,sway,spin,sound=c[1],c[2],c[3],c[4],c[5]
        shows[id]={
            beat=beat,
            sounds={{1.35,sound,.14,1},{3.0,sound,.12,1.08}},
            colors={kit.rgb(236,192,82),kit.rgb(124,195,86),kit.rgb(255,229,160)},
            dance=function(t,b)
                local enter=kit.ramp(t,0,1)
                local live=kit.ramp(t,1,1.2)
                local side=math.sin(b*math.pi)
                local jump=kit.hop(b)*height*live
                local yaw=(1-enter)*math.pi*.5+spin*kit.ramp(t,3.3,4.4)*math.pi*2
                return {root=kit.move(13*(1-enter)+side*sway*live,jump,0)*kit.turn(0,yaw,side*.10*live)}
            end,
        }
    end
    return shows
end
