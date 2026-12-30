-- Кнопка «Продолжить раунд» после проигрыша. Покупку проверяет сервер (Continue.server.luau).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local setText = require(script.Parent:WaitForChild("SetText"))
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local player = Players.LocalPlayer
local event = ReplicatedStorage:WaitForChild("ContinueNet") :: RemoteEvent
local product = Config.ContinueProduct
local testing = product == 0 and RunService:IsStudio()

local Continue = {
	busy = false, -- открыто окно покупки: смену сейчас не перезапускать
	onUse = nil :: (() -> ())?,
}
local credits = 0 -- оплачено, но ещё не использовано
local offered = false
local seen: { [string]: boolean } = {}
local price: number? = nil

local gui = Instance.new("ScreenGui")
gui.Name = "ContinueUi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.Position = UDim2.fromScale(0.5, 0.5)
button.Size = UDim2.fromOffset(250, 66)
button.BackgroundColor3 = Color3.fromRGB(79, 238, 187)
button.TextColor3 = Color3.fromRGB(23, 30, 50)
button.TextSize = 19
button.Font = Enum.Font.GothamBlack
button.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = button
local edge = Instance.new("UIStroke")
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
edge.Color = Color3.fromRGB(23, 30, 50)
edge.Thickness = 4
edge.Parent = button

local function use()
	credits -= 1
	offered = false
	gui.Enabled = false
	if Continue.onUse then
		Continue.onUse()
	end
end

event.OnClientEvent:Connect(function(id)
	if not seen[id] then
		seen[id] = true
		credits += 1
	end
	Continue.busy = false
	event:FireServer("got", id)
	if offered and credits > 0 then
		use()
	end
end)

button.Activated:Connect(function()
	if not offered or Continue.busy then
		return
	elseif credits > 0 then
		use()
	elseif testing then
		event:FireServer("test")
	elseif product ~= 0 then
		Continue.busy = true
		MarketplaceService:PromptProductPurchase(player, product)
	end
end)

MarketplaceService.PromptProductPurchaseFinished:Connect(function(_, id, bought)
	if id ~= product then
		return
	elseif not bought then
		Continue.busy = false
	else
		-- Ждём подтверждения сервера, но не вечно. Придёт позже: останется на следующий проигрыш.
		task.delay(15, function()
			Continue.busy = false
		end)
	end
end)

if product ~= 0 then
	task.spawn(function()
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, product, Enum.InfoType.Product)
		if ok and info then
			price = info.PriceInRobux
		end
	end)
end

-- Каждый кадр: можно ли сейчас продолжить проигранный раунд.
function Continue.update(can: boolean)
	-- Пока товар не создан, в настоящей игре кнопки нет.
	offered = can and (product ~= 0 or testing or credits > 0)
	gui.Enabled = offered
	local cost = if credits > 0
		then "уже оплачено"
		elseif testing then "тест, бесплатно"
		elseif price then `{price} Robux`
		else "за Robux"
	setText(button, if Continue.busy then "Подожди…" else `Продолжить раунд\n+{Config.ContinueBattery} с · {cost}`)
end

return Continue
