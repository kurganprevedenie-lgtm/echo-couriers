-- Свет карт: у карты может быть своё время суток, на остальных обычная ночь из Atmosphere.client.luau.
-- Всё в одном месте, чтобы при переходе с карты на карту свет одной не достался другой.
local Lighting = game:GetService("Lighting") :: any

local MapLight = {}
local looks: { [string]: { [string]: any } } = {}
local usual: { [string]: any } = {} -- обычные значения, запоминаем перед первой заменой

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local function apply()
	for name, value in usual do
		Lighting[name] = value
	end
	for name, value in looks[world:GetAttribute("Level")] or {} do
		if usual[name] == nil then
			usual[name] = Lighting[name]
		end
		Lighting[name] = value
	end
end
world:GetAttributeChangedSignal("Level"):Connect(apply)

function MapLight.add(id: string, look: { [string]: any })
	looks[id] = look
	apply()
end

return MapLight
