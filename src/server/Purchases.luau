-- Все покупки за Robux приходят сюда: Roblox разрешает только один обработчик на игру.
-- Другие скрипты говорят, какой товар их: Purchases.on(номер, функция). Функция возвращает true, когда покупка выдана и сохранена.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Purchases = {}
local handlers: { [number]: (Player, any) -> boolean } = {}

function Purchases.on(product: number, handler: (Player, any) -> boolean)
	if product ~= 0 then
		assert(not handlers[product], "товар записан дважды: " .. product)
		handlers[product] = handler
	end
end

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local handler = handlers[receipt.ProductId]
	if player and handler then
		local ok, done = pcall(handler, player, receipt)
		if ok and done then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		elseif not ok then
			warn("Покупка не выдана: " .. tostring(done))
		end
	end
	-- Не выдали: покупка не пропадёт, Roblox повторит её позже.
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

return Purchases
