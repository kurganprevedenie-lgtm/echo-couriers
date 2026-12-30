-- Спокойный режим для «Облавы» (klarik9107): игрок включил «меньше тряски и мигания». Атрибут Calm ставит окно настроек.
local Players = game:GetService("Players")

return function(): boolean
	local player = Players.LocalPlayer
	return player ~= nil and player:GetAttribute("Calm") == true
end
