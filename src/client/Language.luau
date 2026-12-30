-- Язык надписей. Игрок выбрал сам кнопкой в меню: его выбор. Не выбирал: по языку Roblox, в Studio русский.
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Lang = require(Shared:WaitForChild("Lang"))
local PetData = require(script.Parent:WaitForChild("PetData"))

local player = Players.LocalPlayer
local Language = {}

function Language.english(): boolean
	local chosen = player:GetAttribute("Lang")
	if chosen == "ru" or chosen == "en" then
		return chosen == "en"
	end
	return not Lang.isRussian(LocalizationService.RobloxLocaleId) and (Config.TestEnglish or not RunService:IsStudio())
end

-- Меняет русский на английский и обратно. Сервер запоминает выбор до следующего входа.
function Language.switch()
	local chosen = if Language.english() then "ru" else "en"
	player:SetAttribute("Lang", chosen)
	task.spawn(PetData.ask, "lang", chosen)
end

return Language
