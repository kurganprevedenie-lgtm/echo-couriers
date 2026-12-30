-- Счётчики для Creator Dashboard (Analytics): где новички уходят, что покупают, куда идут монеты.
-- Имён, переписки и другого личного не отправляем. Ошибка статистики игру не ломает. В Studio события не уходят.
local AnalyticsService = game:GetService("AnalyticsService") :: any
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Funnel = require(Shared:WaitForChild("Funnel"))

local Stats = {}

local function send(method: string, ...)
	local args = table.pack(...)
	task.spawn(function()
		pcall(function()
			AnalyticsService[method](AnalyticsService, table.unpack(args, 1, args.n))
		end)
	end)
end

-- Новые ступени новичка: первая поездка, первый сундук, пройденная карта.
function Stats.progress(player: Player, profile: any)
	for _, step in Funnel.fresh(profile) do
		send("LogOnboardingFunnelStepEvent", player, step, Funnel.STEPS[step])
	end
end

-- Монеты: откуда пришли (amount > 0) и куда ушли. what: короткое слово.
function Stats.coins(player: Player, amount: number, balance: number, what: string)
	if amount ~= 0 then
		local flow = if amount > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink
		send("LogEconomyEvent", player, flow, "Coins", math.abs(amount), balance, Enum.AnalyticsEconomyTransactionType.Gameplay.Name, what)
	end
end

-- Событие с подписью: что именно. value: число, по умолчанию 1.
function Stats.event(player: Player, name: string, what: string?, value: number?)
	send("LogCustomEvent", player, name, value or 1, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = what or "" })
end

return Stats
