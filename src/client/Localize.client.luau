-- Английские надписи для тех, у кого Roblox не на русском. Следит за всеми текстами на экране и в мире и переводит их.
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Lang = require(Shared:WaitForChild("Lang"))

if Lang.isRussian(LocalizationService.RobloxLocaleId) or (RunService:IsStudio() and not Config.TestEnglish) then
	return
end

local function watch(object: Instance)
	if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
		return
	end
	local label = object :: any
	local function apply()
		local text = label.Text
		local english = Lang.english(text)
		if english ~= text then
			label.Text = english
		end
	end
	if object:IsA("TextBox") then
		label.PlaceholderText = Lang.english(label.PlaceholderText) -- что ввёл сам игрок, не трогаем
		return
	end
	label:GetPropertyChangedSignal("Text"):Connect(apply)
	apply()
end

for _, place in { Players.LocalPlayer:WaitForChild("PlayerGui"), workspace } do
	place.DescendantAdded:Connect(watch)
	for _, object in place:GetDescendants() do
		watch(object)
	end
end
