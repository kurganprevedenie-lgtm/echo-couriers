-- Регулировщики (klarik9107): та же зверушка, что прячется в кучке карты, на тумбе, с жилетом и флажком.
-- Лицом в +Z. Группы: flag рука с флажком (поднята вверх), hand другая рука (тоже вверх), вид ставит GuardView.
local HeapModels = require(script.Parent:WaitForChild("HeapModels"))
local rgb, turn, pi = Color3.fromRGB, CFrame.Angles, math.pi
local WHITE, RED, LIME, NAVY, GOLD = rgb(250, 252, 255), rgb(232, 74, 70), rgb(212, 244, 84), rgb(48, 62, 110), rgb(255, 206, 96)
-- У этих на голове уже что-то есть: каска, шляпа, листик, антенна.
local BARE = { dock = true, moscow = true, garden = true, mine = true, lunapark = true, airport = true }
local HIGH = { village = 1.98, iceport = 1.72, abyss = 1.86 }

local Models = {
	pivots = { flag = Vector3.new(0.68, 1.35, 0.1), hand = Vector3.new(-0.68, 1.35, 0.1) },
	build = {} :: { [string]: (any) -> () },
}
for id, look in HeapModels do
	Models.build[id] = function(k)
		k.up(0, 0.18, 0, 0.36, 2, RED) k.up(0, 0.3, 0, 0.2, 2.06, WHITE)
		k.g("body")
		local raise = setmetatable({}, { __index = function(_, name) -- зверушка стоит на тумбе, а не на земле
			local make = (k :: any)[name]
			if name == "both" or name == "g" then
				return make
			end
			return function(x, y, z, ...)
				return make(x, y + 0.4, z, ...)
			end
		end })
		look.guest(raise)
		k.up(0, 1.12, -0.02, 0.24, 1.3, LIME) -- жилет
		if not BARE[id] then
			local y = (HIGH[id] or 1.72) + 0.4
			k.up(0, y, 0.05, 0.3, 0.84, NAVY) k.box(0, y - 0.1, 0.5, 0.6, 0.08, 0.3, GOLD)
		end
		k.g("flag") k.box(0.68, 2.05, 0.1, 0.12, 1.4, 0.12, WHITE) k.box(1.26, 2.4, 0.1, 1.1, 0.8, 0.1, rgb(255, 140, 50)) k.box(0.68, 2.4, 0.1, 0.1, 0.8, 1.1, rgb(255, 170, 70)) k.egg(0.68, 1.45, 0.1, 0.32, 0.36, 0.32, LIME)
		k.g("hand") k.egg(-0.68, 1.6, 0.1, 0.28, 0.64, 0.28, LIME)
	end
end

return Models
