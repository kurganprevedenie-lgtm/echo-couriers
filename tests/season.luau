-- Сезонный путь: luau tests/season.luau
local Season = require("../src/shared/Season")
local Rules = require("../src/shared/PetRules")
local Shop = require("../src/shared/Shop")
local Skins = require("../src/shared/Skins")

local function check(reward, where)
	local count = 0
	for _ in reward do count += 1 end
	assert(count == 1, where .. ": одна ступень, одна награда")
	if reward.skin then assert(Skins.byId[reward.skin].season, where) end
	if reward.trail then
		assert(Shop.trails[reward.trail] and Shop.trailName[reward.trail], where)
		for _, item in Shop.items do assert(not table.find(item.trails or {}, reward.trail)) end
	end
end
for i = 1, Season.STEPS do check(Season.free[i], "бесплатная " .. i) end
for i, reward in Season.gold do
	check(reward, "золотая " .. i)
	assert(i >= 1 and i <= Season.STEPS)
	assert(not reward.coins and not reward.spins, "за Robux не продаём то, на что открывают случайные сундуки")
end

-- Сколько играть: примерно от одной до трёх недель по две смены и три задания в день.
local perDay = 16 * Season.XP.trip + 2 * Season.XP.shift + 3 * Season.XP.quest
local days = Season.STEPS * Season.STEP / perDay
assert(days >= 5 and days <= 21, "дней на путь: " .. days)

-- Ступени по одной, ничего не выдаётся дважды.
local p = Rules.new()
local coins = p.coins
assert(#Rules.season(p, Season.STEP - 1) == 0)
local fresh = Rules.season(p, 1)
assert(#fresh == 1 and fresh[1].step == 1 and p.coins == coins + Season.free[1].coins)
assert(#Rules.season(p, 0) == 0)
Rules.season(p, Season.STEP * 11)
assert(p.trails.snow and not p.skins.sled and Season.level(p.season.xp) == 12)
-- Золотая дорожка купленная позже отдаёт прошлые ступени, один раз.
Rules.grant(p, Shop.byKey.season1, "чек")
assert(p.season.gold and p.skins.sled and p.trails.candy and p.signs["❄️"] and not p.skins.icedragon)
Rules.season(p, 1e6)
assert(p.skins.icedragon and p.skins.snowman and p.season.free == 30 and p.season.paid == 30)
coins = p.coins
assert(#Rules.season(p, 1e6) == 0 and p.coins == coins)
assert(Rules.useSkin(p, "sled") == nil and p.skin == "sled")
assert(Rules.useSkin(Rules.new(), "sled"), "сани без пути не дают")

-- Сохранения: старое без сезона, прошлый сезон, испорченное.
assert(Rules.repair({ coins = 1 }).season.xp == 0)
p = Rules.repair({ season = { id = Season.ID - 1, xp = 999, gold = true, free = 9, paid = 9 }, skins = { sled = true } })
assert(p.season.xp == 0 and not p.season.gold and p.skins.sled)
p = Rules.repair({ season = { id = Season.ID, xp = 130, gold = true, free = "x", paid = 2 } })
assert(p.season.xp == 130 and p.season.gold and p.season.free == 0 and p.season.paid == 2)
print("OK: сезонный путь, дней примерно " .. math.floor(days + 0.5))
