-- Ступени новичка для статистики: видно, на какой игроки уходят. Без Roblox API, тест tests/funnel.luau.
-- Отправляет сервер (Stats.luau). Порядок и номера не менять: Roblox сравнивает по ним разные дни.
local Funnel = {}

Funnel.STEPS = { "Join", "Trip1", "Trip2", "Chest1", "Trip4", "Shift1", "Quest1", "Map2", "Day2" }

-- До какой ступени игрок дошёл. Ступени идут подряд: пропущенную засчитываем вместе со следующей.
function Funnel.reached(p: any): number
	local maps = 0
	for _, best in p.maps do
		maps += if best.stars > 0 then 1 else 0
	end
	local step = 1
	for i, passed in {
		true, p.trips >= 1, p.trips >= 2, p.opened >= 1, p.trips >= 4, maps >= 1 or p.trips >= 8,
		p.season.xp >= p.trips * 10 + 30 or maps >= 2, maps >= 2, p.streak >= 2,
	} do
		if passed then
			step = math.max(step, i)
		end
	end
	return step
end

-- Новые ступени с прошлого раза: какие отправить. Каждая уходит один раз за всю жизнь игрока.
function Funnel.fresh(p: any): { number }
	local list, now = {}, Funnel.reached(p)
	for i = p.funnel + 1, now do
		table.insert(list, i)
	end
	p.funnel = math.max(p.funnel, now)
	return list
end

return Funnel
