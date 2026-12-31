-- Болельщик из простых деталей (klarik9107): стоит на трибунах гонки и на крышах «Облавы». n: какой по счёту, у каждого свой вид.
-- Собирать через PetModel.make(имя, fan(n), размер). Руки это группа arms, крутить вокруг (0, 1.7, 0).
local rgb, turn = Color3.fromRGB, CFrame.Angles
local INK, RED = rgb(26, 32, 52), rgb(240, 74, 70)

local SHIRTS = { rgb(255, 140, 90), rgb(110, 200, 255), rgb(150, 226, 130), rgb(255, 206, 90), rgb(214, 150, 255), rgb(255, 150, 190) }
-- Болельщик смотрит в -Z. Руки подняты и опущены отдельными группами.
return function(n: number)
	return function(k)
		local shirt = SHIRTS[n % #SHIRTS + 1]
		k.egg(0, 1.1, 0, 1.7, 2, 1.5, shirt) k.egg(0, 2.5, 0, 1.5, 1.4, 1.4, if n % 3 == 0 then rgb(255, 224, 190) elseif n % 3 == 1 then rgb(196, 214, 230) else rgb(222, 176, 130))
		k.both(function(s) k.egg(s * 0.32, 2.6, -0.62, 0.26, 0.36, 0.16, INK) k.egg(s * 0.45, 0.2, -0.15, 0.6, 0.4, 0.9, INK) end)
		k.egg(0, 2.25, -0.68, 0.4, 0.2, 0.12, RED)
		if n % 2 == 0 then k.up(0, 3.1, 0, 0.3, 1.5, shirt) k.box(0, 3, -0.8, 1, 0.12, 0.6, shirt) else k.egg(0, 3.1, 0.1, 1.3, 0.6, 1.2, rgb(110, 74, 56)) end
		k.g("arms")
		k.both(function(s) k.egg(s * 0.95, 2.3, -0.1, 0.42, 1.5, 0.42, shirt, turn(0, 0, s * -0.25)) end)
		if n % 3 == 0 then k.up(1.15, 3.7, -0.1, 1.8, 0.12, INK) k.box(1.85, 4.2, -0.1, 1.3, 0.8, 0.1, shirt) end
	end
end
