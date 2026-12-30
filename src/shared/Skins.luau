-- Скины машин: список и как получить. Только внешний вид: скорость, размер для ударов и руль у всех одинаковые.
-- season: награда сезонного пути (Season.luau).
-- coins: купить за монеты. stars: открыть за звёзды смен (их не тратят). Остальные за Robux в Shop.luau, без случайности.
-- Без Roblox API, тест tests/skins.luau. Модели в SkinModel.luau.
export type Skin = { id: string, name: string, coins: number?, stars: number?, season: boolean? }

local Skins = {}

Skins.list = {
	{ id = "duck", name = "Уточка", coins = 1000 },
	{ id = "tub", name = "Ванна с пеной", stars = 3 },
	{ id = "pizza", name = "Пицца", coins = 2000 },
	{ id = "melon", name = "Арбуз", stars = 7 },
	{ id = "cheese", name = "Сыр", coins = 3500 },
	{ id = "sneaker", name = "Кроссовок", coins = 5000 },
	{ id = "star", name = "Звезда", stars = 12 },
	{ id = "bed", name = "Кровать" },
	{ id = "rocket", name = "Ракета" },
	{ id = "shark", name = "Акула" },
	{ id = "ufo", name = "Тарелка" },
	{ id = "dragon", name = "Дракон" },
	{ id = "snowman", name = "Снеговик", season = true },
	{ id = "sled", name = "Сани", season = true },
	{ id = "ginger", name = "Пряник", season = true },
	{ id = "icedragon", name = "Ледяной дракон", season = true },
} :: { Skin }

Skins.byId = {} :: { [string]: Skin }
for _, skin in Skins.list do
	Skins.byId[skin.id] = skin
end

type Owner = { coins: number, skins: { [string]: boolean }, skin: string }

-- Нажали на скин: свой надеть или снять, чужой получить за монеты или звёзды. Возвращает причину отказа или nil.
function Skins.press(p: Owner, id: string, stars: number): string?
	local skin = Skins.byId[id]
	if not skin then
		return "Нет такой машины"
	elseif not p.skins[id] then
		if skin.stars then
			if stars < skin.stars then
				return `Нужно звёзд: {skin.stars}`
			end
		elseif skin.coins then
			if p.coins < skin.coins then
				return "Не хватает монет"
			end
			p.coins -= skin.coins
		else
			return if skin.season then "Награда сезона" else "Есть в магазине"
		end
		p.skins[id] = true
		p.skin = id
		return nil
	end
	p.skin = if p.skin == id then "" else id
	return nil
end

return Skins
