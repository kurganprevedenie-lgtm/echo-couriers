-- Связь с сервером питомцев: последние данные игрока и просьбы к серверу. Решает всё сервер (Pets.server.luau).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shop = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shop"))

local player = Players.LocalPlayer
local changed = Instance.new("BindableEvent")
local PetData = {
	view = nil :: any, -- nil: сервер ещё загружает сохранение
	changed = changed.Event, -- (что случилось: монеты, подарок, покупка)
	prices = {} :: { [string]: number },
}

-- Ждём сервер в стороне: если с питомцами что-то случится, игра и меню всё равно работают.
local askRemote: RemoteFunction? = nil
task.spawn(function()
	local net = ReplicatedStorage:WaitForChild("PetsNet", math.huge)
	net:WaitForChild("Push").OnClientEvent:Connect(function(view, extra)
		PetData.view = view
		changed:Fire(extra or {})
	end)
	askRemote = net:WaitForChild("Ask")
end)

function PetData.ask(action: string, a: any?, b: any?, c: any?): any
	if not askRemote then
		return nil
	end
	local ok, result = pcall(function()
		return askRemote:InvokeServer(action, a, b, c)
	end)
	return if ok then result else nil
end

task.spawn(function()
	while not PetData.view do
		local view = PetData.ask("get")
		if view and not PetData.view then
			PetData.view = view
			changed:Fire({})
		end
		task.wait(2)
	end
end)

-- Доставка: сервер сам решает, сколько монет дать.
function PetData.trip(map: string, route: number, report: { tricks: number, time: number?, crashes: number?, twist: boolean? })
	task.spawn(PetData.ask, "trip", map, route, report)
end

-- Можно ли показать товар: номер есть или мы в Studio, и сундуки за Robux разрешены в стране игрока.
function PetData.offered(item: Shop.Item): boolean
	local view = PetData.view
	return view ~= nil and view.saves and Shop.onSale(item, workspace:GetServerTimeNow()) and (item.id ~= 0 or RunService:IsStudio()) and (view.paid or not item.random)
end

function PetData.owned(item: Shop.Item): boolean
	local view = PetData.view
	if not view then
		return false
	end
	-- Все вещи из товара уже есть: второй раз не продаём.
	if Shop.complete(item, view) then
		return true
	end
	return if item.kind == "pass" then view.passes[item.key] == true else item.once == true and view.bought[item.key] == true
end

function PetData.buy(item: Shop.Item)
	if PetData.owned(item) then
		return
	elseif item.id == 0 then
		PetData.ask("test", item.key)
	elseif item.kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.id)
	else
		MarketplaceService:PromptProductPurchase(player, item.id)
	end
end

-- Настоящие цены: в разных странах они могут отличаться.
local loading = false
function PetData.loadPrices()
	if loading then
		return
	end
	loading = true
	task.spawn(function()
		for _, item in Shop.items do
			if item.id ~= 0 then
				local kind = if item.kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product
				local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, item.id, kind)
				if ok and info and info.PriceInRobux then
					PetData.prices[item.key] = info.PriceInRobux
				end
			end
		end
		changed:Fire({})
	end)
end

return PetData
