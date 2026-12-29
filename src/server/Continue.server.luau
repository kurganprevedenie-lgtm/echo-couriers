-- Покупка «Продолжить раунд». Продажу подтверждает только сервер.
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local event = Instance.new("RemoteEvent")
event.Name = "ContinueNet"
event.Parent = ReplicatedStorage

local received: { [string]: boolean } = {} -- покупки, которые игра игрока уже получила

event.OnServerEvent:Connect(function(player, action, id)
	if action == "got" and type(id) == "string" and received[id] == false then
		received[id] = true
	elseif action == "test" and RunService:IsStudio() and Config.ContinueProduct == 0 then
		event:FireClient(player, HttpService:GenerateGUID(false)) -- в Studio, пока товара нет, бесплатно
	end
end)

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if receipt.ProductId ~= Config.ContinueProduct or not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local id = receipt.PurchaseId
	if not received[id] then
		received[id] = false
		event:FireClient(player, id)
		-- Ждём ответа. Вышел раньше: покупка не пропадёт, Roblox повторит её при следующем входе.
		while player.Parent and not received[id] do
			task.wait(0.1)
		end
	end
	return if received[id]
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end
