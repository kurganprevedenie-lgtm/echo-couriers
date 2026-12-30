-- Геймпад: чувствительность стика и какие окна сами получают выбор. Без Roblox API, тест tests/pad.luau.
local PadRules = {
	DEAD = 0.18, -- стик почти в середине: едем прямо
	-- Окна сверху вниз: в верхнем открытом сразу выбрана первая кнопка. Окна покупки за Robux здесь нет и быть не должно.
	WINDOWS = { "PetsUi", "CourierMenu", "InviteUi", "PhotoUi", "NextLevelUi" },
}

-- Стик вправо даёт поворот вправо, у Driving это минус. Возле середины мягче: проще ехать прямо.
function PadRules.turn(x: number): number
	local k = (math.abs(x) - PadRules.DEAD) / (0.95 - PadRules.DEAD)
	if k ~= k or k <= 0 then
		return 0
	end
	return -math.sign(x) * math.min(k, 1) ^ 1.4
end

-- Кнопки: { name, text, x, y }. Выбираем верхнюю левую, а с ценой в Robux никогда.
export type Choice = { text: string, x: number, y: number }
function PadRules.first(list: { Choice }): number?
	local best, score = nil, math.huge
	for i, b in list do
		if not string.find(b.text, "Robux", 1, true) and not string.find(b.text, "R$", 1, true) then
			local value = b.y * 4 + b.x
			if value < score then
				best, score = i, value
			end
		end
	end
	return best
end

return PadRules
