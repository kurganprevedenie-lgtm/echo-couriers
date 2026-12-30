-- Сезонный путь: 30 ступеней за поездки, бесплатная и золотая дорожки. Без Roblox API, тест tests/season.luau.
-- Срока нет и таймера нет: не давим. Новый сезон начинается, когда мы сами меняем ID и награды.
-- На золотой дорожке только точные вещи для вида. Монет, спинов и ключей там быть не должно: на них открывают случайные сундуки.
export type Reward = { coins: number?, spins: number?, skin: string?, trail: string?, sign: string? }
export type Progress = { id: number, xp: number, gold: boolean, free: number, paid: number } -- free, paid: до какой ступени награды выданы

local Season = {
	ID = 1,
	NAME = "Снежная почта",
	STEPS = 30,
	STEP = 60, -- опыта на ступень
	XP = { trip = 10, shift = 20, quest = 30 },
}

Season.free = {} :: { [number]: Reward }
for i = 1, Season.STEPS do
	Season.free[i] = if i % 3 == 0 then { spins = 1 } else { coins = 50 + i * 5 }
end
Season.free[10] = { trail = "snow" }
Season.free[20] = { sign = "⛄" }
Season.free[30] = { skin = "snowman" }

Season.gold = {
	[1] = { skin = "sled" },
	[5] = { sign = "❄️" },
	[10] = { trail = "candy" },
	[15] = { skin = "ginger" },
	[20] = { trail = "aurora" },
	[25] = { sign = "💎" },
	[30] = { skin = "icedragon" },
} :: { [number]: Reward }

function Season.new(): Progress
	return { id = Season.ID, xp = 0, gold = false, free = 0, paid = 0 }
end

function Season.level(xp: number): number
	return math.min(xp // Season.STEP, Season.STEPS)
end

type Owner = { season: Progress, coins: number, skins: { [string]: boolean }, trails: { [string]: boolean }, signs: { [string]: boolean } }

local function give(p: Owner, reward: Reward, addSpins: (number) -> ())
	p.coins += reward.coins or 0
	if reward.spins then
		addSpins(reward.spins)
	end
	if reward.skin then
		p.skins[reward.skin] = true
	end
	if reward.trail then
		p.trails[reward.trail] = true
	end
	if reward.sign then
		p.signs[reward.sign] = true
	end
end

-- Выдаёт всё, до чего дошли и что ещё не выдано. Купил золотую позже: приходят и прошлые ступени.
-- Возвращает ступени, которые выданы сейчас: { { step, gold } }.
function Season.collect(p: Owner, addSpins: (number) -> ()): { { step: number, gold: boolean } }
	local s, fresh = p.season, {}
	local level = Season.level(s.xp)
	while s.free < level do
		s.free += 1
		give(p, Season.free[s.free], addSpins)
		table.insert(fresh, { step = s.free, gold = false })
	end
	while s.gold and s.paid < level do
		s.paid += 1
		local reward = Season.gold[s.paid]
		if reward then
			give(p, reward, addSpins)
			table.insert(fresh, { step = s.paid, gold = true })
		end
	end
	return fresh
end

function Season.repair(saved: any): Progress
	local fresh = Season.new() :: any
	if type(saved) ~= "table" or saved.id ~= Season.ID then
		return fresh -- новый сезон: путь с начала, полученные вещи остаются у игрока
	end
	for key, value in fresh do
		if type(saved[key]) == type(value) then
			fresh[key] = saved[key]
		end
	end
	return fresh
end

return Season
