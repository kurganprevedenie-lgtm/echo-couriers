-- Все настройки реалистичного окружения в одном месте (klarik9107). Без Roblox API, тест tests/surface.luau.
-- Пользуются: SurfaceView, GroundView, LitterView, MapLight (src/client). Одинаковый Seed всегда даёт одинаковый мир.
export type Tier = { map: number, ground: number, litter: number, reach: number, wear: number, variants: boolean, rays: boolean, shadows: boolean, near: number, mid: number, grass: number, meadow: number, sway: number }
local Config = {
	Enabled = true, -- false: игра выглядит как раньше
	Seed = 7,
	Quality = "Auto", -- "Auto", "Low", "Medium", "High" или "Ultra". Auto: телефон Medium, компьютер High, тормозит: ниже
	Density = 1, -- сколько травинок, камешков и листьев, 0..2
	Distance = 1, -- во сколько раз дальше их видно
	Wear = 1, -- грязь, потёртости и трещины, 0..1.5
	Variety = 1, -- насколько одинаковые вещи отличаются оттенком, 0..2
	Nature = true, -- деревья, трава, камни и звери из формул. false: прежние простые
	Wind = 1, -- сила ветра, 0..2
	Light = 1, -- сила нового света: 0 как раньше, 1 полностью
}
-- map: сторона картинок материалов при импорте. ground: сторона карты грязи на земле. litter: мелочей вокруг камеры. reach: как далеко они видны.
-- near, mid: до скольких studs дерево подробное и среднее, дальше простое. grass: участков травы, meadow: как далеко. sway: сколько растений качает ветер за кадр.
Config.Tiers = {
	Low = { map = 0, ground = 0, litter = 0, reach = 0, wear = 0, variants = false, rays = false, shadows = false, near = 0, mid = 0, grass = 0, meadow = 0, sway = 0 },
	Medium = { map = 128, ground = 256, litter = 60, reach = 45, wear = 0.8, variants = true, rays = false, shadows = true, near = 20, mid = 75, grass = 60, meadow = 45, sway = 30 },
	High = { map = 256, ground = 512, litter = 150, reach = 62, wear = 1, variants = true, rays = true, shadows = true, near = 42, mid = 130, grass = 170, meadow = 72, sway = 90 },
	Ultra = { map = 512, ground = 1024, litter = 260, reach = 80, wear = 1, variants = true, rays = true, shadows = true, near = 65, mid = 190, grass = 300, meadow = 100, sway = 160 },
} :: { [string]: Tier }
Config.Order = { "Low", "Medium", "High", "Ultra" }

-- Какое качество взять: phone, это телефон; weak, кадры падают.
function Config.tier(phone: boolean, weak: boolean): (Tier, string)
	local name = Config.Quality
	if not Config.Enabled then
		name = "Low"
	elseif name == "Auto" then
		name = if weak then "Low" elseif phone then "Medium" else "High"
	end
	return Config.Tiers[name], name
end

return Config
